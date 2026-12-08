import WireFormat.Hex
import WireFormat.GoVaa
import WireFormat.DamlVaa
import WireFormat.Governance

/-!
# P4 theorems: packet shape, amount bound, round trips against the Go serializers
-/

set_option linter.deprecated false

namespace WireFormat

----------------------------------------------------------------------
-- Go serializers (`sdk/vaa/payloads.go`)
----------------------------------------------------------------------

/-- Go `BodyContractUpgrade`. -/
structure GoBodyContractUpgrade where
  chainId : Nat
  newContract : List Byte

/-- Go `BodyGuardianSetUpdate`; each key is a 20-byte `common.Address`. -/
structure GoBodyGuardianSetUpdate where
  keys : List (List Byte)
  newIndex : Nat

/-- Go `BodyCoreBridgeSetMessageFee`; `messageFee` is a `uint256.Int`. -/
structure GoBodyCoreBridgeSetMessageFee where
  chainId : Nat
  messageFee : Nat

/-- Go `BodyCoreBridgeTransferFees`; `amount = none` is a nil `*uint256.Int`. -/
structure GoBodyCoreBridgeTransferFees where
  chainId : Nat
  amount : Option Nat
  recipient : List Byte

/-- Go `BodyContractUpgrade.Serialize`. -/
def serializeContractUpgrade (body : GoBodyContractUpgrade) : List Byte :=
  coreModuleBytes ++ [1] ++ bigEndianBytes 2 body.chainId ++ body.newContract

/-- Go `BodyGuardianSetUpdate.Serialize`: target chain 0, key count as `uint8(len(b.Keys))`. -/
def serializeGuardianSetUpdate (body : GoBodyGuardianSetUpdate) : List Byte :=
  coreModuleBytes ++ [2] ++ bigEndianBytes 2 0 ++ bigEndianBytes 4 body.newIndex
    ++ [Fin.ofNat 256 body.keys.length] ++ body.keys.flatten

/-- Go `LeftPadBytes`. -/
def leftPadBytes (payload : List Byte) (length : Nat) : Option (List Byte) :=
  if payload.length > length then none else some (List.replicate (length - payload.length) 0 ++ payload)

/-- Go `serializeBridgeGovernanceVaa` with module `CoreModuleStr` (the 32 bytes of `CoreModule`). -/
def serializeCoreGovernance (action : Byte) (chainId : Nat) (payload : List Byte) : Option (List Byte) := do
  let module ← leftPadBytes coreModuleBytes 32
  pure (module ++ [action] ++ bigEndianBytes 2 chainId ++ payload)

/-- The uint256 word of Go `Serialize`: `Bytes()` copied right-aligned into 32 bytes; more than 32 bytes is an error. -/
def uint256WordOf (value : Nat) : Option (List Byte) :=
  if value ≥ 2 ^ 256 then none else some (bigEndianBytes 32 value)

/-- Go `BodyCoreBridgeSetMessageFee.Serialize`. -/
def serializeSetMessageFee (body : GoBodyCoreBridgeSetMessageFee) : Option (List Byte) := do
  let feeWord ← uint256WordOf body.messageFee
  serializeCoreGovernance 3 body.chainId feeWord

/-- Go `CoreBridgeTransferFeesUsesCosmWasmLayout`: Terra2 (18), Injective (19), Sei (32). -/
def transferFeesUsesCosmWasmLayout (chainId : Nat) : Bool := chainId == 18 || chainId == 19 || chainId == 32

/-- Go `BodyCoreBridgeTransferFees.Serialize`. -/
def serializeTransferFees (body : GoBodyCoreBridgeTransferFees) : Option (List Byte) := do
  let amount ← body.amount
  if body.recipient = List.replicate 32 0 then none
  else do
    let amountWord ← uint256WordOf amount
    let payload :=
      if transferFeesUsesCosmWasmLayout body.chainId then body.recipient ++ amountWord
      else amountWord ++ body.recipient
    serializeCoreGovernance 4 body.chainId payload

----------------------------------------------------------------------
-- Helpers
----------------------------------------------------------------------

@[simp] theorem length_coreModuleBytes : coreModuleBytes.length = 32 := rfl

theorem leftPadBytes_coreModuleBytes : leftPadBytes coreModuleBytes 32 = some coreModuleBytes := by decide

theorem bigEndianValue_single (byte : Byte) : bigEndianValue [byte] = byte.val := by
  simp [bigEndianValue]

theorem take_drop_middle {front middle back : List Byte} :
    ((front ++ (middle ++ back)).drop front.length).take middle.length = middle := by
  rw [List.drop_left' rfl, List.take_left' rfl]

theorem drop_flatten_fixed_width (keys : List (List Byte)) (count : Nat) (widths : ∀ key ∈ keys, key.length = 20) :
    keys.flatten.drop (20 * count) = (keys.drop count).flatten := by
  induction keys generalizing count with
  | nil => simp
  | cons first rest ih =>
    cases count with
    | zero => simp
    | succ count =>
      rw [List.flatten_cons, show 20 * (count + 1) = 20 + 20 * count by omega, ← List.drop_drop,
        List.drop_left' (widths first (by simp)), ih count (fun key member => widths key (by simp [member]))]
      simp

theorem length_flatten_fixed_width (keys : List (List Byte)) (widths : ∀ key ∈ keys, key.length = 20) :
    keys.flatten.length = 20 * keys.length := by
  induction keys with
  | nil => rfl
  | cons first rest ih =>
    rw [List.flatten_cons, List.length_append, widths first (by simp),
      ih (fun key member => widths key (by simp [member]))]
    simp; omega

----------------------------------------------------------------------
-- Shape
----------------------------------------------------------------------

/-- The exact packet length and action byte of each parsed action. -/
def packetShapeHolds (packet : List Byte) : GovernanceAction → Prop
  | .contractUpgrade _ _ => bigEndianValue ((packet.drop 32).take 1) = 1 ∧ packet.length = 67
  | .guardianSetUpgrade _ _ newKeys =>
      bigEndianValue ((packet.drop 32).take 1) = 2 ∧ packet.length = 40 + 20 * newKeys.length
  | .setMessageFee _ fee =>
      bigEndianValue ((packet.drop 32).take 1) = 3 ∧ packet.length = 67 ∧ 0 ≤ fee ∧ fee < 2 ^ 63
  | .transferFees _ amount _ =>
      bigEndianValue ((packet.drop 32).take 1) = 4 ∧ packet.length = 99 ∧ 0 ≤ amount ∧ amount < 2 ^ 63

/-- P4 shape: success implies module "Core", action 1 to 4, and the exact packet length per action
(67, 40 + 20k, 67, 99); fee and amount lie in [0, 2^63). -/
theorem parseGovernance_some_shape {packet : List Byte} {action : GovernanceAction}
    (parsed : parseGovernance ⟨hexOfBytes packet⟩ = some action) :
    packet.take 32 = coreModuleBytes ∧ packetShapeHolds packet action := by
  rw [parseGovernance_hexOfBytes] at parsed
  unfold coreGovernanceActionOfPacket at parsed
  by_cases short : packet.length < 35
  · rw [if_pos short] at parsed; cases parsed
  rw [if_neg short] at parsed
  by_cases wrongModule : packet.take 32 ≠ coreModuleBytes
  · rw [if_pos wrongModule] at parsed; cases parsed
  rw [if_neg wrongModule] at parsed
  refine ⟨Decidable.not_not.mp wrongModule, ?_⟩
  try simp only at parsed
  by_cases isOne : bigEndianValue ((packet.drop 32).take 1) = 1
  · rw [if_pos isOne] at parsed
    split at parsed
    · cases parsed; exact ⟨isOne, by assumption⟩
    · cases parsed
  rw [if_neg isOne] at parsed
  by_cases isTwo : bigEndianValue ((packet.drop 32).take 1) = 2
  · rw [if_pos isTwo] at parsed
    split at parsed
    · cases parsed
    try simp only at parsed
    split at parsed
    · cases parsed
      rename_i exactLength
      exact ⟨isTwo, by simp [exactLength]⟩
    · cases parsed
  rw [if_neg isTwo] at parsed
  by_cases isThree : bigEndianValue ((packet.drop 32).take 1) = 3
  · rw [if_pos isThree] at parsed
    split at parsed
    · cases parsed
      rename_i conditions
      exact ⟨isThree, conditions.1, by omega, by omega⟩
    · cases parsed
  rw [if_neg isThree] at parsed
  by_cases isFour : bigEndianValue ((packet.drop 32).take 1) = 4
  · rw [if_pos isFour] at parsed
    split at parsed
    · cases parsed
      rename_i conditions
      exact ⟨isFour, conditions.1, by omega, by omega⟩
    · cases parsed
  rw [if_neg isFour] at parsed
  cases parsed

/-- Every payload that passes the `MessagePayload` constructor rule is the hex of its bytes. -/
theorem messagePayload_eq_hexOfBytes {payload : MessagePayload}
    (wellFormed : MessagePayload.parseHexText payload.hexText = some payload) :
    payload = ⟨hexOfBytes (decodeHex payload.hexText)⟩ := by
  simp only [MessagePayload.parseHexText, Option.map_eq_some_iff] at wellFormed
  obtain ⟨byteHex, parsed, rebuilt⟩ := wellFormed
  obtain ⟨_, isHex⟩ := exists_bytes_of_parseLowercaseHexBytes parsed
  cases payload
  simp only at isHex ⊢
  exact congrArg MessagePayload.mk isHex

/-- P4 shape on every well-formed `MessagePayload`. -/
theorem parseGovernance_some_shape_of_wellFormed {payload : MessagePayload} {action : GovernanceAction}
    (wellFormed : MessagePayload.parseHexText payload.hexText = some payload)
    (parsed : parseGovernance payload = some action) :
    (decodeHex payload.hexText).take 32 = coreModuleBytes ∧ packetShapeHolds (decodeHex payload.hexText) action := by
  rw [messagePayload_eq_hexOfBytes wellFormed] at parsed
  exact parseGovernance_some_shape parsed

----------------------------------------------------------------------
-- Round trips
----------------------------------------------------------------------

/-- P4 round trip: ContractUpgrade. -/
theorem parseGovernance_serializeContractUpgrade (body : GoBodyContractUpgrade)
    (chainFits : body.chainId < 2 ^ 16) (contractWidth : body.newContract.length = 32) :
    parseGovernance ⟨hexOfBytes (serializeContractUpgrade body)⟩ =
      some (.contractUpgrade body.chainId ⟨hexOfBytes body.newContract⟩) := by
  rw [parseGovernance_hexOfBytes]
  have packetForm : serializeContractUpgrade body =
      coreModuleBytes ++ ([1] ++ (bigEndianBytes 2 body.chainId ++ body.newContract)) := by
    simp [serializeContractUpgrade]
  have packetLength : (serializeContractUpgrade body).length = 67 := by
    rw [packetForm]; simp [contractWidth]
  have moduleTake : (serializeContractUpgrade body).take 32 = coreModuleBytes := by
    rw [packetForm, List.take_left' (by simp)]
  have actionTake : ((serializeContractUpgrade body).drop 32).take 1 = [1] := by
    rw [packetForm, List.drop_left' (by simp)]; rfl
  have chainTake : ((serializeContractUpgrade body).drop 33).take 2 = bigEndianBytes 2 body.chainId := by
    rw [packetForm, show 33 = 32 + 1 by rfl, ← List.drop_drop, List.drop_left' (by simp), List.drop_left' (by simp),
      List.take_left' (by simp)]
  have contractTake : ((serializeContractUpgrade body).drop 35).take 32 = body.newContract := by
    rw [packetForm, show 35 = 32 + (1 + 2) by rfl, ← List.drop_drop, List.drop_left' (by simp), ← List.drop_drop,
      List.drop_left' (by simp), List.drop_left' (by simp), List.take_of_length_le (by omega)]
  unfold coreGovernanceActionOfPacket
  rw [if_neg (by omega), moduleTake, if_neg (fun differs => differs rfl)]
  simp only [actionTake, chainTake, contractTake, bigEndianValue_single, bigEndianValue_bigEndianBytes,
    Nat.mod_eq_of_lt chainFits, packetLength]
  rfl

/-- P4 round trip: GuardianSetUpdate (Go writes target chain 0). -/
theorem parseGovernance_serializeGuardianSetUpdate (body : GoBodyGuardianSetUpdate)
    (keyCountFits : body.keys.length < 256) (keyWidths : ∀ key ∈ body.keys, key.length = 20)
    (indexFits : body.newIndex < 2 ^ 32) :
    parseGovernance ⟨hexOfBytes (serializeGuardianSetUpdate body)⟩ =
      some (.guardianSetUpgrade 0 body.newIndex (body.keys.map fun key => ⟨hexOfBytes key⟩)) := by
  rw [parseGovernance_hexOfBytes]
  have keysLength := length_flatten_fixed_width body.keys keyWidths
  have packetForm : serializeGuardianSetUpdate body =
      coreModuleBytes ++ ([2] ++ (bigEndianBytes 2 0 ++ (bigEndianBytes 4 body.newIndex ++
        ([Fin.ofNat 256 body.keys.length] ++ body.keys.flatten)))) := by
    simp [serializeGuardianSetUpdate]
  have packetLength : (serializeGuardianSetUpdate body).length = 40 + 20 * body.keys.length := by
    rw [packetForm]; simp [keysLength]; omega
  have moduleTake : (serializeGuardianSetUpdate body).take 32 = coreModuleBytes := by
    rw [packetForm, List.take_left' (by simp)]
  have actionTake : ((serializeGuardianSetUpdate body).drop 32).take 1 = [2] := by
    rw [packetForm, List.drop_left' (by simp)]; rfl
  have chainTake : ((serializeGuardianSetUpdate body).drop 33).take 2 = bigEndianBytes 2 0 := by
    rw [packetForm, show 33 = 32 + 1 by rfl, ← List.drop_drop, List.drop_left' (by simp), List.drop_left' (by simp),
      List.take_left' (by simp)]
  have indexTake : ((serializeGuardianSetUpdate body).drop 35).take 4 = bigEndianBytes 4 body.newIndex := by
    rw [packetForm, show 35 = 32 + (1 + 2) by rfl, ← List.drop_drop, List.drop_left' (by simp), ← List.drop_drop,
      List.drop_left' (by simp), List.drop_left' (by simp), List.take_left' (by simp)]
  have keysDrop : (serializeGuardianSetUpdate body).drop 40 = body.keys.flatten := by
    rw [packetForm, show 40 = 32 + (1 + (2 + (4 + 1))) by rfl, ← List.drop_drop, List.drop_left' (by simp),
      ← List.drop_drop, List.drop_left' (by simp), ← List.drop_drop, List.drop_left' (by simp), ← List.drop_drop,
      List.drop_left' (by simp), List.drop_left' (by simp)]
  have countTake : ((serializeGuardianSetUpdate body).drop 39).take 1 = [Fin.ofNat 256 body.keys.length] := by
    rw [packetForm, show 39 = 32 + (1 + (2 + 4)) by rfl, ← List.drop_drop, List.drop_left' (by simp),
      ← List.drop_drop, List.drop_left' (by simp), ← List.drop_drop, List.drop_left' (by simp), List.drop_left' (by simp)]
    rfl
  have countValue : bigEndianValue [Fin.ofNat 256 body.keys.length] = body.keys.length := by
    rw [bigEndianValue_single]; simp; omega
  have addresses : (List.range body.keys.length).map (guardianAddressAt (serializeGuardianSetUpdate body)) =
      body.keys.map fun key => ⟨hexOfBytes key⟩ := by
    apply List.ext_getElem (by simp)
    intro position inRange _
    simp only [List.getElem_map, List.getElem_range, guardianAddressAt]
    have keyPosition : position < body.keys.length := by simpa using inRange
    rw [← List.drop_drop, keysDrop,
      drop_flatten_fixed_width _ _ keyWidths, List.drop_eq_getElem_cons keyPosition, List.flatten_cons,
      List.take_left' (keyWidths _ (List.getElem_mem keyPosition))]
  unfold coreGovernanceActionOfPacket
  rw [if_neg (by omega), moduleTake, if_neg (fun differs => differs rfl)]
  simp only [actionTake, chainTake, bigEndianValue_single, bigEndianValue_bigEndianBytes, packetLength,
    countTake, countValue, indexTake, Nat.mod_eq_of_lt indexFits, addresses]
  simp

/-- P4 round trip: SetMessageFee; accepted exactly when the fee is below 2^63. -/
theorem parseGovernance_serializeSetMessageFee {body : GoBodyCoreBridgeSetMessageFee} {packet : List Byte}
    (chainFits : body.chainId < 2 ^ 16) (serialized : serializeSetMessageFee body = some packet) :
    parseGovernance ⟨hexOfBytes packet⟩ =
      if body.messageFee < 2 ^ 63 then some (.setMessageFee body.chainId body.messageFee) else none := by
  unfold serializeSetMessageFee uint256WordOf serializeCoreGovernance at serialized
  rw [leftPadBytes_coreModuleBytes] at serialized
  by_cases tooLarge : body.messageFee ≥ 2 ^ 256
  · simp [tooLarge] at serialized
  simp only [tooLarge, if_false, bind, Option.bind, pure, Option.some.injEq] at serialized
  subst serialized
  rw [parseGovernance_hexOfBytes]
  have packetForm : coreModuleBytes ++ [(3 : Byte)] ++ bigEndianBytes 2 body.chainId ++ bigEndianBytes 32 body.messageFee =
      coreModuleBytes ++ ([3] ++ (bigEndianBytes 2 body.chainId ++ bigEndianBytes 32 body.messageFee)) := by simp
  rw [packetForm]
  generalize packetIs : coreModuleBytes ++ ([3] ++ (bigEndianBytes 2 body.chainId ++
    bigEndianBytes 32 body.messageFee)) = packet
  have packetLength : packet.length = 67 := by rw [← packetIs]; simp
  have moduleTake : packet.take 32 = coreModuleBytes := by rw [← packetIs, List.take_left' (by simp)]
  have actionTake : (packet.drop 32).take 1 = [3] := by rw [← packetIs, List.drop_left' (by simp)]; rfl
  have chainTake : (packet.drop 33).take 2 = bigEndianBytes 2 body.chainId := by
    rw [← packetIs, show 33 = 32 + 1 by rfl, ← List.drop_drop, List.drop_left' (by simp), List.drop_left' (by simp),
      List.take_left' (by simp)]
  have feeTake : (packet.drop 35).take 32 = bigEndianBytes 32 body.messageFee := by
    rw [← packetIs, show 35 = 32 + (1 + 2) by rfl, ← List.drop_drop, List.drop_left' (by simp), ← List.drop_drop,
      List.drop_left' (by simp), List.drop_left' (by simp), List.take_of_length_le (by simp)]
  have feeValue : bigEndianValue (bigEndianBytes 32 body.messageFee) = body.messageFee := by
    rw [bigEndianValue_bigEndianBytes, Nat.mod_eq_of_lt (by omega)]
  unfold coreGovernanceActionOfPacket
  rw [if_neg (by omega), moduleTake, if_neg (fun differs => differs rfl)]
  simp only [actionTake, chainTake, feeTake, bigEndianValue_single, bigEndianValue_bigEndianBytes,
    Nat.mod_eq_of_lt chainFits, packetLength, feeValue]
  have actionByte : ((3 : Byte).val : Nat) = 3 := rfl
  by_cases small : body.messageFee < 2 ^ 63
  · simp [small, actionByte]
  · simp [small, actionByte]

/-- P4 round trip: TransferFees in the spec layout; accepted exactly when the amount is below 2^63. -/
theorem parseGovernance_serializeTransferFees {body : GoBodyCoreBridgeTransferFees} {packet : List Byte} {amount : Nat}
    (chainFits : body.chainId < 2 ^ 16) (specLayout : transferFeesUsesCosmWasmLayout body.chainId = false)
    (recipientWidth : body.recipient.length = 32) (amountGiven : body.amount = some amount)
    (serialized : serializeTransferFees body = some packet) :
    parseGovernance ⟨hexOfBytes packet⟩ =
      if amount < 2 ^ 63 then some (.transferFees body.chainId amount ⟨hexOfBytes body.recipient⟩) else none := by
  unfold serializeTransferFees uint256WordOf serializeCoreGovernance at serialized
  rw [amountGiven, leftPadBytes_coreModuleBytes, specLayout] at serialized
  by_cases zeroRecipient : body.recipient = List.replicate 32 0
  · simp [zeroRecipient] at serialized
  by_cases tooLarge : amount ≥ 2 ^ 256
  · simp [tooLarge] at serialized
  simp only [zeroRecipient, tooLarge, if_false, bind, Option.bind, pure, Option.some.injEq] at serialized
  subst serialized
  rw [parseGovernance_hexOfBytes]
  have packetForm : coreModuleBytes ++ [(4 : Byte)] ++ bigEndianBytes 2 body.chainId ++
      (if false = true then body.recipient ++ bigEndianBytes 32 amount else bigEndianBytes 32 amount ++ body.recipient) =
      coreModuleBytes ++ ([4] ++ (bigEndianBytes 2 body.chainId ++ (bigEndianBytes 32 amount ++ body.recipient))) := by
    simp
  rw [packetForm]
  generalize packetIs : coreModuleBytes ++ ([4] ++ (bigEndianBytes 2 body.chainId ++
    (bigEndianBytes 32 amount ++ body.recipient))) = packet
  have packetLength : packet.length = 99 := by rw [← packetIs]; simp [recipientWidth]
  have moduleTake : packet.take 32 = coreModuleBytes := by rw [← packetIs, List.take_left' (by simp)]
  have actionTake : (packet.drop 32).take 1 = [4] := by rw [← packetIs, List.drop_left' (by simp)]; rfl
  have chainTake : (packet.drop 33).take 2 = bigEndianBytes 2 body.chainId := by
    rw [← packetIs, show 33 = 32 + 1 by rfl, ← List.drop_drop, List.drop_left' (by simp), List.drop_left' (by simp),
      List.take_left' (by simp)]
  have amountTake : (packet.drop 35).take 32 = bigEndianBytes 32 amount := by
    rw [← packetIs, show 35 = 32 + (1 + 2) by rfl, ← List.drop_drop, List.drop_left' (by simp), ← List.drop_drop,
      List.drop_left' (by simp), List.drop_left' (by simp), List.take_left' (by simp)]
  have recipientTake : (packet.drop 67).take 32 = body.recipient := by
    rw [← packetIs, show 67 = 32 + (1 + (2 + 32)) by rfl, ← List.drop_drop, List.drop_left' (by simp), ← List.drop_drop,
      List.drop_left' (by simp), ← List.drop_drop, List.drop_left' (by simp), List.drop_left' (by simp),
      List.take_of_length_le (by omega)]
  have amountValue : bigEndianValue (bigEndianBytes 32 amount) = amount := by
    rw [bigEndianValue_bigEndianBytes, Nat.mod_eq_of_lt (by omega)]
  unfold coreGovernanceActionOfPacket
  rw [if_neg (by omega), moduleTake, if_neg (fun differs => differs rfl)]
  simp only [actionTake, chainTake, amountTake, recipientTake, bigEndianValue_single, bigEndianValue_bigEndianBytes,
    Nat.mod_eq_of_lt chainFits, packetLength, amountValue]
  have actionByte : ((4 : Byte).val : Nat) = 4 := rfl
  by_cases small : amount < 2 ^ 63
  · simp [small, actionByte]
  · simp [small, actionByte]

/-- P4 amount bound: 2^63 - 1 is the largest accepted uint256 word. -/
theorem parseGovernanceAmountWord_accepts_two_pow_63_minus_one :
    parseGovernanceAmountWord ⟨hexOfBytes (bigEndianBytes 32 (2 ^ 63 - 1))⟩ = some (2 ^ 63 - 1) := by
  rw [parseGovernanceAmountWord_hexOfBytes _ (by simp), bigEndianValue_bigEndianBytes,
    Nat.mod_eq_of_lt (by decide), if_pos (by decide)]
  rfl

/-- P4 amount bound: 2^63 is rejected. -/
theorem parseGovernanceAmountWord_rejects_two_pow_63 :
    parseGovernanceAmountWord ⟨hexOfBytes (bigEndianBytes 32 (2 ^ 63))⟩ = none := by
  rw [parseGovernanceAmountWord_hexOfBytes _ (by simp), bigEndianValue_bigEndianBytes,
    Nat.mod_eq_of_lt (by decide), if_neg (by decide)]

#print axioms parseGovernance_hexOfBytes
#print axioms parseGovernanceAmountWord_hexOfBytes
#print axioms parseGovernance_some_shape
#print axioms parseGovernance_some_shape_of_wellFormed
#print axioms parseGovernance_serializeContractUpgrade
#print axioms parseGovernance_serializeGuardianSetUpdate
#print axioms parseGovernance_serializeSetMessageFee
#print axioms parseGovernance_serializeTransferFees
#print axioms parseGovernanceAmountWord_accepts_two_pow_63_minus_one
#print axioms parseGovernanceAmountWord_rejects_two_pow_63

end WireFormat
