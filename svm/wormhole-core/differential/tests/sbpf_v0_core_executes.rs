//! SIMD-0500 blocks deployment only, so Mollusk must still execute the deployed SBPF v0 core.

use mollusk_svm::{
    Mollusk,
    program::{keyed_account_for_system_program, loader_keys::LOADER_V3},
    result::ProgramResult,
};
use solana_account::Account;
use solana_address::Address;
use solana_instruction::{AccountMeta, Instruction};
use solana_rent::Rent;
use wormhole_core_differential::{
    core_addresses::MAINNET_CORE_PROGRAM_ID, core_binaries::read_mainnet_core_v0_elf,
};

const INITIALIZE_INSTRUCTION_TAG: u8 = 0;
const INITIAL_GUARDIAN_SET_INDEX: u32 = 0;
const INITIAL_GUARDIAN_ADDRESSES: [[u8; 20]; 2] = [[0x11; 20], [0x22; 20]];
const GUARDIAN_SET_EXPIRATION_SECONDS: u32 = 86_400;
const MESSAGE_FEE_LAMPORTS: u64 = 10;
const PAYER_LAMPORTS: u64 = 10_000_000_000;
const CLOCK_UNIX_TIMESTAMP_SECONDS: i64 = 1_765_000_000;
const PAYER_ADDRESS: Address = Address::new_from_array([0xaa; 32]);
const UNSET_EXPIRATION_TIME_SECONDS: u32 = 0;
/// Rent epoch the runtime writes on accounts it creates (SIMD-0084).
const RENT_EXEMPT_RENT_EPOCH: u64 = u64::MAX;

fn guardian_count_u32() -> u32 {
    u32::try_from(INITIAL_GUARDIAN_ADDRESSES.len()).expect("guardian count fits in u32")
}

fn encode_initialize_instruction_data() -> Vec<u8> {
    let mut instruction_data = vec![INITIALIZE_INSTRUCTION_TAG];
    instruction_data.extend_from_slice(&GUARDIAN_SET_EXPIRATION_SECONDS.to_le_bytes());
    instruction_data.extend_from_slice(&MESSAGE_FEE_LAMPORTS.to_le_bytes());
    instruction_data.extend_from_slice(&guardian_count_u32().to_le_bytes());
    for guardian_address in INITIAL_GUARDIAN_ADDRESSES {
        instruction_data.extend_from_slice(&guardian_address);
    }
    instruction_data
}

fn expected_guardian_set_data() -> Vec<u8> {
    let creation_time_seconds =
        u32::try_from(CLOCK_UNIX_TIMESTAMP_SECONDS).expect("timestamp fits in u32");
    [
        &INITIAL_GUARDIAN_SET_INDEX.to_le_bytes()[..],
        &guardian_count_u32().to_le_bytes(),
        &INITIAL_GUARDIAN_ADDRESSES.concat(),
        &creation_time_seconds.to_le_bytes(),
        &UNSET_EXPIRATION_TIME_SECONDS.to_le_bytes(),
    ]
    .concat()
}

fn expected_bridge_data(fee_collector_lamports: u64) -> Vec<u8> {
    [
        &INITIAL_GUARDIAN_SET_INDEX.to_le_bytes()[..],
        &fee_collector_lamports.to_le_bytes(),
        &GUARDIAN_SET_EXPIRATION_SECONDS.to_le_bytes(),
        &MESSAGE_FEE_LAMPORTS.to_le_bytes(),
    ]
    .concat()
}

fn rent_exempt_program_account(rent: &Rent, account_data: Vec<u8>) -> Account {
    Account {
        lamports: rent.minimum_balance(account_data.len()),
        data: account_data,
        owner: MAINNET_CORE_PROGRAM_ID,
        executable: false,
        rent_epoch: RENT_EXEMPT_RENT_EPOCH,
    }
}

#[test]
fn sbpf_v0_core_initializes_under_current_feature_set() {
    let mut mollusk = Mollusk::default();
    mollusk.add_program_with_loader_and_elf(
        &MAINNET_CORE_PROGRAM_ID,
        &LOADER_V3,
        &read_mainnet_core_v0_elf(),
    );
    mollusk.sysvars_mut().clock.unix_timestamp = CLOCK_UNIX_TIMESTAMP_SECONDS;

    let payer_address = PAYER_ADDRESS;
    let bridge_address = Address::find_program_address(&[b"Bridge"], &MAINNET_CORE_PROGRAM_ID).0;
    let guardian_set_address = Address::find_program_address(
        &[b"GuardianSet", &INITIAL_GUARDIAN_SET_INDEX.to_be_bytes()],
        &MAINNET_CORE_PROGRAM_ID,
    )
    .0;
    let fee_collector_address =
        Address::find_program_address(&[b"fee_collector"], &MAINNET_CORE_PROGRAM_ID).0;
    let (system_program_address, system_program_account) = keyed_account_for_system_program();
    let (clock_address, clock_account) = mollusk.sysvars().keyed_account_for_clock_sysvar();
    let (rent_address, rent_account) = mollusk.sysvars().keyed_account_for_rent_sysvar();

    let instruction = Instruction::new_with_bytes(
        MAINNET_CORE_PROGRAM_ID,
        &encode_initialize_instruction_data(),
        vec![
            AccountMeta::new(bridge_address, false),
            AccountMeta::new(guardian_set_address, false),
            AccountMeta::new(fee_collector_address, false),
            AccountMeta::new(payer_address, true),
            AccountMeta::new_readonly(clock_address, false),
            AccountMeta::new_readonly(rent_address, false),
            AccountMeta::new_readonly(system_program_address, false),
        ],
    );
    let accounts = vec![
        (bridge_address, Account::default()),
        (guardian_set_address, Account::default()),
        (fee_collector_address, Account::default()),
        (
            payer_address,
            Account::empty(PAYER_LAMPORTS, &system_program_address),
        ),
        (clock_address, clock_account),
        (rent_address, rent_account),
        (system_program_address, system_program_account),
    ];

    let initialize_result = mollusk.process_instruction(&instruction, &accounts);

    assert_eq!(
        initialize_result.program_result,
        ProgramResult::Success,
        "{:?}",
        initialize_result.raw_result
    );
    let rent = &mollusk.sysvars().rent;
    let fee_collector_lamports = rent.minimum_balance(0);
    let guardian_set_account = rent_exempt_program_account(rent, expected_guardian_set_data());
    let bridge_account =
        rent_exempt_program_account(rent, expected_bridge_data(fee_collector_lamports));
    let created_accounts_rent_lamports =
        guardian_set_account.lamports + bridge_account.lamports + fee_collector_lamports;
    let expected_accounts = [
        (guardian_set_address, guardian_set_account),
        (
            fee_collector_address,
            Account {
                rent_epoch: RENT_EXEMPT_RENT_EPOCH,
                ..Account::empty(fee_collector_lamports, &system_program_address)
            },
        ),
        (bridge_address, bridge_account),
        (
            payer_address,
            Account::empty(
                PAYER_LAMPORTS - created_accounts_rent_lamports,
                &system_program_address,
            ),
        ),
    ];
    for (account_address, expected_account) in expected_accounts {
        let resulting_account = initialize_result
            .get_account(&account_address)
            .expect("account in result");
        assert_eq!(
            *resulting_account, expected_account,
            "account {account_address}"
        );
    }
}
