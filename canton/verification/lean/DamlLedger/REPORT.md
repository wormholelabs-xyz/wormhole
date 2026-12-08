# DamlLedger: authority flow of guardianGovernance and nttCustody

## Scope

This package is a Lean 4 model of a Daml ledger. It also models the wormhole-core and NTT choices that hold guardianGovernance (gg) or nttCustody signatures.

The package proves one property for each transaction tree. The submitters of the tree are not gg and not nttCustody. Then each action that uses gg or nttCustody authority is on a fixed allowlist with pinned arguments. The proof is by induction on the tree. It holds for each tree depth and for each number of deployments.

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
| `DamlLedger/Model.lean` | Core and NTT contracts, choices, signatories, controllers, `ensure` clauses. |
| `DamlLedger/Conformance.lean` | `Emits`: the sub-actions that each core and NTT choice body can make. `Valid`: a well-formed transaction tree. |
| `DamlLedger/Invariant.lean` | Store invariant `Inv`, argument facts `ArgsOK`, lemmas for each node. |
| `DamlLedger/AuthorityFlow.lean` | The induction, the main theorem, the history theorem, isolation corollaries. |
| `DamlLedger/Mutations.lean` | Counterexample with one pin removed. |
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

1. `Assumptions`: gg is not nttCustody, and the quorum rule below.
2. Each contract in the store satisfies `Inv`.
3. The submitters are not gg and not nttCustody.
4. The tree is `Valid` with all pins on (`Pins.all`).
5. `VettedBodiesKeep`: the trust assumption on vetted code.

Then, for each node at each depth:

- If the node uses gg or nttCustody authority, the node is in `AllowedAction`.
- If the node targets unvetted code, the node uses no gg or nttCustody authority.

`AllowedAction` is the allowlist:

- A submitted node: never allowed.
- A node in vetted code: allowed only on vetted code.
- A node in unvetted code: never allowed.
- A node in a core or NTT body: allowed only as an `Emits` child with pinned arguments. The parent contract must satisfy `Inv`. A child on third-party code must match `PinnedOpaqueTarget`.

`PinnedOpaqueTarget` has two cases:

1. `BurnMintFactory_BurnMint` on the canonical CoinFactory of gg.
2. `TransferFactory_Transfer` with sender nttCustody, on a vetted factory. The factory is the committed factory of a lock/unlock manager that gg administers.

### NTT isolation corollaries (`AuthorityFlow.lean`)

Each corollary holds at each node of each valid tree. Thus each corollary holds for each number of deployments, transfers and nesting levels.

| Theorem | Statement |
| --- | --- |
| `unvetted_code_never_holds_protected_authority` | An exercise on unvetted code has no gg or nttCustody controller. |
| `ledger_write_stays_in_deployment` | A gg-controlled `LockedLedger` write comes only from the `NttManager` of the same deployment. The gg and the manager address are equal. |
| `publish_stays_on_own_transceiver` | A manager body publishes only on the transceiver emitter of its own deployment. |
| `custody_authority_reaches_only_vetted_factory` | nttCustody authority gets to third-party code only as the reserve transfer of a lock/unlock manager that gg administers. The target is the vetted committed factory. |

### Mutation check (`Mutations.lean`)

| Theorem | Statement |
| --- | --- |
| `rotation_pin_is_load_bearing` | Remove `requireCanonicalFactory` from `SetFactoryByVaa` (`Manager.daml:935`). Then all other hypotheses hold, and unvetted code gets gg authority. |
| `rotation_rejected_with_pin` | With the pin on, the same rotation is not a valid transaction. |

The counterexample has two transactions with clean submitters:

1. `SetFactoryByVaa` moves a burn/mint manager that gg administers to an attacker factory. The view admin of the attacker factory is gg.
2. A user `Transfer` burns on the new factory. The burn gives gg authority to the attacker code.

The counterexample also shows that the other hypotheses of `authority_flow` are satisfiable together.

## Gate output

Run `LEAN_BIN=<toolchain bin> ./check.sh`. The script removes `.lake/build` and builds the package. It searches the sources for `sorry`, `native_decide` and `axiom`. Then it runs `#print axioms` on 23 theorems.

    build: clean
    sources: no sorry, no native_decide, no axiom
    PASS: 23 theorems use only propext, Classical.choice, Quot.sound

## Trust base

- The Lean 4.36.0 kernel, and the axioms `propext`, `Classical.choice` and `Quot.sound`.
- The hand translation from Daml to `Emits`, `controllers`, `signatories` and `Ensure`. A reviewer must compare each constructor with its Daml reference.
- `Assumptions.custodyIsNotGuardianGovernance`: `Genesis.daml:153`.
- `Assumptions.quorumVetsFactory`: the guardians sign `AcceptAdminToGovernance` only when the committed factory is vetted.
- `VettedBodiesKeep`: vetted code that holds gg or nttCustody authority gives it only to vetted code.
- `History.genesisSatisfiesInv`: the genesis contracts satisfy `Inv`. Transactions that gg submits are in this set.

## Modelling gaps

- `Emits` is an over-approximation. A body can emit each permitted child any number of times. The model leaves out asserts that are not pins. This is sound for safety. It does not prove liveness.
- The model leaves out fetch nodes, observers, divulgence and privacy.
- The model leaves out amounts, balances, fees and holdings. The theorems are about authority only.
- Contract ids are natural numbers in creation order. Canton contract ids are hashes. The model uses the order only to show that a create is not an enclosing exercised contract.
- `Valid` is a declarative relation. Only `WellAuthorized` links the `Update` interpreter to it. The package does not prove that each interpreter run gives a `Valid` tree.
- Interface views are fields of the contract (`viewAdmin`). The model trusts the view of vetted code.
- The model leaves out package upgrades, changes to package vetting, and time.
- `Pre` has only the entry checks that the proof reads.
- The mutation check covers one pin. The other pins have no separate test here. Part A tests them in TLA+.

## Findings

- No safety defect on the current code.
- The CIP-56 pin "transfer sender must not be guardianGovernance" (`Cip56.daml:109`) is redundant for this property. The `NttManager` ensure clause `reserveCustodian /= guardianGovernance` gives the same result. Keep the pin as defense in depth.
- These pins are load-bearing in the proof:
  - the canonical factory at registration, at `SetFactory` and at `SetFactoryByVaa`;
  - the quorum rule for nttCustody custody;
  - the transceiver, ledger and namespace pins, for the isolation corollaries.
