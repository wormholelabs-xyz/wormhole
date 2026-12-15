use solana_address::Address;
use wormhole_core_differential::{
    core_binaries::{is_sbpf_v3_elf, read_candidate_core_elf, read_mainnet_core_v0_elf},
    core_instructions::upgrade_contract_instruction,
    core_scenarios::CoreScenario,
    differential_execution::ComparedExecution,
    governance_payloads::{GovernanceTargetChain, upgrade_contract_payload},
};

const NINETEEN_GUARDIANS: u8 = 19;
const LOADER_V3_INVALID_ACCOUNT_DATA_LOG: &str = "Program BPFLoaderUpgradeab1e11111111111111111111111 failed: invalid account data for instruction";

fn upgrade_core_through_governance(new_program_elf: &[u8]) -> ComparedExecution {
    let mut scenario = CoreScenario::initialized_with_guardians(NINETEEN_GUARDIANS);
    let program_buffer = scenario.deploy_core_as_upgradeable_with_buffer(new_program_elf);
    let spill = Address::new_from_array([0x5f; 32]);
    scenario.fund_system_account(spill);
    let governance_vaa = scenario.post_governance_vaa(
        1,
        upgrade_contract_payload(GovernanceTargetChain::Solana, &program_buffer.to_bytes()),
    );
    scenario.execute(&[upgrade_contract_instruction(
        &scenario.core.core_program_id(),
        &scenario.payer,
        &governance_vaa,
        &program_buffer,
        &spill,
    )])
}

#[test]
fn contract_upgrade_to_an_sbpf_v0_buffer_is_rejected() {
    let upgrade = upgrade_core_through_governance(&read_mainnet_core_v0_elf());
    assert!(
        upgrade
            .observed
            .failed_with_log_line(LOADER_V3_INVALID_ACCOUNT_DATA_LOG)
    );
}

#[test]
#[ignore = "needs WORMHOLE_CORE_CANDIDATE_ELF set to an SBPF v3 build"]
fn contract_upgrade_to_the_sbpf_v3_candidate_succeeds() {
    let new_program_elf = read_candidate_core_elf();
    assert!(is_sbpf_v3_elf(&new_program_elf), "candidate is not SBPF v3");
    assert!(
        upgrade_core_through_governance(&new_program_elf)
            .observed
            .succeeded()
    );
}
