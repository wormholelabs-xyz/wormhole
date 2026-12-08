import Refinement.TrieSet
import ReplayRegistry.TrieNode

/-! Refinement of the replay trie consume rule: the generated `Replay.consumeDigestIntoTrieNode` returns the outcome of
the phase 1 hand model `ReplayRegistry.consumeDigestIntoTrieNode` under the nibble abstraction `hexOf`. -/

namespace Refinement

open LF_daml_stdlib_3_7_3_dcdd7130 LF_daml_prim_0_0_0_c83d3218 LF_daml_prim_DA_Types_1_0_0_5aee9b21
  LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d
open ReplayRegistry (Nibble NibbleText ReplayFailure)

/-! ### The abstraction -/

/-- The generated suffix set `set` holds the members of the hand set `members`, in ascending `Text` order. -/
def SuffixSetRepresents (set : DA.Set.Types.Set Bytes.DigestNibbleSuffix) (members : List NibbleText) : Prop :=
  ∃ suffixes, set = suffixSetOf suffixes ∧ SuffixesAreSorted suffixes ∧ ∀ suffix, suffix ∈ suffixes ↔ suffix ∈ members

/-- `relation` holds between the elements of two lists at each position. -/
def ListsCorrespond {α β : Type} (relation : α → β → Prop) : List α → List β → Prop
  | [], [] => True
  | first :: firstRest, second :: secondRest => relation first second ∧ ListsCorrespond relation firstRest secondRest
  | _, _ => False

/-- The generated node content represents the hand node content. -/
def NodeContentRepresents (generated : Replay.TrieNodeContent) (hand : ReplayRegistry.TrieNodeContent) : Prop :=
  generated.«prefix» = .DigestNibblePrefix (hexOf hand.nodePrefix) ∧ SuffixSetRepresents generated.consumed hand.consumed

/-- The generated outcome of `consumeDigestIntoTrieNode` matches the hand outcome: an `assertMsg` failure is the
`Left` with its message, a `parseHexTextOrAbort` failure is a thrown `GeneralError`. -/
def ConsumeOutcomeRefines (generated : DamlLF.M (DA.Types.Either String Replay.TrieConsumeResult))
    (hand : Except ReplayFailure ReplayRegistry.TrieConsumeResult) : Prop :=
  match hand with
  | .ok (.trieNodeGrows grownNode) => ∃ generatedNode,
      generated = .ok (.Right (.«TrieNodeGrows'» ⟨generatedNode⟩)) ∧ NodeContentRepresents generatedNode grownNode
  | .ok (.trieNodeSplits childNodes coveringChildPrefix) => ∃ generatedChildren,
      generated = .ok (.Right (.«TrieNodeSplits'» ⟨generatedChildren, .DigestNibblePrefix (hexOf coveringChildPrefix)⟩)) ∧
        ListsCorrespond NodeContentRepresents generatedChildren childNodes
  | .error .digestIsMalformed => generated = .ok (.Left "digest is not a well-formed VaaDigest")
  | .error .nodeDoesNotCoverDigest => generated = .ok (.Left "replay node does not cover digest")
  | .error .digestAlreadyConsumed => generated = .ok (.Left "digest already consumed")
  | .error .prefixParseAborts => IsGeneralErrorFailure generated
  | .error .suffixParseAborts => IsGeneralErrorFailure generated
  | .error _ => False

/-- The generated `consumeDigestIntoTrieNode` applied to its three arguments. -/
def generatedConsume (nodePrefix : Bytes.DigestNibblePrefix) (consumed : DA.Set.Types.Set Bytes.DigestNibbleSuffix)
    (digest : Bytes.VaaDigest) : DamlLF.M (DA.Types.Either String Replay.TrieConsumeResult) :=
  DamlLF.bindM (Replay.consumeDigestIntoTrieNode nodePrefix) fun withConsumed =>
    DamlLF.bindM (withConsumed consumed) fun withDigest => withDigest digest

/-! ### Closed forms of the helpers of `consumeDigestIntoTrieNode` -/

theorem assertEither_closed (message : String) :
    DamlLF.bindM (DA.Internal.Assert.assertMsg (DA.Types.Either String) (fun _ _ => inferInstance)) (fun withDictionary =>
      DamlLF.bindM (withDictionary DA.Internal.Assert.«$$fCanAssertEither») fun withMessage => withMessage message)
      = .ok (fun condition => .ok (assertEither message condition)) := by
  simp [DA.Internal.Assert.assertMsg, DA.Internal.Assert.«$$fCanAssertEither»,
    DA.Internal.Prelude.«$$fActionEither», DA.Internal.Assert.«$$cassertFail1», DamlLF.defaultFuel,
    DA.Internal.Prelude.«$$fApplicativeEither», DA.Types.«$$WLeft», DA.Types.«$$WRight»]
  funext condition
  cases condition <;> rfl

theorem malformedDigestAssert_closed : Replay.«$$$$sc_consumeDigestIntoTrieNode_2»
    = .ok (fun condition => .ok (assertEither "digest is not a well-formed VaaDigest" condition)) :=
  assertEither_closed _

theorem uncoveredDigestAssert_closed : Replay.«$$$$sc_consumeDigestIntoTrieNode_3»
    = .ok (fun condition => .ok (assertEither "replay node does not cover digest" condition)) :=
  assertEither_closed _

theorem consumedDigestAssert_closed : Replay.«$$$$sc_consumeDigestIntoTrieNode_6»
    = .ok (fun condition => .ok (assertEither "digest already consumed" condition)) :=
  assertEither_closed _

theorem vaaDigestWellFormed_closed : Replay.«$$$$sc_consumeDigestIntoTrieNode_1» = .ok vaaDigestWellFormedCall := rfl

theorem suffixSingleton_closed : Replay.«$$$$sc_consumeDigestIntoTrieNode_11»
    = .ok (fun suffix => .ok ⟨⟨[(suffix, ())]⟩⟩) := by
  simp [Replay.«$$$$sc_consumeDigestIntoTrieNode_11», DA.Set.singleton, DA.Map.singleton, DA.Map.insert, DA.Map.empty,
    DamlLF.Builtin.genMapInsert, DamlLF.Builtin.genMapEmpty, DamlLF.Builtin.genMapInsertEntries,
    Bytes.«$$fOrdDigestNibbleSuffix», DamlLF.defaultFuel, bind, Except.bind]

theorem singleton_eq_suffixSetOf (suffix : NibbleText) :
    (⟨⟨[(.DigestNibbleSuffix (hexOf suffix), ())]⟩⟩ : DA.Set.Types.Set Bytes.DigestNibbleSuffix) = suffixSetOf [suffix] := rfl

/-- `addToBucket` of `consumeDigestIntoTrieNode` (helper `_17`) at the suffix dictionary `hexEncoding`. -/
def bucketAddCall (hexEncoding : Bytes.HexEncodedValue Bytes.DigestNibbleSuffix) (buckets : SuffixBuckets)
    (suffixToBucket : Bytes.DigestNibbleSuffix) : DamlLF.M SuffixBuckets :=
  DamlLF.bindM (Replay.«$$$$sc_consumeDigestIntoTrieNode_17» Bytes.DigestNibbleSuffix) fun withEncoding =>
    DamlLF.bindM (withEncoding hexEncoding) fun withBuckets =>
      DamlLF.bindM (withBuckets buckets) fun withSuffix => withSuffix suffixToBucket

theorem bucketAdd_closed : Replay.«$$$$sc_consumeDigestIntoTrieNode_17» Bytes.DigestNibbleSuffix
    = .ok (fun hexEncoding => .ok fun buckets => .ok fun suffixToBucket =>
        bucketAddCall hexEncoding buckets suffixToBucket) := rfl

/-- The bucket of `nibble` in a generated bucket map: `fromOptional Set.empty (Map.lookup nibble buckets)`. -/
def bucketAt (buckets : SuffixBuckets) (nibble : Nibble) : DA.Set.Types.Set Bytes.DigestNibbleSuffix :=
  (stringMapLookup (nibbleText nibble) buckets.entries).getD (suffixSetOf [])

theorem hexOf_singleton (nibble : Nibble) : hexOf [nibble] = nibbleText nibble := by
  apply String.ext; simp [toList_hexOf, nibbleText, String.toList_singleton]

theorem ofList_map_nibbleChar (nibbles : NibbleText) : String.ofList (nibbles.map nibbleChar) = hexOf nibbles := rfl

theorem bucketAddCall_eq (entries : List (String × DA.Set.Types.Set Bytes.DigestNibbleSuffix)) (head : Nibble)
    (rest : NibbleText) (bucketSuffixes : List NibbleText)
    (hbucket : bucketAt ⟨entries⟩ head = suffixSetOf bucketSuffixes) (hlow : 1 ≤ rest.length) (hhigh : rest.length ≤ 64) :
    bucketAddCall Bytes.«$$fHexEncodedValueDigestNibbleSuffix» ⟨entries⟩ (.DigestNibbleSuffix (hexOf (head :: rest)))
      = .ok ⟨stringMapInsert (nibbleText head) (suffixSetOf (insertSuffixEntry rest bucketSuffixes)) entries⟩ := by
  have hlength : (hexOf (head :: rest)).length ≤ 999999 := by rw [length_hexOf]; simp; omega
  have hinsert : bucketInsertCall (nibbleText head) (suffixSetOf [rest]) ⟨entries⟩
      = .ok ⟨stringMapInsert (nibbleText head) (suffixSetOf (insertSuffixEntry rest bucketSuffixes)) entries⟩ := by
    cases hlookup : stringMapLookup (nibbleText head) entries with
    | none =>
        have hempty : suffixSetOf bucketSuffixes = suffixSetOf [] := by
          rw [← hbucket]; simp [bucketAt, hlookup]
        have hnil : bucketSuffixes = [] := by
          cases bucketSuffixes with
          | nil => rfl
          | cons first others => simp [suffixSetOf] at hempty
        subst hnil
        exact bucketInsertCall_new _ _ _ hlookup
    | some oldSet =>
        have hold : oldSet = suffixSetOf bucketSuffixes := by rw [← hbucket]; simp [bucketAt, hlookup]
        subst hold
        exact bucketInsertCall_existing _ _ _ _ hlookup
  simp [bucketAddCall, Replay.«$$$$sc_consumeDigestIntoTrieNode_17», Bytes.«$$fHexEncodedValueDigestNibbleSuffix»,
    Bytes.«$$chexTextOf12», bucketInsert_closed, Replay.«$$$$sc_consumeDigestIntoTrieNode_8»,
    Replay.«$$$$sc_consumeDigestIntoTrieNode_10», textTake_closed, textDrop_closed, textTake_eq 1 _ (by decide)
    (by decide) hlength, textDrop_eq 1 _ (by decide) (by decide) hlength,
    suffixSingleton_closed, suffixParseOrAbort_closed, suffixParseOrAbortCall_accepts (hexOf rest)
    (isLowercaseHex_hexOf rest) (by rw [length_hexOf]; exact hlow) (by rw [length_hexOf]; exact hhigh),
    singleton_eq_suffixSetOf, toList_hexOf, ofList_map_nibbleChar]
  exact hinsert

/-- Each bucket of the generated map `buckets` is a sorted suffix set; its members are the tails of the suffixes in
`bucketed` that start with its nibble. -/
def BucketsHold (buckets : SuffixBuckets) (bucketed : List NibbleText) : Prop :=
  ∀ nibble : Nibble, ∃ suffixes, bucketAt buckets nibble = suffixSetOf suffixes ∧ SuffixesAreSorted suffixes ∧
    ∀ tail, tail ∈ suffixes ↔ ∃ suffix ∈ bucketed, suffix.take 1 = [nibble] ∧ suffix.drop 1 = tail

theorem bucketsHold_empty : BucketsHold ⟨[]⟩ [] := by
  intro nibble
  exact ⟨[], rfl, List.Pairwise.nil, by simp⟩

theorem bucketAddCall_holds (buckets : SuffixBuckets) (bucketed : List NibbleText) (hhold : BucketsHold buckets bucketed)
    (suffix : NibbleText) (hlow : 2 ≤ suffix.length) (hhigh : suffix.length ≤ 65) :
    ∃ grownBuckets, bucketAddCall Bytes.«$$fHexEncodedValueDigestNibbleSuffix» buckets
        (.DigestNibbleSuffix (hexOf suffix)) = .ok grownBuckets ∧ BucketsHold grownBuckets (bucketed ++ [suffix]) := by
  obtain ⟨entries⟩ := buckets
  match suffix, hlow, hhigh with
  | head :: rest, hlow, hhigh =>
    obtain ⟨bucketSuffixes, hbucket, hsorted, hmembers⟩ := hhold head
    refine ⟨_, bucketAddCall_eq entries head rest bucketSuffixes hbucket (by simp at hlow; omega)
      (by simp at hhigh; omega), ?_⟩
    intro nibble
    by_cases hsame : nibble = head
    · subst hsame
      refine ⟨insertSuffixEntry rest bucketSuffixes, ?_, insertSuffixEntry_sorted rest bucketSuffixes hsorted, ?_⟩
      · simp [bucketAt, stringMapLookup_insert_same]
      · intro tail
        rw [mem_insertSuffixEntry, hmembers tail]
        simp only [List.mem_append, List.mem_singleton]
        constructor
        · rintro (rfl | ⟨other, hother, htake, hdrop⟩)
          · exact ⟨nibble :: tail, Or.inr rfl, rfl, rfl⟩
          · exact ⟨other, Or.inl hother, htake, hdrop⟩
        · rintro ⟨other, (hother | rfl), htake, hdrop⟩
          · exact Or.inr ⟨other, hother, htake, hdrop⟩
          · exact Or.inl (by simpa using hdrop.symm)
    · obtain ⟨otherSuffixes, hotherBucket, hotherSorted, hotherMembers⟩ := hhold nibble
      have hkey : nibbleText nibble ≠ nibbleText head := fun htext => hsame (nibbleText_injective _ _ htext)
      refine ⟨otherSuffixes, ?_, hotherSorted, ?_⟩
      · simpa [bucketAt, stringMapLookup_insert_other _ _ _ hkey] using hotherBucket
      · intro tail
        rw [hotherMembers tail]
        simp only [List.mem_append, List.mem_singleton]
        constructor
        · rintro ⟨other, hother, htake, hdrop⟩; exact ⟨other, Or.inl hother, htake, hdrop⟩
        · rintro ⟨other, (hother | rfl), htake, hdrop⟩
          · exact ⟨other, hother, htake, hdrop⟩
          · exact absurd (by simpa using htake.symm) hsame

theorem foldl_bucketAdd_holds :
    ∀ (suffixes : List NibbleText) (buckets : SuffixBuckets) (bucketed : List NibbleText),
      BucketsHold buckets bucketed → (∀ suffix ∈ suffixes, 2 ≤ suffix.length ∧ suffix.length ≤ 65) →
      ∃ grownBuckets, DamlLF.Builtin.foldl (fun buckets => Except.ok fun suffixToBucket =>
          bucketAddCall Bytes.«$$fHexEncodedValueDigestNibbleSuffix» buckets suffixToBucket) buckets
          (suffixes.map (fun suffix => .DigestNibbleSuffix (hexOf suffix))) = .ok grownBuckets ∧
        BucketsHold grownBuckets (bucketed ++ suffixes)
  | [], buckets, bucketed, hhold, _ => ⟨buckets, rfl, by simpa using hhold⟩
  | suffix :: rest, buckets, bucketed, hhold, hlengths => by
      have hsuffix := hlengths suffix (by simp)
      obtain ⟨grownBuckets, hadd, hgrown⟩ := bucketAddCall_holds buckets bucketed hhold suffix hsuffix.1 hsuffix.2
      obtain ⟨finalBuckets, hfold, hfinal⟩ := foldl_bucketAdd_holds rest grownBuckets (bucketed ++ [suffix]) hgrown
        (fun other hmember => hlengths other (by simp [hmember]))
      refine ⟨finalBuckets, ?_, by simpa using hfinal⟩
      simp only [List.map_cons, DamlLF.Builtin.foldl, bind, Except.bind, hadd]
      exact hfold

theorem bucketLookup_closed : Replay.«$$$$sc_consumeDigestIntoTrieNode_13»
    = .ok (fun key => .ok fun buckets => DamlLF.Builtin.genMapLookup key buckets) := rfl

theorem bucketOrEmpty_closed : Replay.«$$$$sc_consumeDigestIntoTrieNode_14»
    = .ok (fun bucket => .ok (bucket.getD (suffixSetOf []))) := by
  simp only [Replay.«$$$$sc_consumeDigestIntoTrieNode_14», DA.Optional.fromOptional, DA.Set.empty, DA.Map.empty,
    DamlLF.Builtin.genMapEmpty, DamlLF.bindM_ok, DamlLF.pureM_eq, pure_eq_ok]
  congr 1; funext bucket
  cases bucket <;> rfl

theorem foldr_mapOk_eq {α β γ : Type} (function : α → DamlLF.M β) (key : γ → α) (result : γ → β) :
    ∀ elements : List γ, (∀ element ∈ elements, function (key element) = .ok (result element)) →
      DamlLF.Builtin.foldr (fun element => Except.ok fun mapped =>
          DamlLF.bindM (function element) fun value => Except.ok (value :: mapped)) [] (elements.map key)
        = .ok (elements.map result)
  | [], _ => rfl
  | element :: rest, hall => by
      have hrest := foldr_mapOk_eq function key result rest (fun other hmember => hall other (by simp [hmember]))
      simp only [List.map_cons, DamlLF.Builtin.foldr, bind, Except.bind, hrest, hall element (by simp),
        DamlLF.bindM_ok]

theorem listsCorrespond_map {α β γ : Type} (relation : β → γ → Prop) (first : α → β) (second : α → γ) :
    ∀ elements : List α, (∀ element ∈ elements, relation (first element) (second element)) →
      ListsCorrespond relation (elements.map first) (elements.map second)
  | [], _ => trivial
  | element :: rest, hall =>
      ⟨hall element (by simp), listsCorrespond_map relation first second rest (fun other hmember => hall other (by simp [hmember]))⟩

theorem consumeDigestIntoTrieNode_refines (nodePrefix : NibbleText) (consumed : List NibbleText) (digest : NibbleText)
    (hshape : ReplayRegistry.checkTrieNodeShapeIsWellFormed nodePrefix consumed = true)
    (hsorted : SuffixesAreSorted consumed) (hconsumedFuel : consumed.length ≤ 999999)
    (hdigestBound : digest.length ≤ DamlLF.int64MaxValue) :
    ConsumeOutcomeRefines
      (generatedConsume (.DigestNibblePrefix (hexOf nodePrefix)) (suffixSetOf consumed) (.VaaDigest (hexOf digest)))
      (ReplayRegistry.consumeDigestIntoTrieNode nodePrefix consumed digest) := by
  have hshapeParts := hshape
  simp only [ReplayRegistry.checkTrieNodeShapeIsWellFormed, ReplayRegistry.maximumPrefixNibbles,
    ReplayRegistry.digestNibbleCount, Bool.and_eq_true, List.all_eq_true, beq_iff_eq] at hshapeParts
  obtain ⟨hprefix, hconsumedLengths⟩ := hshapeParts
  simp only [generatedConsume, Replay.consumeDigestIntoTrieNode, DamlLF.bindM_ok, DamlLF.pureM_eq,
    DA.Internal.Prelude.«$$c$u003e$u003e$u003d1», malformedDigestAssert_closed, uncoveredDigestAssert_closed,
    consumedDigestAssert_closed, vaaDigestWellFormed_closed, Bytes.«$$chexTextOf3», Bytes.«$$chexTextOf11»,
    textIsPrefixOf_closed, suffixParseOrAbort_closed, textLength_closed, textDrop_closed, suffixMember_closed,
    GHC.Classes.not, vaaDigestWellFormedCall_eq (hexOf digest) (by rw [length_hexOf]; exact hdigestBound),
    isLowercaseHex_hexOf, length_hexOf, Bool.true_and]
  by_cases hlength : digest.length = 64
  case neg =>
    rw [ReplayRegistry.consume_fails_on_malformed_digest _ _ _ hlength]
    simp [hlength, assertEither, ConsumeOutcomeRefines]
  have hlengthCheck : (digest.length == 64) = true := by simp [hlength]
  have hprefixLength : nodePrefix.length ≤ 63 := of_decide_eq_true hprefix
  simp only [hlengthCheck, assertEither, ite_true]
  rw [textIsPrefixOf_eq _ _ (by rw [length_hexOf]; omega)]
  simp only [explodedText_hexOf_prefix_iff]
  by_cases hcover : nodePrefix <+: digest
  case neg =>
    have huncovered : nodePrefix.isPrefixOf digest = false := by
      cases hcheck : nodePrefix.isPrefixOf digest
      · rfl
      · exact absurd (List.isPrefixOf_iff_prefix.mp hcheck) hcover
    rw [ReplayRegistry.consume_fails_on_uncovered_digest _ _ _ hlength huncovered]
    simp [hcover, ConsumeOutcomeRefines]
  obtain ⟨suffix, rfl⟩ := hcover
  have hsuffixLength : suffix.length = 64 - nodePrefix.length := by simp at hlength; omega
  have hdigestText : (hexOf (nodePrefix ++ suffix)).length ≤ 999999 := by rw [length_hexOf]; omega
  have hsuffixParse := suffixParseOrAbortCall_accepts (hexOf suffix) (isLowercaseHex_hexOf suffix)
    (by rw [length_hexOf]; omega) (by rw [length_hexOf]; omega)
  simp only [List.prefix_append, decide_true, ite_true, DamlLF.bindM_ok,
    textLength_eq (hexOf nodePrefix) (by rw [length_hexOf]; simp [DamlLF.int64MaxValue]; omega),
    textDrop_eq (nodePrefix.length : Int) _ (by omega) (by simp [DamlLF.int64MaxValue]; omega) hdigestText,
    length_hexOf, Int.toNat_natCast, ofList_drop_hexOf, List.drop_left, hsuffixParse, suffixMemberCall_eq]
  by_cases hfresh : suffix ∈ consumed
  case pos =>
    rw [ReplayRegistry.consume_fails_on_consumed_suffix _ _ _ hprefixLength hlength hfresh]
    simp [hfresh, ConsumeOutcomeRefines]
  simp only [hfresh, decide_false, ite_true, DamlLF.bindM_ok, suffixSize_eq, DamlLF.Builtin.less_int,
    Bytes.nibbleCountOfPrefix, textLength_closed,
    textLength_eq (hexOf nodePrefix) (by rw [length_hexOf]; simp [DamlLF.int64MaxValue]; omega), length_hexOf,
    DamlLF.Builtin.equal_int, Replay.replayNodeSplitThreshold, Replay.maximumPrefixNibbles, DA.Types.«$$WRight»]
  by_cases hgrow : consumed.length < ReplayRegistry.replayNodeSplitThreshold ∨
      nodePrefix.length = ReplayRegistry.maximumPrefixNibbles
  case pos =>
    rw [ReplayRegistry.consume_grows_node _ _ _ hprefixLength hlength hfresh hgrow]
    simp only [ReplayRegistry.replayNodeSplitThreshold, ReplayRegistry.maximumPrefixNibbles] at hgrow
    by_cases hsmall : (consumed.length : Int) < 128
    · simp only [hsmall, decide_true, DamlLF.bindM_ok]
      simp only [DamlLF.pureM_eq, DamlLF.bindM_ok, suffixInsert_closed, suffixInsertCall_eq]
      refine ⟨_, rfl, rfl, insertSuffixEntry suffix consumed, rfl, insertSuffixEntry_sorted suffix consumed hsorted, ?_⟩
      intro candidate
      rw [mem_insertSuffixEntry, List.mem_cons]
    · have hmaximum : (nodePrefix.length : Int) = 63 := by omega
      simp only [hsmall, decide_false, hmaximum, decide_true, DamlLF.bindM_ok]
      simp only [DamlLF.pureM_eq, DamlLF.bindM_ok, suffixInsert_closed, suffixInsertCall_eq]
      refine ⟨_, rfl, rfl, insertSuffixEntry suffix consumed, rfl, insertSuffixEntry_sorted suffix consumed hsorted, ?_⟩
      intro candidate
      rw [mem_insertSuffixEntry, List.mem_cons]
  simp only [ReplayRegistry.replayNodeSplitThreshold, ReplayRegistry.maximumPrefixNibbles, not_or] at hgrow
  have hsmall : ¬ (consumed.length : Int) < 128 := by omega
  have hmaximum : ¬ (nodePrefix.length : Int) = 63 := by omega
  simp only [hsmall, decide_false, hmaximum, DamlLF.bindM_ok, DamlLF.pureM_eq, bucketAdd_closed,
    DA.Internal.Prelude.foldl, DA.Map.empty, DamlLF.Builtin.genMapEmpty, suffixToList_eq consumed hconsumedFuel]
  have hsuffixShort : 2 ≤ suffix.length := by omega
  obtain ⟨foldedBuckets, hfold, hfoldedHold⟩ := foldl_bucketAdd_holds consumed ⟨[]⟩ [] bucketsHold_empty
    (fun consumedSuffix hmember => by have := (hconsumedLengths consumedSuffix hmember).2; omega)
  obtain ⟨bucketsByNibble, hadd, hbucketsHold⟩ :=
    bucketAddCall_holds foldedBuckets ([] ++ consumed) hfoldedHold suffix hsuffixShort (by omega)
  simp only [pure_eq_ok, DamlLF.bindM_ok, hfold, hadd, GHC.Base.map, GHC.Base.foldr, DamlLF.pureM_eq,
    Replay.«$$$$sc_consumeDigestIntoTrieNode_15», hexDigitTexts_eq, prefixParseOrAbort_closed,
    DamlLF.Builtin.appendText, bucketOrEmpty_closed, bucketLookup_closed, DamlLF.Builtin.genMapLookup,
    genMapLookupEntries_string]
  have hshortPrefix : nodePrefix.length ≤ 62 := by omega
  have hchildren := foldr_mapOk_eq
    (fun hexDigit => DamlLF.bindM (prefixParseOrAbortCall (hexOf nodePrefix ++ hexDigit)) fun childPrefix =>
      Except.ok (⟨childPrefix, (stringMapLookup hexDigit bucketsByNibble.entries).getD (suffixSetOf [])⟩ :
        Replay.TrieNodeContent))
    nibbleText
    (fun nibble => (⟨.DigestNibblePrefix (hexOf (nodePrefix ++ [nibble])), bucketAt bucketsByNibble nibble⟩ :
        Replay.TrieNodeContent))
    ReplayRegistry.hexDigitNibbles (fun nibble _ => by
      have hchildPrefix := prefixParseOrAbortCall_accepts (hexOf (nodePrefix ++ [nibble]))
        (isLowercaseHex_hexOf _) (by rw [length_hexOf]; simp; omega)
      rw [hexOf_append, hexOf_singleton] at hchildPrefix
      simp only [hchildPrefix, DamlLF.bindM_ok, bucketAt, hexOf_append, hexOf_singleton])
  have hcoverParse := prefixParseOrAbortCall_accepts (hexOf (nodePrefix ++ suffix.take 1))
    (isLowercaseHex_hexOf _) (by rw [length_hexOf]; simp; omega)
  rw [hexOf_append] at hcoverParse
  simp only [hchildren, DamlLF.bindM_ok, Replay.«$$$$sc_consumeDigestIntoTrieNode_16», textTake_closed,
    Bytes.«$$chexTextOf12», textTake_eq 1 (hexOf suffix) (by decide) (by decide) (by rw [length_hexOf]; omega),
    ofList_take_hexOf, Int.toNat_one, hcoverParse, DamlLF.pureM_eq]
  obtain ⟨handBuckets, hhandMembers, _, hhandSplit⟩ := ReplayRegistry.consume_splits_node nodePrefix consumed suffix
    hprefixLength hlength hfresh (fun consumedSuffix hmember => (hconsumedLengths consumedSuffix hmember).2)
    (by simp only [ReplayRegistry.replayNodeSplitThreshold, ReplayRegistry.maximumPrefixNibbles]; omega)
  rw [hhandSplit]
  refine ⟨_, by rw [hexOf_append], ?_⟩
  apply listsCorrespond_map
  intro nibble _
  refine ⟨rfl, ?_⟩
  obtain ⟨bucketSuffixes, hbucket, hbucketSorted, hbucketMembers⟩ := hbucketsHold nibble
  refine ⟨bucketSuffixes, hbucket, hbucketSorted, fun tail => ?_⟩
  rw [hbucketMembers tail, hhandMembers]
  simp only [List.nil_append, List.mem_append, List.mem_cons, List.not_mem_nil, or_false]
  constructor
  · rintro ⟨bucketed, hmember | rfl, htake, hdrop⟩
    · exact ⟨bucketed, Or.inr hmember, htake, hdrop⟩
    · exact ⟨_, Or.inl rfl, htake, hdrop⟩
  · rintro ⟨bucketed, rfl | hmember, htake, hdrop⟩
    · exact ⟨_, Or.inr rfl, htake, hdrop⟩
    · exact ⟨bucketed, Or.inl hmember, htake, hdrop⟩


/-- A digest text that is not 64 lowercase hex characters gets the malformed-digest `Left`, for each node. -/
theorem generatedConsume_rejects_malformed_digest_text (nodePrefix : Bytes.DigestNibblePrefix)
    (consumed : DA.Set.Types.Set Bytes.DigestNibbleSuffix) (digestText : String)
    (hdigestBound : digestText.length ≤ DamlLF.int64MaxValue)
    (hmalformed : (isLowercaseHex digestText && digestText.length == 64) = false) :
    generatedConsume nodePrefix consumed (.VaaDigest digestText) = .ok (.Left "digest is not a well-formed VaaDigest") := by
  obtain ⟨prefixText⟩ := nodePrefix
  simp only [generatedConsume, Replay.consumeDigestIntoTrieNode, DamlLF.bindM_ok, DamlLF.pureM_eq,
    DA.Internal.Prelude.«$$c$u003e$u003e$u003d1», malformedDigestAssert_closed, vaaDigestWellFormed_closed,
    vaaDigestWellFormedCall_eq digestText hdigestBound, hmalformed, assertEither, Bool.false_eq_true, ite_false]

/-- Each well-formed digest text is the image of a 64-nibble digest under `hexOf`. -/
theorem exists_digest_of_wellFormed_digest_text (digestText : String)
    (hwellFormed : (isLowercaseHex digestText && digestText.length == 64) = true) :
    ∃ digest : NibbleText, digestText = hexOf digest ∧ digest.length = 64 := by
  simp only [Bool.and_eq_true, beq_iff_eq] at hwellFormed
  obtain ⟨digest, rfl⟩ := exists_hexOf_of_isLowercaseHex digestText hwellFormed.1
  exact ⟨digest, rfl, by simpa [length_hexOf] using hwellFormed.2⟩


theorem listsCorrespond_length_eq {α β : Type} (relation : α → β → Prop) :
    ∀ (firsts : List α) (seconds : List β), ListsCorrespond relation firsts seconds → firsts.length = seconds.length
  | [], [], _ => rfl
  | _ :: firstRest, _ :: secondRest, hcorrespond => by
      simp [listsCorrespond_length_eq relation firstRest secondRest hcorrespond.2]
  | [], _ :: _, hcorrespond => hcorrespond.elim
  | _ :: _, [], hcorrespond => hcorrespond.elim

theorem listsCorrespond_exists_of_mem {α β : Type} (relation : α → β → Prop) :
    ∀ (firsts : List α) (seconds : List β), ListsCorrespond relation firsts seconds →
      ∀ second ∈ seconds, ∃ first ∈ firsts, relation first second
  | [], [], _ => by simp
  | first :: firstRest, second :: secondRest, hcorrespond => by
      intro candidate hmember
      rcases List.mem_cons.mp hmember with rfl | hrest
      · exact ⟨first, by simp, hcorrespond.1⟩
      · obtain ⟨other, hother, hrelation⟩ :=
          listsCorrespond_exists_of_mem relation firstRest secondRest hcorrespond.2 candidate hrest
        exact ⟨other, by simp [hother], hrelation⟩
  | [], _ :: _, hcorrespond => hcorrespond.elim
  | _ :: _, [], hcorrespond => hcorrespond.elim

/-- A hand split of a well-shaped node yields 16 children, one of which has the covering prefix. -/
theorem hand_split_has_16_children_and_cover (nodePrefix : NibbleText) (consumed : List NibbleText)
    (digest : NibbleText) (hshape : ReplayRegistry.checkTrieNodeShapeIsWellFormed nodePrefix consumed = true)
    (childNodes : List ReplayRegistry.TrieNodeContent) (coveringChildPrefix : NibbleText)
    (hhand : ReplayRegistry.consumeDigestIntoTrieNode nodePrefix consumed digest
      = .ok (.trieNodeSplits childNodes coveringChildPrefix)) :
    childNodes.length = 16 ∧ ∃ child ∈ childNodes, child.nodePrefix = coveringChildPrefix := by
  have hshapeParts := hshape
  simp only [ReplayRegistry.checkTrieNodeShapeIsWellFormed, ReplayRegistry.maximumPrefixNibbles,
    ReplayRegistry.digestNibbleCount, Bool.and_eq_true, List.all_eq_true, beq_iff_eq] at hshapeParts
  obtain ⟨hprefix, hconsumedLengths⟩ := hshapeParts
  have hprefixLength : nodePrefix.length ≤ 63 := of_decide_eq_true hprefix
  by_cases hlength : digest.length = 64
  case neg =>
    rw [ReplayRegistry.consume_fails_on_malformed_digest _ _ _ hlength] at hhand; cases hhand
  by_cases hcover : nodePrefix.isPrefixOf digest = true
  case neg =>
    rw [ReplayRegistry.consume_fails_on_uncovered_digest _ _ _ hlength (Bool.eq_false_iff.2 hcover)] at hhand
    cases hhand
  obtain ⟨suffix, rfl⟩ := (ReplayRegistry.isPrefixOf_eq_true_iff_exists_rest _ _).1 hcover
  have hsuffixLength : suffix.length = 64 - nodePrefix.length := by simp at hlength; omega
  by_cases hfresh : suffix ∈ consumed
  case pos =>
    rw [ReplayRegistry.consume_fails_on_consumed_suffix _ _ _ hprefixLength hlength hfresh] at hhand; cases hhand
  by_cases hgrow : consumed.length < ReplayRegistry.replayNodeSplitThreshold ∨
      nodePrefix.length = ReplayRegistry.maximumPrefixNibbles
  case pos =>
    rw [ReplayRegistry.consume_grows_node _ _ _ hprefixLength hlength hfresh hgrow] at hhand; cases hhand
  obtain ⟨bucketsByNibble, _, _, hsplit⟩ := ReplayRegistry.consume_splits_node nodePrefix consumed suffix
    hprefixLength hlength hfresh (fun consumedSuffix hmember => (hconsumedLengths consumedSuffix hmember).2) hgrow
  rw [hsplit] at hhand
  cases hhand
  refine ⟨by simp [ReplayRegistry.splitChildNodes, ReplayRegistry.hexDigitNibbles], ?_⟩
  match suffix, hsuffixLength with
  | [], hemptyLength => simp at hemptyLength; omega
  | nibble :: _, _ =>
    exact ⟨_, List.mem_map.mpr ⟨nibble, List.mem_finRange nibble, rfl⟩, by simp⟩

/-- A generated split yields 16 children, one of which has the covering prefix: the two pure checks of
`createTrieConsumeResult` hold. -/
theorem generated_split_has_16_children_and_cover (nodePrefix : NibbleText)
    (consumed : List NibbleText) (digest : NibbleText)
    (hshape : ReplayRegistry.checkTrieNodeShapeIsWellFormed nodePrefix consumed = true)
    (hsorted : SuffixesAreSorted consumed) (hconsumedFuel : consumed.length ≤ 999999)
    (hdigestBound : digest.length ≤ DamlLF.int64MaxValue)
    (children : List Replay.TrieNodeContent) (coveringChildPrefix : Bytes.DigestNibblePrefix)
    (hsplit : generatedConsume (.DigestNibblePrefix (hexOf nodePrefix)) (suffixSetOf consumed)
      (.VaaDigest (hexOf digest)) = .ok (.Right (.«TrieNodeSplits'» ⟨children, coveringChildPrefix⟩))) :
    children.length = 16 ∧ ∃ child ∈ children, child.«prefix» = coveringChildPrefix := by
  have hrefines := consumeDigestIntoTrieNode_refines nodePrefix consumed digest hshape hsorted hconsumedFuel hdigestBound
  rw [hsplit] at hrefines
  cases hhand : ReplayRegistry.consumeDigestIntoTrieNode nodePrefix consumed digest with
  | error failure =>
    rw [hhand] at hrefines
    cases failure <;> simp [ConsumeOutcomeRefines, IsGeneralErrorFailure] at hrefines
  | ok handResult =>
    rw [hhand] at hrefines
    cases handResult with
    | trieNodeGrows grownNode => simp [ConsumeOutcomeRefines] at hrefines
    | trieNodeSplits childNodes handCoveringPrefix =>
      obtain ⟨generatedChildren, hgenerated, hcorrespond⟩ := hrefines
      simp only [Except.ok.injEq, DA.Types.Either.Right.injEq, Replay.TrieConsumeResult.«TrieNodeSplits'».injEq,
        Replay.TrieConsumeResult.TrieNodeSplits.mk.injEq] at hgenerated
      obtain ⟨rfl, rfl⟩ := hgenerated
      obtain ⟨hcount, handChild, hhandChild, hhandPrefix⟩ :=
        hand_split_has_16_children_and_cover nodePrefix consumed digest hshape childNodes
          handCoveringPrefix hhand
      refine ⟨by rw [listsCorrespond_length_eq _ _ _ hcorrespond, hcount], ?_⟩
      obtain ⟨child, hchild, hrepresents⟩ :=
        listsCorrespond_exists_of_mem _ _ _ hcorrespond handChild hhandChild
      exact ⟨child, hchild, by rw [hrepresents.1, hhandPrefix]⟩
end Refinement
