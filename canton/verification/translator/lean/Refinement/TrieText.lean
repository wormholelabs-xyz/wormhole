import Refinement.Stdlib

/-! Semantics of the generated `DA.Text` functions on the replay trie path: length, drop, take, prefix test. -/

namespace Refinement

open LF_daml_stdlib_3_7_3_dcdd7130 LF_daml_prim_0_0_0_c83d3218

@[simp] theorem pure_eq_ok {α : Type} (value : α) : (pure value : DamlLF.M α) = .ok value := rfl

theorem defaultFuel_eq : DamlLF.defaultFuel = 999999 + 1 := rfl

/-! ### Fuel-bounded list functions -/

/-- One call of the generated `DA.Internal.Prelude.drop` at `fuel`. -/
def listDropCall (fuel : Nat) (α : Type) [DamlLF.DamlType α] (count : Int) (elements : List α) : DamlLF.M (List α) :=
  DamlLF.bindM (DA.Internal.Prelude.drop fuel) fun withType =>
    DamlLF.bindM (withType α) fun withCount => DamlLF.bindM (withCount count) fun withList => withList elements

theorem listDrop_succ (fuel : Nat) :
    DA.Internal.Prelude.drop (fuel + 1)
      = .ok (fun α _ => .ok fun count => .ok fun elements => listDropCall (fuel + 1) α count elements) := rfl

theorem listDropCall_eq (α : Type) [DamlLF.DamlType α] :
    ∀ (elements : List α) (fuel : Nat) (count : Int), elements.length ≤ fuel → 0 ≤ count →
      count ≤ DamlLF.int64MaxValue → listDropCall (fuel + 1) α count elements = .ok (elements.drop count.toNat)
  | [], fuel, count, _, _, _ => by
      by_cases hzero : count ≤ 0 <;> simp [listDropCall, DA.Internal.Prelude.drop, hzero]
  | element :: rest, fuel + 1, count, hlength, hnonneg, hbound => by
      by_cases hzero : count ≤ 0
      · have hcount : count = 0 := by omega
        subst hcount; simp [listDropCall, DA.Internal.Prelude.drop]
      · have hpred : DamlLF.Builtin.subInt64 count 1 = .ok (count - 1) :=
          subInt64_ok count 1 (by simp [DamlLF.int64MinValue]; omega)
            (by simp [DamlLF.int64MaxValue] at hbound ⊢; omega)
        have hrest := listDropCall_eq α rest fuel (count - 1) (by simp at hlength; omega) (by omega) (by omega)
        rw [listDropCall, DA.Internal.Prelude.drop]
        simp only [DamlLF.bindM_ok, DamlLF.pureM_eq, DamlLF.Builtin.lessEq_int, hzero, decide_false, hpred]
        simp only [listDrop_succ, DamlLF.bindM_ok, hrest]
        have hsucc : count.toNat = (count - 1).toNat + 1 := by omega
        rw [hsucc]; rfl

/-- One call of the generated `DA.Internal.Prelude.take` at `fuel`. -/
def listTakeCall (fuel : Nat) (α : Type) [DamlLF.DamlType α] (count : Int) (elements : List α) : DamlLF.M (List α) :=
  DamlLF.bindM (DA.Internal.Prelude.take fuel) fun withType =>
    DamlLF.bindM (withType α) fun withCount => DamlLF.bindM (withCount count) fun withList => withList elements

theorem listTake_succ (fuel : Nat) :
    DA.Internal.Prelude.take (fuel + 1)
      = .ok (fun α _ => .ok fun count => .ok fun elements => listTakeCall (fuel + 1) α count elements) := rfl

theorem listTakeCall_eq (α : Type) [DamlLF.DamlType α] :
    ∀ (elements : List α) (fuel : Nat) (count : Int), elements.length ≤ fuel → 0 ≤ count →
      count ≤ DamlLF.int64MaxValue → listTakeCall (fuel + 1) α count elements = .ok (elements.take count.toNat)
  | [], fuel, count, _, _, _ => by
      by_cases hzero : count ≤ 0 <;> simp [listTakeCall, DA.Internal.Prelude.take, hzero]
  | element :: rest, fuel + 1, count, hlength, hnonneg, hbound => by
      by_cases hzero : count ≤ 0
      · have hcount : count = 0 := by omega
        subst hcount; simp [listTakeCall, DA.Internal.Prelude.take]
      · have hpred : DamlLF.Builtin.subInt64 count 1 = .ok (count - 1) :=
          subInt64_ok count 1 (by simp [DamlLF.int64MinValue]; omega)
            (by simp [DamlLF.int64MaxValue] at hbound ⊢; omega)
        have hrest := listTakeCall_eq α rest fuel (count - 1) (by simp at hlength; omega) (by omega) (by omega)
        rw [listTakeCall, DA.Internal.Prelude.take]
        simp only [DamlLF.bindM_ok, DamlLF.pureM_eq, DamlLF.Builtin.lessEq_int, hzero, decide_false, hpred]
        simp only [listTake_succ, DamlLF.bindM_ok, hrest]
        have hsucc : count.toNat = (count - 1).toNat + 1 := by omega
        rw [hsucc]; rfl

/-- One call of the generated `DA.List.isPrefixOf` at `fuel`. -/
def listIsPrefixOfCall (fuel : Nat) (α : Type) [DamlLF.DamlType α] (equality : GHC.Classes.Eq α)
    (candidatePrefix elements : List α) : DamlLF.M Bool :=
  DamlLF.bindM (DA.List.isPrefixOf fuel) fun withType =>
    DamlLF.bindM (withType α) fun withEquality => DamlLF.bindM (withEquality equality) fun withPrefix =>
      DamlLF.bindM (withPrefix candidatePrefix) fun withElements => withElements elements

theorem listIsPrefixOf_succ (fuel : Nat) :
    DA.List.isPrefixOf (fuel + 1) = .ok (fun α _ => .ok fun equality => .ok fun candidatePrefix =>
      .ok fun elements => listIsPrefixOfCall (fuel + 1) α equality candidatePrefix elements) := rfl

/-- `equality` is a lawful `Eq` dictionary: its `==` decides `=`. -/
def EqualityDecidesEq {α : Type} [DecidableEq α] (equality : GHC.Classes.Eq α) : Prop :=
  (DamlLF.LFStruct.S4.«m_$u003d$u003d» equality) () = .ok (fun left => .ok fun right => .ok (decide (left = right)))

theorem listIsPrefixOfCall_eq (α : Type) [DamlLF.DamlType α] [DecidableEq α] (equality : GHC.Classes.Eq α)
    (hequality : EqualityDecidesEq equality) :
    ∀ (candidatePrefix elements : List α) (fuel : Nat), candidatePrefix.length ≤ fuel →
      listIsPrefixOfCall (fuel + 1) α equality candidatePrefix elements = .ok (decide (candidatePrefix <+: elements))
  | [], elements, fuel, _ => by simp [listIsPrefixOfCall, DA.List.isPrefixOf]
  | first :: rest, [], fuel, _ => by simp [listIsPrefixOfCall, DA.List.isPrefixOf]
  | _ :: _, _ :: _, 0, hlength => by simp at hlength
  | first :: rest, element :: elementsRest, fuel + 1, hlength => by
      have hrest := listIsPrefixOfCall_eq α equality hequality rest elementsRest fuel (by simp at hlength; omega)
      have hmethod : (DamlLF.LFStruct.S4.«m_$u003d$u003d» equality) ()
          = .ok (fun left => .ok fun right => .ok (decide (left = right))) := hequality
      rw [listIsPrefixOfCall, DA.List.isPrefixOf]
      simp only [DamlLF.bindM_ok, DamlLF.pureM_eq, hmethod]
      by_cases hsame : first = element
      · subst hsame; simp only [decide_true, listIsPrefixOf_succ, DamlLF.bindM_ok, hrest, List.cons_prefix_cons, true_and]
      · simp [hsame]

/-! ### Text functions -/

/-- `T.explode`: one single-character `Text` per character. -/
def explodedText (text : String) : List String := text.toList.map String.singleton

/-- The generated `DA.Internal.Prelude.length` body. -/
def countLength {α : Type} (elements : List α) : DamlLF.M Int :=
  DamlLF.Builtin.foldl (fun (accumulated : Int) => DamlLF.pureM (fun (_ : α) => DamlLF.Builtin.addInt64 accumulated 1))
    0 elements

/-- The `Eq Text` dictionary at the default fuel. -/
def textEquality : GHC.Classes.Eq String :=
  DamlLF.LFStruct.S4.mk (fun _ => GHC.Classes.«$$c$u002f$u003d17» 999999)
    (fun _ => DamlLF.pureM (fun left => DamlLF.pureM (fun right => DamlLF.Builtin.equal (α := String) left right)))

theorem eqText_defaultFuel : GHC.Classes.«$$fEqText» DamlLF.defaultFuel = .ok textEquality := rfl

theorem textEquality_decides : EqualityDecidesEq textEquality := by simp [EqualityDecidesEq, textEquality]

theorem textExplode_eq (text : String) : DA.Text.explode text = .ok (explodedText text) := rfl

theorem textLength_closed : DA.Text.length = .ok (fun text => countLength (explodedText text)) := rfl

theorem textDrop_closed (count : Int) :
    DA.Text.drop count = .ok (fun text => DamlLF.bindM (listDropCall DamlLF.defaultFuel String count (explodedText text))
      (fun parts => .ok (String.join parts))) := by
  simp [DA.Text.drop, DA.Text.«$$$$sc_drop_1», GHC.Base.«$u002e», defaultFuel_eq, listDrop_succ, DA.Text.explode,
    DA.Text.implode, DamlLF.Builtin.implodeText, DamlLF.Builtin.explodeText, explodedText]

theorem textTake_closed (count : Int) :
    DA.Text.take count = .ok (fun text => DamlLF.bindM (listTakeCall DamlLF.defaultFuel String count (explodedText text))
      (fun parts => .ok (String.join parts))) := by
  simp [DA.Text.take, DA.Text.«$$$$sc_take_1», GHC.Base.«$u002e», defaultFuel_eq, listTake_succ, DA.Text.explode,
    DA.Text.implode, DamlLF.Builtin.implodeText, DamlLF.Builtin.explodeText, explodedText]

theorem textIsPrefixOf_closed (candidatePrefix : String) :
    DA.Text.isPrefixOf candidatePrefix = .ok (fun text =>
      listIsPrefixOfCall DamlLF.defaultFuel String textEquality (explodedText candidatePrefix) (explodedText text)) := by
  simp [DA.Text.isPrefixOf, DA.Text.«$$$$sc_isPrefixOf_1», defaultFuel_eq, listIsPrefixOf_succ,
    textExplode_eq]
  rfl

theorem countLength_eq {α : Type} (elements : List α) (hbound : elements.length ≤ DamlLF.int64MaxValue) :
    countLength elements = .ok elements.length := by
  have hcount := foldl_count elements 0 (Int.le_refl 0) (by simpa using hbound)
  simpa [countLength] using hcount

theorem flatMap_singletons (characters : List Char) :
    List.flatMap String.toList (characters.map String.singleton) = characters := by
  induction characters <;> simp_all [String.toList_singleton]

theorem join_singletons (characters : List Char) :
    String.join (characters.map String.singleton) = String.ofList characters := by
  apply String.ext; simp [String.toList_join, flatMap_singletons]

theorem textLength_eq (text : String) (hbound : text.length ≤ DamlLF.int64MaxValue) :
    countLength (explodedText text) = .ok text.length := by
  rw [countLength_eq _ (by simpa [explodedText, String.length_toList] using hbound)]
  simp [explodedText, String.length_toList]

theorem textDrop_eq (count : Int) (text : String) (hnonneg : 0 ≤ count) (hbound : count ≤ DamlLF.int64MaxValue)
    (hlength : text.length ≤ 999999) :
    DamlLF.bindM (listDropCall DamlLF.defaultFuel String count (explodedText text)) (fun parts => .ok (String.join parts))
      = .ok (String.ofList (text.toList.drop count.toNat)) := by
  rw [defaultFuel_eq, listDropCall_eq String _ 999999 count (by simpa [explodedText, String.length_toList] using hlength) hnonneg hbound]
  simp [explodedText, ← List.map_drop, join_singletons]

theorem textTake_eq (count : Int) (text : String) (hnonneg : 0 ≤ count) (hbound : count ≤ DamlLF.int64MaxValue)
    (hlength : text.length ≤ 999999) :
    DamlLF.bindM (listTakeCall DamlLF.defaultFuel String count (explodedText text)) (fun parts => .ok (String.join parts))
      = .ok (String.ofList (text.toList.take count.toNat)) := by
  rw [defaultFuel_eq, listTakeCall_eq String _ 999999 count (by simpa [explodedText, String.length_toList] using hlength) hnonneg hbound]
  simp [explodedText, ← List.map_take, join_singletons]

theorem textIsPrefixOf_eq (candidatePrefix text : String) (hlength : candidatePrefix.length ≤ 999999) :
    listIsPrefixOfCall DamlLF.defaultFuel String textEquality (explodedText candidatePrefix) (explodedText text)
      = .ok (decide (explodedText candidatePrefix <+: explodedText text)) := by
  rw [defaultFuel_eq]
  exact listIsPrefixOfCall_eq String textEquality textEquality_decides _ _ 999999 (by simpa [explodedText, String.length_toList] using hlength)

end Refinement
