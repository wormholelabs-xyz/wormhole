# Lean package VaaGovernance: P1, P2, P5, P6, P11

Source: `canton/core` at `2fa9782f3` (wormhole-core 0.15.0). Package: `canton/verification/lean/VaaGovernance`. The package requires the local sibling package `canton/verification/lean/WireFormat` by path. It has no other dependency.

## Result

- All properties P1, P2, P5, P6 and P11 have a checked proof.
- P1 and P5 (a) hold at choice level with the Daml parsers. A quorum of the current set signed `keccak256(keccak256(body))`. The emitter chain, emitter address, timestamp and governance action that `governanceOutcomeFor` checks and applies are the Daml parse of that same body.
- P5 (b) is a liveness result. Genesis, an accepted governance VAA and an accepted attach each produce a `CoreState`. Its `create` never aborts at the ensure. The package proves the widths of the parsed fields and does not assume them. It also proves the genesis base case.
- The build has no `sorry`, no `axiom` declaration and no `native_decide`.
- Each top theorem depends only on `propext`, `Classical.choice` and `Quot.sound`, or on a subset of them.
- The proofs found no safety defect. Three liveness notes (VG-1, VG-2, VG-3) are in `canton/verification/FINDINGS.md`.

## Build

```
export PATH=/Users/smurf/WormholeLabs/CoreTeam/CantonIntegration/.claude/toolchains/lean-4.36.0-darwin_aarch64/bin:$PATH
cd canton/verification/lean/VaaGovernance
lake build
```

Result: `Build completed successfully (63 jobs).` The jobs include the `WireFormat` modules. The `VaaGovernance` modules show 0 warnings and 0 errors. The log has 3 warnings: unused `simp` arguments in `WireFormat` (`GoVaa.lean`, `Governance.lean`). The `#print axioms` lines at the end of each theorem file print the axioms of each top theorem.

## Theorems

### P1: `verifyVAA`

| Theorem | Statement |
|---|---|
| `verifyVaa_accepted_implies_quorum_of_distinct_signers` | If the set is well formed and `verifyVAA` accepts, the set is active at `now`. A list of signers exists with at least `quorum (numGuardians set)` entries. Positions strictly ascend and are in range. Public keys are pairwise distinct. Each key is the member's key, derives the member's address and holds `Signed key vaa.hash`. |
| `verifyVaa_accepts_ascending_quorum_of_valid_keyed_signatures` | Completeness: a non-empty active set, a quorum count, ascending indices, and a valid keyed signature at each index give acceptance. |
| `verifyEncoded_accepted_implies_quorum_of_named_stored_set` | The same quorum result for `verifyEncoded` with any parsers, against the stored set that the VAA names. |
| `verifyVAA_ok_iff`, `verifyGuardianSignature_ok_iff`, `checkIsStrictlyAscending_iff_pairwise` | Exact characterisations of each check. |

Distinct keys follow from distinct addresses in a well-formed set. They need no collision resistance.

### P1 and P5 (a) at choice level: the signed body (Daml parsers)

`damlWireFormatParsers keccak` (`WireFormatBinding.lean`) is the concrete instance of `WireFormatParsers`. Its `parseVAA` is `WireFormat.parseEncodedVaaText`: the `EncodedVaa` constructor rule (`checkVaaSubmissionIsWellFormed`, which every VAA choice runs first), then the transliterated Daml `parseVAA`. Its `parseGovernance` is the transliterated Daml `parseGovernance`. Package `WireFormat` proves that these equal Go `sdk/vaa` (P3, P4).

| Theorem | Statement |
|---|---|
| `damlParseVAA_ok_binds_fields_to_signed_body` | A VAA that the Daml parser accepts has a body of bytes `b`. `bodyHexText` is `hex(b)`. `hash` is `signedDigestOfBody keccak b` = `hex(keccak(keccak(b)))`. Every body field (timestamp, nonce, emitter chain and address, sequence, consistency level, payload) is `vaaBodyFieldsOf b`, the Daml parse of `b`. |
| `governanceOutcome_accepted_applies_fields_of_quorum_signed_body` | If `governanceOutcomeFor` accepts the encoded bytes on a live state: a body `b` exists. `outcome.vaaDigest = signedDigestOfBody keccak b`. A quorum of distinct members of the active current set `Signed` that digest. The key of each signer derives its address. `governanceBodyFieldsOf keccak b` gives the emitter chain, emitter address, timestamp and action. The emitter is the governance emitter. `applyGovernance` applies exactly that timestamp and action. `governanceOutcomeFor` builds the outcome (successor and fee withdrawal) from them. |
| `governanceOutcomes_with_equal_digest_apply_equal_fields_or_keccak_collision` | Two accepted governance VAAs (any states, times and signature sets) with one digest: their bodies and applied fields are equal, or `KeccakCollisionInDoubleHash keccak b₁ b₂` holds. |
| `governanceOutcomes_with_equal_digest_are_equal_or_keccak_collision` | On one state and one time, two accepted governance VAAs with one digest give equal outcomes, or keccak collides. Thus a different action under the same signatures needs a keccak collision. |
| `verifyEncoded_accepted_returns_fields_of_quorum_signed_body` | P1 at choice level: an accepted `verifyEncoded` returns a VAA whose `hash` is the signed digest of a body `b`. `bodyHexText` and every body field come from `b`. A quorum of the stored, active set that the VAA names signed that digest. |
| `verifyEncoded_with_equal_hash_have_equal_body_fields_or_keccak_collision` | Two VAAs that `verifyEncoded` accepts with one `hash` have equal body text and body fields, or keccak collides. |
| `signedDigestOfBody_eq_implies_equal_bodies_or_keccak_collision` | Equal signed digests: equal bodies, or `KeccakCollisionInDoubleHash`. |

"Quorum signed" in these theorems means that the abstract `verifySecp256k1Signature` accepted for each signer. It rests on the hypothesis `Secp256k1VerifyImpliesSigned`. The DER encoding (`VAA.daml` `derSignature`, `derPublicKey`) is not modelled. The evidence that the builtin `secp256k1WithEcdsaOnly` verifies the raw 32-byte digest without a pre-hash is `testParseAndVerifyVAA` in `canton/test/daml/Test/TestCore.daml`: `govSetFeeVAA` is signed with the devnet guardian key by Go `AddSignature` (`crypto.Sign` over `SigningDigest`, `node/pkg/cantonclient/vectorgen_test.go`), and `ParseAndVerifyVAA` accepts it. LocalNet runs verify guardian-signed VAAs the same way. The binding is to `parseEncodedVaaText`, which includes `checkVaaSubmissionIsWellFormed`; `WireFormat` `RawParseVaa.lean` states raw `parseVAA` without it (FINDINGS WF-2).

`KeccakCollisionInDoubleHash keccak b₁ b₂` names the colliding inputs. Case 1: `b₁ ≠ b₂` and `keccak b₁ = keccak b₂`. Case 2: `keccak b₁ ≠ keccak b₂` and `keccak (keccak b₁) = keccak (keccak b₂)`. No theorem assumes that keccak is injective.

### P2: `quorum`

| Theorem | Statement |
|---|---|
| `quorum_le_guardianCount` | `1 ≤ n → quorum n ≤ n` |
| `quorum_exceeds_two_thirds` | `0 ≤ n → 3 * quorum n > 2 * n` |
| `quorum_overlap_exceeds_one_third` | `0 ≤ n → 3 * (2 * quorum n - n) > n` |
| `two_quorums_share_more_than_one_third` | Two duplicate-free position lists in `[0, n)`, each of length at least `quorum n`, share more than `n / 3` positions. |
| `quorum_computation_fits_int64` | `n ≤ 255 → n * 2 < 2^63`: the Daml `Int` arithmetic cannot overflow. |

### P5 (a): governance state machine, any parsers

These theorems hold for every `WireFormatParsers`. The choice-level binding of the applied fields to the signed body is in the section above.

| Theorem | Statement |
|---|---|
| `governanceOutcome_accepted_implies_verified_by_current_set_and_governance_emitter` | An accepted outcome has `vaa.guardianSetIndex = before.guardianSetIndex`, verifies against the stored current set, comes from the governance chain and contract, and records `vaa.hash`. |
| `governanceOutcome_accepted_implies_quorum_of_current_set` | With P1: a quorum of distinct verified signers of the active current set signed `vaa.hash`. |
| `guardianSetUpgrade_accepted_installs_next_set` | The index rises by exactly 1. The new current set has no expiry and exactly the VAA addresses in order. The replaced set stays stored with expiry `now + 86400 * 10^6` µs. Every other stored set is a set of `before`, unchanged. |
| `governance_other_than_upgrade_keeps_index_and_only_prunes` | Other actions keep the index, and the stored sets become `pruneStoredGuardianSets now before.guardianSets`. |
| `governance_keeps_genesis_fields` | guardianGovernance, chainId, governanceChainId, governanceContract, feeInstrument, feeRecipient and genesisGuardianSetIndex never change. |
| `setMessageFee_accepted_sets_fee_and_raises_timestamp` | SetMessageFee sets the fee and records the VAA timestamp. The timestamp is strictly above the previous one. |
| `governance_other_than_setMessageFee_keeps_fee` | Other actions keep the fee and the fee timestamp. |
| `pruneStoredGuardianSets_keeps_current_and_only_unchanged_active_sets` | Pruning keeps the current set, keeps at most 4 sets, keeps only sets active at `now`, and adds or changes no set. |

### P5 (b): liveness of the successor `create`

Daml checks the ensure at `create`. A violation aborts the transaction, so the results below are liveness results: an accepted VAA never aborts at the successor `create`.

| Theorem | Statement |
|---|---|
| `damlWireFormatParsers_respect_widths` | The Daml parsers give a timestamp in `[0, 2^32 − 1]`, a GuardianSetUpgrade index in `[0, 2^32 − 1]`, a SetMessageFee fee ≥ 0 and a TransferFees amount ≥ 0. Proved from the `WireFormat` definitions: `bytesToInt` of a 4-byte slice is below `256^4` (`bytesToInt_sliceBytes_bound`), and `parseGovernanceAmountWord` returns only non-negative values (`parseGovernanceAmountWord_nonNegative`). |
| `acceptedGovernanceVaa_never_aborts_at_successor_create` | With the Daml parsers: if `before` passes the ensure and `governanceOutcomeFor` accepts, the successor passes the ensure. No width hypothesis. |
| `mkInitialCoreState_passes_coreState_ensure` | Base case. Under `GenesisPreconditions`, `mkInitialCoreState` (`Setup.daml`) passes the ensure. Preconditions: (1) the genesis addresses pass `checkGuardianAddressesAreWellFormed`. (2) Every key is well formed and derives its address. (3) The index fits uint32. (4) The governance contract is well formed. (5) feeRecipient ≠ guardianGovernance. (6) The instrument admin is neither guardianGovernance nor feeRecipient. |
| `reachable_coreState_passes_coreState_ensure` | Every `CoreState` built from genesis by accepted governance VAAs (Daml parsers) and accepted attaches passes the ensure. |
| `governanceOutcome_preserves_coreState_ensure_of_parser_widths` | The step for any parsers that satisfy `WireFormatParsersRespectWidths`. |
| `governanceOutcome_accepts_verified_applicable_vaa` | The three post-checks (`checkGovernanceKeepsGenesisFields`, `checkOnlySetMessageFeeChangesTheMessageFee`, `checkGovernanceBoundsGuardianSets`) never reject. `governanceOutcomeFor` accepts a VAA that parses, names the current set, passes `verifyVAA`, comes from the governance emitter and applies. |
| `applyGovernance_guardianSetUpgrade_succeeds_iff` | On a live state, a GuardianSetUpgrade applies exactly when its chain is 75 or 0, its index is current + 1, and its addresses pass `checkGuardianAddressesAreWellFormed`. |

The examined ensure cases:

- `checkGenesisStateHasEveryGuardianKey`: an upgrade moves the index above genesis. Other actions keep the index and only remove sets.
- uint32 index: a set at index `2^32 - 1` cannot upgrade, because a 4-byte index cannot hold `2^32`. All runtimes share this limit.
- A new set that reuses addresses of an old set: it takes their keys. Each key derives its address, so the member check passes.
- `now + 86400 s`: the ensure does not compare expiries.
- `Map.alter` on a missing current set: the ensure excludes it.

### P6: attach

| Theorem | Statement |
|---|---|
| `attach_changes_only_target_set_keys` | Fields other than `guardianSets` are equal. Sets other than the target are equal. The target set keeps its addresses and expiry. Its attached-key count rises by exactly the number of submitted keys. Each present key derives its member's address. Each key present before stays at its position. |
| `attach_preserves_coreState_ensure` | The successor passes the ensure at `create`. |
| `coreStateWithAttachedGuardianPublicKeys_accepts_successful_set_attach` | `checkAttachChangesOnlyTargetSetKeys` never rejects a successful set attach. |
| `attachGuardianPublicKeysToSet_accepts_keys_of_distinct_unkeyed_members` | Completeness. Let the set members be well formed. Then `attachGuardianPublicKeysToSet` accepts every non-empty list of well-formed keys with two properties. The derived addresses are pairwise distinct. Each is the address of a member with no key. Distinct derived addresses make the list duplicate-free. The proof derives the bound `keys ≤ members`. It does not assume it. |

Distinct keys alone are not enough. Two distinct keys that derive one address map to one position. The function rejects them at the count check. The completeness theorem therefore requires distinct derived addresses.

### P11: `chargeFee`

| Theorem | Statement |
|---|---|
| `chargeFee_nonpositive_fee_succeeds_iff_no_allocation` | Fee ≤ 0: the charge succeeds exactly when no allocation is attached. |
| `chargeFee_nonpositive_fee_consumes_no_allocation` | Fee ≤ 0: the effect is `noAllocationConsumed`. |
| `chargeFee_positive_fee_accepted_implies_checked_allocation` | Fee > 0: an allocation is attached. Receiver = feeRecipient, instrument = configured, amount ≥ fee (in 10^-10 units), sender = executor = payer, the admin signed. The `{executor, sender, receiver}` set of the allocation view is exactly {payer, feeRecipient} and excludes guardianGovernance. Payer, feeRecipient and admin are not guardianGovernance. The admin is not feeRecipient. |
| `chargeFee_positive_fee_grants_controller_authority_of_payer_and_feeRecipient_only` | Under `SpliceExecuteTransferControllersAreExecutorSenderReceiver`: the controllers of the exercised `Allocation_ExecuteTransfer`, whose authority the registry body receives, are exactly payer and feeRecipient. guardianGovernance is not one of them. |
| `chargeFee_positive_fee_accepts_well_formed_allocation` | Completeness: such an allocation with such parties is charged. |

This version removes the earlier fact `executedInScopeOfPayerAndFeeRecipient`. It restated the `FeeChargeAuthorityScope` signatories and controller, which `Fees.lean` writes as a literal.

## Daml to Lean mapping

| Daml | Lean (`VaaGovernance/…`) |
|---|---|
| `DA.Assert.assertMsg`, `forA_`, `forA`, `optionalToEither` | `DamlPrelude.lean` `assertMsg`, `forEachOrFail`, `mapOrFail`, `optionalToEither` |
| `Set.size (Set.fromList xs)` | `distinctElementCount` |
| `DA.List.elemIndex`, `DA.List.Total.(!!)`, `DA.List.dedupSort` | `elemIndex`, `listElementAt`, `dedupSort` |
| `DA.Map Int v`: `lookup`, `insert`, `delete`, `fromList`, `filter`, `alter`, `keys`, `values`, `size` | `OrderedMap` (list with strictly ascending keys) |
| Ord on `Optional Int` | `optionalIsGreaterThan` |
| `Bytes.daml` types, `checkHexValueIsWellFormed` | `Types.lean` |
| `GuardianSet.daml`: constants, `checkGuardianSetIndexFitsUint32`, `checkGuardianAddressesAreWellFormed`, `GuardianSetMember`, `GuardianSet`, `guardianAddressesOf`, `numGuardians`, `attachedPublicKeyCount`, `checkGuardianSetMembersAreWellFormed`, `guardianSetMembersWithKnownKeys`, `attachGuardianPublicKeysToSet`, `quorum`, `guardianSetMemberAt`, `isActiveAt`, `truncateToWholeSecond` | `GuardianSet.lean`, same names. Loop bodies: `checkGuardianAddressIsUsable`, `checkMemberPublicKeyDerivesAddress`. Map lookup of `guardianSetMembersWithKnownKeys`: `lookupLastEntryForAddress`. The `attachAt` step: `attachKeyAtPosition` (`AttachCompleteness.lean`). |
| `guardianAddressFromPublicKey` | `CryptoPrimitives.guardianAddressFromPublicKey` (abstract) |
| `verifySecp256k1Signature (derSignature r s) digest (derPublicKey key)` | `CryptoPrimitives.verifySecp256k1Signature` (abstract) |
| `keccak256` | `WireFormat.Keccak256` (abstract, 32-byte output) |
| `VAA.daml`: `Signature`, `VAA`, `checkIsStrictlyAscending`, `verifyGuardianSignature`, `verifyVAA` | `Vaa.lean` |
| `checkVaaSubmissionIsWellFormed` then `parseVAA`; `parseGovernance` | `damlWireFormatParsers` = `WireFormat.parseEncodedVaaText` and `WireFormat.parseGovernance`, converted by `vaaOfWire` and `governanceActionOfWire` (`WireFormatBinding.lean`). The body part of `parseVAA`: `WireFormat.parseVaaBodyFields`. |
| `Governance.daml` `GovernanceAction` | `State.lean` `GovernanceAction` |
| `State.daml`: `CoreState` fields and ensure, `checkGuardianSetsAreConsistent`, `checkGenesisStateHasEveryGuardianKey`, `checkTimestampFitsUint32`, `checkTimestampIsAfterLastMessageFeeChange`, `applyGovernance`, `pruneStoredGuardianSets`, `currentGuardianSetOf`, `checkGovernanceKeepsGenesisFields`, `checkOnlySetMessageFeeChangesTheMessageFee`, `checkGovernanceBoundsGuardianSets`, `FeeWithdrawalAuthorization`, `GovernanceOutcome`, `governanceOutcomeFor`, `verifyEncoded`, `checkAttachChangesOnlyTargetSetKeys`, `coreStateWithAttachedGuardianPublicKeys` | `State.lean`, same names. Ensure: `coreStateEnsure`. `expireCurrent` and `addRelTime now (seconds 86400)`: `expireCurrent`, `expiryOfReplacedGuardianSet`. |
| `Setup.daml`: `cantonChainId`, `GenesisGuardian`, `GenesisGuardianSet`, `guardianSetMemberOfGenesisGuardian`, `mkInitialCoreState` | `Genesis.lean`, same names. |
| `Fees.daml`: `FeeChargeParties`, `checkFeeRegistryGetsNoPrivilegedAuthority`, `chargeFee`, `FeeChargeAuthorityScope` ensure and `ExecuteFeeAllocation`, `checkFeeAllocationControllersAreExactly` | `Fees.lean`. The fetched allocation view: `FetchedAllocation`. |

## Assumptions

- `Secp256k1VerifyImpliesSigned`: a true result of the abstract verify function implies `Signed key digest`. This is the ECDSA unforgeability hypothesis. It is a theorem hypothesis, not an axiom.
- `guardianAddressFromPublicKey` is an abstract total function. P1 needs no collision resistance.
- `keccak256` is an abstract function with 32-byte output. No theorem assumes that it has no collisions. The binding theorems end in "equal bodies, or a named keccak collision".
- `damlWireFormatParsers` models `checkVaaSubmissionIsWellFormed` followed by `parseVAA`. Each VAA choice (`ParseAndVerifyVAA`, `VerifyAndConsumeVAA`, `VerifyAndConsumeGuardianGovernanceVAA`, `SubmitGovernanceVAA`) runs that check first (`State.daml`). The binding theorems for `governanceOutcomeFor` and `verifyEncoded` are therefore statements about these choices.
- `WireFormat` models Daml `Text` as `List Char`. `VaaGovernance` models it as `String`. The conversion is `String.ofList`, which is injective (`String.ofList_inj`).
- `SpliceExecuteTransferControllersAreExecutorSenderReceiver` (P11 authority theorem only): the controller of `Allocation_ExecuteTransfer` is `allocationControllers (view this)` = `[settlement.executor, transferLeg.sender, transferLeg.receiver]`, the fields that `FetchedAllocation` carries. Source: the vendored DAR `canton/dars/splice-api-token-allocation-v1-1.0.0.dar` (Splice 0.6.12 bundle, see `canton/dars/README.md`). The file is `Splice/Api/Token/AllocationV1.daml` inside the DAR. Lines 100-102 define `allocationControllers`. Lines 113-120 define `choice Allocation_ExecuteTransfer … controller allocationControllers (view this)`.
- `CoreStateIsLive` adds one representation fact to the ensure: the `DA.Map` keys ascend strictly. `DA.Map` always has this property.
- Time is `Int` microseconds since the epoch. `truncateToWholeSecond` uses the truncated remainder `Int.tmod`. It applies the Daml correction for negative values. `truncateToWholeSecond_eq_floor` proves it equals the floor to the second.
- Daml `Int` overflow: `n * 2` in `quorum` fits for `n ≤ 255`. `guardianSetIndex + 1` fits because the ensure bounds the index by `2^32 - 1`.
- The fetched allocation of `ExecuteFeeAllocation` is the contract that `chargeFee` fetched. A contract is immutable, so the view is the same.
- Decimal amounts are in 10^-10 units, the scale of Daml `Decimal`. The comparison `amount >= feeToDecimal fee` is then an integer comparison.

## Gaps

- `addRelTime` aborts after year 9999. The model uses unbounded `Int` addition.
- The DER encoding (`derInteger`, `derSignature`, `derPublicKey`) is inside the abstract verify function. The proofs make no claim that the encoding is correct. A wrong encoding can only reject valid signatures. It cannot cause a false acceptance under the hypothesis.
- The `Update` parts are not modelled: `getTime`, `fetch`, `create`, `exercise`, `consumeGovernanceDigest`, and the `FeeWithdrawalAuthorization` ensure at `create`. The TLA+ model covers authorization and replay. `CoreStateIsReachable` covers the pure transitions only. It does not include the implicit `Archive` of `CoreState` or a direct `create` by its signatories.
- Choice-level checks of `AttachGuardianPublicKeys` (at most 255 keys, well-formed hex) are outside the modelled function. The completeness theorem takes well-formed keys as a hypothesis.
- `Fees.lean` writes the `FeeChargeAuthorityScope` signatories and controller in `FeeChargeEffect` as literals. No theorem claims them.
- The Splice controller assumption comes from the DAR source. No machine check covers it.
- The re-genesis helpers (`tryGuardianSetsForRegenesis` and related functions) are not modelled.

## Findings

See `canton/verification/FINDINGS.md`, section "VAA verification, governance, attach and fees":

- VG-1: a signature of a guardian with no attached key rejects the whole VAA. Lean witness: `verifyVaa_rejects_signature_of_member_without_key`.
- VG-2: four GuardianSetUpgrades within 24 hours drop a set that has not expired. Lean witness on reachable states: `fourGuardianSetUpgrades_drop_active_genesis_set`. It starts at a genesis that passes the ensure, and each of the five states passes the ensure.
- VG-3: the bridge permanently rejects a SetMessageFee VAA with an older or equal timestamp. This is the documented design.

## Review response

Review: `reports/review-fidelity-vaa-governance-replay.md`.

| Item | Resolution |
|---|---|
| R-1 | Fixed. `damlWireFormatParsers` instantiates the parsers with the `WireFormat` transliterations. The choice-level theorems bind the signed digest to the body and the applied fields to the parse of that body. |
| R-2 | Fixed. `damlWireFormatParsers_respect_widths`. `acceptedGovernanceVaa_never_aborts_at_successor_create` has no width hypothesis. |
| R-5 | Fixed. This version removes the by-construction fact. The Splice controller assumption is a named hypothesis with its source location. |
| R-6 | Fixed. The count is four. The witness runs on reachable states. |
| R-7 | Fixed. The report states P5 (b) as liveness. The package proves the genesis base case and the reachability induction. |
| P6 gap | Closed. `attachGuardianPublicKeysToSet_accepts_keys_of_distinct_unkeyed_members`. |

## Files

- `VaaGovernance.lean`: root module.
- Model: `DamlPrelude.lean`, `Types.lean`, `GuardianSet.lean`, `Vaa.lean`, `State.lean`, `Fees.lean`, `Genesis.lean`.
- Binding to package `WireFormat`: `WireFormatBinding.lean`.
- Lemmas: `PreludeLemmas.lean`, `GuardianSetLemmas.lean`, `StateLemmas.lean`, `GovernanceLemmas.lean`.
- Theorems:
  - `QuorumTheorems.lean`: P2.
  - `VerifyVaaTheorems.lean`: P1.
  - `GovernanceInvariant.lean`: P5 (b) step.
  - `GovernanceTheorems.lean`: P5 (a), liveness.
  - `SignedBodyTheorems.lean`: P1 and P5 at choice level, widths, P5 (b) with the Daml parsers.
  - `Reachability.lean`: P5 (b) over histories.
  - `AttachTheorems.lean`, `AttachCompleteness.lean`: P6.
  - `FeeTheorems.lean`: P11.
  - `FindingWitnesses.lean`: VG-1, VG-2.
