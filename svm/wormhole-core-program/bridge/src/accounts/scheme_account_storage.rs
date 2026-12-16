//! Storage of the scheme accounts: core-owned PDAs with an 8-byte discriminator, read and written by hand.

use borsh::{
    BorshDeserialize,
    BorshSerialize,
};
use solana_program::{
    account_info::AccountInfo,
    program::invoke,
    pubkey::Pubkey,
    rent::Rent,
    sysvar::Sysvar,
};
use solitaire::{
    create_account,
    CreationLamports::Exempt,
    ExecutionContext,
    IsSigned::SignedWithSeeds,
    Result,
};

use crate::error::Error::{
    InvalidSchemeAccountAddress,
    InvalidSchemeAccountState,
    InvalidSystemProgram,
};

pub const SCHEME_ACCOUNT_DISCRIMINATOR_LEN: usize = 8;

pub trait SchemeAccountData: BorshSerialize + BorshDeserialize {
    const DISCRIMINATOR: [u8; SCHEME_ACCOUNT_DISCRIMINATOR_LEN];

    fn bump(&self) -> u8;
}

/// PDA seeds without the bump.
pub struct SchemeAccountSeeds(Vec<Vec<u8>>);

impl SchemeAccountSeeds {
    pub fn new(seeds: Vec<Vec<u8>>) -> SchemeAccountSeeds {
        SchemeAccountSeeds(seeds)
    }

    fn seed_slices(&self) -> Vec<&[u8]> {
        self.0.iter().map(Vec::as_slice).collect()
    }

    pub fn find_address(&self, program_id: &Pubkey) -> (Pubkey, u8) {
        Pubkey::find_program_address(&self.seed_slices(), program_id)
    }

    pub fn address_with_bump(&self, program_id: &Pubkey, bump: u8) -> Result<Pubkey> {
        let bump_seed = [bump];
        let mut seeds = self.seed_slices();
        seeds.push(&bump_seed);
        Pubkey::create_program_address(&seeds, program_id)
            .map_err(|_| InvalidSchemeAccountAddress.into())
    }
}

pub fn serialize_scheme_account<T: SchemeAccountData>(value: &T) -> Result<Vec<u8>> {
    let mut account_data = T::DISCRIMINATOR.to_vec();
    value.serialize(&mut account_data)?;
    Ok(account_data)
}

/// `None` unless the bytes are the discriminator followed by exactly one `T`.
pub fn parse_scheme_account_bytes<T: SchemeAccountData>(account_data: &[u8]) -> Option<T> {
    if account_data.len() < SCHEME_ACCOUNT_DISCRIMINATOR_LEN
        || account_data[..SCHEME_ACCOUNT_DISCRIMINATOR_LEN] != T::DISCRIMINATOR
    {
        return None;
    }
    T::try_from_slice(&account_data[SCHEME_ACCOUNT_DISCRIMINATOR_LEN..]).ok()
}

fn is_system_owned_without_data(account: &AccountInfo) -> bool {
    *account.owner == solana_system_interface::program::ID && account.data_is_empty()
}

pub fn check_account_address(account: &AccountInfo, expected_address: &Pubkey) -> Result<()> {
    if account.key != expected_address {
        return Err(InvalidSchemeAccountAddress.into());
    }
    Ok(())
}

/// A scheme account PDA: system-owned without data (plan 5.2), or stored by the core.
pub enum StoredSchemeAccount<T> {
    NoData { bump: u8 },
    Stored(T),
}

impl<T> StoredSchemeAccount<T> {
    pub fn as_stored(&self) -> Option<&T> {
        match self {
            StoredSchemeAccount::NoData { .. } => None,
            StoredSchemeAccount::Stored(value) => Some(value),
        }
    }

    pub fn into_stored(self) -> Option<T> {
        match self {
            StoredSchemeAccount::NoData { .. } => None,
            StoredSchemeAccount::Stored(value) => Some(value),
        }
    }
}

fn parse_core_owned_scheme_account<T: SchemeAccountData>(
    account: &AccountInfo,
    program_id: &Pubkey,
) -> Result<T> {
    if account.owner != program_id {
        return Err(InvalidSchemeAccountState.into());
    }
    let value = parse_scheme_account_bytes::<T>(&account.try_borrow_data()?)
        .ok_or(InvalidSchemeAccountState)?;
    Ok(value)
}

/// Checks the account address against `seeds`.
pub fn read_scheme_account<T: SchemeAccountData>(
    account: &AccountInfo,
    program_id: &Pubkey,
    seeds: &SchemeAccountSeeds,
) -> Result<StoredSchemeAccount<T>> {
    if is_system_owned_without_data(account) {
        let (address, bump) = seeds.find_address(program_id);
        check_account_address(account, &address)?;
        return Ok(StoredSchemeAccount::NoData { bump });
    }
    let value = parse_core_owned_scheme_account::<T>(account, program_id)?;
    check_account_address(account, &seeds.address_with_bump(program_id, value.bump())?)?;
    Ok(StoredSchemeAccount::Stored(value))
}

/// For an account whose key the caller already matched to the canonical PDA with `canonical_bump`.
pub fn read_scheme_account_at_canonical_address<T: SchemeAccountData>(
    account: &AccountInfo,
    program_id: &Pubkey,
    canonical_bump: u8,
) -> Result<StoredSchemeAccount<T>> {
    if is_system_owned_without_data(account) {
        return Ok(StoredSchemeAccount::NoData {
            bump: canonical_bump,
        });
    }
    let value = parse_core_owned_scheme_account::<T>(account, program_id)?;
    if value.bump() != canonical_bump {
        return Err(InvalidSchemeAccountAddress.into());
    }
    Ok(StoredSchemeAccount::Stored(value))
}

/// Returns `missing_account_error` when no account in `accounts` has the PDA address.
pub fn find_and_read_scheme_account<'a, 'b, T: SchemeAccountData>(
    accounts: &'a [AccountInfo<'b>],
    program_id: &Pubkey,
    seeds: &SchemeAccountSeeds,
    missing_account_error: crate::error::Error,
) -> Result<StoredSchemeAccount<T>> {
    let (address, bump) = seeds.find_address(program_id);
    let account = accounts
        .iter()
        .find(|account| *account.key == address)
        .ok_or(missing_account_error)?;
    read_scheme_account_at_canonical_address(account, program_id, bump)
}

pub fn check_system_program(account: &AccountInfo) -> Result<()> {
    if *account.key != solana_system_interface::program::ID {
        return Err(InvalidSystemProgram.into());
    }
    Ok(())
}

/// `bump` comes from `SchemeAccountSeeds::find_address`; `value.bump()` must equal it.
pub fn create_scheme_account<T: SchemeAccountData>(
    ctx: &ExecutionContext,
    account: &AccountInfo,
    payer: &Pubkey,
    seeds: &SchemeAccountSeeds,
    value: &T,
) -> Result<()> {
    let account_data = serialize_scheme_account(value)?;
    let bump_seed = [value.bump()];
    let mut signer_seeds = seeds.seed_slices();
    signer_seeds.push(&bump_seed);
    create_account(
        ctx,
        account,
        payer,
        Exempt,
        account_data.len(),
        ctx.program_id,
        SignedWithSeeds(&[&signer_seeds]),
    )?;
    account
        .try_borrow_mut_data()?
        .copy_from_slice(&account_data);
    Ok(())
}

/// Resizes the account to the new length and tops up its rent from `payer`.
pub fn overwrite_scheme_account<T: SchemeAccountData>(
    ctx: &ExecutionContext,
    account: &AccountInfo,
    payer: &Pubkey,
    value: &T,
) -> Result<()> {
    let account_data = serialize_scheme_account(value)?;
    if account.data_len() != account_data.len() {
        account.resize(account_data.len())?;
        let rent_exempt_lamports = Rent::get()?.minimum_balance(account_data.len());
        if account.lamports() < rent_exempt_lamports {
            invoke(
                &solana_system_interface::instruction::transfer(
                    payer,
                    account.key,
                    rent_exempt_lamports - account.lamports(),
                ),
                ctx.accounts,
            )?;
        }
    }
    account
        .try_borrow_mut_data()?
        .copy_from_slice(&account_data);
    Ok(())
}
