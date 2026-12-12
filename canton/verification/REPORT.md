# Canton core formal verification: final report

Target: `canton/core`, wormhole-core 0.15.0, `integration/canton` at `2fa9782f3`. Run: 2026-12-08, overnight, autonomous. The run commits nothing. All files stay untracked in the worktree `wt/formal-verification`.

## Result

Every critical path has a machine-checked result. The run found no safety defect in the core. It found five liveness or hardening notes and one integrator note. Independent reviewers checked each model against the Daml. The run applied their fixes and checked the results again.

| ID | Critical path | Method | Verdict |
|---|---|---|---|
| P1 | `verifyVAA`, `verifyEncoded` | Lean | Proved. An accepted VAA has a quorum of distinct members of the named, active set that signed `keccak(keccak(body))`. The applied fields are the parse of that body. The converse also holds: `verifyVAA` accepts each valid VAA. |
| P2 | `quorum` | Lean | Proved. `quorum n <= n`, `3 * quorum n > 2n`, two quorums share more than `n/3` members, no `Int` overflow. |
| P3 | `parseVAA`, digest | Lean + differential | Proved. On every byte string Daml accepts exactly what Go `Unmarshal` accepts, with the same fields. The parse is canonical under the submission check. 164 vectors, 0 mismatches. |
| P4 | `parseGovernance` | Lean + differential | Proved, both directions against the Go serializers, with three documented divergence classes that `State.daml` rejects by chain. 63 vectors, 0 mismatches. |
| P5 | Governance state machine | Lean | Proved. Only the current set and the governance emitter apply governance. The index rises by exactly 1. Genesis fields never change. The fee timestamp strictly rises. Pruning keeps the current set and at most 4 active sets. No accepted VAA aborts at the successor `create`. Genesis passes the `ensure` clause. |
| P6 | `AttachGuardianPublicKeys` | Lean | Proved. Only target-set keys change, each key derives its address, and attach accepts every valid key list. |
| P7 | Replay trie | Lean | Proved. Grow, split and archive keep "at most one covering node". A digest recorded once fails on every active node forever. Without archive the trie partitions the digest space. |
| P8 | Identity encodings | Lean | Proved. Emitter addresses and claim digests are equal only for equal inputs or a named keccak collision. The two domains are disjoint. Genesis governance claims fail forever. |
| P9 | Ledger with adversary | TLA+ | No violation in any configuration. TLC checks no replay per trie, governance once and index +1. It also checks one root per (consumer, namespace), emitter identity, sequences and fees to fee custody. Shadow contracts, the operator and adversarial contract ids cause no harm to an honest integrator. |
| P10 | Operator independence | TLA+ + inspection | The operator is never a signatory or a controller of a core path. With the operator offline, every honest path stays enabled. "Required confirmer" is Canton topology and is outside the model. |
| P11 | `chargeFee` | Lean | Proved. Fee 0: no allocation. Fee > 0: `chargeFee` checks receiver, instrument, amount, sender, executor and admin signature. The execute controllers are exactly the payer and fee custody, never guardianGovernance. |

## Findings

No finding needs a code change before audit. Details and Lean witnesses are in `FINDINGS.md`.

| ID | Type | Summary | Status |
|---|---|---|---|
| VG-1 | Liveness, low | A signature of a guardian without an attached key rejects the whole VAA. | Documented design (README §attach, operations doc step 5). |
| VG-2 | Liveness, info | Four guardian set upgrades within 24 hours drop an active set (cap of 4 stored sets). EVM keeps it. | Documented design. |
| VG-3 | Liveness, info | Governance rejects a SetMessageFee VAA with an older or equal timestamp forever. | Documented design. |
| WF-1 | Liveness, info | Daml accepts only lowercase hex. | Documented encoding. |
| WF-2 | Hardening | Raw `parseVAA`, `verifyEncoded` and `governanceOutcomeFor` accept one trailing character. Each core choice rejects it first, and the digest does not change. | Recommendation: move the well-formedness check into `parseVAA`. |
| C-1 | Info | An integrator can claim a `ReplayNode` trie with an NTT-style namespace. It cannot affect the guardianGovernance trie of that name. | No action. |
| LM-1 | Integrator note | `ParseAndVerifyVAA` on a shadow `CoreState` returns a VAA verified by shadow keys. Callers must pin `GetGuardianGovernance`. | README states the rule; repeat it in integrator docs. |

Load-bearing checks. Per-check mutation runs show which `assertMsg` pins stop an attack. Keep each of them; a refactor that drops one reopens an attack:

- the guardianGovernance and namespace pins in `consumeGovernanceDigest`, `consumeClaimedRootDigest` and `consumeNttGuardianGovernanceTrieDigest`;
- the core-namespace rejection in the claim body;
- the `CoreState` guardianGovernance pins in `PublishMessage`, `RegisterEmitter` and the claim body (each pair before and after the charge);
- the replay node consumer and namespace pins in `VerifyAndConsumeVAA` (they protect integrators);
- the fee timestamp check.

The other pins are redundant with Daml authorization or with a second check. They are defense in depth.

## Trust base

The results hold under these assumptions:

1. `secp256k1WithEcdsaOnly` returns true only for a signature by the holder of the key, on the raw digest. Evidence for "no pre-hash": `testParseAndVerifyVAA` in `canton/test/daml/Test/TestCore.daml` and LocalNet runs. The DER encoding is not modelled.
2. keccak256 is collision resistant. No proof assumes global injectivity; results say "equal inputs, or a named keccak collision". A differential test on 16 VAAs confirms the model of the builtin as "hash of the decoded hex".
3. Daml-LF and Canton enforce authorization, activeness and atomicity.
4. `partyToText` is injective.
5. NTT choice bodies that hold guardianGovernance authority use it only through `VerifyAndConsumeGuardianGovernanceVAA` and `ClaimGuardianGovernanceReplayRoot`. NTT is outside this run. Add this item to the NTT review checklist.
6. The Splice `Allocation_ExecuteTransfer` controllers are executor, sender and receiver (read from `AllocationV1.daml` in the vendored DAR).

## Gaps

- TLA+ results hold for small bounds. Lean carries the unbounded parts of the trie and the state machine. Larger-bound runs found no violation. A time cap bounds `VictimShadow`.
- Not modelled: package upgrades, re-genesis helpers, contention between racing transactions, the year-9999 `addRelTime` limit, Canton topology (who confirms).
- P10 liveness means "enabled", not fairness: no honest path waits for the operator, but the model does not show an honest submitter wins a race.

## Re-run

From `canton/verification`:

```sh
LEAN_BIN=<CantonIntegration>/.claude/toolchains/lean-4.36.0-darwin_aarch64/bin \
TLA2TOOLS_JAR=<CantonIntegration>/.claude/toolchains/tla2tools.jar \
PATH=$HOME/.dpm/bin:$PATH ./run_all.sh
```

The script does clean Lean builds. It rejects `sorry`, `axiom` and `native_decide`. It also rejects any axiom other than `propext`, `Classical.choice` and `Quot.sound`. It runs every TLC configuration, checks each mutation against `tla/mutations/expected.tsv`, and runs the differential tests. The existing core suite (`canton/test`, `dpm test`) passes: 200 tests.

Last full run (2026-12-08, `run_all.sh` exit 0, "all verification checks passed"):

| Stage | Result |
|---|---|
| Lean | 3 packages build clean from scratch; standard axioms only |
| TLC main | 10 configurations, no error; `VictimShadow` 3.50 M distinct states in the 900 s cap, no error |
| TLC mutations | 30 of 30 per-check mutations match `expected.tsv`; 6 all-pins-off configurations violate; `NoPins_Victim` holds |
| Differential | 164 VAA and 63 governance vectors, 0 mismatches (Daml and Lean against Go); 24 non-canonical choice cases, 0 failures |

Toolchains: Lean 4.36.0 (`lean-4.36.0-darwin_aarch64.zip`, sha256 `35ea8a8e…6e39`), TLA+ tools 1.8.0 (`tla2tools.jar`, sha256 `28db9aef…6f1b`). Both checksums equal the GitHub release digests.

## Files

- `lean/WireFormat`, `lean/VaaGovernance`, `lean/ReplayRegistry`: Lean packages (Lean core only).
- `tla/CoreLedger.tla`, `tla/*.cfg`, `tla/mutations/`: TLA+ model, configurations, mutation suite.
- `differential/`: Go vector generator output, Daml runner, `run_differential.sh`. The generator is `sdk/vaa/canton_differential_vectors_test.go`.
- `reports/`: one report per area and one independent fidelity review per area.
- `FINDINGS.md`: all findings with Daml locations, inputs and witnesses.
