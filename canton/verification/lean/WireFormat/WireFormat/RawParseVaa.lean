import WireFormat.Hex
import WireFormat.GoVaa
import WireFormat.DamlVaa
import WireFormat.VaaTheorems

/-!
# Raw `parseVAA` on any text (D-2)

`parseVAA` has no constructor check of its own. On any text it equals the ledger parse
(`parseEncodedVaaText`) of the text's even-length prefix: `byteLength` floors, so one trailing
character of odd-length text is dropped; every other character must be lowercase hex.
`checkVaaSubmissionIsWellFormed`, which the four core VAA choices run first, makes the parse canonical.
-/

set_option linter.deprecated false

namespace WireFormat

/-- The longest even-length prefix: the characters `sliceBytes` and `byteLength` can reach. -/
def evenLengthPrefix (text : List Char) : List Char := text.take (2 * (text.length / 2))

/-- Daml `checkVaaSubmissionIsWellFormed` (`checkHexValueIsWellFormed` at `EncodedVaa`). -/
def checkVaaSubmissionIsWellFormed (encodedVaa : EncodedVaa) : Bool :=
  decide (EncodedVaa.parseHexText encodedVaa.hexText = some encodedVaa)

----------------------------------------------------------------------
-- parseVAA reads only the even-length prefix
----------------------------------------------------------------------

theorem length_evenLengthPrefix (text : List Char) : (evenLengthPrefix text).length = 2 * (text.length / 2) := by
  simp only [evenLengthPrefix, List.length_take]; omega

theorem sliceBytes_evenLengthPrefix (startByte lengthBytes : Int) (text : List Char) :
    sliceBytes startByte lengthBytes ⟨evenLengthPrefix text⟩ = sliceBytes startByte lengthBytes ⟨text⟩ := by
  unfold sliceBytes
  simp only [length_evenLengthPrefix]
  by_cases negative : startByte < 0 ∨ lengthBytes < 0
  · rw [if_pos negative, if_pos negative]
  rw [if_neg negative, if_neg negative]
  by_cases short : (text.length : Int) < (startByte + lengthBytes) * 2
  · rw [if_pos (by omega), if_pos short]
  · rw [if_neg (by omega), if_neg short]
    simp only [textSubstring, evenLengthPrefix, List.drop_take, List.take_take]
    congr 3
    omega

theorem byteLength_evenLengthPrefix (text : List Char) :
    byteLength ⟨evenLengthPrefix text⟩ = byteLength ⟨text⟩ := by
  simp only [byteLength, length_evenLengthPrefix]; omega

/-- `parseVAA` reads its input only through `sliceBytes` and `byteLength`. -/
theorem parseVAA_eq_of_same_slices (keccak : Keccak256) {left right : List Char}
    (sameSlices : ∀ startByte lengthBytes, sliceBytes startByte lengthBytes ⟨left⟩ = sliceBytes startByte lengthBytes ⟨right⟩)
    (sameByteLength : byteLength ⟨left⟩ = byteLength ⟨right⟩) :
    parseVAA keccak ⟨left⟩ = parseVAA keccak ⟨right⟩ := by
  have sameSignatureParse : parseSignatureAt ⟨left⟩ = parseSignatureAt ⟨right⟩ := by
    funext offset signaturePosition
    simp only [parseSignatureAt, sameSlices]
  simp only [parseVAA, parseSignatures, sameSignatureParse, sliceFrom, sameSlices, sameByteLength]

/-- D-2: raw `parseVAA` ignores the last character of odd-length text. -/
theorem parseVAA_eq_parseVAA_evenLengthPrefix (keccak : Keccak256) (text : List Char) :
    parseVAA keccak ⟨text⟩ = parseVAA keccak ⟨evenLengthPrefix text⟩ :=
  parseVAA_eq_of_same_slices keccak (fun startByte lengthBytes => (sliceBytes_evenLengthPrefix startByte lengthBytes text).symm)
    (byteLength_evenLengthPrefix text).symm

----------------------------------------------------------------------
-- Every field parser accepts only lowercase hex
----------------------------------------------------------------------

theorem isLowercaseHexDigit_of_hexDigitValue {codePoint : Char} {digit : Int}
    (valued : hexDigitValue codePoint = some digit) : isLowercaseHexDigit codePoint = true := by
  unfold hexDigitValue at valued
  simp only [isLowercaseHexDigit, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq]
  split at valued
  · omega
  · split at valued
    · omega
    · cases valued

theorem checkIsLowercaseHex_of_foldlM_accumulateHexDigit {hexText : List Char} {start value : Int}
    (folded : hexText.foldlM accumulateHexDigit start = some value) : checkIsLowercaseHex hexText = true := by
  induction hexText generalizing start with
  | nil => rfl
  | cons first rest ih =>
    simp only [List.foldlM, bind, Option.bind_eq_some_iff] at folded
    obtain ⟨next, firstStep, restFolded⟩ := folded
    simp only [accumulateHexDigit, Option.map_eq_some_iff] at firstStep
    obtain ⟨digit, digitValued, _⟩ := firstStep
    simp only [checkIsLowercaseHex, List.all_cons, Bool.and_eq_true]
    exact ⟨isLowercaseHexDigit_of_hexDigitValue digitValued, ih restFolded⟩

theorem checkIsLowercaseHex_of_bytesToInt {hexBytes : HexBytes} {value : Int}
    (converted : bytesToInt hexBytes = some value) : checkIsLowercaseHex hexBytes.hexText = true := by
  unfold bytesToInt tryBytesToInt at converted
  split at converted
  · rename_i result resultIs
    split at resultIs
    · cases resultIs
    · simp only at resultIs
      split at resultIs
      · cases resultIs
      · cases resultIs
      · rw [Option.map_eq_some_iff] at resultIs
        obtain ⟨_, folded, _⟩ := resultIs
        exact checkIsLowercaseHex_of_foldlM_accumulateHexDigit folded
  · cases converted

theorem checkIsLowercaseHex_of_parseLowercaseHexBytes {hexText byteHex : List Char}
    (parsed : parseLowercaseHexBytes hexText = some byteHex) :
    checkIsLowercaseHex hexText = true ∧ hexText.length % 2 = 0 := by
  obtain ⟨_, isHex⟩ := exists_bytes_of_parseLowercaseHexBytes parsed
  rw [isHex, length_hexOfBytes]
  exact ⟨checkIsLowercaseHex_hexOfBytes _, by omega⟩

theorem parseLowercaseHexBytes_of_parseExactByteWidthHex {expectedBytes : Int} {hexText byteHex : List Char}
    (parsed : parseExactByteWidthHex expectedBytes hexText = some byteHex) :
    ∃ evenHex, parseLowercaseHexBytes hexText = some evenHex := by
  simp only [parseExactByteWidthHex, bind, Option.bind_eq_some_iff] at parsed
  obtain ⟨evenHex, evenParsed, _⟩ := parsed
  exact ⟨evenHex, evenParsed⟩

theorem checkIsLowercaseHex_of_parseExactByteWidthHex {expectedBytes : Int} {hexText byteHex : List Char}
    (parsed : parseExactByteWidthHex expectedBytes hexText = some byteHex) : checkIsLowercaseHex hexText = true := by
  obtain ⟨_, evenParsed⟩ := parseLowercaseHexBytes_of_parseExactByteWidthHex parsed
  exact (checkIsLowercaseHex_of_parseLowercaseHexBytes evenParsed).1

----------------------------------------------------------------------
-- Covering the text with checked slices
----------------------------------------------------------------------

theorem sliceBytes_some_text {startByte lengthBytes : Int} {hexText : List Char} {slice : HexBytes}
    (sliced : sliceBytes startByte lengthBytes ⟨hexText⟩ = some slice) :
    0 ≤ startByte ∧ 0 ≤ lengthBytes ∧ (startByte + lengthBytes) * 2 ≤ hexText.length ∧
      slice.hexText = (hexText.drop (2 * startByte.toNat)).take (2 * lengthBytes.toNat) := by
  unfold sliceBytes at sliced
  split at sliced
  · cases sliced
  · split at sliced
    · cases sliced
    · cases sliced
      rename_i notNegative notShort
      dsimp only at notShort
      refine ⟨by omega, by omega, by omega, ?_⟩
      simp only [textSubstring]
      congr 2 <;> omega

/-- A checked slice adjacent to a checked prefix extends the checked prefix. -/
theorem checkIsLowercaseHex_take_extend {hexText : List Char} {front extendedFront : Nat}
    {startByte lengthBytes : Int} {slice : HexBytes}
    (frontHex : checkIsLowercaseHex (hexText.take front) = true)
    (sliced : sliceBytes startByte lengthBytes ⟨hexText⟩ = some slice)
    (sliceHex : checkIsLowercaseHex slice.hexText = true)
    (adjacent : 2 * startByte = front) (extended : front + 2 * lengthBytes.toNat = extendedFront) :
    checkIsLowercaseHex (hexText.take extendedFront) = true := by
  obtain ⟨startNonNegative, _, _, sliceIs⟩ := sliceBytes_some_text sliced
  rw [sliceIs, show 2 * startByte.toNat = front by omega] at sliceHex
  rw [← extended, List.take_add]
  simp only [checkIsLowercaseHex, List.all_append, Bool.and_eq_true] at frontHex sliceHex ⊢
  exact ⟨frontHex, sliceHex⟩

theorem checkIsLowercaseHex_nil_take (hexText : List Char) : checkIsLowercaseHex (hexText.take 0) = true := by
  simp [checkIsLowercaseHex]

theorem forall_some_of_mapM_eq_some {α β : Type} {parse : α → Option β} :
    ∀ {items : List α} {results : List β}, items.mapM parse = some results →
      ∀ item ∈ items, ∃ result, parse item = some result
  | [], _, _, item, member => by cases member
  | first :: rest, results, mapped, item, member => by
    rw [List.mapM_cons] at mapped
    simp only [bind, Option.bind_eq_some_iff, pure, Option.some.injEq] at mapped
    obtain ⟨firstResult, firstParsed, restResults, restParsed, _⟩ := mapped
    rcases List.mem_cons.mp member with isFirst | inRest
    · exact ⟨firstResult, isFirst ▸ firstParsed⟩
    · exact forall_some_of_mapM_eq_some restParsed item inRest

/-- One parsed signature at position `signaturePosition` checks its 66 bytes. -/
theorem checkIsLowercaseHex_take_of_parseSignatureAt {hexText : List Char} {signaturePosition : Nat}
    {signature : Signature}
    (frontHex : checkIsLowercaseHex (hexText.take (12 + 132 * signaturePosition)) = true)
    (parsed : parseSignatureAt ⟨hexText⟩ 6 signaturePosition = some signature) :
    checkIsLowercaseHex (hexText.take (12 + 132 * (signaturePosition + 1))) = true := by
  simp only [parseSignatureAt, bind, Option.bind_eq_some_iff] at parsed
  obtain ⟨indexSlice, indexSliced, _, indexConverted, rSlice, rSliced, _, rParsed, sSlice, sSliced, _, sParsed,
    vSlice, vSliced, _, vConverted, _⟩ := parsed
  simp only [EcdsaSignatureR.parseHexText, EcdsaSignatureS.parseHexText, Option.map_eq_some_iff] at rParsed sParsed
  obtain ⟨_, rHex, _⟩ := rParsed
  obtain ⟨_, sHex, _⟩ := sParsed
  have afterIndex := checkIsLowercaseHex_take_extend frontHex indexSliced
    (checkIsLowercaseHex_of_bytesToInt indexConverted) (by simp [signatureBytes]; omega) rfl
  have afterR := checkIsLowercaseHex_take_extend afterIndex rSliced
    (checkIsLowercaseHex_of_parseExactByteWidthHex rHex) (by simp [signatureBytes]; omega) rfl
  have afterS := checkIsLowercaseHex_take_extend afterR sSliced
    (checkIsLowercaseHex_of_parseExactByteWidthHex sHex) (by simp [signatureBytes]; omega) rfl
  exact checkIsLowercaseHex_take_extend afterS vSliced
    (checkIsLowercaseHex_of_bytesToInt vConverted) (by simp [signatureBytes]; omega) (by simp; omega)

/-- On even-length text, raw `parseVAA` accepts only lowercase hex of at least 57 bytes. -/
theorem checkIsLowercaseHex_of_parseVAA {keccak : Keccak256} {hexText : List Char} {vaa : Vaa}
    (evenLength : hexText.length % 2 = 0) (parsed : parseVAA keccak ⟨hexText⟩ = some vaa) :
    checkIsLowercaseHex hexText = true ∧ 2 * 57 ≤ hexText.length := by
  simp only [parseVAA, bind, Option.bind_eq_some_iff] at parsed
  obtain ⟨_, versionSliced, _, versionConverted, afterVersion⟩ := parsed
  split at afterVersion
  · cases afterVersion
  simp only [Option.bind_eq_some_iff] at afterVersion
  obtain ⟨_, indexSliced, _, indexConverted, _, countSliced, count, countConverted,
    _, signaturesParsed, body, bodySliced,
    _, timestampSliced, _, timestampConverted, _, nonceSliced, _, nonceConverted,
    _, chainSliced, _, chainConverted, _, emitterSliced, _, emitterParsed,
    _, sequenceSliced, _, sequenceParsed, _, levelSliced, _, levelConverted,
    _, payloadSliced, _, payloadParsed, _⟩ := afterVersion
  -- Header: version, guardian set index, signature count.
  have afterVersionByte := checkIsLowercaseHex_take_extend (extendedFront := 2) (checkIsLowercaseHex_nil_take hexText)
    versionSliced (checkIsLowercaseHex_of_bytesToInt versionConverted) (by omega) (by omega)
  have afterIndex := checkIsLowercaseHex_take_extend (extendedFront := 10) afterVersionByte indexSliced
    (checkIsLowercaseHex_of_bytesToInt indexConverted) (by omega) (by omega)
  have afterCount := checkIsLowercaseHex_take_extend (extendedFront := 12) afterIndex countSliced
    (checkIsLowercaseHex_of_bytesToInt countConverted) (by omega) (by omega)
  -- Signatures.
  unfold sliceFrom at bodySliced
  obtain ⟨bodyStartNonNegative, _, _, bodyIs⟩ := sliceBytes_some_text bodySliced
  simp only [signatureBytes] at bodyStartNonNegative bodyIs
  unfold parseSignatures at signaturesParsed
  have signaturesChecked : ∀ position ≤ count.toNat,
      checkIsLowercaseHex (hexText.take (12 + 132 * position)) = true := by
    intro position
    induction position with
    | zero => intro _; simpa using afterCount
    | succ position ih =>
      intro inRange
      obtain ⟨_, signatureParsed⟩ := forall_some_of_mapM_eq_some signaturesParsed (position : Int)
        (by simp only [damlIntRange, List.mem_map, List.mem_range]; exact ⟨position, by omega, rfl⟩)
      exact checkIsLowercaseHex_take_of_parseSignatureAt (ih (by omega)) signatureParsed
  have headerChecked := signaturesChecked count.toNat (Nat.le_refl _)
  -- Body: every field slice, then the payload.
  cases body with
  | mk bodyText =>
  have bodyText_eq : bodyText = hexText.drop (12 + 132 * count.toNat) := by
    simp only at bodyIs
    rw [bodyIs, List.take_of_length_le (by simp [byteLength]; omega)]
    congr 1
    omega
  have bodyEven : bodyText.length % 2 = 0 := by rw [bodyText_eq, List.length_drop]; omega
  obtain ⟨_, emitterHex, _⟩ := Option.map_eq_some_iff.mp emitterParsed
  obtain ⟨_, sequenceHex, _⟩ := Option.map_eq_some_iff.mp sequenceParsed
  obtain ⟨_, payloadHex, _⟩ := Option.map_eq_some_iff.mp payloadParsed
  have afterTimestamp := checkIsLowercaseHex_take_extend (extendedFront := 8) (checkIsLowercaseHex_nil_take bodyText)
    timestampSliced (checkIsLowercaseHex_of_bytesToInt timestampConverted) (by omega) (by omega)
  have afterNonce := checkIsLowercaseHex_take_extend (extendedFront := 16) afterTimestamp nonceSliced
    (checkIsLowercaseHex_of_bytesToInt nonceConverted) (by omega) (by omega)
  have afterChain := checkIsLowercaseHex_take_extend (extendedFront := 20) afterNonce chainSliced
    (checkIsLowercaseHex_of_bytesToInt chainConverted) (by omega) (by omega)
  have afterEmitter := checkIsLowercaseHex_take_extend (extendedFront := 84) afterChain emitterSliced
    (checkIsLowercaseHex_of_parseExactByteWidthHex emitterHex) (by omega) (by omega)
  have afterSequence := checkIsLowercaseHex_take_extend (extendedFront := 100) afterEmitter sequenceSliced
    (checkIsLowercaseHex_of_parseExactByteWidthHex sequenceHex) (by omega) (by omega)
  have afterLevel := checkIsLowercaseHex_take_extend (extendedFront := 102) afterSequence levelSliced
    (checkIsLowercaseHex_of_bytesToInt levelConverted) (by omega) (by omega)
  obtain ⟨_, _, levelFits, _⟩ := sliceBytes_some_text levelSliced
  unfold sliceFrom at payloadSliced
  have bodyChecked := checkIsLowercaseHex_take_extend (extendedFront := bodyText.length) afterLevel payloadSliced
    (checkIsLowercaseHex_of_parseLowercaseHexBytes payloadHex).1 (by omega) (by simp [byteLength]; omega)
  rw [List.take_length] at bodyChecked
  rw [bodyText_eq] at bodyChecked levelFits
  simp only [List.length_drop] at levelFits
  refine ⟨?_, by omega⟩
  rw [← List.take_append_drop (12 + 132 * count.toNat) hexText]
  simp only [checkIsLowercaseHex, List.all_append, Bool.and_eq_true] at headerChecked bodyChecked ⊢
  exact ⟨headerChecked, bodyChecked⟩

----------------------------------------------------------------------
-- What raw parseVAA accepts
----------------------------------------------------------------------

theorem evenLengthPrefix_of_even {hexText : List Char} (evenLength : hexText.length % 2 = 0) :
    evenLengthPrefix hexText = hexText := by
  simp only [evenLengthPrefix]
  exact List.take_of_length_le (by omega)

theorem evenLengthPrefix_append_character {hexText : List Char} (evenLength : hexText.length % 2 = 0)
    (trailing : Char) : evenLengthPrefix (hexText ++ [trailing]) = hexText := by
  simp only [evenLengthPrefix, List.length_append, List.length_singleton]
  rw [List.take_append_of_le_length (by omega), List.take_of_length_le (by omega)]

theorem even_of_parseEncodedVaaText {keccak : Keccak256} {hexText : List Char} {vaa : Vaa}
    (parsed : parseEncodedVaaText keccak hexText = some vaa) : hexText.length % 2 = 0 := by
  unfold parseEncodedVaaText at parsed
  cases constructorResult : EncodedVaa.parseHexText hexText with
  | none => rw [constructorResult] at parsed; cases parsed
  | some encodedVaa =>
    have isHex := (hexOfBytes_decodeHex_of_encodedVaa constructorResult).1
    rw [← isHex, length_hexOfBytes]
    omega

/-- D-2: raw `parseVAA` on any text equals the ledger parse (constructor rule, then `parseVAA`) of the
text's even-length prefix. -/
theorem parseVAA_eq_parseEncodedVaaText_evenLengthPrefix (keccak : Keccak256) (hexText : List Char) :
    parseVAA keccak ⟨hexText⟩ = parseEncodedVaaText keccak (evenLengthPrefix hexText) := by
  rw [parseVAA_eq_parseVAA_evenLengthPrefix]
  have evenLength : (evenLengthPrefix hexText).length % 2 = 0 := by rw [length_evenLengthPrefix]; omega
  generalize evenLengthPrefix hexText = candidateText at evenLength ⊢
  unfold parseEncodedVaaText
  cases parsed : parseVAA keccak ⟨candidateText⟩ with
  | some vaa =>
    obtain ⟨isHex, longEnough⟩ := checkIsLowercaseHex_of_parseVAA evenLength parsed
    have constructorAccepts : EncodedVaa.parseHexText candidateText = some ⟨candidateText⟩ := by
      have isBytes := hexOfBytes_decodeHex isHex evenLength
      have byteCount := length_hexOfBytes (decodeHex candidateText)
      rw [isBytes] at byteCount
      rw [← isBytes, encodedVaa_parseHexText_hexOfBytes, if_pos (by simp only [minimumVaaLength]; omega)]
    rw [constructorAccepts, Option.bind_some, parsed]
  | none =>
    cases constructorResult : EncodedVaa.parseHexText candidateText with
    | none => rfl
    | some encodedVaa =>
      rw [(hexOfBytes_decodeHex_of_encodedVaa constructorResult).2, Option.bind_some, parsed]

/-- D-2: raw `parseVAA` accepts exactly a canonical VAA text, or one followed by one arbitrary character,
and returns the canonical text's record: same fields, same `body`, same `hash`. -/
theorem parseVAA_some_iff_canonical_text (keccak : Keccak256) (hexText : List Char) (vaa : Vaa) :
    parseVAA keccak ⟨hexText⟩ = some vaa ↔
      ∃ canonicalText, parseEncodedVaaText keccak canonicalText = some vaa ∧
        (hexText = canonicalText ∨ ∃ trailing : Char, hexText = canonicalText ++ [trailing]) := by
  rw [parseVAA_eq_parseEncodedVaaText_evenLengthPrefix]
  constructor
  · intro parsed
    refine ⟨evenLengthPrefix hexText, parsed, ?_⟩
    have split := List.take_append_drop (2 * (hexText.length / 2)) hexText
    have restLength : (hexText.drop (2 * (hexText.length / 2))).length ≤ 1 := by simp; omega
    match restIs : hexText.drop (2 * (hexText.length / 2)) with
    | [] => left; rw [restIs, List.append_nil] at split; exact split.symm
    | [trailing] => right; rw [restIs] at split; exact ⟨trailing, split.symm⟩
    | _ :: _ :: _ => rw [restIs] at restLength; simp at restLength
  · rintro ⟨canonicalText, parsed, rfl | ⟨trailing, rfl⟩⟩
    · rw [evenLengthPrefix_of_even (even_of_parseEncodedVaaText parsed)]; exact parsed
    · rw [evenLengthPrefix_append_character (even_of_parseEncodedVaaText parsed)]; exact parsed

/-- D-2: on even-length text, one trailing character changes nothing (same record, same `hash`). -/
theorem parseVAA_append_character {keccak : Keccak256} {hexText : List Char} (evenLength : hexText.length % 2 = 0)
    (trailing : Char) : parseVAA keccak ⟨hexText ++ [trailing]⟩ = parseVAA keccak ⟨hexText⟩ := by
  rw [parseVAA_eq_parseVAA_evenLengthPrefix keccak (hexText ++ [trailing]), evenLengthPrefix_append_character evenLength]

/-- D-2: raw `parseVAA` rejects text whose even-length prefix is not lowercase hex: uppercase digits,
a `0x` prefix, a non-hex character, or junk of two or more characters that is not lowercase hex. -/
theorem parseVAA_eq_none_of_not_lowercase_hex {keccak : Keccak256} {hexText : List Char}
    (notHex : checkIsLowercaseHex (evenLengthPrefix hexText) = false) : parseVAA keccak ⟨hexText⟩ = none := by
  rw [parseVAA_eq_parseEncodedVaaText_evenLengthPrefix]
  unfold parseEncodedVaaText
  cases constructorResult : EncodedVaa.parseHexText (evenLengthPrefix hexText) with
  | none => rfl
  | some encodedVaa =>
    have isHex := (hexOfBytes_decodeHex_of_encodedVaa constructorResult).1
    rw [← isHex, checkIsLowercaseHex_hexOfBytes] at notHex
    cases notHex

----------------------------------------------------------------------
-- Under checkVaaSubmissionIsWellFormed the parse is canonical
----------------------------------------------------------------------

/-- Under `checkVaaSubmissionIsWellFormed`, raw `parseVAA` is the ledger parse. -/
theorem parseVAA_eq_parseEncodedVaaText_of_wellFormed (keccak : Keccak256) {encodedVaa : EncodedVaa}
    (wellFormed : checkVaaSubmissionIsWellFormed encodedVaa = true) :
    parseVAA keccak encodedVaa = parseEncodedVaaText keccak encodedVaa.hexText := by
  simp only [checkVaaSubmissionIsWellFormed, decide_eq_true_eq] at wellFormed
  simp only [parseEncodedVaaText, wellFormed, Option.bind_some]

/-- P3(b) at the choices: under `checkVaaSubmissionIsWellFormed` the parsed record determines the text
(Go `Marshal` of its fields). -/
theorem parseVAA_canonical_of_wellFormed {keccak : Keccak256} {encodedVaa : EncodedVaa} {vaa : Vaa}
    (wellFormed : checkVaaSubmissionIsWellFormed encodedVaa = true) (parsed : parseVAA keccak encodedVaa = some vaa) :
    hexOfBytes (marshalVaa (goVaaOfDamlVaa vaa)) = encodedVaa.hexText := by
  rw [parseVAA_eq_parseEncodedVaaText_of_wellFormed keccak wellFormed] at parsed
  exact marshalVaa_goVaaOfDamlVaa_of_parseEncodedVaaText parsed

/-- P3(b) at the choices: two well-formed submissions that parse to one record are equal. -/
theorem parseVAA_injective_of_wellFormed {keccak : Keccak256} {leftVaa rightVaa : EncodedVaa} {vaa : Vaa}
    (leftWellFormed : checkVaaSubmissionIsWellFormed leftVaa = true)
    (rightWellFormed : checkVaaSubmissionIsWellFormed rightVaa = true)
    (leftParsed : parseVAA keccak leftVaa = some vaa) (rightParsed : parseVAA keccak rightVaa = some vaa) :
    leftVaa = rightVaa := by
  have sameText := (parseVAA_canonical_of_wellFormed leftWellFormed leftParsed).symm.trans
    (parseVAA_canonical_of_wellFormed rightWellFormed rightParsed)
  cases leftVaa; cases rightVaa
  simp only at sameText
  rw [sameText]

#print axioms parseVAA_eq_parseVAA_evenLengthPrefix
#print axioms checkIsLowercaseHex_of_parseVAA
#print axioms parseVAA_eq_parseEncodedVaaText_evenLengthPrefix
#print axioms parseVAA_some_iff_canonical_text
#print axioms parseVAA_append_character
#print axioms parseVAA_eq_none_of_not_lowercase_hex
#print axioms parseVAA_eq_parseEncodedVaaText_of_wellFormed
#print axioms parseVAA_canonical_of_wellFormed
#print axioms parseVAA_injective_of_wellFormed

end WireFormat
