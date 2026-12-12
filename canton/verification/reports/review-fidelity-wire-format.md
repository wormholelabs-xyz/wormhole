# Fidelity review: wire format (P3, P4) and the signed-body binding (P1, P5 at choice level)

Reviewer: independent skeptical review, 2026-12-08. Scope: `lean/WireFormat`, `lean/VaaGovernance/VaaGovernance/{WireFormatBinding,SignedBodyTheorems}.lean`, `differential/`, `sdk/vaa/canton_differential_vectors_test.go`. Source baseline: `2fa9782f3` (wormhole-core 0.15.0). Nothing in the worktree was changed. Scratch experiments ran in a copy outside the worktree.

## Verdict

| Property | Verdict | Basis |
|---|---|---|
| P3 `parseVAA` vs Go `Unmarshal`/`Marshal`, digest | CONFIRMED WITH CAVEATS | Equality theorem on every byte string and every text; transliterations checked line by line; differential and mutation runs. Caveats D-1, D-2, D-5. |
| P4 `parseGovernance` vs `payloads.go` | CONFIRMED WITH CAVEATS | Exact accepted language proved, but against a hand-written layout spec; Go is compared only through serializer round trips (one direction). Caveat S-1. |
| P1 / P5 choice-level binding (applied fields are the parse of the quorum-signed body) | CONFIRMED WITH CAVEATS | Binding is real and non-vacuous; it rests on the `VaaGovernance` model of `governanceOutcomeFor`/`verifyVAA` and on abstract secp256k1 (`Secp256k1VerifyImpliesSigned`). Caveats S-3, S-4. |

No invalidating divergence was found.

## Checks run

- `lake build` of `WireFormat` (16 jobs) and `VaaGovernance` (63 jobs): green. All printed theorems depend on a subset of `[propext, Classical.choice, Quot.sound]`.
- Grep of both packages for `sorry`, `axiom`, `native_decide`, `implemented_by`, `extern`, `unsafe`, `partial def`, `opaque`, `admit`, `set_option`: only `set_option linter.deprecated false`. `WireFormat` prints 3 linter warnings (unused `simp` arguments: `GoVaa.lean:140`, `GoVaa.lean:336`, `Governance.lean:278`).
- `lake env lean ModelCheck/LeanVersusGo.lean`: 164 VAA vectors (16 accept, 148 reject), 60 governance vectors (14 accept, 46 reject), 0 mismatches.
- Daml mutation run (copy of `differential/daml` in the session scratch directory, absolute DAR paths):
  - nonce +1 on a valid vector: caught.
  - hash last nibble changed (alone): caught. This also confirms that the Daml `keccak256` builtin matches go-ethereum on the 16 accepted VAAs.
  - accept vector set to expect reject (`length 57 minimal`): caught ("expected reject, Daml accepted").
  - reject vector set to expect accept (`length 56`): caught.
  - signature `v` changed, SetMessageFee fee −1, one guardian key nibble changed: each caught.
  - Added test: a valid vector in uppercase, with one extra `0`, with a `0x` prefix, with a trailing space, and with `0g` appended. Daml rejects each (constructor rule). Not in the committed runner.
- Lean model experiment (scratch file, `lake env lean`): raw `parseVAA` without the `EncodedVaa` constructor rule accepts `valid ‖ "Z"` and returns the same record as for `valid`; `parseEncodedVaaText` rejects it. See D-2.

## Divergence table

| ID | Daml / Go location | Lean location | Finding | Impact | Severity |
|---|---|---|---|---|---|
| D-1 | `DA.Crypto.Text.keccak256` (stdlib 3.7.3 docstring: "KECCAK256 hash of the UTF8 bytes of the Text"; body: `isBytesHex` check, then `BEKecCak256Text`) | `Hex.lean` `keccak256Builtin` (decode hex, hash, encode lowercase) | The model assumes hex decoding. The stdlib docstring says UTF-8 bytes. The differential hash comparison (16 VAAs, up to 255 signatures and 4096-byte payloads) and the hash mutation confirm hex decoding in practice. | None observed. The model rests on an empirical check, not on a specification. | cosmetic |
| D-2 | `VAA.daml` `parseVAA`, `State.daml` `verifyEncoded`, `governanceOutcomeFor` (exported, no constructor check); `State.daml:167,217,244,260` call `checkVaaSubmissionIsWellFormed` first | `DamlVaa.lean` `parseEncodedVaaText`; `WireFormatBinding.lean` `damlWireFormatParsers` bundles the check into `parseVAA` | `parseVAA` alone accepts odd-length text: `sliceFrom` uses `byteLength = T.length / 2` and drops the last code point, which can be any character. Canonicity (P3(b)) needs the caller's check. All four core choices do the check, so the theorems are correct for the ledger entry points. Any other caller of the exported `parseVAA`/`verifyEncoded` with Ledger-API-supplied `EncodedVaa` loses text canonicity (fields and hash stay equal). `wh-canton-tb-compat` `examples/token-bridge/.../TokenBridge.daml:331` calls `parseVAA` directly. | No safety impact in core: fields and digest are unchanged, replay keys on the digest. Defense in depth is missing. | weakens (scope) |
| D-3 | Daml `Int` (signed 64-bit, overflow aborts) | `Hex.lean` uses unbounded `Int` | Argued in the report, not proved: offsets stay below 2^63 for inputs below 2^61 bytes; `bytesToInt` reads at most 8 bytes with the top bit clear. I re-checked the arithmetic in `parseVAA`, `parseGovernance`, `tryBytesToInt` and `intToBytesN 0 24`. | None. | cosmetic |
| D-4 | `DA.Text.length`, `substring`, `toCodePoints` (stdlib: `length = P.length . explode`; `substring s l = implode . take l . drop s . explode`) | `List Char`, `textSubstring` | Faithful: both count Unicode code points; `substring` is `take ∘ drop`, the model covers in-range arguments and `sliceBytes` checks the range first. | None. | (no divergence) |
| D-5 | `Governance.daml` `parseGovernance` accepts any target chain, a zero TransferFees recipient, 0 guardian keys; Go `Serialize` writes chain 0 for GuardianSetUpdate and refuses a zero recipient | `Governance.lean` `coreGovernanceActionOfPacket` | Documented by agent B. Policy is delegated to `State.daml` (`applyGovernance`), which is outside this review. | Depends on `State.daml` checks (P5 reviewer). | weakens (delegated) |
| D-6 | Go `BodyCoreBridgeTransferFees.Serialize` CosmWasm layout (chains 18, 19, 32) | `GovernanceTheorems.lean` `parseGovernance_serializeTransferFees` has hypothesis `transferFeesUsesCosmWasmLayout chainId = false` | The round trip excludes these chains. A Go packet for chain 32 with a small recipient parses with amount and recipient swapped (differential vector confirms). Such a packet names another chain. | `State.daml` chain check must reject it (outside this review). | cosmetic |
| D-7 | Go `Unmarshal` (`structs.go:531-575`), `UnmarshalBody`, `Marshal`, `serializeBody` | `GoVaa.lean` | Faithful. `bytes.Reader.Read` short reads (`n != 65`, `n != 32`) and `binary.Read` short reads both map to `readExactly = none`. A zero-length payload maps to `[]`. `minVAALength = 57` is checked before the version. `Marshal` truncates the count with `uint8(len)`; `WellFormed` excludes more than 255 signatures and `goUnmarshal_some_marshal` shows that `Unmarshal` cannot produce that case. | None. | (no divergence) |
| D-8 | `VAA.daml` strict `let`/`where`, `map parseAt`, `Signature with ..`; `Governance.daml` strict `let moduleId/action/chain`, lambda-delayed `requirePacketByteLength` | `DamlVaa.lean`, `Governance.lean` `do` blocks | Faithful for acceptance: every Daml binding feeds the result, so Daml aborts exactly when one binding aborts; Lean `Option` sequencing aborts in the same cases. `parseSignatures` forces every signature in both. The version guard precedes the slices in both. `[0 .. count-1]` with count 0 is `[]` in both. `highBitSet` is evaluated only for 8-byte inputs in both (`&&` short-circuit). | None. | (no divergence) |

## Statement issues

- S-1 (weakens, P4). Go has no parser for the four core actions. The accepted language is proved equal to `coreGovernanceActionOfPacket`, which the verification agent wrote. Go enters only through four serializer round trips (Go output ⇒ Daml parse). The converse is not stated: no theorem says that every packet Daml accepts is a Go `Serialize` output (modulo the documented chain and zero-recipient cases). The governance reject vectors also take their expected outcome from the same spec (`cantonSourceSpecReject`, `cantonSourceAmountRangeReject`), not from Go. Required: add a completeness theorem per action (`parseGovernance (hex p) = some a → ∃ body, serializeX body = some p`, with chain = 0 for GuardianSetUpdate and a nonzero recipient for TransferFees, and spec layout), or state P4 as "exact layout of `GovernanceStructs.sol`, sound against the Go serializers".
- S-2 (cosmetic, P4). No governance canonicity theorem. The report admits this. The impact is low because replay keys on the VAA digest.
- S-3 (weakens, P1/P5 binding). The binding theorems (`governanceOutcome_accepted_applies_fields_of_quorum_signed_body`, `verifyEncoded_accepted_returns_fields_of_quorum_signed_body`) are not vacuous: `fields` come from `governanceBodyFieldsOf keccak bodyBytes`, a function of the body alone; `applyGovernance` runs on `fields.action` and `fields.timestamp`; the outcome digest and the quorum digest are both `signedDigestOfBody keccak bodyBytes`; the fee withdrawal is built from the same action. They hold for every `keccak` and every `Signed` that satisfies `Secp256k1VerifyImpliesSigned`. Limits:
  - "signed" means "the abstract `verifySecp256k1Signature` accepted". The DER encoding (`derSignature`, `derPublicKey`) and the claim that the Daml `secp256k1WithEcdsaOnly` builtin verifies the 32 digest bytes without a pre-hash are outside the model. The differential vectors use random signature bytes and do not test this. `canton/test` `TestCore.daml` uses the devnet guardian key and is the only evidence.
  - The binding is to the Lean transliteration of `governanceOutcomeFor` and `verifyVAA` in `VaaGovernance/State.lean`. Its fidelity is the subject of `review-fidelity-vaa-governance-replay.md`. The transliteration reorders `parseGovernance` after the emitter checks as Daml does; acceptance is order-independent.
  - The header (`guardianSetIndex`, signatures) is not in the signed body. The theorems correctly bind only the body fields.
- S-4 (cosmetic). `WireFormat.Keccak256` and `CryptoPrimitives.guardianAddressFromPublicKey` are independent abstractions of keccak. Both are universally quantified, so no inconsistency follows. A shared parameter would state that the same hash is used.
- S-5 (cosmetic). `parseEncodedVaaText_hexOfBytes_eq_goUnmarshal` and `parseEncodedVaaText_eq_goUnmarshal_decodeHex` state exactly the intended property on all byte strings and all texts: an `Option` equality with `(goUnmarshal data).map (damlVaaOfGo keccak)`. `damlVaaOfGo` maps every Go field, including `body = serializeBody` and `hash = doubleKeccak(serializeBody)`; canonicity makes `serializeBody` equal to the received body bytes. No hypothesis restricts the input class. `GoVaa.WellFormed` appears only on the round-trip direction and is discharged for every `Unmarshal` result.

## Differential-test issues

- T-1 (weakens). No Daml vector exercises the `EncodedVaa` and `MessagePayload` constructor rules on non-canonical text. All 224 inputs are lowercase hex produced by Go. The scratch test above passed (uppercase, odd length, `0x`, trailing space, `0g` are rejected). Add these vectors to the runner. Add the raw `parseVAA` odd-length case as a documented Lean lemma (D-2).
- T-2 (cosmetic). Accept-path comparison covers every field, including `body` and `hash`; reject vectors fail on any Daml acceptance. The catch pattern sees pure aborts (`testCatchPatternSeesAborts`). Verified by mutation.
- T-3 (cosmetic). The Go generator `sdk/vaa/canton_differential_vectors_test.go` and the whole `canton/verification/` tree are untracked. Losing the worktree loses the generator.
- T-4 (cosmetic). The Daml runner links the prebuilt `core/.daml/dist/wormhole-core-0.15.0.dar`. Nothing checks that the DAR matches the source. Today it does (built 00:21 from clean `2fa9782f3`). The run command must rebuild the DAR first.
- T-5 (cosmetic). Coverage is adequate: 0, 1, 13, 19 and 255 signatures; sequences 2^63 − 1, 2^63, 2^64 − 1; maximum uint32 fields; every truncation of a 1-signature VAA; field-boundary truncations of a 13-signature VAA; count byte above the data; a shifted parse; trailing bytes; amounts 0, 1, 2^63 − 1, 2^63, 2^64, 2^255, 2^256 − 1; key counts 0, 1, 19, 255 with ±1 and ±20 bytes. Missing: truncations of the 255-signature VAA (covered by the proof), and a GuardianSetUpgrade whose count byte disagrees with the data in both directions by one key (±20 bytes covers it).
- T-6 (cosmetic). `LeanVersusGo.lean` reads `newIndex` through a JSON field with `omitempty`; a vector with `newIndex = 0` would report a false mismatch, not hide one.

## Required fixes, most severe first

1. S-1: state P4 honestly or add the completeness direction against the Go serializers.
2. D-2: move `checkHexValueIsWellFormed` into `parseVAA` (or `verifyEncoded`), or document the precondition on the exported functions; add a Lean lemma for raw `parseVAA` on odd-length text.
3. T-1: add non-canonical text vectors to the Daml runner.
4. S-3: record in the P1 report that the signed-digest binding stops at the abstract secp256k1 builtin and DER encoding; link the devnet-key test as the only evidence.
5. D-1: cite the stdlib docstring discrepancy and the hash differential as the evidence for `keccak256Builtin`.
6. T-3, T-4, build warnings: commit the generator with the vectors when the run ends; rebuild the core DAR in the differential command; remove the three unused `simp` arguments.
