use solana_address::Address;

pub const MAINNET_CORE_PROGRAM_ID: Address =
    Address::from_str_const("worm2ZoG2kUd4vFXhvjh93UUH596ayRfgQ2MgjNMTth");
pub const SOLANA_CHAIN_ID: u16 = 1;
pub const GOVERNANCE_EMITTER_CHAIN: u16 = 1;
/// `EMITTER_ADDRESS` build value `11111111111111111111111111111115`.
pub const GOVERNANCE_EMITTER_ADDRESS: [u8; 32] = {
    let mut emitter_address = [0u8; 32];
    emitter_address[31] = 4;
    emitter_address
};

fn derive_core_address(core_program_id: &Address, seeds: &[&[u8]]) -> Address {
    Address::find_program_address(seeds, core_program_id).0
}

pub fn bridge_config_address(core_program_id: &Address) -> Address {
    derive_core_address(core_program_id, &[b"Bridge"])
}

pub fn guardian_set_address(core_program_id: &Address, guardian_set_index: u32) -> Address {
    derive_core_address(
        core_program_id,
        &[b"GuardianSet", &guardian_set_index.to_be_bytes()],
    )
}

pub fn fee_collector_address(core_program_id: &Address) -> Address {
    derive_core_address(core_program_id, &[b"fee_collector"])
}

pub fn emitter_sequence_address(core_program_id: &Address, emitter: &Address) -> Address {
    derive_core_address(core_program_id, &[b"Sequence", emitter.as_ref()])
}

pub fn posted_vaa_address(core_program_id: &Address, vaa_body_hash: &[u8; 32]) -> Address {
    derive_core_address(core_program_id, &[b"PostedVAA", vaa_body_hash])
}

pub fn governance_claim_address(
    core_program_id: &Address,
    emitter_address: &[u8; 32],
    emitter_chain: u16,
    sequence: u64,
) -> Address {
    derive_core_address(
        core_program_id,
        &[
            emitter_address,
            &emitter_chain.to_be_bytes(),
            &sequence.to_be_bytes(),
        ],
    )
}

pub fn event_authority_address(core_program_id: &Address) -> Address {
    derive_core_address(core_program_id, &[b"__event_authority"])
}

pub fn upgrade_authority_address(core_program_id: &Address) -> Address {
    derive_core_address(core_program_id, &[b"upgrade"])
}

pub fn program_data_address(core_program_id: &Address) -> Address {
    Address::find_program_address(
        &[core_program_id.as_ref()],
        &solana_sdk_ids::bpf_loader_upgradeable::ID,
    )
    .0
}
