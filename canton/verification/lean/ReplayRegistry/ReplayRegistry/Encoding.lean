/-
P8: identity encodings of Bytes.daml (`intToBytesN`, `lenPrefixed`, `derivedAddressFromText`, `derivedAddress`),
Replay.daml (`claimedRootDigest`) and State.daml (`emitterAddressFor`).

Correspondence with Daml values:
* `HexBytes` (even-length lowercase hex) is a `List UInt8`; byte `b` is the two hex characters of `b`.
  `<>` is `++`, `byteLength` is `length`.
* Daml `Text` is its list of code points (`List Char`). `utf8Bytes text = parseHexTextOrAbort (toHex text)`
  is the UTF-8 encoding of the code points; this assumes `DA.Crypto.Text.toHex` returns the lowercase hex of
  the UTF-8 bytes, so the parse never aborts. UTF-8 injectivity is proved, not assumed.
* `keccak256` is an abstract function `keccak`. Each statement names the two preimages of a possible collision;
  no statement assumes collision freedom (false on an infinite domain for any 32-byte hash).
* `partyToText` is an abstract function; its injectivity is a hypothesis (Daml party ids are distinct texts).
-/
import ReplayRegistry.Namespace

namespace ReplayRegistry

noncomputable section

/-- Daml `HexBytes`. -/
abbrev HexBytes := List UInt8

/-- Big-endian value of a byte list (inverse of `intToBytesN`). -/
def bigEndianValue (bytes : HexBytes) : Int :=
  bytes.foldl (fun accumulated byte => accumulated * 256 + (byte.toNat : Int)) 0

/-- Daml `intToHexByte`. -/
def intToHexByte (byteValue : Int) : Except ReplayFailure UInt8 :=
  if byteValue < 0 ∨ byteValue > 255 then .error (.encodingAborts "intToHexByte: out of range")
  else .ok (UInt8.ofNat byteValue.toNat)

/-- Daml `intToBytesN`. -/
def intToBytesN (nonNegativeValue widthBytes : Int) : Except ReplayFailure HexBytes :=
  if widthBytes < 0 then .error (.encodingAborts "intToBytesN: negative width")
  else if nonNegativeValue < 0 then .error (.encodingAborts "intToBytesN: negative value")
  else if widthBytes = 0 then
    (if nonNegativeValue = 0 then .ok []
     else .error (.encodingAborts "intToBytesN: value does not fit in the requested width"))
  else do
    let highBytes ← intToBytesN (nonNegativeValue / 256) (widthBytes - 1)
    let lowByte ← intToHexByte (nonNegativeValue % 256)
    pure (highBytes ++ [lowByte])
termination_by widthBytes.toNat
decreasing_by omega

/-- Daml `lenPrefixed`: 4-byte big-endian length, then the bytes. -/
def lenPrefixed (bytes : HexBytes) : Except ReplayFailure HexBytes := do
  let lengthBytes ← intToBytesN bytes.length 4
  pure (lengthBytes ++ bytes)

/-- Daml `utf8Bytes`. -/
def utf8Bytes (text : List Char) : HexBytes := text.utf8Encode.data.toList

/-- Daml `keccak256Bytes`: rejects an empty input and a result other than 32 bytes. -/
def keccak256Bytes (keccak : HexBytes → HexBytes) (preimage : HexBytes) : Except ReplayFailure HexBytes :=
  if preimage.length = 0 then .error (.encodingAborts "keccak256Bytes: empty input")
  else if (keccak preimage).length = 32 then .ok (keccak preimage)
  else .error (.encodingAborts "keccak256 result: not 32 bytes")

/-- The argument of `keccak256Bytes` in Daml `derivedAddressFromText`. -/
def derivedAddressPreimage (domainTag registrarText ownerText : List Char) (registryId : Int) :
    Except ReplayFailure HexBytes := do
  let registrarPrefixed ← lenPrefixed (utf8Bytes registrarText)
  let ownerPrefixed ← lenPrefixed (utf8Bytes ownerText)
  let registryIdBytes ← intToBytesN registryId 8
  pure (utf8Bytes domainTag ++ registrarPrefixed ++ ownerPrefixed ++ registryIdBytes)

/-- Daml `derivedAddressFromText`. -/
def derivedAddressFromText (keccak : HexBytes → HexBytes) (domainTag registrarText ownerText : List Char)
    (registryId : Int) : Except ReplayFailure HexBytes := do
  let preimage ← derivedAddressPreimage domainTag registrarText ownerText registryId
  keccak256Bytes keccak preimage

/-- Daml `derivedAddress`. -/
def derivedAddress {Party : Type} (keccak : HexBytes → HexBytes) (partyToText : Party → List Char)
    (domainTag : List Char) (registrar owner : Party) (registryId : Int) : Except ReplayFailure HexBytes :=
  derivedAddressFromText keccak domainTag (partyToText registrar) (partyToText owner) registryId

/-- Daml `emitterAddressTag`. -/
def emitterAddressTag : List Char := "wormhole:emitter:v1".toList

/-- Daml `emitterAddressFor`; the last step is `parseHexBytesAsOrAbort @EmitterAddress` (exactly 32 bytes). -/
def emitterAddressFor {Party : Type} (keccak : HexBytes → HexBytes) (partyToText : Party → List Char)
    (registrar owner : Party) (emitterId : Int) : Except ReplayFailure HexBytes := do
  let address ← derivedAddress keccak partyToText emitterAddressTag registrar owner emitterId
  if address.length = 32 then .ok address else .error (.encodingAborts "EmitterAddress: expected 32 bytes")

/-- Daml `claimedRootDomainTag`. -/
def claimedRootDomainTag : List Char := "wormhole-core:replay-root-claim".toList

/-- The argument of `keccak256Bytes` in Daml `claimedRootDigest`. -/
def claimedRootPreimage (consumerText namespaceText : List Char) : Except ReplayFailure HexBytes := do
  let consumerPrefixed ← lenPrefixed (utf8Bytes consumerText)
  let namespacePrefixed ← lenPrefixed (utf8Bytes namespaceText)
  pure (utf8Bytes claimedRootDomainTag ++ consumerPrefixed ++ namespacePrefixed)

/-- One byte as two lowercase hex nibbles. -/
def nibblesOfByte (byte : UInt8) : List Nibble :=
  [⟨byte.toNat / 16, by have := UInt8.toNat_lt byte; omega⟩, ⟨byte.toNat % 16, Nat.mod_lt _ (by decide)⟩]

/-- Lowercase hex text of a byte list, as nibbles. -/
def nibblesOfBytes (bytes : HexBytes) : NibbleText := bytes.flatMap nibblesOfByte

/-- Daml `parseHexBytesAsOrAbort @VaaDigest` (exactly 32 bytes). -/
def parseVaaDigestOfBytes (bytes : HexBytes) : Except ReplayFailure NibbleText :=
  if bytes.length = 32 then .ok (nibblesOfBytes bytes) else .error (.encodingAborts "VaaDigest: expected 32 bytes")

/-- Daml `claimedRootDigest`. -/
def claimedRootDigest {Party : Type} (keccak : HexBytes → HexBytes) (partyToText : Party → List Char)
    (consumer : Party) (namespaceText : NamespaceText) : Except ReplayFailure NibbleText :=
  if namespaceText.length < replayNamespaceMinLength then .error (.encodingAborts "claimedRootDigest: empty namespace")
  else do
    let preimage ← claimedRootPreimage (partyToText consumer) namespaceText
    let digestBytes ← keccak256Bytes keccak preimage
    let digest ← parseVaaDigestOfBytes digestBytes
    if checkVaaDigestIsWellFormed digest then .ok digest
    else .error (.encodingAborts "claimedRootDigest: malformed digest")

/-! ### `intToBytesN` -/

theorem bigEndianValue_append_byte (bytes : HexBytes) (byte : UInt8) :
    bigEndianValue (bytes ++ [byte]) = bigEndianValue bytes * 256 + (byte.toNat : Int) := by
  simp [bigEndianValue, List.foldl_append]

/-- P8.1: a value in `[0, 256^w)` encodes to exactly `w` bytes whose big-endian value is the input. -/
theorem intToBytesN_of_value_in_range (widthBytes : Nat) :
    ∀ (value : Int), 0 ≤ value → value < (256 : Int) ^ widthBytes →
      ∃ bytes, intToBytesN value widthBytes = .ok bytes ∧ bytes.length = widthBytes ∧ bigEndianValue bytes = value := by
  induction widthBytes with
  | zero =>
    intro value hlow hhigh
    have hzero : value = 0 := by simp at hhigh; omega
    subst hzero
    refine ⟨[], ?_, rfl, rfl⟩
    rw [intToBytesN]; simp
  | succ width ih =>
    intro value hlow hhigh
    have hpow : (256 : Int) ^ (width + 1) = (256 : Int) ^ width * 256 := Int.pow_succ _ _
    obtain ⟨highBytes, hhighBytes, hlength, hvalue⟩ :=
      ih (value / 256) (by omega) (by rw [hpow] at hhigh; omega)
    have hwidth : ((width + 1 : Nat) : Int) - 1 = (width : Int) := by omega
    have hlowByte : intToHexByte (value % 256) = .ok (UInt8.ofNat (value % 256).toNat) := by
      simp only [intToHexByte]; split
      · omega
      · rfl
    refine ⟨highBytes ++ [UInt8.ofNat (value % 256).toNat], ?_, by simp [hlength], ?_⟩
    · rw [intToBytesN]
      simp only [show ¬ ((width + 1 : Nat) : Int) < 0 by omega, show ¬ value < 0 by omega,
        show ¬ ((width + 1 : Nat) : Int) = 0 by omega, ite_false, hwidth, hhighBytes, hlowByte]
      rfl
    · rw [bigEndianValue_append_byte, hvalue, UInt8.toNat_ofNat']
      omega

/-- P8.1: a successful `intToBytesN` has a value in range, exactly `w` bytes and decodes to the input. -/
theorem intToBytesN_ok_inversion (widthBytes : Nat) :
    ∀ (value : Int) (bytes : HexBytes), intToBytesN value widthBytes = .ok bytes →
      0 ≤ value ∧ value < (256 : Int) ^ widthBytes ∧ bytes.length = widthBytes ∧ bigEndianValue bytes = value := by
  induction widthBytes with
  | zero =>
    intro value bytes h
    rw [intToBytesN] at h
    by_cases hnegative : value < 0
    · simp [hnegative] at h
    · by_cases hzero : value = 0
      · subst hzero; simp at h; subst h; simp [bigEndianValue]
      · simp [hnegative, hzero] at h
  | succ width ih =>
    intro value bytes h
    rw [intToBytesN] at h
    have hwidth : ((width + 1 : Nat) : Int) - 1 = (width : Int) := by omega
    by_cases hnegative : value < 0
    · simp only [hnegative, ite_true] at h
      split at h <;> cases h
    · simp only [show ¬ ((width + 1 : Nat) : Int) < 0 by omega, hnegative,
        show ¬ ((width + 1 : Nat) : Int) = 0 by omega, ite_false, hwidth] at h
      obtain ⟨highBytes, hhigh, h⟩ := except_bind_ok h
      obtain ⟨lowByte, hlow, h⟩ := except_bind_ok h
      cases h
      obtain ⟨_, hrange, hlength, hvalue⟩ := ih _ _ hhigh
      have hlowEq : lowByte = UInt8.ofNat (value % 256).toNat := by
        simp only [intToHexByte] at hlow; split at hlow
        · cases hlow
        · cases hlow; rfl
      subst hlowEq
      have hpow : (256 : Int) ^ (width + 1) = (256 : Int) ^ width * 256 := Int.pow_succ _ _
      refine ⟨by omega, by rw [hpow]; omega, by simp [hlength], ?_⟩
      rw [bigEndianValue_append_byte, hvalue, UInt8.toNat_ofNat']
      omega

/-- P8.1: `intToBytesN` aborts on a negative value or a value of `256^w` or more. -/
theorem intToBytesN_fails_outside_range (widthBytes : Nat) (value : Int)
    (houtside : value < 0 ∨ (256 : Int) ^ widthBytes ≤ value) :
    ∃ failure, intToBytesN value widthBytes = .error failure := by
  cases h : intToBytesN value widthBytes with
  | error failure => exact ⟨failure, rfl⟩
  | ok bytes =>
    obtain ⟨hlow, hhigh, _, _⟩ := intToBytesN_ok_inversion widthBytes value bytes h
    omega

/-- P8.1: `intToBytesN` is injective in the value for a fixed width. -/
theorem intToBytesN_injective (widthBytes : Nat) (first second : Int) (bytes : HexBytes)
    (hfirst : intToBytesN first widthBytes = .ok bytes) (hsecond : intToBytesN second widthBytes = .ok bytes) :
    first = second := by
  have := (intToBytesN_ok_inversion widthBytes first bytes hfirst).2.2.2
  have := (intToBytesN_ok_inversion widthBytes second bytes hsecond).2.2.2
  omega

/-! ### `lenPrefixed`, UTF-8 and hex nibbles -/

theorem lenPrefixed_ok_inversion (bytes prefixedBytes : HexBytes) (h : lenPrefixed bytes = .ok prefixedBytes) :
    ∃ lengthBytes, prefixedBytes = lengthBytes ++ bytes ∧ lengthBytes.length = 4 ∧
      bigEndianValue lengthBytes = bytes.length := by
  unfold lenPrefixed at h
  obtain ⟨lengthBytes, hlength, h⟩ := except_bind_ok h
  cases h
  obtain ⟨_, _, hcount, hvalue⟩ := intToBytesN_ok_inversion 4 _ _ hlength
  exact ⟨lengthBytes, rfl, hcount, hvalue⟩

/-- `lenPrefixed a ++ rest` determines `a` and `rest`. -/
theorem lenPrefixed_append_cancel (first second firstPrefixed secondPrefixed firstRest secondRest : HexBytes)
    (hfirst : lenPrefixed first = .ok firstPrefixed) (hsecond : lenPrefixed second = .ok secondPrefixed)
    (hequal : firstPrefixed ++ firstRest = secondPrefixed ++ secondRest) :
    first = second ∧ firstRest = secondRest := by
  obtain ⟨firstLength, rfl, hfirstCount, hfirstValue⟩ := lenPrefixed_ok_inversion _ _ hfirst
  obtain ⟨secondLength, rfl, hsecondCount, hsecondValue⟩ := lenPrefixed_ok_inversion _ _ hsecond
  simp only [List.append_assoc] at hequal
  obtain ⟨hlengths, hrest⟩ := List.append_inj hequal (by rw [hfirstCount, hsecondCount])
  have hsameLength : first.length = second.length := by
    rw [hlengths] at hfirstValue; omega
  exact List.append_inj hrest hsameLength

theorem utf8Bytes_injective (first second : List Char) (h : utf8Bytes first = utf8Bytes second) : first = second := by
  have hbytes : (String.ofList first).toByteArray = (String.ofList second).toByteArray := by
    rw [← String.utf8Encode_toList, ← String.utf8Encode_toList, String.toList_ofList, String.toList_ofList]
    exact ByteArray.ext (Array.toList_inj.1 h)
  have := congrArg String.toList (String.toByteArray_inj.1 hbytes)
  simpa [String.toList_ofList] using this

theorem nibblesOfByte_injective (first second : UInt8) (h : nibblesOfByte first = nibblesOfByte second) :
    first = second := by
  simp only [nibblesOfByte, List.cons.injEq, Fin.mk.injEq, and_true] at h
  apply UInt8.toNat_inj.1
  omega

theorem nibblesOfBytes_injective : ∀ (first second : HexBytes), nibblesOfBytes first = nibblesOfBytes second →
    first = second
  | [], [], _ => rfl
  | [], _ :: _, h => by simp [nibblesOfBytes, nibblesOfByte] at h
  | _ :: _, [], h => by simp [nibblesOfBytes, nibblesOfByte] at h
  | firstHead :: firstTail, secondHead :: secondTail, h => by
    simp only [nibblesOfBytes, List.flatMap_cons] at h
    obtain ⟨hhead, htail⟩ := List.append_inj h (by simp [nibblesOfByte])
    rw [nibblesOfByte_injective _ _ hhead, nibblesOfBytes_injective firstTail secondTail htail]

theorem nibblesOfBytes_length (bytes : HexBytes) : (nibblesOfBytes bytes).length = 2 * bytes.length := by
  induction bytes with
  | nil => rfl
  | cons head tail ih => simp [nibblesOfBytes, List.flatMap_cons, nibblesOfByte] at ih ⊢; omega

/-! ### Preimage injectivity (P8.2) -/

/-- P8.2: the preimage `utf8(tag) ‖ lp(registrar) ‖ lp(owner) ‖ uint64be(id)` is injective in
(registrar, owner, id) for a fixed tag. Success of `lenPrefixed` and `intToBytesN` is the length bound. -/
theorem derivedAddressPreimage_injective (domainTag : List Char)
    (registrarText ownerText otherRegistrarText otherOwnerText : List Char) (registryId otherRegistryId : Int)
    (preimage : HexBytes)
    (hfirst : derivedAddressPreimage domainTag registrarText ownerText registryId = .ok preimage)
    (hsecond : derivedAddressPreimage domainTag otherRegistrarText otherOwnerText otherRegistryId = .ok preimage) :
    registrarText = otherRegistrarText ∧ ownerText = otherOwnerText ∧ registryId = otherRegistryId := by
  unfold derivedAddressPreimage at hfirst hsecond
  obtain ⟨registrarPrefixed, hregistrar, hfirst⟩ := except_bind_ok hfirst
  obtain ⟨ownerPrefixed, howner, hfirst⟩ := except_bind_ok hfirst
  obtain ⟨idBytes, hid, hfirst⟩ := except_bind_ok hfirst
  obtain ⟨otherRegistrarPrefixed, hotherRegistrar, hsecond⟩ := except_bind_ok hsecond
  obtain ⟨otherOwnerPrefixed, hotherOwner, hsecond⟩ := except_bind_ok hsecond
  obtain ⟨otherIdBytes, hotherId, hsecond⟩ := except_bind_ok hsecond
  cases hfirst
  injection hsecond with hsecond
  simp only [List.append_assoc] at hsecond
  have hsecond := List.append_cancel_left hsecond
  obtain ⟨hregistrarEq, hsecond⟩ :=
    lenPrefixed_append_cancel _ _ _ _ _ _ hregistrar hotherRegistrar hsecond.symm
  obtain ⟨hownerEq, hidEq⟩ := lenPrefixed_append_cancel _ _ _ _ _ _ howner hotherOwner hsecond
  rw [← hidEq] at hotherId
  exact ⟨utf8Bytes_injective _ _ hregistrarEq, utf8Bytes_injective _ _ hownerEq,
    intToBytesN_injective 8 _ _ _ hid hotherId⟩

/-- P8.2: the claimed-root preimage `utf8(tag) ‖ lp(consumer) ‖ lp(namespace)` is injective in
(consumer, namespace). -/
theorem claimedRootPreimage_injective (consumerText namespaceText otherConsumerText otherNamespaceText : List Char)
    (preimage : HexBytes)
    (hfirst : claimedRootPreimage consumerText namespaceText = .ok preimage)
    (hsecond : claimedRootPreimage otherConsumerText otherNamespaceText = .ok preimage) :
    consumerText = otherConsumerText ∧ namespaceText = otherNamespaceText := by
  unfold claimedRootPreimage at hfirst hsecond
  obtain ⟨consumerPrefixed, hconsumer, hfirst⟩ := except_bind_ok hfirst
  obtain ⟨namespacePrefixed, hnamespace, hfirst⟩ := except_bind_ok hfirst
  obtain ⟨otherConsumerPrefixed, hotherConsumer, hsecond⟩ := except_bind_ok hsecond
  obtain ⟨otherNamespacePrefixed, hotherNamespace, hsecond⟩ := except_bind_ok hsecond
  cases hfirst
  injection hsecond with hsecond
  simp only [List.append_assoc] at hsecond
  have hsecond := List.append_cancel_left hsecond
  obtain ⟨hconsumerEq, hrest⟩ := lenPrefixed_append_cancel _ _ _ _ _ _ hconsumer hotherConsumer hsecond.symm
  obtain ⟨hnamespaceEq, _⟩ := lenPrefixed_append_cancel _ _ _ _ [] [] hnamespace hotherNamespace (by simp [hrest])
  exact ⟨utf8Bytes_injective _ _ hconsumerEq, utf8Bytes_injective _ _ hnamespaceEq⟩

/-! ### Address and digest injectivity (P8.3) -/

/-- Two distinct inputs with one `keccak` output. -/
def IsKeccakCollision (keccak : HexBytes → HexBytes) (first second : HexBytes) : Prop :=
  first ≠ second ∧ keccak first = keccak second

theorem keccak256Bytes_ok_inversion (keccak : HexBytes → HexBytes) (preimage digest : HexBytes)
    (h : keccak256Bytes keccak preimage = .ok digest) : digest = keccak preimage ∧ digest.length = 32 := by
  unfold keccak256Bytes at h
  split at h
  · cases h
  · split at h
    · cases h; exact ⟨rfl, by assumption⟩
    · cases h

/-- P8.3: equal emitter addresses come from equal (registrar, owner, emitterId), or the two emitter preimages
are a keccak collision. Assumes `partyToText` is injective. -/
theorem emitterAddressFor_injective_or_keccak_collision {Party : Type} (keccak : HexBytes → HexBytes)
    (partyToText : Party → List Char)
    (partyToTextIsInjective : ∀ first second, partyToText first = partyToText second → first = second)
    (registrar owner otherRegistrar otherOwner : Party) (emitterId otherEmitterId : Int) (address : HexBytes)
    (hfirst : emitterAddressFor keccak partyToText registrar owner emitterId = .ok address)
    (hsecond : emitterAddressFor keccak partyToText otherRegistrar otherOwner otherEmitterId = .ok address) :
    (registrar = otherRegistrar ∧ owner = otherOwner ∧ emitterId = otherEmitterId) ∨
      ∃ preimage otherPreimage,
        derivedAddressPreimage emitterAddressTag (partyToText registrar) (partyToText owner) emitterId = .ok preimage ∧
        derivedAddressPreimage emitterAddressTag (partyToText otherRegistrar) (partyToText otherOwner) otherEmitterId
          = .ok otherPreimage ∧
        IsKeccakCollision keccak preimage otherPreimage := by
  unfold emitterAddressFor derivedAddress derivedAddressFromText at hfirst hsecond
  obtain ⟨firstAddress, hfirstAddress, hfirst⟩ := except_bind_ok hfirst
  obtain ⟨preimage, hpreimage, hfirstHash⟩ := except_bind_ok hfirstAddress
  obtain ⟨secondAddress, hsecondAddress, hsecond⟩ := except_bind_ok hsecond
  obtain ⟨otherPreimage, hotherPreimage, hsecondHash⟩ := except_bind_ok hsecondAddress
  have hfirstEq : firstAddress = address := by split at hfirst <;> cases hfirst; rfl
  have hsecondEq : secondAddress = address := by split at hsecond <;> cases hsecond; rfl
  subst hfirstEq hsecondEq
  have hfirstKeccak := (keccak256Bytes_ok_inversion _ _ _ hfirstHash).1
  have hsecondKeccak := (keccak256Bytes_ok_inversion _ _ _ hsecondHash).1
  by_cases hsame : preimage = otherPreimage
  · subst hsame
    obtain ⟨hregistrar, howner, hid⟩ := derivedAddressPreimage_injective _ _ _ _ _ _ _ _ hpreimage hotherPreimage
    exact Or.inl ⟨partyToTextIsInjective _ _ hregistrar, partyToTextIsInjective _ _ howner, hid⟩
  · exact Or.inr ⟨preimage, otherPreimage, hpreimage, hotherPreimage, hsame,
      by rw [← hfirstKeccak, ← hsecondKeccak]⟩

theorem claimedRootDigest_ok_inversion {Party : Type} (keccak : HexBytes → HexBytes) (partyToText : Party → List Char)
    (consumer : Party) (namespaceText : NamespaceText) (digest : NibbleText)
    (h : claimedRootDigest keccak partyToText consumer namespaceText = .ok digest) :
    ∃ preimage, claimedRootPreimage (partyToText consumer) namespaceText = .ok preimage ∧
      (keccak preimage).length = 32 ∧ digest = nibblesOfBytes (keccak preimage) ∧ digest.length = 64 ∧
      1 ≤ namespaceText.length := by
  unfold claimedRootDigest at h
  by_cases hnamespaceLength : namespaceText.length < replayNamespaceMinLength
  · simp only [hnamespaceLength, ite_true] at h; cases h
  · simp only [hnamespaceLength, ite_false] at h
    obtain ⟨preimage, hpreimage, hafterPreimage⟩ := except_bind_ok h
    obtain ⟨digestBytes, hdigestBytes, hafterHash⟩ := except_bind_ok hafterPreimage
    obtain ⟨hkeccak, hkeccakLength⟩ := keccak256Bytes_ok_inversion _ _ _ hdigestBytes
    subst hkeccak
    have hparse : parseVaaDigestOfBytes (keccak preimage) = .ok (nibblesOfBytes (keccak preimage)) := by
      simp [parseVaaDigestOfBytes, hkeccakLength]
    have hlength : (nibblesOfBytes (keccak preimage)).length = 64 := by
      rw [nibblesOfBytes_length, hkeccakLength]
    have hcheck : checkVaaDigestIsWellFormed (nibblesOfBytes (keccak preimage)) = true := by
      simp [checkVaaDigestIsWellFormed, hlength, digestNibbleCount]
    rw [hparse, except_ok_bind] at hafterHash
    simp only [hcheck, ↓reduceIte] at hafterHash
    cases hafterHash
    refine ⟨preimage, hpreimage, hkeccakLength, rfl, hlength, ?_⟩
    simp only [replayNamespaceMinLength] at hnamespaceLength; omega

/-- P8.3: equal claim digests come from equal (consumer, namespace), or the two claim preimages are a keccak
collision. Assumes `partyToText` is injective. -/
theorem claimedRootDigest_injective_or_keccak_collision {Party : Type} (keccak : HexBytes → HexBytes)
    (partyToText : Party → List Char)
    (partyToTextIsInjective : ∀ first second, partyToText first = partyToText second → first = second)
    (consumer otherConsumer : Party) (namespaceText otherNamespaceText : NamespaceText) (digest : NibbleText)
    (hfirst : claimedRootDigest keccak partyToText consumer namespaceText = .ok digest)
    (hsecond : claimedRootDigest keccak partyToText otherConsumer otherNamespaceText = .ok digest) :
    (consumer = otherConsumer ∧ namespaceText = otherNamespaceText) ∨
      ∃ preimage otherPreimage,
        claimedRootPreimage (partyToText consumer) namespaceText = .ok preimage ∧
        claimedRootPreimage (partyToText otherConsumer) otherNamespaceText = .ok otherPreimage ∧
        IsKeccakCollision keccak preimage otherPreimage := by
  obtain ⟨preimage, hpreimage, _, hdigest, _⟩ := claimedRootDigest_ok_inversion _ _ _ _ _ hfirst
  obtain ⟨otherPreimage, hotherPreimage, _, hotherDigest, _⟩ := claimedRootDigest_ok_inversion _ _ _ _ _ hsecond
  have hkeccak : keccak preimage = keccak otherPreimage :=
    nibblesOfBytes_injective _ _ (hdigest ▸ hotherDigest ▸ rfl)
  by_cases hsame : preimage = otherPreimage
  · subst hsame
    obtain ⟨hconsumer, hnamespace⟩ := claimedRootPreimage_injective _ _ _ _ _ hpreimage hotherPreimage
    exact Or.inl ⟨partyToTextIsInjective _ _ hconsumer, hnamespace⟩
  · exact Or.inr ⟨preimage, otherPreimage, hpreimage, hotherPreimage, hsame, hkeccak⟩

/-! ### Domain separation (P8.4) -/

/-- The two tags differ at byte 8 (`-` against `:`); neither is a prefix of the other. -/
theorem domain_tags_differ_in_the_first_nine_bytes :
    (utf8Bytes claimedRootDomainTag).take 9 ≠ (utf8Bytes emitterAddressTag).take 9 ∧
      9 ≤ (utf8Bytes claimedRootDomainTag).length ∧ 9 ≤ (utf8Bytes emitterAddressTag).length := by
  decide

/-- P8.4: no claimed-root preimage equals an emitter-address preimage. -/
theorem claim_and_emitter_preimages_are_disjoint (consumerText namespaceText registrarText ownerText : List Char)
    (emitterId : Int) (claimPreimage emitterPreimage : HexBytes)
    (hclaim : claimedRootPreimage consumerText namespaceText = .ok claimPreimage)
    (hemitter : derivedAddressPreimage emitterAddressTag registrarText ownerText emitterId = .ok emitterPreimage) :
    claimPreimage ≠ emitterPreimage := by
  obtain ⟨hdiffer, hclaimLength, hemitterLength⟩ := domain_tags_differ_in_the_first_nine_bytes
  unfold claimedRootPreimage at hclaim
  unfold derivedAddressPreimage at hemitter
  obtain ⟨_, _, hclaim⟩ := except_bind_ok hclaim
  obtain ⟨_, _, hclaim⟩ := except_bind_ok hclaim
  obtain ⟨_, _, hemitter⟩ := except_bind_ok hemitter
  obtain ⟨_, _, hemitter⟩ := except_bind_ok hemitter
  obtain ⟨_, _, hemitter⟩ := except_bind_ok hemitter
  cases hclaim; cases hemitter
  intro hequal
  apply hdiffer
  have := congrArg (List.take 9) hequal
  simp only [List.append_assoc] at this
  rwa [List.take_append_of_le_length hclaimLength, List.take_append_of_le_length hemitterLength] at this

/-- P8.4: a claim digest and an emitter address share their keccak output only through a keccak collision. -/
theorem claim_and_emitter_hashes_coincide_only_by_collision (keccak : HexBytes → HexBytes)
    (consumerText namespaceText registrarText ownerText : List Char) (emitterId : Int)
    (claimPreimage emitterPreimage : HexBytes)
    (hclaim : claimedRootPreimage consumerText namespaceText = .ok claimPreimage)
    (hemitter : derivedAddressPreimage emitterAddressTag registrarText ownerText emitterId = .ok emitterPreimage)
    (hsameHash : keccak claimPreimage = keccak emitterPreimage) :
    IsKeccakCollision keccak claimPreimage emitterPreimage :=
  ⟨claim_and_emitter_preimages_are_disjoint _ _ _ _ _ _ _ hclaim hemitter, hsameHash⟩

end

end ReplayRegistry

#print axioms ReplayRegistry.intToBytesN_of_value_in_range
#print axioms ReplayRegistry.intToBytesN_ok_inversion
#print axioms ReplayRegistry.intToBytesN_fails_outside_range
#print axioms ReplayRegistry.intToBytesN_injective
#print axioms ReplayRegistry.derivedAddressPreimage_injective
#print axioms ReplayRegistry.claimedRootPreimage_injective
#print axioms ReplayRegistry.emitterAddressFor_injective_or_keccak_collision
#print axioms ReplayRegistry.claimedRootDigest_injective_or_keccak_collision
#print axioms ReplayRegistry.domain_tags_differ_in_the_first_nine_bytes
#print axioms ReplayRegistry.claim_and_emitter_preimages_are_disjoint
#print axioms ReplayRegistry.claim_and_emitter_hashes_coincide_only_by_collision
