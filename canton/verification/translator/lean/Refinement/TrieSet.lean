import Refinement.TrieHex

/-! Semantics of the generated `DA.Set` and `DA.Map` functions on the replay trie path. A `DA.Set DigestNibbleSuffix`
is the `GenMap` of its elements in ascending `Text` order; `suffixSetOf` builds it from the nibble lists. -/

namespace Refinement

open LF_daml_stdlib_3_7_3_dcdd7130 LF_daml_prim_0_0_0_c83d3218 LF_daml_prim_DA_Types_1_0_0_5aee9b21
  LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d
open ReplayRegistry (Nibble NibbleText)

/-- The `GenMap` entry of one suffix of a `DA.Set DigestNibbleSuffix`. -/
def suffixEntryOf (suffix : NibbleText) : Bytes.DigestNibbleSuffix × Unit := (.DigestNibbleSuffix (hexOf suffix), ())

/-- The `DA.Set DigestNibbleSuffix` with the entries `suffixes`, in list order. -/
def suffixSetOf (suffixes : List NibbleText) : DA.Set.Types.Set Bytes.DigestNibbleSuffix :=
  ⟨⟨suffixes.map suffixEntryOf⟩⟩

/-- The `Text` order of hex suffixes. -/
def SuffixHexIsLess (first second : NibbleText) : Prop := compare (hexOf first) (hexOf second) = .lt

/-- The entries of a Daml `DA.Set` are in strictly ascending order. -/
def SuffixesAreSorted (suffixes : List NibbleText) : Prop := suffixes.Pairwise SuffixHexIsLess

theorem compareValues_suffix (first second : String) :
    (DamlLF.DamlType.compareValues (Bytes.DigestNibbleSuffix.DigestNibbleSuffix first) (.DigestNibbleSuffix second)
      : DamlLF.M Ordering) = .ok (compare first second) := rfl

theorem compare_hexOf_eq_iff (first second : NibbleText) :
    compare (hexOf first) (hexOf second) = .eq ↔ first = second := by
  rw [Std.LawfulEqCmp.compare_eq_iff_eq]
  exact ⟨hexOf_injective first second, fun hsame => hsame ▸ rfl⟩

/-- `genMapInsertEntries` on the entries of a suffix set. -/
def insertSuffixEntry (suffix : NibbleText) : List NibbleText → List NibbleText
  | [] => [suffix]
  | entry :: rest =>
      match compare (hexOf suffix) (hexOf entry) with
      | .lt => suffix :: entry :: rest
      | .eq => suffix :: rest
      | .gt => entry :: insertSuffixEntry suffix rest

theorem genMapInsertEntries_suffix (suffix : NibbleText) :
    ∀ suffixes : List NibbleText,
      DamlLF.Builtin.genMapInsertEntries (Bytes.DigestNibbleSuffix.DigestNibbleSuffix (hexOf suffix)) ()
        (suffixes.map suffixEntryOf) = .ok ((insertSuffixEntry suffix suffixes).map suffixEntryOf)
  | [] => rfl
  | entry :: rest => by
      have hrest := genMapInsertEntries_suffix suffix rest
      simp only [List.map_cons, suffixEntryOf] at hrest ⊢
      rw [DamlLF.Builtin.genMapInsertEntries, compareValues_suffix]
      cases hcompare : compare (hexOf suffix) (hexOf entry) <;>
        simp [insertSuffixEntry, hcompare, bind, Except.bind, hrest, suffixEntryOf]

theorem mem_insertSuffixEntry (suffix candidate : NibbleText) :
    ∀ suffixes : List NibbleText, candidate ∈ insertSuffixEntry suffix suffixes ↔ candidate = suffix ∨ candidate ∈ suffixes
  | [] => by simp [insertSuffixEntry]
  | entry :: rest => by
      have hrest := mem_insertSuffixEntry suffix candidate rest
      cases hcompare : compare (hexOf suffix) (hexOf entry) with
      | lt => simp [insertSuffixEntry, hcompare]
      | eq =>
          have hsame := (compare_hexOf_eq_iff suffix entry).mp hcompare
          subst hsame
          simp [insertSuffixEntry]
      | gt => simp only [insertSuffixEntry, hcompare, List.mem_cons, hrest]; exact or_left_comm

theorem suffixHexIsLess_trans {first second third : NibbleText} (hfirst : SuffixHexIsLess first second)
    (hsecond : SuffixHexIsLess second third) : SuffixHexIsLess first third :=
  Std.TransCmp.lt_trans hfirst hsecond

theorem insertSuffixEntry_sorted (suffix : NibbleText) :
    ∀ suffixes : List NibbleText, SuffixesAreSorted suffixes → SuffixesAreSorted (insertSuffixEntry suffix suffixes)
  | [] => fun _ => by simp [insertSuffixEntry, SuffixesAreSorted]
  | entry :: rest => fun hsorted => by
      have hpairwise := List.pairwise_cons.mp hsorted
      cases hcompare : compare (hexOf suffix) (hexOf entry) with
      | lt =>
          simp only [insertSuffixEntry, hcompare, SuffixesAreSorted]
          refine List.Pairwise.cons ?_ hsorted
          intro other hmember
          rcases List.mem_cons.mp hmember with hsame | hrest
          · exact hsame ▸ hcompare
          · exact suffixHexIsLess_trans hcompare (hpairwise.1 other hrest)
      | eq =>
          have hsame := (compare_hexOf_eq_iff suffix entry).mp hcompare
          subst hsame
          simpa [insertSuffixEntry, hcompare] using hsorted
      | gt =>
          simp only [insertSuffixEntry, hcompare, SuffixesAreSorted]
          refine List.Pairwise.cons ?_ (insertSuffixEntry_sorted suffix rest hpairwise.2)
          intro other hmember
          rcases (mem_insertSuffixEntry suffix other rest).mp hmember with hsame | hrest
          · subst hsame; exact Std.OrientedCmp.gt_iff_lt.mp hcompare
          · exact hpairwise.1 other hrest

/-! ### Set operations on suffix sets -/

theorem genMapLookupEntries_suffix (candidate : NibbleText) :
    ∀ suffixes : List NibbleText,
      DamlLF.Builtin.genMapLookupEntries (Bytes.DigestNibbleSuffix.DigestNibbleSuffix (hexOf candidate))
        (suffixes.map suffixEntryOf) = .ok (if candidate ∈ suffixes then some () else none)
  | [] => rfl
  | entry :: rest => by
      have hrest := genMapLookupEntries_suffix candidate rest
      rw [List.map_cons, DamlLF.Builtin.genMapLookupEntries]
      have hequal : DamlLF.Builtin.equal (Bytes.DigestNibbleSuffix.DigestNibbleSuffix (hexOf candidate))
          (suffixEntryOf entry).1 = .ok (decide (candidate = entry)) := by
        have hcompare := compare_hexOf_eq_iff candidate entry
        simp only [DamlLF.Builtin.equal, suffixEntryOf, compareValues_suffix]
        by_cases hsame : candidate = entry
        · simp [hsame]; rfl
        · have hne : compare (hexOf candidate) (hexOf entry) ≠ .eq := fun heq => hsame (hcompare.mp heq)
          cases hc : compare (hexOf candidate) (hexOf entry) <;> simp_all <;> rfl
      by_cases hsame : candidate = entry
      · subst hsame; simp [bind, Except.bind, hequal]
      · simp [bind, Except.bind, hequal, hsame, hrest]

/-- `Set.member @DigestNibbleSuffix` (helper of the third `assertMsg`). -/
def suffixMemberCall (suffix : Bytes.DigestNibbleSuffix) (set : DA.Set.Types.Set Bytes.DigestNibbleSuffix) :
    DamlLF.M Bool :=
  DamlLF.bindM Replay.«$$$$sc_consumeDigestIntoTrieNode_5» fun withSuffix =>
    DamlLF.bindM (withSuffix suffix) fun withSet => withSet set

theorem suffixMember_closed : Replay.«$$$$sc_consumeDigestIntoTrieNode_5»
    = .ok (fun suffix => .ok fun set => suffixMemberCall suffix set) := rfl

theorem suffixMemberCall_eq (candidate : NibbleText) (suffixes : List NibbleText) :
    suffixMemberCall (.DigestNibbleSuffix (hexOf candidate)) (suffixSetOf suffixes) = .ok (decide (candidate ∈ suffixes)) := by
  have hlookup := genMapLookupEntries_suffix candidate suffixes
  by_cases hmember : candidate ∈ suffixes <;>
    simp [suffixMemberCall, Replay.«$$$$sc_consumeDigestIntoTrieNode_5», DA.Set.member, DA.Map.member,
      DA.Optional.isSome, DA.Map.lookup, DamlLF.Builtin.genMapLookup, suffixSetOf, hlookup, hmember,
      Bytes.«$$fOrdDigestNibbleSuffix», DamlLF.defaultFuel]

/-- `Set.insert @DigestNibbleSuffix` (helper of the grown node). -/
def suffixInsertCall (suffix : Bytes.DigestNibbleSuffix) (set : DA.Set.Types.Set Bytes.DigestNibbleSuffix) :
    DamlLF.M (DA.Set.Types.Set Bytes.DigestNibbleSuffix) :=
  DamlLF.bindM Replay.«$$$$sc_consumeDigestIntoTrieNode_7» fun withSuffix =>
    DamlLF.bindM (withSuffix suffix) fun withSet => withSet set

theorem suffixInsert_closed : Replay.«$$$$sc_consumeDigestIntoTrieNode_7»
    = .ok (fun suffix => .ok fun set => suffixInsertCall suffix set) := rfl

theorem suffixInsertCall_eq (suffix : NibbleText) (suffixes : List NibbleText) :
    suffixInsertCall (.DigestNibbleSuffix (hexOf suffix)) (suffixSetOf suffixes)
      = .ok (suffixSetOf (insertSuffixEntry suffix suffixes)) := by
  simp [suffixInsertCall, Replay.«$$$$sc_consumeDigestIntoTrieNode_7», DA.Set.insert, DA.Map.insert,
    DamlLF.Builtin.genMapInsert, suffixSetOf, genMapInsertEntries_suffix, Bytes.«$$fOrdDigestNibbleSuffix»,
    DamlLF.defaultFuel, bind, Except.bind]

theorem suffixSize_eq (suffixes : List NibbleText) :
    DamlLF.bindM (DA.Set.size Bytes.DigestNibbleSuffix) (fun size => size (suffixSetOf suffixes))
      = .ok (suffixes.length : Int) := by
  simp [DA.Set.size, DA.Map.size, DamlLF.Builtin.genMapSize, suffixSetOf]

/-! ### `Set.toList` -/

/-- One call of the generated `DA.Internal.Prelude.zip` at `fuel`. -/
def listZipCall (fuel : Nat) (α β : Type) [DamlLF.DamlType α] [DamlLF.DamlType β] (firsts : List α) (seconds : List β) :
    DamlLF.M (List (DA.Types.Tuple2 α β)) :=
  DamlLF.bindM (DA.Internal.Prelude.zip fuel) fun withFirstType =>
    DamlLF.bindM (withFirstType α) fun withSecondType => DamlLF.bindM (withSecondType β) fun withFirsts =>
      DamlLF.bindM (withFirsts firsts) fun withSeconds => withSeconds seconds

theorem listZip_succ (fuel : Nat) :
    DA.Internal.Prelude.zip (fuel + 1) = .ok (fun α _ => .ok fun β _ => .ok fun firsts => .ok fun seconds =>
      listZipCall (fuel + 1) α β firsts seconds) := rfl

theorem listZipCall_eq (α β : Type) [DamlLF.DamlType α] [DamlLF.DamlType β] :
    ∀ (firsts : List α) (seconds : List β) (fuel : Nat), firsts.length ≤ fuel →
      listZipCall (fuel + 1) α β firsts seconds = .ok (List.zipWith DA.Types.Tuple2.mk firsts seconds)
  | [], seconds, fuel, _ => by simp [listZipCall, DA.Internal.Prelude.zip]
  | first :: rest, [], fuel, _ => by simp [listZipCall, DA.Internal.Prelude.zip]
  | _ :: _, _ :: _, 0, hlength => by simp at hlength
  | first :: rest, second :: secondsRest, fuel + 1, hlength => by
      have hrest := listZipCall_eq α β rest secondsRest fuel (by simp at hlength; omega)
      rw [listZipCall, DA.Internal.Prelude.zip]
      simp only [DamlLF.bindM_ok, DamlLF.pureM_eq, listZip_succ, hrest, List.zipWith_cons_cons]

theorem foldr_cons_eq {α : Type} :
    ∀ (elements initial : List α),
      DamlLF.Builtin.foldr (fun element => Except.ok fun accumulated => Except.ok (element :: accumulated)) initial elements
        = .ok (elements ++ initial)
  | [], initial => rfl
  | element :: rest, initial => by
      have hrest := foldr_cons_eq rest initial
      simp only [DamlLF.Builtin.foldr, bind, Except.bind, hrest, List.cons_append]

theorem foldr_concatSingletons_eq {α β : Type} [DamlLF.DamlType β] (key : α → β) :
    ∀ elements : List α,
      DamlLF.Builtin.foldr (fun element => Except.ok fun accumulated =>
          DamlLF.bindM (DA.Internal.Prelude.«$u002b$u002b» β) fun withFirst =>
            DamlLF.bindM (withFirst [key element]) fun withSecond => withSecond accumulated) [] elements
        = .ok (elements.map key)
  | [] => rfl
  | element :: rest => by
      have hrest := foldr_concatSingletons_eq key rest
      simp only [DamlLF.Builtin.foldr, bind, Except.bind, hrest]
      simp [DA.Internal.Prelude.«$u002b$u002b», GHC.Base.foldr, foldr_cons_eq]

theorem suffixToList_eq (suffixes : List NibbleText) (hlength : suffixes.length ≤ 999999) :
    DamlLF.bindM (DA.Set.toList Bytes.DigestNibbleSuffix) (fun toList => toList (suffixSetOf suffixes))
      = .ok (suffixes.map (fun suffix => Bytes.DigestNibbleSuffix.DigestNibbleSuffix (hexOf suffix))) := by
  have hzip := listZipCall_eq Bytes.DigestNibbleSuffix Unit ((suffixes.map suffixEntryOf).map Prod.fst)
    ((suffixes.map suffixEntryOf).map Prod.snd) 999999 (by simpa using hlength)
  simp [DA.Set.toList, DA.Map.toList, DA.Map.keys, DA.Map.values, DamlLF.Builtin.genMapKeys,
    DamlLF.Builtin.genMapValues, suffixSetOf, DamlLF.defaultFuel, listZip_succ]
  simp only [List.map_map, show (999999 + 1 : Nat) = 1000000 from rfl] at hzip
  rw [hzip]
  simp only [DamlLF.bindM_ok, DA.Internal.Prelude.«$$c$u003e$u003e$u003d4», DA.Internal.Prelude.concatMap,
    GHC.Base.foldr, DA.Internal.Prelude.«$$cpure», DamlLF.pureM_eq]
  rw [foldr_concatSingletons_eq (fun (pair : DA.Types.Tuple2 Bytes.DigestNibbleSuffix Unit) => pair._1)]
  simp [List.zipWith_map, suffixEntryOf, Function.comp_def]

/-! ### `Text`-keyed maps -/

/-- `genMapInsertEntries` at `Text` keys. -/
def stringMapInsert {α : Type} (key : String) (value : α) : List (String × α) → List (String × α)
  | [] => [(key, value)]
  | (entryKey, entryValue) :: rest =>
      match compare key entryKey with
      | .lt => (key, value) :: (entryKey, entryValue) :: rest
      | .eq => (key, value) :: rest
      | .gt => (entryKey, entryValue) :: stringMapInsert key value rest

/-- `genMapLookupEntries` at `Text` keys. -/
def stringMapLookup {α : Type} (key : String) : List (String × α) → Option α
  | [] => none
  | (entryKey, entryValue) :: rest => if key = entryKey then some entryValue else stringMapLookup key rest

theorem compareValues_string (first second : String) :
    (DamlLF.DamlType.compareValues first second : DamlLF.M Ordering) = .ok (compare first second) := rfl

theorem genMapInsertEntries_string {α : Type} (key : String) (value : α) :
    ∀ entries : List (String × α),
      DamlLF.Builtin.genMapInsertEntries key value entries = .ok (stringMapInsert key value entries)
  | [] => rfl
  | (entryKey, entryValue) :: rest => by
      have hrest := genMapInsertEntries_string key value rest
      rw [DamlLF.Builtin.genMapInsertEntries, compareValues_string]
      cases hcompare : compare key entryKey <;> simp [stringMapInsert, hcompare, bind, Except.bind, hrest]

theorem genMapLookupEntries_string {α : Type} (key : String) :
    ∀ entries : List (String × α), DamlLF.Builtin.genMapLookupEntries key entries = .ok (stringMapLookup key entries)
  | [] => rfl
  | (entryKey, entryValue) :: rest => by
      have hrest := genMapLookupEntries_string key rest
      rw [DamlLF.Builtin.genMapLookupEntries]
      by_cases hsame : key = entryKey <;> simp [stringMapLookup, hsame, bind, Except.bind, hrest]

theorem stringMapLookup_insert_same {α : Type} (key : String) (value : α) :
    ∀ entries : List (String × α), stringMapLookup key (stringMapInsert key value entries) = some value
  | [] => by simp [stringMapInsert, stringMapLookup]
  | (entryKey, entryValue) :: rest => by
      cases hcompare : compare key entryKey with
      | lt => simp [stringMapInsert, stringMapLookup, hcompare]
      | eq => simp [stringMapInsert, stringMapLookup, hcompare]
      | gt =>
          have hne : key ≠ entryKey := fun hsame => by subst hsame; simp at hcompare
          simp [stringMapInsert, stringMapLookup, hcompare, hne, stringMapLookup_insert_same key value rest]

theorem stringMapLookup_insert_other {α : Type} (key otherKey : String) (value : α) (hother : otherKey ≠ key) :
    ∀ entries : List (String × α), stringMapLookup otherKey (stringMapInsert key value entries) = stringMapLookup otherKey entries
  | [] => by simp [stringMapInsert, stringMapLookup, hother]
  | (entryKey, entryValue) :: rest => by
      cases hcompare : compare key entryKey with
      | lt => simp [stringMapInsert, stringMapLookup, hcompare, hother]
      | eq =>
          have hsame : key = entryKey := Std.LawfulEqCmp.compare_eq_iff_eq.mp hcompare
          subst hsame
          simp [stringMapInsert, stringMapLookup, hother]
      | gt =>
          simp [stringMapInsert, stringMapLookup, hcompare, stringMapLookup_insert_other key otherKey value hother rest]

/-! ### The bucket map of a split -/

/-- A bucket map of a split: `Text` keys, suffix-set values. -/
abbrev SuffixBuckets := DamlLF.GenMap String (DA.Set.Types.Set Bytes.DigestNibbleSuffix)

/-- `Map.insertWith Set.union` on the bucket map (helper `_9` of `consumeDigestIntoTrieNode`). -/
def bucketInsertCall (key : String) (tailSet : DA.Set.Types.Set Bytes.DigestNibbleSuffix) (buckets : SuffixBuckets) :
    DamlLF.M SuffixBuckets :=
  DamlLF.bindM Replay.«$$$$sc_consumeDigestIntoTrieNode_9» fun withKey =>
    DamlLF.bindM (withKey key) fun withTailSet => DamlLF.bindM (withTailSet tailSet) fun withBuckets => withBuckets buckets

theorem bucketInsert_closed : Replay.«$$$$sc_consumeDigestIntoTrieNode_9»
    = .ok (fun key => .ok fun tailSet => .ok fun buckets => bucketInsertCall key tailSet buckets) := rfl

theorem bucketInsertCall_new (key : String) (suffixTail : NibbleText) (entries : List (String × DA.Set.Types.Set Bytes.DigestNibbleSuffix))
    (habsent : stringMapLookup key entries = none) :
    bucketInsertCall key (suffixSetOf [suffixTail]) ⟨entries⟩
      = .ok ⟨stringMapInsert key (suffixSetOf [suffixTail]) entries⟩ := by
  simp [bucketInsertCall, Replay.«$$$$sc_consumeDigestIntoTrieNode_9», DA.Map.insertWith, DA.Map.lookup,
    DamlLF.Builtin.genMapLookup, genMapLookupEntries_string, habsent, DA.Map.insert, DamlLF.Builtin.genMapInsert,
    genMapInsertEntries_string, GHC.Classes.«$$fOrdText», DamlLF.defaultFuel, bind, Except.bind, DA.Set.union,
    Bytes.«$$fOrdDigestNibbleSuffix»]

theorem bucketInsertCall_existing (key : String) (suffixTail : NibbleText)
    (entries : List (String × DA.Set.Types.Set Bytes.DigestNibbleSuffix)) (oldSuffixes : List NibbleText)
    (hpresent : stringMapLookup key entries = some (suffixSetOf oldSuffixes)) :
    bucketInsertCall key (suffixSetOf [suffixTail]) ⟨entries⟩
      = .ok ⟨stringMapInsert key (suffixSetOf (insertSuffixEntry suffixTail oldSuffixes)) entries⟩ := by
  have hzip := listZipCall_eq Bytes.DigestNibbleSuffix Unit [(suffixEntryOf suffixTail).fst]
    [(suffixEntryOf suffixTail).snd] 999999 (by simp)
  simp only [show (999999 + 1 : Nat) = 1000000 from rfl] at hzip
  simp [bucketInsertCall, Replay.«$$$$sc_consumeDigestIntoTrieNode_9», DA.Map.insertWith, DA.Map.lookup,
    DamlLF.Builtin.genMapLookup, genMapLookupEntries_string, hpresent, DA.Map.insert, DamlLF.Builtin.genMapInsert,
    genMapInsertEntries_string, GHC.Classes.«$$fOrdText», DamlLF.defaultFuel, bind, Except.bind, DA.Set.union,
    DA.Map.union, DA.Map.toList, DA.Map.keys, DA.Map.values, DamlLF.Builtin.genMapKeys, DamlLF.Builtin.genMapValues,
    suffixSetOf, listZip_succ, hzip, DA.Internal.Prelude.foldl, Bytes.«$$fOrdDigestNibbleSuffix»]
  have hkey : (suffixEntryOf suffixTail).fst = .DigestNibbleSuffix (hexOf suffixTail) := rfl
  have hvalue : (suffixEntryOf suffixTail).snd = () := rfl
  simp only [DamlLF.bindM_ok, DamlLF.Builtin.foldl, hkey, hvalue, genMapInsertEntries_suffix, bind, Except.bind,
    pure_eq_ok]

end Refinement
