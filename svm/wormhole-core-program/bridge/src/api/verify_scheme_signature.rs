//! Tag 11: verifies one guardian signature of a non-native scheme through the policy's verifier program.

use borsh::{
    BorshDeserialize,
    BorshSerialize,
};
use solana_program::{
    account_info::AccountInfo,
    instruction::{
        AccountMeta,
        Instruction,
    },
    program::invoke,
    pubkey::Pubkey,
};
use solitaire::*;

use crate::{
    accounts::{
        guardian_set_schemes::{
            guardian_set_schemes_seeds,
            GuardianSetSchemesData,
        },
        scheme_account_storage::{
            check_system_program,
            create_scheme_account,
            overwrite_scheme_account,
            read_scheme_account,
            StoredSchemeAccount,
        },
        scheme_signature_set::{
            scheme_signature_set_seeds,
            SchemeSignatureSetData,
        },
        verification_policy::{
            verification_policy_seeds,
            VerificationPolicyData,
        },
    },
    error::Error::{
        GuardianCountMismatch,
        GuardianIndexOutOfRange,
        SchemeAccountFieldMismatch,
        SchemeNotAccepted,
        SchemeNotInGuardianSet,
        SchemeVerifierMismatch,
        SchemeVerifierRejectedSignature,
        UnsupportedSchemeSignature,
    },
    scheme_types::{
        MlDsa44Signature,
        SchemeId,
        VaaBodyHash,
        MLDSA44_SIGNATURE_LEN,
    },
};

/// Verifier interface: `[VERIFY_DIGEST_SIGNATURE_TAG] ‖ commitment ‖ signing digest ‖ signature`.
const VERIFY_DIGEST_SIGNATURE_TAG: u8 = 2;
/// Return data of a verifier for a valid signature.
const VERIFIER_VALID_SIGNATURE_RETURN_DATA: [u8; 1] = [1];
const CORE_ACCOUNT_COUNT: usize = 6;

#[derive(FromAccounts)]
pub struct VerifySchemeSignature<'b> {
    pub payer: Mut<Signer<Info<'b>>>,
    pub guardian_set_schemes: Info<'b>,
    pub verification_policy: Info<'b>,
    pub scheme_signature_set: Mut<Info<'b>>,
    pub scheme_verifier_program: Info<'b>,
    pub system_program: Info<'b>,
}

#[derive(BorshDeserialize, BorshSerialize)]
pub struct VerifySchemeSignatureData {
    pub body_hash: VaaBodyHash,
    pub guardian_set_index: u32,
    pub scheme_id: SchemeId,
    pub guardian_index: u8,
    pub signature: MlDsa44Signature,
}

pub fn verify_scheme_signature(
    ctx: &ExecutionContext,
    accs: &mut VerifySchemeSignature,
    data: VerifySchemeSignatureData,
) -> Result<()> {
    check_system_program(&accs.system_program)?;
    let guardian_set_schemes = read_scheme_account::<GuardianSetSchemesData>(
        &accs.guardian_set_schemes,
        ctx.program_id,
        &guardian_set_schemes_seeds(data.guardian_set_index),
    )?
    .into_stored();
    if let Some(guardian_set_schemes) = &guardian_set_schemes {
        if guardian_set_schemes.guardian_set_index != data.guardian_set_index {
            return Err(SchemeAccountFieldMismatch.into());
        }
    }
    let verification_policy = read_scheme_account::<VerificationPolicyData>(
        &accs.verification_policy,
        ctx.program_id,
        &verification_policy_seeds(),
    )?
    .into_stored()
    .unwrap_or_else(VerificationPolicyData::initial);
    let signature_set_seeds =
        scheme_signature_set_seeds(&data.body_hash, data.guardian_set_index, data.scheme_id);
    let stored_signature_set = read_scheme_account::<SchemeSignatureSetData>(
        &accs.scheme_signature_set,
        ctx.program_id,
        &signature_set_seeds,
    )?;

    if data.scheme_id != SchemeId::MLDSA44 {
        return Err(UnsupportedSchemeSignature.into());
    }
    if !verification_policy.accepts(data.scheme_id) {
        return Err(SchemeNotAccepted.into());
    }
    let verifier_program = verification_policy
        .verifier_for(data.scheme_id)
        .ok_or(SchemeVerifierMismatch)?;
    if *accs.scheme_verifier_program.key != verifier_program {
        return Err(SchemeVerifierMismatch.into());
    }
    let guardian_set_schemes = match guardian_set_schemes {
        Some(guardian_set_schemes) if guardian_set_schemes.schemes.contains(data.scheme_id) => {
            guardian_set_schemes
        }
        _ => return Err(SchemeNotInGuardianSet.into()),
    };
    if usize::from(data.guardian_index) >= guardian_set_schemes.guardian_count.as_usize() {
        return Err(GuardianIndexOutOfRange.into());
    }
    let key_commitment = guardian_set_schemes
        .commitment_of(data.scheme_id, data.guardian_index)
        .ok_or(GuardianIndexOutOfRange)?;
    let guardian_count = guardian_set_schemes.guardian_count.as_usize();
    if let StoredSchemeAccount::Stored(signature_set) = &stored_signature_set {
        if signature_set.body_hash != data.body_hash
            || signature_set.guardian_set_index != data.guardian_set_index
            || signature_set.scheme_id != data.scheme_id
        {
            return Err(SchemeAccountFieldMismatch.into());
        }
        if signature_set.verified_guardians.len() != guardian_count {
            return Err(GuardianCountMismatch.into());
        }
    }

    let mut verifier_instruction_data = Vec::with_capacity(1 + 32 + 32 + MLDSA44_SIGNATURE_LEN);
    verifier_instruction_data.push(VERIFY_DIGEST_SIGNATURE_TAG);
    verifier_instruction_data.extend_from_slice(&key_commitment.0);
    verifier_instruction_data.extend_from_slice(data.body_hash.signing_digest().as_bytes());
    verifier_instruction_data.extend_from_slice(data.signature.as_bytes());
    invoke_verifier(
        &verifier_program,
        &ctx.accounts[CORE_ACCOUNT_COUNT..],
        verifier_instruction_data,
        ctx.accounts,
    )?;
    check_verifier_returned_valid_signature(&verifier_program)?;

    match stored_signature_set {
        StoredSchemeAccount::NoData { bump } => {
            let mut verified_guardians = vec![false; guardian_count];
            verified_guardians[usize::from(data.guardian_index)] = true;
            create_scheme_account(
                ctx,
                &accs.scheme_signature_set,
                accs.payer.key,
                &signature_set_seeds,
                &SchemeSignatureSetData {
                    bump,
                    body_hash: data.body_hash,
                    guardian_set_index: data.guardian_set_index,
                    scheme_id: data.scheme_id,
                    verifier_program,
                    verified_guardians,
                },
            )
        }
        StoredSchemeAccount::Stored(mut signature_set) => {
            if signature_set.verifier_program != verifier_program {
                signature_set.verifier_program = verifier_program;
                signature_set.verified_guardians = vec![false; guardian_count];
            }
            signature_set.verified_guardians[usize::from(data.guardian_index)] = true;
            overwrite_scheme_account(
                ctx,
                &accs.scheme_signature_set,
                accs.payer.key,
                &signature_set,
            )
        }
    }
}

/// Pass-through accounts go read-only and unsigned; `invoke` gives the verifier no core authority.
#[inline(never)]
fn invoke_verifier(
    verifier_program: &Pubkey,
    verifier_accounts: &[AccountInfo],
    verifier_instruction_data: Vec<u8>,
    all_accounts: &[AccountInfo],
) -> Result<()> {
    let instruction = Instruction {
        program_id: *verifier_program,
        accounts: verifier_accounts
            .iter()
            .map(|account| AccountMeta::new_readonly(*account.key, false))
            .collect(),
        data: verifier_instruction_data,
    };
    invoke(&instruction, all_accounts)?;
    Ok(())
}

/// Must run directly after the verifier CPI: any later CPI resets the return data.
#[inline(never)]
fn check_verifier_returned_valid_signature(verifier_program: &Pubkey) -> Result<()> {
    match solana_program::program::get_return_data() {
        Some((program, return_data))
            if program == *verifier_program
                && return_data[..] == VERIFIER_VALID_SIGNATURE_RETURN_DATA[..] =>
        {
            Ok(())
        }
        _ => Err(SchemeVerifierRejectedSignature.into()),
    }
}
