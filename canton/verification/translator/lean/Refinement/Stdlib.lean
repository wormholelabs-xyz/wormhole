import Generated.Core.Part003
import DamlLF.Lemmas

/-! Semantics of the generated Daml standard-library functions on the critical path. -/

namespace Refinement

open LF_daml_stdlib_3_7_3_dcdd7130 LF_daml_prim_DA_Types_1_0_0_5aee9b21

abbrev Either := DA.Types.Either

/-- Daml `assertMsg` in `Either Text`. -/
def assertEither (message : String) (condition : Bool) : Either String Unit :=
  if condition then .Right () else .Left message

theorem assertMsg_either (message : String) (condition : Bool) :
    DamlLF.bindM
      (DamlLF.bindM (DA.Internal.Assert.assertMsg (Either String) (fun _ _ => inferInstance))
        (fun withDictionary => withDictionary DA.Internal.Assert.«$$fCanAssertEither»))
      (fun withMessage => DamlLF.bindM (withMessage message) (fun check => check condition))
      = .ok (assertEither message condition) := by
  cases condition <;>
    simp [DA.Internal.Assert.assertMsg, DA.Internal.Assert.«$$fCanAssertEither», assertEither,
      DA.Internal.Prelude.«$$fActionEither», DA.Internal.Assert.«$$cassertFail1», DamlLF.defaultFuel,
      DA.Internal.Prelude.«$$fApplicativeEither», DA.Types.«$$WLeft», DA.Types.«$$WRight»]

theorem addInt64_ok (left right : Int) (hlow : DamlLF.int64MinValue ≤ left + right)
    (hhigh : left + right ≤ DamlLF.int64MaxValue) : DamlLF.Builtin.addInt64 left right = .ok (left + right) := by
  simp [DamlLF.Builtin.addInt64, DamlLF.Builtin.checkInt64, hlow, hhigh]; rfl

theorem subInt64_ok (left right : Int) (hlow : DamlLF.int64MinValue ≤ left - right)
    (hhigh : left - right ≤ DamlLF.int64MaxValue) : DamlLF.Builtin.subInt64 left right = .ok (left - right) := by
  simp [DamlLF.Builtin.subInt64, DamlLF.Builtin.checkInt64, hlow, hhigh]; rfl

theorem foldl_count {α : Type} :
    ∀ (elements : List α) (count : Int), 0 ≤ count → count + elements.length ≤ DamlLF.int64MaxValue →
      DamlLF.Builtin.foldl (fun (accumulated : Int) => DamlLF.pureM (fun (_ : α) => DamlLF.Builtin.addInt64 accumulated 1))
        count elements = .ok (count + elements.length)
  | [], count, _, _ => by simp [DamlLF.Builtin.foldl]; rfl
  | _ :: rest, count, hnonneg, hbound => by
      have hstep : DamlLF.Builtin.addInt64 count 1 = .ok (count + 1) :=
        addInt64_ok count 1 (by simp [DamlLF.int64MinValue]; omega) (by simp at hbound; omega)
      have hrest := foldl_count rest (count + 1) (by omega) (by simp at hbound; omega)
      rw [DamlLF.Builtin.foldl]
      simp only [DamlLF.pureM_eq, bind, Except.bind, hstep]
      simp only [DamlLF.pureM_eq] at hrest
      rw [hrest]; congr 1; simp; omega

theorem length_eq {α : Type} [DamlLF.DamlType α] (elements : List α) (hbound : elements.length ≤ DamlLF.int64MaxValue) :
    DamlLF.bindM (DA.Internal.Prelude.length α) (fun count => count elements) = .ok (elements.length : Int) := by
  have := foldl_count elements 0 (Int.le_refl 0) (by simpa using hbound)
  simp only [Int.zero_add] at this
  simpa [DA.Internal.Prelude.length, DA.Internal.Prelude.foldl] using this

/-- Daml `DA.List.Total.(!!)`: `none` for a negative or out-of-range index. -/
def listElementAt {α : Type} (elements : List α) (index : Int) : Option α :=
  if index < 0 then none else elements[index.toNat]?

theorem totalIndex_eq {α : Type} [DamlLF.DamlType α] :
    ∀ (elements : List α) (index : Int) (fuel : Nat), elements.length < fuel → index ≤ DamlLF.int64MaxValue →
      DamlLF.bindM (DamlLF.bindM (DA.List.Total.«$u0021$u0021» fuel) (fun withType => withType α))
        (fun atList => DamlLF.bindM (atList elements) (fun atIndex => atIndex index))
        = .ok (listElementAt elements index)
  | [], index, fuel + 1, _, _ => by
      by_cases hneg : index < 0 <;> simp [DA.List.Total.«$u0021$u0021», listElementAt, hneg]
  | element :: rest, index, fuel + 1, hfuel, hbound => by
      by_cases hneg : index < 0
      · simp [DA.List.Total.«$u0021$u0021», listElementAt, hneg]
      · by_cases hzero : index = 0
        · subst hzero; simp [DA.List.Total.«$u0021$u0021», listElementAt]
        · have hpred : DamlLF.Builtin.subInt64 index 1 = .ok (index - 1) :=
            subInt64_ok index 1 (by simp [DamlLF.int64MinValue]; omega) (by simp [DamlLF.int64MaxValue] at hbound ⊢; omega)
          have hrest := totalIndex_eq rest (index - 1) fuel (by simp at hfuel; omega) (by simp [DamlLF.int64MaxValue] at hbound ⊢; omega)
          rw [DA.List.Total.«$u0021$u0021»]
          simp only [DamlLF.bindM_ok, DamlLF.pureM_eq, DamlLF.Builtin.less_int, hneg, decide_false,
            DamlLF.Builtin.equal_int, hzero, hpred] at hrest ⊢
          rw [hrest]
          simp only [listElementAt]
          have hpos : ¬ index - 1 < 0 := by omega
          simp only [hpos, hneg, ite_false]
          congr 1
          have : index.toNat = (index - 1).toNat + 1 := by omega
          rw [this]; rfl

end Refinement
