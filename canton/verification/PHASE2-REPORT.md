# Canton formal verification, phase 2: report

## Summary

Phase 2 checks NTT isolation. It also checks the flow of guardianGovernance (gg) and nttCustody authority, and four smaller properties of core. Targets: core `f92ff1fff`, NTT `9095d12a` (ntt 0.13.0).

Result: no safety defect in current core or NTT, in the agreed scope. The models find the 2026-11-17 red-team exploit (F1) on the old code. This shows that they can find this class of defect.

Run all checks: `LEAN_BIN=<lean bin> TLA2TOOLS_JAR=<jar> ./run_all.sh`. Last run: exit 0, "all verification checks passed". The script also runs all phase 1 checks.

## Scope (decisions of 2026-12-08)

- The attacker controls only its own manager: admin, factory, registry and interface code.
- The attacker cannot break cryptography or Daml authorization.
- A vetted package is honest. The vetting process is sound.

## Parts

| Part | Method | Location | Result |
|---|---|---|---|
| A. NTT isolation | TLA+ model, 44 runs and pin mutations | `tla-ntt/` | Holds in scope. Finds F1 on `bceac13d`. |
| B. Authority flow | Lean Daml ledger library, induction on the transaction tree | `lean/DamlLedger/` | Holds for each tree depth and each number of deployments. 30 theorems. |
| C. Daml-LF translator | Protobuf decoder and Lean back end | `translator/` | Translates all of core 0.15.0 and NTT 0.13.0. `verifyVAA` and its helpers are proven equal to the phase 1 hand model. |
| D. Smaller items | Lean | `part-d/` | All hold. 21 theorems. |

Each Lean package builds clean. It has no `sorry`, `native_decide` or `axiom`. Each main theorem uses only `propext`, `Classical.choice` and `Quot.sound`.

## Main results

Part A and Part B show these properties for an attacker manager:

- It cannot mint the instrument of a different deployment.
- It cannot publish on the transceiver emitter of a different deployment.
- It cannot change the peers or the factory of an honest manager.
- It cannot move an honest reserve or an nttCustody holding.
- Its interface code never holds gg or nttCustody authority.
- gg and nttCustody authority reach only a fixed list of actions with pinned arguments.

These properties also hold after the quorum accepts custody of an attacker manager on a vetted registry.

Part D shows these properties of core:

- A replay trie node holds at most 190 suffixes and 8192 suffix nibbles, for digests that an attacker chooses.
- A fee charge moves the fee from the payer to the fee recipient and changes no other holding.
- A forged or stale disclosed contract can only make a transaction fail.
- After an upgrade, VAAs of the previous guardian set stay valid for one day, and not after.

## Load-bearing checks

Each of these checks alone stops an attack in the model. No other check backs it up:

| Check | Attack without it |
|---|---|
| `Manager.daml:627` (SetPeer emitter) | Publish on an honest emitter |
| `Manager.daml:1005` (Transfer emitter) | Publish on an honest emitter |
| `Manager.daml:419` (ledger of this deployment) | Credit the ledger of a different manager |
| `Manager.daml:540` (inbound peer) | Release or mint from a peer that is not configured |
| `Manager.daml:1274` (preapproval instrument) | Mint a different instrument |
| `Manager.daml:935` (canonical factory on `SetFactoryByVaa`) | gg authority in attacker code |

The custody checks are redundant: `nttCustody` as custodian (`Manager.daml:394`), the custodian checks (`:582`, `:741`) and the sender check (`Cip56.daml:109`). Each one alone keeps gg out of registry code.

## Recommendations

1. Hardening: `Manager.daml:935` is the only barrier against an executor that relays a rotation VAA with an attacker factory. Put the factory in the `RotateToCanonicalFactory` VAA payload as a second guard.
2. Audit: each lock/unlock registry that the quorum vets gets nttCustody authority with caller-supplied `extraArgs`. Three paths do this: `Release` (`:1093`), `ConsolidateCustody` (`:1141`) and the merge in `Transfer` (`:963`). Make sure that the registry does not exercise an interface choice on a contract id from these inputs. The canonical CoinFactory passes this audit.
3. Operations: after a guardian set upgrade, attach the public keys of the new guardians within one day. If the guardians do not attach a quorum of keys before the previous set expires, no set accepts VAAs.
4. Govern `token-cip0056` vetting on gg hosts. `requireCanonicalFactory` matches by package name (see Phase 2b). Optional: pin the package id before the burn and mint calls.

## Out of scope

With an unvetted registry, the quorum acceptance of custody opens two residuals:

- The attacker registry runs as nttCustody and moves other reserves.
- The attacker registry needs no authority at all. It reports existing nttCustody holdings as received at the hand-off, and its manager then claims reserves of a different manager.

The vetting decision covers both. With a vetted registry, neither occurs.

## Trust base

- Lean 4.36.0 kernel and TLC 1.8.0.
- Cryptography: secp256k1 signatures and keccak collision resistance.
- Daml and Canton authorization. Canton contract-id binding and activeness checks (Part D, item 3).
- The hand translation from Daml to the models. Two independent fidelity reviews compared it with the Daml source. They found 18 issues. This version fixes all of them.
- Named assumptions:
  - the quorum vets each factory that it accepts or sets;
  - vetted code gives gg and nttCustody authority only to vetted code;
  - the core issues each emitter id one time, and claims each namespace one time.

## Translator (Part C)

The spike estimated 12 to 18 days and recommended against a build. A second session built it anyway:

- The decoder reads Daml-LF 2 protobuf with the Python standard library only.
- Lean output for core and NTT builds clean.
- Differential tests against the Daml engine pass: 227 parser vectors, 51 core choice scenarios, 47 NTT codec and amount cases. Both mutation checks catch the change.
- `Refinement.verifyVAA_refines`: the generated `verifyVAA` accepts exactly when the phase 1 hand model accepts. The hypotheses are crypto wrapper agreement and input bounds.
- The translator adds the decoder, the back end and the semantics of 50 builtins to the trust base. The differential tests check them. They do not prove them.

## Phase 2b: closed items

| Item | Result | Location |
|---|---|---|
| Replay trie consume refinement | The generated `consumeDigestIntoTrieNode` gives the outcome of the hand model for each input. | `translator/lean/Refinement/TrieConsume.lean` |
| Governance refinement | The generated `applyGovernance` and `governanceOutcomeFor` give the outcome of the hand model. The parser agreement is a hypothesis. 227 differential vectors check it. | `translator/lean/Refinement/Governance*.lean` |
| NTT choice differential | 29 of 29 choice steps agree with the Daml engine. Each load-bearing pin has a rejection case. | `translator/differential/` |
| NTT refinement to `Emits` | Each child of the 21 NTT choices with gg or nttCustody authority is a child that `Emits` allows. | `translator/lean/Refinement/Ntt*.lean` |
| Load-bearing pins | The seven pins are proven on the generated code at the argument level. A proof fails when the `:540` pin is disabled. | `translator/lean/Refinement/NttPins.lean` |
| Amulet registry audit | Splice Amulet 0.10.2 satisfies `VettedBodiesKeep`. | `audits/AMULET-VETTED-BODIES.md` |
| Package upgrades | `requireCanonicalFactory` pins the package name, not the package id. | `audits/CANONICAL-FACTORY-UPGRADES.md` |

The translator audit has 252 theorems. Each uses only `propext`, `Classical.choice` and `Quot.sound`.

Package upgrade result: the code that runs with gg mint authority is any `token-cip0056` version that each gg host vetted. The submitter selects the version. This agrees with the vetting decision. It adds an operations rule: vet one reviewed package id on each gg host, and unvet the old id after each upgrade.

Open after phase 2b:

- The generated parsers have no proof against the phase 1 parser model.
- The ledger steps (create and archive) of the trie consume choices have no proof.
- The pin proofs use the rule that each contract id has one contract.
- The RegisterManager creation checks cover the gg party only.
- No pin covers the target of the `SetAdmin` exercise in `TransferAdmin`.

## Limits

- TLA+ bounds are small: 5 managers, 4 instruments, balances up to 3. Part B removes the bound for authority, not for amounts.
- Not modelled: package upgrades, contention between transactions, topology changes, privacy.
- The translator proofs link the generated code to the hand models for `verifyVAA`, trie consume, governance and the NTT choice children. The generated parsers and the ledger steps of trie consume are still hand-model trust.

## Reports

- `tla-ntt/REPORT.md`
- `lean/DamlLedger/REPORT.md`
- `part-d/REPORT.md`
- `translator-spike/DECISION.md`
- `translator/TRANSLATOR.md`
- `audits/AMULET-VETTED-BODIES.md`
- `audits/CANONICAL-FACTORY-UPGRADES.md`
- Phase 1: `REPORT.md`, `FINDINGS.md`
