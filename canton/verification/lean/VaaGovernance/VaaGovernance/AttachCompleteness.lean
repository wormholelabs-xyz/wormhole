import VaaGovernance.AttachTheorems

/-! P6 completeness: `attachGuardianPublicKeysToSet` accepts every submission of keys of distinct unkeyed members. -/

namespace VaaGovernance

/-- The `attachAt` step of `attachGuardianPublicKeysToSet`, for a key lookup by position. -/
def attachKeyAtPosition (keyAtPosition : Int → Option GuardianPublicKey) (positionedMember : Nat × GuardianSetMember) :
    GuardianSetMember :=
  match keyAtPosition (positionedMember.1 : Int) with
  | none => positionedMember.2
  | some publicKey => { positionedMember.2 with publicKey := some publicKey }

theorem attachKeyAtPosition_cases (keyAtPosition : Int → Option GuardianPublicKey)
    (positionedMember : Nat × GuardianSetMember) :
    (keyAtPosition (positionedMember.1 : Int) = none ∧
        attachKeyAtPosition keyAtPosition positionedMember = positionedMember.2) ∨
      ∃ publicKey, keyAtPosition (positionedMember.1 : Int) = some publicKey ∧
        attachKeyAtPosition keyAtPosition positionedMember = { positionedMember.2 with publicKey := some publicKey } := by
  unfold attachKeyAtPosition
  cases keyAtPosition (positionedMember.1 : Int) with
  | none => exact Or.inl ⟨rfl, rfl⟩
  | some publicKey => exact Or.inr ⟨publicKey, rfl, rfl⟩

theorem countP_split_at_position (offset : Nat) (positions : List Nat) (count : Nat) :
    positions.countP (fun position => decide (offset ≤ position ∧ position < offset + (count + 1))) =
      positions.count offset + positions.countP (fun position => decide (offset + 1 ≤ position ∧ position < offset + 1 + count)) := by
  induction positions with
  | nil => rfl
  | cons head rest ih =>
    rw [List.countP_cons, List.countP_cons, List.count_cons, ih]
    simp only [decide_eq_true_eq, beq_iff_eq]
    repeat' split
    all_goals omega

/-- Attaching keys at a duplicate-free list of positions, each at a member without a key, raises the keyed count by
the number of positions in range. -/
theorem countP_keyed_attachKeyAtPosition (keyAtPosition : Int → Option GuardianPublicKey) (positions : List Nat)
    (hPositions : positions.Nodup)
    (hLookup : ∀ position : Nat, (keyAtPosition (position : Int)).isSome = true ↔ position ∈ positions) :
    ∀ (members : List GuardianSetMember) (offset : Nat),
      (∀ position ∈ positions, offset ≤ position → position < offset + members.length →
        ∃ member, members[position - offset]? = some member ∧ member.publicKey = none) →
      (((List.range' offset members.length).zip members).map (attachKeyAtPosition keyAtPosition)).countP
          (fun member => member.publicKey.isSome) =
        members.countP (fun member => member.publicKey.isSome) +
          positions.countP (fun position => decide (offset ≤ position ∧ position < offset + members.length))
  | [], offset, _ => by
    simp only [List.length_nil, List.range'_zero, List.zip_nil_left, List.map_nil, List.countP_nil, Nat.add_zero,
      Nat.zero_add]
    symm
    rw [List.countP_eq_zero]
    intro position _ hIn
    simp at hIn; omega
  | member :: rest, offset, hUnkeyed => by
    rw [List.length_cons, List.range'_succ, List.zip_cons_cons, List.map_cons, List.countP_cons, List.countP_cons,
      countP_keyed_attachKeyAtPosition keyAtPosition positions hPositions hLookup rest (offset + 1) ?_,
      countP_split_at_position, List.Nodup.count hPositions]
    · by_cases hHere : offset ∈ positions
      · obtain ⟨found, hFound, hNoKey⟩ := hUnkeyed offset hHere (by omega) (by simp)
        simp only [Nat.sub_self, List.getElem?_cons_zero, Option.some.injEq] at hFound
        subst hFound
        have hSome := (hLookup offset).2 hHere
        unfold attachKeyAtPosition
        cases hKey : keyAtPosition (offset : Int) with
        | none => rw [hKey] at hSome; cases hSome
        | some publicKey => simp [hNoKey, hHere]; omega
      · have hNone : keyAtPosition (offset : Int) = none := by
          cases hKey : keyAtPosition (offset : Int) with
          | none => rfl
          | some _ => exact absurd ((hLookup offset).1 (by simp [hKey])) hHere
        simp only [attachKeyAtPosition, hNone, hHere, ite_false]
        omega
    · intro position hPosition hLow hHigh
      obtain ⟨found, hFound, hNoKey⟩ := hUnkeyed position hPosition (by omega) (by simp; omega)
      refine ⟨found, ?_, hNoKey⟩
      have : position - offset = (position - (offset + 1)) + 1 := by omega
      rw [this] at hFound
      simpa using hFound


theorem elemIndex_some_of_mem {α : Type} [DecidableEq α] (target : α) :
    ∀ elements : List α, target ∈ elements → ∃ position, elemIndex target elements = some position
  | [], h => by simp at h
  | head :: rest, h => by
    simp only [elemIndex]
    by_cases hHead : head = target
    · exact ⟨0, by simp [hHead]⟩
    · rw [ite_eq_right_iff.mpr (fun h => absurd h hHead)]
      have hRest : target ∈ rest := by
        rcases List.mem_cons.1 h with hEq | hMem
        · exact absurd hEq.symm hHead
        · exact hMem
      obtain ⟨position, hPosition⟩ := elemIndex_some_of_mem target rest hRest
      exact ⟨position + 1, by simp [hPosition]⟩

theorem mapOrFail_eq_ok_map {α β : Type} (transform : α → Except String β) (result : α → β) :
    ∀ elements : List α, (∀ element ∈ elements, transform element = .ok (result element)) →
      mapOrFail transform elements = .ok (elements.map result)
  | [], _ => rfl
  | head :: rest, h => by
    simp only [mapOrFail, h head (by simp),
      mapOrFail_eq_ok_map transform result rest (fun element hMem => h element (by simp [hMem]))]
    rfl

theorem lookup_foldl_insert_of_not_mem_keys {valueType : Type} (key : Int) :
    ∀ (entries accumulated : List (Int × valueType)), key ∉ entries.map Prod.fst →
      OrderedMap.lookup key
          (entries.foldl (fun accumulatedMap entry => OrderedMap.insert entry.1 entry.2 accumulatedMap) accumulated) =
        OrderedMap.lookup key accumulated
  | [], _, _ => rfl
  | head :: rest, accumulated, hNotMem => by
    simp only [List.map_cons, List.mem_cons, not_or] at hNotMem
    simp only [List.foldl_cons]
    rw [lookup_foldl_insert_of_not_mem_keys key rest _ hNotMem.2,
      OrderedMap.lookup_insert_other _ _ _ hNotMem.1]

theorem lookup_foldl_insert_of_mem {valueType : Type} (key : Int) (value : valueType) :
    ∀ (entries accumulated : List (Int × valueType)), (entries.map Prod.fst).Nodup → (key, value) ∈ entries →
      OrderedMap.lookup key
          (entries.foldl (fun accumulatedMap entry => OrderedMap.insert entry.1 entry.2 accumulatedMap) accumulated) =
        some value
  | [], _, _, hMem => by simp at hMem
  | head :: rest, accumulated, hNodup, hMem => by
    simp only [List.map_cons, List.nodup_cons] at hNodup
    simp only [List.foldl_cons]
    rcases List.mem_cons.1 hMem with hHead | hRest
    · subst hHead
      rw [lookup_foldl_insert_of_not_mem_keys key rest _ hNodup.1, OrderedMap.lookup_insert_same]
    · exact lookup_foldl_insert_of_mem key value rest _ hNodup.2 hRest

theorem mem_range_zip_getElem? {α : Type} (elements : List α) (entry : Nat × α)
    (hMem : entry ∈ (List.range elements.length).zip elements) : elements[entry.1]? = some entry.2 := by
  obtain ⟨index, hIndex⟩ := List.mem_iff_getElem?.1 hMem
  rw [List.getElem?_zip_eq_some] at hIndex
  obtain ⟨hRange, hElement⟩ := hIndex
  have hIndexInRange : index < elements.length := by
    have := (List.getElem?_eq_some_iff.1 hRange).1
    simpa using this
  rw [List.getElem?_range hIndexInRange] at hRange
  rw [← Option.some.inj hRange]
  exact hElement


/-- P6 completeness. On a well-formed set, `attachGuardianPublicKeysToSet` accepts every non-empty list of well-formed
keys whose derived addresses are pairwise distinct and each the address of a member that holds no key. Distinct derived
addresses make the keys duplicate-free, and the bound `keys ≤ members` follows (`hKeyCountBounded`). -/
theorem attachGuardianPublicKeysToSet_accepts_keys_of_distinct_unkeyed_members (crypto : CryptoPrimitives)
    (publicKeys : List GuardianPublicKey) (guardianSet : GuardianSet)
    (hSet : GuardianSetMembersAreWellFormed crypto guardianSet.members)
    (hNonEmpty : publicKeys ≠ [])
    (hKeysWellFormed : ∀ publicKey ∈ publicKeys, publicKey.checkHexValueIsWellFormed = true)
    (hDistinctDerivedAddresses : (publicKeys.map crypto.guardianAddressFromPublicKey).Nodup)
    (hDerivesUnkeyedMember : ∀ publicKey ∈ publicKeys, ∃ member ∈ guardianSet.members,
      member.address = crypto.guardianAddressFromPublicKey publicKey ∧ member.publicKey = none) :
    ∃ attached, attachGuardianPublicKeysToSet crypto publicKeys guardianSet = .ok attached := by
  have hAddresses : guardianAddressesOf guardianSet = guardianSet.members.map (·.address) := rfl
  have hDerivedMem : ∀ publicKey ∈ publicKeys,
      crypto.guardianAddressFromPublicKey publicKey ∈ guardianAddressesOf guardianSet := by
    intro publicKey hKey
    obtain ⟨member, hMember, hAddress, _⟩ := hDerivesUnkeyedMember publicKey hKey
    rw [hAddresses, ← hAddress]
    exact List.mem_map.2 ⟨member, hMember, rfl⟩
  let positionOfKey : GuardianPublicKey → Nat := fun publicKey =>
    (elemIndex (crypto.guardianAddressFromPublicKey publicKey) (guardianAddressesOf guardianSet)).getD 0
  have hPositionOfKey : ∀ publicKey ∈ publicKeys,
      elemIndex (crypto.guardianAddressFromPublicKey publicKey) (guardianAddressesOf guardianSet) =
        some (positionOfKey publicKey) := by
    intro publicKey hKey
    obtain ⟨position, hPosition⟩ := elemIndex_some_of_mem _ _ (hDerivedMem publicKey hKey)
    simp [positionOfKey, hPosition]
  have hMemberAt : ∀ publicKey ∈ publicKeys, ∃ member, guardianSet.members[positionOfKey publicKey]? = some member ∧
      member.address = crypto.guardianAddressFromPublicKey publicKey ∧ member.publicKey = none := by
    intro publicKey hKey
    have hAddressAt := elemIndex_some_get _ _ _ (hPositionOfKey publicKey hKey)
    rw [hAddresses, List.getElem?_map, Option.map_eq_some_iff] at hAddressAt
    obtain ⟨member, hMemberIs, hMemberAddress⟩ := hAddressAt
    obtain ⟨unkeyed, hUnkeyedMem, hUnkeyedAddress, hNoKey⟩ := hDerivesUnkeyedMember publicKey hKey
    obtain ⟨unkeyedPosition, hUnkeyedAt⟩ := List.mem_iff_getElem?.1 hUnkeyedMem
    have hSamePosition := address_injective_on_positions hSet hUnkeyedAt hMemberIs
      (hUnkeyedAddress.trans hMemberAddress.symm)
    subst hSamePosition
    rw [hUnkeyedAt] at hMemberIs
    have hSameMember : unkeyed = member := Option.some.inj hMemberIs
    subst hSameMember
    exact ⟨unkeyed, hUnkeyedAt, hUnkeyedAddress, hNoKey⟩
  have hPositionsDistinct : (publicKeys.map positionOfKey).Nodup := by
    unfold List.Nodup at hDistinctDerivedAddresses ⊢
    rw [List.pairwise_map] at hDistinctDerivedAddresses ⊢
    refine hDistinctDerivedAddresses.imp_of_mem ?_
    intro first second hFirst hSecond hDifferent hSamePosition
    obtain ⟨firstMember, hFirstAt, hFirstAddress, _⟩ := hMemberAt first hFirst
    obtain ⟨secondMember, hSecondAt, hSecondAddress, _⟩ := hMemberAt second hSecond
    rw [hSamePosition, hSecondAt] at hFirstAt
    cases hFirstAt
    exact hDifferent (hFirstAddress.symm.trans hSecondAddress)
  have hKeysDistinct : publicKeys.Nodup := by
    unfold List.Nodup at hDistinctDerivedAddresses ⊢
    rw [List.pairwise_map] at hDistinctDerivedAddresses
    exact hDistinctDerivedAddresses.imp fun hDifferent hSame => hDifferent (by rw [hSame])
  let positionedKeys : List (Int × GuardianPublicKey) :=
    publicKeys.map fun publicKey => ((positionOfKey publicKey : Int), publicKey)
  have hPositionedKeysDistinct : (positionedKeys.map Prod.fst).Nodup := by
    have : positionedKeys.map Prod.fst = (publicKeys.map positionOfKey).map (fun position : Nat => (position : Int)) := by
      simp [positionedKeys, Function.comp_def]
    rw [this]
    unfold List.Nodup at hPositionsDistinct ⊢
    rw [List.pairwise_map]
    exact hPositionsDistinct.imp fun hDifferent hSame => hDifferent (by omega)
  let keyAtPosition : Int → Option GuardianPublicKey := fun position =>
    OrderedMap.lookup position (OrderedMap.fromList positionedKeys)
  have hKeyAtSome : ∀ position publicKey, keyAtPosition position = some publicKey →
      publicKey ∈ publicKeys ∧ position = (positionOfKey publicKey : Int) := by
    intro position publicKey hSome
    have hMem := lookup_fromList_some_mem positionedKeys position publicKey hSome
    obtain ⟨original, hOriginal, hEntry⟩ := List.mem_map.1 hMem
    simp only [Prod.mk.injEq] at hEntry
    obtain ⟨hPosition, rfl⟩ := hEntry
    exact ⟨hOriginal, hPosition.symm⟩
  have hLookupIff : ∀ position : Nat, (keyAtPosition (position : Int)).isSome = true ↔
      position ∈ publicKeys.map positionOfKey := by
    intro position
    constructor
    · intro hIsSome
      obtain ⟨publicKey, hSome⟩ := Option.isSome_iff_exists.1 hIsSome
      obtain ⟨hKey, hPosition⟩ := hKeyAtSome _ _ hSome
      exact List.mem_map.2 ⟨publicKey, hKey, by omega⟩
    · intro hMem
      obtain ⟨publicKey, hKey, rfl⟩ := List.mem_map.1 hMem
      have hFound : keyAtPosition (positionOfKey publicKey : Int) = some publicKey :=
        lookup_foldl_insert_of_mem _ _ positionedKeys [] hPositionedKeysDistinct
          (List.mem_map.2 ⟨publicKey, hKey, rfl⟩)
      simp [hFound]
  let attachedMembers := ((List.range guardianSet.members.length).zip guardianSet.members).map
    (attachKeyAtPosition keyAtPosition)
  have hAttachedAddresses : attachedMembers.map (·.address) = guardianSet.members.map (·.address) := by
    have hEach : ∀ positionedMember : Nat × GuardianSetMember,
        (attachKeyAtPosition keyAtPosition positionedMember).address = positionedMember.2.address := by
      intro positionedMember
      unfold attachKeyAtPosition
      split <;> rfl
    simp only [attachedMembers, List.map_map, Function.comp_def, hEach]
    have hSnd := congrArg (List.map (fun member : GuardianSetMember => member.address))
      (List.map_snd_zip (l₁ := List.range guardianSet.members.length) (l₂ := guardianSet.members) (by simp))
    simpa [List.map_map, Function.comp_def] using hSnd
  have hCount : attachedMembers.countP (fun member => member.publicKey.isSome) =
      guardianSet.members.countP (fun member => member.publicKey.isSome) + publicKeys.length := by
    have := countP_keyed_attachKeyAtPosition keyAtPosition (publicKeys.map positionOfKey) hPositionsDistinct
      hLookupIff guardianSet.members 0 (by
        intro position hPosition _ _
        obtain ⟨publicKey, hKey, rfl⟩ := List.mem_map.1 hPosition
        obtain ⟨member, hAt, _, hNoKey⟩ := hMemberAt publicKey hKey
        exact ⟨member, by simpa using hAt, hNoKey⟩)
    rw [← List.range_eq_range'] at this
    simp only [attachedMembers, this, Nat.zero_add, Nat.zero_le, true_and]
    congr 1
    rw [List.countP_eq_length.2, List.length_map]
    intro position hPosition
    obtain ⟨publicKey, hKey, rfl⟩ := List.mem_map.1 hPosition
    obtain ⟨member, hAt, _, _⟩ := hMemberAt publicKey hKey
    simpa using (List.getElem?_eq_some_iff.1 hAt).1
  have hWellFormed : GuardianSetMembersAreWellFormed crypto attachedMembers := by
    refine ⟨by rw [hAttachedAddresses]; exact hSet.1, ?_⟩
    intro member hMember publicKey hKey
    obtain ⟨positionedMember, hPositioned, rfl⟩ := List.mem_map.1 hMember
    have hAt := mem_range_zip_getElem? _ _ hPositioned
    rcases attachKeyAtPosition_cases keyAtPosition positionedMember with ⟨_, hAttach⟩ | ⟨attachedKey, hLookup, hAttach⟩
    · rw [hAttach] at hKey ⊢
      exact hSet.2 _ (List.mem_of_getElem? hAt) publicKey hKey
    · rw [hAttach] at hKey ⊢
      simp only [Option.some.injEq] at hKey
      subst hKey
      obtain ⟨hKeyMem, hPosition⟩ := hKeyAtSome _ _ hLookup
      obtain ⟨keyMember, hKeyMemberAt, hKeyMemberAddress, _⟩ := hMemberAt attachedKey hKeyMem
      have hSamePosition : positionedMember.1 = positionOfKey attachedKey := by omega
      rw [hSamePosition, hKeyMemberAt] at hAt
      cases hAt
      exact ⟨hKeysWellFormed _ hKeyMem, hKeyMemberAddress.symm⟩
  have hNotAttached : ∀ positionedKey ∈ positionedKeys,
      ((listElementAt guardianSet.members positionedKey.1).elim false fun member => member.publicKey.isNone) = true := by
    intro positionedKey hPositionedKey
    obtain ⟨publicKey, hKey, rfl⟩ := List.mem_map.1 hPositionedKey
    obtain ⟨member, hAt, _, hNoKey⟩ := hMemberAt publicKey hKey
    have hNonNegative : ¬((positionOfKey publicKey : Int) < 0) := by omega
    simp [listElementAt, hNonNegative, hAt, hNoKey]
  have hMapped : mapOrFail
      (fun publicKey =>
        match elemIndex (crypto.guardianAddressFromPublicKey publicKey) (guardianAddressesOf guardianSet) with
        | none => Except.error "attach: public key derives no guardian address of the set"
        | some position => pure ((position : Int), publicKey))
      publicKeys = .ok positionedKeys := by
    apply mapOrFail_eq_ok_map
    intro publicKey hKey
    rw [hPositionOfKey publicKey hKey]
    rfl
  have hKeyCountPositive : 1 ≤ publicKeys.length := by
    cases publicKeys with
    | nil => exact absurd rfl hNonEmpty
    | cons => simp
  have hKeyCountBounded : publicKeys.length ≤ guardianSet.members.length := by
    have hBound : attachedMembers.countP (fun member => member.publicKey.isSome) ≤ guardianSet.members.length := by
      have := List.countP_le_length (p := fun member : GuardianSetMember => member.publicKey.isSome) (l := attachedMembers)
      simpa [attachedMembers] using this
    omega
  refine ⟨{ guardianSet with members := attachedMembers }, ?_⟩
  unfold attachGuardianPublicKeysToSet
  dsimp only
  rw [assertMsg_bind_ok_iff, assertMsg_bind_ok_iff, assertMsg_bind_ok_iff]
  have hDistinctCount := (distinctElementCount_eq_length_iff_nodup publicKeys).2 hKeysDistinct
  refine ⟨decide_eq_true (by omega), decide_eq_true (by simp only [numGuardians]; omega),
    decide_eq_true (by omega), ?_⟩
  rw [except_bind_ok_iff]
  refine ⟨positionedKeys, hMapped, ?_⟩
  rw [unit_bind_ok_iff, forEachOrFail_ok_iff]
  refine ⟨fun positionedKey hMem => (assertMsg_ok_iff _ _).2 (hNotAttached positionedKey hMem), ?_⟩
  rw [assertMsg_bind_ok_iff, assertMsg_bind_ok_iff, unit_bind_ok_iff]
  refine ⟨beq_iff_eq.2 ?_, beq_iff_eq.2 ?_, (checkGuardianSetMembersAreWellFormed_ok_iff crypto _).2 hWellFormed, rfl⟩
  · exact hAttachedAddresses
  · have hCountInt : ((attachedMembers.countP fun member => member.publicKey.isSome : Nat) : Int) =
        ((guardianSet.members.countP fun member => member.publicKey.isSome : Nat) : Int) + (publicKeys.length : Int) := by
      omega
    simp only [attachedPublicKeyCount, ← List.countP_eq_length_filter]
    exact hCountInt
end VaaGovernance

#print axioms VaaGovernance.attachGuardianPublicKeysToSet_accepts_keys_of_distinct_unkeyed_members
