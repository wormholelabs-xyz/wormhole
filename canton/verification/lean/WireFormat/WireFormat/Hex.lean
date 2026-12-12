/-!
# `Wormhole.Core.Bytes` on lowercase hex text

Daml `Text` is a list of code points (`T.toCodePoints`, `T.length`, `T.substring`
count code points), modelled as `List Char`. A Daml `error` or `abort` is `none`.
Daml `Int` is modelled as `Int`: every value the parsers compute is below 2^63,
so the Daml overflow checks never fire on these paths.

The abstraction function is `hexOfBytes`: a byte list maps to its lowercase hex
text, as Go `hex.EncodeToString` writes it.
-/

set_option linter.deprecated false

namespace WireFormat

/-- A byte, as Go `byte`. -/
abbrev Byte := Fin 256

/-- The lowercase hex alphabet of Go `hex.EncodeToString` and Daml `hexDigitCharOf`. -/
def lowercaseHexAlphabet : List Char :=
  ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9', 'a', 'b', 'c', 'd', 'e', 'f']

/-- The hex digit of a nibble below 16. -/
def hexDigitCharOfNibble (nibble : Nat) : Char := lowercaseHexAlphabet.getD nibble '0'

/-- Abstraction function: bytes to lowercase hex text, two characters per byte. -/
def hexOfBytes : List Byte → List Char
  | [] => []
  | byte :: rest => hexDigitCharOfNibble (byte.val / 16) :: hexDigitCharOfNibble (byte.val % 16) :: hexOfBytes rest

/-- Big-endian unsigned value, as Go `binary.BigEndian.Uint16/32/64` and `uint256.SetBytes`. -/
def bigEndianValue (bytes : List Byte) : Nat := bytes.foldl (fun accumulated byte => accumulated * 256 + byte.val) 0

----------------------------------------------------------------------
-- Constructor rules
----------------------------------------------------------------------

/-- Daml `isLowercaseHexDigit` (local to `checkIsLowercaseHex`). -/
def isLowercaseHexDigit (codePoint : Char) : Bool :=
  (decide (48 ≤ codePoint.toNat) && decide (codePoint.toNat ≤ 57))
    || (decide (97 ≤ codePoint.toNat) && decide (codePoint.toNat ≤ 102))

/-- Daml `checkIsLowercaseHex`. -/
def checkIsLowercaseHex (hexText : List Char) : Bool := hexText.all isLowercaseHexDigit

/-- Daml `parseLowercaseHexNibbles` (the type name only feeds the error text). -/
def parseLowercaseHexNibbles (hexText : List Char) : Option (List Char) :=
  if checkIsLowercaseHex hexText then some hexText else none

/-- Daml `parseLowercaseHexBytes`. -/
def parseLowercaseHexBytes (hexText : List Char) : Option (List Char) := do
  let nibbles ← parseLowercaseHexNibbles hexText
  if (nibbles.length : Int) % 2 ≠ 0 then none else some nibbles

/-- Daml `parseExactByteWidthHex`. -/
def parseExactByteWidthHex (expectedBytes : Int) (hexText : List Char) : Option (List Char) := do
  let byteHex ← parseLowercaseHexBytes hexText
  if (byteHex.length : Int) = expectedBytes * 2 then some byteHex else none

----------------------------------------------------------------------
-- Types
----------------------------------------------------------------------

/-- Daml `HexBytes`. -/
structure HexBytes where
  hexText : List Char
  deriving DecidableEq, Repr

/-- Daml `EncodedVaa`. -/
structure EncodedVaa where
  hexText : List Char
  deriving DecidableEq, Repr

/-- Daml `MessagePayload`. -/
structure MessagePayload where
  hexText : List Char
  deriving DecidableEq, Repr

/-- Daml `VaaDigest`. -/
structure VaaDigest where
  hexText : List Char
  deriving DecidableEq, Repr

/-- Daml `VaaSequence`. -/
structure VaaSequence where
  hexText : List Char
  deriving DecidableEq, Repr

/-- Daml `EmitterAddress`. -/
structure EmitterAddress where
  hexText : List Char
  deriving DecidableEq, Repr

/-- Daml `UniversalAddress`. -/
structure UniversalAddress where
  hexText : List Char
  deriving DecidableEq, Repr

/-- Daml `GuardianAddress`. -/
structure GuardianAddress where
  hexText : List Char
  deriving DecidableEq, Repr

/-- Daml `EcdsaSignatureR`. -/
structure EcdsaSignatureR where
  hexText : List Char
  deriving DecidableEq, Repr

/-- Daml `EcdsaSignatureS`. -/
structure EcdsaSignatureS where
  hexText : List Char
  deriving DecidableEq, Repr

/-- Daml `minimumEncodedVaaBytes`. -/
def minimumEncodedVaaBytes : Int := 57

/-- Daml `parseHexText` at `HexBytes`. -/
def HexBytes.parseHexText (hexText : List Char) : Option HexBytes :=
  (parseLowercaseHexBytes hexText).map HexBytes.mk

/-- Daml `parseHexText` at `EncodedVaa`. -/
def EncodedVaa.parseHexText (hexText : List Char) : Option EncodedVaa := do
  let byteHex ← parseLowercaseHexBytes hexText
  if (byteHex.length : Int) ≥ minimumEncodedVaaBytes * 2 then some ⟨byteHex⟩ else none

/-- Daml `parseHexText` at `MessagePayload`. -/
def MessagePayload.parseHexText (hexText : List Char) : Option MessagePayload :=
  (parseLowercaseHexBytes hexText).map MessagePayload.mk

/-- Daml `parseHexText` at `VaaDigest`. -/
def VaaDigest.parseHexText (hexText : List Char) : Option VaaDigest :=
  (parseExactByteWidthHex 32 hexText).map VaaDigest.mk

/-- Daml `parseHexText` at `VaaSequence`. -/
def VaaSequence.parseHexText (hexText : List Char) : Option VaaSequence :=
  (parseExactByteWidthHex 8 hexText).map VaaSequence.mk

/-- Daml `parseHexText` at `EmitterAddress`. -/
def EmitterAddress.parseHexText (hexText : List Char) : Option EmitterAddress :=
  (parseExactByteWidthHex 32 hexText).map EmitterAddress.mk

/-- Daml `parseHexText` at `UniversalAddress`. -/
def UniversalAddress.parseHexText (hexText : List Char) : Option UniversalAddress :=
  (parseExactByteWidthHex 32 hexText).map UniversalAddress.mk

/-- Daml `parseHexText` at `GuardianAddress`. -/
def GuardianAddress.parseHexText (hexText : List Char) : Option GuardianAddress :=
  (parseExactByteWidthHex 20 hexText).map GuardianAddress.mk

/-- Daml `parseHexText` at `EcdsaSignatureR`. -/
def EcdsaSignatureR.parseHexText (hexText : List Char) : Option EcdsaSignatureR :=
  (parseExactByteWidthHex 32 hexText).map EcdsaSignatureR.mk

/-- Daml `parseHexText` at `EcdsaSignatureS`. -/
def EcdsaSignatureS.parseHexText (hexText : List Char) : Option EcdsaSignatureS :=
  (parseExactByteWidthHex 32 hexText).map EcdsaSignatureS.mk

----------------------------------------------------------------------
-- HexBytes helpers
----------------------------------------------------------------------

/-- Daml `T.substring` for in-range arguments (`sliceBytes` checks the range first). -/
def textSubstring (start count : Int) (text : List Char) : List Char :=
  (text.drop start.toNat).take count.toNat

/-- Daml `byteLength`. -/
def byteLength (hexBytes : HexBytes) : Int := (hexBytes.hexText.length : Int) / 2

/-- Daml `sliceBytes`. -/
def sliceBytes (startByte lengthBytes : Int) (hexBytes : HexBytes) : Option HexBytes :=
  if startByte < 0 ∨ lengthBytes < 0 then none
  else if (hexBytes.hexText.length : Int) < (startByte + lengthBytes) * 2 then none
  else some ⟨textSubstring (startByte * 2) (lengthBytes * 2) hexBytes.hexText⟩

/-- Daml `sliceFrom`. -/
def sliceFrom (startByte : Int) (hexBytes : HexBytes) : Option HexBytes :=
  sliceBytes startByte (byteLength hexBytes - startByte) hexBytes

/-- Daml `hexDigitValue`. -/
def hexDigitValue (codePoint : Char) : Option Int :=
  if 48 ≤ codePoint.toNat ∧ codePoint.toNat ≤ 57 then some ((codePoint.toNat : Int) - 48)
  else if 97 ≤ codePoint.toNat ∧ codePoint.toNat ≤ 102 then some ((codePoint.toNat : Int) - 97 + 10)
  else none

/-- Daml `maximumIntBytes`. -/
def maximumIntBytes : Int := 8

/-- Daml `highBitSet`. -/
def highBitSet (hexBytes : HexBytes) : Option Bool :=
  match hexBytes.hexText.take 1 with
  | codePoint :: _ => (hexDigitValue codePoint).map (fun digit => decide (digit ≥ 8))
  | [] => some false

/-- The `foldl` step of Daml `tryBytesToInt`; `hexDigitValue` aborts on a non-hex digit. -/
def accumulateHexDigit (accumulated : Int) (codePoint : Char) : Option Int :=
  (hexDigitValue codePoint).map (fun digit => accumulated * 16 + digit)

/-- Daml `tryBytesToInt`: outer `none` is an abort, `Except.error` is a `Left`. -/
def tryBytesToInt (hexBytes : HexBytes) : Option (Except String Int) :=
  if byteLength hexBytes > maximumIntBytes then some (.error "bytesToInt: too many bytes")
  else
    let topBitCase : Option Bool :=
      if byteLength hexBytes = maximumIntBytes then highBitSet hexBytes else some false
    match topBitCase with
    | none => none
    | some true => some (.error "bytesToInt: top bit set")
    | some false => (hexBytes.hexText.foldlM accumulateHexDigit 0).map Except.ok

/-- Daml `bytesToInt` (`either error identity` over `tryBytesToInt`). -/
def bytesToInt (hexBytes : HexBytes) : Option Int :=
  match tryBytesToInt hexBytes with
  | some (.ok value) => some value
  | _ => none

/-- The Daml `keccak256` builtin's hash, on bytes; abstract. The builtin returns 32 bytes. -/
structure Keccak256 where
  hashBytes : List Byte → List Byte
  hashBytes_length : ∀ input, (hashBytes input).length = 32

/-- The value of one hex digit; 0 for a non-hex character. -/
def nibbleValueOfHexDigit (codePoint : Char) : Nat := ((hexDigitValue codePoint).getD 0).toNat

/-- Hex text to bytes, two characters per byte (inverse of `hexOfBytes` on lowercase hex of even length). -/
def decodeHex : List Char → List Byte
  | high :: low :: rest =>
      Fin.ofNat 256 (nibbleValueOfHexDigit high * 16 + nibbleValueOfHexDigit low) :: decodeHex rest
  | _ => []

/-- `DA.Crypto.Text.keccak256` on lowercase hex input: decode, hash, re-encode. -/
def keccak256Builtin (keccak : Keccak256) (hexText : List Char) : List Char :=
  hexOfBytes (keccak.hashBytes (decodeHex hexText))

/-- Daml `keccak256Bytes`. -/
def keccak256Bytes (keccak : Keccak256) (hexBytes : HexBytes) : Option HexBytes :=
  if hexBytes.hexText.length = 0 then none
  else (parseExactByteWidthHex 32 (keccak256Builtin keccak hexBytes.hexText)).map HexBytes.mk

----------------------------------------------------------------------
-- Correspondence lemmas: hex text operations are byte list operations
----------------------------------------------------------------------

theorem hexDigitValue_of_hexDigitCharOfNibble_all :
    ∀ nibble : Fin 16, hexDigitValue (hexDigitCharOfNibble nibble.val) = some (nibble.val : Int) := by
  decide

theorem hexDigitValue_of_hexDigitCharOfNibble {nibble : Nat} (nibbleBound : nibble < 16) :
    hexDigitValue (hexDigitCharOfNibble nibble) = some (nibble : Int) :=
  hexDigitValue_of_hexDigitCharOfNibble_all ⟨nibble, nibbleBound⟩

theorem isLowercaseHexDigit_of_hexDigitCharOfNibble_all :
    ∀ nibble : Fin 16, isLowercaseHexDigit (hexDigitCharOfNibble nibble.val) = true := by
  decide

theorem isLowercaseHexDigit_of_hexDigitCharOfNibble {nibble : Nat} (nibbleBound : nibble < 16) :
    isLowercaseHexDigit (hexDigitCharOfNibble nibble) = true :=
  isLowercaseHexDigit_of_hexDigitCharOfNibble_all ⟨nibble, nibbleBound⟩

theorem high_nibble_bound (byte : Byte) : byte.val / 16 < 16 := by omega
theorem low_nibble_bound (byte : Byte) : byte.val % 16 < 16 := by omega

@[simp] theorem hexOfBytes_nil : hexOfBytes [] = [] := rfl

@[simp] theorem hexOfBytes_cons (byte : Byte) (rest : List Byte) :
    hexOfBytes (byte :: rest) =
      hexDigitCharOfNibble (byte.val / 16) :: hexDigitCharOfNibble (byte.val % 16) :: hexOfBytes rest := rfl

@[simp] theorem hexOfBytes_append (left right : List Byte) :
    hexOfBytes (left ++ right) = hexOfBytes left ++ hexOfBytes right := by
  induction left with
  | nil => rfl
  | cons byte rest ih => simp [ih]

@[simp] theorem length_hexOfBytes (bytes : List Byte) : (hexOfBytes bytes).length = 2 * bytes.length := by
  induction bytes with
  | nil => rfl
  | cons byte rest ih => simp [ih]; omega

theorem drop_hexOfBytes (bytes : List Byte) (count : Nat) :
    (hexOfBytes bytes).drop (2 * count) = hexOfBytes (bytes.drop count) := by
  induction bytes generalizing count with
  | nil => simp
  | cons byte rest ih =>
    cases count with
    | zero => simp
    | succ count =>
      have : 2 * (count + 1) = (2 * count) + 1 + 1 := by omega
      rw [this]; simp [ih]

theorem take_hexOfBytes (bytes : List Byte) (count : Nat) :
    (hexOfBytes bytes).take (2 * count) = hexOfBytes (bytes.take count) := by
  induction bytes generalizing count with
  | nil => simp
  | cons byte rest ih =>
    cases count with
    | zero => simp
    | succ count =>
      have : 2 * (count + 1) = (2 * count) + 1 + 1 := by omega
      rw [this]; simp [ih]

theorem checkIsLowercaseHex_hexOfBytes (bytes : List Byte) : checkIsLowercaseHex (hexOfBytes bytes) = true := by
  induction bytes with
  | nil => rfl
  | cons byte rest ih =>
    simp only [checkIsLowercaseHex, hexOfBytes_cons, List.all_cons] at *
    simp [ih, isLowercaseHexDigit_of_hexDigitCharOfNibble (high_nibble_bound byte),
      isLowercaseHexDigit_of_hexDigitCharOfNibble (low_nibble_bound byte)]

theorem nibbleValueOfHexDigit_of_hexDigitCharOfNibble {nibble : Nat} (nibbleBound : nibble < 16) :
    nibbleValueOfHexDigit (hexDigitCharOfNibble nibble) = nibble := by
  simp [nibbleValueOfHexDigit, hexDigitValue_of_hexDigitCharOfNibble nibbleBound]

theorem decodeHex_hexOfBytes (bytes : List Byte) : decodeHex (hexOfBytes bytes) = bytes := by
  induction bytes with
  | nil => rfl
  | cons byte rest ih =>
    simp only [hexOfBytes_cons, decodeHex, ih,
      nibbleValueOfHexDigit_of_hexDigitCharOfNibble (high_nibble_bound byte),
      nibbleValueOfHexDigit_of_hexDigitCharOfNibble (low_nibble_bound byte)]
    congr 1
    apply Fin.ext
    simp [Fin.ofNat]
    omega

theorem hexOfBytes_injective {left right : List Byte} (sameHex : hexOfBytes left = hexOfBytes right) :
    left = right := by
  rw [← decodeHex_hexOfBytes left, ← decodeHex_hexOfBytes right, sameHex]

/-- Every lowercase hex digit is the encoding of its own value. -/
theorem hexDigitCharOfNibble_of_isLowercaseHexDigit_all :
    ∀ codePoint : Fin 128, isLowercaseHexDigit (Char.ofNat codePoint.val) = true →
      nibbleValueOfHexDigit (Char.ofNat codePoint.val) < 16 ∧
      hexDigitCharOfNibble (nibbleValueOfHexDigit (Char.ofNat codePoint.val)) = Char.ofNat codePoint.val := by
  decide

theorem hexDigitCharOfNibble_of_isLowercaseHexDigit {codePoint : Char}
    (isHex : isLowercaseHexDigit codePoint = true) :
    nibbleValueOfHexDigit codePoint < 16 ∧ hexDigitCharOfNibble (nibbleValueOfHexDigit codePoint) = codePoint := by
  have small : codePoint.toNat < 128 := by
    simp [isLowercaseHexDigit] at isHex; omega
  have roundTrip : Char.ofNat codePoint.toNat = codePoint := Char.ofNat_toNat codePoint
  have := hexDigitCharOfNibble_of_isLowercaseHexDigit_all ⟨codePoint.toNat, small⟩
  simp only [roundTrip] at this
  exact this isHex

/-- Lowercase hex text of even length is the hex encoding of its decoding. -/
theorem hexOfBytes_decodeHex {hexText : List Char} (isHex : checkIsLowercaseHex hexText = true)
    (evenLength : hexText.length % 2 = 0) : hexOfBytes (decodeHex hexText) = hexText := by
  induction hexText using decodeHex.induct with
  | case1 high low rest ih =>
    simp only [checkIsLowercaseHex, List.all_cons, Bool.and_eq_true] at isHex
    obtain ⟨highIsHex, lowIsHex, restIsHex⟩ := isHex
    obtain ⟨highBound, highRound⟩ := hexDigitCharOfNibble_of_isLowercaseHexDigit highIsHex
    obtain ⟨lowBound, lowRound⟩ := hexDigitCharOfNibble_of_isLowercaseHexDigit lowIsHex
    have restLength : rest.length % 2 = 0 := by simp at evenLength; omega
    simp only [decodeHex, hexOfBytes_cons, Fin.ofNat, ih restIsHex restLength]
    have valueBound : nibbleValueOfHexDigit high * 16 + nibbleValueOfHexDigit low < 256 := by omega
    rw [Nat.mod_eq_of_lt valueBound]
    have highDigit : (nibbleValueOfHexDigit high * 16 + nibbleValueOfHexDigit low) / 16 =
        nibbleValueOfHexDigit high := by omega
    have lowDigit : (nibbleValueOfHexDigit high * 16 + nibbleValueOfHexDigit low) % 16 =
        nibbleValueOfHexDigit low := by omega
    rw [highDigit, lowDigit, highRound, lowRound]
  | case2 text notTwo =>
    cases text with
    | nil => rfl
    | cons first rest =>
      cases rest with
      | nil => simp at evenLength
      | cons second rest => exact absurd rfl (notTwo first second rest)

/-- Text passing the `HexBytes` constructor rule is the hex of some bytes. -/
theorem exists_bytes_of_parseLowercaseHexBytes {hexText byteHex : List Char}
    (parsed : parseLowercaseHexBytes hexText = some byteHex) :
    byteHex = hexText ∧ hexText = hexOfBytes (decodeHex hexText) := by
  unfold parseLowercaseHexBytes parseLowercaseHexNibbles at parsed
  by_cases isHex : checkIsLowercaseHex hexText = true
  · by_cases oddLength : (hexText.length : Int) % 2 ≠ 0
    · simp [isHex, oddLength] at parsed
    · simp only [isHex, if_true, oddLength, if_false, bind, Option.bind, Option.some.injEq] at parsed
      refine ⟨parsed.symm, (hexOfBytes_decodeHex isHex ?_).symm⟩
      omega
  · simp [isHex] at parsed

theorem parseLowercaseHexBytes_hexOfBytes (bytes : List Byte) :
    parseLowercaseHexBytes (hexOfBytes bytes) = some (hexOfBytes bytes) := by
  simp [parseLowercaseHexBytes, parseLowercaseHexNibbles, checkIsLowercaseHex_hexOfBytes]

theorem parseExactByteWidthHex_hexOfBytes (expectedBytes : Int) (bytes : List Byte) :
    parseExactByteWidthHex expectedBytes (hexOfBytes bytes) =
      if (bytes.length : Int) = expectedBytes then some (hexOfBytes bytes) else none := by
  simp only [parseExactByteWidthHex, parseLowercaseHexBytes_hexOfBytes]
  simp only [bind, Option.bind]
  have hexLength := length_hexOfBytes bytes
  by_cases sameLength : (bytes.length : Int) = expectedBytes
  · rw [if_pos sameLength, if_pos (by omega)]
  · rw [if_neg sameLength, if_neg (by omega)]

theorem byteLength_hexOfBytes (bytes : List Byte) : byteLength ⟨hexOfBytes bytes⟩ = bytes.length := by
  simp [byteLength]

/-- `sliceBytes` on hex is `take ∘ drop` on bytes, and fails exactly past the end. -/
theorem sliceBytes_hexOfBytes (startByte lengthBytes : Int) (bytes : List Byte)
    (startNonNegative : 0 ≤ startByte) (lengthNonNegative : 0 ≤ lengthBytes) :
    sliceBytes startByte lengthBytes ⟨hexOfBytes bytes⟩ =
      if startByte.toNat + lengthBytes.toNat ≤ bytes.length
        then some ⟨hexOfBytes ((bytes.drop startByte.toNat).take lengthBytes.toNat)⟩
        else none := by
  simp only [sliceBytes, length_hexOfBytes]
  have notNegative : ¬(startByte < 0 ∨ lengthBytes < 0) := by omega
  rw [if_neg notNegative]
  by_cases inRange : startByte.toNat + lengthBytes.toNat ≤ bytes.length
  · have notShort : ¬(((2 * bytes.length : Nat) : Int) < (startByte + lengthBytes) * 2) := by omega
    rw [if_neg notShort, if_pos inRange]
    have startNat : (startByte * 2).toNat = 2 * startByte.toNat := by omega
    have lengthNat : (lengthBytes * 2).toNat = 2 * lengthBytes.toNat := by omega
    simp only [textSubstring, startNat, lengthNat, drop_hexOfBytes, take_hexOfBytes]
  · have short : ((2 * bytes.length : Nat) : Int) < (startByte + lengthBytes) * 2 := by omega
    rw [if_pos short, if_neg inRange]

theorem sliceBytes_hexOfBytes_nat (startByte lengthBytes : Nat) (bytes : List Byte) :
    sliceBytes startByte lengthBytes ⟨hexOfBytes bytes⟩ =
      if startByte + lengthBytes ≤ bytes.length
        then some ⟨hexOfBytes ((bytes.drop startByte).take lengthBytes)⟩
        else none := by
  rw [sliceBytes_hexOfBytes _ _ _ (by omega) (by omega)]
  simp

theorem sliceFrom_hexOfBytes (startByte : Nat) (bytes : List Byte) :
    sliceFrom startByte ⟨hexOfBytes bytes⟩ =
      if startByte ≤ bytes.length then some ⟨hexOfBytes (bytes.drop startByte)⟩ else none := by
  simp only [sliceFrom, byteLength_hexOfBytes]
  by_cases inRange : startByte ≤ bytes.length
  · rw [sliceBytes_hexOfBytes _ _ _ (by omega) (by omega), if_pos inRange]
    have sum : (startByte : Int).toNat + ((bytes.length : Int) - startByte).toNat = bytes.length := by omega
    rw [if_pos (by omega)]
    have lengthNat : ((bytes.length : Int) - startByte).toNat = bytes.length - startByte := by omega
    simp [lengthNat, List.take_of_length_le]
  · rw [if_neg inRange]
    simp only [sliceBytes]
    rw [if_pos (by omega)]

/-- Accumulated big-endian value from a start value. -/
theorem foldl_bigEndian_from (start : Nat) (bytes : List Byte) :
    bytes.foldl (fun accumulated byte => accumulated * 256 + byte.val) start =
      start * 256 ^ bytes.length + bigEndianValue bytes := by
  induction bytes generalizing start with
  | nil => simp [bigEndianValue]
  | cons byte rest ih =>
    simp only [List.foldl_cons, bigEndianValue]
    rw [ih, ih (0 * 256 + byte.val)]
    simp only [Nat.pow_succ, List.length_cons]
    grind

theorem bigEndianValue_cons (byte : Byte) (rest : List Byte) :
    bigEndianValue (byte :: rest) = byte.val * 256 ^ rest.length + bigEndianValue rest := by
  simp only [bigEndianValue, List.foldl_cons]
  rw [foldl_bigEndian_from]
  simp [bigEndianValue]

theorem bigEndianValue_append (left right : List Byte) :
    bigEndianValue (left ++ right) = bigEndianValue left * 256 ^ right.length + bigEndianValue right := by
  simp only [bigEndianValue, List.foldl_append]
  rw [foldl_bigEndian_from]
  rfl

theorem bigEndianValue_lt (bytes : List Byte) : bigEndianValue bytes < 256 ^ bytes.length := by
  induction bytes with
  | nil => simp [bigEndianValue]
  | cons byte rest ih =>
    rw [bigEndianValue_cons, List.length_cons, Nat.pow_succ]
    have byteBound : byte.val ≤ 255 := by omega
    have : byte.val * 256 ^ rest.length ≤ 255 * 256 ^ rest.length := Nat.mul_le_mul_right _ byteBound
    omega

theorem foldlM_accumulateHexDigit_hexOfBytes (start : Nat) (bytes : List Byte) :
    (hexOfBytes bytes).foldlM accumulateHexDigit (start : Int) =
      some ((bytes.foldl (fun accumulated byte => accumulated * 256 + byte.val) start : Nat) : Int) := by
  induction bytes generalizing start with
  | nil => rfl
  | cons byte rest ih =>
    simp only [hexOfBytes_cons, List.foldlM_cons, List.foldl_cons]
    simp only [accumulateHexDigit, hexDigitValue_of_hexDigitCharOfNibble (high_nibble_bound byte),
      hexDigitValue_of_hexDigitCharOfNibble (low_nibble_bound byte), Option.map_some, bind, Option.bind]
    have step : ((start : Int) * 16 + ((byte.val / 16 : Nat) : Int)) * 16 + ((byte.val % 16 : Nat) : Int) =
        ((start * 256 + byte.val : Nat) : Int) := by omega
    rw [step, ih]

theorem highBitSet_hexOfBytes (byte : Byte) (rest : List Byte) :
    highBitSet ⟨hexOfBytes (byte :: rest)⟩ = some (decide (byte.val ≥ 128)) := by
  simp only [highBitSet, hexOfBytes_cons, List.take_succ_cons, List.take_zero,
    hexDigitValue_of_hexDigitCharOfNibble (high_nibble_bound byte), Option.map_some]
  congr 1
  apply Bool.eq_iff_iff.mpr
  simp
  omega

/-- `bytesToInt` on hex is the big-endian value, and fails exactly at 2^63 or more (or past 8 bytes). -/
theorem bytesToInt_hexOfBytes (bytes : List Byte) :
    bytesToInt ⟨hexOfBytes bytes⟩ =
      if bytes.length ≤ 8 ∧ bigEndianValue bytes < 2 ^ 63 then some (bigEndianValue bytes : Int) else none := by
  have foldValue := foldlM_accumulateHexDigit_hexOfBytes 0 bytes
  rw [foldl_bigEndian_from] at foldValue
  simp only [Nat.zero_mul, Nat.zero_add, Int.ofNat_zero] at foldValue
  unfold bytesToInt tryBytesToInt
  simp only [byteLength_hexOfBytes, maximumIntBytes]
  by_cases tooLong : bytes.length > 8
  · have notFits : ¬(bytes.length ≤ 8 ∧ bigEndianValue bytes < 2 ^ 63) := by omega
    rw [if_pos (by omega : (bytes.length : Int) > 8), if_neg notFits]
  · rw [if_neg (by omega : ¬((bytes.length : Int) > 8))]
    by_cases eight : bytes.length = 8
    · rw [if_pos (by omega : (bytes.length : Int) = 8)]
      cases bytes with
      | nil => simp at eight
      | cons byte rest =>
        rw [highBitSet_hexOfBytes]
        have restLength : rest.length = 7 := by simp at eight; omega
        have valueSplit := bigEndianValue_cons byte rest
        have restBound := bigEndianValue_lt rest
        rw [restLength] at valueSplit restBound
        by_cases high : byte.val ≥ 128
        · have notFits : ¬((byte :: rest).length ≤ 8 ∧ bigEndianValue (byte :: rest) < 2 ^ 63) := by
            intro fits
            have : 128 * 256 ^ 7 ≤ byte.val * 256 ^ 7 := Nat.mul_le_mul_right _ high
            omega
          simp only [high, decide_true, if_neg notFits]
        · have fits : (byte :: rest).length ≤ 8 ∧ bigEndianValue (byte :: rest) < 2 ^ 63 := by
            refine ⟨by omega, ?_⟩
            have : byte.val * 256 ^ 7 ≤ 127 * 256 ^ 7 := Nat.mul_le_mul_right _ (by omega)
            omega
          simp only [high, decide_false, foldValue, if_pos fits, Option.map_some]
    · rw [if_neg (by omega : ¬((bytes.length : Int) = 8))]
      have fits : bytes.length ≤ 8 ∧ bigEndianValue bytes < 2 ^ 63 := by
        refine ⟨by omega, ?_⟩
        have bound := bigEndianValue_lt bytes
        have : 256 ^ bytes.length ≤ 256 ^ 7 := Nat.pow_le_pow_right (by omega) (by omega)
        omega
      simp only [foldValue, if_pos fits, Option.map_some]

theorem keccak256Bytes_hexOfBytes (keccak : Keccak256) (bytes : List Byte) (nonEmpty : bytes ≠ []) :
    keccak256Bytes keccak ⟨hexOfBytes bytes⟩ = some ⟨hexOfBytes (keccak.hashBytes bytes)⟩ := by
  have lengthPositive : ¬(2 * bytes.length = 0) := by
    cases bytes with
    | nil => exact absurd rfl nonEmpty
    | cons => simp
  simp [keccak256Bytes, lengthPositive, keccak256Builtin, decodeHex_hexOfBytes,
    parseExactByteWidthHex_hexOfBytes, keccak.hashBytes_length]

end WireFormat
