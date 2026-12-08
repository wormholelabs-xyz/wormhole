import WireFormat.Hex
import WireFormat.GoVaa

/-!
# `Wormhole.Core.VAA`: `parseVAA`, `parseSignatures`, `vaaDigestOfBody`

Daml evaluation is strict and every `let` binding of `parseVAA` feeds a field of
the result record, so the result is `none` as soon as one binding aborts. The
error order does not change acceptance.
-/

set_option linter.deprecated false

namespace WireFormat

/-- Daml `Signature`. -/
structure Signature where
  guardianIndex : Int
  r : EcdsaSignatureR
  s : EcdsaSignatureS
  v : Int
  deriving DecidableEq, Repr

/-- Daml `VAA`. -/
structure Vaa where
  version : Int
  guardianSetIndex : Int
  signatures : List Signature
  timestamp : Int
  nonce : Int
  emitterChain : Int
  emitterAddress : EmitterAddress
  sequence : VaaSequence
  consistencyLevel : Int
  payload : MessagePayload
  body : HexBytes
  hash : VaaDigest
  deriving DecidableEq, Repr

/-- Daml `signatureBytes`. -/
def signatureBytes : Int := 66

/-- Daml `parseAt` (local to `parseSignatures`). -/
def parseSignatureAt (encoded : HexBytes) (offset : Int) (signaturePosition : Int) : Option Signature := do
  let signatureStart := offset + signaturePosition * signatureBytes
  let guardianIndex ← bytesToInt (← sliceBytes signatureStart 1 encoded)
  let r ← EcdsaSignatureR.parseHexText (← sliceBytes (signatureStart + 1) 32 encoded).hexText
  let s ← EcdsaSignatureS.parseHexText (← sliceBytes (signatureStart + 33) 32 encoded).hexText
  let v ← bytesToInt (← sliceBytes (signatureStart + 65) 1 encoded)
  pure { guardianIndex, r, s, v }

/-- Daml `[0 .. count - 1]` on `Int`. -/
def damlIntRange (count : Int) : List Int := (List.range count.toNat).map Int.ofNat

/-- Daml `parseSignatures` (`map` is strict: every element is evaluated). -/
def parseSignatures (encoded : HexBytes) (offset count : Int) : Option (List Signature) :=
  (damlIntRange count).mapM (parseSignatureAt encoded offset)

/-- Daml `vaaDigestOfBody`. -/
def vaaDigestOfBody (keccak : Keccak256) (body : HexBytes) : Option VaaDigest := do
  let innerDigest ← keccak256Bytes keccak body
  let outerDigest ← keccak256Bytes keccak innerDigest
  VaaDigest.parseHexText outerDigest.hexText

/-- Daml `parseVAA`. -/
def parseVAA (keccak : Keccak256) (encodedVaa : EncodedVaa) : Option Vaa := do
  let encoded : HexBytes := ⟨encodedVaa.hexText⟩
  let version ← bytesToInt (← sliceBytes 0 1 encoded)
  if version ≠ 1 then none else do
  let guardianSetIndex ← bytesToInt (← sliceBytes 1 4 encoded)
  let signatureCount ← bytesToInt (← sliceBytes 5 1 encoded)
  let signatures ← parseSignatures encoded 6 signatureCount
  let bodyStart := 6 + signatureCount * signatureBytes
  let body ← sliceFrom bodyStart encoded
  let timestamp ← bytesToInt (← sliceBytes 0 4 body)
  let nonce ← bytesToInt (← sliceBytes 4 4 body)
  let emitterChain ← bytesToInt (← sliceBytes 8 2 body)
  let emitterAddress ← EmitterAddress.parseHexText (← sliceBytes 10 32 body).hexText
  let sequence ← VaaSequence.parseHexText (← sliceBytes 42 8 body).hexText
  let consistencyLevel ← bytesToInt (← sliceBytes 50 1 body)
  let payload ← MessagePayload.parseHexText (← sliceFrom 51 body).hexText
  let hash ← vaaDigestOfBody keccak body
  pure { version, guardianSetIndex, signatures, timestamp, nonce, emitterChain, emitterAddress, sequence,
         consistencyLevel, payload, body, hash }

/-- The ledger entry point: the `EncodedVaa` constructor rule (re-checked by
`checkVaaSubmissionIsWellFormed`), then `parseVAA`. -/
def parseEncodedVaaText (keccak : Keccak256) (hexText : List Char) : Option Vaa :=
  (EncodedVaa.parseHexText hexText).bind (parseVAA keccak)

----------------------------------------------------------------------
-- The Daml view of a Go VAA
----------------------------------------------------------------------

/-- Go `SigningDigest`: `doubleKeccak(serializeBody())`. -/
def goSigningDigest (keccak : Keccak256) (vaa : GoVaa) : List Byte :=
  keccak.hashBytes (keccak.hashBytes (serializeBody vaa))

/-- The Daml `Signature` of a Go signature: `r = sig[0:32]`, `s = sig[32:64]`, `v = sig[64]`. -/
def damlSignatureOfGo (signature : GoSignature) : Signature where
  guardianIndex := signature.index.val
  r := ⟨hexOfBytes (signature.signature.take 32)⟩
  s := ⟨hexOfBytes ((signature.signature.drop 32).take 32)⟩
  v := bigEndianValue ((signature.signature.drop 64).take 1)

/-- The Daml `VAA` that carries the fields of a Go `VAA`. -/
def damlVaaOfGo (keccak : Keccak256) (vaa : GoVaa) : Vaa where
  version := vaa.version.val
  guardianSetIndex := vaa.guardianSetIndex
  signatures := vaa.signatures.map damlSignatureOfGo
  timestamp := vaa.timestamp
  nonce := vaa.nonce
  emitterChain := vaa.emitterChain
  emitterAddress := ⟨hexOfBytes vaa.emitterAddress⟩
  sequence := ⟨hexOfBytes (bigEndianBytes 8 vaa.sequence)⟩
  consistencyLevel := vaa.consistencyLevel.val
  payload := ⟨hexOfBytes vaa.payload⟩
  body := ⟨hexOfBytes (serializeBody vaa)⟩
  hash := ⟨hexOfBytes (goSigningDigest keccak vaa)⟩

----------------------------------------------------------------------
-- Slicing lemmas
----------------------------------------------------------------------

theorem sliceBytes_hexOfBytes_inRange {startByte lengthBytes : Int} {bytes : List Byte}
    (startNonNegative : 0 ≤ startByte) (lengthNonNegative : 0 ≤ lengthBytes)
    (inRange : startByte.toNat + lengthBytes.toNat ≤ bytes.length) :
    sliceBytes startByte lengthBytes ⟨hexOfBytes bytes⟩ =
      some ⟨hexOfBytes ((bytes.drop startByte.toNat).take lengthBytes.toNat)⟩ := by
  rw [sliceBytes_hexOfBytes _ _ _ startNonNegative lengthNonNegative, if_pos inRange]

theorem take_drop_of_drop_eq_append {data front back : List Byte} {start offset count : Nat}
    (dropped : data.drop start = front ++ back) (fits : offset + count ≤ front.length) :
    (data.drop (start + offset)).take count = (front.drop offset).take count := by
  rw [← List.drop_drop, dropped, List.drop_append_of_le_length (by omega),
    List.take_append_of_le_length (by simp; omega)]

theorem drop_drop_of_drop_eq_append {data front back : List Byte} {start : Nat}
    (dropped : data.drop start = front ++ back) : data.drop (start + front.length) = back := by
  rw [← List.drop_drop, dropped, List.drop_left' rfl]

theorem length_flatMap_marshalSignature {signatures : List GoSignature}
    (widths : ∀ signature ∈ signatures, signature.signature.length = 65) :
    (signatures.flatMap marshalSignature).length = 66 * signatures.length := by
  induction signatures with
  | nil => rfl
  | cons first rest ih =>
    simp only [List.flatMap_cons, List.length_append, marshalSignature, List.length_cons, List.mem_cons] at *
    rw [ih (fun signature member => widths signature (Or.inr member)), widths first (Or.inl rfl)]
    omega

theorem bytesToInt_single (byte : Byte) : bytesToInt ⟨hexOfBytes [byte]⟩ = some (byte.val : Int) := by
  rw [bytesToInt_hexOfBytes, if_pos]
  · simp [bigEndianValue]
  · simp [bigEndianValue]; omega

theorem bytesToInt_bigEndianBytes (widthBytes value : Nat) (narrow : widthBytes ≤ 4)
    (fits : value < 256 ^ widthBytes) :
    bytesToInt ⟨hexOfBytes (bigEndianBytes widthBytes value)⟩ = some (value : Int) := by
  have power : 256 ^ widthBytes ≤ 256 ^ 4 := Nat.pow_le_pow_right (by omega) narrow
  rw [bytesToInt_hexOfBytes, bigEndianValue_bigEndianBytes, Nat.mod_eq_of_lt fits, if_pos]
  simp only [length_bigEndianBytes]
  omega

/-- Signature `position` of the region read by `parseSignatures`. -/
theorem parseSignatureAt_of_region (data back : List Byte) (offset : Nat) (signature : GoSignature)
    (width : signature.signature.length = 65)
    (dropped : data.drop offset = marshalSignature signature ++ back) :
    parseSignatureAt ⟨hexOfBytes data⟩ offset 0 = some (damlSignatureOfGo signature) := by
  have frontLength : (marshalSignature signature).length = 66 := by simp [marshalSignature, width]
  have dataLength : offset + 66 ≤ data.length := by
    have := congrArg List.length dropped
    simp only [List.length_drop, List.length_append, frontLength] at this
    omega
  have indexSlice : sliceBytes (offset + 0 * signatureBytes) 1 ⟨hexOfBytes data⟩ =
      some ⟨hexOfBytes [signature.index]⟩ := by
    rw [sliceBytes_hexOfBytes_inRange (by omega) (by omega) (by simp [signatureBytes]; omega)]
    have := take_drop_of_drop_eq_append (offset := 0) (count := 1) dropped (by omega)
    simp only [signatureBytes, Int.zero_mul, Int.add_zero, Int.toNat_natCast, Nat.add_zero] at this ⊢
    simp [this, marshalSignature]
  have rSlice : sliceBytes (offset + 0 * signatureBytes + 1) 32 ⟨hexOfBytes data⟩ =
      some ⟨hexOfBytes (signature.signature.take 32)⟩ := by
    rw [sliceBytes_hexOfBytes_inRange (by omega) (by omega) (by simp [signatureBytes]; omega)]
    have := take_drop_of_drop_eq_append (offset := 1) (count := 32) dropped (by omega)
    have startNat : (↑offset + 0 * signatureBytes + 1 : Int).toNat = offset + 1 := by
      simp [signatureBytes]; try omega
    rw [startNat, show (32 : Int).toNat = 32 from rfl, this]
    simp [marshalSignature]
  have sSlice : sliceBytes (offset + 0 * signatureBytes + 33) 32 ⟨hexOfBytes data⟩ =
      some ⟨hexOfBytes ((signature.signature.drop 32).take 32)⟩ := by
    rw [sliceBytes_hexOfBytes_inRange (by omega) (by omega) (by simp [signatureBytes]; omega)]
    have := take_drop_of_drop_eq_append (offset := 33) (count := 32) dropped (by omega)
    have startNat : (↑offset + 0 * signatureBytes + 33 : Int).toNat = offset + 33 := by
      simp [signatureBytes]; try omega
    rw [startNat, show (32 : Int).toNat = 32 from rfl, this]
    simp [marshalSignature]
  have vSlice : sliceBytes (offset + 0 * signatureBytes + 65) 1 ⟨hexOfBytes data⟩ =
      some ⟨hexOfBytes ((signature.signature.drop 64).take 1)⟩ := by
    rw [sliceBytes_hexOfBytes_inRange (by omega) (by omega) (by simp [signatureBytes]; omega)]
    have := take_drop_of_drop_eq_append (offset := 65) (count := 1) dropped (by omega)
    have startNat : (↑offset + 0 * signatureBytes + 65 : Int).toNat = offset + 65 := by
      simp [signatureBytes]; try omega
    rw [startNat, show (1 : Int).toNat = 1 from rfl, this]
    simp [marshalSignature]
  have vValue : bytesToInt ⟨hexOfBytes ((signature.signature.drop 64).take 1)⟩ =
      some (bigEndianValue ((signature.signature.drop 64).take 1) : Int) := by
    rw [bytesToInt_hexOfBytes, if_pos]
    have : ((signature.signature.drop 64).take 1).length = 1 := by simp [width]
    have bound := bigEndianValue_lt ((signature.signature.drop 64).take 1)
    rw [this] at bound
    omega
  have rParse : EcdsaSignatureR.parseHexText (hexOfBytes (signature.signature.take 32)) =
      some ⟨hexOfBytes (signature.signature.take 32)⟩ := by
    simp [EcdsaSignatureR.parseHexText, parseExactByteWidthHex_hexOfBytes, width]
  have sParse : EcdsaSignatureS.parseHexText (hexOfBytes ((signature.signature.drop 32).take 32)) =
      some ⟨hexOfBytes ((signature.signature.drop 32).take 32)⟩ := by
    simp [EcdsaSignatureS.parseHexText, parseExactByteWidthHex_hexOfBytes, width]
  simp only [parseSignatureAt, indexSlice, rSlice, sSlice, vSlice, bind, Option.bind,
    bytesToInt_single, rParse, sParse, vValue, pure, damlSignatureOfGo]

theorem drop_flatMap_marshalSignature (signatures : List GoSignature) (count : Nat)
    (widths : ∀ signature ∈ signatures, signature.signature.length = 65) :
    (signatures.flatMap marshalSignature).drop (66 * count) = (signatures.drop count).flatMap marshalSignature := by
  induction signatures generalizing count with
  | nil => simp
  | cons first rest ih =>
    cases count with
    | zero => simp
    | succ count =>
      have firstLength : (marshalSignature first).length = 66 := by
        simp [marshalSignature, widths first (by simp)]
      rw [List.flatMap_cons, show 66 * (count + 1) = 66 + 66 * count by omega, ← List.drop_drop,
        List.drop_left' firstLength, ih count (fun signature member => widths signature (by simp [member]))]
      simp

theorem parseSignatureAt_shift (encoded : HexBytes) (offset : Nat) (position : Nat) :
    parseSignatureAt encoded (offset : Int) ((position + 1 : Nat) : Int) =
      parseSignatureAt encoded ((offset + 66 : Nat) : Int) (position : Int) := by
  have shift : (offset : Int) + ((position + 1 : Nat) : Int) * signatureBytes =
      ((offset + 66 : Nat) : Int) + (position : Int) * signatureBytes := by
    simp [signatureBytes]; omega
  simp only [parseSignatureAt, shift]

theorem parseSignatureAt_zero_offset (encoded : HexBytes) (offset : Nat) (position : Nat) :
    parseSignatureAt encoded (offset : Int) (position : Int) =
      parseSignatureAt encoded ((offset + 66 * position : Nat) : Int) 0 := by
  have shift : (offset : Int) + (position : Int) * signatureBytes =
      ((offset + 66 * position : Nat) : Int) + 0 * signatureBytes := by
    simp [signatureBytes]; omega
  simp only [parseSignatureAt, shift]

/-- `parseSignatures` reads back every marshalled signature. -/
theorem parseSignatures_of_region (data back : List Byte) (offset : Nat) (signatures : List GoSignature)
    (widths : ∀ signature ∈ signatures, signature.signature.length = 65)
    (dropped : data.drop offset = signatures.flatMap marshalSignature ++ back) :
    parseSignatures ⟨hexOfBytes data⟩ offset signatures.length =
      some (signatures.map damlSignatureOfGo) := by
  unfold parseSignatures damlIntRange
  rw [Int.toNat_natCast, List.mapM_map]
  induction signatures generalizing offset with
  | nil => rfl
  | cons first rest ih =>
    have restWidths : ∀ signature ∈ rest, signature.signature.length = 65 :=
      fun signature member => widths signature (by simp [member])
    have firstWidth := widths first (by simp)
    have firstLength : (marshalSignature first).length = 66 := by simp [marshalSignature, firstWidth]
    have firstDropped : data.drop offset = marshalSignature first ++ (rest.flatMap marshalSignature ++ back) := by
      rw [dropped, List.flatMap_cons, List.append_assoc]
    have restDropped : data.drop (offset + 66) = rest.flatMap marshalSignature ++ back := by
      have := drop_drop_of_drop_eq_append firstDropped
      rwa [firstLength] at this
    rw [List.length_cons, List.range_succ_eq_map, List.mapM_cons, List.mapM_map]
    have firstParsed : (parseSignatureAt ⟨hexOfBytes data⟩ (offset : Int) ∘ Int.ofNat) 0 =
        some (damlSignatureOfGo first) := by
      simp only [Function.comp]
      have := parseSignatureAt_of_region data _ offset first firstWidth firstDropped
      simpa using this
    have restFunctions : ((parseSignatureAt ⟨hexOfBytes data⟩ (offset : Int) ∘ Int.ofNat) ∘ Nat.succ) =
        (parseSignatureAt ⟨hexOfBytes data⟩ ((offset + 66 : Nat) : Int) ∘ Int.ofNat) := by
      funext position
      simp only [Function.comp, Nat.succ_eq_add_one]
      exact parseSignatureAt_shift _ offset position
    rw [firstParsed, restFunctions, ih (offset + 66) restWidths restDropped]
    rfl

theorem length_serializeBody (vaa : GoVaa) (wellFormed : vaa.WellFormed) :
    (serializeBody vaa).length = 51 + vaa.payload.length := by
  simp [serializeBody, wellFormed.emitterAddress_width]
  omega

theorem vaaDigestOfBody_hexOfBytes (keccak : Keccak256) (body : List Byte) (nonEmpty : body ≠ []) :
    vaaDigestOfBody keccak ⟨hexOfBytes body⟩ =
      some ⟨hexOfBytes (keccak.hashBytes (keccak.hashBytes body))⟩ := by
  have innerNonEmpty : keccak.hashBytes body ≠ [] := by
    intro empty
    have := keccak.hashBytes_length body
    rw [empty] at this
    simp at this
  simp only [vaaDigestOfBody, keccak256Bytes_hexOfBytes keccak body nonEmpty, bind, Option.bind,
    keccak256Bytes_hexOfBytes keccak _ innerNonEmpty, VaaDigest.parseHexText, parseExactByteWidthHex_hexOfBytes,
    keccak.hashBytes_length]
  simp

/-- Daml `parseVAA` reads back the fields of a well-formed marshalled Go VAA. -/
theorem parseVAA_marshalVaa (keccak : Keccak256) (vaa : GoVaa) (wellFormed : vaa.WellFormed) :
    parseVAA keccak ⟨hexOfBytes (marshalVaa vaa)⟩ = some (damlVaaOfGo keccak vaa) := by
  have signatureRegionLength := length_flatMap_marshalSignature wellFormed.signature_widths
  have bodyLength := length_serializeBody vaa wellFormed
  have countBound := wellFormed.signatureCount_fits
  have marshalForm : marshalVaa vaa =
      [vaa.version] ++ (bigEndianBytes 4 vaa.guardianSetIndex ++ ([Fin.ofNat 256 vaa.signatures.length] ++
        ((vaa.signatures.flatMap marshalSignature) ++ (serializeBody vaa)))) := by
    simp [marshalVaa]
  have totalLength : (marshalVaa vaa).length = 6 + 66 * vaa.signatures.length + 51 + vaa.payload.length := by
    rw [marshalForm]; simp [signatureRegionLength, bodyLength]; omega
  have versionSlice : sliceBytes 0 1 ⟨hexOfBytes (marshalVaa vaa)⟩ = some ⟨hexOfBytes [vaa.version]⟩ := by
    rw [sliceBytes_hexOfBytes_inRange (by omega) (by omega) (by simp; omega)]
    simp [marshalForm]
  have versionValue : bytesToInt ⟨hexOfBytes [vaa.version]⟩ = some 1 := by
    rw [bytesToInt_single, wellFormed.version_is_supported]; rfl
  have indexSlice : sliceBytes 1 4 ⟨hexOfBytes (marshalVaa vaa)⟩ =
      some ⟨hexOfBytes (bigEndianBytes 4 vaa.guardianSetIndex)⟩ := by
    rw [sliceBytes_hexOfBytes_inRange (by omega) (by omega) (by simp; omega)]
    simp [marshalForm]
  have indexValue : bytesToInt ⟨hexOfBytes (bigEndianBytes 4 vaa.guardianSetIndex)⟩ =
      some (vaa.guardianSetIndex : Int) :=
    bytesToInt_bigEndianBytes 4 _ (by omega) (by have := wellFormed.guardianSetIndex_fits; omega)
  have countSlice : sliceBytes 5 1 ⟨hexOfBytes (marshalVaa vaa)⟩ =
      some ⟨hexOfBytes [Fin.ofNat 256 vaa.signatures.length]⟩ := by
    rw [sliceBytes_hexOfBytes_inRange (by omega) (by omega) (by simp; omega)]
    rw [marshalForm]
    have : (5 : Int).toNat = 1 + 4 := rfl
    rw [this, ← List.drop_drop, List.drop_left' (by simp), List.drop_left' (by simp)]
    simp
  have countValue : bytesToInt ⟨hexOfBytes [Fin.ofNat 256 vaa.signatures.length]⟩ = some (vaa.signatures.length : Int) := by
    rw [bytesToInt_single]; simp; omega
  have signaturesDropped : (marshalVaa vaa).drop 6 = (vaa.signatures.flatMap marshalSignature) ++ (serializeBody vaa) := by
    rw [marshalForm, show 6 = 1 + (4 + 1) by rfl, ← List.drop_drop, List.drop_left' (by simp), ← List.drop_drop,
      List.drop_left' (by simp), List.drop_left' (by simp)]
  have signaturesParsed : parseSignatures ⟨hexOfBytes (marshalVaa vaa)⟩ 6 (vaa.signatures.length : Int) =
      some (vaa.signatures.map damlSignatureOfGo) :=
    parseSignatures_of_region _ (serializeBody vaa) 6 vaa.signatures wellFormed.signature_widths signaturesDropped
  have bodyStartNat : (6 + (vaa.signatures.length : Int) * signatureBytes) = ((6 + 66 * vaa.signatures.length : Nat) : Int) := by
    simp [signatureBytes]; omega
  have bodyDropped : (marshalVaa vaa).drop (6 + 66 * vaa.signatures.length) = (serializeBody vaa) := by
    have := drop_drop_of_drop_eq_append signaturesDropped
    rwa [signatureRegionLength] at this
  have bodySlice : sliceFrom (6 + (vaa.signatures.length : Int) * signatureBytes) ⟨hexOfBytes (marshalVaa vaa)⟩ =
      some ⟨hexOfBytes (serializeBody vaa)⟩ := by
    rw [bodyStartNat, sliceFrom_hexOfBytes, if_pos (by omega), bodyDropped]
  have bodyForm : (serializeBody vaa) = bigEndianBytes 4 vaa.timestamp ++ (bigEndianBytes 4 vaa.nonce ++
      (bigEndianBytes 2 vaa.emitterChain ++ (vaa.emitterAddress ++ (bigEndianBytes 8 vaa.sequence ++
        ([vaa.consistencyLevel] ++ vaa.payload))))) := by
    simp [serializeBody]
  have widthAddress := wellFormed.emitterAddress_width
  have timestampSlice : sliceBytes 0 4 ⟨hexOfBytes (serializeBody vaa)⟩ = some ⟨hexOfBytes (bigEndianBytes 4 vaa.timestamp)⟩ := by
    rw [sliceBytes_hexOfBytes_inRange (by omega) (by omega) (by simp; omega)]
    simp [bodyForm]
  have nonceSlice : sliceBytes 4 4 ⟨hexOfBytes (serializeBody vaa)⟩ = some ⟨hexOfBytes (bigEndianBytes 4 vaa.nonce)⟩ := by
    rw [sliceBytes_hexOfBytes_inRange (by omega) (by omega) (by simp; omega)]
    rw [bodyForm, show (4 : Int).toNat = 4 by rfl, List.drop_left' (by simp)]
    simp
  have chainSlice : sliceBytes 8 2 ⟨hexOfBytes (serializeBody vaa)⟩ = some ⟨hexOfBytes (bigEndianBytes 2 vaa.emitterChain)⟩ := by
    rw [sliceBytes_hexOfBytes_inRange (by omega) (by omega) (by simp; omega)]
    rw [bodyForm, show (8 : Int).toNat = 4 + 4 by rfl, ← List.drop_drop, List.drop_left' (by simp),
      List.drop_left' (by simp)]
    simp
  have addressSlice : sliceBytes 10 32 ⟨hexOfBytes (serializeBody vaa)⟩ = some ⟨hexOfBytes vaa.emitterAddress⟩ := by
    rw [sliceBytes_hexOfBytes_inRange (by omega) (by omega) (by simp; omega)]
    rw [bodyForm, show (10 : Int).toNat = 4 + (4 + 2) by rfl, ← List.drop_drop, List.drop_left' (by simp),
      ← List.drop_drop, List.drop_left' (by simp), List.drop_left' (by simp), show (32 : Int).toNat = 32 by rfl,
      List.take_left' widthAddress]
  have sequenceSlice : sliceBytes 42 8 ⟨hexOfBytes (serializeBody vaa)⟩ = some ⟨hexOfBytes (bigEndianBytes 8 vaa.sequence)⟩ := by
    rw [sliceBytes_hexOfBytes_inRange (by omega) (by omega) (by simp; omega)]
    rw [bodyForm, show (42 : Int).toNat = 4 + (4 + (2 + 32)) by rfl, ← List.drop_drop, List.drop_left' (by simp),
      ← List.drop_drop, List.drop_left' (by simp), ← List.drop_drop, List.drop_left' (by simp),
      List.drop_left' widthAddress]
    simp
  have levelSlice : sliceBytes 50 1 ⟨hexOfBytes (serializeBody vaa)⟩ = some ⟨hexOfBytes [vaa.consistencyLevel]⟩ := by
    rw [sliceBytes_hexOfBytes_inRange (by omega) (by omega) (by simp; omega)]
    rw [bodyForm, show (50 : Int).toNat = 4 + (4 + (2 + (32 + 8))) by rfl, ← List.drop_drop,
      List.drop_left' (by simp), ← List.drop_drop, List.drop_left' (by simp), ← List.drop_drop,
      List.drop_left' (by simp), ← List.drop_drop, List.drop_left' widthAddress, List.drop_left' (by simp)]
    simp
  have payloadSlice : sliceFrom 51 ⟨hexOfBytes (serializeBody vaa)⟩ = some ⟨hexOfBytes vaa.payload⟩ := by
    rw [show (51 : Int) = ((51 : Nat) : Int) by rfl, sliceFrom_hexOfBytes, if_pos (by omega)]
    rw [bodyForm, show 51 = 4 + (4 + (2 + (32 + (8 + 1)))) by rfl, ← List.drop_drop,
      List.drop_left' (by simp), ← List.drop_drop, List.drop_left' (by simp), ← List.drop_drop,
      List.drop_left' (by simp), ← List.drop_drop, List.drop_left' widthAddress, ← List.drop_drop,
      List.drop_left' (by simp), List.drop_left' (by simp)]
  have timestampValue := bytesToInt_bigEndianBytes 4 vaa.timestamp (by omega)
    (by have := wellFormed.timestamp_fits; omega)
  have nonceValue := bytesToInt_bigEndianBytes 4 vaa.nonce (by omega) (by have := wellFormed.nonce_fits; omega)
  have chainValue := bytesToInt_bigEndianBytes 2 vaa.emitterChain (by omega)
    (by have := wellFormed.emitterChain_fits; omega)
  have addressParse : EmitterAddress.parseHexText (hexOfBytes vaa.emitterAddress) =
      some ⟨hexOfBytes vaa.emitterAddress⟩ := by
    simp [EmitterAddress.parseHexText, parseExactByteWidthHex_hexOfBytes, widthAddress]
  have sequenceParse : VaaSequence.parseHexText (hexOfBytes (bigEndianBytes 8 vaa.sequence)) =
      some ⟨hexOfBytes (bigEndianBytes 8 vaa.sequence)⟩ := by
    simp [VaaSequence.parseHexText, parseExactByteWidthHex_hexOfBytes]
  have payloadParse : MessagePayload.parseHexText (hexOfBytes vaa.payload) = some ⟨hexOfBytes vaa.payload⟩ := by
    simp [MessagePayload.parseHexText, parseLowercaseHexBytes_hexOfBytes]
  have bodyNonEmpty : (serializeBody vaa) ≠ [] := by
    intro empty; rw [empty] at bodyLength; simp at bodyLength; omega
  have hashValue := vaaDigestOfBody_hexOfBytes keccak (serializeBody vaa) bodyNonEmpty
  simp only [parseVAA, versionSlice, versionValue, bind, Option.bind, ne_eq, not_true_eq_false, if_false,
    indexSlice, indexValue, countSlice, countValue, signaturesParsed, bodySlice, timestampSlice, timestampValue,
    nonceSlice, nonceValue, chainSlice, chainValue, addressSlice, addressParse, sequenceSlice, sequenceParse,
    levelSlice, bytesToInt_single, payloadSlice, payloadParse, hashValue, pure]
  simp only [damlVaaOfGo, goSigningDigest, wellFormed.version_is_supported, supportedVaaVersion]
  rfl

end WireFormat
