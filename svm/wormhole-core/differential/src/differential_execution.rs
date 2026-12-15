use std::collections::BTreeMap;

use mollusk_svm::{
    Mollusk,
    program::{
        keyed_account_for_bpf_loader_v3_program, keyed_account_for_system_program,
        loader_keys::LOADER_V3,
    },
    result::types::{TransactionProgramResult, TransactionResult},
};
use solana_account::Account;
use solana_address::Address;
use solana_instruction::Instruction;
use solana_sdk_ids::{system_program, sysvar};
use solana_svm_log_collector::LogCollector;
use solana_transaction_error::TransactionError;
use solana_transaction_status_client_types::InnerInstruction;

use crate::core_addresses::MAINNET_CORE_PROGRAM_ID;
use crate::core_binaries::{read_candidate_core_elf, read_mainnet_core_v0_elf};

/// Compute units are excluded: they differ between SBPF v0 and v3 by design.
#[derive(Debug, PartialEq)]
pub struct ObservedExecution {
    pub transaction_result: Result<(), TransactionError>,
    pub program_result: TransactionProgramResult,
    pub return_data: Vec<u8>,
    pub resulting_accounts: Vec<(Address, Account)>,
    pub inner_instructions: Vec<Vec<InnerInstruction>>,
    pub program_logs: Vec<String>,
}

impl ObservedExecution {
    pub fn succeeded(&self) -> bool {
        self.transaction_result.is_ok() && self.program_result == TransactionProgramResult::Success
    }

    pub fn failed_with_log_line(&self, expected_log_line: &str) -> bool {
        !self.succeeded()
            && self
                .program_logs
                .iter()
                .any(|log_line| log_line == expected_log_line)
    }
}

pub struct ComparedExecution {
    pub observed: ObservedExecution,
    pub reference_compute_units: u64,
    pub candidate_compute_units: u64,
}

#[derive(Default)]
pub struct LedgerAccounts {
    accounts_by_address: BTreeMap<Address, Account>,
}

impl LedgerAccounts {
    pub fn insert(&mut self, address: Address, account: Account) {
        self.accounts_by_address.insert(address, account);
    }

    pub fn get(&self, address: &Address) -> Option<&Account> {
        self.accounts_by_address.get(address)
    }

    fn record_resulting_accounts(&mut self, resulting_accounts: &[(Address, Account)]) {
        for (address, account) in resulting_accounts {
            if !is_runtime_provided_account(address) {
                self.accounts_by_address.insert(*address, account.clone());
            }
        }
    }
}

fn is_runtime_provided_account(address: &Address) -> bool {
    [
        system_program::ID,
        sysvar::clock::ID,
        sysvar::rent::ID,
        sysvar::instructions::ID,
    ]
    .contains(address)
}

fn is_core_compute_unit_log_line(core_program_id: &Address, log_line: &str) -> bool {
    let Some(units_text) = log_line
        .strip_prefix(&format!("Program {core_program_id} consumed "))
        .and_then(|units_text| units_text.strip_suffix(" compute units"))
    else {
        return false;
    };
    let Some((consumed_units, limit_units)) = units_text.split_once(" of ") else {
        return false;
    };
    consumed_units.parse::<u64>().is_ok() && limit_units.parse::<u64>().is_ok()
}

fn differential_mollusk() -> Mollusk {
    let mut mollusk = Mollusk::default();
    mollusk.config.panic = false;
    mollusk
}

pub struct DifferentialCore {
    core_program_id: Address,
    reference: Mollusk,
    candidate: Mollusk,
}

impl DifferentialCore {
    pub fn new(core_program_id: Address, reference_elf: &[u8], candidate_elf: &[u8]) -> Self {
        let load_core = |core_elf: &[u8]| {
            let mut mollusk = differential_mollusk();
            mollusk.add_program_with_loader_and_elf(&core_program_id, &LOADER_V3, core_elf);
            mollusk
        };
        Self {
            core_program_id,
            reference: load_core(reference_elf),
            candidate: load_core(candidate_elf),
        }
    }

    #[cfg(test)]
    fn without_core_binaries(core_program_id: Address) -> Self {
        Self {
            core_program_id,
            reference: differential_mollusk(),
            candidate: differential_mollusk(),
        }
    }

    pub fn mainnet_reference_against_candidate() -> Self {
        Self::new(
            MAINNET_CORE_PROGRAM_ID,
            &read_mainnet_core_v0_elf(),
            &read_candidate_core_elf(),
        )
    }

    pub fn core_program_id(&self) -> Address {
        self.core_program_id
    }

    pub fn clock_unix_timestamp_seconds(&self) -> i64 {
        self.reference.sysvars().clock.unix_timestamp
    }

    pub fn set_clock_unix_timestamp_seconds(&mut self, unix_timestamp_seconds: i64) {
        for mollusk in [&mut self.reference, &mut self.candidate] {
            mollusk.sysvars_mut().clock.unix_timestamp = unix_timestamp_seconds;
        }
    }

    fn transaction_accounts(
        &self,
        instructions: &[Instruction],
        ledger: &LedgerAccounts,
    ) -> Vec<(Address, Account)> {
        let mut referenced_addresses: Vec<Address> = Vec::new();
        for instruction in instructions {
            for account_meta in &instruction.accounts {
                if !referenced_addresses.contains(&account_meta.pubkey) {
                    referenced_addresses.push(account_meta.pubkey);
                }
            }
        }
        referenced_addresses
            .into_iter()
            .filter(|address| {
                *address != sysvar::instructions::ID
                    && (*address != self.core_program_id || ledger.get(address).is_some())
            })
            .map(|address| {
                let account = match address {
                    address if address == sysvar::clock::ID => {
                        self.reference.sysvars().keyed_account_for_clock_sysvar().1
                    }
                    address if address == sysvar::rent::ID => {
                        self.reference.sysvars().keyed_account_for_rent_sysvar().1
                    }
                    address if address == system_program::ID => {
                        keyed_account_for_system_program().1
                    }
                    address if address == LOADER_V3 => keyed_account_for_bpf_loader_v3_program().1,
                    address => ledger.get(&address).cloned().unwrap_or_default(),
                };
                (address, account)
            })
            .collect()
    }

    fn observe_execution(
        core_program_id: &Address,
        mollusk: &mut Mollusk,
        instructions: &[Instruction],
        transaction_accounts: &[(Address, Account)],
        fee_payer: &Address,
    ) -> (ObservedExecution, u64) {
        let log_collector = LogCollector::new_ref_with_limit(None);
        mollusk.logger = Some(log_collector.clone());
        let TransactionResult {
            compute_units_consumed,
            raw_result,
            program_result,
            return_data,
            resulting_accounts,
            inner_instructions,
            ..
        } = mollusk.process_transaction_instructions(
            instructions,
            transaction_accounts,
            Some(fee_payer),
        );
        mollusk.logger = None;
        let program_logs = log_collector
            .borrow()
            .get_recorded_content()
            .iter()
            .filter(|log_line| !is_core_compute_unit_log_line(core_program_id, log_line))
            .cloned()
            .collect();
        let observed = ObservedExecution {
            transaction_result: raw_result,
            program_result,
            return_data,
            resulting_accounts,
            inner_instructions,
            program_logs,
        };
        (observed, compute_units_consumed)
    }

    /// Panics on any difference. Records resulting accounts in `ledger` only on success.
    pub fn execute_transaction(
        &mut self,
        instructions: &[Instruction],
        fee_payer: &Address,
        ledger: &mut LedgerAccounts,
    ) -> ComparedExecution {
        let transaction_accounts = self.transaction_accounts(instructions, ledger);
        let (reference_observed, reference_compute_units) = Self::observe_execution(
            &self.core_program_id,
            &mut self.reference,
            instructions,
            &transaction_accounts,
            fee_payer,
        );
        let (candidate_observed, candidate_compute_units) = Self::observe_execution(
            &self.core_program_id,
            &mut self.candidate,
            instructions,
            &transaction_accounts,
            fee_payer,
        );
        assert_eq!(
            candidate_observed, reference_observed,
            "candidate core differs from the reference core"
        );
        if reference_observed.succeeded() {
            ledger.record_resulting_accounts(&reference_observed.resulting_accounts);
        }
        ComparedExecution {
            observed: reference_observed,
            reference_compute_units,
            candidate_compute_units,
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::core_instructions::system_transfer_instruction;

    const STARTING_PAYER_LAMPORTS: u64 = 1_000_000_000;

    #[test]
    fn rent_failure_is_observed_and_not_recorded_in_the_ledger() {
        let core_program_id = Address::new_from_array([0x11; 32]);
        let payer = Address::new_from_array([0x22; 32]);
        let recipient = Address::new_from_array([0x33; 32]);
        let mut core = DifferentialCore::without_core_binaries(core_program_id);
        let payer_account = Account::empty(STARTING_PAYER_LAMPORTS, &system_program::ID);
        let mut ledger = LedgerAccounts::default();
        ledger.insert(payer, payer_account.clone());

        let leaves_payer_below_rent_minimum =
            system_transfer_instruction(&payer, &recipient, STARTING_PAYER_LAMPORTS - 1);
        let execution =
            core.execute_transaction(&[leaves_payer_below_rent_minimum], &payer, &mut ledger);

        assert_ne!(
            execution.observed.program_result,
            TransactionProgramResult::Success
        );
        assert_eq!(ledger.get(&payer), Some(&payer_account));
        assert_eq!(ledger.get(&recipient), None);
    }

    #[test]
    fn only_the_runtime_compute_unit_line_of_the_core_is_filtered() {
        let core_program_id = Address::new_from_array([0x11; 32]);
        let other_program_id = Address::new_from_array([0x44; 32]);
        let runtime_line =
            format!("Program {core_program_id} consumed 4521 of 200000 compute units");
        assert!(is_core_compute_unit_log_line(
            &core_program_id,
            &runtime_line
        ));
        for kept_line in [
            "Program log: consumed 4521 of 200000 compute units".to_owned(),
            format!("Program {other_program_id} consumed 4521 of 200000 compute units"),
            format!("Program {core_program_id} consumed many of 200000 compute units"),
        ] {
            assert!(
                !is_core_compute_unit_log_line(&core_program_id, &kept_line),
                "{kept_line}"
            );
        }
    }
}
