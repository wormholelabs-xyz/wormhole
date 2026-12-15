use solana_address::Address;

pub const MAINNET_CORE_PROGRAM_ID: Address =
    Address::from_str_const("worm2ZoG2kUd4vFXhvjh93UUH596ayRfgQ2MgjNMTth");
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
