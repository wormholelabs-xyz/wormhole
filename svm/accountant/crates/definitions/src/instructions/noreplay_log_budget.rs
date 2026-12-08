//! Log-byte budget of one `BackfillNoReplay` instruction. Values come from the caller.
//! Keep this file free of `crate::` paths and dependencies: it is verified as a standalone crate.

/// Byte sizes of the log lines one `BackfillNoReplay` instruction writes.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct NoReplayLogBudget {
    /// The runtime drops each line that brings the transaction total to this value.
    pub transaction_log_limit_bytes: u64,
    /// Commit logs the guardian parser accepts per transaction.
    pub max_commit_logs_per_transaction: u16,
    pub commit_log_line_bytes: u64,
    /// One `MarkUsedBulk` CPI frame, bucket creation included.
    pub bucket_flush_log_max_bytes: u64,
    /// Fixed lines: invoke, instruction name, entry count, consumed, success.
    pub instruction_frame_log_max_bytes: u64,
}

/// True when `sequence` opens a bucket: first entry of its group, or another bucket index
/// than the previous entry of the group.
pub const fn starts_new_bucket(
    bits_per_bucket: u64,
    previous_sequence_in_group: Option<u64>,
    sequence: u64,
) -> bool {
    match previous_sequence_in_group {
        None => true,
        Some(previous) => previous / bits_per_bucket != sequence / bits_per_bucket,
    }
}

/// Upper bound of the log bytes of one instruction; `None` on `u64` overflow.
pub const fn instruction_log_max_bytes(
    budget: &NoReplayLogBudget,
    commit_log_count: u16,
    bucket_count: u16,
) -> Option<u64> {
    let Some(commit_log_bytes) = budget
        .commit_log_line_bytes
        .checked_mul(commit_log_count as u64)
    else {
        return None;
    };
    let Some(bucket_flush_bytes) = budget
        .bucket_flush_log_max_bytes
        .checked_mul(bucket_count as u64)
    else {
        return None;
    };
    let Some(scaled_bytes) = commit_log_bytes.checked_add(bucket_flush_bytes) else {
        return None;
    };
    budget
        .instruction_frame_log_max_bytes
        .checked_add(scaled_bytes)
}

/// Entry and bucket counts of a batch whose whole instruction log fits the transaction log.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct NoReplayBatchShape {
    commit_log_count: u16,
    bucket_count: u16,
}

impl NoReplayBatchShape {
    /// `None` unless `1 <= bucket_count <= commit_log_count <= cap` and the instruction log
    /// stays below the transaction log limit.
    pub const fn check_commit_logs_fit_the_transaction_log(
        budget: &NoReplayLogBudget,
        commit_log_count: u16,
        bucket_count: u16,
    ) -> Option<Self> {
        if bucket_count == 0
            || bucket_count > commit_log_count
            || commit_log_count > budget.max_commit_logs_per_transaction
        {
            return None;
        }
        match instruction_log_max_bytes(budget, commit_log_count, bucket_count) {
            Some(log_bytes) if log_bytes < budget.transaction_log_limit_bytes => Some(Self {
                commit_log_count,
                bucket_count,
            }),
            _ => None,
        }
    }

    pub const fn commit_log_count(&self) -> u16 {
        self.commit_log_count
    }

    pub const fn bucket_count(&self) -> u16 {
        self.bucket_count
    }
}
