import VaaGovernance.DamlPrelude

namespace VaaGovernance

theorem except_bind_ok_iff {α β : Type} (first : Except String α) (next : α → Except String β) (result : β) :
    (first >>= next) = .ok result ↔ ∃ intermediate, first = .ok intermediate ∧ next intermediate = .ok result := by
  cases first with
  | error message => simp [bind, Except.bind]
  | ok value => simp [bind, Except.bind]

theorem exists_unit_iff (property : Unit → Prop) : (∃ value : Unit, property value) ↔ property () :=
  ⟨fun ⟨⟨⟩, h⟩ => h, fun h => ⟨(), h⟩⟩

theorem optionalToEither_ok_iff {α : Type} (message : String) (optionalValue : Option α) (value : α) :
    optionalToEither message optionalValue = .ok value ↔ optionalValue = some value := by
  cases optionalValue <;> simp [optionalToEither]

theorem except_bind_error_of_error {α β : Type} (message : String) (next : α → Except String β) :
    ((Except.error message : Except String α) >>= next) = .error message := rfl

theorem assertMsg_ok_iff (message : String) (condition : Bool) :
    assertMsg message condition = .ok () ↔ condition = true := by
  unfold assertMsg; cases condition <;> simp

theorem assertMsg_bind_ok_iff {β : Type} (message : String) (condition : Bool)
    (next : Unit → Except String β) (result : β) :
    (assertMsg message condition >>= next) = .ok result ↔ condition = true ∧ next () = .ok result := by
  rw [except_bind_ok_iff]
  constructor
  · rintro ⟨⟨⟩, hAssert, hNext⟩
    exact ⟨(assertMsg_ok_iff _ _).1 hAssert, hNext⟩
  · rintro ⟨hCondition, hNext⟩
    exact ⟨(), (assertMsg_ok_iff _ _).2 hCondition, hNext⟩

theorem unit_bind_ok_iff {β : Type} (first : Except String Unit)
    (next : Unit → Except String β) (result : β) :
    (first >>= next) = .ok result ↔ first = .ok () ∧ next () = .ok result := by
  rw [except_bind_ok_iff]
  constructor
  · rintro ⟨⟨⟩, h1, h2⟩; exact ⟨h1, h2⟩
  · rintro ⟨h1, h2⟩; exact ⟨(), h1, h2⟩

theorem forEachOrFail_ok_iff {α : Type} (check : α → Except String Unit) (elements : List α) :
    forEachOrFail check elements = .ok () ↔ ∀ element ∈ elements, check element = .ok () := by
  induction elements with
  | nil => simp [forEachOrFail]
  | cons head rest ih =>
    simp only [forEachOrFail]
    rw [unit_bind_ok_iff, ih]
    simp

theorem mapOrFail_ok_length {α β : Type} (transform : α → Except String β) :
    ∀ (elements : List α) (results : List β), mapOrFail transform elements = .ok results →
      results.length = elements.length
  | [], results, h => by
    simp [mapOrFail] at h; cases h; rfl
  | head :: rest, results, h => by
    simp only [mapOrFail] at h
    obtain ⟨transformed, _, h2⟩ := (except_bind_ok_iff _ _ _).1 h
    obtain ⟨transformedRest, h3, h4⟩ := (except_bind_ok_iff _ _ _).1 h2
    cases h4
    simp [mapOrFail_ok_length transform rest transformedRest h3]

theorem mapOrFail_ok_forall {α β : Type} (transform : α → Except String β) :
    ∀ (elements : List α) (results : List β), mapOrFail transform elements = .ok results →
      ∀ result ∈ results, ∃ element ∈ elements, transform element = .ok result
  | [], results, h => by
    simp [mapOrFail] at h; cases h; simp
  | head :: rest, results, h => by
    simp only [mapOrFail] at h
    obtain ⟨transformed, h1, h2⟩ := (except_bind_ok_iff _ _ _).1 h
    obtain ⟨transformedRest, h3, h4⟩ := (except_bind_ok_iff _ _ _).1 h2
    cases h4
    intro result hResult
    rcases List.mem_cons.1 hResult with hEq | hRest
    · exact ⟨head, List.mem_cons_self .., hEq ▸ h1⟩
    · obtain ⟨element, hMem, hTransform⟩ := mapOrFail_ok_forall transform rest transformedRest h3 result hRest
      exact ⟨element, List.mem_cons_of_mem _ hMem, hTransform⟩

theorem distinctElementCount_le_length {α : Type} [DecidableEq α] :
    ∀ elements : List α, distinctElementCount elements ≤ elements.length
  | [] => by simp [distinctElementCount]
  | head :: rest => by
    have := distinctElementCount_le_length rest
    simp only [distinctElementCount, List.length_cons]
    split <;> omega

theorem distinctElementCount_eq_length_iff_nodup {α : Type} [DecidableEq α] :
    ∀ elements : List α, distinctElementCount elements = elements.length ↔ elements.Nodup
  | [] => by simp [distinctElementCount]
  | head :: rest => by
    have hLe := distinctElementCount_le_length rest
    have ih := distinctElementCount_eq_length_iff_nodup rest
    simp only [distinctElementCount, List.length_cons, List.nodup_cons]
    split
    · rename_i hMem
      constructor
      · intro h; omega
      · intro h; exact absurd hMem h.1
    · rename_i hMem
      constructor
      · intro h; exact ⟨hMem, ih.1 (by omega)⟩
      · intro h; have := ih.2 h.2; omega

theorem elemIndex_some_get {α : Type} [DecidableEq α] (target : α) :
    ∀ (elements : List α) (position : Nat), elemIndex target elements = some position →
      elements[position]? = some target
  | [], position, h => by simp [elemIndex] at h
  | head :: rest, position, h => by
    simp only [elemIndex] at h
    split at h
    · rename_i hHead; cases h; simp [hHead]
    · cases hRest : elemIndex target rest with
      | none => simp [hRest] at h
      | some restPosition =>
        simp [hRest] at h
        subst h
        simpa using elemIndex_some_get target rest restPosition hRest

theorem listElementAt_some {α : Type} {elements : List α} {index : Int} {element : α}
    (h : listElementAt elements index = some element) :
    0 ≤ index ∧ elements[index.toNat]? = some element := by
  unfold listElementAt at h
  split at h
  · simp at h
  · exact ⟨by omega, h⟩

theorem length_filter_add_length_filter_not {α : Type} (keep : α → Bool) :
    ∀ elements : List α,
      (elements.filter keep).length + (elements.filter (fun element => !keep element)).length = elements.length
  | [] => rfl
  | head :: rest => by
    have ih := length_filter_add_length_filter_not keep rest
    cases hKeep : keep head
    · simp only [List.filter_cons, hKeep, Bool.not_false, ite_true, List.length_cons]
      simp only [Bool.false_eq_true, ite_false]; omega
    · simp only [List.filter_cons, hKeep, Bool.not_true, ite_true, List.length_cons]
      simp only [Bool.false_eq_true, ite_false]; omega

/-! ### OrderedMap lemmas -/

namespace OrderedMap

variable {valueType : Type}

theorem lookup_some_mem (key : Int) :
    ∀ (entries : OrderedMap valueType) (value : valueType), entries.lookup key = some value →
      (key, value) ∈ entries
  | [], value, h => by simp [lookup] at h
  | (entryKey, entryValue) :: rest, value, h => by
    simp only [lookup] at h
    split at h
    · rename_i hKey; cases h; subst hKey; simp
    · exact List.mem_cons_of_mem _ (lookup_some_mem key rest value h)

theorem lookup_of_mem_ascending (key : Int) (value : valueType) :
    ∀ (entries : OrderedMap valueType), entries.KeysStrictlyAscending → (key, value) ∈ entries →
      entries.lookup key = some value
  | [], _, h => by simp at h
  | (entryKey, entryValue) :: rest, hSorted, hMem => by
    unfold KeysStrictlyAscending at hSorted
    simp only [List.map_cons, List.pairwise_cons, List.mem_map] at hSorted
    simp only [lookup]
    rcases List.mem_cons.1 hMem with hEq | hRest
    · cases hEq; simp
    · have hLess : entryKey < key := hSorted.1 key ⟨(key, value), hRest, rfl⟩
      rw [ite_eq_right (by omega)]
      exact lookup_of_mem_ascending key value rest hSorted.2 hRest

theorem lookup_eq_none_of_not_mem_keys (key : Int) :
    ∀ (entries : OrderedMap valueType), key ∉ entries.map Prod.fst → entries.lookup key = none
  | [], _ => rfl
  | (entryKey, entryValue) :: rest, hNotMem => by
    simp only [List.map_cons, List.mem_cons, not_or] at hNotMem
    simp only [lookup]
    rw [ite_eq_right (fun h => hNotMem.1 h.symm)]
    exact lookup_eq_none_of_not_mem_keys key rest hNotMem.2

theorem lookup_some_iff_mem (key : Int) (value : valueType) (entries : OrderedMap valueType)
    (hSorted : entries.KeysStrictlyAscending) :
    entries.lookup key = some value ↔ (key, value) ∈ entries :=
  ⟨lookup_some_mem key entries value, lookup_of_mem_ascending key value entries hSorted⟩

theorem mem_keys_of_lookup_some (key : Int) (entries : OrderedMap valueType) (value : valueType)
    (h : entries.lookup key = some value) : key ∈ entries.map Prod.fst :=
  List.mem_map.2 ⟨(key, value), lookup_some_mem key entries value h, rfl⟩

theorem keys_insert_subset (key : Int) (value : valueType) :
    ∀ (entries : OrderedMap valueType) (otherKey : Int),
      otherKey ∈ (entries.insert key value).map Prod.fst → otherKey = key ∨ otherKey ∈ entries.map Prod.fst
  | [], otherKey, h => by simp [insert] at h; exact Or.inl h
  | (entryKey, entryValue) :: rest, otherKey, h => by
    simp only [insert] at h
    split at h
    · simp at h; rcases h with h | h | h <;> simp [h]
    · split at h
      · simp at h; rcases h with h | h <;> simp [h]
      · simp only [List.map_cons, List.mem_cons] at h
        rcases h with h | h
        · simp [h]
        · rcases keys_insert_subset key value rest otherKey h with h' | h'
          · exact Or.inl h'
          · simp [h']

theorem insert_ascending (key : Int) (value : valueType) :
    ∀ (entries : OrderedMap valueType), entries.KeysStrictlyAscending →
      (entries.insert key value).KeysStrictlyAscending
  | [], _ => by simp [insert, KeysStrictlyAscending]
  | (entryKey, entryValue) :: rest, hSorted => by
    unfold KeysStrictlyAscending at hSorted ⊢
    simp only [List.map_cons, List.pairwise_cons, List.mem_map] at hSorted
    simp only [insert]
    split
    · rename_i hLess
      simp only [List.map_cons, List.pairwise_cons, List.mem_cons, List.mem_map]
      refine ⟨?_, hSorted.1, hSorted.2⟩
      rintro otherKey (h | ⟨entry, hEntry, rfl⟩)
      · omega
      · have := hSorted.1 entry.1 ⟨entry, hEntry, rfl⟩; omega
    · split
      · rename_i _ hEq
        subst hEq
        simp only [List.map_cons, List.pairwise_cons, List.mem_map]
        exact ⟨hSorted.1, hSorted.2⟩
      · rename_i hNotLess hNotEq
        simp only [List.map_cons, List.pairwise_cons]
        refine ⟨?_, insert_ascending key value rest hSorted.2⟩
        intro otherKey hOther
        rcases keys_insert_subset key value rest otherKey hOther with h | h
        · omega
        · exact hSorted.1 otherKey (by simpa using h)

theorem lookup_insert_same (key : Int) (value : valueType) :
    ∀ (entries : OrderedMap valueType), (entries.insert key value).lookup key = some value
  | [] => by simp [insert, lookup]
  | (entryKey, entryValue) :: rest => by
    simp only [insert]
    split
    · simp [lookup]
    · split
      · simp [lookup]
      · rename_i _ hNotEq
        simp only [lookup]
        rw [ite_eq_right (fun h => hNotEq h.symm)]
        exact lookup_insert_same key value rest

theorem lookup_insert_other (key otherKey : Int) (value : valueType) (hNe : otherKey ≠ key) :
    ∀ (entries : OrderedMap valueType), (entries.insert key value).lookup otherKey = entries.lookup otherKey
  | [] => by simp [insert, lookup, Ne.symm hNe]
  | (entryKey, entryValue) :: rest => by
    simp only [insert]
    split
    · simp [lookup, Ne.symm hNe]
    · split
      · rename_i _ hEq
        subst hEq
        simp [lookup, Ne.symm hNe]
      · simp only [lookup]
        split
        · rfl
        · exact lookup_insert_other key otherKey value hNe rest

theorem mem_insert (key : Int) (value : valueType) :
    ∀ (entries : OrderedMap valueType) (entry : Int × valueType), entry ∈ entries.insert key value →
      entry = (key, value) ∨ entry ∈ entries
  | [], entry, h => by simp [insert] at h; exact Or.inl h
  | (entryKey, entryValue) :: rest, entry, h => by
    simp only [insert] at h
    split at h
    · simp only [List.mem_cons] at h
      rcases h with h | h | h
      · exact Or.inl h
      · simp [h]
      · simp [h]
    · split at h
      · simp only [List.mem_cons] at h
        rcases h with h | h
        · exact Or.inl h
        · simp [h]
      · simp only [List.mem_cons] at h
        rcases h with h | h
        · simp [h]
        · rcases mem_insert key value rest entry h with h' | h'
          · exact Or.inl h'
          · simp [h']

theorem length_insert_le (key : Int) (value : valueType) :
    ∀ (entries : OrderedMap valueType), (entries.insert key value).length ≤ entries.length + 1
  | [] => by simp [insert]
  | (entryKey, entryValue) :: rest => by
    simp only [insert]
    split
    · simp
    · split
      · simp
      · have := length_insert_le key value rest; simp; omega

theorem length_insert_of_mem_keys (key : Int) (value : valueType) :
    ∀ (entries : OrderedMap valueType), entries.KeysStrictlyAscending → key ∈ entries.map Prod.fst →
      (entries.insert key value).length = entries.length
  | [], _, h => by simp at h
  | (entryKey, entryValue) :: rest, hSorted, h => by
    unfold KeysStrictlyAscending at hSorted
    simp only [List.map_cons, List.pairwise_cons] at hSorted
    simp only [insert]
    simp only [List.map_cons, List.mem_cons] at h
    split
    · rename_i hLess
      rcases h with h | h
      · omega
      · have := hSorted.1 key h; omega
    · split
      · simp
      · rcases h with h | h
        · omega
        · simp [length_insert_of_mem_keys key value rest hSorted.2 h]

/-- Inserting a key above every existing key appends the entry. -/
theorem insert_of_above_all (key : Int) (value : valueType) :
    ∀ (entries : OrderedMap valueType), (∀ entry ∈ entries, entry.1 < key) →
      entries.insert key value = entries ++ [(key, value)]
  | [], _ => by simp [insert]
  | (entryKey, entryValue) :: rest, hAbove => by
    have hHead := hAbove (entryKey, entryValue) (by simp)
    simp only [insert]
    rw [ite_eq_right (by simp at hHead; omega), ite_eq_right (by simp at hHead; omega)]
    rw [insert_of_above_all key value rest (fun entry hEntry => hAbove entry (List.mem_cons_of_mem _ hEntry))]
    simp

theorem fromList_of_ascending_aux :
    ∀ (entries accumulated : OrderedMap valueType), (accumulated ++ entries).KeysStrictlyAscending →
      entries.foldl (fun accumulatedMap entry => accumulatedMap.insert entry.1 entry.2) accumulated
        = accumulated ++ entries
  | [], accumulated, _ => by simp
  | (entryKey, entryValue) :: rest, accumulated, hSorted => by
    simp only [List.foldl_cons]
    have hAbove : ∀ entry ∈ accumulated, entry.1 < entryKey := by
      intro entry hEntry
      unfold KeysStrictlyAscending at hSorted
      rw [List.map_append, List.pairwise_append] at hSorted
      exact hSorted.2.2 entry.1 (List.mem_map.2 ⟨entry, hEntry, rfl⟩) entryKey (by simp)
    rw [insert_of_above_all entryKey entryValue accumulated hAbove]
    have := fromList_of_ascending_aux rest (accumulated ++ [(entryKey, entryValue)]) (by simpa using hSorted)
    simpa using this

theorem fromList_of_ascending (entries : OrderedMap valueType) (hSorted : entries.KeysStrictlyAscending) :
    OrderedMap.fromList entries = entries := by
  unfold fromList
  simpa using fromList_of_ascending_aux entries [] (by simpa using hSorted)

theorem sublist_ascending {entries sublistEntries : OrderedMap valueType}
    (hSub : sublistEntries.Sublist entries) (hSorted : entries.KeysStrictlyAscending) :
    sublistEntries.KeysStrictlyAscending :=
  List.Pairwise.sublist (hSub.map Prod.fst) hSorted

end OrderedMap

/-! ### dedupSort membership -/

theorem mem_insertSortedWithoutDuplicate {α : Type} [DecidableEq α] (lessThan : α → α → Bool)
    (element : α) :
    ∀ (sorted : List α) (candidate : α),
      candidate ∈ insertSortedWithoutDuplicate lessThan element sorted ↔ candidate = element ∨ candidate ∈ sorted
  | [], candidate => by simp [insertSortedWithoutDuplicate]
  | head :: rest, candidate => by
    simp only [insertSortedWithoutDuplicate]
    split
    · simp
    · split
      · rename_i _ hEq
        subst hEq
        simp only [List.mem_cons]
        constructor
        · intro h; exact Or.inr h
        · rintro (h | h | h)
          · exact Or.inl h
          · exact Or.inl h
          · exact Or.inr h
      · simp only [List.mem_cons, mem_insertSortedWithoutDuplicate lessThan element rest candidate]
        constructor
        · rintro (h | h | h)
          · exact Or.inr (Or.inl h)
          · exact Or.inl h
          · exact Or.inr (Or.inr h)
        · rintro (h | h | h)
          · exact Or.inr (Or.inl h)
          · exact Or.inl h
          · exact Or.inr (Or.inr h)

theorem mem_dedupSort {α : Type} [DecidableEq α] (lessThan : α → α → Bool) :
    ∀ (elements : List α) (candidate : α), candidate ∈ dedupSort lessThan elements ↔ candidate ∈ elements
  | [], candidate => by simp [dedupSort]
  | head :: rest, candidate => by
    have ih := mem_dedupSort lessThan rest candidate
    simp only [dedupSort, List.foldr_cons] at ih ⊢
    rw [mem_insertSortedWithoutDuplicate, ih]
    simp

end VaaGovernance
