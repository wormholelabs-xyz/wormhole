# Replay trie and identity encodings (P7, P8)

Lean 4.36.0 package `canton/verification/lean/ReplayRegistry`. Core Lean only. No Mathlib, no lake dependencies.

## Result

- All P7 and P8 properties have checked proofs.
- No `sorry`, no `axiom` declaration, no `native_decide`.
- Each top theorem prints its axioms. Each one uses only `propext`, `Classical.choice` and `Quot.sound`.
- The trie model has consume steps and the implicit `Archive`. On every run, each digest has at most one covering node, and a recorded digest fails on every active node. The partition (exactly one covering node) holds on runs without archive. A direct `create` is outside the model (see Gaps).
- The P8.3 results are the disjunctive forms: inputs equal, or the two named preimages are a keccak collision. No theorem assumes that keccak is collision-free.
- One requested statement is false as written: "outside the core" is disjoint from the NTT namespace classes. The report records a counterexample as finding C-1 in `FINDINGS.md`. It has no impact.

## Build

```sh
export PATH=/Users/smurf/WormholeLabs/CoreTeam/CantonIntegration/.claude/toolchains/lean-4.36.0-darwin_aarch64/bin:$PATH
cd canton/verification/lean/ReplayRegistry
lake build
```

Last line: `Build completed successfully (18 jobs).` The build prints no warnings.

## Files

| File | Content |
|---|---|
| `ReplayRegistry/Trie.lean` | Transliteration of the Replay.daml trie rule |
| `ReplayRegistry/TrieNode.lean` | Node lemmas: failure cases in check order, grow, split, bucket fold |
| `ReplayRegistry/TrieConsume.lean` | Full outcome of one consume exercise |
| `ReplayRegistry/TrieInvariant.lean` | Trie invariants, no-replay theorems, induction over consume and archive steps |
| `ReplayRegistry/Namespace.lean` | Namespace predicates, node templates, State.daml consume wrappers |
| `ReplayRegistry/Encoding.lean` | `intToBytesN`, `lenPrefixed`, UTF-8, preimages, `emitterAddressFor`, `claimedRootDigest` |
| `ReplayRegistry/Genesis.lean` | `mkInitialClaimedRootsNode` and the root claims |

## Theorems and properties

### P7: replay trie

| Theorem | Property |
|---|---|
| `consume_step_preserves_invariant_and_records_exactly_the_digest` | P7.1, P7.2 (consume). From a well-formed trie with at most one covering node per digest, a consume step keeps well-formedness. It keeps the covering-node count of each 64-nibble digest, so it keeps both "at most one" and "exactly one". The digest has 64 nibbles, an active node covers it, and the trie did not record it before. The recorded set becomes exactly old ∪ {d}. |
| `archive_step_keeps_invariant_and_fails_closed` | P7.1, P7.2 (archive). The implicit `Archive` of an active node keeps well-formedness and "at most one covering node". Covering-node counts do not rise. The recorded set does not grow. The archived node recorded each digest that the archive removes. After the archive, no active node covers a 64-nibble digest of the archived subspace (fail-closed). |
| `exercise_ok_is_sound` | P7.1, P7.4 at node level. Grow and split create well-formed nodes. The created nodes cover exactly the subspace of the archived node. A split creates exactly 16 children with prefix `p ++ [n]`. The returned node is a created node and records d. |
| `exercise_succeeds_on_fresh_covered_digest` | P7.4. On a well-formed node, a covered and unrecorded 64-nibble digest always succeeds. No `parseHexTextOrAbort` aborts in the split path, the 16-children check passes, the lookup finds the covering child, and each `ensure` passes. |
| `depth63_node_holds_at_most_16_suffixes` | P7.4. A well-formed depth-63 node holds at most 16 suffixes. |
| `consume_of_recorded_digest_fails_on_every_active_node` | P7.3 for one trie state. In a well-formed trie with at most one covering node per digest, a recorded digest fails on every active node. The covering node fails with "digest already consumed". Every other node fails with "replay node does not cover digest". |
| `exercise_of_recorded_digest_fails_on_every_active_node` | P7.3 for one trie state, for the whole choice body. |
| `reachable_trie_keeps_invariant` | P7.5 for runs of consume and archive steps, from a well-formed start with at most one covering node per digest. Each reachable trie is well formed and has at most one covering node per digest. The consumed digests are distinct and were not recorded at the start. The active nodes record only digests that the run recorded (start or consume). Each digest that the run recorded has 64 nibbles, and it is still recorded or has no covering node. Covering-node counts do not rise above the start counts. The subspace of each node archived in the run has no covering node. |
| `ever_recorded_digest_fails_on_every_active_node_of_reachable_trie` | P7.3, the no-replay theorem for runs of consume and archive steps. A digest that the run recorded at any point fails on every active node of the reachable trie. The covering node fails with "digest already consumed". Every other node fails with "replay node does not cover digest". This includes every node after an archive of the subspace. |
| `ever_recorded_digest_exercise_fails_on_every_active_node_of_reachable_trie` | The same for the whole choice body. |
| `consume_only_run_keeps_partition_and_records_exactly_its_digests` | P7.5 for runs without archive, from a well-formed partitioned start. Each reachable trie has exactly one covering node per 64-nibble digest (`TrieIsPartitioned`). The consumed digests are distinct and new. Recorded = start ∪ consumed. |
| `trie_from_empty_root_records_exactly_its_consumed_digests` | P7.5 for runs without archive, from one empty root. The trie has exactly one covering node per 64-nibble digest. Recorded = consumed digests. For the covering node, `checkTrieNodeRecordsDigest` is true if and only if the trie records the digest. |
| `consumeGovernanceDigest_only_consumes_into_core_governance_trie` | P7.6. The node has namespace `wormhole-core:governance` and the given guardianGovernance. All created nodes keep both. |
| `consumeNttGuardianGovernanceTrieDigest_never_consumes_into_core_namespace` | P7.6. The node namespace is the given NTT namespace and has no `wormhole-core:` prefix. The node has the given guardianGovernance. |
| `consumeClaimedRootDigest_only_consumes_into_claimed_roots_tree` | P7.6. The node has namespace `wormhole-core:replay-roots` and the given guardianGovernance. |
| `verifyAndConsumeVaa_rejects_every_core_namespace` | P7.6. A success has a namespace outside the core. This excludes the claimed-roots tree and the core governance trie. Consumer, namespace and guardianGovernance of the node match. The consumer is not guardianGovernance. |
| `nttGuardianGovernanceTrie_namespace_is_outside_the_core` | P7.6. `checkReplayNamespaceIsNttGuardianGovernanceTrie ns → ¬ coreReplayNamespacePrefix isPrefixOf ns`. |
| `guardianGovernance_namespace_classes_are_pairwise_disjoint` | P7.6. claimedRoots, coreGovernance, `ntt:<64hex>` and `ntt-governance:<64hex>` are pairwise disjoint. The two core namespaces are not outside the core. |
| `nttGuardianGovernanceTrie_namespaces_are_outside_the_core`, `nttManagerNamespaceWitness_is_nttManager_and_outside_the_core` | C-1. The NTT classes are a subset of "outside the core", with a concrete witness. |

### P8: identity encodings

| Theorem | Property |
|---|---|
| `intToBytesN_of_value_in_range` | P8.1. For 0 ≤ v < 256^w, the result has exactly w bytes and decodes to v. |
| `intToBytesN_ok_inversion`, `intToBytesN_fails_outside_range` | P8.1. A success implies 0 ≤ v < 256^w. Outside that range, the function aborts. |
| `intToBytesN_injective` | P8.1. Injective in v for a fixed width. |
| `derivedAddressPreimage_injective` | P8.2. `utf8(tag) ‖ lp(a) ‖ lp(b) ‖ uint64be(id)` is injective in (a, b, id) for a fixed tag. |
| `claimedRootPreimage_injective` | P8.2. `utf8(tag) ‖ lp(consumer) ‖ lp(namespace)` is injective in (consumer, namespace). |
| `emitterAddressFor_injective_or_keccak_collision` | P8.3. Equal addresses imply equal (registrar, owner, emitterId), or the two named emitter preimages are a keccak collision. |
| `claimedRootDigest_injective_or_keccak_collision` | P8.3. Equal claim digests imply equal (consumer, namespace), or the two named claim preimages are a keccak collision. |
| `domain_tags_differ_in_the_first_nine_bytes` | P8.4. `"wormhole-core:replay-root-claim"` and `"wormhole:emitter:v1"` differ at byte 8 (`-` against `:`). Neither tag is a prefix of the other. |
| `claim_and_emitter_preimages_are_disjoint`, `claim_and_emitter_hashes_coincide_only_by_collision` | P8.4. No claim preimage equals an emitter preimage. Both preimages have at least 9 bytes, so the first differing byte is sufficient. |
| `genesis_claimed_roots_node_records_exactly_the_governance_claims` | P8.5. The genesis node is well formed and alone covers the digest space. It records exactly the claim digests of `coreGovernanceReplayNamespace` and of the given governance namespaces. |
| `genesis_claims_fail_on_every_reachable_claimed_roots_node` | P8.5 with P7.3. On any claimed-roots trie reachable from genesis by consume and archive steps, those claim digests fail on every active node. |
| `claimGuardianGovernanceReplayRoot_of_genesis_namespace_fails` | P8.5 at choice level. A claim of a genesis governance namespace fails on every node of a claimed-roots trie reachable from genesis by consume and archive steps. |
| `consumeClaimedRootDigestAndChargeClaimFee_rejects_core_namespace` | Both root claims reject every core namespace. |
| `integrator_claim_digest_differs_from_guardianGovernance_claim_digest` | Let consumer ≠ guardianGovernance. If an integrator claim and a guardianGovernance claim have one digest, the two named claim preimages are a keccak collision. |

## Daml to Lean mapping

| Daml | Lean |
|---|---|
| `Replay.daml` `consumeDigestIntoTrieNode` | `consumeDigestIntoTrieNode` |
| `addToBucket`, `childNodeOf` (local to the above) | `addSuffixToNibbleBucket`, `childNodeOf` |
| `createTrieConsumeResult` with `create this with prefix, consumed` | `createTrieConsumeResult`, `createTrieNode` |
| choice body of `ConsumeDigest` / `ConsumeGuardianGovernanceDigest` | `exerciseConsumeDigest`, `exerciseConsumeReplayDigest`, `exerciseConsumeGuardianGovernanceDigest` |
| implicit `Archive` of `ReplayNode` and `GuardianGovernanceReplayNode` | `TrieStep.archive` |
| `checkTrieNodeShapeIsWellFormed`, `checkTrieNodeRecordsDigest` | same names |
| `replayNodeSplitThreshold`, `maximumPrefixNibbles`, `digestNibbleCount` | same names (128, 63, 64) |
| `parseHexTextOrAbort @DigestNibblePrefix` / `@DigestNibbleSuffix` | `parseDigestNibblePrefix`, `parseDigestNibbleSuffix` |
| namespace constants and `checkReplayNamespace*` | same names |
| templates `ReplayNode`, `GuardianGovernanceReplayNode` | structures of the same names; `trieNode` holds `prefix` and `consumed` |
| `State.daml` `consumeGovernanceDigest`, `consumeNttGuardianGovernanceTrieDigest`, `consumeClaimedRootDigest` | same names |
| `VerifyAndConsumeVAA` after `verifyEncoded` | `verifyAndConsumeVaaReplayStep` |
| `consumeClaimedRootDigestAndChargeClaimFee`, `ClaimReplayRoot`, `ClaimGuardianGovernanceReplayRoot` | `consumeClaimedRootDigestAndChargeClaimFee`, `claimReplayRoot`, `claimGuardianGovernanceReplayRoot` |
| `Bytes.daml` `intToHexByte`, `intToBytesN`, `lenPrefixed`, `utf8Bytes`, `keccak256Bytes` | same names |
| `derivedAddressFromText`, `derivedAddress` | same names; `derivedAddressPreimage` is the argument of `keccak256Bytes` |
| `State.daml` `emitterAddressFor`, `emitterAddressTag` | same names |
| `Replay.daml` `claimedRootDigest`, `claimedRootDomainTag` | same names; `claimedRootPreimage` is the argument of `keccak256Bytes` |
| `Setup.daml` `mkInitialClaimedRootsNode` | same name |

Modelling rules:

- Each `assertMsg`, `error` and `abort` is an `Except` failure. The model keeps the check order where the order changes the result. The no-replay theorem gives the exact failure.
- The model writes the Daml field `prefix` as `nodePrefix`, because `prefix` is a Lean keyword.
- A consume step archives the exercised node and creates the result nodes in its list position. `TrieConsumeStep` is this step.
- An archive step removes one active node. It models the implicit `Archive` choice of `ReplayNode` (controllers: consumer and guardianGovernance) and of `GuardianGovernanceReplayNode` (controller: guardianGovernance). The ledger checks the authority, so the model allows an archive of any active node.
- `TrieStep` is a consume step or an archive step. `TrieIsReachableFrom` is a sequence of `TrieStep`s. `RunHasNoArchive` selects the runs without archive.
- Two invariants. `TrieHasAtMostOneCoveringNode` (at most one covering node per 64-nibble digest) holds on every run. `TrieIsPartitioned` (exactly one) holds on runs without archive. An archive makes `TrieIsPartitioned` false for the archived subspace. Consumes into that subspace then fail with "replay node does not cover digest".

## Assumptions

1. Hex text. Lowercase hex text is a `List (Fin 16)`, nibble n is `"0123456789abcdef"[n]`. This map is a bijection on lowercase hex. Under it, `T.isPrefixOf`, `T.drop`, `T.take`, `<>`, `T.length` and `==` are the list operations. The template `ensure` checks every node field, and `consumeDigestIntoTrieNode` checks the digest first. So only well-formed hex reaches the rule.
2. Bytes. `HexBytes` is a `List UInt8`, and each byte is two hex characters.
3. `DA.Set`. A set is a duplicate-free list with the same members. `Set.size` is the list length. The order of `Set.toList` does not change any proved property.
4. UTF-8. `DA.Crypto.Text.toHex` returns the lowercase hex of the UTF-8 bytes of the text. Daml `Text` is its list of code points. The proof shows UTF-8 injectivity from the Lean core library; it is not a hypothesis.
5. `partyToText` is injective. This is a hypothesis of each P8.3 theorem. Daml party identifiers are distinct texts, so the hypothesis is true of the Daml function.
6. keccak256 is an abstract function. Each P8.3 theorem gives "inputs equal, or a keccak collision on the two named preimages". No theorem assumes that keccak is collision-free or injective. Such a hypothesis is false for each function with 32-byte outputs on an infinite preimage family. The earlier corollaries `emitterAddressFor_injective` and `claimedRootDigest_injective` had this hypothesis. This revision removes them (review R-3).
7. The ledger enforces activeness and authorization. The model takes a node that exists as one that passed its `ensure`, so the copied fields (`namespace`, parties) are well formed for the re-create.

## Gaps

- Trie membership. The model treats a trie as the active nodes of one (consumer, namespace, guardianGovernance) scope. Consume steps and the implicit `Archive` are in the model. A direct `create` of a node of the scope is not in the model. Only a consume step creates nodes. The TLA+ model (P9) owns direct creates (`CreateContract` in `tla/CoreLedger.tla`, checked against `NoReplayPerTrie`, P9.1).
- One root per scope. The proofs show that a genesis claim digest and each consumed claim digest fail on every active node of the claimed-roots trie, archives included. They do not show that the root `create` in a claim choice is the only root create. The TLA+ model owns this (`OneRootPerConsumerNamespace`, P9.4).
- Re-genesis. `mkInitialClaimedRootsNode` is "first genesis only". The proofs do not model a second genesis.
- Fee charge. `consumeClaimedRootDigestAndChargeClaimFee` takes the steps after the consume as an abstract `chargeClaimFee`. A charge can only add failures. P11 (agent A) owns the charge.
- Other keccak preimages. The guardian address (`GuardianSet.daml`) and the VAA digest (`VAA.daml`) also use keccak. They write to other tries or to no trie, so domain separation against them is out of scope here.
- Daml `Int` bounds. The model uses unbounded integers. `intToBytesN` takes widths 4 and 8 only, and values below 2^63, so the bound does not change a result.

## Findings

- C-1 (informational, no impact). The predicates "outside the core" and the NTT classes overlap. Witness: `"ntt:" ++ "0" × 64`. Details are in `FINDINGS.md`.
- No defect found in P7 or P8.

## `#print axioms` output

All 36 top theorems print `[propext, Classical.choice, Quot.sound]`.
