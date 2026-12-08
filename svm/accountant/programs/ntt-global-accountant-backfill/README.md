# NTT Global Accountant Backfill

<!-- cspell:ignore Zvgw Gcsws Pizu -->

## Purpose

This program is the one-shot migration image for the NTT Global Accountant. It
seeds the operational program's state from a wormchain `query_all_accounts`
snapshot. It has one instruction per state kind: NoReplay bits, `BalanceAccount`
PDAs, `ModifyBalance` records, the Standard Relayer `ChainRegistration` state,
the `TransceiverHub` map, and the `TransceiverPeer` map.

The image occupies the operational program account
`cGfHiC6Kgg3FpFZvgwGcswsCRtp4aBP2fzuXRQPizuN`. `declare_id!` carries that
address, which it reads from `NTT_GLOBAL_ACCOUNTANT_PROGRAM_ID` at compile time.
The operator ends the migration with `solana program upgrade`, which installs
`ntt_global_accountant.so` in the same account.

Every handler comes from `accountant-backfill-core`. Each handler writes through
the `operational-core` PDA helpers that the operational program itself uses. The
bytes this program writes therefore equal the bytes the operational program
reads.

## Program layout

```
global-accountant-definitions
  <- accountant-operational-core
    <- accountant-backfill-core
      <- ntt-global-accountant-backfill
```

An operational program never depends on `accountant-backfill-core`. A backfill
handler therefore cannot enter a live dispatch table and still compile.

The shell crate holds the Anchor boundary only:

- `declare_id!`, in `src/lib.rs`.
- `NTT_BACKFILL_AUTHORITY`, in `src/lib.rs`.
- Six `#[derive(Accounts)]` contexts, in `src/contexts.rs`.

`RawIxData` and `flatten_accounts!` come from `accountant-anchor-adapter`.

An arm parses no payload itself. It flattens its context plus
`ctx.remaining_accounts` into one positional `Vec<AccountInfo>`. It then calls
its handler in `accountant_backfill_core::instructions`.

## Instructions

| # | Name | Handler | PDAs per entry |
|---|------|---------|----------------|
| 0 | `backfill_noreplay` | `backfill_noreplay` | One bucket per bucket, not per entry |
| 1 | `backfill_balance` | `backfill_balance` | One `BalanceAccount` |
| 2 | `backfill_modify_balance` | `backfill_modify_balance` | One `ModifyBalance` |
| 3 | `backfill_relayer_chain_registration` | `backfill_chain_registration` | Two: `ChainRegistration`, then `RegisterChain` |
| 4 | `backfill_transceiver_hub` | `backfill_transceiver_hub` | One `TransceiverHub` |
| 5 | `backfill_transceiver_peer` | `backfill_transceiver_peer` | One `TransceiverPeer` |
| 6 | `backfill_relayer_register_chain_record` | `backfill_register_chain_record` | One `RegisterChain` |

Discriminators 0 to 3 mirror the sibling `global-accountant-backfill` program,
which shares five handlers. Discriminators 4 and 5 are NTT-only.
Discriminator 6 uses the handler of the sibling's discriminator 4.

### PDAs

| PDA | Tag | Seeds | Bytes |
|---|---|---|---|
| `BalanceAccount` | 2 | `b"account"`, chain, token_chain, token_address | 70 |
| `ChainRegistration` | 3 | `b"chain_registration"`, chain | 64 |
| `ModifyBalance` | 4 | `b"modify_balance"`, sequence | 112 |
| `RegisterChain` | 5 | `b"register_chain"`, sequence | 48 |
| `TransceiverHub` | 6 | `b"transceiver_hub"`, chain, address | 70 |
| `TransceiverPeer` | 7 | `b"transceiver_peer"`, chain, address, dest_chain | 70 |

Tag is the 1-byte `AccountTag` at offset 0. Numeric seed fields are big-endian.
Creation goes through `create_pda_allow_prefund`, so a prefunded PDA still
works. A PDA that already holds data raises `InvalidPda`, which makes a
resubmitted batch fail.

`backfill_noreplay` instead flips bits in the NoReplay program's bitmap
buckets. A bucket address derives from the NoReplay authority PDA, the
namespace seed chunks of `(chain, emitter)`, and the little-endian bucket index.

### Account lists

**W** marks a writable account. **S** marks a required signer. The variadic PDAs
ride in `ctx.remaining_accounts`, in wire order.

`backfill_noreplay`:

| # | Account | W | S | Purpose |
|---|---------|---|---|---------|
| 0 | payer | W | S | Must equal `NTT_BACKFILL_AUTHORITY`. |
| 1 | NoReplay program | | | The runtime loads it; the CPI target is the constant `NOREPLAY_PROGRAM_ID`. |
| 2 | NoReplay authority PDA | | | This program's `[b"noreplay_authority"]` PDA. |
| 3 | system program | | | |
| 4 | instructions sysvar | | | Checks that this is the first instruction. |
| 5.. | NoReplay bitmap bucket | W | | One per bucket, in walk order. |

The other six instructions:

| # | Account | W | S | Purpose |
|---|---------|---|---|---------|
| 0 | payer | W | S | Must equal `NTT_BACKFILL_AUTHORITY`. |
| 1 | system program | | | `create_pda_allow_prefund` needs it for its CPI. |
| 2.. | target PDA | W | | One or two per entry; see the instruction table. |

A PDA account count that differs from the entry count raises
`InvalidInstructionData`. Each handler checks the authority first, before it
parses the batch and before it writes anything.

## Wire formats

Instruction data is `discriminator(1) ‖ payload`. A payload starts with a 1-byte
count. The parser is the only constructor, and it rejects five shapes with
`InvalidInstructionData`: a count of 0, a count above `MAX_BATCH_ENTRIES`, a
length that the count does not explain, a pair of entries out of order, and a
duplicate sort key. Sort order is strictly ascending on the key named below.

`MAX_BATCH_ENTRIES` is 63. Each entry costs one System Program CPI, and Solana
caps an instruction trace at 64 entries, so a larger batch would abort mid-write
with `MaxInstructionTraceLengthExceeded`. `BackfillRelayerChainRegistration`
creates two PDAs per entry, so its cap is `MAX_CHAIN_REGISTRATION_ENTRIES`,
which is 31. The 32 KiB program heap gives a lower ceiling: `BackfillBalance` and
`BackfillModifyBalance` pass mollusk at 58 entries and fail at 59. A
transaction v1 (4096 bytes) gives a lower practical ceiling still. The cost probes
measure that ceiling per arm against a real validator.

`BackfillBalance` entry, 68 bytes. Sort key `(chain, token_chain,
token_address)`:

| offset | size | field |
|---|---|---|
| 0 | 2 | chain |
| 2 | 2 | token_chain |
| 4 | 32 | token_address |
| 36 | 32 | balance |

`BackfillModifyBalance` entry, 109 bytes. Sort key `sequence`:

| offset | size | field |
|---|---|---|
| 0 | 1 | kind |
| 1 | 2 | chain_id |
| 3 | 2 | token_chain |
| 5 | 8 | sequence |
| 13 | 32 | token_address |
| 45 | 32 | amount |
| 77 | 32 | reason |

`kind` is 1 for `Add` and 2 for `Subtract`. Any other value raises
`InvalidModificationKind`.

`reason` is the audit text zero-left-padded to 32 bytes, which is how the
governance wire carries it: a 3-byte reason occupies bytes 29 to 31 and bytes 0
to 28 are zero. Copy the 32 bytes out of the original VAA payload.

`BackfillRelayerChainRegistration` entry, 42 bytes. Sort key `chain`:

| offset | size | field |
|---|---|---|
| 0 | 2 | chain |
| 2 | 8 | sequence |
| 10 | 32 | emitter |

`BackfillRelayerRegisterChainRecord` entry, the same 42 bytes. Sort key
`sequence`. A chain can occur in more than one entry. The handler writes the
`RegisterChain` record only. It does not change the `ChainRegistration` PDA.

`BackfillTransceiverHub` entry, 68 bytes. Sort key `(chain, address)`:

| offset | size | field |
|---|---|---|
| 0 | 2 | chain |
| 2 | 32 | address |
| 34 | 2 | hub_chain |
| 36 | 32 | hub_address |

An entry does not have to name itself as its own hub. The snapshot's
`transceiver_to_hub` map also holds spokes, which the operational
`register_peer` adoption arm wrote.

`BackfillTransceiverPeer` entry, 68 bytes. Sort key `(chain, address,
dest_chain)`:

| offset | size | field |
|---|---|---|
| 0 | 2 | chain |
| 2 | 32 | address |
| 34 | 2 | dest_chain |
| 36 | 32 | peer_address |

An entry with `dest_chain` equal to `chain` raises `SameChainPeer`. This is the
error the operational `register_peer` raises for the same shape.

### NoReplay batches

`BackfillNoReplay` groups its entries by emitter. The payload is
`group_count(1) ‖ group_count × (header ‖ entry_count × entry)`.

Group header, 35 bytes:

| offset | size | field |
|---|---|---|
| 0 | 2 | chain |
| 2 | 32 | emitter |
| 34 | 1 | entry_count |

Entry, 40 bytes:

| offset | size | field |
|---|---|---|
| 0 | 8 | sequence |
| 8 | 32 | digest |

Groups ascend strictly by `(chain, emitter)`. Sequences ascend strictly inside a
group. `MAX_BATCH_ENTRIES` does not apply here. A batch has two limits instead:

- At most `MAX_COMMIT_LOGS_PER_TRANSACTION` (64) entries. The guardian parser
  reads no more commit logs from one transaction.
- The log bytes of the instruction must stay below the Agave log limit of
  10,000 bytes. Each entry and each bucket adds log lines. A bucket that the
  NoReplay program creates adds up to three System program calls.

`backfill-core/src/noreplay_log_budget.rs` gives the byte sizes. A batch of 64
entries can use at most 2 buckets. A batch of one entry per bucket can use at
most 14 buckets. A batch over a limit raises `InvalidInstructionData`.

`BackfillNoReplay` must be the first instruction of its transaction. Otherwise
it raises `InstructionNotFirst`.

A bucket holds 1024 bits: the bucket index is `sequence / 1024`, and the bit
index is `sequence % 1024`. The handler ORs the bits of consecutive entries that
share one bucket into one 128-byte mask. It then sends one `MarkUsedBulk` CPI
per bucket.

The caller passes one bucket account per bucket, in walk order. A short or a
long bucket list raises `InvalidInstructionData`.

Before the handler logs an entry, it reads the entry's bit from the bucket. A
bit that is already set raises `AlreadyAccounted`. A replayed batch therefore
fails at its first entry.

The handler also emits one `ACCDGST\0` commit-log record per entry, with
`UNPINNED_GUARDIAN_SET_INDEX` (0) in the guardian-set field. The wormchain
snapshot does not record the signing set, so an auditor checks such a record
against the VAA archive.

## Authority and build

`NTT_BACKFILL_AUTHORITY` is a `[u8; 32]` that
`const_crypto::bs58::decode_pubkey(env!("NTT_BACKFILL_AUTHORITY"))` decodes at
compile time. A missing variable is a build error, so every artifact names one
operator key. The WTT backfill reads a separate variable, `BACKFILL_AUTHORITY`,
so the two migrations run under their own keys.

`NTT_GLOBAL_ACCOUNTANT_PROGRAM_ID` is the second compile-time value.
`declare_id!` reads it, so one artifact targets one program account only.

Run the recipes below from `svm/accountant`.

| Recipe | Result |
|---|---|
| `just build-devnet` | Test artifact. The `justfile` supplies the test values. |
| `just build` | Deploy artifact. The caller's environment supplies every name in `DEPLOY_VARS`. |

`just build` prints the values it compiles in. It aborts with the list of
missing names when any name in `DEPLOY_VARS` is missing. `just build-prod` is an
alias of `just build`.

Check a deploy artifact against the intended operator key:

```
just verify-authority target/deploy/ntt_global_accountant_backfill.so <pubkey> ntt-global-accountant-backfill
```

The recipe runs the artifact's own authority gate inside a mollusk-hosted SBF
VM. The third argument names the crate that the `.so` came from, because the
check loads the artifact at that crate's `declare_id!` address.

## Security model

**One authority, pinned at compile time.** `require_authority` is the only gate
on every write. The shell crate decodes `NTT_BACKFILL_AUTHORITY` from its `env!`
variable at compile time, so the build sets the key that the artifact enforces.
A missing variable is a build error. `just verify-authority` replays the gate of a built `.so` against
an operator key.

**No governance proof on a write.** The operational program takes a
guardian-signed VAA for each state change. This program takes none. The operator
key replaces the guardian signature for the length of the migration, and the
off-chain parity check is what holds the operator to the snapshot.

**Every write re-derives its address.** Each handler builds the layout from the
entry, and `pda::check` derives the PDA address from that layout's own key. A
substituted account raises `InvalidPda` before the write. The NoReplay path
re-derives the authority PDA and the bucket PDA from the entry's own namespace.

**The address check binds the address, and the address alone.** Only the key
fields of a layout are seeds. The operator picks the value fields, and the
snapshot is what holds them to Wormchain. The off-chain parity check is where
the values get their check.

**Creation is create-only.** `pda::create` goes through
`create_pda_allow_prefund`, which raises `InvalidPda` when the account already
holds data or carries another owner. A replayed batch therefore fails at its
first entry instead of overwriting state.
The NoReplay path raises `AlreadyAccounted` for a bit that is already set, so
a replayed NoReplay batch also fails at its first entry.

**Check order.** Each handler checks the authority before it parses the batch.
An unauthorized caller cannot reach the parser, and a rejected instruction
writes nothing.

**No on-chain finalize marker.** A Solana program cannot iterate its own PDAs,
so no on-chain check can state that the snapshot is complete. The off-chain
parity check is the gate. See the cutover procedure below.

**Account layout.** Every account carries a 1-byte `AccountTag` at offset 0.
Handlers read state with `UncheckedAccount` plus `bytemuck`, not Anchor's
`#[account(zero_copy)]`.

## Snapshot tooling contract

The snapshot tooling lives outside this repository. It reads the wormchain dump
and emits the seven batch formats above. The wire formats are the contract between
that tooling and this program. The rules below complete that contract. Each rule
is an item for the off-chain parity check.

**Superseded `RegisterChain` sequences.** `register_relayer_chain` overwrites
the `ChainRegistration` PDA on any sequence that has no record. Wormchain can
have applied more than one `RegisterChain` VAA for a chain. For each such chain,
put the installing sequence into `BackfillRelayerChainRegistration`. Put every
other applied sequence into `BackfillRelayerRegisterChainRecord`. Find the
applied sequences in the wormchain `DIGESTS` rows of the governance emitter, and
read each payload from the VAA archive. Without this record, an earlier VAA can
restore a retired emitter after the cutover. Put each sequence into one batch only. A
sequence in both batches makes the second batch fail with `InvalidPda`.

**`BackfillNoReplay` source.** The entries come from the wormchain `DIGESTS`
map. Exclude every row whose key is `(chain 1, GOVERNANCE_EMITTER)`. A
governance sequence is a random number, not a counter. A marked governance
sequence pre-burns a bit that `upgrade_contract` consults. Each such sequence
also costs one sparse bucket account.

**`RegisterChain` record sequence.** The `sequence` field is the sequence of the
governance VAA that registered the relayer emitter. The snapshot holds the
emitter only, so the value comes from the VAA archive.

**`ModifyBalance` record sequence.** The `sequence` field is the modification
sequence in the governance payload (`AllModifications` on wormchain). It is not
the VAA sequence.

**Balance key is the hub token.** An NTT balance PDA keys on the hub
`(chain, address)` in the `token_chain` and `token_address` seed positions. The
snapshot already holds those balances normalized to eight decimals, which is the
form the operational program writes at quorum. The only conversion the tooling
makes is the decimal string to a 32-byte big-endian value.

**`PendingObservations` is not migrated.** An in-flight partial quorum on
wormchain restarts from zero on Solana. The guardians re-observe the message
after the cutover.

**`UNPINNED_GUARDIAN_SET_INDEX` is 0.** A backfilled `ACCDGST\0` record carries
0 in its guardian-set field, because the snapshot does not record the signing
set. The operational program accepts only an active guardian set.
`guardian_set::is_expired` treats the original set 0 (creation time 1628099186)
as expired. No operational record can therefore carry 0. A consumer of the
`ACCDGST` log reads 0 as "backfilled; audit against the VAA archive".

**Upstream check order.** The operational program changed its observation check
order after the wire formats became final. No layout, seed, tag or arithmetic
changed, so a snapshot from the earlier order stays valid.

## Cutover

The migration has no on-chain finalize marker, by design. The off-chain parity
check is the gate. The operator runs it first, and then each guardian runs it
independently against its own copy of the snapshot.

The operational program accepts Solana-targeted governance only. A governance VAA
issued against Wormchain after the snapshot cut therefore has no path onto
Solana. The freeze in step 1 is what stops such a VAA from existing. Keep the
freeze until the operational image is live.

The freeze does not stop transfers. Wormchain commits transfers after the
snapshot, and `BackfillBalance` cannot update a balance that it created. The
guardians therefore run the Solana NTT accountant as the mirror ledger during the
migration. A guardian keeps each released transfer pending for the mirror for
24 hours. While the backfill image occupies the program account, mirror
submissions fail, and the audit sends them again. After the upgrade, the
operational program applies each transfer that the snapshot does not hold. For
a transfer that the snapshot holds, the NoReplay bit is already set. The
guardian audit does not send that transfer again. The audit finds the
`BackfillNoReplay` transaction in the history of the NoReplay bucket and reads
the commit log of the transfer. That commit log settles the mirror. A
submission that returns `AlreadyAccounted` does not settle the mirror.

CAUTION: Complete steps 3 to 21 in less than 24 hours. A transfer that wormchain
commits after the snapshot, and that the mirror does not apply in 24 hours, is
lost to Solana. A guardian logs each timeout with its message ID, and
`global_accountant_mirror_timeouts_total` increases.

CAUTION: `solana program upgrade` fails when the program-data account is too
small for the new image. Size the account at the first deploy.

Procedure:

1. Freeze accountant governance on Wormchain.
2. Make sure that a quorum of guardians runs the Solana NTT accountant as the
   mirror: `--accountantNttActiveLedger` is `wormchain` or empty, and the
   feature string contains `sol-ntt-acct` without `-active`.
3. Take the Wormchain snapshot. Record the time.
4. Put every governance VAA that landed before the freeze into the batches below.
5. Build the deploy artifact with `just build`.
6. Check the artifact with `just verify-authority`, against the operator key.
7. Measure both images with `ls -l target/deploy/*.so`.
8. Deploy the backfill artifact at the NTT program id. Give `--max-len` at least
   the size of the operational image.
9. Send the `BackfillNoReplay` batches.
10. Send the `BackfillBalance` batches.
11. Send the `BackfillModifyBalance` batches.
12. Send the `BackfillRelayerChainRegistration` batches.
13. Send the `BackfillRelayerRegisterChainRecord` batches.
14. Send the `BackfillTransceiverHub` batches.
15. Send the `BackfillTransceiverPeer` batches.
16. Run the off-chain parity check as the operator.
17. Collect a parity result from every guardian.
18. Upgrade the account to `ntt_global_accountant.so` with `solana program
    upgrade`.
19. Move upgrade authority to the program's `[b"upgrade"]` PDA with
    `solana program set-upgrade-authority`.
20. Lift the governance freeze. A new VAA targets Solana.
21. Wait until `global_accountant_mirror_pending_transfers` is 0 on a quorum of
    guardians. If `global_accountant_mirror_timeouts_total` increased, find each
    message ID in the guardian timeout logs. Make sure that the snapshot holds
    each of these transfers.
22. Tell the guardians to set `--accountantNttActiveLedger=solana`.

After step 19 the deploy key can no longer upgrade the program. Each later
upgrade needs a guardian-signed `UpgradeContract` VAA, through the program's own
`upgrade_contract` instruction.

At this commit the two images measure 161,856 bytes (backfill) and 297,736 bytes
(operational). Both numbers move with every code change, so step 7 measures them
again.

Steps 9 to 15 are independent of each other, so you can send them in any order.

## Errors

The program returns `GlobalAccountantError` codes as
`ProgramError::Custom(code)`. It declares no `#[error_code]` enum of its own, so
Anchor's `+6000` offset does not apply.

| Code | Name | Cause |
|---|---|---|
| 1 | `InvalidInstructionData` | A malformed batch, a PDA account count that the entry count does not match, or a `BackfillNoReplay` batch over its commit log cap or log budget. |
| 2 | `InvalidPda` | The PDA address is not the derived address, or the account already holds data. |
| 7 | `AlreadyAccounted` | A `BackfillNoReplay` entry's bit is already set. |
| 25 | `InvalidModificationKind` | A `ModifyBalance` entry carries a `kind` byte other than 1 or 2. |
| 33 | `UnauthorizedCaller` | The payer is not `NTT_BACKFILL_AUTHORITY`. |
| 43 | `SameChainPeer` | A `TransceiverPeer` entry carries `dest_chain` equal to `chain`. |
| 49 | `CpiInvocation` | `BackfillNoReplay` runs under a CPI. |
| 50 | `InstructionNotFirst` | `BackfillNoReplay` is not the first instruction of its transaction. |

Anchor raises three more codes before a handler runs:

| Code | Name | Cause |
|---|---|---|
| 101 | `InstructionFallbackNotFound` | Empty instruction data, or a discriminator above 5. |
| 3010 | `AccountNotSigner` | The payer account carries no signature. |
| 4100 | `DeclaredProgramIdMismatch` | The runtime executes the image at another address. |

## Testing

- `just test` — the mollusk suites and the unit tests. The NTT backfill suites
  cover the wire parsers, every handler, authority isolation against the WTT
  artifact, and the program-id pin. `operational_parity` loads accounts that the
  backfill `.so` wrote into a mollusk that runs `ntt_global_accountant.so` at the
  same id, and settles a mainnet transfer through `submit_vaas`. The artifact
  check runs the built `.so`'s authority gate in an SBF VM.
- `just e2e-ntt-backfill` — the surfpool lifecycle. Instructions 0 to 5 run
  against a real validator and the real NoReplay program. The test checks every
  write for owner, length, rent and layout.
- `just e2e-ntt-cutover` — the cutover rehearsal. The loader swaps the backfill
  image for the operational image at one address, after which `submit_vaas`
  settles a backfilled transfer and rejects a backfilled sequence with
  `AlreadyAccounted`.
- `just e2e` — every surfpool suite of the workspace, including the two above.

## See also

- [`ntt-global-accountant`](../ntt-global-accountant/README.md) — the
  operational program this image seeds, and the instructions that read the state
  written here.
- [`global-accountant-backfill`](../global-accountant-backfill/README.md) — the
  sibling migration image for the WTT Global Accountant. It holds the five
  shared handlers without the two NTT-only arms.
