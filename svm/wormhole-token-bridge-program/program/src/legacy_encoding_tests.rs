//! `test_fixtures/legacy-golden-sample.txt` holds `<kind> <input hex> <expected>` lines written by
//! `spl-token` 3.3.0 (wormhole-foundation rev 7ae1b55), `mpl-token-metadata` (wormhole-foundation
//! rev a7ab32ab) and `bstr` 0.2.17.

use crate::{
    messages::decode_utf8_dropping_replacement_chars,
    spl_token::{
        self,
        state::{
            Account,
            AccountState,
            Mint,
        },
    },
    spl_token_metadata::{
        self,
        instruction::{
            CollectionDetails,
            CreateMetadataAccountArgsV3,
            CreateMetadataAccountsV3Accounts,
            UpdateMetadataAccountArgsV2,
        },
        state::{
            deserialize_metadata_unchecked,
            Collection,
            Data,
            DataV2,
            Key,
            TokenStandard,
            MAX_METADATA_LEN,
        },
    },
    types::{
        spl_token_2022,
        MintExtensionPack,
    },
};
use borsh::BorshDeserialize;
use solana_program::{
    instruction::Instruction,
    program_error::ProgramError,
    program_pack::Pack,
    pubkey::Pubkey,
    sysvar,
};
use std::convert::TryInto;

const LEGACY_GOLDEN_SAMPLE: &str = include_str!("test_fixtures/legacy-golden-sample.txt");

fn hex_decode(text: &str) -> Vec<u8> {
    (0..text.len())
        .step_by(2)
        .map(|index| u8::from_str_radix(&text[index..index + 2], 16).unwrap())
        .collect()
}

fn hex_encode(bytes: &[u8]) -> String {
    bytes.iter().map(|byte| format!("{:02x}", byte)).collect()
}

fn instruction_bytes(instruction: &Instruction) -> Vec<u8> {
    let mut out = instruction.program_id.to_bytes().to_vec();
    out.push(instruction.accounts.len() as u8);
    for meta in &instruction.accounts {
        out.extend_from_slice(meta.pubkey.as_ref());
        out.push(meta.is_signer as u8);
        out.push(meta.is_writable as u8);
    }
    out.extend_from_slice(&instruction.data);
    out
}

fn observed_text(result: Result<Vec<u8>, String>) -> String {
    match result {
        Ok(bytes) => hex_encode(&bytes),
        Err(error) => format!("ERR:{}", error),
    }
}

fn program_error_text(error: ProgramError) -> String {
    format!("{:?}", error)
}

fn pubkey_at(input: &[u8], index: usize) -> Pubkey {
    Pubkey::new_from_array(input[index * 32..(index + 1) * 32].try_into().unwrap())
}

fn repacked<T: Pack>(value: T) -> Vec<u8> {
    let mut packed = vec![0u8; T::LEN];
    value.pack_into_slice(&mut packed);
    packed
}

fn spl_token_instruction_text(kind: &str, input: &[u8]) -> String {
    let program_id = pubkey_at(input, 0);
    let keys = [
        pubkey_at(input, 1),
        pubkey_at(input, 2),
        pubkey_at(input, 3),
    ];
    let amount = u64::from_le_bytes(input[128..136].try_into().unwrap());
    let decimals = input[136];
    let freeze_authority = if input[137] == 1 {
        Some(pubkey_at(&input[138..], 0))
    } else {
        None
    };
    let instruction = match kind {
        "spl_initialize_mint" => spl_token::instruction::initialize_mint(
            &program_id,
            &keys[0],
            &keys[1],
            freeze_authority.as_ref(),
            decimals,
        ),
        "spl_initialize_account" => {
            spl_token::instruction::initialize_account(&program_id, &keys[0], &keys[1], &keys[2])
        }
        "spl_transfer" => {
            spl_token::instruction::transfer(&program_id, &keys[0], &keys[1], &keys[2], &[], amount)
        }
        "spl_mint_to" => {
            spl_token::instruction::mint_to(&program_id, &keys[0], &keys[1], &keys[2], &[], amount)
        }
        "spl_burn" => {
            spl_token::instruction::burn(&program_id, &keys[0], &keys[1], &keys[2], &[], amount)
        }
        other => panic!("unknown kind {}", other),
    };
    observed_text(
        instruction
            .map(|instruction| instruction_bytes(&instruction))
            .map_err(program_error_text),
    )
}

fn metadata_text(account: &[u8]) -> String {
    let mut cursor = account;
    observed_text(
        deserialize_metadata_unchecked(&mut cursor)
            .map(|metadata| {
                borsh::to_vec(&(
                    metadata.key,
                    metadata.update_authority,
                    metadata.mint,
                    metadata.data,
                    metadata.primary_sale_happened,
                    metadata.is_mutable,
                    metadata.edition_nonce,
                    metadata.token_standard,
                    metadata.collection,
                    metadata.uses,
                ))
                .unwrap()
            })
            .map_err(|_| "Metadata".to_owned()),
    )
}

fn create_metadata_text(input: &[u8]) -> String {
    let keys: Vec<Pubkey> = (0..6).map(|index| pubkey_at(input, index)).collect();
    let (collection_size, data) = <(Option<u64>, DataV2)>::deserialize(&mut &input[194..]).unwrap();
    let instruction = spl_token_metadata::instruction::create_metadata_accounts_v3(
        keys[0],
        CreateMetadataAccountsV3Accounts {
            metadata_account: keys[1],
            mint: keys[2],
            mint_authority: keys[3],
            payer: keys[4],
            update_authority: keys[5],
            update_authority_is_signer: input[192] == 1,
        },
        CreateMetadataAccountArgsV3 {
            data,
            is_mutable: input[193] == 1,
            collection_details: collection_size.map(|size| CollectionDetails::V1 { size }),
        },
    );
    hex_encode(&instruction_bytes(&instruction))
}

fn update_metadata_text(input: &[u8]) -> String {
    let keys: Vec<Pubkey> = (0..3).map(|index| pubkey_at(input, index)).collect();
    let (data, update_authority, primary_sale_happened, is_mutable) =
        <(Option<DataV2>, Option<Pubkey>, Option<bool>, Option<bool>)>::deserialize(
            &mut &input[96..],
        )
        .unwrap();
    let instruction = spl_token_metadata::instruction::update_metadata_accounts_v2(
        keys[0],
        keys[1],
        keys[2],
        UpdateMetadataAccountArgsV2 {
            data,
            update_authority,
            primary_sale_happened,
            is_mutable,
        },
    );
    hex_encode(&instruction_bytes(&instruction))
}

fn metadata_address_text(mint_bytes: &[u8]) -> String {
    let mint = pubkey_at(mint_bytes, 0);
    let (metadata_address, _) = Pubkey::find_program_address(
        &[
            b"metadata",
            spl_token_metadata::id().as_ref(),
            mint.as_ref(),
        ],
        &spl_token_metadata::id(),
    );
    hex_encode(metadata_address.as_ref())
}

fn observed_for(kind: &str, input: &[u8]) -> String {
    match kind {
        "spl_initialize_mint"
        | "spl_initialize_account"
        | "spl_transfer"
        | "spl_mint_to"
        | "spl_burn" => spl_token_instruction_text(kind, input),
        "spl_mint_unpack_from_slice" => observed_text(
            Mint::unpack_from_slice(input)
                .map(repacked)
                .map_err(program_error_text),
        ),
        "spl_mint_unpack" => observed_text(
            <Mint as Pack>::unpack(input)
                .map(repacked)
                .map_err(program_error_text),
        ),
        "spl_account_unpack" => observed_text(
            <Account as Pack>::unpack(input)
                .map(repacked)
                .map_err(program_error_text),
        ),
        "metadata_deserialize" => metadata_text(input),
        "metaplex_create_metadata_accounts_v3" => create_metadata_text(input),
        "metaplex_update_metadata_accounts_v2" => update_metadata_text(input),
        "metaplex_metadata_address" => metadata_address_text(input),
        "utf8_dropping_replacement_chars" => {
            hex_encode(decode_utf8_dropping_replacement_chars(input).as_bytes())
        }
        other => panic!("unknown kind {}", other),
    }
}

#[test]
fn hand_written_encodings_match_the_legacy_golden_sample() {
    let mut case_count = 0;
    for line in LEGACY_GOLDEN_SAMPLE.lines() {
        let mut fields = line.split(' ');
        let kind = fields.next().unwrap();
        let input = hex_decode(fields.next().unwrap());
        let expected = fields.next().unwrap_or("");
        assert_eq!(observed_for(kind, &input), expected, "{} {}", kind, line);
        case_count += 1;
    }
    assert_eq!(case_count, 84);
}

#[test]
fn spl_token_builders_reject_a_third_token_program() {
    let other_program = Pubkey::new_from_array([7; 32]);
    let key = Pubkey::new_from_array([9; 32]);
    assert_eq!(
        spl_token::instruction::transfer(&other_program, &key, &key, &key, &[], 1),
        Err(ProgramError::IncorrectProgramId)
    );
    for token_program in [spl_token::id(), spl_token_2022::id()] {
        let instruction =
            spl_token::instruction::mint_to(&token_program, &key, &key, &key, &[], 1).unwrap();
        assert_eq!(instruction.program_id, token_program);
        assert_eq!(instruction.data, [7, 1, 0, 0, 0, 0, 0, 0, 0]);
    }
}

#[test]
fn create_metadata_v3_has_six_accounts_and_no_rent_sysvar() {
    let key = Pubkey::new_from_array([3; 32]);
    let instruction = spl_token_metadata::instruction::create_metadata_accounts_v3(
        spl_token_metadata::id(),
        CreateMetadataAccountsV3Accounts {
            metadata_account: key,
            mint: key,
            mint_authority: key,
            payer: key,
            update_authority: key,
            update_authority_is_signer: false,
        },
        CreateMetadataAccountArgsV3 {
            data: DataV2 {
                name: String::new(),
                symbol: String::new(),
                uri: String::new(),
                seller_fee_basis_points: 0,
                creators: None,
                collection: None,
                uses: None,
            },
            is_mutable: true,
            collection_details: None,
        },
    );
    assert_eq!(instruction.accounts.len(), 6);
    assert!(instruction
        .accounts
        .iter()
        .all(|meta| meta.pubkey != sysvar::rent::id()));
    assert_eq!(instruction.data[0], 33);

    let update = spl_token_metadata::instruction::update_metadata_accounts_v2(
        spl_token_metadata::id(),
        key,
        key,
        UpdateMetadataAccountArgsV2 {
            data: None,
            update_authority: None,
            primary_sale_happened: None,
            is_mutable: None,
        },
    );
    assert_eq!(update.data, [15, 0, 0, 0, 0]);
    assert_eq!(update.accounts.len(), 2);
}

#[test]
fn account_unpack_requires_exactly_165_bytes() {
    let mut account_bytes = vec![0u8; Account::LEN];
    account_bytes[108] = AccountState::Initialized as u8;
    assert!(<Account as Pack>::unpack(&account_bytes).is_ok());
    for wrong_len in [Account::LEN - 1, Account::LEN + 1] {
        account_bytes.resize(wrong_len, 0);
        assert_eq!(
            <Account as Pack>::unpack(&account_bytes),
            Err(ProgramError::InvalidAccountData)
        );
    }
}

#[test]
fn account_unpack_validates_coption_tags_and_state() {
    let mut account_bytes = vec![0u8; Account::LEN];
    account_bytes[108] = 3;
    assert_eq!(
        <Account as Pack>::unpack(&account_bytes),
        Err(ProgramError::InvalidAccountData)
    );
    account_bytes[108] = AccountState::Frozen as u8;
    account_bytes[72] = 2;
    assert_eq!(
        <Account as Pack>::unpack(&account_bytes),
        Err(ProgramError::InvalidAccountData)
    );
}

#[test]
fn mint_unpack_accepts_extensions_and_rejects_the_multisig_length() {
    let mut mint_bytes = vec![0u8; Mint::LEN];
    mint_bytes[45] = 1;
    assert!(<Mint as MintExtensionPack>::unpack(&mint_bytes).is_ok());
    mint_bytes.resize(355, 0);
    assert_eq!(
        <Mint as MintExtensionPack>::unpack(&mint_bytes),
        Err(ProgramError::InvalidAccountData)
    );
    mint_bytes.resize(356, 0);
    assert!(<Mint as MintExtensionPack>::unpack(&mint_bytes).is_ok());
    mint_bytes[0] = 2;
    assert_eq!(
        <Mint as MintExtensionPack>::unpack(&mint_bytes),
        Err(ProgramError::InvalidAccountData)
    );
}

/// Returns the account and the offset of `token_standard`.
fn metadata_account_through_edition_nonce(key_byte: u8, account_len: usize) -> (Vec<u8>, usize) {
    let mut account = vec![key_byte];
    account.extend_from_slice(&[1; 32]);
    account.extend_from_slice(&[2; 32]);
    account.extend(
        borsh::to_vec(&Data {
            name: "Name".into(),
            symbol: "SYM".into(),
            uri: "u".into(),
            seller_fee_basis_points: 5,
            creators: None,
        })
        .unwrap(),
    );
    account.extend_from_slice(&[0, 1, 0]);
    let token_standard_offset = account.len();
    account.resize(account_len, 0);
    (account, token_standard_offset)
}

#[test]
fn metadata_key_has_thirteen_variants() {
    let (mut account, _) = metadata_account_through_edition_nonce(12, MAX_METADATA_LEN);
    assert_eq!(
        deserialize_metadata_unchecked(&mut account.as_slice())
            .unwrap()
            .key,
        Key::MetadataDelegate
    );
    account[0] = 13;
    assert!(deserialize_metadata_unchecked(&mut account.as_slice()).is_err());
}

#[test]
fn metadata_tail_fields_fall_back_to_none_together() {
    for account_len in [MAX_METADATA_LEN, 607] {
        let (mut account, tail) = metadata_account_through_edition_nonce(4, account_len);
        account[tail..tail + 2].copy_from_slice(&[1, 2]);
        account[tail + 2..tail + 4].copy_from_slice(&[1, 1]);
        account[tail + 4..tail + 36].copy_from_slice(&[8; 32]);
        let metadata = deserialize_metadata_unchecked(&mut account.as_slice()).unwrap();
        assert_eq!(metadata.token_standard, Some(TokenStandard::Fungible));
        assert_eq!(
            metadata.collection,
            Some(Collection {
                verified: true,
                key: Pubkey::new_from_array([8; 32]),
            })
        );
        assert_eq!(metadata.uses, None);

        account[tail + 36] = 2;
        let metadata = deserialize_metadata_unchecked(&mut account.as_slice()).unwrap();
        assert_eq!(
            (metadata.token_standard, metadata.collection, metadata.uses),
            (None, None, None)
        );
        assert_eq!(metadata.data.name, "Name");
    }
}
