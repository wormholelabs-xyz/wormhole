import Refinement.VerifyVaa
import Refinement.SortedMap
import VaaGovernance.State

/-! Semantics of the generated text, hex, list and map functions on the governance path. -/

namespace Refinement

open LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core
open LF_daml_stdlib_3_7_3_dcdd7130 LF_daml_prim_0_0_0_c83d3218 LF_daml_prim_DA_Types_1_0_0_5aee9b21

theorem foldl_all {α : Type} (step : Bool → DamlLF.M (α → DamlLF.M Bool)) (predicate : α → Bool)
    (hstep : ∀ soFar element, DamlLF.bindM (step soFar) (fun withElement => withElement element)
      = .ok (soFar && predicate element)) :
    ∀ (elements : List α) (accumulated : Bool),
      DamlLF.Builtin.foldl step accumulated elements = .ok (accumulated && elements.all predicate)
  | [], accumulated => by simp [DamlLF.Builtin.foldl]
  | element :: rest, accumulated => by
    have hhead := hstep accumulated element
    simp only [DamlLF.bindM] at hhead
    rw [DamlLF.Builtin.foldl]
    simp only [bind, Except.bind]
    cases hfirst : step accumulated with
    | error failure => simp [hfirst] at hhead
    | ok withElement =>
      simp only [hfirst] at hhead
      simp only [hhead, foldl_all step predicate hstep rest, List.all_cons, Bool.and_assoc]

/-- Daml `isLowercaseHexDigit` in `Wormhole.Core.Bytes`, on a code point. -/
def isLowercaseHexCodePointForGovernance (codePoint : Int) : Bool :=
  (decide (codePoint ≥ 48) && decide (codePoint ≤ 57)) || (decide (codePoint ≥ 97) && decide (codePoint ≤ 102))

theorem isLowercaseHexCodePoint_char (character : Char) :
    isLowercaseHexCodePointForGovernance (character.toNat : Int) = VaaGovernance.isLowercaseHexDigit character := by
  simp only [isLowercaseHexCodePointForGovernance, VaaGovernance.isLowercaseHexDigit, Char.le_def]
  have h0 : ('0' : Char).val.toNat = 48 := rfl
  have h9 : ('9' : Char).val.toNat = 57 := rfl
  have ha : ('a' : Char).val.toNat = 97 := rfl
  have hf : ('f' : Char).val.toNat = 102 := rfl
  simp only [UInt32.le_iff_toNat_le, Char.toNat, h0, h9, ha, hf]
  have hdecide : ∀ (left right : Prop) [Decidable left] [Decidable right], (left ↔ right) → decide left = decide right :=
    fun _ _ _ _ hiff => decide_eq_decide.mpr hiff
  rw [hdecide ((character.val.toNat : Int) ≥ 48) (48 ≤ character.val.toNat) (by omega),
    hdecide ((character.val.toNat : Int) ≤ 57) (character.val.toNat ≤ 57) (by omega),
    hdecide ((character.val.toNat : Int) ≥ 97) (97 ≤ character.val.toNat) (by omega),
    hdecide ((character.val.toNat : Int) ≤ 102) (character.val.toNat ≤ 102) (by omega)]

theorem lowercaseHexCodePoints_eq :
    Bytes.«$$$$sc_checkIsLowercaseHex_3» = .ok ⟨48, 57, 97, 102⟩ := by
  rfl

theorem checkIsLowercaseHexForGovernance_eq (hexText : String) :
    Bytes.checkIsLowercaseHex hexText = .ok (hexText.toList.all VaaGovernance.isLowercaseHexDigit) := by
  simp only [Bytes.checkIsLowercaseHex, lowercaseHexCodePoints_eq, DamlLF.bindM_ok, DamlLF.pureM_eq,
    DA.Internal.Prelude.all, DA.Internal.Prelude.foldl, DA.Text.toCodePoints, DamlLF.Builtin.textToCodePoints,
    exceptPure_eq]
  rw [foldl_all _ isLowercaseHexCodePointForGovernance]
  · simp [List.all_map, Function.comp_def, isLowercaseHexCodePoint_char]
  · intro soFar codePoint
    cases soFar <;> simp only [isLowercaseHexCodePointForGovernance, DamlLF.Builtin.greaterEq_int, DamlLF.Builtin.lessEq_int,
      DamlLF.bindM_ok, Bool.false_and, Bool.true_and]
    by_cases hlow : 48 ≤ codePoint <;> by_cases hdigit : codePoint ≤ 57 <;> by_cases hletter : 97 ≤ codePoint <;>
      simp [hlow, hdigit, hletter]

theorem textLengthForGovernance_eq (text : String) (hlength : text.length ≤ DamlLF.int64MaxValue) :
    DamlLF.bindM DA.Text.length (fun lengthOf => lengthOf text) = .ok (text.length : Int) := by
  have hcount := length_eq (text.toList.map String.singleton) (by simpa [String.length_toList] using hlength)
  simp only [List.length_map, String.length_toList] at hcount
  simp only [DA.Text.length, GHC.Base.«$u002e», DA.Text.explode, DamlLF.Builtin.explodeText, DamlLF.pureM_eq,
    DamlLF.bindM_ok, exceptPure_eq]
  cases hlengthOf : DA.Internal.Prelude.length String with
  | error failure => simp [hlengthOf] at hcount
  | ok lengthOf => simpa [hlengthOf] using hcount

theorem notEqualInt_eq (fuel : Nat) :
    GHC.Classes.«$$c$u002f$u003d19» (fuel + 2) = .ok (fun left => .ok (fun right => .ok (decide (left ≠ right)))) := by
  rw [GHC.Classes.«$$c$u002f$u003d19», GHC.Classes.«$$fEqInt»]
  simp only [GHC.Classes.«$$dm$u002f$u003d», DamlLF.pureM_eq, DamlLF.bindM_ok, DamlLF.Builtin.equal_int,
    GHC.Classes.not]
  congr 1; funext left; congr 1; funext right
  by_cases h : left = right <;> simp [h]

theorem guardianAddressHexCheck_eq (address : Bytes.GuardianAddress)
    (hlength : address.1.length ≤ DamlLF.int64MaxValue) :
    DamlLF.bindM GuardianSet.«$$$$sc_checkGuardianAddressesAreWellFormed_7» (fun check => check address)
      = .ok (handGuardianAddress address).checkHexValueIsWellFormed := by
  obtain ⟨hexText⟩ := address
  simp [GuardianSet.«$$$$sc_checkGuardianAddressesAreWellFormed_7», Bytes.checkHexValueIsWellFormed,
    Bytes.«$$fHexEncodedValueGuardianAddress», Bytes.«$$fEqGuardianAddress», GHC.Classes.«$$fEqEither»,
    GHC.Classes.«$$fEqText», Bytes.«$$chexTextOf7», Bytes.«$$cparseHexText5», DamlLF.defaultFuel,
    GHC.Base.«$u002e», DA.Internal.Prelude.«$$cfmap1», Bytes.«$$WGuardianAddress», Bytes.parseExactByteWidthHex,
    Bytes.parseLowercaseHexBytes, Bytes.parseLowercaseHexNibbles, checkIsLowercaseHexForGovernance_eq, GHC.Classes.not,
    DA.Internal.Prelude.«$$c$u003e$u003e$u003d1»]
  have hlengthBound : (hexText.length : Int) ≤ DamlLF.int64MaxValue := hlength
  simp only [textLengthForGovernance_eq hexText hlengthBound, DamlLF.defaultFuel, notEqualInt_eq, GHC.Num.«$u0025», DamlLF.Builtin.modInt64, DamlLF.Builtin.mulInt64,
    DamlLF.Builtin.checkInt64, GHC.Classes.«$$c$u003d$u003d1», Bytes.«$$c$u003d$u003d8», handGuardianAddress,
    VaaGovernance.GuardianAddress.checkHexValueIsWellFormed, VaaGovernance.checkIsExactByteWidthLowercaseHex,
    String.all_bool_eq]
  cases hall : hexText.toList.all VaaGovernance.isLowercaseHexDigit <;>
    by_cases hforty : (hexText.length : Int) = 40 <;>
    by_cases heven : (hexText.length : Int).tmod 2 = 0 <;>
    simp [hall, heven, hforty, Bytes.«$$c$u003d$u003d8», Bytes.«$$$$sc_parseExactByteWidthHex_1»,
      Bytes.«$$$$sc_parseExactByteWidthHex_2», Bytes.«$$$$sc_parseLowercaseHexBytes_1», hforty, GHC.Classes.not, DamlLF.Builtin.appendText, DamlLF.Builtin.int64ToText, exceptPure_eq,
      textLengthForGovernance_eq hexText hlengthBound, GHC.Classes.«$$$$sc_$$c$u003d$u003d2_1», DamlLF.int64MinValue,
      DamlLF.int64MaxValue]
  all_goals omega

theorem eftInt_eq : ∀ (count fuel : Nat) (start : Int), count < fuel + 1 → 0 ≤ start →
    start + count ≤ DamlLF.int64MaxValue →
    DamlLF.bindM (GHC.Enum.eftInt (fuel + 1)) (fun fromStart => DamlLF.bindM (fromStart start)
      (fun toEnd => toEnd (start + count - 1))) = .ok ((List.range count).map (fun (offset : Nat) => start + (offset : Int)))
  | 0, fuel, start, _, _, _ => by
    rw [GHC.Enum.eftInt]
    have hbefore : start - 1 < start := by omega
    simp [hbefore]
  | count + 1, fuel, start, hfuel, hstart, hbound => by
    rw [GHC.Enum.eftInt]
    have hnotAfter : ¬ start + ((count + 1 : Nat) : Int) - 1 < start := by omega
    by_cases hlast : count = 0
    · subst hlast; simp
    · obtain ⟨fuel', rfl⟩ : ∃ fuel', fuel = fuel' + 1 := ⟨fuel - 1, by omega⟩
      have hnext := eftInt_eq count fuel' (start + 1) (by omega) (by omega) (by omega)
      have hadd : DamlLF.Builtin.addInt64 start 1 = .ok (start + 1) :=
        addInt64_ok start 1 (by simp [DamlLF.int64MinValue]; omega) (by omega)
      have hend : start + 1 + (count : Int) - 1 = start + ((count + 1 : Nat) : Int) - 1 := by omega
      have hnotLast : ¬ start = start + ((count + 1 : Nat) : Int) - 1 := by omega
      rw [hend] at hnext
      simp only [DamlLF.pureM_eq, DamlLF.bindM_ok, DamlLF.Builtin.greater_int, DamlLF.Builtin.equal_int, hadd,
        gt_iff_lt, hnotAfter, hnotLast, decide_false]
      simp only [DamlLF.bindM] at hnext ⊢
      rw [hnext]
      simp only [List.range_succ_eq_map, List.map_cons, List.map_map, Except.ok.injEq, List.cons.injEq]
      constructor
      · omega
      · congr 1; funext offset; simp; omega

theorem zip_eq {α β : Type} [DamlLF.DamlType α] [DamlLF.DamlType β] :
    ∀ (fuel : Nat) (lefts : List α) (rights : List β), lefts.length < fuel →
      DamlLF.bindM (DamlLF.bindM (DA.Internal.Prelude.zip fuel)
          (fun withLeft => DamlLF.bindM (withLeft α) (fun withRight => withRight β)))
        (fun zipLists => DamlLF.bindM (zipLists lefts) (fun withRights => withRights rights))
        = .ok (List.zipWith DA.Types.Tuple2.mk lefts rights)
  | fuel + 1, [], rights, _ => by
    rw [DA.Internal.Prelude.zip]; cases rights <;> simp
  | fuel + 1, left :: lefts, [], _ => by
    rw [DA.Internal.Prelude.zip]; simp
  | fuel + 1, left :: lefts, right :: rights, hfuel => by
    have hrest := zip_eq fuel lefts rights (by simp at hfuel; omega)
    rw [DA.Internal.Prelude.zip]
    simp only [DamlLF.pureM_eq, DamlLF.bindM_ok]
    simp only [DamlLF.bindM] at hrest ⊢
    rw [hrest]; rfl

theorem forA_positionedAddresses_eq (check : DA.Types.Tuple2 Int Bytes.GuardianAddress → DamlLF.M (Either String Unit))
    (positionedAddresses : List (DA.Types.Tuple2 Int Bytes.GuardianAddress)) :
    DamlLF.bindM GuardianSet.«$$$$sc_checkGuardianAddressesAreWellFormed_4»
        (fun run => DamlLF.bindM (run positionedAddresses) (fun withCheck => withCheck check))
      = forEachEither check positionedAddresses := by
  simp [GuardianSet.«$$$$sc_checkGuardianAddressesAreWellFormed_4», DamlLF.defaultFuel, DA.Foldable.forA_,
    DA.Foldable.mapA_, DA.Internal.Prelude.flip, DA.Foldable.«$$fFoldable$u005b$u005d»,
    DA.Internal.Prelude.«$$fApplicativeEither», GHC.Base.foldr, GHC.Base.«$u002e», thenEither_eq, DA.Types.«$$WRight»]
  exact foldr_forEachEither check positionedAddresses

theorem zeroGuardianAddress_eq :
    GuardianSet.zeroGuardianAddress = .ok (.GuardianAddress "0000000000000000000000000000000000000000") := by
  rfl

theorem notEqualGuardianAddress_eq (fuel : Nat) :
    Bytes.«$$c$u002f$u003d8» (fuel + 2)
      = .ok (fun left => .ok (fun right => .ok (decide (handGuardianAddress left ≠ handGuardianAddress right)))) := by
  rw [Bytes.«$$c$u002f$u003d8», Bytes.«$$fEqGuardianAddress»]
  simp only [GHC.Classes.«$$dm$u002f$u003d», DamlLF.pureM_eq, DamlLF.bindM_ok, Bytes.«$$c$u003d$u003d8», GHC.Classes.not]
  congr 1; funext left; congr 1; funext right
  obtain ⟨leftText⟩ := left; obtain ⟨rightText⟩ := right
  by_cases h : leftText = rightText <;> simp [h, handGuardianAddress]

/-- Daml `Ord GuardianAddress`: the hex text order. -/
def guardianAddressOrder (left right : Bytes.GuardianAddress) : Ordering := compare left.1 right.1

theorem guardianAddressOrder_lawful : LawfulKeyOrder guardianAddressOrder where
  computes := by
    intro left right; obtain ⟨leftText⟩ := left; obtain ⟨rightText⟩ := right; rfl
  eq_iff := by
    intro left right; obtain ⟨leftText⟩ := left; obtain ⟨rightText⟩ := right
    simp [guardianAddressOrder, Std.LawfulEqCmp.compare_eq_iff_eq]
  gt_iff := by
    intro left right; exact Std.OrientedCmp.gt_iff_lt (cmp := (compare : String → String → Ordering))
  lt_trans := by
    intro first second third; exact Std.TransCmp.lt_trans (cmp := (compare : String → String → Ordering))

theorem handGuardianAddress_injective {left right : Bytes.GuardianAddress}
    (hequal : handGuardianAddress left = handGuardianAddress right) : left = right := by
  obtain ⟨leftText⟩ := left; obtain ⟨rightText⟩ := right
  simp [handGuardianAddress] at hequal; rw [hequal]

theorem guardianAddressSetSize_eq (addresses : List Bytes.GuardianAddress) :
    DamlLF.bindM (DA.Set.size Bytes.GuardianAddress) (fun sizeOf =>
        DamlLF.bindM (DamlLF.bindM GuardianSet.«$$$$sc_checkGuardianAddressesAreWellFormed_10»
          (fun setOf => setOf addresses)) (fun addressSet => sizeOf addressSet))
      = .ok (VaaGovernance.distinctElementCount (addresses.map handGuardianAddress) : Int) := by
  simp only [GuardianSet.«$$$$sc_checkGuardianAddressesAreWellFormed_10», DA.Set.fromList, mapFromList_eq]
  simp only [DamlLF.defaultFuel, DamlLF.pureM_eq, DamlLF.bindM_ok, DA.Internal.Prelude.«$$c$u003e$u003e$u003d4»,
    DA.Internal.Prelude.concatMap, DA.Internal.Prelude.«$$cpure», DA.Set.size, DA.Map.size, GHC.Base.foldr,
    DA.Internal.Prelude.«$u002b$u002b», DamlLF.Builtin.foldr, exceptPure_eq, bind, Except.bind, pure, Except.pure]
  obtain ⟨ordDictionary, hdictionary⟩ : ∃ dictionary, Bytes.«$$fOrdGuardianAddress» 1000000 = .ok dictionary :=
    ⟨_, rfl⟩
  simp only [hdictionary, DamlLF.bindM_ok]
  rw [foldr_mapPure (fun address => (⟨address, ()⟩ : DA.Types.Tuple2 Bytes.GuardianAddress Unit))]
  obtain ⟨result, hfold, hascending, hmembers, _⟩ :=
    mapFromListEntries_spec guardianAddressOrder_lawful
      (addresses.map (fun address => (⟨address, ()⟩ : DA.Types.Tuple2 Bytes.GuardianAddress Unit))) ⟨[]⟩
      (by simp [KeysAscending])
  simp only [hdictionary, DamlLF.bindM_ok, mapFromListEntries, hfold, DamlLF.Builtin.genMapSize, exceptPure_eq,
    Except.ok.injEq, Int.natCast_inj]
  have hlength : result.entries.length = ((result.entries.map Prod.fst).map handGuardianAddress).length := by simp
  have hnodup := keysAscending_nodup guardianAddressOrder_lawful result.entries hascending
  rw [hlength]
  generalize result.entries.map Prod.fst = keys at hmembers hnodup
  apply length_eq_distinctElementCount
  · exact List.Pairwise.map handGuardianAddress
      (fun _ _ hne hequal => hne (handGuardianAddress_injective hequal)) hnodup
  · intro candidate
    simp only [List.mem_map]
    constructor
    · rintro ⟨address, hin, rfl⟩
      have := (hmembers address).mp hin
      simp at this
      exact ⟨address, this, rfl⟩
    · rintro ⟨address, hin, rfl⟩
      exact ⟨address, (hmembers address).mpr (by simp [hin]), rfl⟩

theorem positionedAddressCheck_agrees (positionedAddress : DA.Types.Tuple2 Int Bytes.GuardianAddress)
    (hlength : (positionedAddress._2.1.length : Int) ≤ DamlLF.int64MaxValue) :
    ∃ result, GuardianSet.«$$$$sc_checkGuardianAddressesAreWellFormed_9» positionedAddress = .ok result ∧
      ResultsAgree result (VaaGovernance.checkGuardianAddressIsUsable (handGuardianAddress positionedAddress._2)) := by
  obtain ⟨position, address⟩ := positionedAddress
  have hhex := guardianAddressHexCheck_eq address hlength
  simp only [GuardianSet.«$$$$sc_checkGuardianAddressesAreWellFormed_9», DamlLF.bindM_ok, DamlLF.pureM_eq,
    DA.Internal.Prelude.«$$c$u003e$u003e$u003d1», GuardianSet.«$$$$sc_checkGuardianAddressesAreWellFormed_6»,
    assertMsgEither_eq, GuardianSet.«$$$$sc_checkGuardianAddressesAreWellFormed_5»,
    GuardianSet.«$$$$sc_checkGuardianAddressesAreWellFormed_8», DamlLF.Builtin.int64ToText,
    DamlLF.Builtin.appendText, exceptPure_eq, DamlLF.defaultFuel, notEqualGuardianAddress_eq, zeroGuardianAddress_eq]
  simp only [DamlLF.bindM] at hhex ⊢
  rw [hhex]
  simp only [VaaGovernance.checkGuardianAddressIsUsable, VaaGovernance.assertMsg, VaaGovernance.zeroGuardianAddress]
  have hzero : handGuardianAddress (Bytes.GuardianAddress.GuardianAddress "0000000000000000000000000000000000000000")
      = ⟨"0000000000000000000000000000000000000000"⟩ := rfl
  rw [hzero]
  cases (handGuardianAddress address).checkHexValueIsWellFormed <;>
    by_cases hzeroAddress : handGuardianAddress address = ⟨"0000000000000000000000000000000000000000"⟩ <;>
    simp [assertEither, ResultsAgree, hzeroAddress, bind, Except.bind]

theorem positionsFromZero_eq (count : Nat) (hcount : 1 ≤ count) (hbound : (count : Int) ≤ DamlLF.int64MaxValue)
    (hfuel : count < DamlLF.defaultFuel) :
    DamlLF.bindM GuardianSet.«$$$$sc_checkGuardianAddressesAreWellFormed_3»
        (fun fromZero => DamlLF.bindM (DamlLF.Builtin.subInt64 (count : Int) 1) (fun lastPosition => fromZero lastPosition))
      = .ok ((List.range count).map (fun (offset : Nat) => (offset : Int))) := by
  have hsub := subInt64_ok (count : Int) 1 (by simp [DamlLF.int64MinValue]; omega) (by omega)
  have heft := eftInt_eq count (DamlLF.defaultFuel - 1) 0 (by omega) (Int.le_refl 0) (by simpa using hbound)
  have hfuelEq : DamlLF.defaultFuel - 1 + 1 = DamlLF.defaultFuel := by simp [DamlLF.defaultFuel]
  rw [hfuelEq] at heft
  simp only [Int.zero_add] at heft
  simp only [GuardianSet.«$$$$sc_checkGuardianAddressesAreWellFormed_3», GHC.Enum.«$$cenumFromTo», hsub,
    DamlLF.bindM_ok, DamlLF.pureM_eq]
  exact heft

theorem zipPositions_abstract {α β : Type} (abstraction : α → β) :
    ∀ (offsets : List Nat) (elements : List α),
      (List.zipWith DA.Types.Tuple2.mk (offsets.map (fun (offset : Nat) => (offset : Int))) elements).map
          (fun positioned => (positioned._1.toNat, abstraction positioned._2))
        = offsets.zip (elements.map abstraction)
  | [], _ => rfl
  | _ :: _, [] => rfl
  | offset :: offsets, element :: elements => by
    simp [zipPositions_abstract abstraction offsets elements]

theorem mem_zipWith_second {α β : Type} :
    ∀ (lefts : List α) (rights : List β) (positioned : DA.Types.Tuple2 α β),
      positioned ∈ List.zipWith DA.Types.Tuple2.mk lefts rights → positioned._2 ∈ rights
  | [], _, _, hin => by simp at hin
  | _ :: _, [], _, hin => by simp at hin
  | left :: lefts, right :: rights, positioned, hin => by
    simp only [List.zipWith_cons_cons, List.mem_cons] at hin
    rcases hin with heq | hin
    · subst heq; simp
    · exact List.mem_cons_of_mem _ (mem_zipWith_second lefts rights positioned hin)

theorem checkGuardianAddressesAreWellFormed_agrees (addresses : List Bytes.GuardianAddress)
    (hlengths : ∀ address ∈ addresses, (address.1.length : Int) ≤ DamlLF.int64MaxValue)
    (hcount : (addresses.length : Int) ≤ DamlLF.int64MaxValue) :
    ∃ result, GuardianSet.checkGuardianAddressesAreWellFormed addresses = .ok result ∧
      ResultsAgree result (VaaGovernance.checkGuardianAddressesAreWellFormed (addresses.map handGuardianAddress)) := by
  simp only [GuardianSet.checkGuardianAddressesAreWellFormed, length_eq addresses hcount, DamlLF.bindM_ok,
    DamlLF.pureM_eq, DA.Internal.Prelude.«$$c$u003e$u003e$u003d1», GuardianSet.«$$$$sc_checkGuardianAddressesAreWellFormed_1»,
    GuardianSet.«$$$$sc_checkGuardianAddressesAreWellFormed_2», GuardianSet.«$$$$sc_checkGuardianAddressesAreWellFormed_11»,
    assertMsgEitherWithMessage_eq, DamlLF.Builtin.greaterEq_int, DamlLF.Builtin.lessEq_int, guardianAddressSetSize_eq,
    DamlLF.Builtin.equal_int, GuardianSet.maxGuardiansPerSet]
  simp only [VaaGovernance.checkGuardianAddressesAreWellFormed, VaaGovernance.assertMsg, List.length_map,
    VaaGovernance.maxGuardiansPerSet]
  by_cases hnonEmpty : (addresses.length : Int) ≥ 1
  case neg => simp [hnonEmpty, assertEither, ResultsAgree, bind, Except.bind]
  by_cases hbounded : (addresses.length : Int) ≤ 255
  case neg => simp [hnonEmpty, hbounded, assertEither, ResultsAgree, bind, Except.bind]
  have hpositions := positionsFromZero_eq addresses.length (by omega) hcount (by simp [DamlLF.defaultFuel]; omega)
  have hzip := zip_eq DamlLF.defaultFuel ((List.range addresses.length).map (fun (offset : Nat) => (offset : Int)))
    addresses (by simp [DamlLF.defaultFuel]; omega)
  simp only [hnonEmpty, hbounded, decide_true, assertEither, ite_true]
  simp only [hpositions, DamlLF.bindM_ok, hzip, forA_positionedAddresses_eq]
  obtain ⟨checksResult, hchecks, hchecksAgree⟩ :=
    forEachEither_agrees GuardianSet.«$$$$sc_checkGuardianAddressesAreWellFormed_9»
      (fun (positionedAddress : Nat × VaaGovernance.GuardianAddress) =>
        VaaGovernance.checkGuardianAddressIsUsable positionedAddress.2)
      (fun positioned => (positioned._1.toNat, handGuardianAddress positioned._2))
      (List.zipWith DA.Types.Tuple2.mk ((List.range addresses.length).map (fun (offset : Nat) => (offset : Int)))
        addresses)
      (fun positioned hin => positionedAddressCheck_agrees positioned
        (hlengths _ (mem_zipWith_second _ _ positioned hin)))
  rw [zipPositions_abstract] at hchecksAgree
  rw [hchecks]
  cases checksResult with
  | Left message =>
    refine ⟨.Left message, rfl, ?_⟩
    simp only [ResultsAgree] at hchecksAgree ⊢
    cases hhand : VaaGovernance.forEachOrFail
        (fun positionedAddress => VaaGovernance.checkGuardianAddressIsUsable positionedAddress.snd)
        ((List.range addresses.length).zip (List.map handGuardianAddress addresses)) with
    | error failure => simp [bind, Except.bind]
    | ok success => simp [hhand] at hchecksAgree
  | Right success =>
    have hhand := (hchecksAgree.mp (by cases success; rfl))
    simp only [ResultsAgree, hhand]
    by_cases hdistinct : VaaGovernance.distinctElementCount (List.map handGuardianAddress addresses) = addresses.length
    · refine ⟨.Right (), ?_, ?_⟩
      · simp [hdistinct]
      · simp [hdistinct, bind, Except.bind]
    · refine ⟨.Left "guardian set: duplicate address", ?_, ?_⟩
      · have hne : ¬ ((VaaGovernance.distinctElementCount (List.map handGuardianAddress addresses) : Int)
            = addresses.length) := by omega
        simp [hne]
      · simp [hdistinct, bind, Except.bind]

theorem take_apply {α : Type} [DamlLF.DamlType α] :
    ∀ (elements : List α) (fuel : Nat) (count : Int), count.toNat < fuel + 1 → 0 ≤ count →
      count ≤ DamlLF.int64MaxValue →
      ∃ takeFrom, DamlLF.bindM (DamlLF.bindM (DA.Internal.Prelude.take (fuel + 1)) (fun withType => withType α))
          (fun withCount => withCount count) = .ok takeFrom ∧ takeFrom elements = .ok (elements.take count.toNat)
  | [], fuel, count, _, _, _ => by
    refine ⟨_, by rw [DA.Internal.Prelude.take]; rfl, ?_⟩
    by_cases hzero : count ≤ 0 <;> simp [hzero]
  | element :: rest, fuel, count, hfuel, hnonneg, hbound => by
    refine ⟨_, by rw [DA.Internal.Prelude.take]; rfl, ?_⟩
    by_cases hzero : count ≤ 0
    · simp [hzero]
    · obtain ⟨fuel', rfl⟩ : ∃ fuel', fuel = fuel' + 1 := ⟨fuel - 1, by omega⟩
      obtain ⟨takeRest, htakeRest, happlyRest⟩ :=
        take_apply rest fuel' (count - 1) (by omega) (by omega) (by omega)
      have hsub := subInt64_ok count 1 (by simp [DamlLF.int64MinValue]; omega) (by omega)
      simp only [DamlLF.Builtin.lessEq_int, hzero, decide_false, hsub, DamlLF.bindM_ok, DamlLF.pureM_eq]
      simp only [DamlLF.bindM] at htakeRest
      have hcount : count.toNat = (count - 1).toNat + 1 := by omega
      cases htake : DA.Internal.Prelude.take (fuel' + 1) with
      | error failure => simp [htake] at htakeRest
      | ok takeValue =>
        simp only [htake] at htakeRest
        simp only [DamlLF.bindM_ok]
        cases htype : takeValue α with
        | error failure => simp [htype] at htakeRest
        | ok withCount =>
          simp only [htype] at htakeRest
          simp only [DamlLF.bindM_ok, htakeRest, happlyRest, hcount, List.take_succ_cons]

theorem takeTwoCharacters_eq (text : String) :
    DamlLF.bindM Bytes.«$$$$sc_$$cparseHexText4_2» (fun takeOf => takeOf text)
      = .ok (String.join ((text.toList.take 2).map String.singleton)) := by
  simp only [Bytes.«$$$$sc_$$cparseHexText4_2», DA.Text.take, DA.Text.«$$$$sc_take_1», DA.Text.implode,
    GHC.Base.«$u002e», DA.Text.explode, DamlLF.Builtin.explodeText, DamlLF.Builtin.implodeText,
    DamlLF.pureM_eq, DamlLF.bindM_ok]
  obtain ⟨takeFrom, htake, happly⟩ := take_apply (text.toList.map String.singleton) (DamlLF.defaultFuel - 1) 2
    (by simp [DamlLF.defaultFuel]) (by omega) (by simp [DamlLF.int64MaxValue])
  have hfuel : DamlLF.defaultFuel - 1 + 1 = DamlLF.defaultFuel := rfl
  rw [hfuel] at htake
  rw [htake]
  simp [happly, pure, Except.pure, List.map_take]

theorem joinFirstTwo_eq_iff (text : String) :
    String.join ((text.toList.map String.singleton).take 2) = "04" ↔ text.startsWith "04" = true := by
  rw [String.startsWith_string_iff, ← List.map_take]
  have hjoin : ∀ characters : List Char, String.join (characters.map String.singleton) = String.ofList characters := by
    intro characters
    apply String.toList_inj.mp
    simp only [String.toList_join, String.toList_ofList]
    induction characters with
    | nil => rfl
    | cons character rest hrest => simp [hrest]
  rw [hjoin, ← String.toList_inj]
  simp only [String.toList_ofList]
  have hfour : "04".toList = ['0', '4'] := rfl
  rw [hfour]
  rcases text.toList with _ | ⟨first, _ | ⟨second, rest⟩⟩
  · simp
  · simp
  · simp only [List.take_succ_cons, List.take_zero, List.cons_prefix_cons, List.nil_prefix, and_true,
      List.cons.injEq]
    exact ⟨fun h => ⟨h.1.symm, h.2.symm⟩, fun h => ⟨h.1.symm, h.2.symm⟩⟩

theorem eqTextDictionary_eq :
    GHC.Classes.«$$fEqText» 1000000
      = .ok ⟨fun _ => GHC.Classes.«$$c$u002f$u003d17» 999999,
          fun _ => .ok (fun left => .ok (fun right => DamlLF.Builtin.equal (α := String) left right))⟩ := rfl

theorem eqGuardianPublicKeyDictionary_eq :
    Bytes.«$$fEqGuardianPublicKey» 1000000
      = .ok ⟨fun _ => Bytes.«$$c$u002f$u003d9» 999999, fun _ => .ok Bytes.«$$c$u003d$u003d9»⟩ := rfl

theorem guardianPublicKeyHexCheck_eq (publicKey : Bytes.GuardianPublicKey)
    (hlength : (publicKey.1.length : Int) ≤ DamlLF.int64MaxValue) :
    DamlLF.bindM GuardianSet.«$$$$sc_checkGuardianSetMembersAreWellFormed_5» (fun check => check publicKey)
      = .ok (handGuardianPublicKey publicKey).checkHexValueIsWellFormed := by
  obtain ⟨hexText⟩ := publicKey
  have hlengthBound : (hexText.length : Int) ≤ DamlLF.int64MaxValue := hlength
  simp [GuardianSet.«$$$$sc_checkGuardianSetMembersAreWellFormed_5», Bytes.checkHexValueIsWellFormed,
    Bytes.«$$fHexEncodedValueGuardianPublicKey», GHC.Classes.«$$fEqEither», Bytes.«$$cparseHexText4»,
    eqTextDictionary_eq, eqGuardianPublicKeyDictionary_eq, Bytes.«$$chexTextOf8»,
    Bytes.«$$$$sc_$$cparseHexText4_1», Bytes.«$$$$sc_$$cparseHexText4_4», Bytes.«$$$$sc_$$cparseHexText4_3»,
    takeTwoCharacters_eq, Bytes.parseExactByteWidthHex, Bytes.parseLowercaseHexBytes, Bytes.parseLowercaseHexNibbles,
    checkIsLowercaseHexForGovernance_eq, GHC.Classes.not, DA.Internal.Prelude.«$$c$u003e$u003e$u003d1», DamlLF.defaultFuel,
    notEqualInt_eq, GHC.Num.«$u0025», DamlLF.Builtin.modInt64, DamlLF.Builtin.mulInt64, DamlLF.Builtin.checkInt64,
    GHC.Classes.«$$c$u003d$u003d1», handGuardianPublicKey, VaaGovernance.GuardianPublicKey.checkHexValueIsWellFormed,
    VaaGovernance.checkIsExactByteWidthLowercaseHex, String.all_bool_eq]
  cases hall : hexText.toList.all VaaGovernance.isLowercaseHexDigit <;>
    by_cases hwidth : (hexText.length : Int) = 130 <;>
    by_cases heven : (hexText.length : Int).tmod 2 = 0 <;>
    by_cases hprefix : ['0', '4'] <+: hexText.toList <;>
    simp [hall, heven, hwidth, hprefix, Bytes.«$$c$u003d$u003d9», Bytes.«$$$$sc_parseExactByteWidthHex_1»,
      Bytes.«$$$$sc_parseExactByteWidthHex_2», Bytes.«$$$$sc_parseLowercaseHexBytes_1», GHC.Classes.not,
      DamlLF.Builtin.appendText, DamlLF.Builtin.int64ToText, exceptPure_eq, textLengthForGovernance_eq hexText hlengthBound,
      GHC.Classes.«$$$$sc_$$c$u003d$u003d2_1», DamlLF.int64MinValue, DamlLF.int64MaxValue, joinFirstTwo_eq_iff]
  all_goals omega

theorem memberAddresses_eq (members : List GuardianSet.GuardianSetMember) :
    DamlLF.bindM GuardianSet.«$$$$sc_checkGuardianSetMembersAreWellFormed_1» (fun addressesOf => addressesOf members)
      = .ok (members.map (·.address)) := by
  simp [GuardianSet.«$$$$sc_checkGuardianSetMembersAreWellFormed_1», GHC.Base.map, GHC.Base.foldr, foldr_mapPure]

theorem forA_positionedMembers_eq (check : DA.Types.Tuple2 Int GuardianSet.GuardianSetMember → DamlLF.M (Either String Unit))
    (positionedMembers : List (DA.Types.Tuple2 Int GuardianSet.GuardianSetMember)) :
    DamlLF.bindM GuardianSet.«$$$$sc_checkGuardianSetMembersAreWellFormed_3»
        (fun run => DamlLF.bindM (run positionedMembers) (fun withCheck => withCheck check))
      = forEachEither check positionedMembers := by
  simp [GuardianSet.«$$$$sc_checkGuardianSetMembersAreWellFormed_3», DamlLF.defaultFuel, DA.Foldable.forA_,
    DA.Foldable.mapA_, DA.Internal.Prelude.flip, DA.Foldable.«$$fFoldable$u005b$u005d»,
    DA.Internal.Prelude.«$$fApplicativeEither», GHC.Base.foldr, GHC.Base.«$u002e», thenEither_eq, DA.Types.«$$WRight»]
  exact foldr_forEachEither check positionedMembers

theorem membersPositionsFromZero_eq (count : Nat) (hcount : 1 ≤ count) (hbound : (count : Int) ≤ DamlLF.int64MaxValue)
    (hfuel : count < DamlLF.defaultFuel) :
    DamlLF.bindM GuardianSet.«$$$$sc_checkGuardianSetMembersAreWellFormed_2»
        (fun fromZero => DamlLF.bindM (DamlLF.Builtin.subInt64 (count : Int) 1) (fun lastPosition => fromZero lastPosition))
      = .ok ((List.range count).map (fun (offset : Nat) => (offset : Int))) := by
  have := positionsFromZero_eq count hcount hbound hfuel
  simpa [GuardianSet.«$$$$sc_checkGuardianAddressesAreWellFormed_3»,
    GuardianSet.«$$$$sc_checkGuardianSetMembersAreWellFormed_2»] using this

theorem positionedMemberCheck_agrees (crypto : VaaGovernance.CryptoPrimitives) (hcrypto : GeneratedCryptoAgrees crypto)
    (positionedMember : DA.Types.Tuple2 Int GuardianSet.GuardianSetMember)
    (hlength : ∀ publicKey, positionedMember._2.publicKey = some publicKey →
      (publicKey.1.length : Int) ≤ DamlLF.int64MaxValue) :
    ∃ result, GuardianSet.«$$$$sc_checkGuardianSetMembersAreWellFormed_8» positionedMember = .ok result ∧
      ResultsAgree result
        (VaaGovernance.checkMemberPublicKeyDerivesAddress crypto (handGuardianSetMember positionedMember._2)) := by
  obtain ⟨position, ⟨address, maybePublicKey⟩⟩ := positionedMember
  cases maybePublicKey with
  | none =>
    refine ⟨.Right (), ?_, ?_⟩
    · simp [GuardianSet.«$$$$sc_checkGuardianSetMembersAreWellFormed_8»,
        GuardianSet.«$$$$sc_checkGuardianSetMembersAreWellFormed_7», DA.Types.«$$WRight»]
    · simp [ResultsAgree, VaaGovernance.checkMemberPublicKeyDerivesAddress, handGuardianSetMember, pure, Except.pure]
  | some publicKey =>
    have hhex := guardianPublicKeyHexCheck_eq publicKey (hlength publicKey rfl)
    simp only [GuardianSet.«$$$$sc_checkGuardianSetMembersAreWellFormed_8», DamlLF.bindM_ok, DamlLF.pureM_eq,
      DA.Internal.Prelude.«$$c$u003e$u003e$u003d1», GuardianSet.«$$$$sc_checkGuardianAddressesAreWellFormed_6»,
      assertMsgEither_eq, GuardianSet.«$$$$sc_checkGuardianSetMembersAreWellFormed_4»,
      GuardianSet.«$$$$sc_checkGuardianSetMembersAreWellFormed_6», DamlLF.Builtin.int64ToText,
      DamlLF.Builtin.appendText, exceptPure_eq, hcrypto.guardianAddress, Bytes.«$$c$u003d$u003d8»]
    simp only [DamlLF.bindM] at hhex ⊢
    rw [hhex]
    simp only [VaaGovernance.checkMemberPublicKeyDerivesAddress, handGuardianSetMember, Option.map_some,
      VaaGovernance.assertMsg]
    have haddress : ∀ derived : VaaGovernance.GuardianAddress,
        ((generatedGuardianAddress derived).1 = address.1) ↔ (derived = handGuardianAddress address) := by
      intro derived; obtain ⟨text⟩ := address; obtain ⟨derivedText⟩ := derived
      simp [generatedGuardianAddress, handGuardianAddress]
    cases (handGuardianPublicKey publicKey).checkHexValueIsWellFormed <;>
      by_cases hderives : crypto.guardianAddressFromPublicKey (handGuardianPublicKey publicKey)
        = handGuardianAddress address <;>
      simp [assertEither, ResultsAgree, hderives, haddress, bind, Except.bind]

theorem guardianCount_of_addressesWellFormed (addresses : List VaaGovernance.GuardianAddress)
    (hwellFormed : VaaGovernance.checkGuardianAddressesAreWellFormed addresses = .ok ()) :
    1 ≤ addresses.length ∧ addresses.length ≤ 255 := by
  simp only [VaaGovernance.checkGuardianAddressesAreWellFormed, VaaGovernance.assertMsg,
    VaaGovernance.maxGuardiansPerSet] at hwellFormed
  by_cases hnonEmpty : (addresses.length : Int) ≥ 1
  · by_cases hbounded : (addresses.length : Int) ≤ 255
    · omega
    · simp [hnonEmpty, hbounded, bind, Except.bind] at hwellFormed
  · simp [hnonEmpty, bind, Except.bind] at hwellFormed

theorem checkGuardianSetMembersAreWellFormed_agrees (crypto : VaaGovernance.CryptoPrimitives)
    (hcrypto : GeneratedCryptoAgrees crypto) (members : List GuardianSet.GuardianSetMember)
    (haddressLengths : ∀ member ∈ members, (member.address.1.length : Int) ≤ DamlLF.int64MaxValue)
    (hkeyLengths : ∀ member ∈ members, ∀ publicKey, member.publicKey = some publicKey →
      (publicKey.1.length : Int) ≤ DamlLF.int64MaxValue)
    (hcount : (members.length : Int) ≤ DamlLF.int64MaxValue) :
    ∃ result, GuardianSet.checkGuardianSetMembersAreWellFormed members = .ok result ∧
      ResultsAgree result
        (VaaGovernance.checkGuardianSetMembersAreWellFormed crypto (members.map handGuardianSetMember)) := by
  obtain ⟨addressesResult, haddresses, haddressesAgree⟩ :=
    checkGuardianAddressesAreWellFormed_agrees (members.map (·.address))
      (by intro address hin; obtain ⟨member, hmember, rfl⟩ := List.mem_map.mp hin; exact haddressLengths member hmember)
      (by simpa using hcount)
  have hhandAddresses : (members.map handGuardianSetMember).map (·.address)
      = (members.map (·.address)).map handGuardianAddress := by simp [handGuardianSetMember]
  simp only [GuardianSet.checkGuardianSetMembersAreWellFormed, DamlLF.bindM_ok, DamlLF.pureM_eq,
    DA.Internal.Prelude.«$$c$u003e$u003e$u003d1», memberAddresses_eq, haddresses]
  simp only [VaaGovernance.checkGuardianSetMembersAreWellFormed, hhandAddresses]
  cases addressesResult with
  | Left message =>
    refine ⟨.Left message, rfl, ?_⟩
    simp only [ResultsAgree] at haddressesAgree ⊢
    cases hhand : VaaGovernance.checkGuardianAddressesAreWellFormed ((members.map (·.address)).map handGuardianAddress) with
    | error failure => simp [bind, Except.bind]
    | ok success => cases success; exact absurd (haddressesAgree.mpr hhand) (by simp)
  | Right success =>
    have hhand := haddressesAgree.mp (by cases success; rfl)
    have hcountBounds := guardianCount_of_addressesWellFormed _ hhand
    simp only [List.length_map] at hcountBounds
    have hpositions := membersPositionsFromZero_eq members.length (by omega) hcount
      (by simp [DamlLF.defaultFuel]; omega)
    have hzip := zip_eq DamlLF.defaultFuel ((List.range members.length).map (fun (offset : Nat) => (offset : Int)))
      members (by simp [DamlLF.defaultFuel]; omega)
    simp only [length_eq members hcount, DamlLF.bindM_ok, hpositions, hzip, forA_positionedMembers_eq]
    obtain ⟨checksResult, hchecks, hchecksAgree⟩ :=
      forEachEither_agrees GuardianSet.«$$$$sc_checkGuardianSetMembersAreWellFormed_8»
        (fun (positionedMember : Nat × VaaGovernance.GuardianSetMember) =>
          VaaGovernance.checkMemberPublicKeyDerivesAddress crypto positionedMember.2)
        (fun positioned => (positioned._1.toNat, handGuardianSetMember positioned._2))
        (List.zipWith DA.Types.Tuple2.mk ((List.range members.length).map (fun (offset : Nat) => (offset : Int)))
          members)
        (fun positioned hin => positionedMemberCheck_agrees crypto hcrypto positioned
          (hkeyLengths _ (mem_zipWith_second _ _ positioned hin)))
    rw [zipPositions_abstract] at hchecksAgree
    refine ⟨checksResult, hchecks, ?_⟩
    simp only [hhand, List.length_map]
    simpa [bind, Except.bind] using hchecksAgree

theorem foldrCons_eq {α : Type} :
    ∀ (front back : List α),
      DamlLF.Builtin.foldr (fun element => Except.ok fun rest => Except.ok (element :: rest)) back front
        = .ok (front ++ back)
  | [], back => rfl
  | element :: front, back => by
    rw [DamlLF.Builtin.foldr, foldrCons_eq front back]; rfl

theorem listBind_eq {α β : Type} [DamlLF.DamlType α] [DamlLF.DamlType β] (step : α → DamlLF.M (List β))
    (stepValue : α → List β) (hstep : ∀ element, step element = .ok (stepValue element)) (elements : List α) :
    DamlLF.bindM (DamlLF.bindM (DA.Internal.Prelude.«$$c$u003e$u003e$u003d4» α) (fun withResult => withResult β))
        (fun bindList => DamlLF.bindM (bindList elements) (fun withStep => withStep step))
      = .ok (elements.flatMap stepValue) := by
  simp only [DA.Internal.Prelude.«$$c$u003e$u003e$u003d4», DA.Internal.Prelude.concatMap, GHC.Base.foldr,
    DA.Internal.Prelude.«$u002b$u002b», DamlLF.pureM_eq, DamlLF.bindM_ok, hstep, foldrCons_eq]
  induction elements with
  | nil => rfl
  | cons element rest hrest =>
    rw [DamlLF.Builtin.foldr, hrest]
    rfl

/-- The `(address, publicKey)` pairs of the members that hold a key, as `guardianSetMembersWithKnownKeys` collects them. -/
def knownKeyPairs (storedSets : List GuardianSet.GuardianSet) :
    List (DA.Types.Tuple2 Bytes.GuardianAddress Bytes.GuardianPublicKey) :=
  storedSets.flatMap (fun storedSet => storedSet.members.flatMap (fun member =>
    match member.publicKey with
    | some publicKey => [⟨member.address, publicKey⟩]
    | none => []))

theorem knownKeyPairs_eq (storedSets : List GuardianSet.GuardianSet) :
    DamlLF.bindM (DamlLF.bindM (DA.Internal.Prelude.«$$c$u003e$u003e$u003d4» GuardianSet.GuardianSet)
        (fun withResult => withResult (DA.Types.Tuple2 Bytes.GuardianAddress Bytes.GuardianPublicKey)))
        (fun bindList => DamlLF.bindM (bindList storedSets)
          (fun withStep => withStep GuardianSet.«$$$$sc_guardianSetMembersWithKnownKeys_3»))
      = .ok (knownKeyPairs storedSets) := by
  apply listBind_eq
  intro storedSet
  simp only [GuardianSet.«$$$$sc_guardianSetMembersWithKnownKeys_3»]
  apply listBind_eq
  intro member
  simp only [GuardianSet.«$$$$sc_guardianSetMembersWithKnownKeys_2»]
  rw [listBind_eq _ (fun (maybePublicKey : Option Bytes.GuardianPublicKey) => match maybePublicKey with
      | some publicKey => [(⟨member.address, publicKey⟩ : DA.Types.Tuple2 Bytes.GuardianAddress Bytes.GuardianPublicKey)]
      | none => [])]
  · cases member.publicKey <;> rfl
  · intro maybePublicKey
    cases maybePublicKey <;>
      simp [GuardianSet.«$$$$sc_guardianSetMembersWithKnownKeys_1», DA.Internal.Prelude.«$$cfail»,
        DA.Internal.Prelude.«$$cpure»]

theorem foldrMap_eq {α β : Type} (transform : α → DamlLF.M β) (transformValue : α → β)
    (htransform : ∀ element, transform element = .ok (transformValue element)) :
    ∀ elements : List α,
      DamlLF.Builtin.foldr (fun element => Except.ok fun (mapped : List β) =>
          DamlLF.bindM (transform element) (fun transformed => .ok (transformed :: mapped)))
        [] elements = .ok (elements.map transformValue)
  | [] => rfl
  | element :: rest => by
    rw [DamlLF.Builtin.foldr, foldrMap_eq transform transformValue htransform rest]
    simp [htransform, bind, Except.bind]

/-- Abstraction of a generated `(address, publicKey)` pair. -/
def handKnownKeyPair (pair : DA.Types.Tuple2 Bytes.GuardianAddress Bytes.GuardianPublicKey) :
    VaaGovernance.GuardianAddress × VaaGovernance.GuardianPublicKey :=
  (handGuardianAddress pair._1, handGuardianPublicKey pair._2)

theorem handKnownKeyPairs_eq (storedSets : List GuardianSet.GuardianSet) :
    (storedSets.map handGuardianSet).flatMap (fun storedSet => storedSet.members.filterMap (fun member =>
        member.publicKey.map (fun publicKey => (member.address, publicKey))))
      = (knownKeyPairs storedSets).map handKnownKeyPair := by
  simp only [knownKeyPairs, List.flatMap_map, List.map_flatMap]
  congr 1; funext storedSet
  simp only [handGuardianSet, List.filterMap_map]
  induction storedSet.members with
  | nil => rfl
  | cons member rest hrest =>
    cases hkey : member.publicKey <;>
      simp [List.filterMap_cons, handGuardianSetMember, hkey, hrest, handKnownKeyPair]

open Classical in
theorem lookupLastEntryForAddress_eq (pairs : List (DA.Types.Tuple2 Bytes.GuardianAddress Bytes.GuardianPublicKey))
    (address : Bytes.GuardianAddress) :
    VaaGovernance.lookupLastEntryForAddress (pairs.map handKnownKeyPair) (handGuardianAddress address)
      = (lastPairValue address pairs).map handGuardianPublicKey := by
  simp only [VaaGovernance.lookupLastEntryForAddress, lastPairValue, ← List.map_reverse, List.find?_map,
    Option.map_map]
  have hpredicate : ((fun entry : VaaGovernance.GuardianAddress × VaaGovernance.GuardianPublicKey =>
      entry.1 == handGuardianAddress address) ∘ handKnownKeyPair)
      = (fun pair => decide (pair._1 = address)) := by
    funext pair
    simp only [Function.comp, handKnownKeyPair, beq_iff_eq]
    by_cases hequal : pair._1 = address
    · simp [hequal]
    · have : handGuardianAddress pair._1 ≠ handGuardianAddress address :=
        fun h => hequal (handGuardianAddress_injective h)
      simp [hequal, this]
  rw [hpredicate]
  rfl

theorem guardianSetMembersWithKnownKeys_agrees (storedSets : List GuardianSet.GuardianSet)
    (newAddresses : List Bytes.GuardianAddress) :
    ∃ members, DamlLF.bindM (GuardianSet.guardianSetMembersWithKnownKeys storedSets)
        (fun withAddresses => withAddresses newAddresses) = .ok members ∧
      members.map handGuardianSetMember
        = VaaGovernance.guardianSetMembersWithKnownKeys (storedSets.map handGuardianSet)
            (newAddresses.map handGuardianAddress) ∧
      members = newAddresses.map (fun address => ⟨address, lastPairValue address (knownKeyPairs storedSets)⟩) := by
  obtain ⟨knownKeyMap, hfold, _, _, hlookup⟩ :=
    mapFromListEntries_spec guardianAddressOrder_lawful (knownKeyPairs storedSets) ⟨[]⟩ (by simp [KeysAscending])
  obtain ⟨ordDictionary, hdictionary⟩ : ∃ dictionary, Bytes.«$$fOrdGuardianAddress» 1000000 = .ok dictionary :=
    ⟨_, rfl⟩
  have hlookupValue : ∀ address, DamlLF.Builtin.genMapLookupEntries address knownKeyMap.entries
      = .ok (lastPairValue address (knownKeyPairs storedSets)) := by
    intro address
    rw [hlookup address]
    cases lastPairValue address (knownKeyPairs storedSets) <;> rfl
  refine ⟨newAddresses.map (fun address =>
    ⟨address, lastPairValue address (knownKeyPairs storedSets)⟩), ?_, ?_, rfl⟩
  · simp only [GuardianSet.guardianSetMembersWithKnownKeys, DamlLF.pureM_eq, DamlLF.bindM_ok, knownKeyPairs_eq,
      GuardianSet.«$$$$sc_guardianSetMembersWithKnownKeys_4», mapFromList_eq, DamlLF.defaultFuel, hdictionary,
      mapFromListEntries, hfold, GuardianSet.«$$$$sc_guardianSetMembersWithKnownKeys_5», DA.Map.lookup,
      DamlLF.Builtin.genMapLookup, hlookupValue, GHC.Base.map, GHC.Base.foldr]
    exact foldrMap_eq _ _ (fun address => rfl) newAddresses
  · simp only [VaaGovernance.guardianSetMembersWithKnownKeys, handKnownKeyPairs_eq, List.map_map]
    congr 1; funext address
    simp [handGuardianSetMember, lookupLastEntryForAddress_eq]

theorem guardianAddressesOf_eq (guardianSet : GuardianSet.GuardianSet) :
    GuardianSet.guardianAddressesOf guardianSet = .ok (guardianSet.members.map (·.address)) := by
  simp [GuardianSet.guardianAddressesOf, GuardianSet.«$$$$sc_guardianAddressesOf_1», GHC.Base.map, GHC.Base.foldr,
    foldr_mapPure]

theorem equalList_guardianAddresses :
    ∀ (lefts rights : List Bytes.GuardianAddress),
      DamlLF.Builtin.equalList Bytes.«$$c$u003d$u003d8» lefts rights
        = .ok (decide (lefts.map handGuardianAddress = rights.map handGuardianAddress))
  | [], [] => rfl
  | [], _ :: _ => by simp [DamlLF.Builtin.equalList]
  | _ :: _, [] => by simp [DamlLF.Builtin.equalList]
  | left :: lefts, right :: rights => by
    rw [DamlLF.Builtin.equalList, equalList_guardianAddresses lefts rights]
    obtain ⟨leftText⟩ := left; obtain ⟨rightText⟩ := right
    by_cases hhead : leftText = rightText <;> simp [Bytes.«$$c$u003d$u003d8», hhead, handGuardianAddress, bind,
      Except.bind] <;> rfl

theorem guardianAddressListEqual_eq (lefts rights : List Bytes.GuardianAddress) :
    DamlLF.bindM State.«$$$$sc_applyGovernance_5»
        (fun equalLists => DamlLF.bindM (equalLists lefts) (fun withRights => withRights rights))
      = .ok (decide (lefts.map handGuardianAddress = rights.map handGuardianAddress)) := by
  have hdictionary : Bytes.«$$fEqGuardianAddress» 1000000
      = .ok ⟨fun _ => Bytes.«$$c$u002f$u003d8» 999999, fun _ => .ok Bytes.«$$c$u003d$u003d8»⟩ := rfl
  simp only [State.«$$$$sc_applyGovernance_5», GHC.Classes.«$$c$u003d$u003d3», GHC.Classes.eqList, DamlLF.defaultFuel,
    hdictionary, DamlLF.pureM_eq, DamlLF.bindM_ok]
  exact equalList_guardianAddresses lefts rights

/-! ### `DA.Map Int` against the hand-model `OrderedMap` -/

theorem insertIntEntries_eq {α : Type} (key : Int) (value : α) :
    ∀ entries : List (Int × α),
      DamlLF.Builtin.genMapInsertEntries key value entries = .ok (VaaGovernance.OrderedMap.insert key value entries)
  | [] => rfl
  | (entryKey, entryValue) :: rest => by
    rw [DamlLF.Builtin.genMapInsertEntries, VaaGovernance.OrderedMap.insert]
    simp only [DamlLF.Builtin.compareInt_ok, bind, Except.bind]
    by_cases hless : key < entryKey
    · simp [hless, Int.compare_eq_lt.mpr hless]
    · by_cases hequal : key = entryKey
      · subst hequal; simp
      · have hgreater : compare key entryKey = .gt := Int.compare_eq_gt.mpr (by omega)
        simp [hless, hequal, hgreater, insertIntEntries_eq key value rest]

theorem lookupIntEntries_eq {α : Type} (key : Int) :
    ∀ entries : List (Int × α),
      DamlLF.Builtin.genMapLookupEntries key entries = .ok (VaaGovernance.OrderedMap.lookup key entries)
  | [] => rfl
  | (entryKey, entryValue) :: rest => by
    rw [DamlLF.Builtin.genMapLookupEntries, VaaGovernance.OrderedMap.lookup]
    by_cases hequal : entryKey = key
    · subst hequal; simp [bind, Except.bind]
    · have hne : ¬ key = entryKey := fun h => hequal h.symm
      simp [hequal, hne, lookupIntEntries_eq key rest, bind, Except.bind]

theorem deleteIntEntries_eq {α : Type} (key : Int) :
    ∀ entries : List (Int × α),
      DamlLF.Builtin.genMapDeleteEntries key entries = .ok (VaaGovernance.OrderedMap.delete key entries)
  | [] => rfl
  | (entryKey, entryValue) :: rest => by
    rw [DamlLF.Builtin.genMapDeleteEntries, VaaGovernance.OrderedMap.delete]
    by_cases hequal : entryKey = key
    · subst hequal; simp [bind, Except.bind]
    · have hne : ¬ key = entryKey := fun h => hequal h.symm
      simp [hequal, hne, deleteIntEntries_eq key rest, bind, Except.bind]

theorem orderedMapInsert_map {α β : Type} (transform : α → β) (key : Int) (value : α) :
    ∀ entries : List (Int × α),
      (VaaGovernance.OrderedMap.insert key value entries).map (fun entry => (entry.1, transform entry.2))
        = VaaGovernance.OrderedMap.insert key (transform value)
            (entries.map (fun entry => (entry.1, transform entry.2)))
  | [] => rfl
  | (entryKey, entryValue) :: rest => by
    simp only [VaaGovernance.OrderedMap.insert, List.map_cons]
    by_cases hless : key < entryKey
    · simp [hless]
    · by_cases hequal : key = entryKey
      · simp [hequal]
      · simp [hless, hequal, orderedMapInsert_map transform key value rest]

theorem orderedMapLookup_map {α β : Type} (transform : α → β) (key : Int) :
    ∀ entries : List (Int × α),
      VaaGovernance.OrderedMap.lookup key (entries.map (fun entry => (entry.1, transform entry.2)))
        = (VaaGovernance.OrderedMap.lookup key entries).map transform
  | [] => rfl
  | (entryKey, entryValue) :: rest => by
    simp only [VaaGovernance.OrderedMap.lookup, List.map_cons]
    by_cases hequal : entryKey = key
    · simp [hequal]
    · simp [hequal, orderedMapLookup_map transform key rest]

theorem orderedMapDelete_map {α β : Type} (transform : α → β) (key : Int) :
    ∀ entries : List (Int × α),
      (VaaGovernance.OrderedMap.delete key entries).map (fun entry => (entry.1, transform entry.2))
        = VaaGovernance.OrderedMap.delete key (entries.map (fun entry => (entry.1, transform entry.2)))
  | [] => rfl
  | (entryKey, entryValue) :: rest => by
    simp only [VaaGovernance.OrderedMap.delete, List.map_cons]
    by_cases hequal : entryKey = key
    · simp [hequal]
    · simp [hequal, orderedMapDelete_map transform key rest]

/-- `addRelTime now (seconds guardianSetExpirySeconds)`, as `applyGovernance` computes the replaced set's expiry. -/
theorem replacedSetExpiry_eq (now : DamlLF.Timestamp) (hnow : TimestampInRange now)
    (hexpiry : TimestampInRange ⟨VaaGovernance.expiryOfReplacedGuardianSet now.microseconds⟩) :
    DamlLF.bindM State.«$$$$sc_applyGovernance_4»
        (fun expiryDelay => DamlLF.bindM (DA.Time.addRelTime now) (fun addTo => addTo expiryDelay))
      = .ok ⟨VaaGovernance.expiryOfReplacedGuardianSet now.microseconds⟩ := by
  simp only [TimestampInRange, VaaGovernance.expiryOfReplacedGuardianSet, VaaGovernance.guardianSetExpirySeconds,
    VaaGovernance.microsecondsPerSecond, DamlLF.Builtin.minTimestampMicroseconds,
    DamlLF.Builtin.maxTimestampMicroseconds] at hnow hexpiry
  have hadd := addInt64_ok now.microseconds 86400000000 (by simp [DamlLF.int64MinValue]; omega)
    (by simp [DamlLF.int64MaxValue]; omega)
  simp [State.«$$$$sc_applyGovernance_4», DA.Time.seconds, DA.Time.«$$$$sc_seconds_1», DamlLF.Builtin.mulInt64,
    DamlLF.Builtin.checkInt64, DamlLF.int64MinValue, DamlLF.int64MaxValue, DA.Time.convertMicrosecondsToRelTime,
    DA.Time.addRelTime, DA.Internal.Time.timeToMicrosecondsSinceEpoch, DamlLF.Builtin.timestampToUnixMicroseconds,
    DA.Time.convertRelTimeToMicroseconds, hadd, DA.Internal.Time.microsecondsSinceEpochToTime,
    DamlLF.Builtin.unixMicrosecondsToTimestamp, GuardianSet.guardianSetExpirySeconds,
    VaaGovernance.expiryOfReplacedGuardianSet, VaaGovernance.guardianSetExpirySeconds,
    VaaGovernance.microsecondsPerSecond, DamlLF.Builtin.minTimestampMicroseconds,
    DamlLF.Builtin.maxTimestampMicroseconds]
  omega

theorem alterGuardianSets_present (update : Option GuardianSet.GuardianSet → DamlLF.M (Option GuardianSet.GuardianSet))
    (index : Int) (guardianSets : DamlLF.GenMap Int GuardianSet.GuardianSet) (current updated : GuardianSet.GuardianSet)
    (hlookup : VaaGovernance.OrderedMap.lookup index guardianSets.entries = some current)
    (hupdate : update (some current) = .ok (some updated)) :
    DamlLF.bindM State.«$$$$sc_applyGovernance_9» (fun alter =>
        DamlLF.bindM (DamlLF.bindM (alter update) (fun atKey => atKey index)) (fun inMap => inMap guardianSets))
      = .ok ⟨VaaGovernance.OrderedMap.insert index updated guardianSets.entries⟩ := by
  obtain ⟨ordDictionary, hdictionary⟩ : ∃ dictionary, GHC.Classes.«$$fOrdInt» 1000000 = .ok dictionary := ⟨_, rfl⟩
  simp [State.«$$$$sc_applyGovernance_9», DA.Map.alter, DA.Map.lookup, DA.Map.insert, DamlLF.defaultFuel, hdictionary,
    DamlLF.Builtin.genMapLookup, lookupIntEntries_eq, hlookup, hupdate, DamlLF.Builtin.genMapInsert,
    insertIntEntries_eq, bind, Except.bind, pure, Except.pure]

theorem alterGuardianSets_absent (update : Option GuardianSet.GuardianSet → DamlLF.M (Option GuardianSet.GuardianSet))
    (index : Int) (guardianSets : DamlLF.GenMap Int GuardianSet.GuardianSet) (failure : DamlLF.DamlError)
    (hlookup : VaaGovernance.OrderedMap.lookup index guardianSets.entries = none)
    (hupdate : update none = .error failure) :
    DamlLF.bindM State.«$$$$sc_applyGovernance_9» (fun alter =>
        DamlLF.bindM (DamlLF.bindM (alter update) (fun atKey => atKey index)) (fun inMap => inMap guardianSets))
      = .error failure := by
  obtain ⟨ordDictionary, hdictionary⟩ : ∃ dictionary, GHC.Classes.«$$fOrdInt» 1000000 = .ok dictionary := ⟨_, rfl⟩
  simp [State.«$$$$sc_applyGovernance_9», DA.Map.alter, DA.Map.lookup, DamlLF.defaultFuel, hdictionary,
    DamlLF.Builtin.genMapLookup, lookupIntEntries_eq, hlookup, hupdate]

theorem insertGuardianSet_eq :
    ∃ insertAt, State.«$$$$sc_applyGovernance_7» = .ok insertAt ∧
      ∀ (index : Int) (guardianSet : GuardianSet.GuardianSet) (guardianSets : DamlLF.GenMap Int GuardianSet.GuardianSet),
        DamlLF.bindM (DamlLF.bindM (insertAt index) (fun insertValue => insertValue guardianSet))
          (fun intoMap => intoMap guardianSets)
          = .ok ⟨VaaGovernance.OrderedMap.insert index guardianSet guardianSets.entries⟩ := by
  obtain ⟨ordDictionary, hdictionary⟩ : ∃ dictionary, GHC.Classes.«$$fOrdInt» 1000000 = .ok dictionary := ⟨_, rfl⟩
  refine ⟨_, by simp [State.«$$$$sc_applyGovernance_7», DA.Map.insert, DamlLF.defaultFuel, hdictionary]; rfl, ?_⟩
  intro index guardianSet guardianSets
  simp [DamlLF.Builtin.genMapInsert, insertIntEntries_eq, bind, Except.bind, pure, Except.pure]

end Refinement