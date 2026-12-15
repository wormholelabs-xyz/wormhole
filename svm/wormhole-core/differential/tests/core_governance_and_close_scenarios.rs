use solana_address::Address;
use wormhole_core_differential::{
    core_addresses::fee_collector_address,
    core_instructions::{
        GovernanceVaaAccounts, MessageConsistencyLevel, PostMessageRequest,
        post_message_instruction, set_fees_instruction, system_transfer_instruction,
        transfer_fees_instruction,
    },
    core_scenarios::{
        CoreScenario, GUARDIAN_SET_EXPIRATION_SECONDS, INITIAL_MESSAGE_FEE_LAMPORTS,
        MAINNET_RETENTION_PERIOD_SECONDS,
    },
    differential_execution::ComparedExecution,
    governance_payloads::{GovernanceTargetChain, set_message_fee_payload, transfer_fees_payload},
    guardian_signing::GuardianSigningKey,
    vaa_body::VaaBody,
};

const NINETEEN_GUARDIANS: u8 = 19;
const EXTERNAL_EMITTER_CHAIN: u16 = 2;
/// Largest account a CPI may create (`MAX_PERMITTED_DATA_INCREASE`).
const MAX_CPI_CREATED_ACCOUNT_LEN_BYTES: usize = 10_240;
/// `"msg"` prefix plus the Borsh `MessageData` header before the payload bytes.
const POSTED_MESSAGE_HEADER_LEN_BYTES: usize = 95;

const INSUFFICIENT_FEES_ERROR_LOG: &str = "Program log: Error: Custom(2)";
const INVALID_GOVERNANCE_KEY_ERROR_LOG: &str = "Program log: Error: Custom(6)";
const INVALID_GOVERNANCE_WITHDRAWAL_ERROR_LOG: &str = "Program log: Error: Custom(8)";
const GUARDIAN_SET_EXPIRED_ERROR_LOG: &str = "Program log: Error: Custom(14)";
const WITHIN_RETENTION_WINDOW_ERROR_LOG: &str = "Program log: Error: Custom(21)";

fn post_reliable_message(
    scenario: &mut CoreScenario,
    message_account: Address,
    payload: &[u8],
    paid_fee_lamports: u64,
) -> ComparedExecution {
    let core_program_id = scenario.core.core_program_id();
    let emitter = Address::new_from_array([0x5e; 32]);
    let post_message = post_message_instruction(
        &core_program_id,
        &PostMessageRequest {
            payer: scenario.payer,
            emitter,
            message_account,
            nonce: 1,
            payload,
            consistency_level: MessageConsistencyLevel::Finalized,
        },
    );
    let pay_fee = system_transfer_instruction(
        &scenario.payer,
        &fee_collector_address(&core_program_id),
        paid_fee_lamports,
    );
    scenario.execute(&[pay_fee, post_message])
}

fn external_vaa_body(scenario: &CoreScenario, sequence: u64) -> VaaBody {
    VaaBody {
        timestamp_seconds: scenario.clock_unix_timestamp_seconds_u32(),
        nonce: 3,
        emitter_chain: EXTERNAL_EMITTER_CHAIN,
        emitter_address: [0x42; 32],
        sequence,
        consistency_level: 1,
        payload: b"external".to_vec(),
    }
}

fn set_message_fee(
    scenario: &mut CoreScenario,
    sequence: u64,
    message_fee_lamports: u64,
) -> (GovernanceVaaAccounts, ComparedExecution) {
    let governance_vaa = scenario.post_governance_vaa(
        sequence,
        set_message_fee_payload(GovernanceTargetChain::Solana, message_fee_lamports),
    );
    let set_fees = set_fees_instruction(
        &scenario.core.core_program_id(),
        &scenario.payer,
        &governance_vaa,
    );
    let execution = scenario.execute(&[set_fees]);
    (governance_vaa, execution)
}

#[test]
fn guardian_set_upgrade_moves_signing_to_the_new_set_and_expires_the_old_set() {
    let mut scenario = CoreScenario::initialized_with_guardians(NINETEEN_GUARDIANS);
    let old_guardian_keys: Vec<GuardianSigningKey> = (0..NINETEEN_GUARDIANS)
        .map(GuardianSigningKey::for_guardian_index)
        .collect();
    let new_guardian_keys = (50..50 + NINETEEN_GUARDIANS)
        .map(GuardianSigningKey::for_guardian_index)
        .collect();
    assert!(
        scenario
            .upgrade_guardian_set(new_guardian_keys)
            .observed
            .succeeded()
    );

    let new_set_vaa = external_vaa_body(&scenario, 1);
    let (_, new_set_post) = scenario.post_vaa_signed_by_quorum(&new_set_vaa);
    assert!(new_set_post.observed.succeeded());

    scenario.select_guardian_set(0, old_guardian_keys);
    scenario.advance_clock_seconds(i64::from(GUARDIAN_SET_EXPIRATION_SECONDS) + 1);
    let old_set_vaa = external_vaa_body(&scenario, 2);
    let (_, old_set_post) = scenario.post_vaa_signed_by_quorum(&old_set_vaa);
    assert!(
        old_set_post
            .observed
            .failed_with_log_line(GUARDIAN_SET_EXPIRED_ERROR_LOG)
    );
}

#[test]
fn message_fee_change_rejects_the_old_fee() {
    let mut scenario = CoreScenario::initialized_with_guardians(NINETEEN_GUARDIANS);
    let new_message_fee_lamports = INITIAL_MESSAGE_FEE_LAMPORTS * 2;
    let (_, set_fees) = set_message_fee(&mut scenario, 1, new_message_fee_lamports);
    assert!(set_fees.observed.succeeded());

    let old_fee_account = scenario.next_deterministic_address();
    let old_fee = post_reliable_message(
        &mut scenario,
        old_fee_account,
        b"old fee",
        INITIAL_MESSAGE_FEE_LAMPORTS,
    );
    assert!(
        old_fee
            .observed
            .failed_with_log_line(INSUFFICIENT_FEES_ERROR_LOG)
    );

    let new_fee_account = scenario.next_deterministic_address();
    let new_fee = post_reliable_message(
        &mut scenario,
        new_fee_account,
        b"new fee",
        new_message_fee_lamports,
    );
    assert!(new_fee.observed.succeeded());
}

#[test]
fn replayed_governance_vaa_is_rejected() {
    let mut scenario = CoreScenario::initialized_with_guardians(NINETEEN_GUARDIANS);
    let (governance_vaa, first) = set_message_fee(&mut scenario, 1, 500);
    assert!(first.observed.succeeded());
    let replay = scenario.execute(&[set_fees_instruction(
        &scenario.core.core_program_id(),
        &scenario.payer,
        &governance_vaa,
    )]);
    let claim_already_initialized_log = format!(
        "Program log: Error: AlreadyInitialized({})",
        governance_vaa.claim
    );
    assert!(
        replay
            .observed
            .failed_with_log_line(&claim_already_initialized_log)
    );
}

#[test]
fn governance_vaa_from_another_emitter_is_rejected() {
    let mut scenario = CoreScenario::initialized_with_guardians(NINETEEN_GUARDIANS);
    let mut vaa_body = scenario.governance_vaa_body(
        1,
        set_message_fee_payload(GovernanceTargetChain::Solana, 500),
    );
    vaa_body.emitter_address = [0x42; 32];
    let governance_vaa = scenario.post_vaa_body_with_quorum(&vaa_body);
    let set_fees = scenario.execute(&[set_fees_instruction(
        &scenario.core.core_program_id(),
        &scenario.payer,
        &governance_vaa,
    )]);
    assert!(
        set_fees
            .observed
            .failed_with_log_line(INVALID_GOVERNANCE_KEY_ERROR_LOG)
    );
}

#[test]
fn fee_transfer_pays_the_recipient_and_keeps_the_collector_rent_exempt() {
    let mut scenario = CoreScenario::initialized_with_guardians(NINETEEN_GUARDIANS);
    let message_account = scenario.next_deterministic_address();
    assert!(
        post_reliable_message(
            &mut scenario,
            message_account,
            b"fee",
            INITIAL_MESSAGE_FEE_LAMPORTS
        )
        .observed
        .succeeded()
    );
    let fee_recipient = Address::new_from_array([0x7e; 32]);
    scenario.fund_system_account(fee_recipient);

    let transfer_fees_to_recipient =
        |scenario: &mut CoreScenario, sequence: u64, amount_lamports: u64| {
            let governance_vaa = scenario.post_governance_vaa(
                sequence,
                transfer_fees_payload(
                    GovernanceTargetChain::Solana,
                    amount_lamports,
                    &fee_recipient.to_bytes(),
                ),
            );
            scenario.execute(&[transfer_fees_instruction(
                &scenario.core.core_program_id(),
                &scenario.payer,
                &governance_vaa,
                &fee_recipient,
            )])
        };
    let recipient_lamports_before = scenario
        .ledger
        .get(&fee_recipient)
        .expect("funded")
        .lamports;
    assert!(
        transfer_fees_to_recipient(&mut scenario, 1, INITIAL_MESSAGE_FEE_LAMPORTS)
            .observed
            .succeeded()
    );
    assert_eq!(
        scenario
            .ledger
            .get(&fee_recipient)
            .expect("funded")
            .lamports,
        recipient_lamports_before + INITIAL_MESSAGE_FEE_LAMPORTS
    );
    assert!(
        transfer_fees_to_recipient(&mut scenario, 2, 1)
            .observed
            .failed_with_log_line(INVALID_GOVERNANCE_WITHDRAWAL_ERROR_LOG)
    );
}

#[test]
fn posted_message_closes_only_after_the_retention_period() {
    let mut scenario = CoreScenario::initialized_with_guardians(NINETEEN_GUARDIANS);
    let message_account = scenario.next_deterministic_address();
    assert!(
        post_reliable_message(
            &mut scenario,
            message_account,
            b"close me",
            INITIAL_MESSAGE_FEE_LAMPORTS
        )
        .observed
        .succeeded()
    );
    assert!(
        scenario
            .close_posted_message(&message_account)
            .observed
            .failed_with_log_line(WITHIN_RETENTION_WINDOW_ERROR_LOG)
    );
    scenario.advance_clock_seconds(MAINNET_RETENTION_PERIOD_SECONDS);
    assert!(
        scenario
            .close_posted_message(&message_account)
            .observed
            .succeeded()
    );
}

#[test]
fn signature_set_and_posted_vaa_close_only_after_the_retention_period() {
    let mut scenario = CoreScenario::initialized_with_guardians(NINETEEN_GUARDIANS);
    let vaa_body = external_vaa_body(&scenario, 1);
    let (signature_set, post) = scenario.post_vaa_signed_by_quorum(&vaa_body);
    assert!(post.observed.succeeded());
    assert!(
        scenario
            .close_signature_set_and_posted_vaa(&signature_set, &vaa_body)
            .observed
            .failed_with_log_line(WITHIN_RETENTION_WINDOW_ERROR_LOG)
    );
    scenario.advance_clock_seconds(MAINNET_RETENTION_PERIOD_SECONDS);
    assert!(
        scenario
            .close_signature_set_and_posted_vaa(&signature_set, &vaa_body)
            .observed
            .succeeded()
    );
}

#[test]
fn signatures_batched_in_one_precompile_instruction_reach_quorum() {
    let mut scenario = CoreScenario::initialized_with_guardians(NINETEEN_GUARDIANS);
    let vaa_body = external_vaa_body(&scenario, 1);
    let quorum_guardian_indexes: Vec<u8> = (0..scenario.quorum_signer_count()).collect();
    let signature_set = scenario.next_deterministic_address();
    for guardian_index_batch in quorum_guardian_indexes.chunks(7) {
        let batch = scenario.verify_guardian_signatures_in_one_instruction(
            &vaa_body,
            &signature_set,
            guardian_index_batch,
        );
        assert!(batch.observed.succeeded());
    }
    assert!(
        scenario
            .post_vaa(&vaa_body, &signature_set)
            .observed
            .succeeded()
    );
}

#[test]
fn message_payload_fits_up_to_the_cpi_account_growth_limit_and_one_byte_more_fails() {
    let mut scenario = CoreScenario::initialized_with_guardians(NINETEEN_GUARDIANS);
    let max_payload_len_bytes = MAX_CPI_CREATED_ACCOUNT_LEN_BYTES - POSTED_MESSAGE_HEADER_LEN_BYTES;
    for payload_len_bytes in [0, 1, max_payload_len_bytes] {
        let message_account = scenario.next_deterministic_address();
        let execution = post_reliable_message(
            &mut scenario,
            message_account,
            &vec![0xab; payload_len_bytes],
            INITIAL_MESSAGE_FEE_LAMPORTS,
        );
        assert!(
            execution.observed.succeeded(),
            "payload of {payload_len_bytes} bytes"
        );
    }
    let message_account = scenario.next_deterministic_address();
    let oversized = post_reliable_message(
        &mut scenario,
        message_account,
        &vec![0xab; max_payload_len_bytes + 1],
        INITIAL_MESSAGE_FEE_LAMPORTS,
    );
    let failed_to_reallocate_log = format!(
        "Program {} failed: Failed to reallocate account data",
        scenario.core.core_program_id()
    );
    assert!(
        oversized
            .observed
            .failed_with_log_line(&failed_to_reallocate_log)
    );
}
