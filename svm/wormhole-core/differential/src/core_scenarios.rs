use solana_account::Account;
use solana_address::Address;
use solana_instruction::Instruction;
use solana_rent::Rent;
use solana_sdk_ids::{bpf_loader_upgradeable, system_program};

use crate::core_addresses::{
    GOVERNANCE_EMITTER_ADDRESS, GOVERNANCE_EMITTER_CHAIN, posted_vaa_address, program_data_address,
    upgrade_authority_address,
};
use crate::core_binaries::read_mainnet_core_v0_elf;
use crate::core_instructions::{
    GovernanceVaaAccounts, GuardianSignaturePositions, MAX_GUARDIAN_COUNT,
    PrecompileSignaturePosition, close_posted_message_instruction,
    close_signature_set_and_posted_vaa_instruction, initialize_instruction, post_vaa_instruction,
    upgrade_guardian_set_instruction, verify_signatures_instruction,
};
use crate::differential_execution::{ComparedExecution, DifferentialCore, LedgerAccounts};
use crate::governance_payloads::{GovernanceTargetChain, upgrade_guardian_set_payload};
use crate::guardian_signing::{
    GuardianEthereumAddress, GuardianSigningKey, PrecompileSignature,
    secp256k1_precompile_instruction,
};
use crate::vaa_body::VaaBody;

pub const SCENARIO_START_UNIX_TIMESTAMP_SECONDS: i64 = 1_765_000_000;
pub const GUARDIAN_SET_EXPIRATION_SECONDS: u32 = 86_400;
pub const INITIAL_MESSAGE_FEE_LAMPORTS: u64 = 100;
pub const FUNDED_ACCOUNT_LAMPORTS: u64 = 1_000_000_000_000;
/// `RETENTION_PERIOD` of the mainnet build.
pub const MAINNET_RETENTION_PERIOD_SECONDS: i64 = 30 * 24 * 60 * 60;

/// `verify_signatures` reads the precompile at its own index minus one.
fn guardian_signature_verification_instructions(
    precompile_signatures: &[PrecompileSignature],
    body_hash: &[u8],
    verify_signatures: impl FnOnce() -> Instruction,
) -> [Instruction; 2] {
    const PRECOMPILE_INSTRUCTION_INDEX: u8 = 0;
    [
        secp256k1_precompile_instruction(
            precompile_signatures,
            body_hash,
            PRECOMPILE_INSTRUCTION_INDEX,
        ),
        verify_signatures(),
    ]
}

/// Bincode `UpgradeableLoaderState` variant indexes.
const LOADER_V3_BUFFER_STATE: u32 = 1;
const LOADER_V3_PROGRAM_STATE: u32 = 2;
const LOADER_V3_PROGRAM_DATA_STATE: u32 = 3;

fn loader_v3_buffer_metadata(authority: &Address) -> Vec<u8> {
    [
        &LOADER_V3_BUFFER_STATE.to_le_bytes()[..],
        &[1],
        authority.as_ref(),
    ]
    .concat()
}

fn loader_v3_program_state(program_data: &Address) -> Vec<u8> {
    [
        &LOADER_V3_PROGRAM_STATE.to_le_bytes()[..],
        program_data.as_ref(),
    ]
    .concat()
}

fn loader_v3_program_data_metadata(deployment_slot: u64, upgrade_authority: &Address) -> Vec<u8> {
    [
        &LOADER_V3_PROGRAM_DATA_STATE.to_le_bytes()[..],
        &deployment_slot.to_le_bytes(),
        &[1],
        upgrade_authority.as_ref(),
    ]
    .concat()
}

fn rent_exempt_loader_v3_account(account_data: Vec<u8>, executable: bool) -> Account {
    Account {
        lamports: Rent::default().minimum_balance(account_data.len()),
        data: account_data,
        owner: bpf_loader_upgradeable::ID,
        executable,
        rent_epoch: u64::MAX,
    }
}

pub struct CoreScenario {
    pub core: DifferentialCore,
    pub ledger: LedgerAccounts,
    pub payer: Address,
    guardian_signing_keys: Vec<GuardianSigningKey>,
    current_guardian_set_index: u32,
    next_address_seed: u64,
}

impl CoreScenario {
    pub fn initialized_with_guardians(guardian_count: u8) -> Self {
        let mut core = DifferentialCore::mainnet_reference_against_candidate();
        core.set_clock_unix_timestamp_seconds(SCENARIO_START_UNIX_TIMESTAMP_SECONDS);
        let mut scenario = Self {
            core,
            ledger: LedgerAccounts::default(),
            payer: Address::new_from_array([0xaa; 32]),
            guardian_signing_keys: (0..guardian_count)
                .map(GuardianSigningKey::for_guardian_index)
                .collect(),
            current_guardian_set_index: 0,
            next_address_seed: 1,
        };
        scenario.fund_system_account(scenario.payer);
        let initialize = initialize_instruction(
            &scenario.core.core_program_id(),
            &scenario.payer,
            GUARDIAN_SET_EXPIRATION_SECONDS,
            INITIAL_MESSAGE_FEE_LAMPORTS,
            &scenario.guardian_addresses(),
        );
        let initialize_execution = scenario.execute(&[initialize]);
        assert!(initialize_execution.observed.succeeded());
        scenario
    }

    pub fn guardian_addresses(&self) -> Vec<GuardianEthereumAddress> {
        self.guardian_signing_keys
            .iter()
            .map(GuardianSigningKey::ethereum_address)
            .collect()
    }

    pub fn quorum_signer_count(&self) -> u8 {
        let guardian_count =
            u8::try_from(self.guardian_signing_keys.len()).expect("at most 19 guardians");
        guardian_count * 2 / 3 + 1
    }

    pub fn clock_unix_timestamp_seconds_u32(&self) -> u32 {
        u32::try_from(self.core.clock_unix_timestamp_seconds()).expect("timestamp fits in u32")
    }

    pub fn advance_clock_seconds(&mut self, elapsed_seconds: i64) {
        let advanced_unix_timestamp_seconds =
            self.core.clock_unix_timestamp_seconds() + elapsed_seconds;
        self.core
            .set_clock_unix_timestamp_seconds(advanced_unix_timestamp_seconds);
    }

    pub fn select_guardian_set(
        &mut self,
        guardian_set_index: u32,
        guardian_signing_keys: Vec<GuardianSigningKey>,
    ) {
        self.current_guardian_set_index = guardian_set_index;
        self.guardian_signing_keys = guardian_signing_keys;
    }

    pub fn replace_guardian_signing_keys(
        &mut self,
        guardian_signing_keys: Vec<GuardianSigningKey>,
    ) {
        self.guardian_signing_keys = guardian_signing_keys;
    }

    pub fn next_deterministic_address(&mut self) -> Address {
        let mut address_bytes = [0u8; 32];
        address_bytes[..8].copy_from_slice(&self.next_address_seed.to_le_bytes());
        address_bytes[31] = 0x77;
        self.next_address_seed += 1;
        Address::new_from_array(address_bytes)
    }

    pub fn fund_system_account(&mut self, address: Address) {
        self.ledger.insert(
            address,
            Account::empty(FUNDED_ACCOUNT_LAMPORTS, &system_program::ID),
        );
    }

    pub fn execute(&mut self, instructions: &[Instruction]) -> ComparedExecution {
        let payer = self.payer;
        self.core
            .execute_transaction(instructions, &payer, &mut self.ledger)
    }

    /// One `verify_signatures` transaction per guardian, as the current client does.
    pub fn verify_guardian_signatures(
        &mut self,
        vaa_body: &VaaBody,
        signing_guardian_indexes: &[u8],
    ) -> (Address, Vec<ComparedExecution>) {
        let signature_set = self.next_deterministic_address();
        let executions = signing_guardian_indexes
            .iter()
            .map(|guardian_index| {
                self.verify_guardian_signatures_in_one_instruction(
                    vaa_body,
                    &signature_set,
                    std::slice::from_ref(guardian_index),
                )
            })
            .collect();
        (signature_set, executions)
    }

    pub fn verify_guardian_signatures_in_one_instruction(
        &mut self,
        vaa_body: &VaaBody,
        signature_set: &Address,
        signing_guardian_indexes: &[u8],
    ) -> ComparedExecution {
        let body_hash = vaa_body.body_hash();
        let mut signature_positions: GuardianSignaturePositions = [None; MAX_GUARDIAN_COUNT];
        let precompile_signatures: Vec<PrecompileSignature> = signing_guardian_indexes
            .iter()
            .zip(0u8..)
            .map(|(&guardian_index, signature_position)| {
                signature_positions[usize::from(guardian_index)] = Some(
                    PrecompileSignaturePosition::try_from(signature_position)
                        .expect("at most 19 signatures"),
                );
                let signing_key = &self.guardian_signing_keys[usize::from(guardian_index)];
                PrecompileSignature {
                    signer_ethereum_address: signing_key.ethereum_address(),
                    recoverable_signature: signing_key.sign_precompile_message(&body_hash),
                }
            })
            .collect();
        let instructions = guardian_signature_verification_instructions(
            &precompile_signatures,
            &body_hash,
            || {
                verify_signatures_instruction(
                    &self.core.core_program_id(),
                    &self.payer,
                    self.current_guardian_set_index,
                    signature_set,
                    &signature_positions,
                )
            },
        );
        self.execute(&instructions)
    }

    pub fn post_vaa(&mut self, vaa_body: &VaaBody, signature_set: &Address) -> ComparedExecution {
        let post_vaa = post_vaa_instruction(
            &self.core.core_program_id(),
            &self.payer,
            signature_set,
            self.current_guardian_set_index,
            vaa_body,
        );
        self.execute(&[post_vaa])
    }

    pub fn post_vaa_signed_by_first_guardians(
        &mut self,
        vaa_body: &VaaBody,
        signer_count: u8,
    ) -> (Address, ComparedExecution) {
        let signing_guardian_indexes: Vec<u8> = (0..signer_count).collect();
        let (signature_set, signature_executions) =
            self.verify_guardian_signatures(vaa_body, &signing_guardian_indexes);
        for signature_execution in &signature_executions {
            assert!(signature_execution.observed.succeeded());
        }
        let post_vaa_execution = self.post_vaa(vaa_body, &signature_set);
        (signature_set, post_vaa_execution)
    }

    pub fn post_vaa_signed_by_quorum(
        &mut self,
        vaa_body: &VaaBody,
    ) -> (Address, ComparedExecution) {
        let quorum_signer_count = self.quorum_signer_count();
        self.post_vaa_signed_by_first_guardians(vaa_body, quorum_signer_count)
    }

    pub fn governance_vaa_body(&self, sequence: u64, payload: Vec<u8>) -> VaaBody {
        VaaBody {
            timestamp_seconds: self.clock_unix_timestamp_seconds_u32(),
            nonce: 0,
            emitter_chain: GOVERNANCE_EMITTER_CHAIN,
            emitter_address: GOVERNANCE_EMITTER_ADDRESS,
            sequence,
            consistency_level: 0,
            payload,
        }
    }

    pub fn post_vaa_body_with_quorum(&mut self, vaa_body: &VaaBody) -> GovernanceVaaAccounts {
        let (_, post_vaa_execution) = self.post_vaa_signed_by_quorum(vaa_body);
        assert!(post_vaa_execution.observed.succeeded());
        GovernanceVaaAccounts::for_vaa(&self.core.core_program_id(), vaa_body)
    }

    pub fn post_governance_vaa(
        &mut self,
        sequence: u64,
        payload: Vec<u8>,
    ) -> GovernanceVaaAccounts {
        let vaa_body = self.governance_vaa_body(sequence, payload);
        self.post_vaa_body_with_quorum(&vaa_body)
    }

    /// On success, later signatures come from the new set.
    pub fn upgrade_guardian_set(
        &mut self,
        new_guardian_signing_keys: Vec<GuardianSigningKey>,
    ) -> ComparedExecution {
        let old_guardian_set_index = self.current_guardian_set_index;
        let new_guardian_set_index = old_guardian_set_index + 1;
        let new_guardian_addresses: Vec<GuardianEthereumAddress> = new_guardian_signing_keys
            .iter()
            .map(GuardianSigningKey::ethereum_address)
            .collect();
        let governance_vaa = self.post_governance_vaa(
            u64::from(new_guardian_set_index),
            upgrade_guardian_set_payload(
                GovernanceTargetChain::AllChains,
                new_guardian_set_index,
                &new_guardian_addresses,
            ),
        );
        let upgrade = upgrade_guardian_set_instruction(
            &self.core.core_program_id(),
            &self.payer,
            &governance_vaa,
            old_guardian_set_index,
            new_guardian_set_index,
        );
        let execution = self.execute(&[upgrade]);
        if execution.observed.succeeded() {
            self.select_guardian_set(new_guardian_set_index, new_guardian_signing_keys);
        }
        execution
    }

    /// The core as a loader-v3 program running the mainnet binary, plus a buffer holding
    /// `new_program_elf`; both are under the core's upgrade authority. Returns the buffer.
    pub fn deploy_core_as_upgradeable_with_buffer(&mut self, new_program_elf: &[u8]) -> Address {
        const DEPLOYMENT_SLOT: u64 = 0;
        let core_program_id = self.core.core_program_id();
        let upgrade_authority = upgrade_authority_address(&core_program_id);
        let program_data = program_data_address(&core_program_id);
        self.ledger.insert(
            core_program_id,
            rent_exempt_loader_v3_account(loader_v3_program_state(&program_data), true),
        );
        self.ledger.insert(
            program_data,
            rent_exempt_loader_v3_account(
                [
                    loader_v3_program_data_metadata(DEPLOYMENT_SLOT, &upgrade_authority),
                    read_mainnet_core_v0_elf(),
                ]
                .concat(),
                false,
            ),
        );
        let program_buffer = self.next_deterministic_address();
        self.ledger.insert(
            program_buffer,
            rent_exempt_loader_v3_account(
                [
                    loader_v3_buffer_metadata(&upgrade_authority),
                    new_program_elf.to_vec(),
                ]
                .concat(),
                false,
            ),
        );
        program_buffer
    }

    pub fn close_posted_message(&mut self, message_account: &Address) -> ComparedExecution {
        let close = close_posted_message_instruction(&self.core.core_program_id(), message_account);
        self.execute(&[close])
    }

    pub fn close_signature_set_and_posted_vaa(
        &mut self,
        signature_set: &Address,
        vaa_body: &VaaBody,
    ) -> ComparedExecution {
        let core_program_id = self.core.core_program_id();
        let close = close_signature_set_and_posted_vaa_instruction(
            &core_program_id,
            signature_set,
            &posted_vaa_address(&core_program_id, &vaa_body.body_hash()),
            self.current_guardian_set_index,
        );
        self.execute(&[close])
    }
}
