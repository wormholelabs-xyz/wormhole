import WireFormat.Hex
import WireFormat.GoVaa
import WireFormat.DamlVaa

/-!
# P3: Daml `parseVAA` against Go `Marshal` / `Unmarshal`

* `parseEncodedVaaText_hexOfBytes_eq_goUnmarshal`: on every byte string, Daml accepts exactly when Go
  `Unmarshal` accepts, with the same fields.
* `parseEncodedVaaText_marshalVaa`: round trip of a well-formed Go VAA.
* `marshalVaa_goVaaOfDamlVaa_of_parseEncodedVaaText`: canonicity; the parsed VAA determines its encoding.
* `parseEncodedVaaText_injective`: texts that parse to one VAA are equal.
* `parseEncodedVaaText_hash_is_double_keccak_of_body`: the digest is `keccak(keccak(body))` and the body is
  every byte after the signatures.
-/

set_option linter.deprecated false

namespace WireFormat

/-- The byte-layout condition under which Go `Unmarshal` succeeds. -/
def vaaLayoutFits (data : List Byte) : Prop :=
  minimumVaaLength ≤ data.length ∧ bigEndianValue (data.take 1) = 1 ∧
    minimumVaaLength + 66 * bigEndianValue ((data.drop 5).take 1) ≤ data.length

/-- The Go signature of a Daml `Signature`: `Signature = r ‖ s ‖ v`. -/
def goSignatureOfDaml (signature : Signature) : GoSignature where
  index := Fin.ofNat 256 signature.guardianIndex.toNat
  signature := decodeHex signature.r.hexText ++ decodeHex signature.s.hexText ++ [Fin.ofNat 256 signature.v.toNat]

/-- The Go `VAA` that carries the fields of a Daml `VAA`. -/
def goVaaOfDamlVaa (vaa : Vaa) : GoVaa where
  version := Fin.ofNat 256 vaa.version.toNat
  guardianSetIndex := vaa.guardianSetIndex.toNat
  signatures := vaa.signatures.map goSignatureOfDaml
  timestamp := vaa.timestamp.toNat
  nonce := vaa.nonce.toNat
  sequence := bigEndianValue (decodeHex vaa.sequence.hexText)
  consistencyLevel := Fin.ofNat 256 vaa.consistencyLevel.toNat
  emitterChain := vaa.emitterChain.toNat
  emitterAddress := decodeHex vaa.emitterAddress.hexText
  payload := decodeHex vaa.payload.hexText

----------------------------------------------------------------------
-- Inverse of the Daml view
----------------------------------------------------------------------

theorem finOfNat_val (byte : Byte) : Fin.ofNat 256 byte.val = byte := by
  apply Fin.ext; simp

theorem goSignatureOfDaml_damlSignatureOfGo (signature : GoSignature) (width : signature.signature.length = 65) :
    goSignatureOfDaml (damlSignatureOfGo signature) = signature := by
  simp only [goSignatureOfDaml, damlSignatureOfGo, decodeHex_hexOfBytes, Int.toNat_natCast, finOfNat_val]
  congr 1
  obtain ⟨index, bytes⟩ := signature
  simp only at width ⊢
  have lastByte : ∃ last, (bytes.drop 64).take 1 = [last] ∧ (bytes.drop 64) = [last] := by
    have : (bytes.drop 64).length = 1 := by simp [width]
    match h : bytes.drop 64, this with
    | [last], _ => exact ⟨last, rfl, rfl⟩
  obtain ⟨last, lastTake, lastDrop⟩ := lastByte
  have lastValue : bigEndianValue [last] = last.val := by simp [bigEndianValue]
  rw [lastTake, lastValue, finOfNat_val, ← lastDrop]
  have firstHalf : bytes.take 32 ++ (bytes.drop 32).take 32 = bytes.take 64 := by
    rw [show 64 = 32 + 32 by rfl, List.take_add]
  rw [firstHalf, List.take_append_drop]

theorem goVaaOfDamlVaa_damlVaaOfGo (keccak : Keccak256) (vaa : GoVaa) (wellFormed : vaa.WellFormed) :
    goVaaOfDamlVaa (damlVaaOfGo keccak vaa) = vaa := by
  have signaturesBack : (vaa.signatures.map damlSignatureOfGo).map goSignatureOfDaml = vaa.signatures := by
    rw [List.map_map]
    conv => rhs; rw [← List.map_id vaa.signatures]
    apply List.map_congr_left
    intro signature member
    exact goSignatureOfDaml_damlSignatureOfGo signature (wellFormed.signature_widths signature member)
  have sequenceBack : bigEndianValue (bigEndianBytes 8 vaa.sequence) = vaa.sequence := by
    rw [bigEndianValue_bigEndianBytes, Nat.mod_eq_of_lt wellFormed.sequence_fits]
  simp only [goVaaOfDamlVaa, damlVaaOfGo, Int.toNat_natCast, finOfNat_val, signaturesBack, decodeHex_hexOfBytes,
    sequenceBack]

----------------------------------------------------------------------
-- Daml success implies the layout fits
----------------------------------------------------------------------

theorem sliceBytes_hexOfBytes_some {startByte lengthBytes : Int} {bytes : List Byte} {slice : HexBytes}
    (startNonNegative : 0 ≤ startByte) (lengthNonNegative : 0 ≤ lengthBytes)
    (sliced : sliceBytes startByte lengthBytes ⟨hexOfBytes bytes⟩ = some slice) :
    startByte.toNat + lengthBytes.toNat ≤ bytes.length ∧
      slice = ⟨hexOfBytes ((bytes.drop startByte.toNat).take lengthBytes.toNat)⟩ := by
  rw [sliceBytes_hexOfBytes _ _ _ startNonNegative lengthNonNegative] at sliced
  split at sliced
  · cases sliced; exact ⟨by assumption, rfl⟩
  · cases sliced

theorem sliceFrom_hexOfBytes_some {startByte : Nat} {bytes : List Byte} {slice : HexBytes}
    (sliced : sliceFrom startByte ⟨hexOfBytes bytes⟩ = some slice) :
    startByte ≤ bytes.length ∧ slice = ⟨hexOfBytes (bytes.drop startByte)⟩ := by
  rw [sliceFrom_hexOfBytes] at sliced
  split at sliced
  · cases sliced; exact ⟨by assumption, rfl⟩
  · cases sliced

theorem bytesToInt_hexOfBytes_some {bytes : List Byte} {value : Int}
    (converted : bytesToInt ⟨hexOfBytes bytes⟩ = some value) : value = bigEndianValue bytes := by
  rw [bytesToInt_hexOfBytes] at converted
  split at converted
  · cases converted; rfl
  · cases converted

theorem encodedVaa_parseHexText_hexOfBytes (bytes : List Byte) :
    EncodedVaa.parseHexText (hexOfBytes bytes) =
      if minimumVaaLength ≤ bytes.length then some ⟨hexOfBytes bytes⟩ else none := by
  simp only [EncodedVaa.parseHexText, parseLowercaseHexBytes_hexOfBytes, bind, Option.bind, length_hexOfBytes,
    minimumEncodedVaaBytes]
  by_cases long : minimumVaaLength ≤ bytes.length
  · rw [if_pos long, if_pos (by simp only [minimumVaaLength] at long; omega)]
  · rw [if_neg long, if_neg (by simp only [minimumVaaLength] at long; omega)]

theorem vaaLayoutFits_of_parseVAA {keccak : Keccak256} {data : List Byte} {vaa : Vaa}
    (longEnough : minimumVaaLength ≤ data.length)
    (parsed : parseVAA keccak ⟨hexOfBytes data⟩ = some vaa) : vaaLayoutFits data := by
  simp only [parseVAA, bind, Option.bind_eq_some_iff] at parsed
  obtain ⟨versionSlice, versionSliced, version, versionConverted, afterVersion⟩ := parsed
  split at afterVersion
  · cases afterVersion
  rename_i versionIsOne
  simp only [Option.bind_eq_some_iff] at afterVersion
  obtain ⟨_, _, _, _, countSlice, countSliced, count, countConverted, _, _, body, bodySliced,
    _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, levelSlice, levelSliced, _⟩ := afterVersion
  obtain ⟨_, versionSliceIs⟩ := sliceBytes_hexOfBytes_some (by omega) (by omega) versionSliced
  rw [versionSliceIs] at versionConverted
  have versionValue := bytesToInt_hexOfBytes_some versionConverted
  obtain ⟨_, countSliceIs⟩ := sliceBytes_hexOfBytes_some (by omega) (by omega) countSliced
  rw [countSliceIs] at countConverted
  have countValue := bytesToInt_hexOfBytes_some countConverted
  simp only [show (1 : Int).toNat = 1 from rfl, show (0 : Int).toNat = 0 from rfl,
    show (5 : Int).toNat = 5 from rfl, List.drop_zero] at versionValue countValue
  have bodyStart : (6 + count * signatureBytes) =
      ((6 + 66 * bigEndianValue ((data.drop 5).take 1) : Nat) : Int) := by
    rw [countValue]; simp [signatureBytes]; omega
  rw [bodyStart] at bodySliced
  obtain ⟨bodyFits, bodyIs⟩ := sliceFrom_hexOfBytes_some bodySliced
  rw [bodyIs] at levelSliced
  obtain ⟨levelFits, _⟩ := sliceBytes_hexOfBytes_some (by omega) (by omega) levelSliced
  simp only [List.length_drop] at levelFits
  refine ⟨longEnough, ?_, ?_⟩
  · have : (bigEndianValue (data.take 1) : Int) = 1 := by
      have := versionIsOne; simp at this; omega
    omega
  · simp only [minimumVaaLength, show (50 : Int).toNat = 50 from rfl, show (1 : Int).toNat = 1 from rfl]
      at levelFits ⊢
    omega

----------------------------------------------------------------------
-- Go success when the layout fits
----------------------------------------------------------------------

theorem readSignatures_some_of_length (count : Nat) (reader : List Byte) (longEnough : 66 * count ≤ reader.length) :
    ∃ signatures, readSignatures count reader = some (signatures, reader.drop (66 * count)) := by
  induction count generalizing reader with
  | zero => exact ⟨[], rfl⟩
  | succ remaining ih =>
    cases reader with
    | nil => simp at longEnough
    | cons index afterIndex =>
      simp only [List.length_cons] at longEnough
      obtain ⟨rest, restRead⟩ := ih (afterIndex.drop 65) (by simp; omega)
      refine ⟨⟨index, afterIndex.take 65⟩ :: rest, ?_⟩
      simp only [readSignatures, readByte, readExactly, bind, Option.bind]
      rw [if_neg (by omega)]
      simp only [restRead, List.drop_drop, pure]
      rw [show 66 * (remaining + 1) = (65 + 66 * remaining) + 1 by omega, List.drop_succ_cons]

theorem readExactly_of_length {count : Nat} {reader : List Byte} (longEnough : count ≤ reader.length) :
    readExactly count reader = some (reader.take count, reader.drop count) := by
  simp only [readExactly]
  rw [if_neg (by omega)]

theorem unmarshalBody_some_of_length (reader : List Byte) (header : GoVaa) (longEnough : 51 ≤ reader.length) :
    ∃ vaa, unmarshalBody reader header = some vaa := by
  have levelExists : ∃ level rest, List.drop 50 reader = level :: rest := by
    match h : List.drop 50 reader with
    | [] => have := congrArg List.length h; simp at this; omega
    | level :: rest => exact ⟨level, rest, rfl⟩
  obtain ⟨level, rest, levelDrop⟩ := levelExists
  simp (disch := ((try simp only [List.length_drop]); omega)) only [unmarshalBody, bind, readExactly_of_length,
    Option.bind_some, List.drop_drop]
  simp only [show 4 + 4 + 2 + 32 + 8 = 50 by rfl, levelDrop, List.take_succ_cons, List.take_zero,
    List.head?_cons, Option.bind_some]
  exact ⟨_, rfl⟩

theorem goUnmarshal_some_of_vaaLayoutFits {data : List Byte} (fits : vaaLayoutFits data) :
    ∃ vaa, goUnmarshal data = some vaa := by
  obtain ⟨longEnough, versionIsOne, signaturesFit⟩ := fits
  match data, longEnough, versionIsOne, signaturesFit with
  | version :: rest, longEnough, versionIsOne, signaturesFit =>
    simp only [List.take_succ_cons, List.take_zero, bigEndianValue, List.foldl_cons, List.foldl_nil,
      Nat.zero_mul, Nat.zero_add] at versionIsOne
    simp only [List.length_cons, minimumVaaLength] at longEnough signaturesFit
    match rest, longEnough, signaturesFit with
    | i0 :: i1 :: i2 :: i3 :: count :: afterCount, longEnough, signaturesFit =>
      simp only [List.drop_succ_cons, List.drop_zero, List.take_succ_cons, List.take_zero, bigEndianValue,
        List.foldl_cons, List.foldl_nil, Nat.zero_mul, Nat.zero_add, List.length_cons] at signaturesFit longEnough
      obtain ⟨signatures, signaturesRead⟩ := readSignatures_some_of_length count.val afterCount (by omega)
      obtain ⟨vaa, bodyRead⟩ := unmarshalBody_some_of_length (afterCount.drop (66 * count.val))
        { version := version
          guardianSetIndex := bigEndianValue [i0, i1, i2, i3]
          signatures := signatures
          timestamp := 0, nonce := 0, sequence := 0, consistencyLevel := 0, emitterChain := 0
          emitterAddress := [], payload := [] } (by simp; omega)
      refine ⟨vaa, ?_⟩
      unfold goUnmarshal
      rw [if_neg (by simp [minimumVaaLength]; omega)]
      simp only [versionIsOne, supportedVaaVersion, ne_eq, not_true_eq_false, if_false, readExactly, readByte,
        List.length_cons, bind, Option.bind]
      rw [if_neg (by omega)]
      simp only [List.take_succ_cons, List.take_zero, List.drop_succ_cons, List.drop_zero]
      rw [signaturesRead]
      exact bodyRead

----------------------------------------------------------------------
-- Top theorems
----------------------------------------------------------------------

theorem length_marshalVaa (vaa : GoVaa) (wellFormed : vaa.WellFormed) :
    (marshalVaa vaa).length = 57 + 66 * vaa.signatures.length + vaa.payload.length := by
  have signatureRegionLength := length_flatMap_marshalSignature wellFormed.signature_widths
  have bodyLength := length_serializeBody vaa wellFormed
  simp only [marshalVaa, List.length_append, List.length_singleton, length_bigEndianBytes,
    signatureRegionLength, bodyLength]
  omega

/-- P3(a) round trip: a well-formed Go VAA, marshalled and hex-encoded, parses to its own fields;
`body` is the marshalled body and `hash` is `keccak(keccak(body))`. -/
theorem parseEncodedVaaText_marshalVaa (keccak : Keccak256) (vaa : GoVaa) (wellFormed : vaa.WellFormed) :
    parseEncodedVaaText keccak (hexOfBytes (marshalVaa vaa)) = some (damlVaaOfGo keccak vaa) := by
  unfold parseEncodedVaaText
  rw [encodedVaa_parseHexText_hexOfBytes, if_pos (by rw [length_marshalVaa vaa wellFormed, minimumVaaLength]; omega)]
  exact parseVAA_marshalVaa keccak vaa wellFormed

/-- P3(c): on every byte string, Daml accepts exactly when Go `Unmarshal` accepts, with the same fields. -/
theorem parseEncodedVaaText_hexOfBytes_eq_goUnmarshal (keccak : Keccak256) (data : List Byte) :
    parseEncodedVaaText keccak (hexOfBytes data) = (goUnmarshal data).map (damlVaaOfGo keccak) := by
  cases goResult : goUnmarshal data with
  | some goVaa =>
    obtain ⟨marshalled, wellFormed⟩ := goUnmarshal_some_marshal goResult
    rw [← marshalled, Option.map_some]
    exact parseEncodedVaaText_marshalVaa keccak goVaa wellFormed
  | none =>
    rw [Option.map_none]
    cases damlResult : parseEncodedVaaText keccak (hexOfBytes data) with
    | none => rfl
    | some damlVaa =>
      unfold parseEncodedVaaText at damlResult
      rw [encodedVaa_parseHexText_hexOfBytes] at damlResult
      split at damlResult
      · rename_i longEnough
        obtain ⟨_, goAccepts⟩ := goUnmarshal_some_of_vaaLayoutFits
          (vaaLayoutFits_of_parseVAA longEnough damlResult)
        rw [goResult] at goAccepts
        cases goAccepts
      · cases damlResult

/-- P3(a), Go side: `Unmarshal` inverts `Marshal` on well-formed VAAs. -/
theorem goUnmarshal_marshalVaa (vaa : GoVaa) (wellFormed : vaa.WellFormed) :
    goUnmarshal (marshalVaa vaa) = some vaa := by
  let keccak : Keccak256 := ⟨fun _ => List.replicate 32 0, fun _ => by simp⟩
  have agreement := parseEncodedVaaText_hexOfBytes_eq_goUnmarshal keccak (marshalVaa vaa)
  rw [parseEncodedVaaText_marshalVaa keccak vaa wellFormed] at agreement
  cases goResult : goUnmarshal (marshalVaa vaa) with
  | none => rw [goResult] at agreement; cases agreement
  | some parsed =>
    rw [goResult, Option.map_some, Option.some.injEq] at agreement
    obtain ⟨_, parsedWellFormed⟩ := goUnmarshal_some_marshal goResult
    rw [← goVaaOfDamlVaa_damlVaaOfGo keccak parsed parsedWellFormed, ← agreement,
      goVaaOfDamlVaa_damlVaaOfGo keccak vaa wellFormed]

/-- Text accepted by the `EncodedVaa` constructor is the hex of its decoding. -/
theorem hexOfBytes_decodeHex_of_encodedVaa {hexText : List Char} {encodedVaa : EncodedVaa}
    (parsed : EncodedVaa.parseHexText hexText = some encodedVaa) :
    hexOfBytes (decodeHex hexText) = hexText ∧ encodedVaa = ⟨hexText⟩ := by
  simp only [EncodedVaa.parseHexText, bind, Option.bind] at parsed
  split at parsed
  · cases parsed
  · rename_i byteHex byteHexParsed
    obtain ⟨sameText, isHexOfBytes⟩ := exists_bytes_of_parseLowercaseHexBytes byteHexParsed
    simp only at parsed
    split at parsed
    · cases parsed; exact ⟨isHexOfBytes.symm, by rw [sameText]⟩
    · cases parsed

/-- P3(c) on text: Daml accepts text exactly when it is lowercase hex of bytes that Go `Unmarshal` accepts. -/
theorem parseEncodedVaaText_eq_goUnmarshal_decodeHex (keccak : Keccak256) (hexText : List Char) :
    parseEncodedVaaText keccak hexText =
      if hexOfBytes (decodeHex hexText) = hexText
        then (goUnmarshal (decodeHex hexText)).map (damlVaaOfGo keccak) else none := by
  split
  · rename_i isHex
    conv => lhs; rw [← isHex]
    exact parseEncodedVaaText_hexOfBytes_eq_goUnmarshal keccak _
  · rename_i notHex
    cases parsed : parseEncodedVaaText keccak hexText with
    | none => rfl
    | some vaa =>
      unfold parseEncodedVaaText at parsed
      cases encoded : EncodedVaa.parseHexText hexText with
      | none => rw [encoded] at parsed; cases parsed
      | some encodedVaa => exact absurd (hexOfBytes_decodeHex_of_encodedVaa encoded).1 notHex

/-- P3(b) canonicity: the parsed VAA determines its encoded text exactly (Go `Marshal` of its fields). -/
theorem marshalVaa_goVaaOfDamlVaa_of_parseEncodedVaaText {keccak : Keccak256} {hexText : List Char} {vaa : Vaa}
    (parsed : parseEncodedVaaText keccak hexText = some vaa) :
    hexOfBytes (marshalVaa (goVaaOfDamlVaa vaa)) = hexText := by
  rw [parseEncodedVaaText_eq_goUnmarshal_decodeHex] at parsed
  split at parsed
  · rename_i isHex
    rw [Option.map_eq_some_iff] at parsed
    obtain ⟨goVaa, goResult, sameVaa⟩ := parsed
    obtain ⟨marshalled, wellFormed⟩ := goUnmarshal_some_marshal goResult
    rw [← sameVaa, goVaaOfDamlVaa_damlVaaOfGo keccak goVaa wellFormed, marshalled, isHex]
  · cases parsed

/-- P3(b): texts that parse to one VAA are equal. -/
theorem parseEncodedVaaText_injective {keccak : Keccak256} {leftText rightText : List Char} {vaa : Vaa}
    (leftParsed : parseEncodedVaaText keccak leftText = some vaa)
    (rightParsed : parseEncodedVaaText keccak rightText = some vaa) : leftText = rightText := by
  rw [← marshalVaa_goVaaOfDamlVaa_of_parseEncodedVaaText leftParsed,
    marshalVaa_goVaaOfDamlVaa_of_parseEncodedVaaText rightParsed]

/-- P3 digest: `hash = keccak(keccak(body))`, and `body` is exactly the text after the header and signatures. -/
theorem parseEncodedVaaText_hash_is_double_keccak_of_body {keccak : Keccak256} {hexText : List Char} {vaa : Vaa}
    (parsed : parseEncodedVaaText keccak hexText = some vaa) :
    vaa.hash.hexText = hexOfBytes (keccak.hashBytes (keccak.hashBytes (decodeHex vaa.body.hexText))) ∧
      hexText = hexText.take (2 * (6 + 66 * vaa.signatures.length)) ++ vaa.body.hexText ∧
      vaa.body.hexText = hexText.drop (2 * (6 + 66 * vaa.signatures.length)) := by
  rw [parseEncodedVaaText_eq_goUnmarshal_decodeHex] at parsed
  split at parsed
  · rename_i isHex
    rw [Option.map_eq_some_iff] at parsed
    obtain ⟨goVaa, goResult, sameVaa⟩ := parsed
    obtain ⟨marshalled, wellFormed⟩ := goUnmarshal_some_marshal goResult
    subst sameVaa
    have bodyDrop : (marshalVaa goVaa).drop (6 + 66 * goVaa.signatures.length) = serializeBody goVaa := by
      have signatureRegionLength := length_flatMap_marshalSignature wellFormed.signature_widths
      simp only [marshalVaa, List.append_assoc]
      rw [show 6 + 66 * goVaa.signatures.length = 1 + (4 + (1 + 66 * goVaa.signatures.length)) by omega,
        ← List.drop_drop, List.drop_left' (by simp), ← List.drop_drop, List.drop_left' (by simp),
        ← List.drop_drop, List.drop_left' (by simp), List.drop_left' signatureRegionLength]
    have bodyText : (damlVaaOfGo keccak goVaa).body.hexText =
        hexText.drop (2 * (6 + 66 * (damlVaaOfGo keccak goVaa).signatures.length)) := by
      simp only [damlVaaOfGo, List.length_map]
      rw [← isHex, ← marshalled, drop_hexOfBytes, bodyDrop]
    refine ⟨?_, ?_, bodyText⟩
    · simp [damlVaaOfGo, goSigningDigest, decodeHex_hexOfBytes]
    · rw [bodyText, List.take_append_drop]
  · cases parsed

#print axioms parseVAA_marshalVaa
#print axioms parseEncodedVaaText_marshalVaa
#print axioms parseEncodedVaaText_hexOfBytes_eq_goUnmarshal
#print axioms parseEncodedVaaText_eq_goUnmarshal_decodeHex
#print axioms goUnmarshal_marshalVaa
#print axioms goUnmarshal_some_marshal
#print axioms marshalVaa_goVaaOfDamlVaa_of_parseEncodedVaaText
#print axioms parseEncodedVaaText_injective
#print axioms parseEncodedVaaText_hash_is_double_keccak_of_body
#print axioms sliceBytes_hexOfBytes
#print axioms sliceFrom_hexOfBytes
#print axioms bytesToInt_hexOfBytes
#print axioms hexOfBytes_decodeHex

end WireFormat
