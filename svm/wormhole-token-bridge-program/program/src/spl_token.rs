//! SPL Token instructions and account layouts used by the Token Bridge, byte-compatible with
//! `spl-token` 3.3.0 (wormhole-foundation/spl-token rev 7ae1b55).

use solana_program::{
    entrypoint::ProgramResult,
    program_error::ProgramError,
    pubkey::Pubkey,
};

pub const ID: Pubkey = Pubkey::from_str_const("TokenkegQfeZyiNwAJbNbGKPFXCWuBvf9Ss623VQ5DA");

pub fn id() -> Pubkey {
    ID
}

/// Accepts SPL Token and Token-2022, as the wormhole-foundation fork does.
pub fn check_is_spl_token_or_token_2022_program(token_program_id: &Pubkey) -> ProgramResult {
    if token_program_id != &id() && token_program_id != &crate::types::spl_token_2022::id() {
        return Err(ProgramError::IncorrectProgramId);
    }
    Ok(())
}

pub mod instruction {
    use super::check_is_spl_token_or_token_2022_program;
    use solana_program::{
        instruction::{
            AccountMeta,
            Instruction,
        },
        program_error::ProgramError,
        pubkey::Pubkey,
        sysvar,
    };

    const INITIALIZE_MINT_TAG: u8 = 0;
    const INITIALIZE_ACCOUNT_TAG: u8 = 1;
    const TRANSFER_TAG: u8 = 3;
    const MINT_TO_TAG: u8 = 7;
    const BURN_TAG: u8 = 8;

    fn amount_instruction_data(tag: u8, amount: u64) -> Vec<u8> {
        let mut data = Vec::with_capacity(9);
        data.push(tag);
        data.extend_from_slice(&amount.to_le_bytes());
        data
    }

    /// Two writable accounts and `authority`, then the multisig signers.
    fn amount_instruction_accounts(
        first_writable_account: &Pubkey,
        second_writable_account: &Pubkey,
        authority: &Pubkey,
        signer_pubkeys: &[&Pubkey],
    ) -> Vec<AccountMeta> {
        let mut accounts = Vec::with_capacity(3 + signer_pubkeys.len());
        accounts.push(AccountMeta::new(*first_writable_account, false));
        accounts.push(AccountMeta::new(*second_writable_account, false));
        accounts.push(AccountMeta::new_readonly(
            *authority,
            signer_pubkeys.is_empty(),
        ));
        for signer_pubkey in signer_pubkeys {
            accounts.push(AccountMeta::new_readonly(**signer_pubkey, true));
        }
        accounts
    }

    pub fn initialize_mint(
        token_program_id: &Pubkey,
        mint_pubkey: &Pubkey,
        mint_authority_pubkey: &Pubkey,
        freeze_authority_pubkey: Option<&Pubkey>,
        decimals: u8,
    ) -> Result<Instruction, ProgramError> {
        check_is_spl_token_or_token_2022_program(token_program_id)?;
        let mut data = Vec::with_capacity(67);
        data.push(INITIALIZE_MINT_TAG);
        data.push(decimals);
        data.extend_from_slice(mint_authority_pubkey.as_ref());
        match freeze_authority_pubkey {
            Some(freeze_authority) => {
                data.push(1);
                data.extend_from_slice(freeze_authority.as_ref());
            }
            None => data.push(0),
        }
        Ok(Instruction {
            program_id: *token_program_id,
            accounts: vec![
                AccountMeta::new(*mint_pubkey, false),
                AccountMeta::new_readonly(sysvar::rent::id(), false),
            ],
            data,
        })
    }

    pub fn initialize_account(
        token_program_id: &Pubkey,
        account_pubkey: &Pubkey,
        mint_pubkey: &Pubkey,
        owner_pubkey: &Pubkey,
    ) -> Result<Instruction, ProgramError> {
        check_is_spl_token_or_token_2022_program(token_program_id)?;
        Ok(Instruction {
            program_id: *token_program_id,
            accounts: vec![
                AccountMeta::new(*account_pubkey, false),
                AccountMeta::new_readonly(*mint_pubkey, false),
                AccountMeta::new_readonly(*owner_pubkey, false),
                AccountMeta::new_readonly(sysvar::rent::id(), false),
            ],
            data: vec![INITIALIZE_ACCOUNT_TAG],
        })
    }

    pub fn transfer(
        token_program_id: &Pubkey,
        source_pubkey: &Pubkey,
        destination_pubkey: &Pubkey,
        authority_pubkey: &Pubkey,
        signer_pubkeys: &[&Pubkey],
        amount: u64,
    ) -> Result<Instruction, ProgramError> {
        check_is_spl_token_or_token_2022_program(token_program_id)?;
        Ok(Instruction {
            program_id: *token_program_id,
            accounts: amount_instruction_accounts(
                source_pubkey,
                destination_pubkey,
                authority_pubkey,
                signer_pubkeys,
            ),
            data: amount_instruction_data(TRANSFER_TAG, amount),
        })
    }

    pub fn mint_to(
        token_program_id: &Pubkey,
        mint_pubkey: &Pubkey,
        account_pubkey: &Pubkey,
        owner_pubkey: &Pubkey,
        signer_pubkeys: &[&Pubkey],
        amount: u64,
    ) -> Result<Instruction, ProgramError> {
        check_is_spl_token_or_token_2022_program(token_program_id)?;
        Ok(Instruction {
            program_id: *token_program_id,
            accounts: amount_instruction_accounts(
                mint_pubkey,
                account_pubkey,
                owner_pubkey,
                signer_pubkeys,
            ),
            data: amount_instruction_data(MINT_TO_TAG, amount),
        })
    }

    pub fn burn(
        token_program_id: &Pubkey,
        account_pubkey: &Pubkey,
        mint_pubkey: &Pubkey,
        authority_pubkey: &Pubkey,
        signer_pubkeys: &[&Pubkey],
        amount: u64,
    ) -> Result<Instruction, ProgramError> {
        check_is_spl_token_or_token_2022_program(token_program_id)?;
        Ok(Instruction {
            program_id: *token_program_id,
            accounts: amount_instruction_accounts(
                account_pubkey,
                mint_pubkey,
                authority_pubkey,
                signer_pubkeys,
            ),
            data: amount_instruction_data(BURN_TAG, amount),
        })
    }
}

pub mod state {
    use solana_program::{
        program_error::ProgramError,
        program_option::COption,
        program_pack::{
            IsInitialized,
            Pack,
            Sealed,
        },
        pubkey::Pubkey,
    };
    use std::convert::{
        TryFrom,
        TryInto,
    };

    const COPTION_NONE_TAG: [u8; 4] = [0, 0, 0, 0];
    const COPTION_SOME_TAG: [u8; 4] = [1, 0, 0, 0];

    fn unpack_coption_pubkey(coption_bytes: &[u8]) -> Result<COption<Pubkey>, ProgramError> {
        let (tag, body) = coption_bytes
            .split_first_chunk::<4>()
            .ok_or(ProgramError::InvalidAccountData)?;
        match *tag {
            COPTION_NONE_TAG => Ok(COption::None),
            COPTION_SOME_TAG => Ok(COption::Some(Pubkey::new_from_array(
                body.try_into()
                    .map_err(|_| ProgramError::InvalidAccountData)?,
            ))),
            _ => Err(ProgramError::InvalidAccountData),
        }
    }

    fn pack_coption_pubkey(coption: &COption<Pubkey>, coption_bytes: &mut [u8]) {
        let (tag, body) = coption_bytes.split_at_mut(4);
        match coption {
            COption::Some(pubkey) => {
                tag.copy_from_slice(&COPTION_SOME_TAG);
                body.copy_from_slice(pubkey.as_ref());
            }
            COption::None => tag.copy_from_slice(&COPTION_NONE_TAG),
        }
    }

    fn unpack_coption_u64(coption_bytes: &[u8]) -> Result<COption<u64>, ProgramError> {
        let (tag, body) = coption_bytes
            .split_first_chunk::<4>()
            .ok_or(ProgramError::InvalidAccountData)?;
        match *tag {
            COPTION_NONE_TAG => Ok(COption::None),
            COPTION_SOME_TAG => Ok(COption::Some(u64_le_at(body, 0))),
            _ => Err(ProgramError::InvalidAccountData),
        }
    }

    fn pack_coption_u64(coption: &COption<u64>, coption_bytes: &mut [u8]) {
        let (tag, body) = coption_bytes.split_at_mut(4);
        match coption {
            COption::Some(amount) => {
                tag.copy_from_slice(&COPTION_SOME_TAG);
                body.copy_from_slice(&amount.to_le_bytes());
            }
            COption::None => tag.copy_from_slice(&COPTION_NONE_TAG),
        }
    }

    fn u64_le_at(account_bytes: &[u8], offset: usize) -> u64 {
        let mut amount_bytes = [0u8; 8];
        amount_bytes.copy_from_slice(&account_bytes[offset..offset + 8]);
        u64::from_le_bytes(amount_bytes)
    }

    fn pubkey_at(account_bytes: &[u8], offset: usize) -> Pubkey {
        let mut pubkey_bytes = [0u8; 32];
        pubkey_bytes.copy_from_slice(&account_bytes[offset..offset + 32]);
        Pubkey::new_from_array(pubkey_bytes)
    }

    #[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
    pub struct Mint {
        pub mint_authority: COption<Pubkey>,
        pub supply: u64,
        pub decimals: u8,
        pub is_initialized: bool,
        pub freeze_authority: COption<Pubkey>,
    }

    impl Sealed for Mint {
    }

    impl IsInitialized for Mint {
        fn is_initialized(&self) -> bool {
            self.is_initialized
        }
    }

    impl Pack for Mint {
        const LEN: usize = 82;

        /// Panics if `src` is shorter than 82 bytes, like the `array_ref!` of `spl-token`.
        fn unpack_from_slice(src: &[u8]) -> Result<Self, ProgramError> {
            let src = &src[..Self::LEN];
            Ok(Mint {
                mint_authority: unpack_coption_pubkey(&src[0..36])?,
                supply: u64_le_at(src, 36),
                decimals: src[44],
                is_initialized: match src[45] {
                    0 => false,
                    1 => true,
                    _ => return Err(ProgramError::InvalidAccountData),
                },
                freeze_authority: unpack_coption_pubkey(&src[46..82])?,
            })
        }

        fn pack_into_slice(&self, dst: &mut [u8]) {
            let dst = &mut dst[..Self::LEN];
            pack_coption_pubkey(&self.mint_authority, &mut dst[0..36]);
            dst[36..44].copy_from_slice(&self.supply.to_le_bytes());
            dst[44] = self.decimals;
            dst[45] = u8::from(self.is_initialized);
            pack_coption_pubkey(&self.freeze_authority, &mut dst[46..82]);
        }
    }

    #[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
    #[repr(u8)]
    pub enum AccountState {
        #[default]
        Uninitialized = 0,
        Initialized = 1,
        Frozen = 2,
    }

    impl TryFrom<u8> for AccountState {
        type Error = ProgramError;

        fn try_from(state_byte: u8) -> Result<Self, ProgramError> {
            match state_byte {
                0 => Ok(AccountState::Uninitialized),
                1 => Ok(AccountState::Initialized),
                2 => Ok(AccountState::Frozen),
                _ => Err(ProgramError::InvalidAccountData),
            }
        }
    }

    #[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
    pub struct Account {
        pub mint: Pubkey,
        pub owner: Pubkey,
        pub amount: u64,
        pub delegate: COption<Pubkey>,
        pub state: AccountState,
        pub is_native: COption<u64>,
        pub delegated_amount: u64,
        pub close_authority: COption<Pubkey>,
    }

    impl Sealed for Account {
    }

    impl IsInitialized for Account {
        fn is_initialized(&self) -> bool {
            self.state != AccountState::Uninitialized
        }
    }

    impl Pack for Account {
        const LEN: usize = 165;

        /// Panics if `src` is shorter than 165 bytes, like the `array_ref!` of `spl-token`.
        fn unpack_from_slice(src: &[u8]) -> Result<Self, ProgramError> {
            let src = &src[..Self::LEN];
            Ok(Account {
                mint: pubkey_at(src, 0),
                owner: pubkey_at(src, 32),
                amount: u64_le_at(src, 64),
                delegate: unpack_coption_pubkey(&src[72..108])?,
                state: AccountState::try_from(src[108])?,
                is_native: unpack_coption_u64(&src[109..121])?,
                delegated_amount: u64_le_at(src, 121),
                close_authority: unpack_coption_pubkey(&src[129..165])?,
            })
        }

        fn pack_into_slice(&self, dst: &mut [u8]) {
            let dst = &mut dst[..Self::LEN];
            dst[0..32].copy_from_slice(self.mint.as_ref());
            dst[32..64].copy_from_slice(self.owner.as_ref());
            dst[64..72].copy_from_slice(&self.amount.to_le_bytes());
            pack_coption_pubkey(&self.delegate, &mut dst[72..108]);
            dst[108] = self.state as u8;
            pack_coption_u64(&self.is_native, &mut dst[109..121]);
            dst[121..129].copy_from_slice(&self.delegated_amount.to_le_bytes());
            pack_coption_pubkey(&self.close_authority, &mut dst[129..165]);
        }
    }
}
