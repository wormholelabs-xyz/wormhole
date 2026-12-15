use crate::core_addresses::SOLANA_CHAIN_ID;
use crate::guardian_signing::{GuardianEthereumAddress, concat_guardian_addresses};

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum GovernanceTargetChain {
    AllChains,
    Solana,
}

impl GovernanceTargetChain {
    fn wormhole_chain_id(self) -> u16 {
        match self {
            Self::AllChains => 0,
            Self::Solana => SOLANA_CHAIN_ID,
        }
    }
}

#[repr(u8)]
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum CoreGovernanceAction {
    UpgradeContract = 1,
    UpgradeGuardianSet = 2,
    SetMessageFee = 3,
    TransferFees = 4,
}

fn core_module_bytes() -> [u8; 32] {
    let mut module_bytes = [0u8; 32];
    module_bytes[28..].copy_from_slice(b"Core");
    module_bytes
}

fn governance_header(action: CoreGovernanceAction, target_chain: GovernanceTargetChain) -> Vec<u8> {
    [
        &core_module_bytes()[..],
        &[action as u8],
        &target_chain.wormhole_chain_id().to_be_bytes(),
    ]
    .concat()
}

fn u64_as_u256_big_endian(amount: u64) -> [u8; 32] {
    let mut amount_bytes = [0u8; 32];
    amount_bytes[24..].copy_from_slice(&amount.to_be_bytes());
    amount_bytes
}

pub fn upgrade_contract_payload(
    target_chain: GovernanceTargetChain,
    new_program_buffer: &[u8; 32],
) -> Vec<u8> {
    [
        governance_header(CoreGovernanceAction::UpgradeContract, target_chain),
        new_program_buffer.to_vec(),
    ]
    .concat()
}

pub fn upgrade_guardian_set_payload(
    target_chain: GovernanceTargetChain,
    new_guardian_set_index: u32,
    new_guardian_addresses: &[GuardianEthereumAddress],
) -> Vec<u8> {
    let guardian_count = u8::try_from(new_guardian_addresses.len()).expect("at most 255 guardians");
    [
        governance_header(CoreGovernanceAction::UpgradeGuardianSet, target_chain),
        new_guardian_set_index.to_be_bytes().to_vec(),
        vec![guardian_count],
        concat_guardian_addresses(new_guardian_addresses),
    ]
    .concat()
}

pub fn set_message_fee_payload(
    target_chain: GovernanceTargetChain,
    message_fee_lamports: u64,
) -> Vec<u8> {
    [
        governance_header(CoreGovernanceAction::SetMessageFee, target_chain),
        u64_as_u256_big_endian(message_fee_lamports).to_vec(),
    ]
    .concat()
}

pub fn transfer_fees_payload(
    target_chain: GovernanceTargetChain,
    amount_lamports: u64,
    fee_recipient: &[u8; 32],
) -> Vec<u8> {
    [
        governance_header(CoreGovernanceAction::TransferFees, target_chain),
        u64_as_u256_big_endian(amount_lamports).to_vec(),
        fee_recipient.to_vec(),
    ]
    .concat()
}
