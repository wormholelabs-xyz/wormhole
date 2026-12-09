# Review: model fidelity and theorem statements of VaaGovernance and ReplayRegistry

Reviewer: independent skeptical review, 2026-12-08. Scope: `canton/verification/lean/VaaGovernance` (P1, P2, P5, P6, P11) and `canton/verification/lean/ReplayRegistry` (P7, P8), against `canton/core/daml/Wormhole/Core/*.daml` in this worktree.

## Summary

- Both packages build: `VaaGovernance` 38 jobs, `ReplayRegistry` 18 jobs, 0 warnings, 0 errors.
- No transliteration divergence was found that makes a theorem true of the model and false of the Daml.
- Five issues weaken what the reports claim. Two of them are composition gaps: the abstract parsers in `VaaGovernance`, and the consume-only ledger model in `ReplayRegistry`. One is a vacuous corollary pair in P8.3. The other two are a by-construction effect in P11 and a wrong upgrade count in the VG-2 finding text.
- No property is NOT ESTABLISHED. P2 is CONFIRMED. P1, P5, P6, P7, P8 and P11 are CONFIRMED WITH CAVEATS.

## Verdicts

| Property | Verdict | Main caveat |
|---|---|---|
| P1 | CONFIRMED WITH CAVEATS | Function-level result is exact. At choice level the signed `vaa.hash` is bound to the applied fields only through the abstract parser (R-1). ECDSA enters as a deterministic hypothesis. |
| P2 | CONFIRMED | None. |
| P5 | CONFIRMED WITH CAVEATS | Parser widths are a hypothesis that no Lean proof discharges (R-2). "Only the current set signs governance" binds signatures to `vaa.hash`, not to the applied payload (R-1). The genesis base case is not proved. |
| P6 | CONFIRMED WITH CAVEATS | The choice-level checks of `AttachGuardianPublicKeys` are outside the model. Completeness is partly proved (disclosed). |
| P7 | CONFIRMED WITH CAVEATS | The trie is one scope that changes only by consume steps. The implicit `Archive`, direct creates and a second root are outside the model (R-4, disclosed as owned by TLA+). |
| P8 | CONFIRMED WITH CAVEATS | The disjunctive "equal or keccak collision" forms are sound. The two "injective" corollaries have a hypothesis that is false for every 32-byte hash (R-3). `toHex` is assumed to be UTF-8. "One root per scope" needs TLA+. |
| P11 | CONFIRMED WITH CAVEATS | The scope signatories and controller in `FeeChargeEffect` hold by construction (R-5). "Controllers exactly payer and recipient" assumes the Splice `Allocation_ExecuteTransfer` controllers are executor, sender and receiver. |

## Required fixes, most severe first

1. **R-1 (weakens P1 at choice level, P5 a).** In `State.lean`, `WireFormatParsers` has no constraint. Every P5 (a) theorem holds for a parser that returns any `vaa.hash` with any `vaa.payload`, emitter and timestamp. Probe: `verifyVAA crypto gs vaa now = verifyVAA crypto gs {vaa with payload := p, bodyHexText := b} now` holds by `rfl` (`scratchpad/review/VaaProbe.lean`). "The current set signed this governance action" therefore needs P3: the digest is `keccak256(keccak256(body))`, and payload, emitter and timestamp are slices of that body. Fix: add a hypothesis structure `ParsedVaaFieldsAreBoundToHash parsers`, or instantiate `parsers` with the WireFormat parser, and state the P5 (a) theorems under it. At minimum, change the report text "only the current set signs governance" to "a quorum of the current set signed `vaa.hash`; the binding of `vaa.hash` to the applied payload is P3".
2. **R-2 (weakens P5 b).** `WireFormatParsersRespectWidths` (uint32 VAA timestamp, uint32 upgrade index, fee ≥ 0) is a hypothesis of `governanceOutcome_preserves_coreState_ensure`. No Lean proof discharges it. `VaaGovernance` does not import `WireFormat`. The Daml justifies all three fields: `bytesToInt` of 4-byte slices, and `parseGovernanceAmountWord` rejects 2^63 or more. `WireFormat/GovernanceTheorems.lean` proves `0 ≤ fee < 2^63` for the governance parser. Fix: prove the three fields against the WireFormat parser definitions and cite the lemma names in the report, or record the gap as open.
3. **R-3 (weakens P8.3; the report claims too much).** `emitterAddressFor_injective` and `claimedRootDigest_injective` assume that `keccak` has no collision on the whole preimage family. The family is infinite. A function that returns 32 bytes on every family member cannot be injective on it (pigeonhole), so the hypothesis is false for the real keccak. The hypothesis holds only for functions under which the digest functions abort. Probe: `id` satisfies the no-collision hypothesis, and `claimedRootDigest id … ≠ .ok _` for every input (`scratchpad/review/ReplayProbe.lean`, compiles). The two corollaries are vacuous for every injective keccak and inapplicable to the real one. Fix: remove the two corollaries or mark them as non-applicable. Make the `_or_keccak_collision` theorems the P8.3 result. Re-word the report line "The corollaries assume no collision on the preimage family".
4. **R-4 (weakens P7 at ledger level; disclosed).** `TrieConsumeStep` has consume exercises only. The Daml has three other ways to change the active nodes of a scope. (a) The implicit `Archive` choice of each node template, controlled by its signatories (gg for `GuardianGovernanceReplayNode`; consumer and gg for `ReplayNode`). It removes a node, so `TrieIsPartitioned` ("exactly one covering node") becomes false. This fails closed. (b) A direct `create` by the signatories. (c) A second root. The no-replay theorem is correct for consume-only histories. Fix: weaken `TrieIsPartitioned` to "at most one covering node", which still gives no-replay and is kept by `Archive`. Add a step constructor for archive. Keep (b) and (c) with TLA+ P9, and cite the TLA+ property name in the report.
5. **R-5 (cosmetic for P11).** In `Fees.lean`, `executeFeeAllocationInScope` returns `.allocationExecuted [payer, feeRecipient] payer …` as a literal. The `executedInScopeOfPayerAndFeeRecipient` fact is true by construction: it restates the template `signatory` and `controller` lines. It is not derived from Daml authorization. The `controllersAreExactlyPayerAndFeeRecipient` fact is about `{executor, sender, receiver}` of the fetched view. This matches Daml authority only if the Splice `Allocation_ExecuteTransfer` controller is exactly those three parties. Fix: write that assumption in the report "Assumptions" section with the Splice source location.
6. **R-6 (cosmetic, FINDINGS.md VG-2).** The impact says "after five GuardianSetUpgrades within 24 hours". From one stored set, four upgrades give five sets: genesis, three replaced, current. Pruning then drops the lowest active set. The correct count is four. The witness `prune_drops_active_set_beyond_capacity` uses sets with `members := []`, which fail the ensure, so it shows the prune rule and not a reachable state. Fix: change "five" to "four". Optionally build the witness from a live `CoreState` by four `governanceOutcomeFor` steps.
7. **R-7 (cosmetic, P5).** The ensure is enforced at `create`, so "the ensure is an inductive invariant" is a liveness result (an accepted VAA never aborts at `create`), not a safety result. The base case (`mkInitialCoreState` passes the ensure for a well-formed genesis set) is not proved. Fix: re-word the report, and add the base-case lemma or list it under Gaps.

## Package VaaGovernance

### Divergences

| # | Daml location | Lean location | Theorem affected | Severity |
|---|---|---|---|---|
| V-1 | `VAA.daml` `parseVAA`, `Governance.daml` `parseGovernance` (concrete, abort on error) | `State.lean` `WireFormatParsers` (abstract, no constraint) | P1 choice level, all P5 (a), P5 (b) via R-2 | weakens (R-1, R-2) |
| V-2 | `VAA.daml` `verifySecp256k1Signature (derSignature r s) digest (derPublicKey key)` | `Types.lean` `CryptoPrimitives.verifySecp256k1Signature r s digest key` (abstract) | P1 | cosmetic: DER inside the abstraction; a bad DER can only reject (disclosed) |
| V-3 | `GuardianSet.daml` `guardianAddressFromPublicKey` aborts on a malformed key | `CryptoPrimitives.guardianAddressFromPublicKey` total | P1, P6 liveness | cosmetic: every key that reaches it is well formed (65 bytes, `04`); soundness theorems are unaffected |
| V-4 | `State.daml` `addRelTime now (seconds 86400)` aborts after 9999-12-31; `Time` bounded | `expiryOfReplacedGuardianSet` unbounded `Int` | liveness only | cosmetic (disclosed) |
| V-5 | `expireCurrent` uses `error` (transaction abort), not `Left` | `Except.error` | none: both abort the transaction through `either assertFail pure` | cosmetic |
| V-6 | `State.daml` `AttachGuardianPublicKeys` checks `length ≤ 255` and `all checkHexValueIsWellFormed` before the pure function | not modelled | P6 completeness only | cosmetic (disclosed) |
| V-7 | `Fees.daml` `chargeFee` `fetch allocationCid`, `ExtraArgs`, `createAndExercise` authority | `Option FetchedAllocation`; effect is a literal | P11 | weakens the "scope" fact only (R-5) |
| V-8 | `Fees.daml` `leg.amount >= feeToDecimal feeUnits` (`Decimal`) | integer compare in 10^-10 units | P11 | none: `Numeric 10` is exact; `feeUnits < 2^63` fits `intToDecimal` |

The following checks found no divergence:

- Check order in `verifyVAA`, `verifyGuardianSignature`, `checkGuardianAddressesAreWellFormed`, `attachGuardianPublicKeysToSet`, `applyGovernance` (all four actions), `governanceOutcomeFor`, `checkGovernanceKeepsGenesisFields`, `checkOnlySetMessageFeeChangesTheMessageFee`, `checkGovernanceBoundsGuardianSets` and `coreStateWithAttachedGuardianPublicKeys`.
- `quorum` uses `Int.tdiv`, the Daml truncation.
- `truncateToWholeSecond` uses `Int.tmod` and the same negative correction.
- `isActiveAt` uses non-strict `<=` on truncated seconds.
- `checkIsStrictlyAscending` uses strict `<`.
- The `Optional` order puts `None` below `Some`.
- `DA.Map` with ascending keys: `toList` order, `filter`, `fromList` (last entry wins), `insert` and `alter`.
- `pruneStoredGuardianSets` drops the lowest keys. `max 0 (n - 4)` is natural-number subtraction.
- `Map.fromList` on addresses: the last entry wins (`lookupLastEntryForAddress`).
- `DA.List.Total.!!` gives `None` for a negative index.
- `dedupSort` gives the same canonical list under any strict total order.
- The hex width rules of `GuardianAddress` and `GuardianPublicKey` (lowercase, exact length, leading `04`).
- The record update in `checkAttachChangesOnlyTargetSetKeys`.
- All eleven ensure conjuncts of `CoreState`.

### Theorem statements

- P1 `verifyVaa_accepted_implies_quorum_of_distinct_signers`: not vacuous. `Signed` is universally quantified, so the strongest instance is "some `(r, s)` verifies". `hWellFormed` follows from the `CoreState` ensure. The conclusion has distinct positions, distinct keys, each key at its member, each key deriving its address, and the quorum count. This matches the plan.
- P2: the statements match the plan. `two_quorums_share_more_than_one_third` is stated for duplicate-free position lists, which the P1 conclusion supplies (strict ascent).
- P5: `CoreStateIsLive` is satisfiable (the ensure plus sorted keys). `guardianSetUpgrade_accepted_installs_next_set` states "+1", "no expiry", "exact addresses", "replaced set kept with expiry `now + 86400·10^6`" and "no other set added". These match the Daml. The fee timestamp theorem gives strict rise. See R-1, R-2 and R-7.
- P6: `attach_changes_only_target_set_keys` covers the other fields, the other sets, addresses, expiry, the count rising by exactly n, the derivation of each key and keeping existing keys. This matches "only target-set keys change".
- P11: see R-5. The theorems for a fee of 0 or below are exact.

### Soundness hygiene

- A grep of both packages finds no `sorry`, `admit`, `axiom`, `native_decide`, `implemented_by`, `extern`, `unsafe`, `partial def`, `opaque` or `set_option`.
- Build output: 22 theorems print `[propext, Classical.choice, Quot.sound]` and 6 print `[propext, Quot.sound]`. No theorem prints `sorryAx` or `Lean.ofReduceBool`.

## Package ReplayRegistry

### Divergences

| # | Daml location | Lean location | Theorem affected | Severity |
|---|---|---|---|---|
| R-a | Templates `ReplayNode` and `GuardianGovernanceReplayNode`: implicit `Archive`, direct `create` | `TrieConsumeStep` (consume only) | `reachable_trie_keeps_invariant`, `trie_from_empty_root_…`, the genesis-reachable theorems | weakens (R-4) |
| R-b | `Text` (any code points) for prefix, suffix and digest | `List (Fin 16)` | all P7 | cosmetic: every node field passes `checkHexValueIsWellFormed` at `ensure`, and the digest passes the first `assertMsg` of `consumeDigestIntoTrieNode` |
| R-c | `DA.Set` (ordered, `Set.size`) | duplicate-free list; `Nodup` is part of `TrieNodeIsWellFormed` | split threshold | none: `length = Set.size` under `Nodup` |
| R-d | `checkTrieNodeRecordsDigest` relies on `&&` being lazy | `if … then parse else false` | P7.5 last conjunct | none: the Daml comment in `VAA.daml` relies on the same short-circuit |
| R-e | `utf8Bytes text = parseHexTextOrAbort (toHex text)` | `String.utf8Encode` of `List Char` | P8.2, P8.3 | cosmetic: assumes that `DA.Crypto.Text.toHex` returns UTF-8 hex (disclosed); the differential vectors are the check |
| R-f | `keccak256` builtin | abstract `keccak : HexBytes → HexBytes` | P8.3 | sound in the disjunctive form; R-3 for the corollaries |
| R-g | `consumeClaimedRootDigestAndChargeClaimFee` after the consume | abstract `chargeClaimFee` | P8.5 choice level | none: it can only add failures |

The following checks found no divergence:

- Check order in `consumeDigestIntoTrieNode`: well-formed digest, then cover, then suffix parse, then membership, then split.
- The split condition `Set.size consumed < 128 || depth == 63` is strict, and the node splits at exactly 128.
- `addToBucket` with `T.take 1` and `T.drop 1`; `insertWith Set.union` is commutative.
- The 16 children come from `T.explode "0123456789abcdef"`, empty children included.
- `coveringChildPrefix = prefix <> take 1 suffix`.
- `createTrieConsumeResult` checks for 16 children and looks up the covering child by prefix.
- The `ensure` shape rule (prefix 0 to 63 nibbles, suffix exactly `64 - |prefix|` nibbles).
- The order of the pins in `consumeGovernanceDigest`, `consumeNttGuardianGovernanceTrieDigest`, `consumeClaimedRootDigest` and `VerifyAndConsumeVAA`.
- The namespace predicates, `checkReplayNamespaceIsPrefixedHash` included.
- `intToBytesN` (Daml `/` and `%` on non-negative values equal Lean `/` and `%`).
- `lenPrefixed` (4-byte length; aborts at 2^32 bytes or more).
- The `claimedRootDigest` guards (empty namespace, 32-byte result).
- `mkInitialClaimedRootsNode` (`Set.fromList` removes duplicates).

### Theorem statements

- `TrieIsWellFormed` and `TrieIsPartitioned` are satisfiable (`emptyRootTrie_is_wellFormed_and_partitioned`, `genesis_claimed_roots_node_records_exactly_the_governance_claims`). The P7 theorems are not vacuous.
- `TrieConsumeStep` lets any active node take any digest, so the no-replay theorem covers every covering-node choice an attacker could make within one scope.
- `TrieIsPartitioned` quantifies over all 64-nibble digests, not only recorded digests. This is the correct strength.
- P8.3: see R-3. The `_or_keccak_collision` statements name the two colliding preimages explicitly. This is the correct form.
- C-1 (an NTT namespace is "outside the core") is a correct correction of the plan wording. It has no security impact: an integrator `ReplayNode` with an `ntt:` namespace is a different template from the gg trie.

### Soundness hygiene

- The same grep is clean.
- All 34 top theorems print `[propext, Classical.choice, Quot.sound]`.
- `Encoding.lean` opens a `noncomputable section`. This does not affect soundness.

## Probes

The probes are scratch files outside the build. Both compile against the package (`lake env lean <file>`).

- `/private/tmp/claude-501/s/351174213838/scratchpad/review/VaaProbe.lean`: `verifyVAA` does not depend on `payload` or `bodyHexText` (`rfl`). It also defines a parser instance that returns a fixed VAA and action, which every P5 (a) theorem admits.
- `/private/tmp/claude-501/s/351174213838/scratchpad/review/ReplayProbe.lean`: `id` satisfies the no-collision hypothesis of `claimedRootDigest_injective`, and `claimedRootDigest id …` never succeeds.
