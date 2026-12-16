//! Metaplex Token Metadata instructions and account layout used by the Token Bridge,
//! byte-compatible with `mpl-token-metadata` (wormhole-foundation/metaplex-program-library
//! rev a7ab32ab).

use solana_program::pubkey::Pubkey;

pub const ID: Pubkey = Pubkey::from_str_const("metaqbxxUerdq28cj1RbAWkYQm3ybzjb6a8bt518x1s");

pub fn id() -> Pubkey {
    ID
}

pub mod state {
    use borsh::{
        BorshDeserialize,
        BorshSerialize,
    };
    use solana_program::pubkey::Pubkey;

    pub const MAX_NAME_LENGTH: usize = 32;
    pub const MAX_SYMBOL_LENGTH: usize = 10;
    pub const MAX_URI_LENGTH: usize = 200;
    pub const MAX_CREATOR_LIMIT: usize = 5;
    pub const MAX_CREATOR_LEN: usize = 32 + 1 + 1;
    pub const MAX_DATA_SIZE: usize = 4
        + MAX_NAME_LENGTH
        + 4
        + MAX_SYMBOL_LENGTH
        + 4
        + MAX_URI_LENGTH
        + 2
        + 1
        + 4
        + MAX_CREATOR_LIMIT * MAX_CREATOR_LEN;
    pub const MAX_METADATA_LEN: usize =
        1 + 32 + 32 + MAX_DATA_SIZE + 1 + 1 + 9 + 2 + 34 + 18 + 10 + 33 + 75;

    #[derive(BorshSerialize, BorshDeserialize, PartialEq, Eq, Debug, Clone, Copy)]
    pub enum Key {
        Uninitialized,
        EditionV1,
        MasterEditionV1,
        ReservationListV1,
        MetadataV1,
        ReservationListV2,
        MasterEditionV2,
        EditionMarker,
        UseAuthorityRecord,
        CollectionAuthorityRecord,
        TokenOwnedEscrow,
        TokenRecord,
        MetadataDelegate,
    }

    #[derive(BorshSerialize, BorshDeserialize, PartialEq, Eq, Debug, Clone, Copy)]
    pub enum TokenStandard {
        NonFungible,
        FungibleAsset,
        Fungible,
        NonFungibleEdition,
        ProgrammableNonFungible,
    }

    #[derive(BorshSerialize, BorshDeserialize, PartialEq, Eq, Debug, Clone)]
    pub struct Creator {
        pub address: Pubkey,
        pub verified: bool,
        /// Percent, not basis points.
        pub share: u8,
    }

    #[derive(BorshSerialize, BorshDeserialize, PartialEq, Eq, Debug, Clone)]
    pub struct Collection {
        pub verified: bool,
        pub key: Pubkey,
    }

    #[derive(BorshSerialize, BorshDeserialize, PartialEq, Eq, Debug, Clone)]
    pub enum UseMethod {
        Burn,
        Multiple,
        Single,
    }

    #[derive(BorshSerialize, BorshDeserialize, PartialEq, Eq, Debug, Clone)]
    pub struct Uses {
        pub use_method: UseMethod,
        pub remaining: u64,
        pub total: u64,
    }

    #[derive(BorshSerialize, BorshDeserialize, Default, PartialEq, Eq, Debug, Clone)]
    pub struct Data {
        pub name: String,
        pub symbol: String,
        pub uri: String,
        pub seller_fee_basis_points: u16,
        pub creators: Option<Vec<Creator>>,
    }

    #[derive(BorshSerialize, BorshDeserialize, PartialEq, Eq, Debug, Clone)]
    pub struct DataV2 {
        pub name: String,
        pub symbol: String,
        pub uri: String,
        pub seller_fee_basis_points: u16,
        pub creators: Option<Vec<Creator>>,
        pub collection: Option<Collection>,
        pub uses: Option<Uses>,
    }

    /// Metadata account fields through `uses`, the last field [`deserialize_metadata_unchecked`]
    /// reads.
    #[derive(PartialEq, Eq, Debug, Clone)]
    pub struct Metadata {
        pub key: Key,
        pub update_authority: Pubkey,
        pub mint: Pubkey,
        pub data: Data,
        pub primary_sale_happened: bool,
        pub is_mutable: bool,
        pub edition_nonce: Option<u8>,
        pub token_standard: Option<TokenStandard>,
        pub collection: Option<Collection>,
        pub uses: Option<Uses>,
    }

    /// `meta_deser_unchecked` of `mpl-token-metadata`. Callers must check the key and the account length.
    /// A failure in `token_standard`, `collection` or `uses` sets all three to `None`.
    pub fn deserialize_metadata_unchecked(buf: &mut &[u8]) -> std::io::Result<Metadata> {
        let key = Key::deserialize(buf)?;
        let update_authority = Pubkey::deserialize(buf)?;
        let mint = Pubkey::deserialize(buf)?;
        let data = Data::deserialize(buf)?;
        let primary_sale_happened = bool::deserialize(buf)?;
        let is_mutable = bool::deserialize(buf)?;
        let edition_nonce = Option::<u8>::deserialize(buf)?;
        let (token_standard, collection, uses) =
            deserialize_metadata_v1_2_fields(buf).unwrap_or((None, None, None));
        Ok(Metadata {
            key,
            update_authority,
            mint,
            data,
            primary_sale_happened,
            is_mutable,
            edition_nonce,
            token_standard,
            collection,
            uses,
        })
    }

    type MetadataV1_2Fields = (Option<TokenStandard>, Option<Collection>, Option<Uses>);

    fn deserialize_metadata_v1_2_fields(buf: &mut &[u8]) -> std::io::Result<MetadataV1_2Fields> {
        Ok((
            Option::<TokenStandard>::deserialize(buf)?,
            Option::<Collection>::deserialize(buf)?,
            Option::<Uses>::deserialize(buf)?,
        ))
    }
}

pub mod instruction {
    use super::state::DataV2;
    use borsh::BorshSerialize;
    use solana_program::{
        instruction::{
            AccountMeta,
            Instruction,
        },
        pubkey::Pubkey,
    };

    const UPDATE_METADATA_ACCOUNT_V2_TAG: u8 = 15;
    const CREATE_METADATA_ACCOUNT_V3_TAG: u8 = 33;

    fn tagged_instruction_data(tag: u8, args: &impl BorshSerialize) -> Vec<u8> {
        let mut data = vec![tag];
        args.serialize(&mut data)
            .expect("serializing into a Vec cannot fail");
        data
    }

    #[derive(BorshSerialize, PartialEq, Eq, Debug, Clone)]
    pub struct CreateMetadataAccountArgsV3 {
        pub data: DataV2,
        pub is_mutable: bool,
        pub collection_details: Option<CollectionDetails>,
    }

    #[derive(BorshSerialize, PartialEq, Eq, Debug, Clone)]
    pub enum CollectionDetails {
        V1 { size: u64 },
    }

    #[derive(BorshSerialize, PartialEq, Eq, Debug, Clone)]
    pub struct UpdateMetadataAccountArgsV2 {
        pub data: Option<DataV2>,
        pub update_authority: Option<Pubkey>,
        pub primary_sale_happened: Option<bool>,
        pub is_mutable: Option<bool>,
    }

    pub struct CreateMetadataAccountsV3Accounts {
        pub metadata_account: Pubkey,
        pub mint: Pubkey,
        pub mint_authority: Pubkey,
        pub payer: Pubkey,
        pub update_authority: Pubkey,
        pub update_authority_is_signer: bool,
    }

    pub fn create_metadata_accounts_v3(
        program_id: Pubkey,
        accounts: CreateMetadataAccountsV3Accounts,
        args: CreateMetadataAccountArgsV3,
    ) -> Instruction {
        Instruction {
            program_id,
            accounts: vec![
                AccountMeta::new(accounts.metadata_account, false),
                AccountMeta::new_readonly(accounts.mint, false),
                AccountMeta::new_readonly(accounts.mint_authority, true),
                AccountMeta::new(accounts.payer, true),
                AccountMeta::new_readonly(
                    accounts.update_authority,
                    accounts.update_authority_is_signer,
                ),
                AccountMeta::new_readonly(solana_sdk_ids::system_program::id(), false),
            ],
            data: tagged_instruction_data(CREATE_METADATA_ACCOUNT_V3_TAG, &args),
        }
    }

    pub fn update_metadata_accounts_v2(
        program_id: Pubkey,
        metadata_account: Pubkey,
        update_authority: Pubkey,
        args: UpdateMetadataAccountArgsV2,
    ) -> Instruction {
        Instruction {
            program_id,
            accounts: vec![
                AccountMeta::new(metadata_account, false),
                AccountMeta::new_readonly(update_authority, true),
            ],
            data: tagged_instruction_data(UPDATE_METADATA_ACCOUNT_V2_TAG, &args),
        }
    }
}
