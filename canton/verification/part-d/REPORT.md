# Phase 2, Part D: trie bounds, fee conservation, disclosure, guardian set rotation

## Result

Lean 4.36.0 (core library only) proves all four items. No property fails on core `f92ff1fff`. No new safety defect.

Run: `LEAN_BIN=<toolchain bin> ./lean/check.sh`. The script removes `.lake/build` and builds the package. It searches the sources for `sorry`, `native_decide` and `axiom`. Then it runs `#print axioms` on 21 theorems.

    build: clean
    sources: no sorry, no native_decide, no axiom
    PASS: 21 theorems use only propext, Classical.choice, Quot.sound

Items 2 and 4 import the phase 1 package `lean/VaaGovernance` by path. Items 1 and 3 have no imports.

## Item 1: replay trie node size bounds

File: `lean/PartD/TrieNodeBounds.lean`. Model: `consumeDigestIntoTrieNode` (`Replay.daml:105-131`). A suffix is the value of its hex digits. The first nibble is `suffix / 16^(63-d)`. The child suffix is `suffix % 16^(63-d)`.

Statement: take a node that a trie can hold (`TrieNodeIsReachable`). A root is empty or holds at most 128 suffixes. Each other node comes from a consume of a digest that an attacker chooses. Then:

| Theorem | Statement |
|---|---|
| `consume_keeps_wellFormed` | A consume keeps the template ensure clause: depth at most 63, no duplicate suffix, each suffix fits its depth. |
| `consume_keeps_sizeBound` | A node at depth d < 63 holds at most 128 + d suffixes. |
| `deepest_node_holds_at_most_sixteen` | A node at depth 63 holds at most 16 suffixes. |
| `node_holds_at_most_190` | Each node holds at most 190 suffixes. |
| `node_stores_at_most_8192_nibbles` | Each node stores at most 8192 suffix hex nibbles. |
| `consume_writes_at_most_8192_nibbles` | One consume creates at most 8192 suffix hex nibbles in total, for a grow or a 16-way split. |
| `replay_trie_node_and_write_bounds` | The three bounds above for each reachable node. |
| `split_can_create_overfull_child` | Witness: 128 suffixes with the same first nibble, plus one, give a child with 129 suffixes. |

An attacker cannot make a node grow without limit. Digest grinding can make a chain of over-full nodes. A node at depth d then holds up to 128 + d suffixes, but its next consume splits it. At depth 63, a node holds at most 16 one-nibble suffixes. Suffixes get shorter as depth increases, and this offsets the extra entries. Thus the root with 128 suffixes of 64 nibbles is the largest payload.

Canton limit: the repository documents no numeric request size limit. `canton/README.md:887-890` states "far below Canton's request caps" and estimates 8.5 KB for a node. The proof confirms the nibble part of that estimate: at most 8192 hex characters of suffixes for each node and each consume. Serialization adds a small overhead for each entry: at most 190 for a node and at most 191 for one split. It also adds the fixed node fields.

Trust and gaps:

- Roots: a claim root is empty (`State.daml:783-788`, `:806-810`). The genesis claimed-roots node holds 1 + n claim digests (`Setup.daml:102-109`). NTT genesis gives n = 1 (`Genesis.daml:252`). The model assumes at most 128 at a root.
- Total trie growth is one suffix for each consume. Each consume needs guardianGovernance authority (`Replay.daml:37-43`; Part B). This file does not model that cost.

## Item 2: fee conservation

File: `lean/PartD/FeeConservation.lean`. Model: the phase 1 transliteration of `chargeFee` (`Fees.daml:64-91`), through `ChargeMessageFee` and `ChargeFee` (`State.daml:183-203`).

| Theorem | Statement |
|---|---|
| `nonpositive_fee_charge_moves_nothing` | A charge of zero or less changes no holding. |
| `positive_fee_charge_executes_allocation` | A successful positive charge executes the allocation. |
| `positive_fee_charge_conserves_value` | The payer is not the fee recipient. The payer loses exactly the leg amount of the fee instrument, and the fee recipient gets exactly that amount. The amount is at least the fee. No other holding changes. guardianGovernance holdings do not change. |
| `self_paid_fee_charge_moves_nothing` | If the payer is the fee recipient, no holding changes. |

Trust assumption (CIP-0056): `Allocation_ExecuteTransfer` on the configured fee instrument moves the leg amount from the leg sender to the leg receiver. It changes no other holding. Governance configures the fee instrument. The instrument admin signs the allocation (`Fees.daml:87-88`). Phase 1 P11 proves that the registry body gets controller authority of the payer and the fee recipient only.

Notes:

- The full leg amount moves. The design does not refund an overpayment (`Fees.daml:60`).
- A self-paid charge collects nothing. Only the fee recipient party can be its own payer, because the payer is the choice controller. This is not a defect.

## Item 3: disclosure harmlessness

File: `lean/PartD/DisclosureHarmlessness.lean`. Model: a choice body is a program of contract reads by id, then a result or an abort. The engine lookup is any function: disclosure blobs, a stale cache or a forgery.

| Theorem | Statement |
|---|---|
| `accepted_run_with_any_lookup_equals_run_on_active_contracts` | Take a run with any lookup that Canton accepts. Then the run on the true active contract set gives the same result and reads the same contracts. |
| `forged_or_stale_read_is_rejected` | Canton rejects a read of a forged blob (wrong contents for its id) or a stale blob (archived contract). |
| `disclosure_hypotheses_are_satisfiable` | The two Canton hypotheses have a model. |

Canton assumptions, stated as hypotheses:

1. `ContractIdBindsContents`: a contract id authenticates at most one contract instance. The id suffix is a hash of the instance. Each validating participant checks it for a disclosed contract.
2. `ActiveContractsAuthenticate`: each active contract authenticates under its own id.
3. Acceptance: each read contract authenticates and is active. The confirmers of the signatories of the read contract check activeness. For trie nodes and `CoreState`, guardianGovernance is a signatory.

Thus a wrong blob can only make the transaction fail. A blob can be authentic and active, but for a different contract id than the intended id. That is a choice of argument, not a disclosure fault. Phase 1 pins cover that case: the guardianGovernance and namespace pins, and the cover check of the trie node (`Replay.daml:112`).

Gaps: the model covers reads only. It does not model the Canton protocol. Nobody checked the three assumptions against the Canton source.

## Item 4: guardian set rotation continuity

File: `lean/PartD/GuardianSetRotation.lean`. Model: the phase 1 transliteration of `applyGovernance` (`State.daml:314-333`), `pruneStoredGuardianSets` (`State.daml:595-599`), `isActiveAt` (`GuardianSet.daml:135-138`), `verifyVAA` (`VAA.daml:83-95`) and the signing-set lookup (`State.daml:112`).

| Theorem | Statement |
|---|---|
| `replaced_set_active_iff_within_one_day` | The replaced set is active at time t only if `t / 10^6 <= upgrade / 10^6 + 86400`, in whole seconds. The converse also holds. |
| `upgrade_keeps_replaced_set_verifying_for_one_day` | After an accepted upgrade, a VAA of the replaced set verifies at t exactly when it verified before the upgrade and t is in the window above. |
| `expired_set_verifies_no_vaa` | A stored set past its expiry second verifies no VAA. |
| `governance_never_extends_an_expiry` | After an accepted governance VAA, each stored set with an expiry was stored unchanged before it. Or it is the set that this upgrade replaced, with expiry one day after the upgrade. |
| `governance_keeps_active_previous_set_within_three` | An accepted governance VAA keeps each previous set unchanged if the set is active and at most three indices are newer. |
| `upgrade_installs_set_active_at_every_time` | The new set has the addresses of the VAA and no expiry. It is active at each time from the upgrade on. |

Result: the previous set verifies until its expiry and not after. It survives up to three more upgrades in its window. The phase 1 witness `fourGuardianSetUpgrades_drop_active_genesis_set` (F-VG-2) shows that the bound three is tight. A fourth upgrade in 24 hours drops an active set. EVM keeps such a set. This is a liveness difference, not a safety defect.

New set: it is active from the upgrade on. A signature verifies only if the member of the signer has an attached public key (phase 1 `verifyVaa_rejects_signature_of_member_without_key`). The upgrade copies keys only for addresses in stored sets. New guardians need `AttachGuardianPublicKeys` before they count. If no quorum of keys is attached before the replaced set expires, no set verifies until the attach. This is an operational liveness risk at each guardian set upgrade.

Trust and gaps:

- `now` is Daml ledger time. Canton bounds ledger time against record time with a skew tolerance. The window is one day of ledger time.
- Each theorem covers one step. A trace follows by repeated use. `AttachGuardianPublicKeys` keeps each expiry (phase 1 `AttachTheorems`). This file does not compose the other `CoreState` choices into one trace theorem.

## Files

- `lean/lakefile.toml`, `lean/lean-toolchain`, `lean/lake-manifest.json`
- `lean/PartD.lean`, `lean/Axioms.lean`, `lean/check.sh`
- `lean/PartD/TrieNodeBounds.lean`
- `lean/PartD/FeeConservation.lean`
- `lean/PartD/DisclosureHarmlessness.lean`
- `lean/PartD/GuardianSetRotation.lean`
