import DamlLF.Values

/-!
Executable Keccak-256 and secp256k1 ECDSA verification for `#eval` of generated code.
Attached to the opaque crypto builtins with `implemented_by`: proofs see only the opaque constants.
Checked by the differential run against Go and Canton digests and signatures.
-/

namespace DamlLF.CryptoRuntime

def hexDigitValue? (digit : Char) : Option Nat :=
  if '0' ≤ digit ∧ digit ≤ '9' then some (digit.toNat - '0'.toNat)
  else if 'a' ≤ digit ∧ digit ≤ 'f' then some (digit.toNat - 'a'.toNat + 10)
  else if 'A' ≤ digit ∧ digit ≤ 'F' then some (digit.toNat - 'A'.toNat + 10)
  else none

def bytesOfHex? (hexText : String) : Option (List UInt8) :=
  let rec pairs : List Char → Option (List UInt8)
    | [] => some []
    | [_] => none
    | high :: low :: rest => do
        let highValue ← hexDigitValue? high
        let lowValue ← hexDigitValue? low
        let tail ← pairs rest
        some ((highValue * 16 + lowValue).toUInt8 :: tail)
  pairs hexText.toList

def hexDigitOf (nibble : Nat) : Char :=
  if nibble < 10 then Char.ofNat ('0'.toNat + nibble) else Char.ofNat ('a'.toNat + nibble - 10)

def hexOfBytes (bytes : List UInt8) : String :=
  String.ofList (bytes.flatMap fun byte => [hexDigitOf (byte.toNat / 16), hexDigitOf (byte.toNat % 16)])

/-! ### Keccak-256 (original padding 0x01, rate 136 bytes) -/

def roundConstants : Array UInt64 := #[
  0x0000000000000001, 0x0000000000008082, 0x800000000000808A, 0x8000000080008000,
  0x000000000000808B, 0x0000000080000001, 0x8000000080008081, 0x8000000000008009,
  0x000000000000008A, 0x0000000000000088, 0x0000000080008009, 0x000000008000000A,
  0x000000008000808B, 0x800000000000008B, 0x8000000000008089, 0x8000000000008003,
  0x8000000000008002, 0x8000000000000080, 0x000000000000800A, 0x800000008000000A,
  0x8000000080008081, 0x8000000000008080, 0x0000000080000001, 0x8000000080008008]

/-- Rotation offset of lane `x + 5 y`. -/
def rotationOffsets : Array UInt64 := #[
  0, 1, 62, 28, 27,
  36, 44, 6, 55, 20,
  3, 10, 43, 25, 39,
  41, 45, 15, 21, 8,
  18, 2, 61, 56, 14]

def rotateLeft (lane : UInt64) (offset : UInt64) : UInt64 :=
  if offset == 0 then lane else (lane <<< offset) ||| (lane >>> (64 - offset))

def keccakRound (state : Array UInt64) (roundConstant : UInt64) : Array UInt64 := Id.run do
  let lane := fun (lanes : Array UInt64) (x y : Nat) => lanes[x % 5 + 5 * (y % 5)]!
  let columnParity := (List.range 5).toArray.map fun x =>
    lane state x 0 ^^^ lane state x 1 ^^^ lane state x 2 ^^^ lane state x 3 ^^^ lane state x 4
  let theta := (List.range 25).toArray.map fun index =>
    let x := index % 5
    state[index]! ^^^ columnParity[(x + 4) % 5]! ^^^ rotateLeft columnParity[(x + 1) % 5]! 1
  let mut rhoPi : Array UInt64 := Array.replicate 25 0
  for index in [0:25] do
    let x := index % 5
    let y := index / 5
    rhoPi := rhoPi.set! (y + 5 * ((2 * x + 3 * y) % 5)) (rotateLeft theta[index]! rotationOffsets[index]!)
  let chi := (List.range 25).toArray.map fun index =>
    let x := index % 5
    let y := index / 5
    lane rhoPi x y ^^^ ((~~~ (lane rhoPi (x + 1) y)) &&& lane rhoPi (x + 2) y)
  chi.set! 0 (chi[0]! ^^^ roundConstant)

def keccakPermutation (state : Array UInt64) : Array UInt64 :=
  roundConstants.foldl keccakRound state

def laneOfBytes (bytes : List UInt8) : UInt64 :=
  bytes.foldr (fun byte accumulated => (accumulated <<< 8) ||| byte.toUInt64) 0

def keccak256 (message : List UInt8) : List UInt8 := Id.run do
  let rateBytes := 136
  let paddingLength := rateBytes - message.length % rateBytes
  let padding :=
    if paddingLength == 1 then [0x81]
    else [0x01] ++ List.replicate (paddingLength - 2) 0 ++ [0x80]
  let padded := message ++ padding
  let mut state : Array UInt64 := Array.replicate 25 0
  for blockIndex in [0:padded.length / rateBytes] do
    let block := (padded.drop (blockIndex * rateBytes)).take rateBytes
    for laneIndex in [0:rateBytes / 8] do
      let lane := laneOfBytes ((block.drop (laneIndex * 8)).take 8)
      state := state.set! laneIndex (state[laneIndex]! ^^^ lane)
    state := keccakPermutation state
  let mut digest : List UInt8 := []
  for laneIndex in [0:4] do
    let lane := state[laneIndex]!
    digest := digest ++ (List.range 8).map fun byteIndex => (lane >>> (8 * byteIndex).toUInt64).toUInt8
  digest

def keccak256Text (hexText : String) : M String :=
  match bytesOfHex? hexText with
  | some bytes => pure (hexOfBytes (keccak256 bytes))
  | none => throw (.invalidOperation s!"keccak256: not hex text: {hexText}")

/-! ### secp256k1 ECDSA verification (message digest used as given) -/

def fieldPrime : Nat := 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEFFFFFC2F
def groupOrder : Nat := 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEBAAEDCE6AF48A03BBFD25E8CD0364141
def generatorX : Nat := 0x79BE667EF9DCBBAC55A06295CE870B07029BFCDB2DCE28D959F2815B16F81798
def generatorY : Nat := 0x483ADA7726A3C4655DA4FBFC0E1108A8FD17B448A68554199C47D08FFB10D4B8

/-- Square-and-multiply over the bits of `exponent`, at most 256 iterations for 256-bit exponents. -/
def powMod (base exponent modulus : Nat) : Nat := Id.run do
  let mut result := 1 % modulus
  let mut square := base % modulus
  let mut remaining := exponent
  for _ in [0:exponent.log2 + 1] do
    if remaining % 2 == 1 then result := result * square % modulus
    square := square * square % modulus
    remaining := remaining / 2
  result

/-- Inverse modulo a prime, by Fermat. -/
def inverseMod (value modulus : Nat) : Nat := powMod value (modulus - 2) modulus

/-- Affine point; `none` is the point at infinity. -/
abbrev CurvePoint := Option (Nat × Nat)

def subtractMod (left right : Nat) : Nat := (left + fieldPrime - right % fieldPrime) % fieldPrime

def addPoints : CurvePoint → CurvePoint → CurvePoint
  | none, point => point
  | point, none => point
  | some (leftX, leftY), some (rightX, rightY) =>
      if leftX == rightX then
        if (leftY + rightY) % fieldPrime == 0 then none
        else
          let slope := 3 * leftX * leftX % fieldPrime * inverseMod (2 * leftY) fieldPrime % fieldPrime
          let sumX := subtractMod (slope * slope % fieldPrime) (2 * leftX)
          some (sumX, subtractMod (slope * subtractMod leftX sumX % fieldPrime) leftY)
      else
        let slope := subtractMod rightY leftY * inverseMod (subtractMod rightX leftX) fieldPrime % fieldPrime
        let sumX := subtractMod (subtractMod (slope * slope % fieldPrime) leftX) rightX
        some (sumX, subtractMod (slope * subtractMod leftX sumX % fieldPrime) leftY)

def multiplyPoint (scalar : Nat) (point : CurvePoint) : CurvePoint := Id.run do
  let mut result : CurvePoint := none
  let mut addend := point
  let mut remaining := scalar
  for _ in [0:scalar.log2 + 1] do
    if remaining % 2 == 1 then result := addPoints result addend
    addend := addPoints addend addend
    remaining := remaining / 2
  result

def natOfBytes (bytes : List UInt8) : Nat := bytes.foldl (fun accumulated byte => accumulated * 256 + byte.toNat) 0

def isOnCurve (x y : Nat) : Bool :=
  x < fieldPrime && y < fieldPrime && (y * y) % fieldPrime == (x * x % fieldPrime * x + 7) % fieldPrime

/-- DER `INTEGER` with a one-byte length; returns the value and the remaining bytes. -/
def derIntegerOf? : List UInt8 → Option (Nat × List UInt8)
  | 0x02 :: length :: rest =>
      if length.toNat == 0 || length.toNat > 33 || rest.length < length.toNat then none
      else some (natOfBytes (rest.take length.toNat), rest.drop length.toNat)
  | _ => none

/-- DER `SEQUENCE { INTEGER r; INTEGER s }` with one-byte lengths and no trailing bytes. -/
def derSignatureOf? (bytes : List UInt8) : Option (Nat × Nat) :=
  match bytes with
  | 0x30 :: length :: content =>
      if content.length != length.toNat then none
      else do
        let (signatureR, afterR) ← derIntegerOf? content
        let (signatureS, afterS) ← derIntegerOf? afterR
        if afterS.isEmpty then some (signatureR, signatureS) else none
  | _ => none

def spkiPrefixSecp256k1 : List UInt8 :=
  (bytesOfHex? "3056301006072a8648ce3d020106052b8104000a034200").getD []

/-- SubjectPublicKeyInfo of an uncompressed secp256k1 point. -/
def spkiPublicKeyOf? (bytes : List UInt8) : Option (Nat × Nat) :=
  if bytes.take spkiPrefixSecp256k1.length != spkiPrefixSecp256k1 then none
  else
    match bytes.drop spkiPrefixSecp256k1.length with
    | 0x04 :: coordinates =>
        if coordinates.length != 64 then none
        else
          let x := natOfBytes (coordinates.take 32)
          let y := natOfBytes (coordinates.drop 32)
          if isOnCurve x y then some (x, y) else none
    | _ => none

def ecdsaVerifies (digest signatureR signatureS publicKeyX publicKeyY : Nat) : Bool :=
  if signatureR == 0 || signatureR ≥ groupOrder || signatureS == 0 || signatureS ≥ groupOrder then false
  else
    let inverseS := inverseMod signatureS groupOrder
    let u1 := digest % groupOrder * inverseS % groupOrder
    let u2 := signatureR * inverseS % groupOrder
    match addPoints (multiplyPoint u1 (some (generatorX, generatorY))) (multiplyPoint u2 (some (publicKeyX, publicKeyY))) with
    | none => false
    | some (sumX, _) => sumX % groupOrder == signatureR

def secp256k1WithEcdsaBool (signatureHex messageHex publicKeyHex : String) : M Bool :=
  match bytesOfHex? signatureHex, bytesOfHex? messageHex, bytesOfHex? publicKeyHex with
  | some signatureBytes, some messageBytes, some publicKeyBytes =>
      match derSignatureOf? signatureBytes, spkiPublicKeyOf? publicKeyBytes with
      | some (signatureR, signatureS), some (publicKeyX, publicKeyY) =>
          pure (ecdsaVerifies (natOfBytes (messageBytes.take 32)) signatureR signatureS publicKeyX publicKeyY)
      | none, _ => throw (.invalidOperation "secp256k1: malformed DER signature")
      | _, none => throw (.invalidOperation "secp256k1: malformed public key")
  | _, _, _ => throw (.invalidOperation "secp256k1: not hex text")

end DamlLF.CryptoRuntime
