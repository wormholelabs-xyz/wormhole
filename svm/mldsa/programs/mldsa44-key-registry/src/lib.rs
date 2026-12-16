//! Prepared ML-DSA-44 keys stored by commitment, and `SchemeMLDSA44`
//! signature verification (whitepaper 0018).
//!
//! UNAUDITED research code. The verifier trusts the prepared-key bytes, so it
//! reads them only from a `Ready` account that this program derived on chain
//! from the committed public key.
//!
//! Each call verifies one signature. Accumulating a guardian quorum across
//! calls belongs to the Core bridge integration.

pub mod error;
pub mod instruction;
pub mod state;

use solana_account_info::{AccountInfo, MAX_PERMITTED_DATA_INCREASE};
use solana_address::Address;
use solana_cpi::{invoke, invoke_signed};
use solana_ml_dsa::ml_dsa_44::{PreparedVerifyingKey, Signature, VerifyingKey};
use solana_program_error::{ProgramError, ProgramResult};
use solana_system_interface::{
    instruction as system_instruction, program::ID as SYSTEM_PROGRAM_ID,
};
use solana_sysvar::{Sysvar, rent::Rent};

use crate::{
    error::KeyRegistryError,
    instruction::{KeyRegistryInstruction, VaaDigest},
    state::{
        KeyCommitment, PREPARED_KEY_ACCOUNT_LEN, PREPARED_KEY_HEADER_LEN, PREPARED_KEY_SEED_PREFIX,
        PreparedKeyHeader, PreparedKeyState,
    },
};

/// FIPS 204 context string of `SchemeMLDSA44`: empty. Domain separation comes from `VAA_DIGEST_PREFIX`.
pub const SCHEME_MLDSA44_CONTEXT: &[u8] = b"";

/// Return data of `VerifyDigestSignature` for a valid signature; the Solana form of the EVM verifier's `1`.
pub const VERIFY_DIGEST_SIGNATURE_VALID_RETURN_DATA: [u8; 1] = [1];

#[cfg(not(feature = "no-entrypoint"))]
solana_program_entrypoint::entrypoint!(process_instruction);

pub fn process_instruction(
    program_id: &Address,
    accounts: &[AccountInfo],
    instruction_data: &[u8],
) -> ProgramResult {
    match KeyRegistryInstruction::from_instruction_data(instruction_data)? {
        KeyRegistryInstruction::AllocatePreparedKeyAccount { commitment } => {
            allocate_prepared_key_account(program_id, accounts, commitment)
        }
        KeyRegistryInstruction::PreparePublishedKey { public_key } => {
            prepare_published_key(program_id, accounts, public_key)
        }
        KeyRegistryInstruction::VerifyDigestSignature {
            commitment,
            digest,
            signature,
        } => verify_digest_signature(program_id, accounts, commitment, digest, signature),
    }
}

/// Creates the PDA with the first 10,240 bytes and the full rent, then grows
/// it by 10,240 bytes per call: CPI allows no larger increase per instruction.
fn allocate_prepared_key_account(
    program_id: &Address,
    accounts: &[AccountInfo],
    commitment: KeyCommitment,
) -> ProgramResult {
    let [payer, prepared_key_account, system_program] = accounts else {
        return Err(KeyRegistryError::AccountCountMismatch.into());
    };
    if !payer.is_signer {
        return Err(KeyRegistryError::PayerNotSigner.into());
    }
    if !prepared_key_account.is_writable {
        return Err(KeyRegistryError::PreparedKeyAccountNotWritable.into());
    }
    if *system_program.key != SYSTEM_PROGRAM_ID {
        return Err(KeyRegistryError::SystemProgramAccountMismatch.into());
    }
    let (expected_address, bump) = Address::find_program_address(
        &[PREPARED_KEY_SEED_PREFIX, commitment.as_bytes()],
        program_id,
    );
    if *prepared_key_account.key != expected_address {
        return Err(KeyRegistryError::PreparedKeyAddressMismatch.into());
    }

    if *prepared_key_account.owner == SYSTEM_PROGRAM_ID {
        return create_prepared_key_account(
            program_id,
            payer,
            prepared_key_account,
            system_program,
            commitment,
            bump,
        );
    }
    check_prepared_key_account_owned_by_registry(program_id, prepared_key_account)?;
    let header = read_prepared_key_header(prepared_key_account)?;
    if header.commitment() != commitment {
        return Err(KeyRegistryError::RequestedCommitmentDiffersFromAccount.into());
    }
    match header.state() {
        PreparedKeyState::Ready => Ok(()),
        PreparedKeyState::Allocating => {
            let grown_len = (prepared_key_account.data_len() + MAX_PERMITTED_DATA_INCREASE)
                .min(PREPARED_KEY_ACCOUNT_LEN);
            prepared_key_account.resize(grown_len)
        }
    }
}

/// Transfer, allocate and assign, so an address that already holds lamports
/// can still be taken over.
fn create_prepared_key_account<'a>(
    program_id: &Address,
    payer: &AccountInfo<'a>,
    prepared_key_account: &AccountInfo<'a>,
    system_program: &AccountInfo<'a>,
    commitment: KeyCommitment,
    bump: u8,
) -> ProgramResult {
    let rent_exempt_lamports = Rent::get()?.minimum_balance(PREPARED_KEY_ACCOUNT_LEN);
    let lamports_shortfall = rent_exempt_lamports.saturating_sub(prepared_key_account.lamports());
    if lamports_shortfall > 0 {
        invoke(
            &system_instruction::transfer(payer.key, prepared_key_account.key, lamports_shortfall),
            &[
                payer.clone(),
                prepared_key_account.clone(),
                system_program.clone(),
            ],
        )?;
    }
    let bump_seed = [bump];
    let signer_seeds: &[&[u8]] = &[PREPARED_KEY_SEED_PREFIX, commitment.as_bytes(), &bump_seed];
    invoke_signed(
        &system_instruction::allocate(prepared_key_account.key, MAX_PERMITTED_DATA_INCREASE as u64),
        &[prepared_key_account.clone(), system_program.clone()],
        &[signer_seeds],
    )?;
    invoke_signed(
        &system_instruction::assign(prepared_key_account.key, program_id),
        &[prepared_key_account.clone(), system_program.clone()],
        &[signer_seeds],
    )?;
    let mut account_data = prepared_key_account.try_borrow_mut_data()?;
    PreparedKeyHeader::new(commitment, bump, PreparedKeyState::Allocating)
        .write_to_account_data(&mut account_data)?;
    Ok(())
}

fn prepare_published_key(
    program_id: &Address,
    accounts: &[AccountInfo],
    public_key: &VerifyingKey<false>,
) -> ProgramResult {
    let [prepared_key_account] = accounts else {
        return Err(KeyRegistryError::AccountCountMismatch.into());
    };
    if !prepared_key_account.is_writable {
        return Err(KeyRegistryError::PreparedKeyAccountNotWritable.into());
    }
    check_prepared_key_account_owned_by_registry(program_id, prepared_key_account)?;
    let header = read_prepared_key_header(prepared_key_account)?;
    if KeyCommitment::of_public_key(public_key.as_bytes()) != header.commitment() {
        return Err(KeyRegistryError::PublicKeyHashDiffersFromCommitment.into());
    }
    if header.state() == PreparedKeyState::Ready {
        return Ok(());
    }
    if prepared_key_account.data_len() + MAX_PERMITTED_DATA_INCREASE < PREPARED_KEY_ACCOUNT_LEN {
        return Err(KeyRegistryError::PreparedKeyAccountNotFullyAllocated.into());
    }

    prepared_key_account.resize(PREPARED_KEY_ACCOUNT_LEN)?;
    let mut account_data = prepared_key_account.try_borrow_mut_data()?;
    let (header_bytes, prepared_bytes) = account_data.split_at_mut(PREPARED_KEY_HEADER_LEN);
    let prepared_key = PreparedVerifyingKey::<false>::mut_from_bytes(prepared_bytes)
        .map_err(|_| KeyRegistryError::PreparedKeyStorageMisaligned)?;
    public_key.prepare_into(prepared_key);
    header
        .with_state(PreparedKeyState::Ready)
        .write_to_account_data(header_bytes)?;
    Ok(())
}

fn verify_digest_signature(
    program_id: &Address,
    accounts: &[AccountInfo],
    commitment: KeyCommitment,
    digest: VaaDigest,
    signature: &Signature,
) -> ProgramResult {
    let [prepared_key_account] = accounts else {
        return Err(KeyRegistryError::AccountCountMismatch.into());
    };
    check_prepared_key_account_owned_by_registry(program_id, prepared_key_account)?;
    let header = read_prepared_key_header(prepared_key_account)?;
    if prepared_key_account.data_len() != PREPARED_KEY_ACCOUNT_LEN {
        return Err(KeyRegistryError::PreparedKeyAccountLengthMismatch.into());
    }
    if header.state() != PreparedKeyState::Ready {
        return Err(KeyRegistryError::PreparedKeyNotReady.into());
    }
    if header.commitment() != commitment {
        return Err(KeyRegistryError::RequestedCommitmentDiffersFromAccount.into());
    }
    let expected_address = Address::create_program_address(
        &[
            PREPARED_KEY_SEED_PREFIX,
            commitment.as_bytes(),
            &[header.bump()],
        ],
        program_id,
    )
    .map_err(|_| KeyRegistryError::PreparedKeyAddressMismatch)?;
    if *prepared_key_account.key != expected_address {
        return Err(KeyRegistryError::PreparedKeyAddressMismatch.into());
    }

    let account_data = prepared_key_account.try_borrow_data()?;
    let prepared_key =
        PreparedVerifyingKey::<false>::ref_from_bytes(&account_data[PREPARED_KEY_HEADER_LEN..])
            .map_err(|_| KeyRegistryError::PreparedKeyStorageMisaligned)?;
    prepared_key
        .verify_with_context(
            digest.to_prefixed_digest().as_bytes(),
            SCHEME_MLDSA44_CONTEXT,
            signature,
        )
        .map_err(|_| KeyRegistryError::InvalidSignature)?;
    solana_cpi::set_return_data(&VERIFY_DIGEST_SIGNATURE_VALID_RETURN_DATA);
    Ok(())
}

fn check_prepared_key_account_owned_by_registry(
    program_id: &Address,
    prepared_key_account: &AccountInfo,
) -> ProgramResult {
    if prepared_key_account.owner != program_id {
        return Err(KeyRegistryError::PreparedKeyAccountNotOwnedByRegistry.into());
    }
    Ok(())
}

/// A copy, so the data borrow ends before `resize`.
fn read_prepared_key_header(
    prepared_key_account: &AccountInfo,
) -> Result<PreparedKeyHeader, ProgramError> {
    let account_data = prepared_key_account.try_borrow_data()?;
    Ok(PreparedKeyHeader::from_account_data(&account_data)?)
}
