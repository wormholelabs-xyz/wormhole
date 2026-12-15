use solana_account::Account;
use solana_address::Address;
use solana_instruction::Instruction;
use solana_sdk_ids::system_program;

use crate::core_instructions::{
    GuardianSignaturePositions, MAX_GUARDIAN_COUNT, PrecompileSignaturePosition,
    initialize_instruction, post_vaa_instruction, verify_signatures_instruction,
};
use crate::differential_execution::{ComparedExecution, DifferentialCore, LedgerAccounts};
use crate::guardian_signing::{
    GuardianEthereumAddress, GuardianSigningKey, PrecompileSignature,
    secp256k1_precompile_instruction,
};
use crate::vaa_body::VaaBody;

pub const SCENARIO_START_UNIX_TIMESTAMP_SECONDS: i64 = 1_765_000_000;
pub const GUARDIAN_SET_EXPIRATION_SECONDS: u32 = 86_400;
pub const INITIAL_MESSAGE_FEE_LAMPORTS: u64 = 100;
pub const FUNDED_ACCOUNT_LAMPORTS: u64 = 1_000_000_000_000;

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

    pub fn verify_guardian_signatures(
        &mut self,
        vaa_body: &VaaBody,
        signing_guardian_indexes: &[u8],
    ) -> (Address, Vec<ComparedExecution>) {
        let signature_set = self.next_deterministic_address();
        let body_hash = vaa_body.body_hash();
        let executions = signing_guardian_indexes
            .iter()
            .map(|&guardian_index| {
                let signing_key = &self.guardian_signing_keys[usize::from(guardian_index)];
                let precompile_signature = PrecompileSignature {
                    signer_ethereum_address: signing_key.ethereum_address(),
                    recoverable_signature: signing_key.sign_precompile_message(&body_hash),
                };
                let mut signature_positions: GuardianSignaturePositions =
                    [None; MAX_GUARDIAN_COUNT];
                signature_positions[usize::from(guardian_index)] =
                    Some(PrecompileSignaturePosition::try_from(0).expect("position 0"));
                let instructions = guardian_signature_verification_instructions(
                    &[precompile_signature],
                    &body_hash,
                    || {
                        verify_signatures_instruction(
                            &self.core.core_program_id(),
                            &self.payer,
                            self.current_guardian_set_index,
                            &signature_set,
                            &signature_positions,
                        )
                    },
                );
                self.execute(&instructions)
            })
            .collect();
        (signature_set, executions)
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
}
