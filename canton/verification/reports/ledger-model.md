# Ledger model of the core bridge (TLA+, P9 and P10)

Model: `canton/verification/tla/CoreLedger.tla`. Configurations: `canton/verification/tla/*.cfg`.
Sources: `canton/core` at `2fa9782f3` (`State.daml`, `Replay.daml`, `Fees.daml`, `Setup.daml`).
Tool: TLC 1.8.0 (`tla2tools.jar`), Java 21, 16 workers, Apple silicon.

Revision 2 applies the required fixes of `reports/review-fidelity-ledger-model.md`
(D-1 to D-5, D-12, D-13, P10 wording, D-14, D-16, C-1 witness). Section "Changes in revision 2"
lists them.

## Result

TLC found no violation of any P9 or P10 property in the ten main configurations.
No new defect. Per-pin mutation runs (30 configurations) show which Daml pins are
load-bearing and which are backed by Daml authorization or by a second check
(section "Per-pin mutation runs"). One result is new compared with the review: the
`VerifyAndConsumeVAA` node consumer pin is load-bearing for an honest integrator
(the review's victim invariant filtered on the trie consumer and missed it).

## Trust assumption (NTT)

NTT package code is not in this repository. **Every P9 result assumes that an NTT
choice body uses guardianGovernance (gg) authority only to exercise
`VerifyAndConsumeGuardianGovernanceVAA` and `ClaimGuardianGovernanceReplayRoot`.**
The model gives these bodies gg authority with every argument chosen by the
adversary (`NttCallerStep`). An NTT body with gg authority could also exercise
`ConsumeGuardianGovernanceDigest` directly, archive a gg-signed contract, or create
a gg-signed contract (for example an `Emitter` or a `ReplayNode`). The model does not
cover these. The NTT review must check this assumption (see `Replay.daml`, GROWTH
comment). The model header states the same assumption.

## Changes in revision 2

| Review item | Change in `CoreLedger.tla` and the configurations |
|---|---|
| D-1, D-4 | One digest length (`DigestLength = 5`) for VAA digests and claim digests, as in Daml (all 32 bytes). VAA digests use numbers 0 to 15, claim digests 16 to 31 (`ClaimDigestOffset`): disjoint ranges, checked by two `ASSUME`s. `DigestLengthOfNamespace` is removed. Namespace pins are named and mutation-tested. |
| D-3 | Every pin is a named `PinHolds(name, condition)`. `DisabledPins` drops named pins; `PinChecksEnabled = FALSE` still drops every gg pin (`GgPinNames`). The before-charge and after-charge CoreState pins are separate pins. Namespace arguments are explicit (`VerifyAndConsumeVaa` and `VerifyAndConsumeGgVaa` take a `namespace` argument, as in Daml), so the node-namespace match pins can be dropped on their own. |
| D-2 | Honest integrator `victim` (`VictimStep`, `VictimEnabled`), outside `AdversaryAuthority`. New history variable `victimAccepted`, invariants `VictimAcceptsOnlyRealVaas` and `VictimAcceptsOnce`, configurations `Victim.cfg` (exhaustive) and `VictimShadow.cfg` (bounded). |
| D-5 | `RealTrieConsumesOnlyViaItsPath` uses `OwningPathOfTrie`: each real trie has exactly one owning path (`ReplayNode` outside the core: `verify`; core governance gg trie: `governance`; claimed-roots tree: `claim`; NTT gg trie: `ntt`; any other trie: none). The old NTT clause allowed `claim`; the old core-namespace clauses did not check the template. |
| D-13 | Trust assumption in the model header and above. |
| P10 wording | Section "P10 scope" below. |
| D-12 | Integrator note LM-1 in `FINDINGS.md`. |
| D-14 | Catalog entry `feeOld` (own digest, timestamp 3, older than `fee0`), in `Governance.cfg`. New step property `FeeTimestampOnlyRises`; the guard is mutation-tested (`feeTimestampRises`). `fee0`/`fee1` (one body re-signed by set 1) stay. |
| D-16 | Invariant `RegistriesHaveMultiplicityOne` in every configuration. |
| C-1 | Witness `Unreached_IntegratorNttNamespaceRoot` (reached in `Claims.cfg`). |
| D-6 | Claim table extended to 15 pairs: adds `(victim, app)`, `(victim, ntt:m)`, `(shadowGg, app)`, `(consumerA, wormhole-core:governance)`, `(consumerA, wormhole-core:replay-roots)`, `(gg, app)`. Integrator claim namespaces now include both core namespaces; gg claim namespaces include `app`. |
| new | Invariant `CoreNamespacesHoldOnlyCoreTries`: no real `ReplayNode` has a core namespace (`checkReplayNamespaceIsOutsideTheCore`). |

## What the model abstracts

- **Active contract set.** A bag (multiset) of contract records. Two identical
  contracts are interchangeable for every choice, so the model drops contract ids and
  keeps the multiplicity. A stale cid of an archived contract fails activeness; a
  stale cid whose content equals a live contract behaves as the live one.
- **Transactions.** A failed transaction has no effect. Each TLA+ action is one
  successful top-level transaction. Its guard is the conjunction of each Daml
  `assertMsg`, `ensure`, activeness and authorization check on the path.
- **Authorization (Daml-LF).** An exercise needs its controllers in the current
  authority. A create needs its signatories. A fetch needs one stakeholder. Inside a
  choice body the authority is the signatories of the exercised contract plus the
  choice controllers. The caller's other authority does not flow into the body.
- **Visibility.** Every contract is visible to the adversary (worst case of
  disclosure). The adversary can pass any active contract as any cid argument.
- **Crypto.** A finite VAA catalog. Each VAA has a body digest, a signing set index,
  a signer class (`guardians` with quorum, `partial` without quorum, `attacker` keys),
  a governance flag and an action. The digest covers the body only, so a body
  re-signed by another set keeps its digest (`fee0`/`fee1`, `msg0`/`msg1`).
  `verifyVAA` holds when the named set is stored, active at `now`, keyed, and its
  member class matches the signer class. `keyed` stands for "each signer has an
  attached public key". `claimedRootDigest` is an injective table (collision resistance).
- **Digests and tries.** Every digest has 5 letters over `{a, b}` (real: 64 nibbles over
  16 letters). VAA digests and claim digests have disjoint value ranges. The consume rule
  is `consumeDigestIntoTrieNode` with the same structure: cover check, membership check
  before split, grow below the threshold or at the deepest prefix, else split into one
  child per letter. `SplitThreshold = 1`, so tries split often.
- **Clock.** `now` only rises (`Tick`). A replaced set expires at
  `now + GuardianSetExpiry`. `pruneStoredGuardianSets` drops inactive sets, then the
  lowest indices above `MaxStoredGuardianSets`.
- **Tokens.** `chargeFee` is a charge event: payer, receiver (`feeRecipient` of the
  CoreState used), amount, and the CoreState's gg. A positive fee needs
  `payer /= gg` and `feeRecipient /= gg`. A zero fee charges nothing. The CIP-0056
  allocation, the instrument admin and `FeeChargeAuthorityScope` are not modelled
  (P11, Lean).
- **Out of model.** Wire parsing (P3, P4), the guardian-set ensure details and key
  derivation (P5, P6), `ParseAndVerifyVAA`, `GetGuardianGovernance` and top-level
  `ChargeFee`/`ChargeMessageFee` as separate transactions (read-only, or a voluntary
  payment), message payload contents, re-genesis, Canton topology (hosting, confirmation).

## Parties and adversary

| Party | Role in the model |
|---|---|
| `gg` | Real guardianGovernance. Signs genesis only. Never submits. Exception: `NttCallerEnabled` gives the honest NTT bodies gg authority for `VerifyAndConsumeGuardianGovernanceVAA` and `ClaimGuardianGovernanceReplayRoot`, with every argument chosen by the adversary. |
| `feeCustody` | Real fee recipient. Signs genesis only. Never submits. |
| `operator` | Onboarding fee admin of both registries. `adversarial`: part of the adversary. `offline`: submits nothing. |
| `attacker`, `consumerA`, `shadowGg` | Adversary. They collude: each adversary transaction has the authority of all of them. |
| `victim` | Honest integrator (`VictimEnabled`). Authority `{victim}` only. Claims `(victim, app)` and `(victim, ntt:m)` with `expectedGuardianGovernance = gg` and pays its own fee. Calls `VerifyAndConsumeVAA` with namespace `app` or `ntt:m`. Takes every registry, CoreState, claimed-roots node and replay node cid from the adversary. |

The adversary can submit every core choice whose controllers it holds, with any
arguments from the finite domains and any active contracts. It can create any
contract from a candidate menu whose signatories it holds. The menu includes
real-gg variants (a gg-signed `CoreState`, registry, node, `Emitter`); the create
authorization rejects them. It can archive any contract whose signatories it holds.

## Daml to TLA+ mapping

Pin names (in `PinHolds`) are in brackets.

| Daml | TLA+ action | Authority and checks modelled |
|---|---|---|
| Genesis (`Setup.daml`) | `Init` | `CoreState` (index 0, keyed, fee 0), `EmitterRegistry` (fee 1, nextId 0), `ReplayRootRegistry` (fee 1), claimed-roots root with the claims of `(gg, wormhole-core:governance)` and `(gg, ntt-governance:g)` consumed, core governance root, NTT governance root. Admin = operator. |
| `CoreState.SubmitGovernanceVAA` (consuming) | `SubmitGovernanceVaa` | controller submitter; `governanceOutcomeFor` (current set only, verify, governance emitter, action check: GSU index + 1, fee timestamp rises [`feeTimestampRises`]); `consumeGovernanceDigest` (fetch, node gg [`govNodeGg`], node namespace [`govNodeNs`], cover, not recorded, consume); `FeeWithdrawalAuthorization` for TransferFees; successor with prune; successor ensure. |
| `CoreState.AttachGuardianPublicKeys` (consuming) | `AttachGuardianPublicKeys` | controller submitter; target set stored, active, unkeyed; sets `keyed`. |
| `CoreState.VerifyAndConsumeVAA` | `VerifyAndConsumeVaa` | controller consumer; `verifyEncoded`; consumer /= gg [`verifyConsumerIsNotGg`]; fetch; namespace argument outside the core [`verifyNsOutsideCore`]; node consumer [`verifyNodeConsumer`], node namespace = argument [`verifyNodeNs`], node gg [`verifyNodeGg`]; `ConsumeDigest` controllers in the body authority. |
| `CoreState.VerifyAndConsumeGuardianGovernanceVAA` | `VerifyAndConsumeGgVaa` | controller CoreState gg; `verifyEncoded`; namespace argument is an NTT gg trie [`nttNsIsNttTrie`]; fetch; node gg [`nttNodeGg`]; node namespace = argument [`nttNodeNs`]; consume. |
| `CoreState.ChargeMessageFee`, `ChargeFee`, `chargeFee` | `ChargeAllowed` + charge event | nested in publish, register and claim. |
| `ReplayNode.ConsumeDigest` | inside the callers; `DirectConsumeDigest` | controllers consumer and gg. |
| `GuardianGovernanceReplayNode.ConsumeGuardianGovernanceDigest` | inside the callers; `DirectConsumeGgDigest` | controller gg. |
| `consumeDigestIntoTrieNode` | `TrieConsumeAllowed`, `TrieSuccessors` | as above. |
| `EmitterRegistry.RegisterEmitter` (consuming) | `RegisterEmitter` | controllers requester, payer; expected gg; fee >= 1; CoreState gg before the charge [`registerCoreGgBeforeCharge`] and after it [`registerCoreGgAfterCharge`]; charge; successor `nextId + 1`; `Emitter` signed by requester and registry gg; both ensures. |
| `EmitterRegistry.SetRegistrationFee` | `SetRegistrationFee` | controller admin; fee in `[1, MaxOnboardingFee]`. |
| `ReplaceEmitterRegistryFeeAdmin`, `ReplaceReplayRootRegistryFeeAdmin` | `ReplaceFeeAdmin` | controller registry gg. |
| `ReplayRootRegistry.ClaimReplayRoot` | `ClaimReplayRoot` | controllers consumer, payer; consumer /= gg [`claimConsumerIsNotGg`]; `consumeClaimedRootDigestAndChargeClaimFee` (expected gg [`claimExpectedGg`], namespace outside the core [`claimNsOutsideCore`], fee >= 1, claimed-roots fetch, node gg [`claimNodeGg`], node namespace [`claimNodeNs`], consume, CoreState gg before and after the charge [`claimCoreGgBeforeCharge`, `claimCoreGgAfterCharge`], charge); root `ReplayNode`. |
| `ReplayRootRegistry.ClaimGuardianGovernanceReplayRoot` | `ClaimGgReplayRoot` | controllers registry gg, payer; NTT namespace [`ggClaimNsIsNttTrie`]; shared body; root `GuardianGovernanceReplayNode`. |
| `ReplayRootRegistry.SetClaimFee` | `SetClaimFee` | controller admin; fee bounds. |
| `Emitter.PublishMessage` (consuming) | `PublishMessage` | controllers owner, payer; CoreState gg before and after the charge [`publishCoreGgBeforeCharge`, `publishCoreGgAfterCharge`]; charge `messageFee`; successor sequence + 1; message `(registrar, owner, id, sequence)`. |
| `Emitter.RetireEmitter` (consuming) | `RetireEmitter` | controller owner. |
| `FeeWithdrawalAuthorization` | created by `SubmitGovernanceVaa` | signatory gg. |
| Implicit `Archive` of every template | `ArchiveContract` | consuming; controllers = all signatories. Real-gg contracts need gg, so only adversary-signed contracts are archivable. An `Emitter` needs owner and gg, so its owner alone cannot archive it (only `RetireEmitter`). |
| `create` by a submitter | `CreateContract` | signatories in the submitter authority; ensure. |
| `FeeChargeAuthorityScope` | not modelled | token layer (P11). Its `Archive` needs payer and feeRecipient; the adversary holds both only for its own shadow charges. |

Each committed transaction runs `Commit`. It re-checks the ensure of each created
contract and evaluates the step properties on the pre-state, the post-state and the
transaction's events.

The after-charge pins test the same condition as the before-charge pins: a contract is
immutable inside a transaction, and `ChargeFee`/`ChargeMessageFee` return the gg of the
same `CoreState`. The model states each pin once per position so each can be dropped alone.

## Properties

Step properties are recorded in the variable `violations`; each invariant asserts its
name is absent. History variables: `everConsumed`, `appliedGovernance`, `rootedTries`,
`issuedEmitters`, `retiredEmitters`, `publishedMessages`, `victimAccepted`.

| ID | Invariant(s) | Statement |
|---|---|---|
| P9.1 | `NoReplayPerTrie`, `RealTrieConsumesOnlyViaItsPath`, `RealTriesPartitionDigestSpace`, `RealTriesRecordExactlyTheHistory` | A digest is consumed at most once per real-gg trie `(template, consumer, gg, namespace)`, over every path. Each real trie takes consumes from its owning path only (`OwningPathOfTrie`): integrator `ReplayNode` tries only `VerifyAndConsumeVAA`, the core governance trie only `SubmitGovernanceVAA`, the claimed-roots tree only the claims, NTT gg tries only `VerifyAndConsumeGuardianGovernanceVAA`. The verify and governance paths consume only guardian-verified digests. Each rooted real trie keeps exactly one active covering node (multiplicity 1) for every digest, and its nodes record exactly the consume history. |
| P9.2 | `GovernanceAppliedOnce`, `GovernanceOnlyCurrentSet`, `FeeTimestampOnlyRises` | Each governance digest changes the real CoreState at most once; each applied VAA is guardian-signed by the current set; the SetMessageFee timestamp of the real CoreState never falls. |
| P9.3 | `ExactlyOneRealCoreState`, `GuardianSetIndexRisesByOne`, `RealCoreStateChangesOnlyByGovernanceOrKeys` | Exactly one real CoreState is active (multiplicity 1) in every state and around every step. Its index changes only by + 1, only through a real GuardianSetUpgrade. Any other change is governance or a keys-only attach. |
| P9.4 | `OneRootPerConsumerNamespace`, `CoreNamespacesHoldOnlyCoreTries` | At most one real-gg root per trie key is ever created; genesis roots count. No real `ReplayNode` has a core namespace. |
| P9.5 | `EmitterIdentityUnique`, `EmitterIdsStrictlyIncrease`, `RetireEmitterIsFinal`, `PublishedSequenceUnique` | No two real-gg emitters share `(owner, emitterId)`, ever; new ids rise strictly; a retired identity never returns; `(owner, emitterId, sequence)` is unique among messages with registrar = real gg. |
| P9.6 | `ShadowContractsAreHarmless` (+ P9.1, P9.3) | No real-gg trie consume is anchored on a shadow CoreState or registry; no real-path charge (publish on a real emitter, register or claim on a real registry) runs on a shadow CoreState. |
| P9.6 (integrator) | `VictimAcceptsOnlyRealVaas`, `VictimAcceptsOnce` | Each VAA the victim accepts through `VerifyAndConsumeVAA` is guardian-signed and verified on the real CoreState. The victim accepts each digest at most once per namespace it asks for. Both hold whatever CoreState, registry, claimed-roots node and replay node cids the adversary hands it. |
| P9.7 | `FeesGoToFeeCustody` | Every positive real-path charge pays `feeCustody`; the real CoreState's `feeRecipient` stays `feeCustody`. |
| P9.9 | `OperatorOnlyReprices`, `RegistriesHaveMultiplicityOne` | Each real registry transition keeps gg and admin; only `SetRegistrationFee`/`SetClaimFee` change a fee, within `[1, MaxOnboardingFee]`; `nextId` moves only by `RegisterEmitter`; one real registry of each kind, with multiplicity 1. |
| P10 | `OperatorIsNeverACoreSignatory`, `OperatorSignsNothing` (offline), `OperatorControlsOnlyFeeAdminChoices` (table check) | See "P10 scope". |
| P10 | `HonestGovernanceStaysEnabled`, `HonestKeyAttachStaysEnabled`, `HonestConsumeStaysEnabled`, `HonestRegistrationStaysEnabled`, `HonestClaimStaysEnabled`, `HonestPublishStaysEnabled` | Operator offline: in every reachable state, each honest path is `ENABLED` for the plain user `consumerA` alone (no operator, no gg authority) whenever its preconditions hold. |

P9.8 (operator independence) is the P10 rows.

### P10 scope

- **Signatory.** `OperatorIsNeverACoreSignatory` and `OperatorSignsNothing` evaluate the
  signatories of every active contract in every reachable state. These are model checks.
- **Controller.** `OperatorControlsOnlyFeeAdminChoices` is a **table check**. It evaluates
  the hand-written table `ContractFixedControllers`, not the Daml. With `admin = operator`
  and `gg /= operator` it holds by construction; its value is the transcription. The table
  was checked against the Daml by listing every `choice` and its `controller` line of
  `State.daml`, `Replay.daml` and `Fees.daml` (one `awk` pass over the files) and
  comparing each fixed-party controller with the table:
  `CoreState.VerifyAndConsumeGuardianGovernanceVAA` (gg);
  `EmitterRegistry.SetRegistrationFee` (onboardingFeeAdmin), `ReplaceEmitterRegistryFeeAdmin` (gg);
  `ReplayRootRegistry.SetClaimFee` (onboardingFeeAdmin), `ReplaceReplayRootRegistryFeeAdmin` (gg),
  `ClaimGuardianGovernanceReplayRoot` (gg, plus flexible payer);
  `GuardianGovernanceReplayNode.ConsumeGuardianGovernanceDigest` (gg);
  `ReplayNode.ConsumeDigest` (consumer, gg); `Emitter.PublishMessage` (owner, plus flexible payer),
  `RetireEmitter` (owner). All other controllers are flexible (a choice argument:
  `submitter`, `consumer`, `reader`, `verifier`, `payer`, `requester`); any party, the
  operator included, can fill them for its own transaction, so they give no role.
  `FeeWithdrawalAuthorization` has no choice beyond `Archive` (signatory gg). The
  review re-checked the same table by hand and found it correct.
- **Required confirmer: out of model.** Which participant confirms for gg or feeCustody
  is Canton topology (party hosting). The model has no topology. The ledger-level part
  holds: the operator is a signatory of no core-owned contract and a fixed controller only
  of the two fee admin choices, and flexible controllers do not make it an informee of
  `RegisterEmitter` or the claims.
- **Liveness.** `ENABLED` invariants, not a fairness property (see Gaps).

## Configurations and TLC results

Every main configuration checks all invariants of the Properties table except the P10
`ENABLED` invariants and `OperatorSignsNothing`, which only `OperatorOffline.cfg` checks.
(`Governance.cfg` and `GovernanceShadow.cfg` omit the emitter invariants and
`OperatorOnlyReprices`; they have no emitter or operator group.) Common constants:
`SplitThreshold = 1`, `GuardianSetExpiry = 1`, `MaxOnboardingFee = 2`,
`OperatorFeeCandidates = {0, 1, 2, 3}` where the operator group is on. Each config sets
`CONSTRAINT ShadowCopiesAtMostOne`. Every configuration has the `archive` group.

| Config | Focus | Bounds and groups | States generated | Distinct | Depth | Time | Result |
|---|---|---|---|---|---|---|---|
| `Governance.cfg` | P9.2, P9.3 | governance, attach, clock; VAAs gsu01, gsu12, fee0, fee1, feeOld, xfer0, fakeGsu, msg0; `MaxTime 2`, `MaxStoredGuardianSets 2`; no shadow | 1,113 | 220 | 10 | 1 s | no error |
| `GovernanceShadow.cfg` | P9.2, P9.3, P9.6 | + direct node exercises; shadow CoreState and gg nodes; VAAs gsu01, fee0, xfer0, fakeGsu; `MaxTime 1` | 4,148,833 | 300,528 | 25 | 27 s | no error |
| `Replay.cfg` | P9.1, P9.4 | consume, ntt, nttclaim, claim, governance, attach, clock; NTT caller on; VAAs gsu01, msg0, msg1, partial; `MaxTime 2`; shadow CoreState | 329,905 | 34,020 | 17 | 11 s | no error |
| `ReplayShadow.cfg` | P9.1, P9.4, P9.6 | consume, ntt, claim; NTT caller on; VAAs msg0, fakeGsu; shadow CoreState, ReplayNode, gg nodes | 841,429 | 74,088 | 24 | 14 s | no error |
| `Emitters.cfg` | P9.5, P9.7, P9.9 | register, publish, retire, operator, governance (fee0), attach; `MaxEmitterId 1`, `MaxEmitterSequence 2`; shadow CoreState | 195,969 | 14,424 | 13 | 2 s | no error |
| `EmittersShadow.cfg` | P9.5, P9.6, P9.7 | register, publish, retire, governance (fee0), attach; `MaxEmitterId 0`, `MaxEmitterSequence 1`; shadow CoreState, EmitterRegistry, Emitter | 1,868,545 | 78,336 | 32 | 15 s | no error |
| `Claims.cfg` | P9.4, P9.7, P9.9 | claim, nttclaim, operator; NTT caller on; claim consumers attacker, consumerA; shadow CoreState | 7,873 | 576 | 9 | 1 s | no error |
| `ClaimsShadow.cfg` | P9.4, P9.6 | claim, nttclaim; NTT caller on; shadow CoreState, ReplayRootRegistry, gg nodes (claimed-roots tree included) | 1,333,729 | 91,584 | 21 | 38 s | no error |
| `OperatorOffline.cfg` | P10 | operator offline; governance, attach, clock, consume, claim, register, publish, retire; VAAs gsu01, fee0, msg0, msg1; `MaxTime 1`, `MaxEmitterId 0`, `MaxEmitterSequence 1`; shadow CoreState | 497,665 | 50,544 | 17 | 14 s | no error |
| `Victim.cfg` | P9.6 integrator | victim on; consume, claim; VAAs msg0, fakeGsu, partial; shadow CoreState, ReplayNode, gg nodes, ReplayRootRegistry | 197,569 | 21,168 | 21 | 3 s | no error |
| `VictimShadow.cfg` (bounded) | P9.6 integrator | `Victim.cfg` + NTT caller, ntt group, adversary claims by consumerA | 33,630,331 | 3,498,013 | BFS level 17 | 900 s cap | no error up to the cap |

Bounded evidence, not a main configuration: `VictimShadow.cfg` does not complete in 15 minutes.
TLC explores breadth-first, so every behavior up to the last completed level is checked. A
variant with the `direct` group added reached BFS level 15 (37,008,881 generated, 4,424,083
distinct) in 900 s, also without a violation.

Times are wall clock on 16 workers. Logs: `tla/logs/<config>.log`.

**Effect of the digest change.** With one 5-letter digest length the state counts change
(revision 1, 3- and 4-letter digests: Governance 569/110, GovernanceShadow 3,384,409/246,096,
Replay 395,953/39,780, ReplayShadow 1,138,565/107,016, Claims 9,009/636, ClaimsShadow
1,689,089/118,272, OperatorOffline 1,055,489/112,944). No bound was shrunk. One
reduction was adjusted: direct node exercises use one digest (`DirectConsumeDigests`);
with two digests (one from each range) `GovernanceShadow.cfg` passed 2.79 million
distinct states at BFS level 21 in 287 s without a violation and without completing,
so the single digest stays (the reduction touches only adversary-owned nodes; real
nodes need gg for a direct exercise).

**ENABLED sanity check (revision 1).** With `HonestUserAuthority` changed to `{attacker}`
(a scratch copy, not kept), TLC reports each of the six `Honest*StaysEnabled` invariants as
violated. So the invariants are not vacuous.

## Per-pin mutation runs

`mutations/make_pin_mutations.py` writes one configuration per pin
(`mutations/Pin_<pin>__<Base>.cfg`) and `mutations/expected.tsv`. A configuration that
expects a violation checks `TypeOK` and the intended invariant only, so TLC must report
that invariant. A configuration that expects no error keeps the full invariant list of
its base. `mutations/run_pin_mutations.sh` runs them all and prints PASS when TLC's
verdict equals the expected one. **All 30 runs PASS.**

| Pins dropped | Base config | Expected | TLC result | Verdict |
|---|---|---|---|---|
| `govNodeGg` | GovernanceShadow | `GovernanceAppliedOnce` | `GovernanceAppliedOnce` violated, trace 4 states | PASS |
| `verifyNodeGg` | Victim | no error | no error, 21,168 distinct, depth 21 | PASS |
| `verifyNodeGg` | ReplayShadow | no error | no error, 74,088 distinct, depth 24 | PASS |
| `nttNodeGg` | ReplayShadow | no error | no error, 74,088 distinct, depth 24 | PASS |
| `claimNodeGg` | ClaimsShadow | `OneRootPerConsumerNamespace` | `OneRootPerConsumerNamespace` violated, trace 4 states | PASS |
| `claimCoreGgBeforeCharge` | Claims | no error | no error, 576 distinct, depth 9 | PASS |
| `claimCoreGgAfterCharge` | Claims | no error | no error, 576 distinct, depth 9 | PASS |
| `claimCoreGgBeforeCharge`, `claimCoreGgAfterCharge` | Claims | `ShadowContractsAreHarmless` | `ShadowContractsAreHarmless` violated, trace 4 states | PASS |
| `registerCoreGgBeforeCharge` | Emitters | no error | no error, 14,424 distinct, depth 13 | PASS |
| `registerCoreGgAfterCharge` | Emitters | no error | no error, 14,424 distinct, depth 13 | PASS |
| `registerCoreGgBeforeCharge`, `registerCoreGgAfterCharge` | Emitters | `ShadowContractsAreHarmless` | `ShadowContractsAreHarmless` violated, trace 6 states | PASS |
| `publishCoreGgBeforeCharge` | Emitters | no error | no error, 14,424 distinct, depth 13 | PASS |
| `publishCoreGgAfterCharge` | Emitters | no error | no error, 14,424 distinct, depth 13 | PASS |
| `publishCoreGgBeforeCharge`, `publishCoreGgAfterCharge` | Emitters | `ShadowContractsAreHarmless` | `ShadowContractsAreHarmless` violated, trace 5 states | PASS |
| `verifyNodeConsumer` | Victim | `VictimAcceptsOnlyRealVaas` | `VictimAcceptsOnlyRealVaas` violated, trace 4 states | PASS |
| `verifyNodeConsumer` | ReplayShadow | no error | no error, 74,088 distinct, depth 24 | PASS |
| `verifyConsumerIsNotGg` | Replay | no error | no error, 34,020 distinct, depth 17 | PASS |
| `claimConsumerIsNotGg` | Claims | no error | no error, 576 distinct, depth 9 | PASS |
| `govNodeNs` | Governance | `RealTrieConsumesOnlyViaItsPath` | `RealTrieConsumesOnlyViaItsPath` violated, trace 3 states | PASS |
| `claimNodeNs` | Claims | `RealTrieConsumesOnlyViaItsPath` | `RealTrieConsumesOnlyViaItsPath` violated, trace 2 states | PASS |
| `nttNsIsNttTrie` | Replay | `RealTrieConsumesOnlyViaItsPath` | `RealTrieConsumesOnlyViaItsPath` violated, trace 4 states | PASS |
| `nttNodeNs` | Replay | `RealTrieConsumesOnlyViaItsPath` | `RealTrieConsumesOnlyViaItsPath` violated, trace 3 states | PASS |
| `verifyNodeNs` | Victim | `VictimAcceptsOnce` | `VictimAcceptsOnce` violated, trace 6 states | PASS |
| `verifyNsOutsideCore` | Replay | no error | no error, 34,020 distinct, depth 17 | PASS |
| `claimNsOutsideCore` | Replay | `CoreNamespacesHoldOnlyCoreTries` | `CoreNamespacesHoldOnlyCoreTries` violated, trace 6 states | PASS |
| `claimNsOutsideCore` | Replay | no error | no error, 255,600 distinct, depth 19 | PASS |
| `claimNsOutsideCore`, `verifyNsOutsideCore` | Replay | `RealTrieConsumesOnlyViaItsPath` | `RealTrieConsumesOnlyViaItsPath` violated, trace 6 states | PASS |
| `ggClaimNsIsNttTrie` | Claims | no error | no error, 576 distinct, depth 9 | PASS |
| `claimExpectedGg` | Victim | `VictimAcceptsOnlyRealVaas` | `VictimAcceptsOnlyRealVaas` violated, trace 6 states | PASS |
| `feeTimestampRises` | Governance | `FeeTimestampOnlyRises` | `FeeTimestampOnlyRises` violated, trace 5 states | PASS |

Verdicts:

- **Load-bearing (TLC finds damage when the pin alone is dropped):** `govNodeGg`,
  `govNodeNs`, `claimNodeGg`, `claimNodeNs`, `nttNsIsNttTrie`, `nttNodeNs`,
  `claimNsOutsideCore`, `verifyNodeConsumer` (integrator scope), `verifyNodeNs`
  (integrator scope), `claimExpectedGg` (integrator scope), `feeTimestampRises`, and each
  pair of before/after-charge CoreState pins.
- **Redundant with Daml authorization (defense in depth):** `verifyNodeGg` (`ConsumeDigest`
  needs the node's gg; the body holds only the CoreState's gg), `nttNodeGg` (same, for
  `ConsumeGuardianGovernanceDigest`), `verifyConsumerIsNotGg` and `claimConsumerIsNotGg`
  (the consumer is a controller, so `consumer = gg` needs gg authority, and no modelled
  path holds gg authority for these two choices), `verifyNodeConsumer` for core state (the adversary consumes only into
  its own tries).
- **Redundant with another check (defense in depth):** each before-charge pin with its
  after-charge pin and the reverse (same condition, immutable contract);
  `verifyNsOutsideCore` with `claimNsOutsideCore` (no real `ReplayNode` in a core namespace
  exists; with both dropped, TLC finds a verify consume into a core-namespace trie);
  `ggClaimNsIsNttTrie` with the `GuardianGovernanceReplayNode` ensure
  (`checkReplayNamespaceIsGuardianGovernanceOwned` rejects the root).
- **Change from the review:** the review reported `verifyNodeConsumer` as redundant. Its
  victim invariant counted only consumes whose trie consumer is the victim. Here the
  victim's acceptance is recorded by caller (`events.accepts`). Without the pin, the
  adversary creates a shadow `CoreState` (gg `shadowGg`, feeRecipient `attacker`) and a
  shadow `ReplayNode` (consumer `attacker`, gg `shadowGg`). The victim calls
  `VerifyAndConsumeVAA` with consumer `victim` on that pair. The body authority
  `{shadowGg, attacker, victim}` covers `ConsumeDigest`, so the victim accepts a VAA
  verified on the shadow CoreState and recorded in the attacker's trie (4-state trace).
  The victim's own replay protection is bypassed, and with a shadow set of attacker keys
  the VAA is forged. For core state the pin stays redundant (`Pin_verifyNodeConsumer__ReplayShadow`).

**All gg pins at once** (`PinChecksEnabled = FALSE`, revision-1 configurations kept). Checked
with `check_single_invariant.sh` against `NoReplayPerTrie GovernanceAppliedOnce
RealCoreStateChangesOnlyByGovernanceOrKeys OneRootPerConsumerNamespace
ShadowContractsAreHarmless FeesGoToFeeCustody RealTriesPartitionDigestSpace`:

| Mutation config | First violation | Trace |
|---|---|---|
| `mutations/NoPins_GovernanceShadow.cfg` | `GovernanceAppliedOnce` | 6 states |
| `mutations/NoPins_Emitters.cfg` | `ShadowContractsAreHarmless` | 5 states |
| `mutations/NoPins_EmittersShadow.cfg` | `ShadowContractsAreHarmless` | 5 states |
| `mutations/NoPins_Claims.cfg` | `ShadowContractsAreHarmless` | 5 states |
| `mutations/NoPins_ClaimsShadow.cfg` | `OneRootPerConsumerNamespace` | 5 states |
| `mutations/NoPins_ReplayShadow.cfg` | `OneRootPerConsumerNamespace` | 5 states |
| `mutations/NoPins_Victim.cfg` (victim invariants only) | none: `VictimAcceptsOnlyRealVaas`, `VictimAcceptsOnce` hold (611,073 generated, 39,984 distinct, depth 21) | - |

`NoPins_Victim` holds because `PinChecksEnabled = FALSE` drops gg pins only; the victim's
protection is the consumer pin and the consumer's co-signature, not a gg pin.
The traces match revision 1 in kind (shadow governance node, shadow claimed-roots node,
charge on a shadow CoreState).

## Coverage

`check_single_invariant.sh` checks one `Unreached_X` witness at a time. TLC reports each
one below as violated, so the model reaches the state (trace length in states, initial included).

| Witness | Config | Trace |
|---|---|---|
| `Unreached_GuardianSetIndexTwo` (two upgrades) | Governance | 6 |
| `Unreached_MessageFeeSet` | Governance | 3 |
| `Unreached_FeeWithdrawal` (TransferFees) | Governance | 4 |
| `Unreached_OldSetPruned` | Governance | 5 |
| `Unreached_OldSetExpiredButStored` | Governance | 4 |
| `Unreached_DepthTwoRealTrieNode` (two splits) | Governance, Replay, Claims | 5, 7, 3 |
| `Unreached_FeeChangedTwice` (new: `feeOld` then `fee0`) | Governance | 3 |
| `Unreached_ShadowCoreState` | GovernanceShadow | 4 |
| `Unreached_ShadowTrieConsume` | GovernanceShadow, Victim | 6, 4 |
| `Unreached_IntegratorConsume` | Replay, OperatorOffline | 7, 6 |
| `Unreached_ReSignedMessageConsumed` (msg1 after set 0 expires or is pruned) | Replay | 7 |
| `Unreached_NttTrieConsume` | Replay | 6 |
| `Unreached_NttManagerRoot` | Replay, Claims | 6, 2 |
| `Unreached_IntegratorRoot` | Replay | 5 |
| `Unreached_IntegratorNttNamespaceRoot` (new, C-1: `(consumerA, ntt:m)` claimed) | Claims | 2 |
| `Unreached_TwoEmitters` | Emitters | 4 |
| `Unreached_EmitterRetired` | Emitters | 5 |
| `Unreached_SecondSequencePublished` | Emitters | 6 |
| `Unreached_RegistrationRepriced` | Emitters | 3 |
| `Unreached_ShadowEmitterPublished` | EmittersShadow | 6 |
| `Unreached_ClaimRepriced` | Claims | 2 |
| `Unreached_VictimAccepted` (new) | Victim | 3 |
| `Unreached_VictimAcceptedInTwoNamespaces` (new) | Victim | 5 |

The fee timestamp guard is exercised: in `Governance.cfg`, `feeOld` after `fee0` is rejected
only by the guard (the mutation `feeTimestampRises` shows the fall of the timestamp).

## Findings

None from this model. Integrator note LM-1 in `FINDINGS.md` (informational):
`ParseAndVerifyVAA` on an untrusted `CoreState` cid returns a VAA verified by a shadow
guardian set; callers pin `GetGuardianGovernance`. The integrator claim of an `ntt:`
namespace (FINDINGS C-1) is inside the model; witness `Unreached_IntegratorNttNamespaceRoot`
shows `(consumerA, ntt:m)` is claimed, and the partition invariants show its `ReplayNode`
trie never touches the gg NTT trie of the same namespace.

## Gaps

- **NTT trust assumption** (section above): every P9 result is conditional on it.
- **Bounds.** 5-letter digests, guardian set indices 0 to 2, clock 0 to 2, emitter ids 0
  to 1, sequences 0 to 2, fees 1 to 2. Properties are checked for these bounds only; the
  Lean proofs (P5, P7, P8) carry the unbounded parts. The review's larger-bound runs
  (index 3, split threshold 2, clock 3) ran on its copy, not on revision 2.
- **Victim scope.** `Victim.cfg` is exhaustive with consume, claim and archive groups,
  shadow CoreState, ReplayNode, gg node and ReplayRootRegistry, and VAAs `msg0`,
  `fakeGsu`, `partial`. The wider `VictimShadow.cfg` (+ NTT callers, adversary claims) is
  bounded evidence only (BFS level 17; with direct exercises, level 15). The victim does not register
  emitters or publish, so `registerExpectedGg` (the `RegisterEmitter` caller pin) is not
  mutation-tested; it protects the registrant, not core state. The victim does not
  consume after a guardian set upgrade.
- **Reductions.** `CONSTRAINT ShadowCopiesAtMostOne`, the free-slot rule of direct
  creates, one digest for direct node exercises, the candidate menu and the claim table.
  Each bounds adversary-owned state only; the review's relaxation runs (on its copy) found
  no violation without them.
- Each shadow configuration pairs the adversary's contracts with a reduced real
  dynamic. No single run has every action group, the full VAA catalog and every shadow
  template at once. Direct node exercises run only in `GovernanceShadow.cfg` (and the
  capped `direct` variant of `VictimShadow.cfg`).
- Not modelled: token allocations and `FeeChargeAuthorityScope` (P11), Daml package
  upgrades, re-genesis, contention and retries, `ParseAndVerifyVAA` (LM-1), Canton
  topology (P10 "required confirmer").
- P10 liveness is checked as `ENABLED` invariants for one honest party (`consumerA`, also
  an adversary member), not as a fairness property. It shows no honest path waits for the
  operator or gg. It does not show an honest submitter eventually wins a race.

## Commands

From `canton/verification/tla`:

```sh
# every main configuration (no violation expected); VictimShadow is bounded
./run_tlc.sh Governance.cfg GovernanceShadow.cfg Replay.cfg ReplayShadow.cfg Emitters.cfg \
  EmittersShadow.cfg Claims.cfg ClaimsShadow.cfg OperatorOffline.cfg Victim.cfg
TLC_TIMEOUT=900 ./run_tlc.sh VictimShadow.cfg

# per-pin mutations (each line must print PASS)
./mutations/make_pin_mutations.py
./mutations/run_pin_mutations.sh

# all gg pins at once (a violation expected; TLC stops at the first)
for m in mutations/NoPins_[CEGR]*.cfg; do
  ./check_single_invariant.sh "$m" "NoReplayPerTrie GovernanceAppliedOnce RealCoreStateChangesOnlyByGovernanceOrKeys OneRootPerConsumerNamespace ShadowContractsAreHarmless FeesGoToFeeCustody RealTriesPartitionDigestSpace"
done
./run_tlc.sh mutations/NoPins_Victim.cfg      # victim invariants hold with every gg pin dropped

# coverage witnesses (each must print "violated")
./check_single_invariant.sh Governance.cfg Unreached_GuardianSetIndexTwo Unreached_MessageFeeSet \
  Unreached_FeeWithdrawal Unreached_OldSetPruned Unreached_OldSetExpiredButStored \
  Unreached_DepthTwoRealTrieNode Unreached_FeeChangedTwice
./check_single_invariant.sh GovernanceShadow.cfg Unreached_ShadowCoreState Unreached_ShadowTrieConsume
./check_single_invariant.sh Replay.cfg Unreached_IntegratorConsume Unreached_ReSignedMessageConsumed \
  Unreached_NttTrieConsume Unreached_NttManagerRoot Unreached_IntegratorRoot Unreached_DepthTwoRealTrieNode
./check_single_invariant.sh OperatorOffline.cfg Unreached_IntegratorConsume
./check_single_invariant.sh Claims.cfg Unreached_DepthTwoRealTrieNode Unreached_NttManagerRoot \
  Unreached_ClaimRepriced Unreached_IntegratorNttNamespaceRoot
./check_single_invariant.sh Emitters.cfg Unreached_TwoEmitters Unreached_EmitterRetired \
  Unreached_SecondSequencePublished Unreached_RegistrationRepriced
./check_single_invariant.sh EmittersShadow.cfg Unreached_ShadowEmitterPublished
./check_single_invariant.sh Victim.cfg Unreached_VictimAccepted Unreached_VictimAcceptedInTwoNamespaces \
  Unreached_ShadowTrieConsume
```

`run_tlc.sh` writes each log to `canton/verification/tla/logs/<config>.log`.
`TLC_TIMEOUT=<seconds>` caps a run; `TLC_HEAP` sets the Java heap (default 8g).
