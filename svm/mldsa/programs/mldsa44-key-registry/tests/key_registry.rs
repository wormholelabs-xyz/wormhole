//! The SBF program under Mollusk. Build it first:
//! `cargo-build-sbf --tools-version v1.56 --arch v3 --manifest-path programs/mldsa44-key-registry/Cargo.toml -- --locked`.

mod common;

use common::load_fixture_set;
use mollusk_svm::{Mollusk, program::keyed_account_for_system_program, result::ProgramResult};
use solana_account::Account;
use solana_address::Address;
use solana_instruction::{AccountMeta, Instruction};
use solana_message::v1;
use solana_ml_dsa::ml_dsa_44::{PUBLIC_KEY_LEN, SIGNATURE_LEN, Signature, VerifyingKey};
use solana_program_error::ProgramError;
use wormhole_mldsa44_key_registry::{
    SCHEME_MLDSA44_CONTEXT,
    error::KeyRegistryError,
    instruction::{
        VaaDigest, encode_allocate_prepared_key_account, encode_prepare_published_key,
        encode_verify_digest_signature,
    },
    state::{
        KeyCommitment, PREPARED_KEY_ACCOUNT_LEN, PREPARED_KEY_HEADER_LEN,
        PREPARED_KEY_LAYOUT_VERSION_OFFSET, PREPARED_KEY_SEED_PREFIX, PREPARED_KEY_STATE_OFFSET,
        PREPARED_KEY_ZERO_PADDING_OFFSET, PreparedKeyHeader, PreparedKeyState,
    },
};

const REGISTRY_PROGRAM_ID: Address = Address::new_from_array([7; 32]);
const PAYER_ADDRESS: Address = Address::new_from_array([2; 32]);
const TRANSACTION_COMPUTE_UNIT_LIMIT: u64 = 1_400_000;
const V1_TRANSACTION_SIZE_LIMIT: usize = 4_096;
const PAYER_LAMPORTS: u64 = 10_000_000_000;
const PUBLISH_COMPUTE_UNIT_BOUND: u64 = 1_150_000;
const VERIFY_COMPUTE_UNIT_BOUND: u64 = 270_000;
/// Verifier interface value, pinned independently of the program constant.
const VALID_SIGNATURE_RETURN_DATA: [u8; 1] = [1];

// FIPS 204 ML-DSA-44 signature encoding: c̃ ‖ z (L polynomials) ‖ h (ω indices, K counts).
const SIGNATURE_CHALLENGE_LEN: usize = 32;
const SIGNATURE_Z_POLYNOMIAL_LEN: usize = 576;
const HINT_INDEX_CAPACITY: usize = 80;
const HINT_POLYNOMIAL_COUNT: usize = 4;
const SIGNATURE_HINT_OFFSET: usize = SIGNATURE_LEN - HINT_INDEX_CAPACITY - HINT_POLYNOMIAL_COUNT;
const SIGNATURE_HINT_COUNT_OFFSET: usize = SIGNATURE_HINT_OFFSET + HINT_INDEX_CAPACITY;
const Z_COEFFICIENT_RANGE: i64 = 1 << 17;
const Z_NORM_MARGIN: i64 = 78;
const FIRST_REJECTED_Z_NORM: i64 = Z_COEFFICIENT_RANGE - Z_NORM_MARGIN;

fn load_mollusk_with_registry() -> Mollusk {
    let deploy_directory = std::env::var_os("SBF_OUT_DIR")
        .map(std::path::PathBuf::from)
        .unwrap_or_else(|| {
            std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join("../../target/deploy")
        });
    let program_path = deploy_directory.join("wormhole_mldsa44_key_registry");
    assert!(
        program_path.with_extension("so").is_file(),
        "{}.so is missing. Build it first: cargo-build-sbf --tools-version v1.56 --arch v3 \
         --manifest-path programs/mldsa44-key-registry/Cargo.toml -- --locked",
        program_path.display()
    );
    let mut svm = Mollusk::new(&REGISTRY_PROGRAM_ID, program_path.to_str().unwrap());
    svm.compute_budget.compute_unit_limit = TRANSACTION_COMPUTE_UNIT_LIMIT;
    svm
}

fn public_key_from_slice(public_key: &[u8]) -> [u8; PUBLIC_KEY_LEN] {
    public_key.try_into().expect("1,312-byte public key")
}

fn derive_prepared_key_address(commitment: &KeyCommitment) -> Address {
    Address::find_program_address(
        &[PREPARED_KEY_SEED_PREFIX, commitment.as_bytes()],
        &REGISTRY_PROGRAM_ID,
    )
    .0
}

fn build_allocate_instruction_with_accounts(
    commitment: &KeyCommitment,
    accounts: Vec<AccountMeta>,
) -> Instruction {
    Instruction::new_with_bytes(
        REGISTRY_PROGRAM_ID,
        &encode_allocate_prepared_key_account(commitment),
        accounts,
    )
}

fn build_allocate_instruction(commitment: &KeyCommitment, prepared_key: Address) -> Instruction {
    build_allocate_instruction_with_accounts(
        commitment,
        vec![
            AccountMeta::new(PAYER_ADDRESS, true),
            AccountMeta::new(prepared_key, false),
            AccountMeta::new_readonly(keyed_account_for_system_program().0, false),
        ],
    )
}

fn build_prepare_instruction_with_raw_data(
    instruction_data: Vec<u8>,
    prepared_key: Address,
) -> Instruction {
    Instruction::new_with_bytes(
        REGISTRY_PROGRAM_ID,
        &instruction_data,
        vec![AccountMeta::new(prepared_key, false)],
    )
}

fn build_prepare_instruction(
    public_key: &[u8; PUBLIC_KEY_LEN],
    prepared_key: Address,
) -> Instruction {
    build_prepare_instruction_with_raw_data(encode_prepare_published_key(public_key), prepared_key)
}

fn build_verify_instruction_with_raw_data(
    instruction_data: Vec<u8>,
    prepared_key: Address,
) -> Instruction {
    Instruction::new_with_bytes(
        REGISTRY_PROGRAM_ID,
        &instruction_data,
        vec![AccountMeta::new_readonly(prepared_key, false)],
    )
}

fn build_verify_instruction(
    commitment: &KeyCommitment,
    digest: &VaaDigest,
    signature: &[u8; SIGNATURE_LEN],
    prepared_key: Address,
) -> Instruction {
    build_verify_instruction_with_raw_data(
        encode_verify_digest_signature(commitment, digest, signature),
        prepared_key,
    )
}

fn build_publish_instructions(public_key: &[u8; PUBLIC_KEY_LEN]) -> [Instruction; 3] {
    let commitment = KeyCommitment::of_public_key(public_key);
    let prepared_key = derive_prepared_key_address(&commitment);
    [
        build_allocate_instruction(&commitment, prepared_key),
        build_allocate_instruction(&commitment, prepared_key),
        build_prepare_instruction(public_key, prepared_key),
    ]
}

fn build_accounts_before_publish(prepared_key: Address) -> Vec<(Address, Account)> {
    vec![
        (
            PAYER_ADDRESS,
            Account::new(PAYER_LAMPORTS, 0, &keyed_account_for_system_program().0),
        ),
        (prepared_key, Account::default()),
        keyed_account_for_system_program(),
    ]
}

fn find_account_by_address<'a>(
    accounts: &'a [(Address, Account)],
    address: &Address,
) -> &'a Account {
    &accounts
        .iter()
        .find(|(key, _)| key == address)
        .expect("account present")
        .1
}

fn measure_v1_transaction_size(instructions: &[Instruction]) -> usize {
    let message = v1::Message::try_compile_with_config(
        &PAYER_ADDRESS,
        instructions,
        Default::default(),
        v1::TransactionConfig::empty()
            .with_compute_unit_limit(TRANSACTION_COMPUTE_UNIT_LIMIT as u32)
            .with_loaded_accounts_data_size_limit(1_048_576)
            .with_priority_fee(10_000),
    )
    .unwrap();
    // A v1 transaction is the message plus one 64-byte signature per required signer.
    message.serialize().len() + usize::from(message.header.num_required_signatures) * 64
}

struct PublishedKey {
    commitment: KeyCommitment,
    prepared_key: Address,
    accounts: Vec<(Address, Account)>,
    compute_units: u64,
}

impl PublishedKey {
    fn prepared_key_account(&self) -> &Account {
        find_account_by_address(&self.accounts, &self.prepared_key)
    }
}

fn publish_in_one_transaction(svm: &Mollusk, public_key: &[u8; PUBLIC_KEY_LEN]) -> PublishedKey {
    let commitment = KeyCommitment::of_public_key(public_key);
    let prepared_key = derive_prepared_key_address(&commitment);
    let result = svm.process_transaction_instructions(
        &build_publish_instructions(public_key),
        &build_accounts_before_publish(prepared_key),
        Some(&PAYER_ADDRESS),
    );
    assert_eq!(result.raw_result, Ok(()), "publish failed");
    PublishedKey {
        commitment,
        prepared_key,
        accounts: result.resulting_accounts,
        compute_units: result.compute_units_consumed,
    }
}

fn program_failure_with(error: KeyRegistryError) -> ProgramResult {
    ProgramResult::Failure(ProgramError::from(error))
}

fn build_account_data_with_header(commitment: KeyCommitment, state: PreparedKeyState) -> Vec<u8> {
    let bump = Address::find_program_address(
        &[PREPARED_KEY_SEED_PREFIX, commitment.as_bytes()],
        &REGISTRY_PROGRAM_ID,
    )
    .1;
    let mut account_data = vec![0; PREPARED_KEY_ACCOUNT_LEN];
    PreparedKeyHeader::new(commitment, bump, state)
        .write_to_account_data(&mut account_data)
        .unwrap();
    account_data
}

struct WormholeVectorInputs {
    public_key: [u8; PUBLIC_KEY_LEN],
    digest: VaaDigest,
    signature: [u8; SIGNATURE_LEN],
}

fn load_first_valid_wormhole_vector() -> WormholeVectorInputs {
    let fixtures = load_fixture_set("wormhole_vectors.json");
    let vector = fixtures
        .vectors
        .iter()
        .find(|vector| vector.expected_valid)
        .unwrap();
    WormholeVectorInputs {
        public_key: public_key_from_slice(&vector.public_key),
        digest: VaaDigest::from_bytes(vector.vaa_digest.as_slice().try_into().unwrap()),
        signature: vector.signature.as_slice().try_into().unwrap(),
    }
}

fn verify_with_replaced_prepared_key_account(
    svm: &Mollusk,
    published: &PublishedKey,
    prepared_key_account: Account,
    inputs: &WormholeVectorInputs,
) -> ProgramResult {
    svm.process_instruction(
        &build_verify_instruction(
            &published.commitment,
            &inputs.digest,
            &inputs.signature,
            published.prepared_key,
        ),
        &[(published.prepared_key, prepared_key_account)],
    )
    .program_result
}

#[test]
fn publish_matches_host_preparation_for_every_vector_key() {
    let svm = load_mollusk_with_registry();
    let mut public_keys = load_fixture_set("vectors.json").public_keys;
    public_keys.extend(load_fixture_set("wormhole_vectors.json").public_keys);
    let publishable_keys: Vec<_> = public_keys
        .iter()
        .filter(|key| key.len() == PUBLIC_KEY_LEN)
        .collect();
    assert_eq!(publishable_keys.len(), 77 + 13);

    for public_key in publishable_keys {
        let public_key = public_key_from_slice(public_key);
        let published = publish_in_one_transaction(&svm, &public_key);
        let account = published.prepared_key_account();
        assert_eq!(account.owner, REGISTRY_PROGRAM_ID);
        assert_eq!(account.data.len(), PREPARED_KEY_ACCOUNT_LEN);
        assert_eq!(
            account.lamports,
            svm.sysvars.rent.minimum_balance(PREPARED_KEY_ACCOUNT_LEN)
        );
        let header = PreparedKeyHeader::from_account_data(&account.data).unwrap();
        assert_eq!(header.commitment(), published.commitment);
        assert_eq!(header.state(), PreparedKeyState::Ready);
        let host_prepared = VerifyingKey::<false>::from_bytes(&public_key).prepare();
        assert_eq!(
            &account.data[PREPARED_KEY_HEADER_LEN..],
            host_prepared.as_bytes().as_slice()
        );
    }
}

#[test]
fn publish_succeeds_when_prepared_key_address_was_prefunded() {
    let svm = load_mollusk_with_registry();
    let public_key = load_first_valid_wormhole_vector().public_key;
    let prepared_key = derive_prepared_key_address(&KeyCommitment::of_public_key(&public_key));
    let mut accounts = build_accounts_before_publish(prepared_key);
    accounts[1].1 = Account::new(1, 0, &keyed_account_for_system_program().0);

    let result = svm.process_transaction_instructions(
        &build_publish_instructions(&public_key),
        &accounts,
        Some(&PAYER_ADDRESS),
    );
    assert_eq!(result.raw_result, Ok(()));
    let account = find_account_by_address(&result.resulting_accounts, &prepared_key);
    assert_eq!(
        account.lamports,
        svm.sysvars.rent.minimum_balance(PREPARED_KEY_ACCOUNT_LEN)
    );
}

#[test]
fn publish_succeeds_when_prepared_key_address_holds_full_rent() {
    let svm = load_mollusk_with_registry();
    let public_key = load_first_valid_wormhole_vector().public_key;
    let prepared_key = derive_prepared_key_address(&KeyCommitment::of_public_key(&public_key));
    let full_rent = svm.sysvars.rent.minimum_balance(PREPARED_KEY_ACCOUNT_LEN);
    let mut accounts = build_accounts_before_publish(prepared_key);
    accounts[1].1 = Account::new(full_rent, 0, &keyed_account_for_system_program().0);

    let result = svm.process_transaction_instructions(
        &build_publish_instructions(&public_key),
        &accounts,
        Some(&PAYER_ADDRESS),
    );
    assert_eq!(result.raw_result, Ok(()));
    assert_eq!(
        find_account_by_address(&result.resulting_accounts, &prepared_key).lamports,
        full_rent
    );
    assert_eq!(
        find_account_by_address(&result.resulting_accounts, &PAYER_ADDRESS).lamports,
        PAYER_LAMPORTS
    );
}

#[test]
fn publish_split_across_three_transactions_matches_single_transaction() {
    let svm = load_mollusk_with_registry();
    let public_key = load_first_valid_wormhole_vector().public_key;
    let single_transaction = publish_in_one_transaction(&svm, &public_key);

    let mut accounts = build_accounts_before_publish(single_transaction.prepared_key);
    let expected_lengths = [10_240, 20_480, PREPARED_KEY_ACCOUNT_LEN];
    for (instruction, expected_len) in build_publish_instructions(&public_key)
        .iter()
        .zip(expected_lengths)
    {
        let result = svm.process_transaction_instructions(
            std::slice::from_ref(instruction),
            &accounts,
            Some(&PAYER_ADDRESS),
        );
        assert_eq!(result.raw_result, Ok(()));
        accounts = result.resulting_accounts;
        assert_eq!(
            find_account_by_address(&accounts, &single_transaction.prepared_key)
                .data
                .len(),
            expected_len
        );
    }
    assert_eq!(
        find_account_by_address(&accounts, &single_transaction.prepared_key),
        single_transaction.prepared_key_account()
    );
}

#[test]
fn prepare_rejects_public_key_of_wrong_length() {
    let svm = load_mollusk_with_registry();
    let public_key = load_first_valid_wormhole_vector().public_key;
    let published = publish_in_one_transaction(&svm, &public_key);
    for public_key_len in [PUBLIC_KEY_LEN - 1, PUBLIC_KEY_LEN + 1] {
        let mut instruction_data = encode_prepare_published_key(&public_key);
        instruction_data.resize(1 + public_key_len, 0);
        let result = svm.process_instruction(
            &build_prepare_instruction_with_raw_data(instruction_data, published.prepared_key),
            &published.accounts,
        );
        assert_eq!(
            result.program_result,
            program_failure_with(KeyRegistryError::InstructionDataLengthMismatch)
        );
    }
}

#[test]
fn prepare_rejects_key_whose_hash_differs_from_commitment() {
    let svm = load_mollusk_with_registry();
    let public_keys = load_fixture_set("wormhole_vectors.json").public_keys;
    let committed_key = public_key_from_slice(&public_keys[0]);
    let other_key = public_key_from_slice(&public_keys[1]);
    let commitment = KeyCommitment::of_public_key(&committed_key);
    let prepared_key = derive_prepared_key_address(&commitment);
    let instructions = [
        build_allocate_instruction(&commitment, prepared_key),
        build_allocate_instruction(&commitment, prepared_key),
        build_prepare_instruction(&other_key, prepared_key),
    ];
    let allocated = svm.process_instruction_chain(
        &instructions[..2],
        &build_accounts_before_publish(prepared_key),
    );
    assert_eq!(allocated.program_result, ProgramResult::Success);
    let result = svm.process_instruction(&instructions[2], &allocated.resulting_accounts);
    assert_eq!(
        result.program_result,
        program_failure_with(KeyRegistryError::PublicKeyHashDiffersFromCommitment)
    );
}

#[test]
fn prepare_rejects_account_allocated_only_once() {
    let svm = load_mollusk_with_registry();
    let public_key = load_first_valid_wormhole_vector().public_key;
    let [allocate_instruction, _, prepare_instruction] = build_publish_instructions(&public_key);
    let prepared_key = prepare_instruction.accounts[0].pubkey;
    let allocated_once = svm.process_instruction(
        &allocate_instruction,
        &build_accounts_before_publish(prepared_key),
    );
    assert_eq!(allocated_once.program_result, ProgramResult::Success);
    let result = svm.process_instruction(&prepare_instruction, &allocated_once.resulting_accounts);
    assert_eq!(
        result.program_result,
        program_failure_with(KeyRegistryError::PreparedKeyAccountNotFullyAllocated)
    );
}

#[test]
fn allocate_rejects_address_not_derived_from_commitment() {
    let svm = load_mollusk_with_registry();
    let public_keys = load_fixture_set("wormhole_vectors.json").public_keys;
    let commitment = KeyCommitment::of_public_key(&public_key_from_slice(&public_keys[0]));
    let other_address = derive_prepared_key_address(&KeyCommitment::of_public_key(
        &public_key_from_slice(&public_keys[1]),
    ));
    let result = svm.process_instruction(
        &build_allocate_instruction(&commitment, other_address),
        &build_accounts_before_publish(other_address),
    );
    assert_eq!(
        result.program_result,
        program_failure_with(KeyRegistryError::PreparedKeyAddressMismatch)
    );
}

#[test]
fn allocate_rejects_invalid_account_roles() {
    let svm = load_mollusk_with_registry();
    let commitment = KeyCommitment::of_public_key(&load_first_valid_wormhole_vector().public_key);
    let prepared_key = derive_prepared_key_address(&commitment);
    let system_program = keyed_account_for_system_program().0;
    let impostor_system_program = Address::new_from_array([8; 32]);
    let cases = [
        (
            "payer not signer",
            vec![
                AccountMeta::new(PAYER_ADDRESS, false),
                AccountMeta::new(prepared_key, false),
                AccountMeta::new_readonly(system_program, false),
            ],
            KeyRegistryError::PayerNotSigner,
        ),
        (
            "prepared key not writable",
            vec![
                AccountMeta::new(PAYER_ADDRESS, true),
                AccountMeta::new_readonly(prepared_key, false),
                AccountMeta::new_readonly(system_program, false),
            ],
            KeyRegistryError::PreparedKeyAccountNotWritable,
        ),
        (
            "wrong system program",
            vec![
                AccountMeta::new(PAYER_ADDRESS, true),
                AccountMeta::new(prepared_key, false),
                AccountMeta::new_readonly(impostor_system_program, false),
            ],
            KeyRegistryError::SystemProgramAccountMismatch,
        ),
    ];
    let mut accounts = build_accounts_before_publish(prepared_key);
    accounts.push((impostor_system_program, Account::default()));
    for (description, account_metas, expected_error) in cases {
        let result = svm.process_instruction(
            &build_allocate_instruction_with_accounts(&commitment, account_metas),
            &accounts,
        );
        assert_eq!(
            result.program_result,
            program_failure_with(expected_error),
            "{description}"
        );
    }
}

#[test]
fn publish_after_extra_allocates_matches_single_transaction() {
    let svm = load_mollusk_with_registry();
    let public_key = load_first_valid_wormhole_vector().public_key;
    let single_transaction = publish_in_one_transaction(&svm, &public_key);
    let [allocate_instruction, _, prepare_instruction] = build_publish_instructions(&public_key);
    let other_payer = Address::new_from_array([3; 32]);
    let mut allocate_from_other_payer = allocate_instruction.clone();
    allocate_from_other_payer.accounts[0].pubkey = other_payer;
    let mut accounts = build_accounts_before_publish(single_transaction.prepared_key);
    accounts.push((
        other_payer,
        Account::new(PAYER_LAMPORTS, 0, &keyed_account_for_system_program().0),
    ));

    let publish_after_other_payer_allocate = [
        allocate_from_other_payer,
        allocate_instruction.clone(),
        allocate_instruction.clone(),
        prepare_instruction.clone(),
    ];
    let publish_after_four_allocates = [
        allocate_instruction.clone(),
        allocate_instruction.clone(),
        allocate_instruction.clone(),
        allocate_instruction,
        prepare_instruction,
    ];
    for (description, instructions) in [
        (
            "other payer allocates first",
            &publish_after_other_payer_allocate[..],
        ),
        ("four allocates", &publish_after_four_allocates[..]),
    ] {
        let result = svm.process_instruction_chain(instructions, &accounts);
        assert_eq!(
            result.program_result,
            ProgramResult::Success,
            "{description}"
        );
        let prepared_key_account =
            find_account_by_address(&result.resulting_accounts, &single_transaction.prepared_key);
        assert_eq!(
            prepared_key_account,
            single_transaction.prepared_key_account(),
            "{description}"
        );
    }
}

#[test]
fn prepare_rejects_invalid_prepared_key_accounts() {
    let svm = load_mollusk_with_registry();
    let public_keys = load_fixture_set("wormhole_vectors.json").public_keys;
    let committed_key = public_key_from_slice(&public_keys[0]);
    let other_key = public_key_from_slice(&public_keys[1]);
    let published = publish_in_one_transaction(&svm, &committed_key);
    let [allocate_instruction, _, prepare_instruction] = build_publish_instructions(&committed_key);
    let allocated = svm.process_instruction_chain(
        &[allocate_instruction.clone(), allocate_instruction],
        &build_accounts_before_publish(published.prepared_key),
    );
    assert_eq!(allocated.program_result, ProgramResult::Success);
    let allocated_account =
        find_account_by_address(&allocated.resulting_accounts, &published.prepared_key).clone();
    let mut foreign_owned_account = allocated_account.clone();
    foreign_owned_account.owner = Address::new_from_array([9; 32]);
    let mut read_only_prepare_instruction = prepare_instruction.clone();
    read_only_prepare_instruction.accounts[0].is_writable = false;

    let cases = [
        (
            "prepared key not writable",
            read_only_prepare_instruction,
            allocated_account,
            KeyRegistryError::PreparedKeyAccountNotWritable,
        ),
        (
            "account owned by System Program",
            prepare_instruction.clone(),
            Account::default(),
            KeyRegistryError::PreparedKeyAccountNotOwnedByRegistry,
        ),
        (
            "account owned by other program",
            prepare_instruction,
            foreign_owned_account,
            KeyRegistryError::PreparedKeyAccountNotOwnedByRegistry,
        ),
        (
            "other key on Ready account",
            build_prepare_instruction(&other_key, published.prepared_key),
            published.prepared_key_account().clone(),
            KeyRegistryError::PublicKeyHashDiffersFromCommitment,
        ),
    ];
    for (description, instruction, prepared_key_account, expected_error) in cases {
        let result = svm.process_instruction(
            &instruction,
            &[(published.prepared_key, prepared_key_account)],
        );
        assert_eq!(
            result.program_result,
            program_failure_with(expected_error),
            "{description}"
        );
    }
}

#[test]
fn allocate_rejects_existing_account_of_other_owner_or_commitment() {
    let svm = load_mollusk_with_registry();
    let public_key = load_first_valid_wormhole_vector().public_key;
    let published = publish_in_one_transaction(&svm, &public_key);
    let rent_exempt_lamports = published.prepared_key_account().lamports;
    let allocating_account_with = |commitment: KeyCommitment, owner: Address| Account {
        lamports: rent_exempt_lamports,
        data: build_account_data_with_header(commitment, PreparedKeyState::Allocating)[..10_240]
            .to_vec(),
        owner,
        executable: false,
        rent_epoch: 0,
    };
    let cases = [
        (
            "account owned by other program",
            allocating_account_with(published.commitment, Address::new_from_array([9; 32])),
            KeyRegistryError::PreparedKeyAccountNotOwnedByRegistry,
        ),
        (
            "header holds other commitment",
            allocating_account_with(KeyCommitment::from_bytes([0xAB; 32]), REGISTRY_PROGRAM_ID),
            KeyRegistryError::RequestedCommitmentDiffersFromAccount,
        ),
    ];
    for (description, prepared_key_account, expected_error) in cases {
        let mut accounts = build_accounts_before_publish(published.prepared_key);
        accounts[1].1 = prepared_key_account;
        let result = svm.process_instruction(
            &build_allocate_instruction(&published.commitment, published.prepared_key),
            &accounts,
        );
        assert_eq!(
            result.program_result,
            program_failure_with(expected_error),
            "{description}"
        );
    }
}

#[test]
fn rejects_wrong_account_count_for_every_instruction() {
    let svm = load_mollusk_with_registry();
    let inputs = load_first_valid_wormhole_vector();
    let published = publish_in_one_transaction(&svm, &inputs.public_key);
    let extra_account = AccountMeta::new_readonly(PAYER_ADDRESS, false);

    let mut allocate_instruction =
        build_allocate_instruction(&published.commitment, published.prepared_key);
    allocate_instruction.accounts.pop();
    let mut prepare_instruction =
        build_prepare_instruction(&inputs.public_key, published.prepared_key);
    prepare_instruction.accounts.push(extra_account.clone());
    let mut verify_instruction = build_verify_instruction(
        &published.commitment,
        &inputs.digest,
        &inputs.signature,
        published.prepared_key,
    );
    verify_instruction.accounts.push(extra_account);

    for instruction in [
        allocate_instruction,
        prepare_instruction,
        verify_instruction,
    ] {
        let result = svm.process_instruction(&instruction, &published.accounts);
        assert_eq!(
            result.program_result,
            program_failure_with(KeyRegistryError::AccountCountMismatch)
        );
    }
}

#[test]
fn publish_again_after_ready_is_a_no_op() {
    let svm = load_mollusk_with_registry();
    let public_key = load_first_valid_wormhole_vector().public_key;
    let published = publish_in_one_transaction(&svm, &public_key);
    let republish_result = svm.process_transaction_instructions(
        &build_publish_instructions(&public_key),
        &published.accounts,
        Some(&PAYER_ADDRESS),
    );
    assert_eq!(republish_result.raw_result, Ok(()));
    assert_eq!(
        find_account_by_address(
            &republish_result.resulting_accounts,
            &published.prepared_key
        ),
        published.prepared_key_account()
    );
}

#[test]
fn verify_matches_go_wormhole_vectors() {
    let svm = load_mollusk_with_registry();
    let fixtures = load_fixture_set("wormhole_vectors.json");
    let mut checked_vector_count = 0;
    for vector in &fixtures.vectors {
        let published =
            publish_in_one_transaction(&svm, &public_key_from_slice(&vector.public_key));
        let digest = VaaDigest::from_bytes(
            vector
                .vaa_digest
                .as_slice()
                .try_into()
                .expect("32-byte digest"),
        );
        let signature: [u8; SIGNATURE_LEN] = vector
            .signature
            .as_slice()
            .try_into()
            .expect("2,420-byte signature");
        let result = svm.process_instruction(
            &build_verify_instruction(
                &published.commitment,
                &digest,
                &signature,
                published.prepared_key,
            ),
            &published.accounts,
        );
        let (expected_result, expected_return_data): (ProgramResult, &[u8]) =
            if vector.expected_valid {
                (ProgramResult::Success, &VALID_SIGNATURE_RETURN_DATA)
            } else {
                (
                    program_failure_with(KeyRegistryError::InvalidSignature),
                    &[],
                )
            };
        assert_eq!(
            result.program_result, expected_result,
            "{}",
            vector.description
        );
        assert_eq!(
            result.return_data, expected_return_data,
            "{}",
            vector.description
        );
        checked_vector_count += 1;
    }
    assert_eq!(checked_vector_count, 28);
}

/// Mollusk drops the return-data program ID.
#[test]
fn verify_returns_data_one_only_for_valid_signature() {
    let svm = load_mollusk_with_registry();
    let inputs = load_first_valid_wormhole_vector();
    let published = publish_in_one_transaction(&svm, &inputs.public_key);

    let valid_result = svm.process_instruction(
        &build_verify_instruction(
            &published.commitment,
            &inputs.digest,
            &inputs.signature,
            published.prepared_key,
        ),
        &published.accounts,
    );
    assert_eq!(valid_result.program_result, ProgramResult::Success);
    assert_eq!(valid_result.return_data, VALID_SIGNATURE_RETURN_DATA);

    let mut invalid_signature = inputs.signature;
    invalid_signature[0] ^= 1;
    let invalid_result = svm.process_instruction(
        &build_verify_instruction(
            &published.commitment,
            &inputs.digest,
            &invalid_signature,
            published.prepared_key,
        ),
        &published.accounts,
    );
    assert_eq!(
        invalid_result.program_result,
        program_failure_with(KeyRegistryError::InvalidSignature)
    );
    assert!(invalid_result.return_data.is_empty());
}

struct SignatureMutation {
    description: &'static str,
    rejected_before_full_verification: bool,
    mutate: fn(&mut [u8; SIGNATURE_LEN]),
}

fn read_hint_count(signature: &[u8; SIGNATURE_LEN], polynomial_index: usize) -> u8 {
    signature[SIGNATURE_HINT_COUNT_OFFSET + polynomial_index]
}

/// Writes coefficient 0 of `z[polynomial_index]` as its 18-bit packing `γ1 − coefficient`.
fn write_first_z_coefficient(
    signature: &mut [u8; SIGNATURE_LEN],
    polynomial_index: usize,
    coefficient: i64,
) {
    let packed_value = u32::try_from(Z_COEFFICIENT_RANGE - coefficient).unwrap();
    let offset = SIGNATURE_CHALLENGE_LEN + polynomial_index * SIGNATURE_Z_POLYNOMIAL_LEN;
    signature[offset] = packed_value as u8;
    signature[offset + 1] = (packed_value >> 8) as u8;
    signature[offset + 2] = (signature[offset + 2] & !0b11) | ((packed_value >> 16) as u8 & 0b11);
}

const SIGNATURE_MUTATIONS: [SignatureMutation; 8] = [
    SignatureMutation {
        description: "hint count exceeds omega",
        rejected_before_full_verification: true,
        mutate: |signature| {
            signature[SIGNATURE_HINT_COUNT_OFFSET + HINT_POLYNOMIAL_COUNT - 1] =
                HINT_INDEX_CAPACITY as u8 + 1
        },
    },
    SignatureMutation {
        description: "hint counts decrease",
        rejected_before_full_verification: true,
        mutate: |signature| {
            let first_count = read_hint_count(signature, 0);
            assert!(first_count >= 1);
            signature[SIGNATURE_HINT_COUNT_OFFSET + 1] = first_count - 1;
        },
    },
    SignatureMutation {
        description: "hint indices not strictly increasing",
        rejected_before_full_verification: true,
        mutate: |signature| {
            assert!(read_hint_count(signature, 0) >= 2);
            signature[SIGNATURE_HINT_OFFSET + 1] = signature[SIGNATURE_HINT_OFFSET];
        },
    },
    SignatureMutation {
        description: "hint padding not zero",
        rejected_before_full_verification: true,
        mutate: |signature| {
            assert!(
                usize::from(read_hint_count(signature, HINT_POLYNOMIAL_COUNT - 1))
                    < HINT_INDEX_CAPACITY
            );
            signature[SIGNATURE_HINT_OFFSET + HINT_INDEX_CAPACITY - 1] = 1;
        },
    },
    SignatureMutation {
        description: "z0 coefficient at +(gamma1 - beta)",
        rejected_before_full_verification: true,
        mutate: |signature| write_first_z_coefficient(signature, 0, FIRST_REJECTED_Z_NORM),
    },
    SignatureMutation {
        description: "z0 coefficient at -(gamma1 - beta)",
        rejected_before_full_verification: true,
        mutate: |signature| write_first_z_coefficient(signature, 0, -FIRST_REJECTED_Z_NORM),
    },
    SignatureMutation {
        description: "z3 coefficient at +(gamma1 - beta)",
        rejected_before_full_verification: false,
        mutate: |signature| write_first_z_coefficient(signature, 3, FIRST_REJECTED_Z_NORM),
    },
    SignatureMutation {
        description: "challenge hash bit flipped",
        rejected_before_full_verification: false,
        mutate: |signature| signature[0] ^= 1,
    },
];

#[test]
fn verify_rejects_malformed_signatures_before_full_verification() {
    let svm = load_mollusk_with_registry();
    let inputs = load_first_valid_wormhole_vector();
    let published = publish_in_one_transaction(&svm, &inputs.public_key);
    let host_prepared_key = VerifyingKey::<false>::from_bytes(&inputs.public_key).prepare();

    let valid_signature_result = svm.process_instruction(
        &build_verify_instruction(
            &published.commitment,
            &inputs.digest,
            &inputs.signature,
            published.prepared_key,
        ),
        &published.accounts,
    );
    assert_eq!(
        valid_signature_result.program_result,
        ProgramResult::Success
    );

    for mutation in &SIGNATURE_MUTATIONS {
        let mut malformed_signature = inputs.signature;
        (mutation.mutate)(&mut malformed_signature);
        assert!(
            host_prepared_key
                .verify_with_context(
                    inputs.digest.to_prefixed_digest().as_bytes(),
                    SCHEME_MLDSA44_CONTEXT,
                    &Signature::from_bytes(&malformed_signature)
                )
                .is_err(),
            "host accepts {}",
            mutation.description
        );

        let result = svm.process_instruction(
            &build_verify_instruction(
                &published.commitment,
                &inputs.digest,
                &malformed_signature,
                published.prepared_key,
            ),
            &published.accounts,
        );
        assert_eq!(
            result.program_result,
            program_failure_with(KeyRegistryError::InvalidSignature),
            "{}",
            mutation.description
        );
        assert_eq!(
            find_account_by_address(&result.resulting_accounts, &published.prepared_key),
            published.prepared_key_account()
        );
        if mutation.rejected_before_full_verification {
            assert!(
                result.compute_units_consumed < valid_signature_result.compute_units_consumed / 2,
                "{}: {} CU, valid verify {} CU",
                mutation.description,
                result.compute_units_consumed,
                valid_signature_result.compute_units_consumed
            );
        }
        println!(
            "{}: rejected at {} CU",
            mutation.description, result.compute_units_consumed
        );
    }
}

#[test]
fn verify_rejects_account_not_ready() {
    let svm = load_mollusk_with_registry();
    let inputs = load_first_valid_wormhole_vector();
    let commitment = KeyCommitment::of_public_key(&inputs.public_key);
    let prepared_key = derive_prepared_key_address(&commitment);
    let allocating_account = Account {
        lamports: svm.sysvars.rent.minimum_balance(PREPARED_KEY_ACCOUNT_LEN),
        data: build_account_data_with_header(commitment, PreparedKeyState::Allocating),
        owner: REGISTRY_PROGRAM_ID,
        executable: false,
        rent_epoch: 0,
    };
    let result = svm.process_instruction(
        &build_verify_instruction(&commitment, &inputs.digest, &inputs.signature, prepared_key),
        &[(prepared_key, allocating_account)],
    );
    assert_eq!(
        result.program_result,
        program_failure_with(KeyRegistryError::PreparedKeyNotReady)
    );
}

#[test]
fn verify_rejects_partly_allocated_account() {
    let svm = load_mollusk_with_registry();
    let inputs = load_first_valid_wormhole_vector();
    let [allocate_instruction, _, _] = build_publish_instructions(&inputs.public_key);
    let commitment = KeyCommitment::of_public_key(&inputs.public_key);
    let prepared_key = allocate_instruction.accounts[1].pubkey;
    for allocate_count in [1, 2] {
        let allocated = svm.process_instruction_chain(
            &vec![allocate_instruction.clone(); allocate_count],
            &build_accounts_before_publish(prepared_key),
        );
        assert_eq!(allocated.program_result, ProgramResult::Success);
        let result = svm.process_instruction(
            &build_verify_instruction(&commitment, &inputs.digest, &inputs.signature, prepared_key),
            &allocated.resulting_accounts,
        );
        assert_eq!(
            result.program_result,
            program_failure_with(KeyRegistryError::PreparedKeyAccountLengthMismatch),
            "after {allocate_count} allocate"
        );
    }
}

type AccountDataCorruption = (&'static str, fn(&mut Vec<u8>));

#[test]
fn verify_rejects_malformed_header() {
    let svm = load_mollusk_with_registry();
    let inputs = load_first_valid_wormhole_vector();
    let published = publish_in_one_transaction(&svm, &inputs.public_key);
    let corruptions: [AccountDataCorruption; 4] = [
        ("discriminator", |account_data| account_data[0] ^= 1),
        ("unknown state byte", |account_data| {
            account_data[PREPARED_KEY_STATE_OFFSET] = 2
        }),
        ("non-zero padding", |account_data| {
            account_data[PREPARED_KEY_ZERO_PADDING_OFFSET] = 1
        }),
        ("shorter than the header", |account_data| {
            account_data.truncate(PREPARED_KEY_HEADER_LEN - 1)
        }),
    ];
    for (description, corrupt) in corruptions {
        let mut corrupted_account = published.prepared_key_account().clone();
        corrupt(&mut corrupted_account.data);
        assert_eq!(
            verify_with_replaced_prepared_key_account(&svm, &published, corrupted_account, &inputs),
            program_failure_with(KeyRegistryError::PreparedKeyHeaderMalformed),
            "{description}"
        );
    }
}

#[test]
fn verify_rejects_unsupported_prepared_layout_version() {
    let svm = load_mollusk_with_registry();
    let inputs = load_first_valid_wormhole_vector();
    let published = publish_in_one_transaction(&svm, &inputs.public_key);
    for unsupported_version in [0, 2] {
        let mut stale_account = published.prepared_key_account().clone();
        stale_account.data[PREPARED_KEY_LAYOUT_VERSION_OFFSET] = unsupported_version;
        assert_eq!(
            verify_with_replaced_prepared_key_account(&svm, &published, stale_account, &inputs),
            program_failure_with(KeyRegistryError::PreparedKeyLayoutVersionUnsupported),
            "version {unsupported_version}"
        );
    }
}

#[test]
fn verify_rejects_account_owned_by_other_program() {
    let svm = load_mollusk_with_registry();
    let inputs = load_first_valid_wormhole_vector();
    let published = publish_in_one_transaction(&svm, &inputs.public_key);
    let mut foreign_account = published.prepared_key_account().clone();
    foreign_account.owner = Address::new_from_array([9; 32]);
    assert_eq!(
        verify_with_replaced_prepared_key_account(&svm, &published, foreign_account, &inputs),
        program_failure_with(KeyRegistryError::PreparedKeyAccountNotOwnedByRegistry)
    );
}

#[test]
fn verify_rejects_prepared_key_copied_to_another_address() {
    let svm = load_mollusk_with_registry();
    let inputs = load_first_valid_wormhole_vector();
    let published = publish_in_one_transaction(&svm, &inputs.public_key);
    let copied_account = published.prepared_key_account().clone();
    let other_address = Address::new_from_array([5; 32]);
    let result = svm.process_instruction(
        &build_verify_instruction(
            &published.commitment,
            &inputs.digest,
            &inputs.signature,
            other_address,
        ),
        &[(other_address, copied_account)],
    );
    assert_eq!(
        result.program_result,
        program_failure_with(KeyRegistryError::PreparedKeyAddressMismatch)
    );
}

#[test]
fn verify_rejects_commitment_mismatch() {
    let svm = load_mollusk_with_registry();
    let inputs = load_first_valid_wormhole_vector();
    let published = publish_in_one_transaction(&svm, &inputs.public_key);
    let other_commitment = KeyCommitment::from_bytes([0xAB; 32]);
    let result = svm.process_instruction(
        &build_verify_instruction(
            &other_commitment,
            &inputs.digest,
            &inputs.signature,
            published.prepared_key,
        ),
        &published.accounts,
    );
    assert_eq!(
        result.program_result,
        program_failure_with(KeyRegistryError::RequestedCommitmentDiffersFromAccount)
    );
}

#[test]
fn verify_rejects_instruction_data_of_wrong_length() {
    let svm = load_mollusk_with_registry();
    let inputs = load_first_valid_wormhole_vector();
    let published = publish_in_one_transaction(&svm, &inputs.public_key);
    let exact_data =
        encode_verify_digest_signature(&published.commitment, &inputs.digest, &inputs.signature);
    for data_len in [exact_data.len() - 1, exact_data.len() + 1] {
        let mut instruction_data = exact_data.clone();
        instruction_data.resize(data_len, 0);
        let result = svm.process_instruction(
            &build_verify_instruction_with_raw_data(instruction_data, published.prepared_key),
            &published.accounts,
        );
        assert_eq!(
            result.program_result,
            program_failure_with(KeyRegistryError::InstructionDataLengthMismatch)
        );
    }
}

#[test]
fn rejects_unknown_instruction_tag() {
    let svm = load_mollusk_with_registry();
    let published =
        publish_in_one_transaction(&svm, &load_first_valid_wormhole_vector().public_key);
    let result = svm.process_instruction(
        &build_verify_instruction_with_raw_data(vec![3], published.prepared_key),
        &published.accounts,
    );
    assert_eq!(
        result.program_result,
        program_failure_with(KeyRegistryError::UnknownInstructionTag)
    );
}

#[test]
fn publish_and_verify_each_fit_a_v1_transaction() {
    let svm = load_mollusk_with_registry();
    let inputs = load_first_valid_wormhole_vector();

    let publish_size = measure_v1_transaction_size(&build_publish_instructions(&inputs.public_key));
    let published = publish_in_one_transaction(&svm, &inputs.public_key);
    assert!(
        publish_size <= V1_TRANSACTION_SIZE_LIMIT,
        "publish is {publish_size} bytes"
    );
    assert!(
        published.compute_units < PUBLISH_COMPUTE_UNIT_BOUND,
        "publish {} CU",
        published.compute_units
    );

    let verify_instruction = build_verify_instruction(
        &published.commitment,
        &inputs.digest,
        &inputs.signature,
        published.prepared_key,
    );
    let verify_size = measure_v1_transaction_size(std::slice::from_ref(&verify_instruction));
    let verify_result = svm.process_transaction_instructions(
        std::slice::from_ref(&verify_instruction),
        &published.accounts,
        Some(&PAYER_ADDRESS),
    );
    assert_eq!(verify_result.raw_result, Ok(()));
    assert!(
        verify_size <= V1_TRANSACTION_SIZE_LIMIT,
        "verify is {verify_size} bytes"
    );
    assert!(
        verify_result.compute_units_consumed < VERIFY_COMPUTE_UNIT_BOUND,
        "verify {} CU",
        verify_result.compute_units_consumed
    );

    println!(
        "publish: {} CU, {publish_size} v1 bytes",
        published.compute_units
    );
    println!(
        "verify: {} CU, {verify_size} v1 bytes",
        verify_result.compute_units_consumed
    );
}

/// One signature per call; accumulating a quorum belongs to Core integration.
#[test]
fn verifies_13_distinct_keys_in_13_transactions() {
    let svm = load_mollusk_with_registry();
    let fixtures = load_fixture_set("wormhole_vectors.json");
    let quorum_vectors: Vec<_> = fixtures
        .vectors
        .iter()
        .filter(|vector| vector.description.starts_with("quorum: key "))
        .collect();
    assert_eq!(quorum_vectors.len(), 13);
    let shared_digest = &quorum_vectors[0].vaa_digest;

    let mut total_compute_units = 0;
    for vector in quorum_vectors {
        assert_eq!(&vector.vaa_digest, shared_digest);
        let published =
            publish_in_one_transaction(&svm, &public_key_from_slice(&vector.public_key));
        let signature: [u8; SIGNATURE_LEN] = vector.signature.as_slice().try_into().unwrap();
        let digest = VaaDigest::from_bytes(vector.vaa_digest.as_slice().try_into().unwrap());
        let verify_instruction = build_verify_instruction(
            &published.commitment,
            &digest,
            &signature,
            published.prepared_key,
        );
        let verify_result = svm.process_transaction_instructions(
            std::slice::from_ref(&verify_instruction),
            &published.accounts,
            Some(&PAYER_ADDRESS),
        );
        assert_eq!(verify_result.raw_result, Ok(()), "{}", vector.description);
        assert!(
            verify_result.compute_units_consumed < VERIFY_COMPUTE_UNIT_BOUND,
            "{}",
            vector.description
        );
        println!(
            "{}: {} CU",
            vector.description, verify_result.compute_units_consumed
        );
        total_compute_units += verify_result.compute_units_consumed;
    }
    println!("13 signatures: {total_compute_units} CU in 13 transactions");
}
