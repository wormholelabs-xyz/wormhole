import DamlLF.Builtins

/-!
Rewrite rules for proofs about generated code: monad steps and the builtins at concrete types.
-/

namespace DamlLF

@[simp] theorem bindM_ok {α : Type u} {β : Type v} (value : α) (continuation : α → M β) :
    bindM (.ok value) continuation = continuation value := rfl

@[simp] theorem bindM_error {α : Type u} {β : Type v} (failure : DamlError) (continuation : α → M β) :
    bindM (.error failure : M α) continuation = .error failure := rfl

@[simp] theorem pureM_eq {α : Type u} (value : α) : pureM value = .ok value := rfl

@[simp] theorem failM_eq {α : Type u} (failure : DamlError) : (failM failure : M α) = .error failure := rfl

theorem bindM_eq_ok {α : Type u} {β : Type v} {computation : M α} {continuation : α → M β} {result : β} :
    bindM computation continuation = .ok result ↔ ∃ value, computation = .ok value ∧ continuation value = .ok result := by
  cases computation <;> simp [bindM]

namespace Builtin

theorem compareInt_ok (left right : Int) :
    (DamlType.compareValues left right : M Ordering) = .ok (compare left right) := rfl

@[simp] theorem less_int (left right : Int) : less (α := Int) left right = .ok (decide (left < right)) := by
  simp only [less, compareInt_ok]
  cases hc : compare left right <;> simp_all [Int.compare_eq_lt.symm] <;> rfl

@[simp] theorem greater_int (left right : Int) : greater (α := Int) left right = .ok (decide (left > right)) := by
  simp only [greater, compareInt_ok]
  cases hc : compare left right <;> simp_all [Int.compare_eq_gt.symm] <;> rfl

@[simp] theorem greaterEq_int (left right : Int) : greaterEq (α := Int) left right = .ok (decide (left ≥ right)) := by
  simp only [greaterEq, compareInt_ok]
  have hlt := Int.compare_eq_lt (a := left) (b := right)
  cases hc : compare left right <;> simp_all <;> first | rfl | (simp [Int.not_le.mpr hlt]; rfl) | skip

@[simp] theorem lessEq_int (left right : Int) : lessEq (α := Int) left right = .ok (decide (left ≤ right)) := by
  simp only [lessEq, compareInt_ok]
  have hgt := Int.compare_eq_gt (a := left) (b := right)
  cases hc : compare left right <;> simp_all <;> first | rfl | (simp [Int.not_le.mpr hgt]; rfl) | skip

@[simp] theorem equal_int (left right : Int) : equal (α := Int) left right = .ok (decide (left = right)) := by
  simp only [equal, compareInt_ok]
  by_cases h : left = right
  · subst h; simp; rfl
  · have hne : compare left right ≠ .eq := fun hc => h (Int.compare_eq_eq.mp hc)
    cases hc : compare left right <;> simp_all <;> rfl

@[simp] theorem equal_string (left right : String) :
    equal (α := String) left right = .ok (decide (left = right)) := by
  have hcompare : equal (α := String) left right = .ok (compare left right == .eq) := rfl
  rw [hcompare]
  by_cases h : left = right <;> simp [h]

@[simp] theorem lessEq_timestamp (left right : Timestamp) :
    lessEq (α := Timestamp) left right = .ok (decide (left.microseconds ≤ right.microseconds)) := by
  have := lessEq_int left.microseconds right.microseconds
  simp only [lessEq] at this ⊢
  exact this

end Builtin
end DamlLF
