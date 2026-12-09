# Canton core formal verification findings

## Wire format differential (agent B)

Vectors: `sdk/vaa/canton_differential_vectors_test.go` (uncommitted) writes `differential/vectors.json` and `differential/daml/daml/Differential/Vectors.daml`. Runner: `differential/daml/daml/Differential/Runner.daml`.

Result: 164 VAA vectors (16 Go-accept, 148 Go-reject) and 63 governance vectors (14 accept, 49 reject). Daml agrees on every vector: no mismatch. Each governance expectation comes from a Go oracle: the oracle reads the fields at the `payloads.go` offsets, serializes them again with the Go `Serialize` methods, and accepts only an exact reproduction with amounts below 2^63. Three accept vectors are documented divergences (review D-5, D-6; "differences by design" below): Daml accepts and the Go oracle refuses.

Non-canonical `EncodedVaa` text (uppercase, odd length, `0x` prefix, trailing space, trailing `Z`, trailing `0g`, a non-hex last character) goes through `ParseAndVerifyVAA`, `SubmitGovernanceVAA` and `VerifyAndConsumeVAA`: each choice rejects each variant with "encodedVAA is not a well-formed EncodedVaa" (21 cases), and accepts the canonical control (3 cases). Raw `parseVAA` on the same 8 texts agrees with Lean `parseVAA_eq_parseEncodedVaaText_evenLengthPrefix` (WF-2). Command: `differential/run_differential.sh`.

Differences by design (not mismatches):

- Trailing bytes after the body: Go `Unmarshal` and Daml `parseVAA` both read them as payload. The VAA hash covers them, so they cannot be added after signing.
- A count byte larger than the signatures present shifts the parse into the body in both parsers (vector `sigs=0 payload=66, count byte 1`). Both return the same shifted fields.
- `parseGovernance` accepts any target chain and a zero TransferFees recipient. `State.daml` checks the chain (`applyGovernance` asserts). Go `BodyCoreBridgeTransferFees.Serialize` refuses a zero recipient; Daml accepts it at the parser. Impact: none found at the parser; the State layer owns recipient policy.
- Amounts of 2^63 or more: the Go serializer encodes any uint256; Daml rejects them (`parseGovernanceAmountWord`). Liveness note only: a guardian-signed fee or transfer of 2^63 or more cannot execute on Canton.
- CosmWasm layout chains (18, 19, 32): Go writes `recipient ‖ amount`; Daml reads `amount ‖ recipient`. Such a packet targets another chain, so `State.daml` rejects it by chain.

## Replay trie and identity encodings (agent C, Lean `ReplayRegistry`)

No defect found in P7 or P8. Every requested property has a checked proof, except the one statement below, which is false as written and has no impact.

### C-1 (informational): "outside the core" is not disjoint from the NTT namespace classes

- Daml location: `Replay.daml` `checkReplayNamespaceIsOutsideTheCore`, `checkReplayNamespaceIsNttManager`, `checkReplayNamespaceIsNttGovernance`; used by `State.daml` `VerifyAndConsumeVAA` and `consumeClaimedRootDigestAndChargeClaimFee`.
- Concrete input: `"ntt:" ++ "0" × 64`. `checkReplayNamespaceIsNttManager` is true and `checkReplayNamespaceIsOutsideTheCore` is true (Lean `nttManagerNamespaceWitness_is_nttManager_and_outside_the_core`). Every NTT namespace is outside the core (`nttGuardianGovernanceTrie_namespaces_are_outside_the_core`).
- Effect: an integrator (consumer ≠ guardianGovernance) can claim and use a `ReplayNode` trie with an `ntt:<64 hex>` or `ntt-governance:<64 hex>` namespace.
- Impact: none found. That trie is a `ReplayNode`, a different template from the `GuardianGovernanceReplayNode` that `VerifyAndConsumeGuardianGovernanceVAA` takes. Its claim digest binds the consumer, and `ClaimReplayRoot` requires consumer ≠ guardianGovernance, so it cannot pre-empt the guardianGovernance claim of the same namespace unless keccak collides (`integrator_claim_digest_differs_from_guardianGovernance_claim_digest`).
- Proved instead: claimedRoots, coreGovernance, NTT manager and NTT governance are pairwise disjoint, and the two core namespaces are not outside the core (`guardianGovernance_namespace_classes_are_pairwise_disjoint`).

## VAA verification, governance, attach and fees (agent A, Lean `VaaGovernance`)

No safety defect found in P1, P2, P5, P6 or P11. Liveness: a `create` of a `CoreState` that genesis, an accepted governance VAA or an accepted attach produces never aborts at the ensure (`reachable_coreState_passes_coreState_ensure`). The redundant post-checks never reject. The findings below are liveness notes. Each has a Lean witness in `lean/VaaGovernance/VaaGovernance/FindingWitnesses.lean`.

### VG-1 (liveness, low): a signature of a guardian with no attached key rejects the whole VAA

- Daml location: `VAA.daml` `verifyVAA` (`forA_ signatures (verifyGuardianSignature ...)`) and `verifyGuardianSignature` ("no public key attached"). `GuardianSet.daml` `guardianSetMembersWithKnownKeys` gives a new guardian no key after a GuardianSetUpgrade.
- Concrete input: a current set of 19 guardians. Position 18 is a new guardian. Nobody has called `AttachGuardianPublicKeys` for it. A VAA carries 19 valid signatures, positions 0 to 18. Positions 0 to 17 are keyed, which is more than `quorum 19 = 13`. `verifyVAA` fails at position 18.
- Lean witness: `verifyVaa_rejects_signature_of_member_without_key`.
- Impact: a valid, guardian-signed VAA is rejected until a party attaches the key or a relayer removes the signature. The digest does not cover the signatures, so removal keeps the VAA valid. If more than `n - quorum n` guardians of the current set have no key (7 of 19), no VAA of that set verifies. This includes governance VAAs, because governance verifies against the current set only. `AttachGuardianPublicKeys` is permissionless, but it needs the public key, which an off-ledger party must recover from a signature. The EVM core recovers the signer on chain and needs no key.
- Recommendation: attach the new keys in the same ceremony as each GuardianSetUpgrade, and document that relayers must remove signatures of unkeyed guardians. Alternative: count only keyed, valid signatures. That changes the "any bad signature rejects" rule, so it needs a design review.

### VG-2 (liveness, informational): pruning can drop a set that has not expired

- Daml location: `State.daml` `pruneStoredGuardianSets`, `GuardianSet.daml` `maxStoredGuardianSets = 4`.
- Count: four GuardianSetUpgrades within 24 hours drop an active set. From one stored set, four upgrades give five sets: the replaced sets 0 to 3 and the current set 4. All five are active, so pruning keeps the four highest and drops set 0. Three upgrades give four sets, and pruning keeps all of them.
- Concrete input (reachable): genesis at set index 0 with one keyed guardian, which passes the `CoreState` ensure. Upgrades to sets 1, 2, 3 and 4 at seconds 0, 1, 2 and 3, each to one new guardian. Each upgrade applies, and each successor passes the ensure. After the third upgrade, set 0 is stored and expires at second 86400. The fourth upgrade removes set 0 at second 3.
- Lean witness: `fourGuardianSetUpgrades_drop_active_genesis_set` (all five states pass the ensure, each step applies, stored keys `[0, 1, 2, 3]` then `[1, 2, 3, 4]`). `fourGuardianSetUpgrades_witness_hypothesis_is_satisfiable` shows that its one crypto hypothesis (the genesis key derives the genesis address) can hold. `governanceOutcome_accepts_verified_applicable_vaa` gives the same successor for each step of `governanceOutcomeFor`.
- Impact: after four GuardianSetUpgrades within 24 hours, a VAA signed by the lowest unexpired set fails in `verifyEncoded` ("unknown guardian set index") before its 24-hour window ends. The EVM core keeps that set valid. The code comment states this design. Four upgrades in one day are not a realistic operation.

### VG-3 (liveness, informational): a SetMessageFee VAA with an older or equal timestamp is rejected permanently

- Daml location: `State.daml` `applyGovernance` (SetMessageFee) and `checkTimestampIsAfterLastMessageFeeChange`.
- Concrete input: the last applied SetMessageFee VAA has timestamp T. A second, valid SetMessageFee VAA has timestamp T (signed in the same second) or T - 1 (delivered out of order). `applyGovernance` rejects it.
- Lean statement: `setMessageFee_accepted_sets_fee_and_raises_timestamp` (an accepted SetMessageFee has a timestamp strictly above the last one).
- Impact: guardians must issue fee changes at least one second apart and submit them in timestamp order. The EVM core applies them in submission order. This is the documented design ("the VAA timestamp orders fee changes").

## Wire format proofs (agent B, Lean `WireFormat`)

No defect found in P3 or P4. Report: `reports/wire-format.md`.

- On byte strings, Daml `parseVAA` (behind the `EncodedVaa` constructor) accepts exactly the inputs that Go `Unmarshal` accepts, with the same fields (Lean `parseEncodedVaaText_hexOfBytes_eq_goUnmarshal`). The accepted input classes are identical.
- The parse is canonical: an accepted text is the hex of Go `Marshal` of the parsed fields (`marshalVaa_goVaaOfDamlVaa_of_parseEncodedVaaText`). Texts that parse to one VAA record are equal.
- `parseGovernance` equals a byte-level layout statement (`parseGovernance_hexOfBytes`). It accepts amounts below 2^63 and rejects 2^63 or more exactly.
- P4 against Go in both directions (`GovernanceCompleteness.lean`): `parseGovernance` accepts a packet with given fields if and only if Go `Serialize` of a body with those fields produces it, with amounts below 2^63 (`parseGovernance_contractUpgrade_iff_go_output`, `parseGovernance_guardianSetUpgrade_iff_go_output`, `parseGovernance_setMessageFee_iff_go_output`, `parseGovernance_transferFees_iff_go_output`). The exceptions are proved: a GuardianSetUpgrade with a nonzero target chain (D-5, `exists_serializeGuardianSetUpdate_iff_chain_zero`), a TransferFees whose recipient word in the Go layout is zero (D-5, `serializeTransferFees_ne_of_zero_goRecipientWord`), and a TransferFees on chain 18, 19 or 32, which is the Go output of the swapped fields (D-6, `serializeTransferFees_swapped_of_parseGovernance`). `State.daml` owns the policy for these packets.

### WF-1 (liveness, informational): Daml accepts only lowercase hex text

- Daml location: `Bytes.daml` `parseLowercaseHexBytes`, `EncodedVaa` and `MessagePayload` constructors.
- Concrete input: the hex of a valid VAA in uppercase, or with a `0x` prefix.
- Impact: Daml rejects it; Go works on raw bytes and has no text form. A relayer must submit lowercase hex. This is the documented encoding, so it is not a defect.

## Ledger model (agent D, TLA+ `tla/CoreLedger.tla`, P9 and P10)

No finding. TLC reports no violation in the ten main configurations (report: `reports/ledger-model.md`, revision 2). Every result assumes NTT bodies use gg authority only through `VerifyAndConsumeGuardianGovernanceVAA` and `ClaimGuardianGovernanceReplayRoot` (NTT trust assumption, report section of that name).

Observation (no defect): the gg pins in `consumeGovernanceDigest` (`State.daml`), `consumeClaimedRootDigest` (`State.daml`) and the CoreState pins of `PublishMessage`, `RegisterEmitter` and the claim body are the only defense against a shadow node or shadow CoreState. Daml authorization alone does not stop it: a free party argument (`submitter`, `payer`) can bring `shadowGg` into the body authority. With the pins removed (mutation configs `tla/mutations/`), TLC finds a second application of one governance VAA, a second gg-co-signed replay root for one (consumer, namespace), and real-path fees charged on a shadow CoreState. Keep these pins; a refactor that drops one reopens the attack. Per-pin runs (report, "Per-pin mutation runs") add: the namespace pins of `consumeGovernanceDigest`, `consumeClaimedRootDigest` and `consumeNttGuardianGovernanceTrieDigest` (argument check and node match) and the claim-side core-namespace rejection are each load-bearing; the `VerifyAndConsumeVAA` node consumer and node namespace pins are load-bearing for integrators; the node gg pins of `VerifyAndConsumeVAA` and `consumeNttGuardianGovernanceTrieDigest`, the `consumer /= gg` checks, the verify-side core-namespace rejection and each single before- or after-charge CoreState pin are redundant with authorization or with a second check (defense in depth; keep them).

### LM-1 (informational, integrator note): `ParseAndVerifyVAA` on an untrusted `CoreState` cid returns a VAA verified by a shadow guardian set

- Daml location: `State.daml` `CoreState.ParseAndVerifyVAA` (read-only, controller `verifier`) and `CoreState.GetGuardianGovernance`.
- Behaviour: `ParseAndVerifyVAA` verifies against the guardian sets of the `CoreState` it is exercised on and returns the `VAA` only. It does not return `guardianGovernance`. An adversary can create a `CoreState` signed by its own party with its own guardian keys (a shadow `CoreState`). On that cid, `ParseAndVerifyVAA` returns a VAA signed by the adversary's keys as verified.
- Rule: a caller that gets the `CoreState` cid from an untrusted source must also exercise `GetGuardianGovernance` on the same cid and compare the result with its configured gg. `canton/README.md` states this rule: lines 230-234 (§4.1, "Consumers authenticate the payload, not the resolution path ... `GetGuardianGovernance` is the read pin") and lines 965-972 (§4.7, "Untrusted for safety": every resolved contract is authenticated by its payload, plus the app-side `guardianGovernance` pin). `test/daml/Test/ExampleIntegrator.daml:65` applies the pin.
- `VerifyAndConsumeVAA` needs no caller pin: its replay node must be co-signed by the consumer and by the `CoreState`'s gg, and the consumer never co-signs a node with a shadow gg. TLC checks this for an honest integrator that takes every cid from the adversary (`tla/Victim.cfg`, invariants `VictimAcceptsOnlyRealVaas` and `VictimAcceptsOnce`). The node consumer pin (`replay node consumer mismatch`) is load-bearing for this result (`tla/mutations/Pin_verifyNodeConsumer__Victim.cfg`).
- Impact: none in core. Integrator guidance only.

### WF-2 (informational, hardening): raw `parseVAA`, `verifyEncoded` and `governanceOutcomeFor` rely on the caller's well-formedness check

- Daml location: `VAA.daml` `parseVAA`; `State.daml` `verifyEncoded`, `governanceOutcomeFor` (exported). `State.daml` `checkVaaSubmissionIsWellFormed` is the first statement of `ParseAndVerifyVAA`, `VerifyAndConsumeVAA`, `VerifyAndConsumeGuardianGovernanceVAA` and `SubmitGovernanceVAA`.
- Behaviour (Lean `RawParseVaa.lean`): on any text, raw `parseVAA` equals the constructor rule then `parseVAA` on the even-length prefix of the text (`parseVAA_eq_parseEncodedVaaText_evenLengthPrefix`). `byteLength` floors, so raw `parseVAA` accepts a canonical VAA text followed by one arbitrary character and returns the canonical record: same fields, same `body`, same `hash` (`parseVAA_some_iff_canonical_text`, `parseVAA_append_character`). It rejects uppercase digits, a `0x` prefix, and any non-hex character in the even-length prefix (`parseVAA_eq_none_of_not_lowercase_hex`).
- Under `checkVaaSubmissionIsWellFormed` the parse is canonical: the record determines the text (`parseVAA_canonical_of_wellFormed`, `parseVAA_injective_of_wellFormed`). The four core choices run the check first, so the ledger entry points accept only canonical text.
- Concrete input: the hex of a valid VAA followed by `"Z"`. Raw `parseVAA` returns the record of the valid VAA. Each core choice rejects it (differential run, step 4).
- Impact: none in core. Fields and digest equal those of the canonical prefix, and replay keys on the digest. A caller that passes a Ledger API `EncodedVaa` to the exported functions without the check gets two texts for one record. Outside test code, the only direct caller found is the outdated prototype `wh-canton-tb-compat` (`canton/examples/token-bridge/daml/Wormhole/Example/TokenBridge.daml:331`), built against an older core API (wormhole-core 0.2.0, `parseVAA : Bytes -> VAA`), not 0.15.0. NTT test scripts call `parseVAA` on values built by the constructor.
- Recommendation: move `checkHexValueIsWellFormed` into `parseVAA` (or into `verifyEncoded` and `governanceOutcomeFor`), so that the exported functions enforce canonical text themselves.
