import Refinement.Stdlib
import VaaGovernance.DamlPrelude

/-! The generated `DA.Map` builtins over keys with a lawful total order. -/

namespace Refinement

/-- A strict total order on map keys, as `DamlType.compareValues` computes it. -/
structure LawfulKeyOrder {κ : Type} [DamlLF.DamlType κ] (keyOrder : κ → κ → Ordering) : Prop where
  computes : ∀ left right, DamlLF.DamlType.compareValues left right = .ok (keyOrder left right)
  eq_iff : ∀ left right, keyOrder left right = .eq ↔ left = right
  gt_iff : ∀ left right, keyOrder left right = .gt ↔ keyOrder right left = .lt
  lt_trans : ∀ first second third, keyOrder first second = .lt → keyOrder second third = .lt →
    keyOrder first third = .lt

/-- Map entries with strictly ascending keys. -/
def KeysAscending {κ α : Type} (keyOrder : κ → κ → Ordering) (entries : List (κ × α)) : Prop :=
  (entries.map Prod.fst).Pairwise (fun left right => keyOrder left right = .lt)

section
open Classical
variable {κ α : Type} [DamlLF.DamlType κ] {keyOrder : κ → κ → Ordering}

theorem equal_of_lawfulKeyOrder (horder : LawfulKeyOrder keyOrder) (left right : κ) :
    DamlLF.Builtin.equal left right = .ok (decide (left = right)) := by
  simp only [DamlLF.Builtin.equal, horder.computes]
  by_cases h : left = right
  · simp [h, (horder.eq_iff right right).mpr rfl]; rfl
  · have hne : keyOrder left right ≠ .eq := fun hcompare => h ((horder.eq_iff left right).mp hcompare)
    cases hcompare : keyOrder left right <;> simp_all <;> rfl

theorem insertEntries_spec (horder : LawfulKeyOrder keyOrder) (key : κ) (value : α) :
    ∀ entries : List (κ × α), ∃ result, DamlLF.Builtin.genMapInsertEntries key value entries = .ok result ∧
      (∀ candidate, candidate ∈ result.map Prod.fst ↔ candidate = key ∨ candidate ∈ entries.map Prod.fst) ∧
      (KeysAscending keyOrder entries → KeysAscending keyOrder result)
  | [] => ⟨[(key, value)], rfl, by simp, by simp [KeysAscending]⟩
  | (entryKey, entryValue) :: rest => by
    obtain ⟨restResult, hrest, hrestMembers, hrestAscending⟩ := insertEntries_spec horder key value rest
    cases hcompare : keyOrder key entryKey with
    | lt =>
      refine ⟨(key, value) :: (entryKey, entryValue) :: rest, ?_, by simp, ?_⟩
      · simp [DamlLF.Builtin.genMapInsertEntries, horder.computes, hcompare, bind, Except.bind]; rfl
      · intro hascending
        simp only [KeysAscending, List.map_cons, List.pairwise_cons] at hascending ⊢
        refine ⟨?_, hascending⟩
        intro other hother
        simp only [List.mem_cons] at hother
        rcases hother with heq | hin
        · subst heq; exact hcompare
        · exact horder.lt_trans _ _ _ hcompare (hascending.1 other hin)
    | eq =>
      have hkey : entryKey = key := ((horder.eq_iff key entryKey).mp hcompare).symm
      subst entryKey
      refine ⟨(key, value) :: rest, ?_, by simp, ?_⟩
      · simp [DamlLF.Builtin.genMapInsertEntries, horder.computes, hcompare, bind, Except.bind]; rfl
      · intro hascending; simpa [KeysAscending] using hascending
    | gt =>
      refine ⟨(entryKey, entryValue) :: restResult, ?_, ?_, ?_⟩
      · simp [DamlLF.Builtin.genMapInsertEntries, horder.computes, hcompare, hrest, bind, Except.bind]; rfl
      · intro candidate
        simp only [List.map_cons, List.mem_cons, hrestMembers]
        exact or_left_comm
      · intro hascending
        simp only [KeysAscending, List.map_cons, List.pairwise_cons] at hascending ⊢
        refine ⟨?_, hrestAscending hascending.2⟩
        intro other hother
        rcases (hrestMembers other).mp hother with heq | hin
        · rw [heq]; exact (horder.gt_iff key entryKey).mp hcompare
        · exact hascending.1 other hin

theorem lookupEntries_insert (horder : LawfulKeyOrder keyOrder) (key : κ) (value : α) (target : κ) :
    ∀ (entries result : List (κ × α)), DamlLF.Builtin.genMapInsertEntries key value entries = .ok result →
      DamlLF.Builtin.genMapLookupEntries target result
        = if target = key then .ok (some value) else DamlLF.Builtin.genMapLookupEntries target entries
  | [], result, hinsert => by
    simp only [DamlLF.Builtin.genMapInsertEntries, pure, Except.pure, Except.ok.injEq] at hinsert
    subst hinsert
    by_cases htarget : target = key <;>
      simp [htarget, DamlLF.Builtin.genMapLookupEntries, equal_of_lawfulKeyOrder horder, bind, Except.bind] <;> rfl
  | (entryKey, entryValue) :: rest, result, hinsert => by
    simp only [DamlLF.Builtin.genMapInsertEntries, horder.computes, bind, Except.bind] at hinsert
    cases hcompare : keyOrder key entryKey with
    | lt =>
      simp only [hcompare, pure, Except.pure, Except.ok.injEq] at hinsert
      subst hinsert
      by_cases htarget : target = key
      · simp [htarget, DamlLF.Builtin.genMapLookupEntries, equal_of_lawfulKeyOrder horder, bind, Except.bind]; rfl
      · conv => lhs; rw [DamlLF.Builtin.genMapLookupEntries]
        simp [htarget, equal_of_lawfulKeyOrder horder, bind, Except.bind]
    | eq =>
      have hkey : entryKey = key := ((horder.eq_iff key entryKey).mp hcompare).symm
      subst entryKey
      simp only [hcompare, pure, Except.pure, Except.ok.injEq] at hinsert
      subst hinsert
      by_cases htarget : target = key
      · simp [htarget, DamlLF.Builtin.genMapLookupEntries, equal_of_lawfulKeyOrder horder, bind, Except.bind]; rfl
      · simp [htarget, DamlLF.Builtin.genMapLookupEntries, equal_of_lawfulKeyOrder horder, bind, Except.bind]
    | gt =>
      simp only [hcompare] at hinsert
      cases hrest : DamlLF.Builtin.genMapInsertEntries key value rest with
      | error failure => simp [hrest] at hinsert
      | ok restResult =>
        simp only [hrest, pure, Except.pure, Except.ok.injEq] at hinsert
        subst hinsert
        have hrestLookup := lookupEntries_insert horder key value target rest restResult hrest
        have hentryNotKey : entryKey ≠ key := by
          intro heq; subst heq; rw [(horder.eq_iff entryKey entryKey).mpr rfl] at hcompare; cases hcompare
        by_cases htarget : target = key
        · subst htarget
          simp only [DamlLF.Builtin.genMapLookupEntries, equal_of_lawfulKeyOrder horder, bind, Except.bind]
          simp [Ne.symm hentryNotKey, hrestLookup]
        · simp only [DamlLF.Builtin.genMapLookupEntries, equal_of_lawfulKeyOrder horder, bind, Except.bind]
          simp [htarget, hrestLookup]

end

open LF_daml_stdlib_3_7_3_dcdd7130 LF_daml_prim_DA_Types_1_0_0_5aee9b21

/-- `DA.Map.fromList`: inserts left to right, so a later pair replaces an earlier one. -/
def mapFromListEntries {κ α : Type} [DamlLF.DamlType κ] (pairs : List (DA.Types.Tuple2 κ α)) :
    DamlLF.M (DamlLF.GenMap κ α) :=
  DamlLF.Builtin.foldl (fun accumulated => .ok (fun pair => DamlLF.Builtin.genMapInsert pair._1 pair._2 accumulated))
    ⟨[]⟩ pairs

theorem mapFromList_eq {κ : Type} [DamlLF.DamlType κ] :
    DA.Map.fromList κ = .ok (fun α _ => .ok (fun _ => .ok (fun pairs => mapFromListEntries (α := α) pairs))) := by
  simp [DA.Map.fromList, DA.Map.insert, DA.Map.empty, DA.Internal.Prelude.foldl, mapFromListEntries]
  rfl

section
open Classical

/-- The value of the last pair with key `target`. -/
noncomputable def lastPairValue {κ α : Type} (target : κ) (pairs : List (DA.Types.Tuple2 κ α)) : Option α :=
  (pairs.reverse.find? (fun pair => decide (pair._1 = target))).map (·._2)

theorem lastPairValue_cons {κ α : Type} (target : κ) (pair : DA.Types.Tuple2 κ α) (rest : List (DA.Types.Tuple2 κ α)) :
    lastPairValue target (pair :: rest)
      = match lastPairValue target rest with
        | some value => some value
        | none => if pair._1 = target then some pair._2 else none := by
  unfold lastPairValue
  rw [List.reverse_cons, List.find?_append]
  cases hfind : rest.reverse.find? (fun pair => decide (pair._1 = target)) <;>
    by_cases hkey : pair._1 = target <;> simp [hkey]

theorem mapFromListEntries_spec {κ α : Type} [DamlLF.DamlType κ] {keyOrder : κ → κ → Ordering}
    (horder : LawfulKeyOrder keyOrder) :
    ∀ (pairs : List (DA.Types.Tuple2 κ α)) (accumulated : DamlLF.GenMap κ α), KeysAscending keyOrder accumulated.entries →
      ∃ result, DamlLF.Builtin.foldl
          (fun accumulated => .ok (fun pair => DamlLF.Builtin.genMapInsert pair._1 pair._2 accumulated))
          accumulated pairs = .ok result ∧
        KeysAscending keyOrder result.entries ∧
        (∀ candidate, candidate ∈ result.entries.map Prod.fst ↔
          candidate ∈ accumulated.entries.map Prod.fst ∨ candidate ∈ pairs.map (·._1)) ∧
        (∀ target, DamlLF.Builtin.genMapLookupEntries target result.entries
          = match lastPairValue target pairs with
            | some value => .ok (some value)
            | none => DamlLF.Builtin.genMapLookupEntries target accumulated.entries)
  | [], accumulated, hascending => ⟨accumulated, rfl, hascending, by simp, by intro target; simp [lastPairValue]⟩
  | pair :: rest, accumulated, hascending => by
    obtain ⟨inserted, hinsert, hinsertedMembers, hinsertedAscending⟩ :=
      insertEntries_spec horder pair._1 pair._2 accumulated.entries
    obtain ⟨result, hfold, hresultAscending, hresultMembers, hresultLookup⟩ :=
      mapFromListEntries_spec horder rest ⟨inserted⟩ (hinsertedAscending hascending)
    refine ⟨result, ?_, hresultAscending, ?_, ?_⟩
    · rw [DamlLF.Builtin.foldl]
      simp only [DamlLF.Builtin.genMapInsert, hinsert, bind, Except.bind, pure, Except.pure]
      exact hfold
    · intro candidate
      rw [hresultMembers candidate, hinsertedMembers candidate]
      simp only [List.map_cons, List.mem_cons]
      constructor
      · rintro ((heq | hin) | hrest)
        · exact Or.inr (Or.inl heq)
        · exact Or.inl hin
        · exact Or.inr (Or.inr hrest)
      · rintro (hin | heq | hrest)
        · exact Or.inl (Or.inr hin)
        · exact Or.inl (Or.inl heq)
        · exact Or.inr hrest
    · intro target
      rw [hresultLookup target, lastPairValue_cons]
      cases lastPairValue target rest with
      | some value => rfl
      | none =>
        simp only
        rw [lookupEntries_insert horder pair._1 pair._2 target accumulated.entries inserted hinsert]
        by_cases hkey : pair._1 = target
        · simp [hkey]
        · have htarget : ¬ target = pair._1 := fun heq => hkey heq.symm
          simp [hkey, htarget]

end

theorem length_eq_distinctElementCount {α : Type} [DecidableEq α] :
    ∀ (elements members : List α), members.Nodup → (∀ candidate, candidate ∈ members ↔ candidate ∈ elements) →
      members.length = VaaGovernance.distinctElementCount elements
  | [], members, _, hmembers => by
    cases members with
    | nil => rfl
    | cons first rest => exact absurd ((hmembers first).mp (by simp)) (by simp)
  | element :: rest, members, hnodup, hmembers => by
    by_cases hrepeat : element ∈ rest
    · simp only [VaaGovernance.distinctElementCount, hrepeat, ite_true]
      apply length_eq_distinctElementCount rest members hnodup
      intro candidate
      rw [hmembers candidate, List.mem_cons]
      constructor
      · rintro (heq | hin)
        · rw [heq]; exact hrepeat
        · exact hin
      · exact Or.inr
    · simp only [VaaGovernance.distinctElementCount, hrepeat, ite_false]
      have hmember : element ∈ members := (hmembers element).mpr (by simp)
      have hrest := length_eq_distinctElementCount rest (members.erase element) (hnodup.erase element) (by
        intro candidate
        rw [hnodup.mem_erase_iff, hmembers candidate, List.mem_cons]
        constructor
        · rintro ⟨hne, heq | hin⟩
          · exact absurd heq hne
          · exact hin
        · intro hin
          exact ⟨fun heq => hrepeat (heq ▸ hin), Or.inr hin⟩)
      rw [List.length_erase_of_mem hmember] at hrest
      have hpositive : 0 < members.length := List.length_pos_of_mem hmember
      omega

theorem keysAscending_nodup {κ α : Type} [DamlLF.DamlType κ] {keyOrder : κ → κ → Ordering}
    (horder : LawfulKeyOrder keyOrder) (entries : List (κ × α)) (hascending : KeysAscending keyOrder entries) :
    (entries.map Prod.fst).Nodup := by
  apply List.Pairwise.imp _ hascending
  intro left right hlt heq
  subst heq
  rw [(horder.eq_iff left left).mpr rfl] at hlt
  cases hlt

end Refinement
