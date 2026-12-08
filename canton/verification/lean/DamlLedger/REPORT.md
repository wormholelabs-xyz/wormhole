# DamlLedger: authority flow of guardianGovernance and nttCustody

## Scope

This package is a Lean 4 model of a Daml ledger. It also models the wormhole-core and NTT choices that hold guardianGovernance (gg) or nttCustody signatures.

The package proves one property for each transaction tree. The submitters of the tree are not gg and not nttCustody. Then each action that uses gg or nttCustody authority is on a fixed allowlist. The proof is by induction on the tree. It holds for each tree depth and for each number of deployments.

Sources:

- Core: `canton/core/daml` on this branch.
- NTT: `canton/ntt/daml/Wormhole/Ntt` at commit `9095d12a`.
- Each choice in `Conformance.lean` has a `File.daml:line` reference.

Attacker model:

- The attacker controls its own manager: its admin, factory, registry and interface implementations.
- An attacker interface implementation is an arbitrary tree of actions. Daml authorization is its only limit.
- Vetted packages are honest.
- Cryptography holds. Daml authorization holds.

## Files

| File | Contents |
| --- | --- |
| `DamlLedger/Ledger.lean` | Generic ledger: contracts, active contract set, `Update` programs, authorization, `ensure`, consuming archive, abort. |
| `DamlLedger/Model.lean` | Core and NTT contracts, choices, signatories, controllers, `ensure` clauses, deployment key. |
| `DamlLedger/Conformance.lean` | `Emits`: the sub-actions that each core and NTT choice body can make. `Valid`: a well-formed transaction tree. |
| `DamlLedger/Invariant.lean` | Store invariant `Inv`, argument facts `ArgsOK`, quorum submissions, lemmas for each node. |
| `DamlLedger/AuthorityFlow.lean` | The induction, the main theorem, the history theorem, deployment identity, isolation corollaries. |
| `DamlLedger/Mutations.lean` | Counterexample with one pin removed. |
| `DamlLedger/Witnesses.lean` | Non-vacuity witnesses, and the vacuity check of the superseded quorum rule. |
| `Axioms.lean` | `#print axioms` for each main theorem. |
| `check.sh` | Clean build and axiom gate. |

## Proven theorems

### Ledger library (`Ledger.lean`)

| Theorem | Statement |
| --- | --- |
| `authority_provenance` | A party in the authorizer set of a node is a submitter, or a signatory of an enclosing exercised contract. |
| `required_authorizer_provenance` | Each party that a node requires is a submitter, or a signatory of an enclosing exercised contract. |
| `interpret_wellAuthorized` | Each tree that the interpreter commits is well-authorized. |
| `submit_of_abort` | A program that aborts commits no change to the ledger. |
| `create_then_abort_commits_nothing` | A create followed by an abort leaves the ledger unchanged. |
| `nested_abort_aborts` | An abort in a nested choice body aborts the full transaction. |
| `consuming_exercise_archives` | A consuming exercise removes the contract from the active set. |

### Authority flow (`Invariant.lean`, `AuthorityFlow.lean`)

| Theorem | Statement |
| --- | --- |
| `Valid.wellAuthorized` | Each `Valid` tree is well-authorized in the library model. |
| `create_inv` | Each contract that a valid create node makes satisfies `Inv`. |
| `argsOK_of_emits` | A core or NTT body supplies correct arguments to each choice it nests. |
| `unvetted_actors_clean_of_emits` | A core or NTT body gives unvetted code no gg or nttCustody authority. |
| `pinnedOpaqueTarget_of_emits` | A core or NTT body gives gg or nttCustody authority to third-party code only at two targets. See below. |
| `hyp_children` | The induction step: the hypothesis moves from an exercise to each child. |
| `reach_hyp` | The hypothesis holds at each node of the tree, at each depth. |
| `authority_flow` | Main theorem. See below. |
| `storeInv_of_history` | Each contract in the store satisfies `Inv`. The proof is by strong induction on the contract id. |
| `authority_flow_of_history` | `authority_flow`, with the store invariant from the history. |

`authority_flow` has these hypotheses:

1. `Assumptions`: gg is not nttCustody, and the quorum rule for `AcceptAdminToGovernance`.
2. Each contract in the store satisfies `Inv`.
3. The submitters are not gg and not nttCustody.
4. The tree is `Valid` with all pins on (`Pins.all`).
5. `VettedBodiesKeep`: the trust assumption on vetted code.

Then, for each node at each depth:

- If the node uses gg or nttCustody authority, the node is in `AllowedAction`.
- If the node targets unvetted code, the node uses no gg or nttCustody authority.

What the allowlist adds to `Valid`:

- `Valid` already requires each child of a core or NTT body to be an `Emits` child. Thus the allowlist for these nodes is the hand-written `Emits` relation, with its over-approximations (see Modelling gaps).
- The new content has three parts:
  - the parent contract satisfies `Inv`;
  - a child on third-party code matches `PinnedOpaqueTarget`;
  - unvetted code never uses gg or nttCustody authority.

`PinnedOpaqueTarget` has two cases:

1. `BurnMintFactory_BurnMint` on the canonical CoinFactory of gg.
2. `TransferFactory_Transfer` with sender nttCustody, on a vetted factory. The factory is the committed factory of a lock/unlock manager that gg administers.

### Ledger history (`AuthorityFlow.lean`)

`History` puts each stored contract in one of three classes:

1. Genesis: the contracts of the genesis transactions. `genesisSatisfiesInv` is an assumption about these contracts only.
2. A contract from a valid transaction whose submitters are not gg and not nttCustody.
3. A contract from a transaction that gg alone submits (`QuorumSubmitted`). The root is an admin choice on a manager that gg administers: `SetFactory`, `SetPaused`, `ProposeAdminTransfer` or `RetractAdminTransfer`.

The proof of `storeInv_of_history` covers classes 2 and 3. It does not assume `Inv` for quorum submissions.

### Deployment identity (`AuthorityFlow.lean`)

A deployment is one registration. `Manager.deploymentKey` is (gg, registering admin, `managerId`). Two managers are in one deployment exactly when their keys are equal.

The model derives the identity fields at registration, as Daml does:

- `managerAddress` is `managerAddressFor gg registeringAdmin managerId` (`Governance.daml:323`, `Manager.daml:245`).
- `replayNamespace` is `deploymentNamespaceFor` of the token configuration, instrument, registering admin and `managerId` (`Governance.daml:324`, `Manager.daml:377`).
- `transceiverEmitterId` is the id of a stored gg-owned emitter (`Governance.daml:297-300`).
- The replay root for the namespace is stored (`Governance.daml:318-321`).
- The LockedLedger has the derived address and the initial admin (`Governance.daml:351-357`).
- No manager choice changes these fields (`Manager.SameDeployment`).

`Inv` holds the address derivation for each stored gg manager.

| Theorem | Statement |
| --- | --- |
| `deploymentKey_of_managerAddress` | Two stored gg managers with equal addresses are in one deployment. |

### NTT isolation corollaries (`AuthorityFlow.lean`)

Each corollary holds at each node of each valid tree. Thus each corollary holds for each number of deployments, transfers and nesting levels. The last four corollaries also need `IdentityAssumptions`.

| Theorem | Statement |
| --- | --- |
| `unvetted_code_never_holds_protected_authority` | An exercise on unvetted code has no gg or nttCustody controller. |
| `ledger_write_stays_in_deployment` | Only an `NttManager` body writes a gg `LockedLedger`. The ledger address is the address of the writer. Each stored gg manager that owns this ledger is in the deployment of the writer. |
| `publish_stays_on_own_transceiver` | A manager body publishes only on its own transceiver emitter. Each stored gg manager with this transceiver is in the deployment of the publisher. |
| `governance_consume_stays_in_own_namespace` | A manager body consumes governance VAAs only in its own namespace. Each stored gg manager with this namespace is in the deployment of the consumer. |
| `custody_authority_reaches_only_vetted_factory` | nttCustody authority gets to third-party code only as the reserve transfer of a lock/unlock manager that gg administers. The target is the vetted committed factory. |

### Mutation check (`Mutations.lean`)

| Theorem | Statement |
| --- | --- |
| `rotation_pin_is_load_bearing` | Remove `requireCanonicalFactory` from `SetFactoryByVaa` (`Manager.daml:935`). Then all other hypotheses hold, and unvetted code gets gg authority. |
| `rotation_rejected_with_pin` | With the pin on, the same rotation is not a valid transaction. |

The counterexample has two transactions with clean submitters:

1. `SetFactoryByVaa` moves a burn/mint manager that gg administers to an attacker factory. The view admin of the attacker factory is gg.
2. A user `Transfer` burns on the new factory. The burn gives gg authority to the attacker code.

### Witnesses (`Witnesses.lean`)

These theorems show that the hypotheses are satisfiable together in realistic worlds.

| Theorem | Statement |
| --- | --- |
| `BurnMint.mint_satisfies_authority_flow_hypotheses` | A burn/mint `Mint` (executor, `Deposit`, canonical `BurnMint`, Coin create) satisfies each hypothesis of `authority_flow`. |
| `Acceptance.acceptance_satisfies_authority_flow_hypotheses` | The guardians signed `AcceptAdminToGovernance`. An `AcceptAdminTransferByVaa` moves a lock/unlock manager to gg and its reserve to nttCustody. Each hypothesis of `authority_flow` holds, and `IdentityAssumptions` holds. |
| `unscoped_quorum_rule_is_vacuous` | The superseded quorum rule quantified over each `Manager` value. Under it, one cid without vetted code rules out each signed acceptance. |
| `acceptance_world_violates_unscoped_rule` | The acceptance world above does not satisfy the superseded rule. |
| `QuorumSetFactory.rotated_manager_satisfies_inv` | gg alone submits `SetFactory` on a lock/unlock manager that gg administers. `storeInv_of_history` proves `Inv` for the successor, which is not a genesis contract. |

## Gate output

Run `LEAN_BIN=<toolchain bin> ./check.sh`. The script removes `.lake/build` and builds the package. It searches the sources for `sorry`, `native_decide` and `axiom`. Then it runs `#print axioms` on 30 theorems.

    build: clean
    sources: no sorry, no native_decide, no axiom
    PASS: 30 theorems use only propext, Classical.choice, Quot.sound

## Trust base

- The Lean 4.36.0 kernel, and the axioms `propext`, `Classical.choice` and `Quot.sound`.
- The hand translation from Daml to `Emits`, `controllers`, `signatories` and `Ensure`. A reviewer must compare each constructor with its Daml reference.
- `Assumptions.custodyIsNotGuardianGovernance`: `Genesis.daml:153`.
- `Assumptions.quorumVetsFactory`: the guardians sign `AcceptAdminToGovernance` for (managerAddress, configEpoch) only after they vet the factory of the manager at that configuration. The rule applies to stored managers only.
  - `Manager.daml:221-226` checks the action against the stored configuration.
  - In Daml, the pair identifies one factory. Each choice that changes the factory consumes the manager and increments `configEpoch` (`Manager.daml:228-230`).
  - The model keeps archived contracts in the store. Thus the rule applies to each stored manager at the pair.
- `QuorumAdminChoice` for `SetFactory`: the quorum submits `SetFactory` on a lock/unlock manager that gg administers only with a factory that it vetted. `Manager.daml:690-700` has no on-ledger check for lock/unlock.
- `VettedBodiesKeep`: vetted code that holds gg or nttCustody authority gives it only to vetted code. This is an audit obligation for each vetted package. See Audit items.
- `History.genesisSatisfiesInv`: the genesis contracts satisfy `Inv`. This applies to genesis contracts only.
- `IdentityAssumptions`, for the isolation corollaries:
  - `managerAddressCollisionFree`: keccak collision resistance on `derivedAddress` (`Manager.daml:245`). Phase 1 (P8) proves the preimage encoding injective.
  - `transceiverEmitterIssuedOnce`: the core EmitterRegistry issues each emitter id one time for each gg (`State.daml:709`, phase 1 P9). Each registration takes the emitter that it creates.
  - `replayNamespaceClaimedOnce`: the core claims each (gg, namespace) root one time (`State.daml:854`, phase 1 P8 and P9). Each registration claims its own namespace.

## Audit items

`VettedBodiesKeep` holds for the canonical CoinFactory (`CantonExamples/tokens/cip0056`):

- Burn and transfer inputs are `fetchFromInterface @Coin`.
- It creates only Coin, CoinTransferInstruction and CoinAllocation.
- It exercises only `TransferPreapproval_Receive`, a template choice.

Each lock/unlock registry that the quorum vets needs the same audit. Three paths give its `TransferFactory_Transfer` nttCustody authority together with `extraArgs` that the caller supplies:

| Path | Caller |
| --- | --- |
| `Release` (`Manager.daml:1093`) | the executor |
| `ConsolidateCustody` (`Manager.daml:1141`) | any party |
| the merge in `Transfer` (`Manager.daml:963`) | the user |

The audit must show that the registry does not exercise an interface choice on a contract id from the context or from `extraArgs`.

Package upgrades: in Canton 3, package preference selects the code that runs, by package name. `requireCanonicalFactory` (`Manager.daml:146-155`) uses `fetchFromInterface @CoinFactory`. Under upgrades, this check probably matches by package name and qualified template name, not by package id. Nobody verified this. If it is true, the pin trusts the CoinFactory version that the guardian participants vetted. The model has no upgrades.

## Modelling gaps

- `Emits` is an over-approximation. A body can emit each permitted child any number of times. The model leaves out asserts that are not pins. This is sound for safety. It does not prove liveness. These over-approximations stay in the allowlist:
  - each manager body can exercise `GetGuardianGovernance` with any reader, gg included;
  - `TransferAdmin` can name any successor admin that its `Pre` and `ArgsOK` allow.
- The model removes fetch nodes and rollback nodes. `Valid` and `Emits` have no fetch case. A fetch has no children and gives no authority, thus the projection is sound for authority. A rollback node (try/catch) keeps the authorization of its children, thus to flatten it is sound. Core and NTT production code has no try/catch.
- `Valid.wellAuthorized` proves that each `Valid` tree is Daml-authorized. The other direction rests on the hand translation: each Daml-authorized tree that matches the code is `Valid`.
- The model leaves out observers, divulgence and privacy.
- The model leaves out amounts, balances, fees and holdings. The theorems are about authority only.
- feeCustody is out of scope. Its authority reaches third-party `Allocation_ExecuteTransfer` code by design (`Fees.daml:105-110`). The theorems say nothing about it.
- Contract ids are natural numbers in creation order. Canton contract ids are hashes. The model uses the order only to show that a create is not an enclosing exercised contract.
- The store keeps archived contracts. Thus the model cannot prove uniqueness that depends on consumption, such as one `managerId` for each registration. `IdentityAssumptions` states those facts.
- `Valid` is a declarative relation. Only `WellAuthorized` links the `Update` interpreter to it. The package does not prove that each interpreter run gives a `Valid` tree.
- Interface views are fields of the contract (`viewAdmin`). The model trusts the view of vetted code.
- The model leaves out package upgrades, changes to package vetting, and time.
- `Pre` has only the entry checks that the proof reads.
- The mutation check covers one pin. The other pins have no separate test here. Part A tests them in TLA+.
- Quorum submissions cover four admin choices. Other choices that gg submits alone are outside `History`.

## Findings

- No safety defect on the current code.
- The CIP-56 pin "transfer sender must not be guardianGovernance" (`Cip56.daml:109`) is redundant for this property. The `NttManager` ensure clause `reserveCustodian /= guardianGovernance` gives the same result. Keep the pin as defense in depth.
- These pins are load-bearing in the proof:
  - the canonical factory at registration, at `SetFactory` and at `SetFactoryByVaa`;
  - the quorum rule for nttCustody custody;
  - the transceiver, ledger and namespace pins, for the isolation corollaries.

## Review fixes

An independent review found nine issues (F1 to F9). The changes:

| Finding | Change |
| --- | --- |
| F1 | `quorumVetsFactory` applies to stored managers only. `Acceptance` is a witness with a signed acceptance. The superseded rule stays as `UnscopedQuorumVetsFactory`, with its vacuity proof. |
| F2 | `History` has a class for quorum submissions. `create_inv` proves `Inv` for them from `QuorumAdminChoice`. Genesis covers only genesis contracts. |
| F3 | Audit items: lock/unlock registry paths, and the upgrade caveat. |
| F4 | Registration derives the deployment identity. `IdentityAssumptions` names the uniqueness facts. The isolation corollaries compare deployment keys. |
| F5 | The report states the allowlist content. `governanceCreatesLedger` fixes the ledger address and admin. `ledgerSucceeds` keeps the admin except on `SetAdmin`. |
| F6 | The report states the fetch and rollback projection. |
| F7 | `Pins.ledgerIsOwn` documents the `SetAdmin` derivation (`Ledger.daml:105`). |
| F8 | `Ensure` has `consumer /= guardianGovernance` (`Replay.daml:162`) and the two `pendingAdmin` clauses (`Manager.daml:584-585`). |
| F9 | feeCustody is out of scope. |
