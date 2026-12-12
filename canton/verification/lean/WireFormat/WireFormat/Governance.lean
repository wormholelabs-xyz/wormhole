import WireFormat.Hex
import WireFormat.GoVaa
import WireFormat.DamlVaa

/-!
# P4: `Wormhole.Core.Governance` against the `sdk/vaa/payloads.go` serializers

`parseGovernance_hexOfBytes` shows the Daml parser equals `coreGovernanceActionOfPacket`, a
byte-level statement of the packet layout. The shape, amount and round-trip theorems follow from it.
-/

set_option linter.deprecated false

namespace WireFormat

/-- Daml `GovernanceAction`. -/
inductive GovernanceAction where
  | contractUpgrade (chain : Int) (newContract : UniversalAddress)
  | guardianSetUpgrade (chain : Int) (newIndex : Int) (newKeys : List GuardianAddress)
  | setMessageFee (chain : Int) (fee : Int)
  | transferFees (chain : Int) (amount : Int) (recipient : UniversalAddress)
  deriving DecidableEq, Repr

/-- Go `CoreModule`: ASCII "Core" left-padded to 32 bytes. -/
def coreModuleBytes : List Byte := List.replicate 28 0 ++ [0x43, 0x6f, 0x72, 0x65]

/-- Daml `coreModule`. -/
def coreModule : HexBytes := ⟨"00000000000000000000000000000000000000000000000000000000436f7265".toList⟩

theorem coreModule_eq_hexOfBytes : coreModule = ⟨hexOfBytes coreModuleBytes⟩ := by decide

theorem coreModule_passes_constructor_rule : HexBytes.parseHexText coreModule.hexText = some coreModule := by
  decide

/-- Daml `contractUpgradePacketBytes`. -/
def contractUpgradePacketBytes : Int := 67

/-- Daml `guardianSetUpgradePacketBytes`. -/
def guardianSetUpgradePacketBytes (keyCount : Int) : Int := 40 + 20 * keyCount

/-- Daml `setMessageFeePacketBytes`. -/
def setMessageFeePacketBytes : Int := 67

/-- Daml `transferFeesPacketBytes`. -/
def transferFeesPacketBytes : Int := 99

/-- Daml `governanceHeaderBytes`. -/
def governanceHeaderBytes : Int := 35

/-- Daml `guardianSetUpgradeFixedBytes`. -/
def guardianSetUpgradeFixedBytes : Int := 40

/-- Daml `uint256WordBytes`. -/
def uint256WordBytes : Int := 32

/-- Daml `intWordBytes`. -/
def intWordBytes : Int := 8

/-- Daml `intToHexByte` (`hexDigitCharOf` of each nibble). -/
def intToHexByte (byteValue : Int) : Option HexBytes :=
  if byteValue < 0 ∨ byteValue > 255 then none
  else some ⟨[hexDigitCharOfNibble (byteValue / 16).toNat, hexDigitCharOfNibble (byteValue % 16).toNat]⟩

/-- The recursion of Daml `intToBytesN` on a non-negative value, by remaining width. -/
def intToBytesNOfWidth (nonNegativeValue : Int) : Nat → Option HexBytes
  | 0 => if nonNegativeValue = 0 then some ⟨[]⟩ else none
  | widthBytes + 1 => do
    let high ← intToBytesNOfWidth (nonNegativeValue / 256) widthBytes
    let low ← intToHexByte (nonNegativeValue % 256)
    pure ⟨high.hexText ++ low.hexText⟩

/-- Daml `intToBytesN`; the recursive value stays non-negative, so the per-step sign checks hold. -/
def intToBytesN (nonNegativeValue widthBytes : Int) : Option HexBytes :=
  if widthBytes < 0 then none
  else if nonNegativeValue < 0 then none
  else intToBytesNOfWidth nonNegativeValue widthBytes.toNat

/-- Daml `parseGovernanceAmountWord` (the field name only feeds the error text; `leadingByteCount` inlined). -/
def parseGovernanceAmountWord (amountWord : HexBytes) : Option Int :=
  if byteLength amountWord ≠ uint256WordBytes then none
  else do
    let leadingBytes ← sliceBytes 0 (uint256WordBytes - intWordBytes) amountWord
    let zeroBytes ← intToBytesN 0 (uint256WordBytes - intWordBytes)
    if leadingBytes ≠ zeroBytes then none
    else do
      let intWord ← sliceBytes (uint256WordBytes - intWordBytes) intWordBytes amountWord
      let topBitSet ← highBitSet intWord
      if topBitSet then none
      else do
        let amount ← bytesToInt intWord
        if amount < 0 then none else some amount

/-- Daml `requirePacketByteLength`. -/
def requirePacketByteLength (expectedBytes : Int) (packet : HexBytes)
    (parseAction : Unit → Option GovernanceAction) : Option GovernanceAction :=
  if byteLength packet = expectedBytes then parseAction () else none

/-- Daml `requireMinimumPacketByteLength`. -/
def requireMinimumPacketByteLength (minimumBytes : Int) (packet : HexBytes)
    (parseAction : Unit → Option GovernanceAction) : Option GovernanceAction :=
  if byteLength packet ≥ minimumBytes then parseAction () else none

/-- Daml `parseGuardianAddresses`. -/
def parseGuardianAddresses (packet : HexBytes) (offset count : Int) : Option (List GuardianAddress) :=
  (damlIntRange count).mapM fun keyPosition => do
    let keyBytes ← sliceBytes (offset + keyPosition * 20) 20 packet
    GuardianAddress.parseHexText keyBytes.hexText

/-- Daml `parseGovernance`. -/
def parseGovernance (payload : MessagePayload) : Option GovernanceAction :=
  let packet : HexBytes := ⟨payload.hexText⟩
  requireMinimumPacketByteLength governanceHeaderBytes packet fun _ => do
    let moduleId ← sliceBytes 0 32 packet
    let action ← bytesToInt (← sliceBytes 32 1 packet)
    let chain ← bytesToInt (← sliceBytes 33 2 packet)
    if moduleId ≠ coreModule then none
    else if action = 1 then
      requirePacketByteLength contractUpgradePacketBytes packet fun _ => do
        let newContract ← UniversalAddress.parseHexText (← sliceBytes 35 32 packet).hexText
        pure (.contractUpgrade chain newContract)
    else if action = 2 then
      requireMinimumPacketByteLength guardianSetUpgradeFixedBytes packet fun _ => do
        let keyCount ← bytesToInt (← sliceBytes 39 1 packet)
        requirePacketByteLength (guardianSetUpgradePacketBytes keyCount) packet fun _ => do
          let newIndex ← bytesToInt (← sliceBytes 35 4 packet)
          let newKeys ← parseGuardianAddresses packet 40 keyCount
          pure (.guardianSetUpgrade chain newIndex newKeys)
    else if action = 3 then
      requirePacketByteLength setMessageFeePacketBytes packet fun _ => do
        let fee ← parseGovernanceAmountWord (← sliceBytes 35 uint256WordBytes packet)
        pure (.setMessageFee chain fee)
    else if action = 4 then
      requirePacketByteLength transferFeesPacketBytes packet fun _ => do
        let amount ← parseGovernanceAmountWord (← sliceBytes 35 uint256WordBytes packet)
        let recipient ← UniversalAddress.parseHexText (← sliceBytes 67 32 packet).hexText
        pure (.transferFees chain amount recipient)
    else none

----------------------------------------------------------------------
-- Byte-level packet layout
----------------------------------------------------------------------

/-- The guardian address at key position `keyPosition` of a GuardianSetUpgrade packet. -/
def guardianAddressAt (packet : List Byte) (keyPosition : Nat) : GuardianAddress :=
  ⟨hexOfBytes ((packet.drop (40 + 20 * keyPosition)).take 20)⟩

/-- The core governance packet layout of `sdk/vaa/payloads.go`, with amounts below 2^63. -/
def coreGovernanceActionOfPacket (packet : List Byte) : Option GovernanceAction :=
  if packet.length < 35 then none
  else if packet.take 32 ≠ coreModuleBytes then none
  else
    let action := bigEndianValue ((packet.drop 32).take 1)
    let chain : Int := bigEndianValue ((packet.drop 33).take 2)
    if action = 1 then
      if packet.length = 67 then some (.contractUpgrade chain ⟨hexOfBytes ((packet.drop 35).take 32)⟩) else none
    else if action = 2 then
      if packet.length < 40 then none
      else
        let keyCount := bigEndianValue ((packet.drop 39).take 1)
        if packet.length = 40 + 20 * keyCount then
          some (.guardianSetUpgrade chain (bigEndianValue ((packet.drop 35).take 4))
            ((List.range keyCount).map (guardianAddressAt packet)))
        else none
    else if action = 3 then
      if packet.length = 67 ∧ bigEndianValue ((packet.drop 35).take 32) < 2 ^ 63 then
        some (.setMessageFee chain (bigEndianValue ((packet.drop 35).take 32)))
      else none
    else if action = 4 then
      if packet.length = 99 ∧ bigEndianValue ((packet.drop 35).take 32) < 2 ^ 63 then
        some (.transferFees chain (bigEndianValue ((packet.drop 35).take 32))
          ⟨hexOfBytes ((packet.drop 67).take 32)⟩)
      else none
    else none

----------------------------------------------------------------------
-- Lemmas
----------------------------------------------------------------------

theorem mapM_eq_some_map_of_forall {α β : Type} {parse : α → Option β} {view : α → β} (items : List α)
    (eachParses : ∀ item ∈ items, parse item = some (view item)) :
    items.mapM parse = some (items.map view) := by
  induction items with
  | nil => rfl
  | cons first rest ih =>
    rw [List.mapM_cons, eachParses first (by simp), ih (fun item member => eachParses item (by simp [member]))]
    rfl

theorem bigEndianValue_eq_zero_iff (bytes : List Byte) :
    bigEndianValue bytes = 0 ↔ bytes = List.replicate bytes.length 0 := by
  induction bytes with
  | nil => simp [bigEndianValue]
  | cons first rest ih =>
    rw [bigEndianValue_cons]
    have positive : 256 ^ rest.length > 0 := Nat.pow_pos (by omega)
    constructor
    · intro isZero
      have firstZero : first.val * 256 ^ rest.length = 0 := by omega
      have restZero : bigEndianValue rest = 0 := by omega
      rw [Nat.mul_eq_zero] at firstZero
      have firstIsZero : first = 0 := by
        rcases firstZero with zero | zero
        · exact Fin.ext zero
        · omega
      rw [ih.mp restZero, firstIsZero]
      simp [List.replicate_succ]
    · intro isReplicate
      simp only [List.length_cons, List.replicate_succ, List.cons.injEq] at isReplicate
      obtain ⟨rfl, restReplicate⟩ := isReplicate
      have : bigEndianValue rest = 0 := ih.mpr restReplicate
      simp [this]

theorem intToBytesN_zero_24 : intToBytesN 0 24 = some ⟨hexOfBytes (List.replicate 24 0)⟩ := by decide

theorem byteLength_eq_iff (bytes : List Byte) (expectedBytes : Nat) :
    byteLength ⟨hexOfBytes bytes⟩ = (expectedBytes : Int) ↔ bytes.length = expectedBytes := by
  rw [byteLength_hexOfBytes]; omega

theorem sliceBytes_inRange_nat {startByte lengthBytes : Nat} {bytes : List Byte}
    (inRange : startByte + lengthBytes ≤ bytes.length) :
    sliceBytes startByte lengthBytes ⟨hexOfBytes bytes⟩ =
      some ⟨hexOfBytes ((bytes.drop startByte).take lengthBytes)⟩ := by
  rw [sliceBytes_hexOfBytes_nat, if_pos inRange]

theorem sliceBytes_hexOfBytes_literal (startByte lengthBytes : Nat) (bytes : List Byte)
    (inRange : startByte + lengthBytes ≤ bytes.length) :
    sliceBytes (no_index (OfNat.ofNat startByte : Int)) (no_index (OfNat.ofNat lengthBytes : Int))
      ⟨hexOfBytes bytes⟩ = some ⟨hexOfBytes ((bytes.drop startByte).take lengthBytes)⟩ := by
  have := sliceBytes_hexOfBytes_nat startByte lengthBytes bytes
  rw [if_pos inRange] at this
  exact this

/-- `parseGovernanceAmountWord` accepts a 32-byte word exactly when its value is below 2^63. -/
theorem parseGovernanceAmountWord_hexOfBytes (word : List Byte) (width : word.length = 32) :
    parseGovernanceAmountWord ⟨hexOfBytes word⟩ =
      if bigEndianValue word < 2 ^ 63 then some (bigEndianValue word : Int) else none := by
  have lowLength : (word.drop 24).length = 8 := by simp; omega
  have valueSplit : bigEndianValue word = bigEndianValue (word.take 24) * 256 ^ 8 + bigEndianValue (word.drop 24) := by
    conv => lhs; rw [← List.take_append_drop 24 word]
    rw [bigEndianValue_append, lowLength]
  have lowBound := bigEndianValue_lt (word.drop 24)
  rw [lowLength] at lowBound
  obtain ⟨first, rest, lowCons⟩ : ∃ first rest, word.drop 24 = first :: rest := by
    match h : word.drop 24, lowLength with
    | first :: rest, _ => exact ⟨first, rest, rfl⟩
  have restLength : rest.length = 7 := by rw [lowCons] at lowLength; simp at lowLength; omega
  have lowValue := bigEndianValue_cons first rest
  rw [← lowCons, restLength] at lowValue
  have restBound := bigEndianValue_lt rest
  rw [restLength] at restBound
  have highBit : highBitSet ⟨hexOfBytes (word.drop 24)⟩ = some (decide (first.val ≥ 128)) := by
    rw [lowCons, highBitSet_hexOfBytes]
  have lowInt := bytesToInt_hexOfBytes (word.drop 24)
  rw [lowLength] at lowInt
  unfold parseGovernanceAmountWord
  rw [show uint256WordBytes = 32 from rfl, show intWordBytes = 8 from rfl, show (32 : Int) - 8 = 24 from rfl,
    byteLength_hexOfBytes, if_neg (by omega), sliceBytes_hexOfBytes_literal 0 24 word (by omega), intToBytesN_zero_24,
    sliceBytes_hexOfBytes_literal 24 8 word (by omega), List.drop_zero,
    List.take_of_length_le (l := word.drop 24) (by omega)]
  simp only [bind, Option.bind]
  rw [highBit]
  by_cases leadingZero : word.take 24 = List.replicate 24 0
  · have leadingValue : bigEndianValue (word.take 24) = 0 := by
      rw [bigEndianValue_eq_zero_iff, leadingZero]; simp
    rw [leadingValue] at valueSplit
    rw [leadingZero, if_neg (by simp)]
    by_cases high : first.val ≥ 128
    · have : ¬(bigEndianValue word < 2 ^ 63) := by
        have : 128 * 256 ^ 7 ≤ first.val * 256 ^ 7 := Nat.mul_le_mul_right _ high
        omega
      rw [if_neg this]
      simp [high]
    · have small : bigEndianValue (word.drop 24) < 2 ^ 63 := by
        have : first.val * 256 ^ 7 ≤ 127 * 256 ^ 7 := Nat.mul_le_mul_right _ (by omega)
        omega
      have wordSmall : bigEndianValue word < 2 ^ 63 := by omega
      rw [if_pos ⟨by omega, small⟩] at lowInt
      rw [if_pos wordSmall]
      simp only [high, decide_false, Bool.false_eq_true, if_false, lowInt]
      rw [if_neg (by omega)]
      congr 2
      omega
  · have leadingDiffers : (⟨hexOfBytes (word.take 24)⟩ : HexBytes) ≠ ⟨hexOfBytes (List.replicate 24 0)⟩ :=
      fun same => leadingZero (hexOfBytes_injective (HexBytes.mk.inj same))
    have leadingNonZero : bigEndianValue (word.take 24) ≠ 0 := by
      rw [ne_eq, bigEndianValue_eq_zero_iff]
      have : (word.take 24).length = 24 := by simp; omega
      rw [this]; exact leadingZero
    have : ¬(bigEndianValue word < 2 ^ 63) := by
      have : 1 * 256 ^ 8 ≤ bigEndianValue (word.take 24) * 256 ^ 8 := Nat.mul_le_mul_right _ (by omega)
      omega
    rw [if_pos leadingDiffers, if_neg this]

theorem parseGuardianAddresses_hexOfBytes (packet : List Byte) (keyCount : Nat)
    (exactLength : packet.length = 40 + 20 * keyCount) :
    parseGuardianAddresses ⟨hexOfBytes packet⟩ 40 keyCount =
      some ((List.range keyCount).map (guardianAddressAt packet)) := by
  unfold parseGuardianAddresses damlIntRange
  rw [Int.toNat_natCast, List.mapM_map]
  apply mapM_eq_some_map_of_forall
  intro keyPosition member
  rw [List.mem_range] at member
  have keySlice : sliceBytes (40 + (keyPosition : Int) * 20) 20 ⟨hexOfBytes packet⟩ =
      some ⟨hexOfBytes ((packet.drop (40 + 20 * keyPosition)).take 20)⟩ := by
    have startNat : (40 + (keyPosition : Int) * 20).toNat = 40 + 20 * keyPosition := by omega
    rw [sliceBytes_hexOfBytes_inRange (by omega) (by omega) (by rw [startNat]; simp; omega), startNat]
    rfl
  simp only [Function.comp, Int.ofNat_eq_coe, keySlice, bind, Option.bind_some, GuardianAddress.parseHexText,
    parseExactByteWidthHex_hexOfBytes, guardianAddressAt]
  rw [if_pos (by simp; omega)]
  rfl

/-- Daml `parseGovernance` equals the byte-level packet layout on every hex payload. -/
theorem parseGovernance_hexOfBytes (packet : List Byte) :
    parseGovernance ⟨hexOfBytes packet⟩ = coreGovernanceActionOfPacket packet := by
  unfold parseGovernance coreGovernanceActionOfPacket requireMinimumPacketByteLength requirePacketByteLength
    guardianSetUpgradePacketBytes
  dsimp only
  rw [show governanceHeaderBytes = 35 from rfl, show contractUpgradePacketBytes = 67 from rfl,
    show guardianSetUpgradeFixedBytes = 40 from rfl, show setMessageFeePacketBytes = 67 from rfl,
    show transferFeesPacketBytes = 99 from rfl, show uint256WordBytes = 32 from rfl, byteLength_hexOfBytes]
  by_cases short : packet.length < 35
  · rw [if_neg (by omega), if_pos short]
  rw [if_pos (by omega), if_neg short]
  have actionLength : ((packet.drop 32).take 1).length = 1 := by simp; omega
  have chainLength : ((packet.drop 33).take 2).length = 2 := by simp; omega
  have actionBound := bigEndianValue_lt ((packet.drop 32).take 1)
  have chainBound := bigEndianValue_lt ((packet.drop 33).take 2)
  rw [actionLength] at actionBound
  rw [chainLength] at chainBound
  have actionValue := bytesToInt_hexOfBytes ((packet.drop 32).take 1)
  have chainValue := bytesToInt_hexOfBytes ((packet.drop 33).take 2)
  rw [actionLength, if_pos (by omega)] at actionValue
  rw [chainLength, if_pos (by omega)] at chainValue
  rw [sliceBytes_hexOfBytes_literal 0 32 packet (by omega), sliceBytes_hexOfBytes_literal 32 1 packet (by omega),
    sliceBytes_hexOfBytes_literal 33 2 packet (by omega)]
  simp only [bind, Option.bind]
  rw [actionValue, chainValue]
  simp only [List.drop_zero, coreModule_eq_hexOfBytes]
  by_cases rightModule : packet.take 32 = coreModuleBytes
  case neg =>
    have moduleDiffers : (⟨hexOfBytes (packet.take 32)⟩ : HexBytes) ≠ ⟨hexOfBytes coreModuleBytes⟩ :=
      fun same => rightModule (hexOfBytes_injective (HexBytes.mk.inj same))
    rw [if_pos moduleDiffers, if_pos rightModule]
  rw [if_neg (show ¬((⟨hexOfBytes (packet.take 32)⟩ : HexBytes) ≠ ⟨hexOfBytes coreModuleBytes⟩) by
      rw [rightModule]; exact fun differs => differs rfl),
    if_neg (show ¬(packet.take 32 ≠ coreModuleBytes) from fun differs => differs rightModule)]
  generalize bigEndianValue ((packet.drop 32).take 1) = action at actionBound ⊢
  generalize bigEndianValue ((packet.drop 33).take 2) = chain
  by_cases isContractUpgrade : action = 1
  · rw [if_pos (by omega : (action : Int) = 1), if_pos isContractUpgrade]
    by_cases exactLength : packet.length = 67
    · rw [if_pos (by omega : (packet.length : Int) = 67), if_pos exactLength,
        sliceBytes_hexOfBytes_literal 35 32 packet (by omega)]
      have addressLength : ((packet.drop 35).take 32).length = 32 := by simp; omega
      simp only [UniversalAddress.parseHexText, parseExactByteWidthHex_hexOfBytes, addressLength]
      rfl
    · rw [if_neg (by omega : ¬((packet.length : Int) = 67)), if_neg exactLength]
  rw [if_neg (by omega : ¬((action : Int) = 1)), if_neg isContractUpgrade]
  by_cases isGuardianSetUpgrade : action = 2
  · rw [if_pos (by omega : (action : Int) = 2), if_pos isGuardianSetUpgrade]
    by_cases tooShort : packet.length < 40
    · rw [if_neg (by omega : ¬((packet.length : Int) ≥ 40)), if_pos tooShort]
    rw [if_pos (by omega : (packet.length : Int) ≥ 40), if_neg tooShort,
      sliceBytes_hexOfBytes_literal 39 1 packet (by omega)]
    have countLength : ((packet.drop 39).take 1).length = 1 := by simp; omega
    have countBound := bigEndianValue_lt ((packet.drop 39).take 1)
    rw [countLength] at countBound
    have countValue := bytesToInt_hexOfBytes ((packet.drop 39).take 1)
    rw [countLength, if_pos (by omega)] at countValue
    simp only [countValue]
    generalize bigEndianValue ((packet.drop 39).take 1) = keyCount
    by_cases exactLength : packet.length = 40 + 20 * keyCount
    · rw [if_pos (by omega : (packet.length : Int) = 40 + 20 * (keyCount : Int)), if_pos exactLength,
        sliceBytes_hexOfBytes_literal 35 4 packet (by omega)]
      have indexLength : ((packet.drop 35).take 4).length = 4 := by simp; omega
      have indexBound := bigEndianValue_lt ((packet.drop 35).take 4)
      rw [indexLength] at indexBound
      have indexValue := bytesToInt_hexOfBytes ((packet.drop 35).take 4)
      rw [indexLength, if_pos (by omega)] at indexValue
      simp only [indexValue, parseGuardianAddresses_hexOfBytes packet keyCount exactLength]
      rfl
    · rw [if_neg (by omega : ¬((packet.length : Int) = 40 + 20 * (keyCount : Int))), if_neg exactLength]
  rw [if_neg (by omega : ¬((action : Int) = 2)), if_neg isGuardianSetUpgrade]
  by_cases isSetMessageFee : action = 3
  · rw [if_pos (by omega : (action : Int) = 3), if_pos isSetMessageFee]
    by_cases exactLength : packet.length = 67
    · rw [if_pos (by omega : (packet.length : Int) = 67), sliceBytes_hexOfBytes_literal 35 32 packet (by omega)]
      simp only [parseGovernanceAmountWord_hexOfBytes _ (by simp; omega : ((packet.drop 35).take 32).length = 32)]
      by_cases small : bigEndianValue ((packet.drop 35).take 32) < 2 ^ 63
      · rw [if_pos small, if_pos ⟨exactLength, small⟩]; rfl
      · rw [if_neg small, if_neg (fun both => small both.2)]
    · rw [if_neg (by omega : ¬((packet.length : Int) = 67)), if_neg (fun both => exactLength both.1)]
  rw [if_neg (by omega : ¬((action : Int) = 3)), if_neg isSetMessageFee]
  by_cases isTransferFees : action = 4
  · rw [if_pos (by omega : (action : Int) = 4), if_pos isTransferFees]
    by_cases exactLength : packet.length = 99
    · rw [if_pos (by omega : (packet.length : Int) = 99), sliceBytes_hexOfBytes_literal 35 32 packet (by omega),
        sliceBytes_hexOfBytes_literal 67 32 packet (by omega)]
      simp only [parseGovernanceAmountWord_hexOfBytes _ (by simp; omega : ((packet.drop 35).take 32).length = 32)]
      have recipientLength : ((packet.drop 67).take 32).length = 32 := by simp; omega
      by_cases small : bigEndianValue ((packet.drop 35).take 32) < 2 ^ 63
      · rw [if_pos small, if_pos ⟨exactLength, small⟩]
        simp only [UniversalAddress.parseHexText, parseExactByteWidthHex_hexOfBytes, recipientLength]
        rfl
      · rw [if_neg small, if_neg (fun both => small both.2)]
    · rw [if_neg (by omega : ¬((packet.length : Int) = 99)), if_neg (fun both => exactLength both.1)]
  rw [if_neg (by omega : ¬((action : Int) = 4)), if_neg isTransferFees]

end WireFormat
