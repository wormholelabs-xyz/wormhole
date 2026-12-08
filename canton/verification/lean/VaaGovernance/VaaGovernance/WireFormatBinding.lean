import WireFormat
import VaaGovernance.State

/-!
Binds the abstract `WireFormatParsers` to the Daml transliterations of package `WireFormat`
(`parseEncodedVaaText` = `checkVaaSubmissionIsWellFormed` then `parseVAA`, and `parseGovernance`).

Part 1 (namespace `WireFormat`): facts about the Daml parsers on any text.
Part 2 (namespace `VaaGovernance`): the concrete `damlWireFormatParsers` and the body binding.
-/

namespace WireFormat

theorem hexDigitValue_bound {codePoint : Char} {digit : Int} (h : hexDigitValue codePoint = some digit) :
    0 ≤ digit ∧ digit < 16 := by
  unfold hexDigitValue at h
  split at h
  · cases h; omega
  · split at h
    · cases h; omega
    · cases h

theorem foldlM_accumulateHexDigit_bound (hexText : List Char) (start bound value : Int)
    (startNonNegative : 0 ≤ start) (startBelow : start < bound)
    (h : hexText.foldlM accumulateHexDigit start = some value) :
    0 ≤ value ∧ value < bound * 16 ^ hexText.length := by
  induction hexText generalizing start bound with
  | nil =>
    simp only [List.foldlM, pure] at h
    cases h; simp; omega
  | cons first rest ih =>
    simp only [List.foldlM, bind, Option.bind_eq_some_iff] at h
    obtain ⟨next, hNext, hRest⟩ := h
    simp only [accumulateHexDigit, Option.map_eq_some_iff] at hNext
    obtain ⟨digit, hDigit, rfl⟩ := hNext
    have := hexDigitValue_bound hDigit
    have := ih (start * 16 + digit) (bound * 16) (by omega) (by omega) hRest
    simp only [List.length_cons, Int.pow_succ] at this ⊢
    constructor
    · exact this.1
    · have e : bound * 16 * 16 ^ rest.length = bound * (16 ^ rest.length * 16) := by rw [Int.mul_assoc, Int.mul_comm 16]
      omega

theorem bytesToInt_bound {hexBytes : HexBytes} {value : Int} (h : bytesToInt hexBytes = some value) :
    0 ≤ value ∧ value < 16 ^ hexBytes.hexText.length := by
  unfold bytesToInt tryBytesToInt at h
  split at h
  · rename_i result hResult
    simp only [Option.some.injEq] at h
    subst h
    split at hResult
    · cases hResult
    · simp only at hResult
      split at hResult
      · cases hResult
      · cases hResult
      · rw [Option.map_eq_some_iff] at hResult
        obtain ⟨folded, hFolded, hOk⟩ := hResult
        cases hOk
        have := foldlM_accumulateHexDigit_bound _ 0 1 _ (by omega) (by omega) hFolded
        simpa using this
  · cases h

theorem sliceBytes_length {startByte lengthBytes : Int} {hexBytes slice : HexBytes}
    (h : sliceBytes startByte lengthBytes hexBytes = some slice) :
    slice.hexText.length = 2 * lengthBytes.toNat := by
  unfold sliceBytes at h
  split at h
  · cases h
  · split at h
    · cases h
    · cases h
      simp only [textSubstring, List.length_take, List.length_drop]
      omega

theorem bytesToInt_sliceBytes_bound {startByte lengthBytes value : Int} {hexBytes slice : HexBytes}
    (hSlice : sliceBytes startByte lengthBytes hexBytes = some slice) (hValue : bytesToInt slice = some value) :
    0 ≤ value ∧ value < 256 ^ lengthBytes.toNat := by
  have := bytesToInt_bound hValue
  rw [sliceBytes_length hSlice] at this
  rw [show (256 : Int) = 16 ^ 2 by rfl, ← Int.pow_mul]
  exact this

/-- The fields `parseVAA` reads from the body. -/
structure WireVaaBodyFields where
  timestamp : Int
  nonce : Int
  emitterChain : Int
  emitterAddress : EmitterAddress
  sequence : VaaSequence
  consistencyLevel : Int
  payload : MessagePayload
  deriving DecidableEq, Repr

/-- The body part of Daml `parseVAA`: the same slices and conversions, on `body` alone. -/
def parseVaaBodyFields (body : HexBytes) : Option WireVaaBodyFields := do
  let timestamp ← bytesToInt (← sliceBytes 0 4 body)
  let nonce ← bytesToInt (← sliceBytes 4 4 body)
  let emitterChain ← bytesToInt (← sliceBytes 8 2 body)
  let emitterAddress ← EmitterAddress.parseHexText (← sliceBytes 10 32 body).hexText
  let sequence ← VaaSequence.parseHexText (← sliceBytes 42 8 body).hexText
  let consistencyLevel ← bytesToInt (← sliceBytes 50 1 body)
  let payload ← MessagePayload.parseHexText (← sliceFrom 51 body).hexText
  pure { timestamp, nonce, emitterChain, emitterAddress, sequence, consistencyLevel, payload }

def wireVaaBodyFieldsOf (vaa : Vaa) : WireVaaBodyFields :=
  { timestamp := vaa.timestamp, nonce := vaa.nonce, emitterChain := vaa.emitterChain,
    emitterAddress := vaa.emitterAddress, sequence := vaa.sequence, consistencyLevel := vaa.consistencyLevel,
    payload := vaa.payload }

/-- Every field `parseVAA` returns from the body is the body parse of `vaa.body`, and `hash` is its digest. -/
theorem parseVAA_some_parses_body {keccak : Keccak256} {encodedVaa : EncodedVaa} {vaa : Vaa}
    (h : parseVAA keccak encodedVaa = some vaa) :
    parseVaaBodyFields vaa.body = some (wireVaaBodyFieldsOf vaa) ∧ vaaDigestOfBody keccak vaa.body = some vaa.hash := by
  simp only [parseVAA, bind, Option.bind_eq_some_iff] at h
  obtain ⟨_, _, _, _, h⟩ := h
  split at h
  · cases h
  simp only [Option.bind_eq_some_iff] at h
  obtain ⟨_, _, _, _, _, _, _, _, _, _, body, hBody, s1, hs1, timestamp, ht, s2, hs2, nonce, hn, s3, hs3, chain, hc,
    s4, hs4, emitter, he, s5, hs5, sequence, hsq, s6, hs6, level, hl, s7, hs7, payload, hp, hash, hh, hResult⟩ := h
  cases hResult
  refine ⟨?_, hh⟩
  simp [parseVaaBodyFields, wireVaaBodyFieldsOf, hs1, ht, hs2, hn, hs3, hc, hs4, he, hs5, hsq, hs6, hl, hs7, hp]

theorem parseGovernanceAmountWord_nonNegative {amountWord : HexBytes} {amount : Int}
    (h : parseGovernanceAmountWord amountWord = some amount) : 0 ≤ amount := by
  unfold parseGovernanceAmountWord at h
  split at h
  · cases h
  simp only [bind, Option.bind_eq_some_iff] at h
  obtain ⟨_, _, _, _, h⟩ := h
  split at h
  · cases h
  simp only [Option.bind_eq_some_iff] at h
  obtain ⟨_, _, _, _, h⟩ := h
  split at h
  · cases h
  simp only [Option.bind_eq_some_iff] at h
  obtain ⟨value, _, h⟩ := h
  split at h
  · cases h
  · cases h; omega

/-- The value ranges of the integer fields `parseGovernance` returns. -/
def GovernanceActionFieldsFitWidths : GovernanceAction → Prop
  | .guardianSetUpgrade _ newIndex _ => 0 ≤ newIndex ∧ newIndex < 2 ^ 32
  | .setMessageFee _ fee => 0 ≤ fee
  | .transferFees _ amount _ => 0 ≤ amount
  | .contractUpgrade _ _ => True

theorem parseGovernance_some_fits_widths {payload : MessagePayload} {action : GovernanceAction}
    (h : parseGovernance payload = some action) : GovernanceActionFieldsFitWidths action := by
  unfold parseGovernance requireMinimumPacketByteLength requirePacketByteLength at h
  dsimp only at h
  split at h
  next =>
    simp only [bind, Option.bind_eq_some_iff] at h
    obtain ⟨_, _, _, _, _, _, _, _, _, _, h⟩ := h
    split at h
    next => cases h
    split at h
    next =>
      split at h
      next =>
        simp only [Option.bind_eq_some_iff] at h
        obtain ⟨_, _, _, _, h⟩ := h
        cases h; trivial
      next => cases h
    split at h
    next =>
      split at h
      next =>
        simp only [Option.bind_eq_some_iff] at h
        obtain ⟨_, _, _, _, h⟩ := h
        split at h
        next =>
          simp only [Option.bind_eq_some_iff] at h
          obtain ⟨slice, hSlice, newIndex, hIndex, _, _, h⟩ := h
          cases h
          have := bytesToInt_sliceBytes_bound hSlice hIndex
          simp only [GovernanceActionFieldsFitWidths]
          simpa using this
        next => cases h
      next => cases h
    split at h
    next =>
      split at h
      next =>
        simp only [Option.bind_eq_some_iff] at h
        obtain ⟨_, _, fee, hFee, h⟩ := h
        cases h
        exact parseGovernanceAmountWord_nonNegative hFee
      next => cases h
    split at h
    next =>
      split at h
      next =>
        simp only [Option.bind_eq_some_iff] at h
        obtain ⟨_, _, amount, hAmount, _, _, _, _, h⟩ := h
        cases h
        exact parseGovernanceAmountWord_nonNegative hAmount
      next => cases h
    next => cases h
  next => cases h

theorem parseVaaBodyFields_timestamp_fits {body : HexBytes} {fields : WireVaaBodyFields}
    (h : parseVaaBodyFields body = some fields) : 0 ≤ fields.timestamp ∧ fields.timestamp < 2 ^ 32 := by
  simp only [parseVaaBodyFields, bind, Option.bind_eq_some_iff] at h
  obtain ⟨slice, hSlice, timestamp, hTimestamp, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _,
    _, _, hResult⟩ := h
  cases hResult
  have := bytesToInt_sliceBytes_bound hSlice hTimestamp
  simpa using this

/-- An accepted text has a body that is the hex of bytes, and `hash` is `keccak(keccak(body))`. -/
theorem parseEncodedVaaText_some_body_bytes {keccak : Keccak256} {hexText : List Char} {vaa : Vaa}
    (h : parseEncodedVaaText keccak hexText = some vaa) :
    ∃ bodyBytes : List Byte, vaa.body = ⟨hexOfBytes bodyBytes⟩ ∧
      vaa.hash = ⟨hexOfBytes (keccak.hashBytes (keccak.hashBytes bodyBytes))⟩ := by
  obtain ⟨hashText, _, bodyText⟩ := parseEncodedVaaText_hash_is_double_keccak_of_body h
  have isHex : hexOfBytes (decodeHex hexText) = hexText := by
    unfold parseEncodedVaaText at h
    cases encoded : EncodedVaa.parseHexText hexText with
    | none => rw [encoded] at h; cases h
    | some encodedVaa => exact (hexOfBytes_decodeHex_of_encodedVaa encoded).1
  refine ⟨(decodeHex hexText).drop (6 + 66 * vaa.signatures.length), ?_, ?_⟩
  · cases hBody : vaa.body with
    | mk bodyHexText =>
      rw [hBody] at bodyText
      simp only at bodyText
      rw [bodyText, ← drop_hexOfBytes, isHex]
  · have bodyIsHex : vaa.body.hexText = hexOfBytes ((decodeHex hexText).drop (6 + 66 * vaa.signatures.length)) := by
      rw [bodyText, ← drop_hexOfBytes, isHex]
    cases hHash : vaa.hash with
    | mk digestText =>
      rw [hHash] at hashText
      simp only at hashText
      rw [hashText, bodyIsHex, decodeHex_hexOfBytes]

end WireFormat

namespace VaaGovernance

/-! ### Part 2: the Daml parsers as `WireFormatParsers` -/

/-- The `String` text of a `WireFormat` hex value (`WireFormat` models Daml `Text` as `List Char`). -/
abbrev textOfChars (characters : List Char) : String := String.ofList characters

/-- Daml `GovernanceAction` of package `WireFormat`, as the `VaaGovernance` type. -/
def governanceActionOfWire : WireFormat.GovernanceAction → GovernanceAction
  | .contractUpgrade chain newContract => .contractUpgrade chain ⟨textOfChars newContract.hexText⟩
  | .guardianSetUpgrade chain newIndex newKeys =>
    .guardianSetUpgrade chain newIndex (newKeys.map fun key => ⟨textOfChars key.hexText⟩)
  | .setMessageFee chain fee => .setMessageFee chain fee
  | .transferFees chain amount recipient => .transferFees chain amount ⟨textOfChars recipient.hexText⟩

/-- Daml `Signature` of package `WireFormat`, as the `VaaGovernance` type. -/
def signatureOfWire (signature : WireFormat.Signature) : Signature :=
  { guardianIndex := signature.guardianIndex, r := ⟨textOfChars signature.r.hexText⟩,
    s := ⟨textOfChars signature.s.hexText⟩, v := signature.v }

/-- Daml `VAA` of package `WireFormat`, as the `VaaGovernance` type. -/
def vaaOfWire (vaa : WireFormat.Vaa) : VAA :=
  { version := vaa.version, guardianSetIndex := vaa.guardianSetIndex, signatures := vaa.signatures.map signatureOfWire,
    timestamp := vaa.timestamp, nonce := vaa.nonce, emitterChain := vaa.emitterChain,
    emitterAddress := ⟨textOfChars vaa.emitterAddress.hexText⟩, sequenceHexText := textOfChars vaa.sequence.hexText,
    consistencyLevel := vaa.consistencyLevel, payload := ⟨textOfChars vaa.payload.hexText⟩,
    bodyHexText := textOfChars vaa.body.hexText, hash := ⟨textOfChars vaa.hash.hexText⟩ }

/-- The Daml parsers, with the abstract `keccak256` builtin. `parseVAA` includes the `EncodedVaa` constructor rule
that every VAA choice checks first (`checkVaaSubmissionIsWellFormed`). Daml aborts are `Except.error`. -/
def damlWireFormatParsers (keccak : WireFormat.Keccak256) : WireFormatParsers where
  parseVAA encodedVaa :=
    match WireFormat.parseEncodedVaaText keccak encodedVaa.hexText.toList with
    | some vaa => .ok (vaaOfWire vaa)
    | none => .error "parseVAA aborts"
  parseGovernance payload :=
    match WireFormat.parseGovernance ⟨payload.hexText.toList⟩ with
    | some action => .ok (governanceActionOfWire action)
    | none => .error "parseGovernance aborts"

theorem damlParseVAA_ok_iff (keccak : WireFormat.Keccak256) (encodedVaa : EncodedVaa) (vaa : VAA) :
    (damlWireFormatParsers keccak).parseVAA encodedVaa = .ok vaa ↔
      ∃ wireVaa, WireFormat.parseEncodedVaaText keccak encodedVaa.hexText.toList = some wireVaa ∧
        vaaOfWire wireVaa = vaa := by
  simp only [damlWireFormatParsers]
  split <;> rename_i parsed
  · simp [parsed]
  · simp [parsed]

theorem damlParseGovernance_ok_iff (keccak : WireFormat.Keccak256) (payload : MessagePayload)
    (action : GovernanceAction) :
    (damlWireFormatParsers keccak).parseGovernance payload = .ok action ↔
      ∃ wireAction, WireFormat.parseGovernance ⟨payload.hexText.toList⟩ = some wireAction ∧
        governanceActionOfWire wireAction = action := by
  simp only [damlWireFormatParsers]
  split <;> rename_i parsed
  · simp [parsed]
  · simp [parsed]

/-! ### Body binding -/

/-- The digest guardians sign for a body: `keccak256(keccak256(body))`, as `VaaDigest` text. -/
def signedDigestOfBody (keccak : WireFormat.Keccak256) (bodyBytes : List WireFormat.Byte) : VaaDigest :=
  ⟨textOfChars (WireFormat.hexOfBytes (keccak.hashBytes (keccak.hashBytes bodyBytes)))⟩

/-- The body fields of a VAA (everything after the header and signatures). -/
structure VaaBodyFields where
  timestamp : Int
  nonce : Int
  emitterChain : Int
  emitterAddress : EmitterAddress
  sequenceHexText : String
  consistencyLevel : Int
  payload : MessagePayload
  deriving DecidableEq, Repr

/-- The body fields of a parsed `VAA`. -/
def bodyFieldsOfVaa (vaa : VAA) : VaaBodyFields :=
  { timestamp := vaa.timestamp, nonce := vaa.nonce, emitterChain := vaa.emitterChain,
    emitterAddress := vaa.emitterAddress, sequenceHexText := vaa.sequenceHexText,
    consistencyLevel := vaa.consistencyLevel, payload := vaa.payload }

/-- The Daml body parse of `bodyBytes`. A function of the body alone. -/
def vaaBodyFieldsOf (bodyBytes : List WireFormat.Byte) : Option VaaBodyFields :=
  (WireFormat.parseVaaBodyFields ⟨WireFormat.hexOfBytes bodyBytes⟩).map fun fields =>
    { timestamp := fields.timestamp, nonce := fields.nonce, emitterChain := fields.emitterChain,
      emitterAddress := ⟨textOfChars fields.emitterAddress.hexText⟩,
      sequenceHexText := textOfChars fields.sequence.hexText, consistencyLevel := fields.consistencyLevel,
      payload := ⟨textOfChars fields.payload.hexText⟩ }

/-- The fields that `governanceOutcomeFor` applies, as parsed from one body. -/
structure GovernanceBodyFields where
  timestamp : Int
  emitterChain : Int
  emitterAddress : EmitterAddress
  action : GovernanceAction
  deriving DecidableEq, Repr

/-- The Daml body parse followed by `parseGovernance` of its payload. A function of the body alone. -/
def governanceBodyFieldsOf (keccak : WireFormat.Keccak256) (bodyBytes : List WireFormat.Byte) :
    Option GovernanceBodyFields := do
  let fields ← vaaBodyFieldsOf bodyBytes
  let action ← ((damlWireFormatParsers keccak).parseGovernance fields.payload).toOption
  pure { timestamp := fields.timestamp, emitterChain := fields.emitterChain,
         emitterAddress := fields.emitterAddress, action }

/-- A keccak256 collision met on the way from two different bodies to one double-keccak digest. -/
def KeccakCollisionInDoubleHash (keccak : WireFormat.Keccak256) (leftBody rightBody : List WireFormat.Byte) : Prop :=
  (leftBody ≠ rightBody ∧ keccak.hashBytes leftBody = keccak.hashBytes rightBody) ∨
  (keccak.hashBytes leftBody ≠ keccak.hashBytes rightBody ∧
    keccak.hashBytes (keccak.hashBytes leftBody) = keccak.hashBytes (keccak.hashBytes rightBody))

/-- Equal signed digests: equal bodies, or a keccak collision between two named distinct inputs. -/
theorem signedDigestOfBody_eq_implies_equal_bodies_or_keccak_collision (keccak : WireFormat.Keccak256)
    (leftBody rightBody : List WireFormat.Byte)
    (sameDigest : signedDigestOfBody keccak leftBody = signedDigestOfBody keccak rightBody) :
    leftBody = rightBody ∨ KeccakCollisionInDoubleHash keccak leftBody rightBody := by
  simp only [signedDigestOfBody, textOfChars, VaaDigest.mk.injEq, String.ofList_inj] at sameDigest
  have sameOuter := WireFormat.hexOfBytes_injective sameDigest
  by_cases sameBody : leftBody = rightBody
  · exact Or.inl sameBody
  · by_cases sameInner : keccak.hashBytes leftBody = keccak.hashBytes rightBody
    · exact Or.inr (Or.inl ⟨sameBody, sameInner⟩)
    · exact Or.inr (Or.inr ⟨sameInner, sameOuter⟩)

/-- P3 at the `VaaGovernance` type: a VAA the Daml parser accepts has a body of bytes; `hash` is the signed digest
of that body, and every body field is the Daml body parse of that same body. -/
theorem damlParseVAA_ok_binds_fields_to_signed_body (keccak : WireFormat.Keccak256) (encodedVaa : EncodedVaa)
    (vaa : VAA) (parsed : (damlWireFormatParsers keccak).parseVAA encodedVaa = .ok vaa) :
    ∃ bodyBytes, vaa.bodyHexText = textOfChars (WireFormat.hexOfBytes bodyBytes) ∧
      vaa.hash = signedDigestOfBody keccak bodyBytes ∧ vaaBodyFieldsOf bodyBytes = some (bodyFieldsOfVaa vaa) := by
  obtain ⟨wireVaa, wireParsed, rfl⟩ := (damlParseVAA_ok_iff keccak encodedVaa vaa).1 parsed
  obtain ⟨bodyBytes, bodyIs, hashIs⟩ := WireFormat.parseEncodedVaaText_some_body_bytes wireParsed
  have parsedVaa : ∃ wireEncoded, WireFormat.parseVAA keccak wireEncoded = some wireVaa := by
    unfold WireFormat.parseEncodedVaaText at wireParsed
    cases encoded : WireFormat.EncodedVaa.parseHexText encodedVaa.hexText.toList with
    | none => rw [encoded] at wireParsed; cases wireParsed
    | some wireEncoded => rw [encoded] at wireParsed; exact ⟨wireEncoded, wireParsed⟩
  obtain ⟨_, parsedVaa⟩ := parsedVaa
  obtain ⟨bodyParsed, _⟩ := WireFormat.parseVAA_some_parses_body parsedVaa
  refine ⟨bodyBytes, by simp [vaaOfWire, bodyIs], by simp [vaaOfWire, signedDigestOfBody, hashIs], ?_⟩
  rw [bodyIs] at bodyParsed
  simp [vaaBodyFieldsOf, bodyParsed, bodyFieldsOfVaa, vaaOfWire, WireFormat.wireVaaBodyFieldsOf]

/-! ### Widths -/

theorem damlParseVAA_ok_timestamp_fits (keccak : WireFormat.Keccak256) (encodedVaa : EncodedVaa) (vaa : VAA)
    (parsed : (damlWireFormatParsers keccak).parseVAA encodedVaa = .ok vaa) :
    0 ≤ vaa.timestamp ∧ vaa.timestamp ≤ 4294967295 := by
  obtain ⟨bodyBytes, _, _, bodyParsed⟩ := damlParseVAA_ok_binds_fields_to_signed_body keccak encodedVaa vaa parsed
  simp only [vaaBodyFieldsOf, Option.map_eq_some_iff] at bodyParsed
  obtain ⟨fields, fieldsParsed, sameFields⟩ := bodyParsed
  have fits := WireFormat.parseVaaBodyFields_timestamp_fits fieldsParsed
  have sameTimestamp : fields.timestamp = vaa.timestamp := congrArg VaaBodyFields.timestamp sameFields
  omega

theorem damlParseGovernance_ok_fits_widths (keccak : WireFormat.Keccak256) (payload : MessagePayload)
    (action : GovernanceAction) (parsed : (damlWireFormatParsers keccak).parseGovernance payload = .ok action) :
    match action with
    | .guardianSetUpgrade _ newIndex _ => 0 ≤ newIndex ∧ newIndex ≤ 4294967295
    | .setMessageFee _ fee => 0 ≤ fee
    | .transferFees _ amount _ => 0 ≤ amount
    | .contractUpgrade _ _ => True := by
  obtain ⟨wireAction, wireParsed, rfl⟩ := (damlParseGovernance_ok_iff keccak payload action).1 parsed
  have fits := WireFormat.parseGovernance_some_fits_widths wireParsed
  cases wireAction with
  | guardianSetUpgrade chain newIndex newKeys =>
    simp only [WireFormat.GovernanceActionFieldsFitWidths] at fits
    simp only [governanceActionOfWire]
    omega
  | setMessageFee chain fee => exact fits
  | transferFees chain amount recipient => exact fits
  | contractUpgrade chain newContract => trivial

end VaaGovernance
