//! Production [`NoReplayLogBudget`] of `BackfillNoReplay`, from the Agave log line formats of
//! `solana-program-runtime` 4.0 (`stable_log`, and `vm.rs` for the consumed line).

use anchor_lang::solana_program::instruction::TRANSACTION_LEVEL_STACK_HEIGHT;
use anchor_lang::solana_program::system_program;
use const_crypto::bs58;

use crate::definitions::{AccountantDigestLog, NoReplayLogBudget, MAX_COMMIT_LOGS_PER_TRANSACTION};

/// Agave `LOG_MESSAGES_BYTES_LIMIT`. Private in `solana-svm-log-collector`, which SBF code
/// cannot link; a test compares it with `LogCollector::default().bytes_limit`.
pub const AGAVE_TRANSACTION_LOG_LIMIT_BYTES: u64 = 10_000;

/// Anchor logs `Instruction: <name>` with the PascalCase of the handler `backfill_noreplay`.
pub const BACKFILL_NOREPLAY_ANCHOR_INSTRUCTION_NAME: &str = "BackfillNoreplay";

/// `msg!` of the handler: prefix, entry count, suffix.
pub const BACKFILL_NOREPLAY_ENTRY_COUNT_LOG_PREFIX: &str = "BackfillNoReplay: ";
pub const BACKFILL_NOREPLAY_ENTRY_COUNT_LOG_SUFFIX: &str = " entries";

/// NoReplay creates a prefunded bucket with Transfer, Allocate and Assign.
const SYSTEM_CPIS_PER_BUCKET_CREATE_MAX: usize = 3;

const fn decimal_digits(value: u64) -> usize {
    value.ilog10() as usize + 1
}

const BASE58_PUBKEY_MAX_BYTES: usize = bs58::encode_pubkey(&[u8::MAX; 32]).str().len();
const SYSTEM_PROGRAM_ID_BASE58_BYTES: usize = bs58::encode_pubkey(&system_program::ID.to_bytes())
    .str()
    .len();
const COMPUTE_UNITS_MAX_DIGITS: usize = decimal_digits(u32::MAX as u64);
const ENTRY_COUNT_MAX_DIGITS: usize = decimal_digits(MAX_COMMIT_LOGS_PER_TRANSACTION as u64);

/// Stack heights: this instruction, its `MarkUsedBulk` CPI, and the System CPIs under it.
const INSTRUCTION_STACK_HEIGHT: u64 = TRANSACTION_LEVEL_STACK_HEIGHT as u64;
const MARK_USED_BULK_STACK_HEIGHT: u64 = INSTRUCTION_STACK_HEIGHT + 1;
const SYSTEM_CPI_STACK_HEIGHT: u64 = MARK_USED_BULK_STACK_HEIGHT + 1;

/// `Program <id> invoke [<height>]`
const fn invoke_line_bytes(program_id_bytes: usize, stack_height: u64) -> usize {
    "Program ".len()
        + program_id_bytes
        + " invoke [".len()
        + decimal_digits(stack_height)
        + "]".len()
}

/// `Program <id> consumed <units> of <units> compute units`
const fn consumed_line_max_bytes(program_id_bytes: usize) -> usize {
    "Program ".len()
        + program_id_bytes
        + " consumed ".len()
        + COMPUTE_UNITS_MAX_DIGITS
        + " of ".len()
        + COMPUTE_UNITS_MAX_DIGITS
        + " compute units".len()
}

/// `Program <id> success`
const fn success_line_bytes(program_id_bytes: usize) -> usize {
    "Program ".len() + program_id_bytes + " success".len()
}

/// `Program log: <message>`
const fn program_log_line_bytes(message_bytes: usize) -> usize {
    "Program log: ".len() + message_bytes
}

/// `Program data: <base64>` of one commit log.
const COMMIT_LOG_LINE_BYTES: usize =
    "Program data: ".len() + AccountantDigestLog::LEN.div_ceil(3) * 4;

const SYSTEM_CPI_LOG_BYTES: usize =
    invoke_line_bytes(SYSTEM_PROGRAM_ID_BASE58_BYTES, SYSTEM_CPI_STACK_HEIGHT)
        + success_line_bytes(SYSTEM_PROGRAM_ID_BASE58_BYTES);

const BUCKET_FLUSH_LOG_MAX_BYTES: usize =
    invoke_line_bytes(BASE58_PUBKEY_MAX_BYTES, MARK_USED_BULK_STACK_HEIGHT)
        + SYSTEM_CPIS_PER_BUCKET_CREATE_MAX * SYSTEM_CPI_LOG_BYTES
        + consumed_line_max_bytes(BASE58_PUBKEY_MAX_BYTES)
        + success_line_bytes(BASE58_PUBKEY_MAX_BYTES);

const INSTRUCTION_FRAME_LOG_MAX_BYTES: usize =
    invoke_line_bytes(BASE58_PUBKEY_MAX_BYTES, INSTRUCTION_STACK_HEIGHT)
        + program_log_line_bytes(
            "Instruction: ".len() + BACKFILL_NOREPLAY_ANCHOR_INSTRUCTION_NAME.len(),
        )
        + program_log_line_bytes(
            BACKFILL_NOREPLAY_ENTRY_COUNT_LOG_PREFIX.len()
                + ENTRY_COUNT_MAX_DIGITS
                + BACKFILL_NOREPLAY_ENTRY_COUNT_LOG_SUFFIX.len(),
        )
        + consumed_line_max_bytes(BASE58_PUBKEY_MAX_BYTES)
        + success_line_bytes(BASE58_PUBKEY_MAX_BYTES);

pub const NOREPLAY_LOG_BUDGET: NoReplayLogBudget = NoReplayLogBudget {
    transaction_log_limit_bytes: AGAVE_TRANSACTION_LOG_LIMIT_BYTES,
    max_commit_logs_per_transaction: MAX_COMMIT_LOGS_PER_TRANSACTION,
    commit_log_line_bytes: COMMIT_LOG_LINE_BYTES as u64,
    bucket_flush_log_max_bytes: BUCKET_FLUSH_LOG_MAX_BYTES as u64,
    instruction_frame_log_max_bytes: INSTRUCTION_FRAME_LOG_MAX_BYTES as u64,
};

#[cfg(test)]
mod tests {
    use super::*;
    use crate::definitions::NoReplayBatchShape;

    fn accepts(commit_log_count: u16, bucket_count: u16) -> bool {
        NoReplayBatchShape::check_commit_logs_fit_the_transaction_log(
            &NOREPLAY_LOG_BUDGET,
            commit_log_count,
            bucket_count,
        )
        .is_some()
    }

    fn max_bucket_count(commit_log_count: u16) -> u16 {
        (1..=commit_log_count)
            .rev()
            .find(|&bucket_count| accepts(commit_log_count, bucket_count))
            .unwrap_or(0)
    }

    #[test]
    fn accepts_the_guardian_cap_in_one_bucket() {
        assert!(accepts(MAX_COMMIT_LOGS_PER_TRANSACTION, 1));
        assert!(!accepts(MAX_COMMIT_LOGS_PER_TRANSACTION + 1, 1));
    }

    #[test]
    fn bucket_count_binds_below_the_guardian_cap() {
        assert_eq!(max_bucket_count(MAX_COMMIT_LOGS_PER_TRANSACTION), 2);
        assert_eq!(
            (1..=MAX_COMMIT_LOGS_PER_TRANSACTION)
                .filter(|&count| accepts(count, count))
                .max(),
            Some(14)
        );
    }

    #[test]
    fn line_sizes_match_the_agave_formats() {
        assert_eq!(BASE58_PUBKEY_MAX_BYTES, 44);
        assert_eq!(SYSTEM_PROGRAM_ID_BASE58_BYTES, 32);
        assert_eq!(COMMIT_LOG_LINE_BYTES, 130);
        assert_eq!(BUCKET_FLUSH_LOG_MAX_BYTES, 520);
        assert_eq!(INSTRUCTION_FRAME_LOG_MAX_BYTES, 306);
    }
}
