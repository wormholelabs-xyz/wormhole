# Wire format verification: P3 (`parseVAA`) and P4 (`parseGovernance`)

Scope: `canton/core` wormhole-core 0.15.0 at `2fa9782f3`. Lean 4.36.0 core only. Go `sdk/vaa` in the same worktree.

## Result

- P3 holds. On every byte string, Daml `parseVAA` behind the `EncodedVaa` constructor accepts exactly the inputs that Go `Unmarshal` accepts. The fields are equal. The parse is canonical. The digest is `keccak256(keccak256(body))`, and the body is every byte after the signatures.
- P4 holds in both directions against the Go serializers. For each of the four core actions, `parseGovernance` accepts a packet and returns given fields if and only if Go `Serialize` (`sdk/vaa/payloads.go`) of a body with those fields produces the packet and every amount is below 2^63. The Go field encodings are: chain `uint16`, `uint256` fee and amount as a 32-byte big-endian word, 20-byte keys, a count byte. Daml accepts three more packet classes, each proved: a GuardianSetUpgrade with a nonzero target chain, a TransferFees whose Go recipient word is zero, and a TransferFees on chain 18, 19 or 32 (the Go output with amount and recipient swapped). `State.daml` owns the policy for them.
- Raw `parseVAA` (no constructor rule) on any text equals the ledger parse of the text's even-length prefix. It accepts a canonical text plus one arbitrary character, with the same record and `hash`. Under `checkVaaSubmissionIsWellFormed`, which the four core VAA choices run first, the parse is canonical (WF-2).
- Differential tests: Daml agrees with Go on 227 of 227 vectors. The Lean model agrees with Go on the same 227 vectors. Every governance expectation comes from a Go oracle (Go `Serialize` must reproduce the packet). Non-canonical `EncodedVaa` text is rejected by each core VAA choice (24 cases), and raw `parseVAA` matches the Lean lemma on it (8 cases).
- No defect found. One liveness note (WF-1) and one hardening note (WF-2) are in `FINDINGS.md`.
- Every top theorem depends only on `propext`, `Classical.choice` and `Quot.sound`. The package has no `sorry`, no `axiom` and no `native_decide`.

## Theorems and properties

Files are under `lean/WireFormat/WireFormat/`.

| Theorem | File | Property |
|---|---|---|
| `parseEncodedVaaText_hexOfBytes_eq_goUnmarshal` | `VaaTheorems.lean` | P3(c). For all bytes `data`: Daml parse of `hex(data)` = `(goUnmarshal data).map damlVaaOfGo`. Daml fails exactly when Go fails, and the fields agree. |
| `parseEncodedVaaText_eq_goUnmarshal_decodeHex` | `VaaTheorems.lean` | P3(c) on any text. Daml accepts only lowercase hex of even length. Then it agrees with Go on the decoded bytes. |
| `parseVAA_marshalVaa`, `parseEncodedVaaText_marshalVaa` | `DamlVaa.lean`, `VaaTheorems.lean` | P3(a) round trip. A well-formed Go VAA (`GoVaa.WellFormed`) marshals, then parses to its own fields. `body` is the marshalled body. `hash` is `keccak(keccak(body))`. |
| `goUnmarshal_marshalVaa` | `VaaTheorems.lean` | Go `Unmarshal` inverts `Marshal` on well-formed VAAs. |
| `goUnmarshal_some_marshal` | `GoVaa.lean` | Go canonicity: an accepted byte string is the `Marshal` of the result, and the result is well formed. |
| `marshalVaa_goVaaOfDamlVaa_of_parseEncodedVaaText` | `VaaTheorems.lean` | P3(b) canonicity: if Daml parses `text` to `vaa`, then `hex(Marshal(goVaaOfDamlVaa vaa)) = text`. |
| `parseEncodedVaaText_injective` | `VaaTheorems.lean` | P3(b): two texts that parse to the same VAA record are equal. |
| `parseEncodedVaaText_hash_is_double_keccak_of_body` | `VaaTheorems.lean` | P3 digest: `hash = keccak(keccak(body))`. `text = header ++ body`, where the header is exactly `6 + 66 * signatureCount` bytes. |
| `sliceBytes_hexOfBytes`, `sliceFrom_hexOfBytes`, `bytesToInt_hexOfBytes`, `hexOfBytes_decodeHex`, `byteLength_hexOfBytes`, `parseExactByteWidthHex_hexOfBytes`, `highBitSet_hexOfBytes`, `keccak256Bytes_hexOfBytes` | `Hex.lean` | Hex gap. On lowercase hex text, each Daml helper equals a byte-list operation. Slice is `take ∘ drop`. Slice fails exactly past the end. `bytesToInt` is the big-endian value. It fails exactly past 8 bytes or at 2^63. `byteLength` is the length. Width checks are length checks. Valid hex text is the encoding of its decoding. |
| `parseGovernance_hexOfBytes` | `Governance.lean` | P4: `parseGovernance` equals `coreGovernanceActionOfPacket` on every hex payload. |
| `parseGovernance_some_shape`, `parseGovernance_some_shape_of_wellFormed` | `GovernanceTheorems.lean` | P4: success gives the module `CoreModule`, an action byte of 1, 2, 3 or 4, and length 67, `40 + 20k`, 67 or 99. Fee and amount lie in `[0, 2^63)`. |
| `parseGovernanceAmountWord_hexOfBytes` | `Governance.lean` | P4: a 32-byte word parses exactly when its value is below 2^63, and the result is that value. |
| `parseGovernanceAmountWord_accepts_two_pow_63_minus_one`, `parseGovernanceAmountWord_rejects_two_pow_63` | `GovernanceTheorems.lean` | P4 boundary: 2^63 − 1 parses, 2^63 aborts. |
| `parseGovernance_serializeContractUpgrade` | `GovernanceTheorems.lean` | P4 round trip of Go `BodyContractUpgrade.Serialize`. |
| `parseGovernance_serializeGuardianSetUpdate` | `GovernanceTheorems.lean` | P4 round trip of Go `BodyGuardianSetUpdate.Serialize` (chain 0, at most 255 keys of 20 bytes). |
| `parseGovernance_serializeSetMessageFee` | `GovernanceTheorems.lean` | P4: Go `BodyCoreBridgeSetMessageFee.Serialize` output parses to the fee if the fee is below 2^63, and aborts otherwise. |
| `parseGovernance_serializeTransferFees` | `GovernanceTheorems.lean` | P4: the same for Go `BodyCoreBridgeTransferFees.Serialize` in the spec layout (chains other than 18, 19, 32). |
| `serializeContractUpgrade_of_parseGovernance`, `serializeGuardianSetUpdateForChain_of_parseGovernance`, `serializeSetMessageFee_of_parseGovernance`, `serializeTransferFees_of_parseGovernance` | `GovernanceCompleteness.lean` | P4 converse: an accepted packet is Go `Serialize` of the Go body built from the parsed fields (`goBodyOf…`). The fields fit the Go widths, and the hex fields are the hex of their bytes. GuardianSetUpgrade carries the parsed target chain; TransferFees needs a nonzero recipient and a spec-layout chain. |
| `parseGovernance_contractUpgrade_iff_go_output`, `parseGovernance_guardianSetUpgrade_iff_go_output`, `parseGovernance_setMessageFee_iff_go_output`, `parseGovernance_transferFees_iff_go_output` | `GovernanceCompleteness.lean` | P4 exact: `parseGovernance (hex p) = some (fields)` iff a Go body with these fields serializes to `p` and its amounts are below 2^63. GuardianSetUpgrade at target chain 0; TransferFees on a spec-layout chain with a nonzero recipient. |
| `exists_serializeGuardianSetUpdate_iff_chain_zero` | `GovernanceCompleteness.lean` | D-5: an accepted GuardianSetUpgrade packet is a Go `Serialize` output exactly when its target chain is 0. |
| `serializeTransferFees_ne_of_zero_goRecipientWord` | `GovernanceCompleteness.lean` | D-5, D-6: an accepted TransferFees packet whose recipient word in the Go layout of its chain is zero has no Go serialization. |
| `serializeTransferFees_swapped_of_parseGovernance` | `GovernanceCompleteness.lean` | D-6: on chain 18, 19 or 32, an accepted TransferFees packet with a nonzero amount is Go `Serialize` of the swapped fields (Go recipient = parsed amount word, Go amount = parsed recipient). |
| `parseVAA_eq_parseVAA_evenLengthPrefix` | `RawParseVaa.lean` | D-2: raw `parseVAA` reads only the even-length prefix of its text. |
| `checkIsLowercaseHex_of_parseVAA` | `RawParseVaa.lean` | D-2: on even-length text, raw `parseVAA` accepts only lowercase hex of at least 57 bytes. |
| `parseVAA_eq_parseEncodedVaaText_evenLengthPrefix` | `RawParseVaa.lean` | D-2: for every text `t`, raw `parseVAA t` = constructor rule then `parseVAA` on the even-length prefix of `t`. |
| `parseVAA_some_iff_canonical_text` | `RawParseVaa.lean` | D-2: raw `parseVAA` accepts exactly a canonical VAA text or a canonical text plus one character, and returns the canonical record (fields, `body`, `hash`). |
| `parseVAA_append_character`, `parseVAA_eq_none_of_not_lowercase_hex` | `RawParseVaa.lean` | D-2: one trailing character changes nothing; uppercase, `0x` and other non-hex characters in the even-length prefix are rejected. |
| `parseVAA_eq_parseEncodedVaaText_of_wellFormed`, `parseVAA_canonical_of_wellFormed`, `parseVAA_injective_of_wellFormed` | `RawParseVaa.lean` | P3(b) at the choices: under `checkVaaSubmissionIsWellFormed`, raw `parseVAA` is the ledger parse, the record determines the text, and two submissions with one record are equal. |

## Daml to Lean mapping

Each Lean definition has a doc comment that names its Daml function. Daml `error`, `abort` and a failed `parseHexTextOrAbort` are `none`. Daml `Text` is `List Char` (code points). Daml `Int` is Lean `Int`.

| Daml (`canton/core/daml/Wormhole/Core/`) | Lean (`lean/WireFormat/WireFormat/`) |
|---|---|
| `Bytes.daml` `checkIsLowercaseHex`, `parseLowercaseHexNibbles`, `parseLowercaseHexBytes`, `parseExactByteWidthHex` | `Hex.lean` same names |
| `Bytes.daml` types `HexBytes`, `EncodedVaa`, `MessagePayload`, `VaaDigest`, `VaaSequence`, `EmitterAddress`, `UniversalAddress`, `GuardianAddress`, `EcdsaSignatureR`, `EcdsaSignatureS` and their `parseHexText` | `Hex.lean` structures of the same names, `T.parseHexText` |
| `Bytes.daml` `minimumEncodedVaaBytes`, `byteLength`, `sliceBytes`, `sliceFrom`, `hexDigitValue`, `maximumIntBytes`, `highBitSet`, `tryBytesToInt`, `bytesToInt`, `keccak256Bytes` | `Hex.lean` same names. `T.substring` is `textSubstring`. The `foldl` step of `tryBytesToInt` is `accumulateHexDigit`. |
| `parseHexBytesAsOrAbort` at a type `T` | `T.parseHexText` applied to the slice text |
| `DA.Crypto.Text.keccak256` | `keccak256Builtin`: decode hex, `Keccak256.hashBytes`, encode hex |
| `VAA.daml` `Signature`, `VAA`, `signatureBytes`, `parseVAA`, `parseSignatures` (local `parseAt`), `vaaDigestOfBody` | `DamlVaa.lean` `Signature`, `Vaa`, `signatureBytes`, `parseVAA`, `parseSignatures` (`parseSignatureAt`), `vaaDigestOfBody`. `[0 .. n-1]` is `damlIntRange`. |
| `State.daml` `checkVaaSubmissionIsWellFormed` then `parseVAA` | `DamlVaa.lean` `parseEncodedVaaText` (`EncodedVaa.parseHexText`, then `parseVAA`); `RawParseVaa.lean` `checkVaaSubmissionIsWellFormed` |
| `Bytes.daml` `intToHexByte`, `intToBytesN` | `Governance.lean` `intToHexByte`, `intToBytesN` (recursion in `intToBytesNOfWidth`) |
| `Governance.daml` `GovernanceAction`, `coreModule`, the packet-length constants, `parseGovernanceAmountWord`, `requirePacketByteLength`, `requireMinimumPacketByteLength`, `parseGovernance`, `parseGuardianAddresses` | `Governance.lean` same names (constructors in lower camel case) |

Fidelity notes:

- Daml evaluation is strict. Every `let` binding of `parseVAA` feeds a field of the result record, and `map` evaluates every element. So the Daml call aborts exactly when one binding aborts. The Lean `do` blocks bind every value. The error order differs only in the message.
- The model inlines the `where`-bound `leadingByteCount` of `parseGovernanceAmountWord`.
- The `fieldName` and `typeName` arguments only build error text. The model omits them.
- `intToBytesN` checks the sign at each recursion step. The value stays non-negative, so the Lean model checks it once.

## Go to Lean mapping

| Go (`sdk/vaa/`) | Lean |
|---|---|
| `structs.go` `VAA`, `Signature` | `GoVaa.lean` `GoVaa`, `GoSignature` (`timestamp` is the Unix time in seconds) |
| `structs.go` `(*VAA).Marshal`, `serializeBody` | `GoVaa.lean` `marshalVaa`, `marshalSignature`, `serializeBody`, `bigEndianBytes` (`binary.Write` big-endian) |
| `structs.go` `Unmarshal`, `UnmarshalBody`, `minVAALength`, `SupportedVAAVersion` | `GoVaa.lean` `goUnmarshal`, `readSignatures`, `unmarshalBody`, `readExactly`, `readByte`, `minimumVaaLength`, `supportedVaaVersion` |
| `structs.go` `SigningDigest` (`doubleKeccak(serializeBody)`) | `DamlVaa.lean` `goSigningDigest` |
| `payloads.go` `CoreModule` | `Governance.lean` `coreModuleBytes` (`coreModule_eq_hexOfBytes` ties it to the Daml literal) |
| `payloads.go` `BodyContractUpgrade.Serialize`, `BodyGuardianSetUpdate.Serialize`, `BodyCoreBridgeSetMessageFee.Serialize`, `BodyCoreBridgeTransferFees.Serialize`, `serializeBridgeGovernanceVaa`, `LeftPadBytes`, `CoreBridgeTransferFeesUsesCosmWasmLayout` | `GovernanceTheorems.lean` `serializeContractUpgrade`, `serializeGuardianSetUpdate`, `serializeSetMessageFee`, `serializeTransferFees`, `serializeCoreGovernance`, `leftPadBytes`, `transferFeesUsesCosmWasmLayout` |
| `payloads.go` body structs with the parsed fields | `GovernanceCompleteness.lean` `goBodyOfContractUpgrade`, `goBodyOfGuardianSetUpgrade`, `goBodyOfSetMessageFee`, `goBodyOfTransferFees`, `goBodyOfTransferFeesSwapped`; `serializeGuardianSetUpdateForChain` is `BodyGuardianSetUpdate.Serialize` with the target chain as a parameter (Go writes 0) |

`GoVaa.WellFormed` states the Go field widths:

- version 1
- guardian set index, timestamp and nonce below 2^32
- at most 255 signatures of 65 bytes each
- sequence below 2^64
- chain below 2^16
- emitter address of exactly 32 bytes `goUnmarshal_some_marshal` shows that every Go `Unmarshal` result is well formed.

## Assumptions

- keccak256 is an abstract parameter `Keccak256`: any function from bytes to exactly 32 bytes. The proofs use no collision property. The proofs hold for every such function.
- The model assumes that the Daml `keccak256` builtin decodes its lowercase hex input before it hashes, and returns lowercase hex (`keccak256Builtin`). The stdlib 3.7.3 docstring of `DA.Crypto.Text.keccak256` says "KECCAK256 hash of the UTF8 bytes of the Text"; the body checks `isBytesHex` and calls `BEKecCak256Text`. The evidence for hex decoding is the hash differential: on the 16 accepted VAAs (up to 255 signatures, payloads up to 4096 bytes) the Daml `hash` equals go-ethereum `doubleKeccak(body)`. A changed hash nibble in one vector is caught.
- "Quorum signed" in the signed-body theorems (package `VaaGovernance`) means that the abstract verify function accepted. It rests on the hypothesis `Secp256k1VerifyImpliesSigned`. The DER encoding (`VAA.daml` `derSignature`, `derPublicKey`) is not modelled. The evidence that the builtin `secp256k1WithEcdsaOnly` verifies the raw 32-byte digest without a pre-hash is `testParseAndVerifyVAA` in `canton/test/daml/Test/TestCore.daml`: `govSetFeeVAA` is signed with the devnet guardian key by Go `AddSignature` (`crypto.Sign` over `SigningDigest`, `node/pkg/cantonclient/vectorgen_test.go`), and `ParseAndVerifyVAA` accepts it. LocalNet runs verify guardian-signed VAAs the same way. The differential VAA vectors carry random signature bytes and do not test signatures.
- Daml `Int` is 64-bit signed and aborts on overflow. The model uses unbounded `Int`. For inputs shorter than 2^61 bytes, every value that the parsers compute is below 2^63. Offsets are at most `6 + 66 * 255 + 51` plus the input length. `bytesToInt` reads at most 8 bytes with the top bit clear.
- The model of `T.substring` covers in-range arguments only. `sliceBytes` checks the range before it calls `T.substring`.

## Differences between Daml and Go

| Input class | Go | Daml | Effect |
|---|---|---|---|
| Any byte string | `Unmarshal` | `parseVAA` | Identical acceptance and fields (proved). |
| Uppercase hex, `0x` prefix, odd length | Not applicable: Go takes bytes | Rejected by the `EncodedVaa` constructor and by each core VAA choice (differential step 4) | Liveness note WF-1. Relayers must send lowercase hex. |
| A canonical text plus one character, given to raw `parseVAA` without the constructor rule | Not applicable | Parses to the canonical record (proved) | Hardening note WF-2. The core choices run the check first. |
| Trailing bytes after the body | Read as payload | Read as payload | Identical. The digest covers them. |
| Signature count larger than the signatures present | Reads into the body, or fails if too short | Same | Identical (proved). |
| GuardianSetUpgrade target chain | `Serialize` writes 0 | Any chain parses | `State.daml` requires chain 0 or the Canton chain. |
| TransferFees zero recipient | `Serialize` refuses | Parses | `State.daml` and the custody layer own recipient policy. |
| Fee or amount of 2^63 or more | `Serialize` encodes it | Aborts | Liveness only: such a fee or transfer cannot run on Canton. |
| TransferFees on chains 18, 19, 32 | `Serialize` writes `recipient ‖ amount` | Reads `amount ‖ recipient` | The packet names another chain. `State.daml` rejects it on the chain check. |
| Core governance deserialization | Go has no deserializer for the four core actions | `parseGovernance` | Compared against the serializers in both directions (round-trip and converse theorems, Go oracle in the differential run). |

## Differential tests

- Go generator: `sdk/vaa/canton_differential_vectors_test.go` (uncommitted, in this worktree only). It writes `differential/vectors.json` and `differential/daml/daml/Differential/Vectors.daml`. The output is deterministic: a second run gives identical files.
- VAA vectors (164), valid:
  - signature counts 0, 1, 13, 19, 255
  - payloads of 0, 1, 33, 100, 1000, 4096 bytes
  - sequences 2^63 − 1, 2^63, 2^64 − 1
  - maximum uint32 timestamp, maximum guardian set index, chain 0xffff
- VAA vectors, malformed:
  - a 1-signature VAA cut at every byte
  - a 13-signature VAA cut at each field boundary
  - lengths 56, 57; versions 0, 2, 255
  - signature counts larger than the data; trailing bytes
- Governance vectors (63):
  - each action valid; wrong module; length ±1
  - unknown actions 0, 5, 255
  - amounts 0, 1, 2^63 − 1, 2^63, 2^64, 2^256 − 1
  - key counts 0, 1, 19, 255, each at exact length and ±1 key byte; count byte ±1 with 19 keys
  - a ContractUpgrade packet with the action byte set to 3
  - GuardianSetUpgrade with a nonzero chain
  - TransferFees with a zero recipient; TransferFees in the CosmWasm layout
- Governance expectations come from Go. `cantonGoGovernanceOracle` reads the fields at the `payloads.go` offsets, calls the Go `Serialize` method on them, and accepts only when the output equals the packet and every amount is below 2^63. Each reject vector is a Go-serialized packet with one mutation, and its `source` is the oracle's reason. The three accept vectors that Go refuses are labelled "documented divergence" (D-5, D-6) and are the exception classes of the converse theorems.
- Daml runner: `differential/daml/daml/Differential/Runner.daml`. It catches a pure `error` with `tryToEither`. Inside the thunk it compares the projected record with itself. This forces each field. `testCatchPatternSeesAborts` checks that the pattern sees a version abort, a slice past the end and a short governance packet.

| Check | Vectors | Accept agree | Reject agree | Mismatches |
|---|---|---|---|---|
| Daml vs Go, VAA | 164 | 16 | 148 | 0 |
| Daml vs Go, governance | 63 | 14 | 49 | 0 |
| Lean model vs Go, VAA (`goUnmarshal`, Daml-model `parseVAA`, `marshalVaa` round trip; hash not compared) | 164 | 16 | 148 | 0 |
| Lean model vs Go, governance (`parseGovernance`) | 63 | 14 | 49 | 0 |
| Core VAA choices on non-canonical text (`Test.ForgedByteValues:runForgedValueCases`: `ParseAndVerifyVAA`, `SubmitGovernanceVAA`, `VerifyAndConsumeVAA`) × (canonical control and 7 variants) | 24 | 3 | 21 | 0 |
| Raw `parseVAA` on the same 8 texts against `parseVAA_eq_parseEncodedVaaText_evenLengthPrefix` (`Differential.RawParse`) | 8 | 4 | 4 | 0 |
| Lean raw `parseVAA` on variants of each accepted VAA (`ModelCheck`: text plus `0`, space or `Z` gives the canonical record; `0x`, uppercase, `0g` suffix, `g` as last digit are rejected) | 16 | 16 | — | 0 |

The Lean check finds edited vectors. A test copy had three edits: a changed nonce, an accept set to reject, a changed chain. The check reported 3 mismatches.

## Gaps

- Governance canonicity follows from the converse theorems: an accepted packet is the Go serialization of its parsed fields, so the fields determine the packet.
- The model of the Daml `keccak256` builtin is an assumption. The differential test covers it on 16 inputs.
- The Daml `Int` overflow checks are outside the model (see Assumptions).
- Go `Marshal` of more than 255 signatures truncates the count byte. `WellFormed` excludes that case; Go `Unmarshal` cannot produce it.
- The P3 proofs start from text that passes the constructor rules (`checkVaaSubmissionIsWellFormed`, `checkHexValueIsWellFormed`). `RawParseVaa.lean` states what raw `parseVAA` accepts without them (WF-2). Raw `parseGovernance` on non-canonical `MessagePayload` text is not characterized; its only core caller parses the payload of an accepted VAA, which is lowercase hex.

## Commands

Full differential run, from the worktree root (rebuilds the core DAR first):

```
export PATH=$HOME/.dpm/bin:$PATH
LEAN_BIN=/Users/smurf/WormholeLabs/CoreTeam/CantonIntegration/.claude/toolchains/lean-4.36.0-darwin_aarch64/bin \
  canton/verification/differential/run_differential.sh
```

The script runs, in order:

1. `cd canton && dpm build --all` (core, test and the other packages of `canton/multi-package.yaml`).
2. `cd sdk && GOFLAGS=-mod=readonly CANTON_DIFF_OUT=$PWD/../canton/verification/differential go test ./vaa -run TestCantonDifferentialVectors -count=1 -v`.
3. `cd canton/verification/differential/daml && dpm build && dpm test`.
4. `dpm script --dar canton/test/.daml/dist/wormhole-core-test-0.1.0.dar --script-name Test.ForgedByteValues:runForgedValueCases --ide-ledger` on the non-canonical choice cases.
5. `dpm script --dar canton/verification/differential/daml/.daml/dist/wormhole-core-differential-0.1.0.dar --script-name Differential.RawParse:runRawParseVaaCases --ide-ledger` on the raw `parseVAA` cases.
6. `lake build` in `lean/WireFormat` and `lean/VaaGovernance`, and `lake env lean ModelCheck/LeanVersusGo.lean` in `lean/WireFormat`.

Last lines of the 2026-12-08 run:

```
vaa vectors: 164 (16 accept, 148 reject); governance vectors: 63 (14 accept, 49 reject)
Test Summary (wormhole-core-differential): 3 passed
daml/Differential/Runner.daml: 3 tests passed
choice cases: 24, failures: 0
raw parseVAA cases: 8, failures: 0
Build completed successfully (20 jobs).
VAA vectors: 164, agree accept 16, agree reject 148, mismatches 0
governance vectors: 63, agree accept 14, agree reject 49, mismatches 0
Build completed successfully (67 jobs).
differential run passed
```

Lean proofs alone:

```
export PATH=/Users/smurf/WormholeLabs/CoreTeam/CantonIntegration/.claude/toolchains/lean-4.36.0-darwin_aarch64/bin:$PATH
cd canton/verification/lean/WireFormat && lake build
cd ../VaaGovernance && lake build
```

Last lines: `Build completed successfully (20 jobs).` and `Build completed successfully (67 jobs).` `WireFormat` prints no warning and 44 `#print axioms` lines. Each lists a subset of `[propext, Classical.choice, Quot.sound]`.

## Review response (`review-fidelity-wire-format.md`)

| Item | Change |
|---|---|
| S-1 | P4 converse and exact iff theorems against the Go serializers (`GovernanceCompleteness.lean`). Governance reject expectations come from the Go oracle `cantonGoGovernanceOracle`. |
| D-2 | `RawParseVaa.lean` characterizes raw `parseVAA` on any text and proves canonicity under `checkVaaSubmissionIsWellFormed`. FINDINGS WF-2 recommends moving the check into `parseVAA`. |
| T-1 | Non-canonical text through the three core VAA choices (24 cases) and through raw `parseVAA` (8 cases); `run_differential.sh` steps 4 and 5. |
| S-3 | "Quorum signed" boundary stated here (Assumptions) and in `vaa-governance.md` P1. |
| D-1 | Stdlib docstring discrepancy and the hash differential cited (Assumptions). |
| T-4 | `run_differential.sh` rebuilds the core DAR first. |
| T-6 | `LeanVersusGo.lean` reads a missing `newIndex` as 0. |
| Build warnings | The three unused `simp` arguments are removed; `WireFormat` builds with no warning. |
| T-3 | Open: the generator and `canton/verification/` are still uncommitted (this run makes no git writes). |
