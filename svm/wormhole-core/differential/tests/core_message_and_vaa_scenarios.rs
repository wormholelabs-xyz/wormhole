use solana_address::Address;
use wormhole_core_differential::{
    core_addresses::fee_collector_address,
    core_instructions::{
        MessageConsistencyLevel, PostMessageRequest, post_message_instruction,
        post_message_unreliable_instruction, system_transfer_instruction,
    },
    core_scenarios::{
        CoreScenario, INITIAL_MESSAGE_FEE_LAMPORTS, SCENARIO_START_UNIX_TIMESTAMP_SECONDS,
    },
    differential_execution::ComparedExecution,
    guardian_signing::GuardianSigningKey,
    vaa_body::VaaBody,
};

const NINETEEN_GUARDIANS: u8 = 19;
const QUORUM_OF_NINETEEN: u8 = 13;
const EXTERNAL_EMITTER_CHAIN: u16 = 2;

const INSUFFICIENT_FEES_ERROR_LOG: &str = "Program log: Error: Custom(2)";
const POST_VAA_CONSENSUS_FAILED_ERROR_LOG: &str = "Program log: Error: Custom(13)";
const INVALID_PAYLOAD_LENGTH_ERROR_LOG: &str = "Program log: Error: Custom(18)";
const POSTED_MESSAGE_MAGIC_MISMATCH_ERROR_LOG: &str = "Program log: Error: IoError(Custom { kind: InvalidData, error: \"Magic mismatch. Expected [109, 115, 117] but got [109, 115, 103]\" })";
const VERIFY_SIGNATURES_INVALID_ARGUMENT_ERROR_LOG: &str =
    "Program log: Error: ProgramError(InvalidArgument)";

#[derive(Clone, Copy)]
enum MessageReliability {
    Reliable,
    Unreliable,
}

fn post_message_paying_fee(
    scenario: &mut CoreScenario,
    message_account: Address,
    emitter: Address,
    payload: &[u8],
    message_reliability: MessageReliability,
    paid_fee_lamports: u64,
) -> ComparedExecution {
    let core_program_id = scenario.core.core_program_id();
    let request = PostMessageRequest {
        payer: scenario.payer,
        emitter,
        message_account,
        nonce: 7,
        payload,
        consistency_level: MessageConsistencyLevel::Finalized,
    };
    let post_message = match message_reliability {
        MessageReliability::Reliable => post_message_instruction(&core_program_id, &request),
        MessageReliability::Unreliable => {
            post_message_unreliable_instruction(&core_program_id, &request)
        }
    };
    let pay_fee = system_transfer_instruction(
        &scenario.payer,
        &fee_collector_address(&core_program_id),
        paid_fee_lamports,
    );
    scenario.execute(&[pay_fee, post_message])
}

fn external_vaa_body(sequence: u64, payload: &[u8]) -> VaaBody {
    VaaBody {
        timestamp_seconds: u32::try_from(SCENARIO_START_UNIX_TIMESTAMP_SECONDS)
            .expect("timestamp fits in u32"),
        nonce: 3,
        emitter_chain: EXTERNAL_EMITTER_CHAIN,
        emitter_address: [0x42; 32],
        sequence,
        consistency_level: 1,
        payload: payload.to_vec(),
    }
}

#[test]
fn reliable_messages_post_and_increment_the_emitter_sequence() {
    let mut scenario = CoreScenario::initialized_with_guardians(NINETEEN_GUARDIANS);
    let emitter = scenario.next_deterministic_address();
    for payload in [&b"first"[..], &[0u8; 0], &[0xff; 900]] {
        let message_account = scenario.next_deterministic_address();
        let execution = post_message_paying_fee(
            &mut scenario,
            message_account,
            emitter,
            payload,
            MessageReliability::Reliable,
            INITIAL_MESSAGE_FEE_LAMPORTS,
        );
        assert!(execution.observed.succeeded());
    }
}

#[test]
fn reliable_message_without_the_fee_is_rejected() {
    let mut scenario = CoreScenario::initialized_with_guardians(NINETEEN_GUARDIANS);
    let emitter = scenario.next_deterministic_address();
    let message_account = scenario.next_deterministic_address();
    let execution = post_message_paying_fee(
        &mut scenario,
        message_account,
        emitter,
        b"underpaid",
        MessageReliability::Reliable,
        INITIAL_MESSAGE_FEE_LAMPORTS - 1,
    );
    assert!(
        execution
            .observed
            .failed_with_log_line(INSUFFICIENT_FEES_ERROR_LOG)
    );
}

#[test]
fn unreliable_message_account_can_be_reused_with_a_payload_of_the_same_size() {
    let mut scenario = CoreScenario::initialized_with_guardians(NINETEEN_GUARDIANS);
    let emitter = scenario.next_deterministic_address();
    let message_account = scenario.next_deterministic_address();
    for payload in [&b"same size one"[..], b"same size two"] {
        let execution = post_message_paying_fee(
            &mut scenario,
            message_account,
            emitter,
            payload,
            MessageReliability::Unreliable,
            INITIAL_MESSAGE_FEE_LAMPORTS,
        );
        assert!(execution.observed.succeeded());
    }
    let different_size = post_message_paying_fee(
        &mut scenario,
        message_account,
        emitter,
        b"longer payload",
        MessageReliability::Unreliable,
        INITIAL_MESSAGE_FEE_LAMPORTS,
    );
    assert!(
        different_size
            .observed
            .failed_with_log_line(INVALID_PAYLOAD_LENGTH_ERROR_LOG)
    );
}

#[test]
fn unreliable_message_cannot_overwrite_a_reliable_message() {
    let mut scenario = CoreScenario::initialized_with_guardians(NINETEEN_GUARDIANS);
    let emitter = scenario.next_deterministic_address();
    let message_account = scenario.next_deterministic_address();
    let reliable = post_message_paying_fee(
        &mut scenario,
        message_account,
        emitter,
        b"reliable",
        MessageReliability::Reliable,
        INITIAL_MESSAGE_FEE_LAMPORTS,
    );
    assert!(reliable.observed.succeeded());
    let overwrite = post_message_paying_fee(
        &mut scenario,
        message_account,
        emitter,
        b"reliable",
        MessageReliability::Unreliable,
        INITIAL_MESSAGE_FEE_LAMPORTS,
    );
    assert!(
        overwrite
            .observed
            .failed_with_log_line(POSTED_MESSAGE_MAGIC_MISMATCH_ERROR_LOG)
    );
}

#[test]
fn vaa_with_quorum_posts_and_reposting_is_idempotent() {
    let mut scenario = CoreScenario::initialized_with_guardians(NINETEEN_GUARDIANS);
    let vaa_body = external_vaa_body(11, b"quorum payload");
    let (signature_set, first_post) =
        scenario.post_vaa_signed_by_first_guardians(&vaa_body, QUORUM_OF_NINETEEN);
    assert!(first_post.observed.succeeded());
    let second_post = scenario.post_vaa(&vaa_body, &signature_set);
    assert!(second_post.observed.succeeded());
}

#[test]
fn vaa_one_signature_below_quorum_is_rejected() {
    let mut scenario = CoreScenario::initialized_with_guardians(NINETEEN_GUARDIANS);
    let vaa_body = external_vaa_body(12, b"below quorum");
    let (_, post) = scenario.post_vaa_signed_by_first_guardians(&vaa_body, QUORUM_OF_NINETEEN - 1);
    assert!(
        post.observed
            .failed_with_log_line(POST_VAA_CONSENSUS_FAILED_ERROR_LOG)
    );
}

#[test]
fn signature_from_a_key_outside_the_guardian_set_is_rejected() {
    let mut scenario = CoreScenario::initialized_with_guardians(NINETEEN_GUARDIANS);
    let vaa_body = external_vaa_body(13, b"wrong signer");
    let impostor_keys = (100..100 + NINETEEN_GUARDIANS)
        .map(GuardianSigningKey::for_guardian_index)
        .collect();
    scenario.replace_guardian_signing_keys(impostor_keys);
    let (_, signature_executions) = scenario.verify_guardian_signatures(&vaa_body, &[0]);
    assert!(
        signature_executions[0]
            .observed
            .failed_with_log_line(VERIFY_SIGNATURES_INVALID_ARGUMENT_ERROR_LOG)
    );
}
