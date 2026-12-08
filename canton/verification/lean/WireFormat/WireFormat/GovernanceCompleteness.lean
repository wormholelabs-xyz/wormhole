import WireFormat.Hex
import WireFormat.GoVaa
import WireFormat.Governance
import WireFormat.GovernanceTheorems

/-!
# P4 completeness: every accepted packet is the Go `Serialize` output of its parsed fields

`GovernanceTheorems` proves Go output ⇒ Daml parse. This file proves the converse per action:
the packet is the `payloads.go` serializer output for a Go body built from the parsed fields
(chain as `uint16`, amounts as 32-byte big-endian words below 2^63, 20-byte keys, a count byte).

Three accepted packet classes have no Go serialization (D-5, D-6):
- GuardianSetUpgrade with a nonzero target chain (Go writes chain 0);
- TransferFees whose recipient word in the Go layout of its chain is zero (Go refuses a zero recipient).
On a CosmWasm-layout chain (18, 19, 32) the Go output carries amount and recipient swapped.
-/

set_option linter.deprecated false

namespace WireFormat

----------------------------------------------------------------------
-- Go bodies of the parsed fields
----------------------------------------------------------------------

/-- Go `BodyGuardianSetUpdate.Serialize` with the target chain as a parameter; Go writes chain 0. -/
def serializeGuardianSetUpdateForChain (chainId : Nat) (body : GoBodyGuardianSetUpdate) : List Byte :=
  coreModuleBytes ++ [2] ++ bigEndianBytes 2 chainId ++ bigEndianBytes 4 body.newIndex
    ++ [Fin.ofNat 256 body.keys.length] ++ body.keys.flatten

theorem serializeGuardianSetUpdate_eq_forChain_zero (body : GoBodyGuardianSetUpdate) :
    serializeGuardianSetUpdate body = serializeGuardianSetUpdateForChain 0 body := rfl

/-- The Go body of a parsed ContractUpgrade. -/
def goBodyOfContractUpgrade (chain : Int) (newContract : UniversalAddress) : GoBodyContractUpgrade where
  chainId := chain.toNat
  newContract := decodeHex newContract.hexText

/-- The Go body of a parsed GuardianSetUpgrade. -/
def goBodyOfGuardianSetUpgrade (newIndex : Int) (newKeys : List GuardianAddress) : GoBodyGuardianSetUpdate where
  keys := newKeys.map fun key => decodeHex key.hexText
  newIndex := newIndex.toNat

/-- The Go body of a parsed SetMessageFee. -/
def goBodyOfSetMessageFee (chain fee : Int) : GoBodyCoreBridgeSetMessageFee where
  chainId := chain.toNat
  messageFee := fee.toNat

/-- The Go body of a parsed TransferFees, spec layout. -/
def goBodyOfTransferFees (chain amount : Int) (recipient : UniversalAddress) : GoBodyCoreBridgeTransferFees where
  chainId := chain.toNat
  amount := some amount.toNat
  recipient := decodeHex recipient.hexText

/-- The Go body that serializes to a spec-layout packet on a CosmWasm-layout chain: fields swapped. -/
def goBodyOfTransferFeesSwapped (chain amount : Int) (recipient : UniversalAddress) : GoBodyCoreBridgeTransferFees where
  chainId := chain.toNat
  amount := some (bigEndianValue (decodeHex recipient.hexText))
  recipient := bigEndianBytes 32 amount.toNat

/-- The 32 bytes Go `Serialize` writes as the TransferFees recipient, by the layout of `chainId`. -/
def goTransferFeesRecipientWord (chainId : Nat) (packet : List Byte) : List Byte :=
  if transferFeesUsesCosmWasmLayout chainId then (packet.drop 35).take 32 else (packet.drop 67).take 32

----------------------------------------------------------------------
-- List helpers
----------------------------------------------------------------------

theorem drop_eq_take_append_drop (bytes : List Byte) (start width : Nat) :
    bytes.drop start = (bytes.drop start).take width ++ bytes.drop (start + width) := by
  conv => lhs; rw [← List.take_append_drop width (bytes.drop start)]
  rw [List.drop_drop]

theorem packet_eq_core_header_append (packet : List Byte) :
    packet = packet.take 32 ++ ((packet.drop 32).take 1 ++ ((packet.drop 33).take 2 ++ packet.drop 35)) := by
  rw [show packet.drop 35 = (packet.drop 33).drop 2 by rw [List.drop_drop], List.take_append_drop,
    show packet.drop 33 = (packet.drop 32).drop 1 by rw [List.drop_drop], List.take_append_drop,
    List.take_append_drop]

theorem eq_bigEndianBytes_of_value {bytes : List Byte} {width value : Nat} (sameWidth : bytes.length = width)
    (sameValue : bigEndianValue bytes = value) : bytes = bigEndianBytes width value := by
  rw [← sameWidth, ← sameValue, bigEndianBytes_bigEndianValue]

theorem bigEndianBytes_one (value : Nat) : bigEndianBytes 1 value = [Fin.ofNat 256 value] := by
  simp [bigEndianBytes]

theorem flatten_map_range_fixed_width (bytes : List Byte) (count : Nat) (exactLength : bytes.length = 20 * count) :
    ((List.range count).map fun position => (bytes.drop (20 * position)).take 20).flatten = bytes := by
  induction count generalizing bytes with
  | zero => simp at exactLength; simp [exactLength]
  | succ count ih =>
    rw [List.range_succ_eq_map, List.map_cons, List.map_map, List.flatten_cons]
    have shifted : ((fun position => (bytes.drop (20 * position)).take 20) ∘ Nat.succ) =
        fun position => ((bytes.drop 20).drop (20 * position)).take 20 := by
      funext position
      simp only [Function.comp, List.drop_drop]
      congr 2
      omega
    rw [shifted, ih (bytes.drop 20) (by simp; omega)]
    simp

/-- The target chain field of a core governance packet. -/
theorem chainField_of_core_header (action : Byte) (chainId : Nat) (rest : List Byte) :
    ((coreModuleBytes ++ [action] ++ bigEndianBytes 2 chainId ++ rest).drop 33).take 2 = bigEndianBytes 2 chainId := by
  rw [List.append_assoc, List.append_assoc, show 33 = 32 + 1 by rfl, ← List.drop_drop, List.drop_left' (by simp),
    List.drop_left' (by simp), List.take_left' (by simp)]

----------------------------------------------------------------------
-- Inversion of the packet layout
----------------------------------------------------------------------

/-- The header cases of `coreGovernanceActionOfPacket`: length at least 35 and module "Core". -/
theorem coreGovernanceActionOfPacket_header {packet : List Byte} {action : GovernanceAction}
    (parsed : coreGovernanceActionOfPacket packet = some action) :
    ¬packet.length < 35 ∧ packet.take 32 = coreModuleBytes := by
  unfold coreGovernanceActionOfPacket at parsed
  by_cases short : packet.length < 35
  · rw [if_pos short] at parsed; cases parsed
  rw [if_neg short] at parsed
  by_cases wrongModule : packet.take 32 ≠ coreModuleBytes
  · rw [if_pos wrongModule] at parsed; cases parsed
  exact ⟨short, Decidable.not_not.mp wrongModule⟩

/-- `coreGovernanceActionOfPacket` after the header checks, by action byte. -/
theorem coreGovernanceActionOfPacket_of_header {packet : List Byte} (notShort : ¬packet.length < 35)
    (rightModule : packet.take 32 = coreModuleBytes) :
    coreGovernanceActionOfPacket packet =
      if bigEndianValue ((packet.drop 32).take 1) = 1 then
        if packet.length = 67 then
          some (.contractUpgrade (bigEndianValue ((packet.drop 33).take 2)) ⟨hexOfBytes ((packet.drop 35).take 32)⟩)
        else none
      else if bigEndianValue ((packet.drop 32).take 1) = 2 then
        if packet.length < 40 then none
        else if packet.length = 40 + 20 * bigEndianValue ((packet.drop 39).take 1) then
          some (.guardianSetUpgrade (bigEndianValue ((packet.drop 33).take 2))
            (bigEndianValue ((packet.drop 35).take 4))
            ((List.range (bigEndianValue ((packet.drop 39).take 1))).map (guardianAddressAt packet)))
        else none
      else if bigEndianValue ((packet.drop 32).take 1) = 3 then
        if packet.length = 67 ∧ bigEndianValue ((packet.drop 35).take 32) < 2 ^ 63 then
          some (.setMessageFee (bigEndianValue ((packet.drop 33).take 2)) (bigEndianValue ((packet.drop 35).take 32)))
        else none
      else if bigEndianValue ((packet.drop 32).take 1) = 4 then
        if packet.length = 99 ∧ bigEndianValue ((packet.drop 35).take 32) < 2 ^ 63 then
          some (.transferFees (bigEndianValue ((packet.drop 33).take 2)) (bigEndianValue ((packet.drop 35).take 32))
            ⟨hexOfBytes ((packet.drop 67).take 32)⟩)
        else none
      else none := by
  unfold coreGovernanceActionOfPacket
  rw [if_neg notShort, if_neg (fun differs => differs rightModule)]

theorem coreGovernanceActionOfPacket_eq_contractUpgrade {packet : List Byte} {chain : Int}
    {newContract : UniversalAddress}
    (parsed : coreGovernanceActionOfPacket packet = some (.contractUpgrade chain newContract)) :
    packet.take 32 = coreModuleBytes ∧ bigEndianValue ((packet.drop 32).take 1) = 1 ∧ packet.length = 67 ∧
      chain = bigEndianValue ((packet.drop 33).take 2) ∧ newContract = ⟨hexOfBytes ((packet.drop 35).take 32)⟩ := by
  obtain ⟨notShort, rightModule⟩ := coreGovernanceActionOfPacket_header parsed
  rw [coreGovernanceActionOfPacket_of_header notShort rightModule] at parsed
  by_cases isOne : bigEndianValue ((packet.drop 32).take 1) = 1
  · rw [if_pos isOne] at parsed
    by_cases exactLength : packet.length = 67
    · rw [if_pos exactLength] at parsed
      cases parsed
      exact ⟨rightModule, isOne, exactLength, rfl, rfl⟩
    · rw [if_neg exactLength] at parsed; cases parsed
  rw [if_neg isOne] at parsed
  by_cases isTwo : bigEndianValue ((packet.drop 32).take 1) = 2
  · rw [if_pos isTwo] at parsed
    by_cases tooShort : packet.length < 40
    · rw [if_pos tooShort] at parsed; cases parsed
    rw [if_neg tooShort] at parsed
    by_cases exactLength : packet.length = 40 + 20 * bigEndianValue ((packet.drop 39).take 1)
    · rw [if_pos exactLength] at parsed; cases parsed
    · rw [if_neg exactLength] at parsed; cases parsed
  rw [if_neg isTwo] at parsed
  by_cases isThree : bigEndianValue ((packet.drop 32).take 1) = 3
  · rw [if_pos isThree] at parsed
    by_cases conditions : packet.length = 67 ∧ bigEndianValue ((packet.drop 35).take 32) < 2 ^ 63
    · rw [if_pos conditions] at parsed; cases parsed
    · rw [if_neg conditions] at parsed; cases parsed
  rw [if_neg isThree] at parsed
  by_cases isFour : bigEndianValue ((packet.drop 32).take 1) = 4
  · rw [if_pos isFour] at parsed
    by_cases conditions : packet.length = 99 ∧ bigEndianValue ((packet.drop 35).take 32) < 2 ^ 63
    · rw [if_pos conditions] at parsed; cases parsed
    · rw [if_neg conditions] at parsed; cases parsed
  rw [if_neg isFour] at parsed; cases parsed

theorem coreGovernanceActionOfPacket_eq_guardianSetUpgrade {packet : List Byte} {chain newIndex : Int}
    {newKeys : List GuardianAddress}
    (parsed : coreGovernanceActionOfPacket packet = some (.guardianSetUpgrade chain newIndex newKeys)) :
    packet.take 32 = coreModuleBytes ∧ bigEndianValue ((packet.drop 32).take 1) = 2 ∧
      packet.length = 40 + 20 * bigEndianValue ((packet.drop 39).take 1) ∧
      chain = bigEndianValue ((packet.drop 33).take 2) ∧ newIndex = bigEndianValue ((packet.drop 35).take 4) ∧
      newKeys = (List.range (bigEndianValue ((packet.drop 39).take 1))).map (guardianAddressAt packet) := by
  obtain ⟨notShort, rightModule⟩ := coreGovernanceActionOfPacket_header parsed
  rw [coreGovernanceActionOfPacket_of_header notShort rightModule] at parsed
  by_cases isOne : bigEndianValue ((packet.drop 32).take 1) = 1
  · rw [if_pos isOne] at parsed
    by_cases exactLength : packet.length = 67
    · rw [if_pos exactLength] at parsed; cases parsed
    · rw [if_neg exactLength] at parsed; cases parsed
  rw [if_neg isOne] at parsed
  by_cases isTwo : bigEndianValue ((packet.drop 32).take 1) = 2
  · rw [if_pos isTwo] at parsed
    by_cases tooShort : packet.length < 40
    · rw [if_pos tooShort] at parsed; cases parsed
    rw [if_neg tooShort] at parsed
    by_cases exactLength : packet.length = 40 + 20 * bigEndianValue ((packet.drop 39).take 1)
    · rw [if_pos exactLength] at parsed
      cases parsed
      exact ⟨rightModule, isTwo, exactLength, rfl, rfl, rfl⟩
    · rw [if_neg exactLength] at parsed; cases parsed
  rw [if_neg isTwo] at parsed
  by_cases isThree : bigEndianValue ((packet.drop 32).take 1) = 3
  · rw [if_pos isThree] at parsed
    by_cases conditions : packet.length = 67 ∧ bigEndianValue ((packet.drop 35).take 32) < 2 ^ 63
    · rw [if_pos conditions] at parsed; cases parsed
    · rw [if_neg conditions] at parsed; cases parsed
  rw [if_neg isThree] at parsed
  by_cases isFour : bigEndianValue ((packet.drop 32).take 1) = 4
  · rw [if_pos isFour] at parsed
    by_cases conditions : packet.length = 99 ∧ bigEndianValue ((packet.drop 35).take 32) < 2 ^ 63
    · rw [if_pos conditions] at parsed; cases parsed
    · rw [if_neg conditions] at parsed; cases parsed
  rw [if_neg isFour] at parsed; cases parsed

theorem coreGovernanceActionOfPacket_eq_setMessageFee {packet : List Byte} {chain fee : Int}
    (parsed : coreGovernanceActionOfPacket packet = some (.setMessageFee chain fee)) :
    packet.take 32 = coreModuleBytes ∧ bigEndianValue ((packet.drop 32).take 1) = 3 ∧ packet.length = 67 ∧
      chain = bigEndianValue ((packet.drop 33).take 2) ∧ fee = bigEndianValue ((packet.drop 35).take 32) ∧
      bigEndianValue ((packet.drop 35).take 32) < 2 ^ 63 := by
  obtain ⟨notShort, rightModule⟩ := coreGovernanceActionOfPacket_header parsed
  rw [coreGovernanceActionOfPacket_of_header notShort rightModule] at parsed
  by_cases isOne : bigEndianValue ((packet.drop 32).take 1) = 1
  · rw [if_pos isOne] at parsed
    by_cases exactLength : packet.length = 67
    · rw [if_pos exactLength] at parsed; cases parsed
    · rw [if_neg exactLength] at parsed; cases parsed
  rw [if_neg isOne] at parsed
  by_cases isTwo : bigEndianValue ((packet.drop 32).take 1) = 2
  · rw [if_pos isTwo] at parsed
    by_cases tooShort : packet.length < 40
    · rw [if_pos tooShort] at parsed; cases parsed
    rw [if_neg tooShort] at parsed
    by_cases exactLength : packet.length = 40 + 20 * bigEndianValue ((packet.drop 39).take 1)
    · rw [if_pos exactLength] at parsed; cases parsed
    · rw [if_neg exactLength] at parsed; cases parsed
  rw [if_neg isTwo] at parsed
  by_cases isThree : bigEndianValue ((packet.drop 32).take 1) = 3
  · rw [if_pos isThree] at parsed
    by_cases conditions : packet.length = 67 ∧ bigEndianValue ((packet.drop 35).take 32) < 2 ^ 63
    · rw [if_pos conditions] at parsed
      cases parsed
      exact ⟨rightModule, isThree, conditions.1, rfl, rfl, conditions.2⟩
    · rw [if_neg conditions] at parsed; cases parsed
  rw [if_neg isThree] at parsed
  by_cases isFour : bigEndianValue ((packet.drop 32).take 1) = 4
  · rw [if_pos isFour] at parsed
    by_cases conditions : packet.length = 99 ∧ bigEndianValue ((packet.drop 35).take 32) < 2 ^ 63
    · rw [if_pos conditions] at parsed; cases parsed
    · rw [if_neg conditions] at parsed; cases parsed
  rw [if_neg isFour] at parsed; cases parsed

theorem coreGovernanceActionOfPacket_eq_transferFees {packet : List Byte} {chain amount : Int}
    {recipient : UniversalAddress}
    (parsed : coreGovernanceActionOfPacket packet = some (.transferFees chain amount recipient)) :
    packet.take 32 = coreModuleBytes ∧ bigEndianValue ((packet.drop 32).take 1) = 4 ∧ packet.length = 99 ∧
      chain = bigEndianValue ((packet.drop 33).take 2) ∧ amount = bigEndianValue ((packet.drop 35).take 32) ∧
      bigEndianValue ((packet.drop 35).take 32) < 2 ^ 63 ∧ recipient = ⟨hexOfBytes ((packet.drop 67).take 32)⟩ := by
  obtain ⟨notShort, rightModule⟩ := coreGovernanceActionOfPacket_header parsed
  rw [coreGovernanceActionOfPacket_of_header notShort rightModule] at parsed
  by_cases isOne : bigEndianValue ((packet.drop 32).take 1) = 1
  · rw [if_pos isOne] at parsed
    by_cases exactLength : packet.length = 67
    · rw [if_pos exactLength] at parsed; cases parsed
    · rw [if_neg exactLength] at parsed; cases parsed
  rw [if_neg isOne] at parsed
  by_cases isTwo : bigEndianValue ((packet.drop 32).take 1) = 2
  · rw [if_pos isTwo] at parsed
    by_cases tooShort : packet.length < 40
    · rw [if_pos tooShort] at parsed; cases parsed
    rw [if_neg tooShort] at parsed
    by_cases exactLength : packet.length = 40 + 20 * bigEndianValue ((packet.drop 39).take 1)
    · rw [if_pos exactLength] at parsed; cases parsed
    · rw [if_neg exactLength] at parsed; cases parsed
  rw [if_neg isTwo] at parsed
  by_cases isThree : bigEndianValue ((packet.drop 32).take 1) = 3
  · rw [if_pos isThree] at parsed
    by_cases conditions : packet.length = 67 ∧ bigEndianValue ((packet.drop 35).take 32) < 2 ^ 63
    · rw [if_pos conditions] at parsed; cases parsed
    · rw [if_neg conditions] at parsed; cases parsed
  rw [if_neg isThree] at parsed
  by_cases isFour : bigEndianValue ((packet.drop 32).take 1) = 4
  · rw [if_pos isFour] at parsed
    by_cases conditions : packet.length = 99 ∧ bigEndianValue ((packet.drop 35).take 32) < 2 ^ 63
    · rw [if_pos conditions] at parsed
      cases parsed
      exact ⟨rightModule, isFour, conditions.1, rfl, rfl, conditions.2, rfl⟩
    · rw [if_neg conditions] at parsed; cases parsed
  rw [if_neg isFour] at parsed; cases parsed

----------------------------------------------------------------------
-- Field encodings
----------------------------------------------------------------------

theorem actionField_eq {packet : List Byte} {action : Nat} (notShort : ¬packet.length < 35)
    (actionValue : bigEndianValue ((packet.drop 32).take 1) = action) :
    (packet.drop 32).take 1 = [Fin.ofNat 256 action] := by
  rw [eq_bigEndianBytes_of_value (width := 1) (by simp; omega) actionValue, bigEndianBytes_one]

theorem chainField_eq {packet : List Byte} (notShort : ¬packet.length < 35) :
    (packet.drop 33).take 2 = bigEndianBytes 2 (bigEndianValue ((packet.drop 33).take 2)) :=
  eq_bigEndianBytes_of_value (by simp; omega) rfl

theorem chainField_lt {packet : List Byte} (notShort : ¬packet.length < 35) :
    bigEndianValue ((packet.drop 33).take 2) < 2 ^ 16 := by
  have bound := bigEndianValue_lt ((packet.drop 33).take 2)
  have width : ((packet.drop 33).take 2).length = 2 := by simp; omega
  rw [width] at bound
  exact bound

theorem amountWord_eq {packet : List Byte} (longEnough : 67 ≤ packet.length) :
    (packet.drop 35).take 32 = bigEndianBytes 32 (bigEndianValue ((packet.drop 35).take 32)) :=
  eq_bigEndianBytes_of_value (by simp; omega) rfl

theorem amountWord_lt {packet : List Byte} :
    bigEndianValue ((packet.drop 35).take 32) < 2 ^ 256 := by
  have bound := bigEndianValue_lt ((packet.drop 35).take 32)
  have : 256 ^ ((packet.drop 35).take 32).length ≤ 2 ^ 256 := by
    rw [show (256 : Nat) = 2 ^ 8 by rfl, ← Nat.pow_mul]
    exact Nat.pow_le_pow_right (by omega) (by simp; omega)
  omega

theorem serializeCoreGovernance_eq (action : Byte) (chainId : Nat) (payload : List Byte) :
    serializeCoreGovernance action chainId payload = some (coreModuleBytes ++ [action] ++ bigEndianBytes 2 chainId ++ payload) := by
  simp [serializeCoreGovernance, leftPadBytes_coreModuleBytes]

theorem uint256WordOf_of_lt {value : Nat} (fits : value < 2 ^ 256) : uint256WordOf value = some (bigEndianBytes 32 value) := by
  simp [uint256WordOf, Nat.not_le.mpr fits]

theorem bigEndianBytes_ne_zero_word {value : Nat} (nonZero : value ≠ 0) (fits : value < 2 ^ 256) :
    bigEndianBytes 32 value ≠ List.replicate 32 0 := by
  intro isZero
  have := bigEndianValue_bigEndianBytes 32 value
  rw [isZero, Nat.mod_eq_of_lt (by omega)] at this
  have zeroValue : bigEndianValue (List.replicate 32 (0 : Byte)) = 0 := (bigEndianValue_eq_zero_iff _).mpr (by simp)
  omega

----------------------------------------------------------------------
-- P4 converse, per action
----------------------------------------------------------------------

/-- P4 converse: ContractUpgrade. An accepted packet is Go `Serialize` of the parsed fields. -/
theorem serializeContractUpgrade_of_parseGovernance {packet : List Byte} {chain : Int} {newContract : UniversalAddress}
    (parsed : parseGovernance ⟨hexOfBytes packet⟩ = some (.contractUpgrade chain newContract)) :
    serializeContractUpgrade (goBodyOfContractUpgrade chain newContract) = packet ∧
      0 ≤ chain ∧ chain < 2 ^ 16 ∧ (decodeHex newContract.hexText).length = 32 ∧
      newContract = ⟨hexOfBytes (decodeHex newContract.hexText)⟩ := by
  rw [parseGovernance_hexOfBytes] at parsed
  obtain ⟨notShort, _⟩ := coreGovernanceActionOfPacket_header parsed
  obtain ⟨rightModule, isOne, exactLength, rfl, rfl⟩ := coreGovernanceActionOfPacket_eq_contractUpgrade parsed
  have chainBound := chainField_lt notShort
  have contractRest : packet.drop 35 = (packet.drop 35).take 32 := (List.take_of_length_le (by simp; omega)).symm
  refine ⟨?_, by omega, by omega, by simp [decodeHex_hexOfBytes]; omega, by simp [decodeHex_hexOfBytes]⟩
  simp only [serializeContractUpgrade, goBodyOfContractUpgrade, decodeHex_hexOfBytes, Int.toNat_natCast]
  conv => rhs; rw [packet_eq_core_header_append packet]
  rw [rightModule, actionField_eq notShort isOne, ← chainField_eq notShort, ← contractRest]
  simp

/-- P4 converse: GuardianSetUpgrade. An accepted packet is Go `Serialize` of the parsed fields with the
parsed target chain in place of Go's constant 0. -/
theorem serializeGuardianSetUpdateForChain_of_parseGovernance {packet : List Byte} {chain newIndex : Int}
    {newKeys : List GuardianAddress}
    (parsed : parseGovernance ⟨hexOfBytes packet⟩ = some (.guardianSetUpgrade chain newIndex newKeys)) :
    serializeGuardianSetUpdateForChain chain.toNat (goBodyOfGuardianSetUpgrade newIndex newKeys) = packet ∧
      0 ≤ chain ∧ chain < 2 ^ 16 ∧ 0 ≤ newIndex ∧ newIndex < 2 ^ 32 ∧ newKeys.length < 256 ∧
      ∀ key ∈ newKeys, (decodeHex key.hexText).length = 20 ∧ key = ⟨hexOfBytes (decodeHex key.hexText)⟩ := by
  rw [parseGovernance_hexOfBytes] at parsed
  obtain ⟨notShort, _⟩ := coreGovernanceActionOfPacket_header parsed
  obtain ⟨rightModule, isTwo, exactLength, rfl, rfl, rfl⟩ := coreGovernanceActionOfPacket_eq_guardianSetUpgrade parsed
  generalize countIs : bigEndianValue ((packet.drop 39).take 1) = keyCount at exactLength
  have countWidth : ((packet.drop 39).take 1).length = 1 := by simp; omega
  have countBound := bigEndianValue_lt ((packet.drop 39).take 1)
  rw [countWidth, countIs] at countBound
  have indexWidth : ((packet.drop 35).take 4).length = 4 := by simp; omega
  have indexBound := bigEndianValue_lt ((packet.drop 35).take 4)
  rw [indexWidth] at indexBound
  have chainBound := chainField_lt notShort
  have keyBytes : ((List.range keyCount).map (guardianAddressAt packet)).map (fun key => decodeHex key.hexText) =
      (List.range keyCount).map fun position => ((packet.drop 40).drop (20 * position)).take 20 := by
    simp only [List.map_map]
    apply List.map_congr_left
    intro position _
    simp [guardianAddressAt, decodeHex_hexOfBytes, List.drop_drop]
  have keysFlatten := flatten_map_range_fixed_width (packet.drop 40) keyCount (by simp; omega)
  have countField : (packet.drop 39).take 1 = [Fin.ofNat 256 keyCount] := by
    rw [eq_bigEndianBytes_of_value countWidth countIs, bigEndianBytes_one]
  have indexField : (packet.drop 35).take 4 = bigEndianBytes 4 (bigEndianValue ((packet.drop 35).take 4)) :=
    eq_bigEndianBytes_of_value indexWidth rfl
  have afterChain : packet.drop 35 = (packet.drop 35).take 4 ++ ((packet.drop 39).take 1 ++ packet.drop 40) := by
    rw [show packet.drop 40 = (packet.drop 39).drop 1 by rw [List.drop_drop], List.take_append_drop,
      show packet.drop 39 = (packet.drop 35).drop 4 by rw [List.drop_drop], List.take_append_drop]
  refine ⟨?_, by omega, by omega, by omega, by omega, by simp; omega, ?_⟩
  · simp only [serializeGuardianSetUpdateForChain, goBodyOfGuardianSetUpgrade, Int.toNat_natCast, keyBytes,
      keysFlatten, List.length_map, List.length_range]
    conv => rhs; rw [packet_eq_core_header_append packet, afterChain]
    rw [rightModule, actionField_eq notShort isTwo, ← chainField_eq notShort, ← indexField, countField]
    simp
  · intro key member
    simp only [List.mem_map, List.mem_range] at member
    obtain ⟨position, inRange, rfl⟩ := member
    simp only [guardianAddressAt, decodeHex_hexOfBytes]
    refine ⟨?_, trivial⟩
    simp
    omega

/-- P4 converse: GuardianSetUpgrade with target chain 0 is exactly Go `BodyGuardianSetUpdate.Serialize`. -/
theorem serializeGuardianSetUpdate_of_parseGovernance {packet : List Byte} {newIndex : Int}
    {newKeys : List GuardianAddress}
    (parsed : parseGovernance ⟨hexOfBytes packet⟩ = some (.guardianSetUpgrade 0 newIndex newKeys)) :
    serializeGuardianSetUpdate (goBodyOfGuardianSetUpgrade newIndex newKeys) = packet :=
  (serializeGuardianSetUpdateForChain_of_parseGovernance parsed).1

/-- D-5: an accepted GuardianSetUpgrade packet is a Go `Serialize` output exactly when its target chain is 0. -/
theorem exists_serializeGuardianSetUpdate_iff_chain_zero {packet : List Byte} {chain newIndex : Int}
    {newKeys : List GuardianAddress}
    (parsed : parseGovernance ⟨hexOfBytes packet⟩ = some (.guardianSetUpgrade chain newIndex newKeys)) :
    (∃ body, serializeGuardianSetUpdate body = packet) ↔ chain = 0 := by
  constructor
  · intro ⟨body, serialized⟩
    rw [parseGovernance_hexOfBytes] at parsed
    obtain ⟨_, _, _, chainIs, _⟩ := coreGovernanceActionOfPacket_eq_guardianSetUpgrade parsed
    have chainBytes := chainField_of_core_header 2 0
      (bigEndianBytes 4 body.newIndex ++ [Fin.ofNat 256 body.keys.length] ++ body.keys.flatten)
    simp only [List.append_assoc] at chainBytes serialized
    simp only [serializeGuardianSetUpdate, List.append_assoc] at serialized
    rw [serialized] at chainBytes
    rw [chainIs, chainBytes, bigEndianValue_bigEndianBytes]
    rfl
  · intro chainZero
    subst chainZero
    exact ⟨_, serializeGuardianSetUpdate_of_parseGovernance parsed⟩

/-- P4 converse: SetMessageFee. An accepted packet is Go `Serialize` of the parsed fields. -/
theorem serializeSetMessageFee_of_parseGovernance {packet : List Byte} {chain fee : Int}
    (parsed : parseGovernance ⟨hexOfBytes packet⟩ = some (.setMessageFee chain fee)) :
    serializeSetMessageFee (goBodyOfSetMessageFee chain fee) = some packet ∧
      0 ≤ chain ∧ chain < 2 ^ 16 ∧ 0 ≤ fee ∧ fee < 2 ^ 63 := by
  rw [parseGovernance_hexOfBytes] at parsed
  obtain ⟨notShort, _⟩ := coreGovernanceActionOfPacket_header parsed
  obtain ⟨rightModule, isThree, exactLength, rfl, rfl, small⟩ := coreGovernanceActionOfPacket_eq_setMessageFee parsed
  have chainBound := chainField_lt notShort
  have feeRest : packet.drop 35 = (packet.drop 35).take 32 := (List.take_of_length_le (by simp; omega)).symm
  refine ⟨?_, by omega, by omega, by omega, by omega⟩
  simp only [serializeSetMessageFee, goBodyOfSetMessageFee, Int.toNat_natCast,
    uint256WordOf_of_lt (amountWord_lt (packet := packet)), Option.bind_eq_bind, Option.bind_some, serializeCoreGovernance_eq]
  congr 1
  conv => rhs; rw [packet_eq_core_header_append packet]
  rw [rightModule, actionField_eq notShort isThree, ← chainField_eq notShort, ← amountWord_eq (by omega), ← feeRest]
  simp

/-- P4 converse: TransferFees, spec layout. An accepted packet with a nonzero recipient on a chain that
Go serializes in the spec layout is Go `Serialize` of the parsed fields. -/
theorem serializeTransferFees_of_parseGovernance {packet : List Byte} {chain amount : Int} {recipient : UniversalAddress}
    (parsed : parseGovernance ⟨hexOfBytes packet⟩ = some (.transferFees chain amount recipient))
    (specLayout : transferFeesUsesCosmWasmLayout chain.toNat = false)
    (recipientNonZero : decodeHex recipient.hexText ≠ List.replicate 32 0) :
    serializeTransferFees (goBodyOfTransferFees chain amount recipient) = some packet ∧
      0 ≤ chain ∧ chain < 2 ^ 16 ∧ 0 ≤ amount ∧ amount < 2 ^ 63 ∧ (decodeHex recipient.hexText).length = 32 ∧
      recipient = ⟨hexOfBytes (decodeHex recipient.hexText)⟩ := by
  rw [parseGovernance_hexOfBytes] at parsed
  obtain ⟨notShort, _⟩ := coreGovernanceActionOfPacket_header parsed
  obtain ⟨rightModule, isFour, exactLength, rfl, rfl, small, rfl⟩ := coreGovernanceActionOfPacket_eq_transferFees parsed
  have chainBound := chainField_lt notShort
  have afterChain : packet.drop 35 = (packet.drop 35).take 32 ++ (packet.drop 67).take 32 := by
    have restShort : (packet.drop 67).length ≤ 32 := by simp; omega
    conv => lhs; rw [← List.take_append_drop 32 (packet.drop 35), List.drop_drop]
    rw [List.take_of_length_le restShort]
  simp only [decodeHex_hexOfBytes] at recipientNonZero ⊢
  refine ⟨?_, by omega, by omega, by omega, by omega, by simp; omega, trivial⟩
  simp only [goBodyOfTransferFees, Int.toNat_natCast] at specLayout ⊢
  simp only [serializeTransferFees, decodeHex_hexOfBytes, recipientNonZero, if_false,
    uint256WordOf_of_lt (amountWord_lt (packet := packet)), specLayout, Option.bind_eq_bind, Option.bind_some,
    serializeCoreGovernance_eq, Bool.false_eq_true]
  congr 1
  conv => rhs; rw [packet_eq_core_header_append packet, afterChain]
  rw [rightModule, actionField_eq notShort isFour, ← chainField_eq notShort, ← amountWord_eq (by omega)]
  simp

/-- D-6: on a CosmWasm-layout chain, an accepted TransferFees packet with a nonzero amount is Go `Serialize`
of the swapped fields: Go recipient = the parsed amount word, Go amount = the parsed recipient value. -/
theorem serializeTransferFees_swapped_of_parseGovernance {packet : List Byte} {chain amount : Int}
    {recipient : UniversalAddress}
    (parsed : parseGovernance ⟨hexOfBytes packet⟩ = some (.transferFees chain amount recipient))
    (cosmWasmLayout : transferFeesUsesCosmWasmLayout chain.toNat = true) (amountNonZero : amount ≠ 0) :
    serializeTransferFees (goBodyOfTransferFeesSwapped chain amount recipient) = some packet := by
  rw [parseGovernance_hexOfBytes] at parsed
  obtain ⟨notShort, _⟩ := coreGovernanceActionOfPacket_header parsed
  obtain ⟨rightModule, isFour, exactLength, rfl, rfl, small, rfl⟩ := coreGovernanceActionOfPacket_eq_transferFees parsed
  have afterChain : packet.drop 35 = (packet.drop 35).take 32 ++ (packet.drop 67).take 32 := by
    have restShort : (packet.drop 67).length ≤ 32 := by simp; omega
    conv => lhs; rw [← List.take_append_drop 32 (packet.drop 35), List.drop_drop]
    rw [List.take_of_length_le restShort]
  have recipientField : (packet.drop 67).take 32 = bigEndianBytes 32 (bigEndianValue ((packet.drop 67).take 32)) :=
    eq_bigEndianBytes_of_value (by simp; omega) rfl
  have recipientBound := bigEndianValue_lt ((packet.drop 67).take 32)
  have recipientWidth : ((packet.drop 67).take 32).length = 32 := by simp; omega
  rw [recipientWidth] at recipientBound
  have amountWordNonZero := bigEndianBytes_ne_zero_word (value := bigEndianValue ((packet.drop 35).take 32))
    (by omega) (amountWord_lt (packet := packet))
  simp only [goBodyOfTransferFeesSwapped, Int.toNat_natCast] at cosmWasmLayout ⊢
  simp only [serializeTransferFees, decodeHex_hexOfBytes, amountWordNonZero, if_false,
    uint256WordOf_of_lt (show bigEndianValue ((packet.drop 67).take 32) < 2 ^ 256 by omega), cosmWasmLayout,
    Option.bind_eq_bind, Option.bind_some, serializeCoreGovernance_eq, if_true]
  congr 1
  conv => rhs; rw [packet_eq_core_header_append packet, afterChain]
  rw [rightModule, actionField_eq notShort isFour, ← chainField_eq notShort, ← amountWord_eq (by omega),
    ← recipientField]
  simp

/-- D-5, D-6: an accepted TransferFees packet whose recipient word in the Go layout of its chain is zero
has no Go serialization (Go `Serialize` refuses a zero recipient). -/
theorem serializeTransferFees_ne_of_zero_goRecipientWord {packet : List Byte} {chain amount : Int}
    {recipient : UniversalAddress}
    (parsed : parseGovernance ⟨hexOfBytes packet⟩ = some (.transferFees chain amount recipient))
    (zeroRecipientWord : goTransferFeesRecipientWord chain.toNat packet = List.replicate 32 0)
    (body : GoBodyCoreBridgeTransferFees) (chainFits : body.chainId < 2 ^ 16) (recipientWidth : body.recipient.length = 32) :
    serializeTransferFees body ≠ some packet := by
  intro serialized
  rw [parseGovernance_hexOfBytes] at parsed
  obtain ⟨_, _, _, chainIs, _⟩ := coreGovernanceActionOfPacket_eq_transferFees parsed
  unfold serializeTransferFees at serialized
  cases amountIs : body.amount with
  | none => rw [amountIs] at serialized; cases serialized
  | some goAmount =>
    rw [amountIs] at serialized
    simp only [Option.bind_eq_bind, Option.bind_some] at serialized
    by_cases zeroRecipient : body.recipient = List.replicate 32 0
    · rw [if_pos zeroRecipient] at serialized; cases serialized
    rw [if_neg zeroRecipient] at serialized
    by_cases tooLarge : goAmount ≥ 2 ^ 256
    · simp [uint256WordOf, tooLarge] at serialized
    rw [uint256WordOf_of_lt (by omega)] at serialized
    simp only [Option.bind_some, serializeCoreGovernance_eq, Option.some.injEq] at serialized
    have chainBytes := chainField_of_core_header 4 body.chainId
      (if transferFeesUsesCosmWasmLayout body.chainId then body.recipient ++ bigEndianBytes 32 goAmount
        else bigEndianBytes 32 goAmount ++ body.recipient)
    rw [serialized] at chainBytes
    have sameChain : chain.toNat = body.chainId := by
      rw [chainIs, chainBytes, bigEndianValue_bigEndianBytes, Nat.mod_eq_of_lt chainFits]
      simp
    rw [sameChain] at zeroRecipientWord
    unfold goTransferFeesRecipientWord at zeroRecipientWord
    apply zeroRecipient
    rw [← zeroRecipientWord, ← serialized]
    cases transferFeesUsesCosmWasmLayout body.chainId
    · simp only [Bool.false_eq_true, if_false, List.append_assoc]
      rw [show 67 = 32 + (1 + (2 + 32)) by rfl, ← List.drop_drop, List.drop_left' (by simp), ← List.drop_drop,
        List.drop_left' (by simp), ← List.drop_drop, List.drop_left' (by simp), List.drop_left' (by simp),
        List.take_of_length_le (by omega)]
    · simp only [if_true, List.append_assoc]
      rw [show 35 = 32 + (1 + 2) by rfl, ← List.drop_drop, List.drop_left' (by simp), ← List.drop_drop,
        List.drop_left' (by simp), List.drop_left' (by simp), List.take_left' recipientWidth]

----------------------------------------------------------------------
-- P4: the accepted language is the Go serializer outputs
----------------------------------------------------------------------

/-- P4 exact, ContractUpgrade: Daml accepts a packet with these fields iff Go `Serialize` of a body with
these fields (chain `uint16`, 32-byte address) produces it. -/
theorem parseGovernance_contractUpgrade_iff_go_output {packet : List Byte} {chainId : Nat}
    {newContract : UniversalAddress} :
    parseGovernance ⟨hexOfBytes packet⟩ = some (.contractUpgrade chainId newContract) ↔
      ∃ body : GoBodyContractUpgrade, body.chainId = chainId ∧ chainId < 2 ^ 16 ∧ body.newContract.length = 32 ∧
        serializeContractUpgrade body = packet ∧ newContract = ⟨hexOfBytes body.newContract⟩ := by
  constructor
  · intro parsed
    obtain ⟨serialized, _, chainBound, width, roundTrip⟩ := serializeContractUpgrade_of_parseGovernance parsed
    exact ⟨_, by simp [goBodyOfContractUpgrade], by omega, width, serialized, roundTrip⟩
  · rintro ⟨body, rfl, chainFits, width, rfl, rfl⟩
    exact parseGovernance_serializeContractUpgrade body chainFits width

/-- P4 exact, GuardianSetUpgrade with target chain 0 (the only chain Go writes): Daml accepts a packet with
these fields iff Go `Serialize` of a body with these fields (`uint32` index, at most 255 20-byte keys) produces it. -/
theorem parseGovernance_guardianSetUpgrade_iff_go_output {packet : List Byte} {newIndex : Nat}
    {newKeys : List GuardianAddress} :
    parseGovernance ⟨hexOfBytes packet⟩ = some (.guardianSetUpgrade 0 newIndex newKeys) ↔
      ∃ body : GoBodyGuardianSetUpdate, body.newIndex = newIndex ∧ newIndex < 2 ^ 32 ∧ body.keys.length < 256 ∧
        (∀ key ∈ body.keys, key.length = 20) ∧ serializeGuardianSetUpdate body = packet ∧
        newKeys = body.keys.map fun key => ⟨hexOfBytes key⟩ := by
  constructor
  · intro parsed
    obtain ⟨serialized, _, _, _, indexBound, countBound, keys⟩ := serializeGuardianSetUpdateForChain_of_parseGovernance parsed
    refine ⟨goBodyOfGuardianSetUpgrade newIndex newKeys, by simp [goBodyOfGuardianSetUpgrade], by omega,
      by simp [goBodyOfGuardianSetUpgrade]; omega, ?_, serialized, ?_⟩
    · intro key member
      simp only [goBodyOfGuardianSetUpgrade, List.mem_map] at member
      obtain ⟨address, addressMember, rfl⟩ := member
      exact (keys address addressMember).1
    · simp only [goBodyOfGuardianSetUpgrade, List.map_map]
      conv => lhs; rw [← List.map_id newKeys]
      apply List.map_congr_left
      intro key member
      exact (keys key member).2
  · rintro ⟨body, rfl, indexFits, countFits, widths, rfl, rfl⟩
    exact parseGovernance_serializeGuardianSetUpdate body countFits widths indexFits

/-- P4 exact, SetMessageFee: Daml accepts a packet with these fields iff Go `Serialize` of a body with these
fields produces it and the fee is below 2^63. -/
theorem parseGovernance_setMessageFee_iff_go_output {packet : List Byte} {chainId fee : Nat} :
    parseGovernance ⟨hexOfBytes packet⟩ = some (.setMessageFee chainId fee) ↔
      ∃ body : GoBodyCoreBridgeSetMessageFee, body.chainId = chainId ∧ chainId < 2 ^ 16 ∧ body.messageFee = fee ∧
        fee < 2 ^ 63 ∧ serializeSetMessageFee body = some packet := by
  constructor
  · intro parsed
    obtain ⟨serialized, _, chainBound, _, feeBound⟩ := serializeSetMessageFee_of_parseGovernance parsed
    exact ⟨_, by simp [goBodyOfSetMessageFee], by omega, by simp [goBodyOfSetMessageFee], by omega, serialized⟩
  · rintro ⟨body, rfl, chainFits, rfl, feeFits, serialized⟩
    rw [parseGovernance_serializeSetMessageFee chainFits serialized, if_pos feeFits]

/-- P4 exact, TransferFees on a spec-layout chain: Daml accepts a packet with these fields and a nonzero
recipient iff Go `Serialize` of a body with these fields produces it and the amount is below 2^63. -/
theorem parseGovernance_transferFees_iff_go_output {packet : List Byte} {chainId amount : Nat}
    {recipient : UniversalAddress} (specLayout : transferFeesUsesCosmWasmLayout chainId = false) :
    (parseGovernance ⟨hexOfBytes packet⟩ = some (.transferFees chainId amount recipient) ∧
        decodeHex recipient.hexText ≠ List.replicate 32 0) ↔
      ∃ body : GoBodyCoreBridgeTransferFees, body.chainId = chainId ∧ chainId < 2 ^ 16 ∧ body.amount = some amount ∧
        amount < 2 ^ 63 ∧ body.recipient.length = 32 ∧ serializeTransferFees body = some packet ∧
        recipient = ⟨hexOfBytes body.recipient⟩ := by
  constructor
  · intro ⟨parsed, recipientNonZero⟩
    obtain ⟨serialized, _, chainBound, _, amountBound, width, roundTrip⟩ :=
      serializeTransferFees_of_parseGovernance parsed (by simpa using specLayout) recipientNonZero
    exact ⟨_, by simp [goBodyOfTransferFees], by omega, by simp [goBodyOfTransferFees], by omega, width, serialized,
      roundTrip⟩
  · rintro ⟨body, rfl, chainFits, amountGiven, amountFits, width, serialized, rfl⟩
    refine ⟨?_, ?_⟩
    · rw [parseGovernance_serializeTransferFees chainFits specLayout width amountGiven serialized, if_pos amountFits]
    · rw [decodeHex_hexOfBytes]
      intro zeroRecipient
      simp [serializeTransferFees, amountGiven, zeroRecipient] at serialized

#print axioms serializeContractUpgrade_of_parseGovernance
#print axioms serializeGuardianSetUpdateForChain_of_parseGovernance
#print axioms serializeGuardianSetUpdate_of_parseGovernance
#print axioms exists_serializeGuardianSetUpdate_iff_chain_zero
#print axioms serializeSetMessageFee_of_parseGovernance
#print axioms serializeTransferFees_of_parseGovernance
#print axioms serializeTransferFees_swapped_of_parseGovernance
#print axioms serializeTransferFees_ne_of_zero_goRecipientWord
#print axioms parseGovernance_contractUpgrade_iff_go_output
#print axioms parseGovernance_guardianSetUpgrade_iff_go_output
#print axioms parseGovernance_setMessageFee_iff_go_output
#print axioms parseGovernance_transferFees_iff_go_output

end WireFormat
