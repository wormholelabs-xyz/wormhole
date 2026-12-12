# Fidelity review of the TLA+ ledger model (P9, P10)

Reviewed: `canton/verification/tla/CoreLedger.tla`, the nine main configurations, the six
mutation configurations, `run_tlc.sh`, `check_single_invariant.sh` and
`reports/ledger-model.md`, against `canton/core/daml/Wormhole/Core/{State,Replay,Fees,Setup}.daml`
at `2fa9782f3`.

Experiments use a copy of the model, `canton/verification/tla/review/CoreLedgerReview.tla`.
The original model and its configurations are unchanged. The copy adds switches only. With
every switch at its default it reproduces the original state counts exactly (Governance
569/110, Claims 9,009/636, Emitters 195,969/14,424, Replay 395,953/39,780). Review
configurations, logs and the run scripts are in `canton/verification/tla/review/`.

Switches of the review copy:

| Constant | Effect |
|---|---|
| `DisabledPins` | Drops one named pin: `govNodeGg`, `govNodeNs`, `verifyNodeGg`, `verifyNodeConsumer`, `nttNodeGg`, `nttNodeNs`, `claimNodeGg`, `claimNodeNs`, `claimCoreGg`, `registerCoreGg`, `publishCoreGg`. The original mutation drops all gg pins at once and no namespace pin. |
| `UniformDigests` | VAA digests and claim digests get one length (5 letters) with disjoint value ranges. The original gives them different lengths (3 and 4). |
| `VictimEnabled` | Adds an honest integrator `victim` that acts with its own authority only. It claims `(victim, app)` with `expectedGuardianGovernance = gg`, and it calls `VerifyAndConsumeVAA` with any CoreState and any ReplayNode the adversary hands it. New step properties: `VictimAcceptsOnlyRealVaas`, `VictimAcceptsOnce`. |
| `SlotRuleEnabled` | `FALSE` drops the free-slot rule of `CreateContract`. |
| `MaxShadowCopies` | Bound of the copy constraint (original 1). |
| `AllDirectDigests` | Direct node exercises take every digest (original: one per length). |
| `ExtraVaaNames` | Extra catalog: `gsu23` (index 3), `feeOld` (SetMessageFee, fee 2, timestamp 3, own digest), `msg2`, `msg0s2` (body of `msg0` signed by set 2). |

Also added: `NttTrieConsumesOnlyViaNttPath` (strict form of one clause of
`RealTrieConsumesOnlyViaItsPath`), `RegistriesHaveMultiplicityOne`, and coverage witnesses
`Unreached_VictimAccepted`, `Unreached_GuardianSetIndexThree`, `Unreached_SecondFeeChange`,
`Unreached_IntegratorNttNamespaceRoot`.

## Summary

No divergence found invalidates a P9 or P10 result. No attack on the real core
contracts was found. Each P9 and P10 property gets a qualified verdict (last section). The
model is a faithful transliteration of the Daml authorization structure. The defects
below weaken what the green runs prove; they do not hide a known attack.

The three most important defects:

1. **D-1 Digest typing masks the claimed-roots namespace pin.** The model gives VAA digests
   3 letters and claim digests 4 letters, and `TrieConsumeAllowed` requires the digest
   length of the node's namespace. In Daml every digest is 32 bytes. Drop the
   `claimedRootsNode.namespace == claimedRootsNamespace` pin (the `claimNodeNs` mutation)
   and the original model still reports no error: a claim digest cannot enter a 3-letter
   trie. With `UniformDigests = TRUE` the same mutation fails in 6 states: the claim consumes
   into the real core governance trie, and a second root follows. So the green runs do not
   show that this pin is needed, and no namespace pin is mutation-tested in the original suite.
2. **D-2 No honest party distinct from the adversary.** `consumerA` is the honest user of the
   P10 checks and also part of `AdversaryAuthority`. So P9.6 is shown only for real-gg
   contracts, not for an honest integrator that receives shadow contract ids. The review copy
   adds a `victim` integrator. TLC shows the victim accepts only guardian-signed VAAs on the
   real gg, once each, with the pins on and also with every pin dropped (exhaustive on a small
   configuration; 10.66 million distinct states without a violation on a large one).
3. **D-3 Mutation suite drops all gg pins at once.** It shows the pin set is needed, not that
   each pin is. Per-pin runs show three pins are redundant with Daml authorization
   (`verifyNodeGg`, `verifyNodeConsumer`, `nttNodeGg`), and the other eight are each
   load-bearing (table below).

## 1. Divergence table

Severity: **invalidates** (a green result could be wrong), **weakens** (the result proves
less than the report states), **cosmetic** (no effect on any verdict).

| # | Daml location | TLA+ location | Divergence and impact | Severity |
|---|---|---|---|---|
| D-1 | `Replay.daml` `consumeDigestIntoTrieNode` (all digests 64 nibbles); `State.daml` `consumeClaimedRootDigest` namespace pin | `VaaDigestLength`, `ClaimDigestLength`, `DigestLengthOfNamespace`, `TrieConsumeAllowed` | Per-namespace digest length is an extra guard the Daml does not have. It makes cross-tree consumes of claim digests impossible by typing. The `claimNodeNs` mutation goes undetected (run `M_claimNodeNs_Claims`: no error; with uniform digests `M_claimNodeNs_Claims_U`: violated in 6 states). | weakens |
| D-2 | All integrator-facing choices (`VerifyAndConsumeVAA`, `ClaimReplayRoot`) | `AdversaryAuthority`, `HonestUserAuthority` | The honest user is in the adversary coalition. No run checks an honest third party that is handed shadow cids. Closed by the review copy (`VictimStep`): holds. | weakens (closed in review copy) |
| D-3 | Each gg pin | `PinChecksEnabled` | Collective mutation only. Per-pin results in section 3. The report's argument that `VerifyAndConsumeVAA`'s node gg pin is backed by authorization is confirmed by TLC (`M_verifyNodeGg_ReplayShadow`: no error). | weakens |
| D-4 | `State.daml` namespace pins in `consumeGovernanceDigest`, `consumeNttGuardianGovernanceTrieDigest`, `consumeClaimedRootDigest` | not under `PinChecksEnabled` | Never mutated in the original suite. Review: `govNodeNs` and `nttNodeNs` are load-bearing (detected by `RealTrieConsumesOnlyViaItsPath`); `claimNodeNs` is load-bearing only with uniform digests (D-1). | weakens |
| D-5 | `RealTrieConsumesOnlyViaItsPath` clause for NTT gg tries | `ReplayStepViolations` | The clause allows path `"claim"` into an NTT gg trie. No core path does that; a claim that consumes into an NTT trie is exactly the `claimNodeNs` defect. The strict form `NttTrieConsumesOnlyViaNttPath` (review copy) fails in 2 states under that mutation; the original clause misses that consume and the run is caught only through the core governance trie. | weakens |
| D-6 | `State.daml` `ClaimReplayRoot` (any consumer, any namespace outside the core) | `ClaimPairs`, `HasClaimDigest`, `ClaimReplayRoot` namespace set `{app, ntt:m, wormhole-core:governance}` | Claims of pairs outside the 9-entry table are disabled: `(shadowGg, app)`, `(operator, app)`, `(consumerA, ntt-governance:g)` cannot be claimed. Each excluded pair is symmetric with an included one (another adversary consumer, the `ntt:m` C-1 case). | cosmetic |
| D-7 | `ReplayNode` ensure (no namespace restriction); `GuardianGovernanceReplayNode` ensure | `CreateCandidates` | Shadow creates are roots only (empty prefix and set), `ReplayNode` only in `app`, gg nodes only in three namespaces (no `ntt-governance:g`), `CoreState` only at index 0 with fee 1. Every real choice pins gg on each contract argument it uses with authority (section 2), so shadow field values do not reach real state. | cosmetic |
| D-8 | `applyGovernance` `GuardianSetUpgrade`: `guardianSetMembersWithKnownKeys` carries keys from earlier sets | `GovernanceSuccessor`: new set `keyed = FALSE` | Daml keys a returning member at upgrade time; the model needs an extra `AttachGuardianPublicKeys` step. The model's reachable CoreStates are a superset of the Daml ones (attach is permissionless, same clock). | cosmetic |
| D-9 | `GuardianSet` per-member keys; `verifyVAA` quorum of keyed signers | `keyed` boolean per set | All-or-nothing abstraction. A partly keyed set with a keyed quorum verifies in Daml, not in the model. Affects P10 liveness only (the model is stricter); P1/P6 in Lean cover the quorum. | cosmetic |
| D-10 | `PublishMessage`, `RegisterEmitter`, claims: pin before the charge and pin after the charge | one `PinHolds` per path | Contracts are immutable within a transaction and `ChargeFee` returns the same contract's gg, so the after-charge pin is redundant. Not modelled separately. | cosmetic |
| D-11 | `chargeFee` allocation checks, `FeeChargeAuthorityScope`, `Allocation_ExecuteTransfer` | `ChargeAllowed` (payer and recipient not gg) | Token layer abstracted (P11, Lean). Inside the real `ChargeFee` body the authority is `{gg, feeCustody, payer}`; feeCustody authority reaches the allocation's execute body. Safety rests on the instrument-admin signature check (P11). | cosmetic for P9 (P11 scope) |
| D-12 | `ParseAndVerifyVAA`, `GetGuardianGovernance`, top-level `ChargeFee` / `ChargeMessageFee` | not modelled | Read-only or self-paid. Note: `ParseAndVerifyVAA` on a shadow CoreState returns a "verified" VAA and no gg; an integrator that uses it with an untrusted cid must pin `GetGuardianGovernance` itself. Outside the model. | cosmetic (integrator guidance) |
| D-13 | NTT package bodies that hold gg authority | `NttCallerStep` (only `VerifyAndConsumeGuardianGovernanceVAA`, `ClaimGuardianGovernanceReplayRoot`) | A trust assumption, not a divergence: NTT code is not in this repository. With gg authority an NTT body could also exercise `ConsumeGuardianGovernanceDigest` directly, archive gg contracts or create gg-signed contracts. Every P9 result is conditional on NTT bodies using gg authority only through the two choices (Daml comment in `Replay.daml` GROWTH). | weakens (scope) |
| D-14 | `SetMessageFee` timestamp order | catalog `fee0`/`fee1` share one digest | The timestamp guard is never load-bearing in the original runs: the only second fee VAA has the same digest, so the replay trie rejects it first. Review catalog adds `feeOld` (own digest, older timestamp); `L_Governance_gs3` exercises the guard. | cosmetic (closed in review copy) |
| D-15 | `FeeWithdrawalAuthorization` | created only | No invariant bounds real authorizations per VAA digest; `GovernanceAppliedOnce` covers it indirectly. | cosmetic |
| D-16 | `EmitterRegistry`, `ReplayRootRegistry` singleton | `OperatorOnlyReprices` uses `Cardinality` of a set | Multiplicity not checked. Review invariant `RegistriesHaveMultiplicityOne` holds (`W_reg`). | cosmetic |

Checked and found faithful (no row): signatories of all eight templates; controllers of
every core choice; consuming versus nonconsuming (`CoreState` choices other than
`SubmitGovernanceVAA` and `AttachGuardianPublicKeys` are nonconsuming; `RegisterEmitter`,
`PublishMessage`, `RetireEmitter`, the fee and admin choices, both node consumes are
consuming; `ClaimReplayRoot` and `ClaimGuardianGovernanceReplayRoot` are nonconsuming);
body authority = signatories of the exercised contract + controllers, at every nesting
level; fetch authorization (one stakeholder); create authorization (all signatories);
ensure re-checked on every create in `Commit`; implicit `Archive` with all signatories as
controllers; the replay node consumer/namespace/gg pins; the claimed-roots gg and namespace
pins; `consumer /= gg` checks; trie consume rule (cover, membership before split, grow at
the deepest prefix, split into every child, over-full children); `isActiveAt` uses `<=`;
`pruneStoredGuardianSets`; guardian-set index `+ 1`; genesis contracts and the pre-consumed
claim digests of `mkInitialClaimedRootsNode`. Order of asserts never matters in the model
because a failed transaction has no effect and every assert is a guard; I found no Daml
path where order changes the committed effect.

## 2. Restriction analysis

**Why shadow contract contents cannot reach real state (manual argument).** Every real
choice that takes a contract id and acts on it with authority pins that contract's gg to the
real gg: `SubmitGovernanceVAA` (node gg, namespace), `VerifyAndConsumeVAA` (node consumer,
namespace, gg), `VerifyAndConsumeGuardianGovernanceVAA` (node namespace, gg),
`ClaimReplayRoot` / `ClaimGuardianGovernanceReplayRoot` (claimed-roots node gg and namespace,
CoreState gg), `RegisterEmitter` (CoreState gg), `PublishMessage` (CoreState gg). So the guard
of each real transition depends only on real contracts and argument values, never on shadow
multiplicity or shadow field values. All four reductions below touch only shadow state.

| Reduction | Can it hide an attack? | Test |
|---|---|---|
| `CONSTRAINT ShadowCopiesAtMostOne` | TLC checks invariants on a state that violates the constraint and only stops expanding it (checked on a scratch spec). So a violation committed in the same step as a duplicate is still reported. Real-gg multiplicities are unconstrained. By the argument above, the pruned successors differ only in shadow state. | `R_GovernanceShadow_copies2` (`MaxShadowCopies = 2`) |
| Free-slot rule of `CreateContract` | It forbids two different shadow contracts in one slot (for example a shadow CoreState with real members next to one with fake members, or a new shadow root next to a split shadow trie). Same argument. | `R_*_noslot` runs |
| One digest per length for direct node exercises | Direct exercises on a real node need gg (both node templates have gg as controller); authorization rejects every digest alike. | `AllDirectDigests = TRUE` in the `R_*` runs |
| Candidate menu (D-7) and claim table (D-6) | Same argument; excluded cases are symmetric with included ones. | partly in `V_*` (shadow `ReplayRootRegistry` added) |
| Small bounds | See section 4. |  |
| `direct` group only in `GovernanceShadow.cfg` | `DirectConsumeDigest` on a `ReplayNode` never fires in any original run (that config has no ReplayNode template). | `R_ReplayShadow_noslot_direct` |

Relaxation runs (review copy, 16 workers). "Partial" = cap reached with no violation; TLC
explores breadth-first, so every behavior up to the last completed level is checked.

| Run | Relaxation | States generated / distinct | Depth or BFS level | Time | Result |
|---|---|---|---|---|---|
| `R2_EmittersShadow_noslot` | slot rule off | 4,644,865 / 139,264 | 28 (complete) | 31 s | no error |
| `R2_EmittersShadow_copies2` | 2 identical shadow copies | 55,361,719 / 2,007,666 | 60 (complete) | 270 s | no error |
| `R2_ClaimsShadow_noslot` | slot rule off | 26,392,647 / 1,294,110 | level 17 of ~21 | 600 s cap | partial, no error |
| `R2_ReplayShadow_noslot_direct` | slot rule off, `direct` group on (ReplayNode direct consumes) | 47,843,582 / 4,678,226 | level 17 of ~24 | 600 s cap | partial, no error |
| `R2_GovernanceShadow_noslot` | slot rule off | 83,942,886 / 5,254,137 | level 18 of ~25 | 600 s cap | partial, no error |
| `R_GovernanceShadow_noslot` | slot rule off, every direct digest | 145,480,444 / 28,471,119 | level 13 of ~25 | 900 s cap | partial, no error |
| `R_GovernanceShadow_copies2` | 2 copies, every direct digest | 150,728,923 / 26,853,622 | level 13 of ~25 | 900 s cap | partial, no error |
| `U_ClaimsShadow` | uniform digests (D-1) | 1,333,729 / 91,584 | 21 (complete) | 36 s | no error |
| `U_ReplayShadow` | uniform digests | 841,429 / 74,088 | 24 (complete) | 12 s | no error |
| `U_GovernanceShadow` | uniform digests | 4,148,833 / 300,528 | 25 (complete) | 31 s | no error |
| `U_Claims` | uniform digests | 7,873 / 576 | 9 (complete) | 1 s | no error |

Conclusion: no relaxation found a violation. The relaxed runs that complete (Emitters) agree
with the manual argument; the others are bounded-depth evidence only. Every main shadow
configuration also passes with uniform digests, so D-1 does not hide a violation in the
unmutated model.

## 3. Invariant issues

**Vacuity.** Every history variable is written by `Commit` (`everConsumed`,
`appliedGovernance`, `rootedTries`, `issuedEmitters`, `retiredEmitters`,
`publishedMessages`) and has a coverage witness that TLC reaches. No invariant ranges over a
variable that is never written.

**Statement strength against the plan.**

- P9.1: matches "no digest accepted twice per trie" for real-gg tries. The partition and
  history invariants are stronger than the plan. `RealTriesPartitionDigestSpace` checks only
  tries in `rootedTries`; a real trie created without an empty root would escape it, but
  `RealTriesRecordExactlyTheHistory` still checks its contents. D-5 weakens the path clause.
- P9.2: digest-based "applied at most once" plus "current set, guardian-signed". Matches the plan.
- P9.3: singleton with multiplicity 1, index `+ 1` only through a real upgrade. Matches.
- P9.4: one empty root per trie key (template, consumer, gg, namespace). Detection keys on
  "empty prefix and empty set"; the partition invariant (multiplicity 1, one covering node)
  backs it for rooted tries.
- P9.5: identity `(owner, emitterId)` under the real gg, which with P8 (Lean, injective
  `emitterAddressFor`) is the emitter address. Matches.
- P9.6: limited to real-gg tries and real-path charges. Shadow `FeeWithdrawalAuthorization`
  (custody must check its gg), shadow emitter messages (watcher derives the address from
  `registrar`) and `ParseAndVerifyVAA` are outside it. D-2 closed in the review copy.
- P9.7: by construction once the CoreState pin holds; token-level routing is P11.
- P9.9: matches; multiplicity gap D-16 (holds in review).
- P10 `OperatorControlsOnlyFeeAdminChoices`: a check of the hand-written table
  `ContractFixedControllers`, not of the Daml. With `admin = operator` and `gg /= operator`
  it holds by construction; it adds nothing beyond the transcription, which I checked by
  hand against the Daml (correct). `OperatorIsNeverACoreSignatory` and
  `OperatorSignsNothing` are real checks. "Required confirmer" in the plan includes Canton
  hosting (which participant confirms for gg); that is topology and outside the model.
  Flexible controllers do not make `onboardingFeeAdmin` an observer, so the operator is not
  an informee of `RegisterEmitter` or the claims.
- P10 liveness: `ENABLED` invariants for `consumerA` alone. Not a fairness property: it
  does not show an honest submitter wins against contention. The original report states this.

**Mutation coverage (per pin, review copy).** Each run drops one pin; TLC stops at the first violation.

| Pin dropped | Config | Result |
|---|---|---|
| `govNodeGg` (`consumeGovernanceDigest` node gg) | GovernanceShadow | `GovernanceAppliedOnce` violated, depth 9 |
| `govNodeNs` (core governance namespace) | GovernanceShadow / Governance | `RealTrieConsumesOnlyViaItsPath` violated, depth 3 / 4 |
| `verifyNodeGg` (`VerifyAndConsumeVAA` node gg) | ReplayShadow | no error (107,016 distinct): authorization backs it |
| `verifyNodeConsumer` | ReplayShadow | no error (107,016 distinct): authorization backs it |
| `nttNodeGg` | ReplayShadow | no error (107,016 distinct): authorization backs it |
| `nttNodeNs` | Replay (also uniform digests) | `RealTrieConsumesOnlyViaItsPath` violated, depth 6 |
| `claimNodeGg` | ClaimsShadow | `RealTriesPartitionDigestSpace` violated, depth 6 |
| `claimNodeNs` | Claims (original typing) | **no error (636 distinct): masked by D-1** |
| `claimNodeNs` | Claims / ClaimsShadow, uniform digests | `RealTrieConsumesOnlyViaItsPath` violated, depth 6 / 4; `OneRootPerConsumerNamespace` alone: violated, depth 6; `NttTrieConsumesOnlyViaNttPath` alone: violated, depth 2 |
| `claimCoreGg` | Claims | `ShadowContractsAreHarmless` violated, depth 6 |
| `registerCoreGg` | Emitters | `ShadowContractsAreHarmless` violated, depth 7 |
| `publishCoreGg` | Emitters | `ShadowContractsAreHarmless` violated, depth 8 |

The redundant pins are defense in depth (the project standard asks for two checks per
property); keep them.

**Victim integrator (D-2).**

| Run | Setup | Result |
|---|---|---|
| `V_small` | victim on; shadow CoreState, ReplayNode, gg node, ReplayRootRegistry; consume, claim, archive; VAAs msg0, fakeGsu | no error; 61,153 states, 7,056 distinct, depth 19, 2 s |
| `V_small_nopins` | as above, `verifyNodeGg` and `verifyNodeConsumer` dropped | no error; 7,056 distinct |
| `V_small_allpinsoff` | as above, every gg pin dropped | `VictimAcceptsOnlyRealVaas`, `VictimAcceptsOnce`: no error; 11,760 distinct |
| `V_small_cov` | witness `Unreached_VictimAccepted` | violated at depth 5 (the victim does accept) |
| `V_ReplayShadow` | victim on; + ntt, direct; VAAs msg0, fakeGsu, partial; NTT caller on | no violation in 92.8 M states / 10.66 M distinct (BFS level 17) before the 20-minute cap |

Reason it holds without pins: a victim trie needs the victim's signature, and the victim
claims only with `expectedGuardianGovernance = gg`. A shadow CoreState can only be used
with a trie the victim co-signed with the shadow gg, which never exists.

**Other coverage added.** `Unreached_IntegratorNttNamespaceRoot` violated at depth 3 in
Claims (the C-1 integrator `ntt:m` root is reached; the original report asserts this
without a witness). `Unreached_GuardianSetIndexThree` violated at depth 10 and
`Unreached_SecondFeeChange` at depth 8 in `L_Governance_gs3`.

## 4. Larger-bound runs

16 workers, Apple silicon, cap 20 minutes. Review copy; "U" = uniform 5-letter digests.

| Run | Change from the original config | States generated / distinct | Depth | Time | Result |
|---|---|---|---|---|---|
| `L_Governance_gs3` | + `gsu23` (index 3), `feeOld` (older fee VAA, own digest); U; `MaxTime 3`; `SplitThreshold 2`; 2 stored sets | 2,541 / 520 | 13 | 1 s | no error |
| `L_Governance_gs3_cap4` | as above; `SplitThreshold 1`; 4 stored sets | 3,997 / 1,000 | 13 | 1 s | no error |
| witnesses | `Unreached_GuardianSetIndexThree`, `Unreached_SecondFeeChange` | | 10, 8 | | violated (reached) |
| `L_GovernanceShadow` | + `gsu12`, `fee1`; `MaxTime 2`; `SplitThreshold 2` | 32,002,333 / 2,117,808 | 32 | 170 s | no error |
| `L_Replay` | + `gsu12`, `msg0s2` (msg0 body signed by set 2); U; `MaxTime 3`; `SplitThreshold 2` | 16,253,053 / 1,461,384 | 24 | 421 s | no error |
| `L_Emitters` | + `feeOld`; U; `MaxEmitterId 2`; `MaxEmitterSequence 3`; `MaxOnboardingFee 3`; fee candidates `{0, 1, 3, 4}` | 27,225,841 / 1,623,600 | 21 | 151 s | no error |
| `L_OperatorOffline` | + `gsu12`; `MaxTime 2`; `MaxEmitterId 1`; `MaxEmitterSequence 2` (P10 `ENABLED` invariants included) | 85,369,294 / 9,165,104 | level 17 | 1200 s cap | partial, no error |

The original runs use guardian set indices 0 to 2, `SplitThreshold 1` and clock 0 to 2. The
larger runs reach index 3, a split threshold of 2 (so a node holds two entries before it
splits), a clock of 3, a fee change ordered by timestamp across distinct digests, a body
re-signed by a third set, three emitter ids and four sequences. No violation.

## 5. Verdicts

| Property | Verdict | Basis and caveats |
|---|---|---|
| P9.1 no replay per trie | CONFIRMED WITH CAVEATS | Holds in every run, original and review, including uniform digests and larger bounds. Caveats: bounded; conditional on NTT gg-authority bodies using only the two gg choices (D-13); the path invariant is weaker than stated (D-5); the claimed-roots namespace pin is shown load-bearing only in the review copy (D-1). |
| P9.2 governance applied once, current set only | CONFIRMED WITH CAVEATS | Holds; `govNodeGg` and `govNodeNs` mutations detected. Bounded (index up to 3 in review). Re-genesis not modelled. |
| P9.3 one real CoreState, index rises by one | CONFIRMED WITH CAVEATS | Holds up to index 3. Re-genesis and package upgrades not modelled. |
| P9.4 one root per (consumer, namespace) | CONFIRMED WITH CAVEATS | Holds, also with uniform digests. `claimNodeGg` detected in the original typing; `claimNodeNs` only with uniform digests (D-1). |
| P9.5 emitter identity, ids, retirement, sequences | CONFIRMED WITH CAVEATS | Holds up to 3 ids and 4 sequences. Conditional on D-13 (gg authority could create an `Emitter`) and on the watcher deriving the address from `registrar` (shadow emitters publish with `registrar = shadowGg`). |
| P9.6 shadow contracts harmless | CONFIRMED WITH CAVEATS | Holds for real-gg contracts; per-pin mutations detected for each non-redundant pin. Honest-integrator scope added in the review copy (holds, also with every pin dropped). Outside: `ParseAndVerifyVAA` on an untrusted cid (D-12), shadow `FeeWithdrawalAuthorization` at the custody layer. |
| P9.7 fees go to feeCustody | CONFIRMED WITH CAVEATS | Holds; three CoreState pin mutations detected. Token-level routing is P11 (Lean). |
| P9.8 (= P10) | see P10 | |
| P9.9 operator only reprices | CONFIRMED WITH CAVEATS | Holds with an adversarial operator and out-of-bound fee candidates; registry multiplicity added in review (holds). |
| P10 operator never a signatory | CONFIRMED | `OperatorIsNeverACoreSignatory`, `OperatorSignsNothing` hold in every run. |
| P10 operator never a controller of a core path | CONFIRMED WITH CAVEATS | `OperatorControlsOnlyFeeAdminChoices` checks a hand-written table, not the Daml; I re-checked the table by hand against the Daml and it is correct. |
| P10 operator never a required confirmer | NOT ESTABLISHED | Confirmation is Canton topology (which participants host gg and feeCustody). The model has no topology. Ledger-level part holds: the operator is not an informee of any core path except the fee admin choices. |
| P10 honest paths stay enabled with the operator offline | CONFIRMED WITH CAVEATS | Six `ENABLED` invariants hold (exhaustive in the original bounds; 9.17 M distinct states without a violation in `L_OperatorOffline`). Not a fairness property; one honest party only (`consumerA`, also in the adversary). |

## Required fixes, most severe first

1. **D-1 / D-4.** Give VAA digests and claim digests one length with disjoint ranges in
   `CoreLedger.tla` (as `UniformDigests` in the review copy), and add per-pin mutations for
   the namespace pins (`govNodeNs`, `nttNodeNs`, `claimNodeNs`). Without this, the green
   runs do not show that the claimed-roots namespace pin is needed.
2. **D-13.** State in `ledger-model.md` that every P9 result assumes NTT bodies use gg
   authority only through `VerifyAndConsumeGuardianGovernanceVAA` and
   `ClaimGuardianGovernanceReplayRoot`, and add that to the NTT review checklist.
3. **D-3.** Replace the all-pins mutation with per-pin mutations (section 3 table). Record
   that `verifyNodeGg`, `verifyNodeConsumer` and `nttNodeGg` are redundant with
   authorization (defense in depth).
4. **D-2.** Adopt the victim integrator (`VictimStep`, `VictimAcceptsOnlyRealVaas`,
   `VictimAcceptsOnce`) in the main model and a main configuration.
5. **D-5.** Change the NTT clause of `RealTrieConsumesOnlyViaItsPath` to `path = "ntt"`.
6. **P10 wording.** Mark "required confirmer" as out of model (topology) and describe
   `OperatorControlsOnlyFeeAdminChoices` as a table check.
7. **D-12.** Document for integrators that `ParseAndVerifyVAA` and `VerifyAndConsumeVAA`
   do not return the gg, so a caller with an untrusted CoreState cid pins
   `GetGuardianGovernance` (for `VerifyAndConsumeVAA` the consumer co-signature already
   protects it, as the victim runs show).
8. Cosmetic: D-6, D-7 (extend the claim table and create menu), D-14 (keep `feeOld`),
   D-16 (`RegistriesHaveMultiplicityOne`), witness for the C-1 root.

## Commands

From `canton/verification/tla/review`:

```sh
./mkcfg.sh ../Claims.cfg M_claimNodeNs_Claims_U.cfg UniformDigests=TRUE 'DisabledPins={"claimNodeNs"}'
./run.sh M_claimNodeNs_Claims_U.cfg 600      # one run, log in logs/
./bound_runs.sh                              # section 4
./relax2_runs.sh                             # section 2 (relax_runs.sh: the uncapped first attempt, R_* rows)
```

`mkcfg.sh <base.cfg> <out.cfg> [NAME=VALUE ...] [+INV=X] [-INV=X] [ONLYINV=X,Y]` writes a
review configuration from an original one. With no overrides the review copy reproduces the
original run.
