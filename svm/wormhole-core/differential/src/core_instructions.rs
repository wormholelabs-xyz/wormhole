//! Hand-written from `solana/bridge/program/src/instructions.rs`, independent of the code under test.

use solana_address::Address;
use solana_instruction::{AccountMeta, Instruction};
use solana_sdk_ids::{bpf_loader_upgradeable, system_program, sysvar};

use crate::core_addresses::{
    bridge_config_address, emitter_sequence_address, event_authority_address,
    fee_collector_address, governance_claim_address, guardian_set_address, posted_vaa_address,
    program_data_address, upgrade_authority_address,
};
use crate::guardian_signing::{GuardianEthereumAddress, concat_guardian_addresses};
use crate::vaa_body::VaaBody;

pub const MAX_GUARDIAN_COUNT: usize = 19;
const ABSENT_SIGNATURE_POSITION: i8 = -1;

/// Signature position in the precompile instruction; `verify_signatures` reads it as `i8`.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct PrecompileSignaturePosition(i8);

impl TryFrom<u8> for PrecompileSignaturePosition {
    type Error = u8;

    fn try_from(position: u8) -> Result<Self, u8> {
        i8::try_from(position).map(Self).map_err(|_| position)
    }
}

/// Index `i` holds guardian `i`'s signature position.
pub type GuardianSignaturePositions = [Option<PrecompileSignaturePosition>; MAX_GUARDIAN_COUNT];

#[repr(u8)]
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum CoreInstructionTag {
    Initialize = 0,
    PostMessage = 1,
    PostVaa = 2,
    SetFees = 3,
    TransferFees = 4,
    UpgradeContract = 5,
    UpgradeGuardianSet = 6,
    VerifySignatures = 7,
    PostMessageUnreliable = 8,
    ClosePostedMessage = 9,
    CloseSignatureSetAndPostedVaa = 10,
}

#[repr(u8)]
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum MessageConsistencyLevel {
    Confirmed = 0,
    Finalized = 1,
}

fn borsh_vec_length(length: usize) -> [u8; 4] {
    u32::try_from(length)
        .expect("length fits in u32")
        .to_le_bytes()
}

pub fn initialize_instruction(
    core_program_id: &Address,
    payer: &Address,
    guardian_set_expiration_seconds: u32,
    message_fee_lamports: u64,
    initial_guardian_addresses: &[GuardianEthereumAddress],
) -> Instruction {
    let instruction_data = [
        &[CoreInstructionTag::Initialize as u8][..],
        &guardian_set_expiration_seconds.to_le_bytes(),
        &message_fee_lamports.to_le_bytes(),
        &borsh_vec_length(initial_guardian_addresses.len()),
        &concat_guardian_addresses(initial_guardian_addresses),
    ]
    .concat();
    Instruction::new_with_bytes(
        *core_program_id,
        &instruction_data,
        vec![
            AccountMeta::new(bridge_config_address(core_program_id), false),
            AccountMeta::new(guardian_set_address(core_program_id, 0), false),
            AccountMeta::new(fee_collector_address(core_program_id), false),
            AccountMeta::new(*payer, true),
            AccountMeta::new_readonly(sysvar::clock::ID, false),
            AccountMeta::new_readonly(sysvar::rent::ID, false),
            AccountMeta::new_readonly(system_program::ID, false),
        ],
    )
}

pub struct PostMessageRequest<'a> {
    pub payer: Address,
    pub emitter: Address,
    pub message_account: Address,
    pub nonce: u32,
    pub payload: &'a [u8],
    pub consistency_level: MessageConsistencyLevel,
}

fn post_message_with_tag(
    core_program_id: &Address,
    instruction_tag: CoreInstructionTag,
    request: &PostMessageRequest,
) -> Instruction {
    let instruction_data = [
        &[instruction_tag as u8][..],
        &request.nonce.to_le_bytes(),
        &borsh_vec_length(request.payload.len()),
        request.payload,
        &[request.consistency_level as u8],
    ]
    .concat();
    Instruction::new_with_bytes(
        *core_program_id,
        &instruction_data,
        vec![
            AccountMeta::new(bridge_config_address(core_program_id), false),
            AccountMeta::new(request.message_account, true),
            AccountMeta::new_readonly(request.emitter, true),
            AccountMeta::new(
                emitter_sequence_address(core_program_id, &request.emitter),
                false,
            ),
            AccountMeta::new(request.payer, true),
            AccountMeta::new(fee_collector_address(core_program_id), false),
            AccountMeta::new_readonly(sysvar::clock::ID, false),
            AccountMeta::new_readonly(sysvar::rent::ID, false),
            AccountMeta::new_readonly(system_program::ID, false),
        ],
    )
}

pub fn post_message_instruction(
    core_program_id: &Address,
    request: &PostMessageRequest,
) -> Instruction {
    post_message_with_tag(core_program_id, CoreInstructionTag::PostMessage, request)
}

pub fn post_message_unreliable_instruction(
    core_program_id: &Address,
    request: &PostMessageRequest,
) -> Instruction {
    post_message_with_tag(
        core_program_id,
        CoreInstructionTag::PostMessageUnreliable,
        request,
    )
}

pub fn verify_signatures_instruction(
    core_program_id: &Address,
    payer: &Address,
    guardian_set_index: u32,
    signature_set: &Address,
    signature_positions: &GuardianSignaturePositions,
) -> Instruction {
    let mut instruction_data = vec![CoreInstructionTag::VerifySignatures as u8];
    instruction_data.extend(signature_positions.iter().map(|position| match position {
        Some(PrecompileSignaturePosition(position)) => position.cast_unsigned(),
        None => ABSENT_SIGNATURE_POSITION.cast_unsigned(),
    }));
    Instruction::new_with_bytes(
        *core_program_id,
        &instruction_data,
        vec![
            AccountMeta::new(*payer, true),
            AccountMeta::new_readonly(
                guardian_set_address(core_program_id, guardian_set_index),
                false,
            ),
            AccountMeta::new(*signature_set, true),
            AccountMeta::new_readonly(sysvar::instructions::ID, false),
            AccountMeta::new_readonly(sysvar::rent::ID, false),
            AccountMeta::new_readonly(system_program::ID, false),
        ],
    )
}

pub fn post_vaa_instruction(
    core_program_id: &Address,
    payer: &Address,
    signature_set: &Address,
    guardian_set_index: u32,
    vaa_body: &VaaBody,
) -> Instruction {
    let instruction_data = [
        &[CoreInstructionTag::PostVaa as u8][..],
        &vaa_body.encode_post_vaa_data(guardian_set_index),
    ]
    .concat();
    Instruction::new_with_bytes(
        *core_program_id,
        &instruction_data,
        vec![
            AccountMeta::new_readonly(
                guardian_set_address(core_program_id, guardian_set_index),
                false,
            ),
            AccountMeta::new_readonly(bridge_config_address(core_program_id), false),
            AccountMeta::new_readonly(*signature_set, false),
            AccountMeta::new(
                posted_vaa_address(core_program_id, &vaa_body.body_hash()),
                false,
            ),
            AccountMeta::new(*payer, true),
            AccountMeta::new_readonly(sysvar::clock::ID, false),
            AccountMeta::new_readonly(sysvar::rent::ID, false),
            AccountMeta::new_readonly(system_program::ID, false),
        ],
    )
}

pub struct GovernanceVaaAccounts {
    pub posted_vaa: Address,
    pub claim: Address,
}

impl GovernanceVaaAccounts {
    pub fn for_vaa(core_program_id: &Address, vaa_body: &VaaBody) -> Self {
        Self {
            posted_vaa: posted_vaa_address(core_program_id, &vaa_body.body_hash()),
            claim: governance_claim_address(
                core_program_id,
                &vaa_body.emitter_address,
                vaa_body.emitter_chain,
                vaa_body.sequence,
            ),
        }
    }
}

pub fn upgrade_guardian_set_instruction(
    core_program_id: &Address,
    payer: &Address,
    governance_vaa: &GovernanceVaaAccounts,
    old_guardian_set_index: u32,
    new_guardian_set_index: u32,
) -> Instruction {
    Instruction::new_with_bytes(
        *core_program_id,
        &[CoreInstructionTag::UpgradeGuardianSet as u8],
        vec![
            AccountMeta::new(*payer, true),
            AccountMeta::new(bridge_config_address(core_program_id), false),
            AccountMeta::new_readonly(governance_vaa.posted_vaa, false),
            AccountMeta::new(governance_vaa.claim, false),
            AccountMeta::new(
                guardian_set_address(core_program_id, old_guardian_set_index),
                false,
            ),
            AccountMeta::new(
                guardian_set_address(core_program_id, new_guardian_set_index),
                false,
            ),
            AccountMeta::new_readonly(system_program::ID, false),
        ],
    )
}

pub fn set_fees_instruction(
    core_program_id: &Address,
    payer: &Address,
    governance_vaa: &GovernanceVaaAccounts,
) -> Instruction {
    Instruction::new_with_bytes(
        *core_program_id,
        &[CoreInstructionTag::SetFees as u8],
        vec![
            AccountMeta::new(*payer, true),
            AccountMeta::new(bridge_config_address(core_program_id), false),
            AccountMeta::new_readonly(governance_vaa.posted_vaa, false),
            AccountMeta::new(governance_vaa.claim, false),
            AccountMeta::new_readonly(system_program::ID, false),
        ],
    )
}

pub fn transfer_fees_instruction(
    core_program_id: &Address,
    payer: &Address,
    governance_vaa: &GovernanceVaaAccounts,
    fee_recipient: &Address,
) -> Instruction {
    Instruction::new_with_bytes(
        *core_program_id,
        &[CoreInstructionTag::TransferFees as u8],
        vec![
            AccountMeta::new(*payer, true),
            AccountMeta::new(bridge_config_address(core_program_id), false),
            AccountMeta::new_readonly(governance_vaa.posted_vaa, false),
            AccountMeta::new(governance_vaa.claim, false),
            AccountMeta::new(fee_collector_address(core_program_id), false),
            AccountMeta::new(*fee_recipient, false),
            AccountMeta::new_readonly(sysvar::rent::ID, false),
            AccountMeta::new_readonly(system_program::ID, false),
        ],
    )
}

pub fn upgrade_contract_instruction(
    core_program_id: &Address,
    payer: &Address,
    governance_vaa: &GovernanceVaaAccounts,
    new_program_buffer: &Address,
    spill: &Address,
) -> Instruction {
    Instruction::new_with_bytes(
        *core_program_id,
        &[CoreInstructionTag::UpgradeContract as u8],
        vec![
            AccountMeta::new(*payer, true),
            AccountMeta::new(bridge_config_address(core_program_id), false),
            AccountMeta::new_readonly(governance_vaa.posted_vaa, false),
            AccountMeta::new(governance_vaa.claim, false),
            AccountMeta::new_readonly(upgrade_authority_address(core_program_id), false),
            AccountMeta::new(*spill, false),
            AccountMeta::new(*new_program_buffer, false),
            AccountMeta::new(program_data_address(core_program_id), false),
            AccountMeta::new(*core_program_id, false),
            AccountMeta::new_readonly(sysvar::rent::ID, false),
            AccountMeta::new_readonly(sysvar::clock::ID, false),
            AccountMeta::new_readonly(bpf_loader_upgradeable::ID, false),
            AccountMeta::new_readonly(system_program::ID, false),
        ],
    )
}

pub fn close_posted_message_instruction(
    core_program_id: &Address,
    message_account: &Address,
) -> Instruction {
    Instruction::new_with_bytes(
        *core_program_id,
        &[CoreInstructionTag::ClosePostedMessage as u8],
        vec![
            AccountMeta::new(bridge_config_address(core_program_id), false),
            AccountMeta::new(*message_account, false),
            AccountMeta::new(fee_collector_address(core_program_id), false),
            AccountMeta::new_readonly(sysvar::clock::ID, false),
            AccountMeta::new_readonly(event_authority_address(core_program_id), false),
            AccountMeta::new_readonly(*core_program_id, false),
        ],
    )
}

pub fn close_signature_set_and_posted_vaa_instruction(
    core_program_id: &Address,
    signature_set: &Address,
    posted_vaa: &Address,
    guardian_set_index: u32,
) -> Instruction {
    Instruction::new_with_bytes(
        *core_program_id,
        &[CoreInstructionTag::CloseSignatureSetAndPostedVaa as u8],
        vec![
            AccountMeta::new(bridge_config_address(core_program_id), false),
            AccountMeta::new(*signature_set, false),
            AccountMeta::new(*posted_vaa, false),
            AccountMeta::new_readonly(
                guardian_set_address(core_program_id, guardian_set_index),
                false,
            ),
            AccountMeta::new(fee_collector_address(core_program_id), false),
            AccountMeta::new_readonly(sysvar::clock::ID, false),
        ],
    )
}

const SYSTEM_TRANSFER_INSTRUCTION_TAG: u32 = 2;

pub fn system_transfer_instruction(
    sender: &Address,
    recipient: &Address,
    amount_lamports: u64,
) -> Instruction {
    let instruction_data = [
        &SYSTEM_TRANSFER_INSTRUCTION_TAG.to_le_bytes()[..],
        &amount_lamports.to_le_bytes(),
    ]
    .concat();
    Instruction::new_with_bytes(
        system_program::ID,
        &instruction_data,
        vec![
            AccountMeta::new(*sender, true),
            AccountMeta::new(*recipient, false),
        ],
    )
}
