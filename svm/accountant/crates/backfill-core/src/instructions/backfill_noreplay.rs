//! `BackfillNoReplay` — flip `solana-noreplay` bits for a batch of
//! `(chain, emitter, sequence, digest)` entries and emit one canonical
//! `ACCDGST\0` commit-log per entry.
//!
//! Bulk-CPI design: consecutive entries sharing a `NoReplayBitmapAccount` bucket OR
//! their bits into one 128-byte mask; one `MarkUsedBulk` CPI per unique bucket.
//!
//! SECURITY: `require_authority` is the sole authentication for every bit flipped here. It
//! runs before the parser, so the parser sees operator-supplied data only. `mark_used_bulk`
//! re-derives the authority PDA and the bucket PDA from the entry's own namespace, so a
//! substituted bucket account fails with `InvalidPda` ahead of the CPI. The bucket slot count
//! must equal the parser's bucket count and the number of bucket transitions the walk makes,
//! which pins each mask to the account the caller passed for it. `reject_if_marked` fails an
//! entry whose bit is already set with `AlreadyAccounted`, before that entry's log, so a
//! replayed batch fails at its first entry as the sibling arms do.
//!
//! SECURITY: the guardian parser caps commit logs per transaction and Agave caps log bytes per
//! transaction. The instruction runs only as the first top-level instruction, and `parse`
//! accepts only a batch whose log stays below both caps under [`NOREPLAY_LOG_BUDGET`].

use anchor_lang::prelude::*;
use anchor_lang::solana_program::program_error::ProgramError;

use accountant_operational_core::support::commit_log;
use accountant_operational_core::support::quorum::require_first_top_level_instruction;
use accountant_operational_core::{err, ProgramResult};

use crate::cpi::noreplay::{mark_used_bulk, reject_if_marked};
use crate::definitions::{
    GlobalAccountantError, NoReplayBatch, NoReplayBitmapAccount, NoReplayNamespace,
    NOREPLAY_BITMAP_BYTES, UNPINNED_GUARDIAN_SET_INDEX,
};
use crate::noreplay_log_budget::{
    BACKFILL_NOREPLAY_ENTRY_COUNT_LOG_PREFIX, BACKFILL_NOREPLAY_ENTRY_COUNT_LOG_SUFFIX,
    NOREPLAY_LOG_BUDGET,
};
use crate::support::authority::require_authority;

/// One bucket's identity. A change of either field ends the current mask and forces a
/// flush, so the two travel as one value.
#[derive(Clone, Copy, PartialEq, Eq)]
struct BucketKey {
    namespace: NoReplayNamespace,
    bucket_index: u64,
}

/// Order: account framing, authority, first-instruction check, wire parse, bucket count, then
/// the bucket walk: per entry the replay check and the log, one `MarkUsedBulk` CPI per bucket
/// transition, and a final flush.
pub fn process(
    program_id: &Pubkey,
    accounts: &[AccountInfo],
    data: &[u8],
    expected_authority: &[u8; 32],
) -> ProgramResult {
    // Accounts:
    //   0.  `[WRITE, SIGNER]` payer
    //   1.  `[]`              solana-noreplay program (CPI target)
    //   2.  `[]`              noreplay-authority PDA (signs `MarkUsedBulk` via `invoke_signed`)
    //   3.  `[]`              system program
    //   4.  `[]`              instructions sysvar
    //   5.. `[WRITE]`         bucket PDA, one per unique `(chain, emitter, bucket_index)`,
    //                         in walk order
    let [payer, _noreplay_program, noreplay_authority, system_program, instructions_sysvar, buckets @ ..] =
        accounts
    else {
        return Err(ProgramError::NotEnoughAccountKeys);
    };
    require_authority(payer, expected_authority)?;
    require_first_top_level_instruction(instructions_sysvar)?;

    let batch = NoReplayBatch::parse(data, &NOREPLAY_LOG_BUDGET).map_err(err)?;
    let shape = batch.shape();
    if buckets.len() != usize::from(shape.bucket_count()) {
        return Err(err(GlobalAccountantError::InvalidInstructionData));
    }
    msg!(
        "{}{}{}",
        BACKFILL_NOREPLAY_ENTRY_COUNT_LOG_PREFIX,
        shape.commit_log_count(),
        BACKFILL_NOREPLAY_ENTRY_COUNT_LOG_SUFFIX
    );

    let mut previous_bucket: Option<BucketKey> = None;
    let mut or_mask = [0u8; NOREPLAY_BITMAP_BYTES];
    let mut bucket_account_index: usize = 0;

    for group in batch.groups() {
        let chain = group.header.chain();
        let emitter = group.header.emitter;

        for entry in group.entries {
            let sequence = entry.sequence();
            let current_bucket = BucketKey {
                namespace: NoReplayNamespace::new(chain, emitter),
                bucket_index: NoReplayBitmapAccount::bucket_index(sequence),
            };
            if let Some(previous) = previous_bucket {
                if current_bucket != previous {
                    if bucket_account_index >= buckets.len() {
                        return Err(err(GlobalAccountantError::InvalidInstructionData));
                    }
                    mark_used_bulk(
                        payer,
                        &buckets[bucket_account_index],
                        noreplay_authority,
                        system_program,
                        program_id,
                        &previous.namespace,
                        previous.bucket_index,
                        &or_mask,
                    )?;
                    bucket_account_index += 1;
                    or_mask = [0u8; NOREPLAY_BITMAP_BYTES];
                }
            }

            // Replay guard, ahead of this entry's log.
            if bucket_account_index >= buckets.len() {
                return Err(err(GlobalAccountantError::InvalidInstructionData));
            }
            reject_if_marked(&buckets[bucket_account_index], sequence)?;

            let bit = NoReplayBitmapAccount::bit_index(sequence);
            or_mask[bit / 8] |= 1u8 << (bit % 8);

            commit_log::emit(
                chain,
                &emitter,
                sequence,
                &entry.digest,
                UNPINNED_GUARDIAN_SET_INDEX,
            );

            previous_bucket = Some(current_bucket);
        }
    }

    // Final flush for the last bucket.
    if let Some(previous) = previous_bucket {
        if bucket_account_index >= buckets.len() {
            return Err(err(GlobalAccountantError::InvalidInstructionData));
        }
        mark_used_bulk(
            payer,
            &buckets[bucket_account_index],
            noreplay_authority,
            system_program,
            program_id,
            &previous.namespace,
            previous.bucket_index,
            &or_mask,
        )?;
        bucket_account_index += 1;
    }

    // A trailing unused bucket account means the caller passed dead state (rent-griefing
    // risk); a shortfall is already caught in-loop.
    if bucket_account_index != buckets.len() {
        return Err(err(GlobalAccountantError::InvalidInstructionData));
    }

    Ok(())
}
