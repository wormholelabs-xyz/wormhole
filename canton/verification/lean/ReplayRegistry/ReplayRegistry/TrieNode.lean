/-
Node-level facts about `consumeDigestIntoTrieNode` and `createTrieConsumeResult` (Replay.daml).
-/
import ReplayRegistry.Trie

namespace ReplayRegistry

/-- Template `ensure` shape plus the `DA.Set` representation invariant. -/
def TrieNodeIsWellFormed (node : TrieNodeContent) : Prop :=
  checkTrieNodeShapeIsWellFormed node.nodePrefix node.consumed = true ∧ node.consumed.Nodup

/-- The node prefix is a prefix of the digest. -/
def nodeCoversDigest (node : TrieNodeContent) (digest : NibbleText) : Bool :=
  node.nodePrefix.isPrefixOf digest

/-- The node records `digest` as `nodePrefix ++ suffix` for a consumed suffix. -/
def TrieNodeRecordsDigest (node : TrieNodeContent) (digest : NibbleText) : Prop :=
  ∃ suffix ∈ node.consumed, digest = node.nodePrefix ++ suffix

theorem except_ok_bind {ε α β : Type} (value : α) (continuation : α → Except ε β) :
    (Except.ok value >>= continuation) = continuation value := rfl

theorem except_throw_bind {ε α β : Type} (failure : ε) (continuation : α → Except ε β) :
    ((throw failure : Except ε α) >>= continuation) = throw failure := rfl

theorem except_error_bind {ε α β : Type} (failure : ε) (continuation : α → Except ε β) :
    (Except.error failure >>= continuation) = Except.error failure := rfl

theorem except_throw_eq_error {ε α : Type} (failure : ε) : (throw failure : Except ε α) = .error failure := rfl

theorem isPrefixOf_eq_true_iff_exists_rest (nodePrefix digest : NibbleText) :
    nodePrefix.isPrefixOf digest = true ↔ ∃ rest, digest = nodePrefix ++ rest := by
  rw [List.isPrefixOf_iff_prefix]
  constructor
  · rintro ⟨rest, h⟩; exact ⟨rest, h.symm⟩
  · rintro ⟨rest, h⟩; exact ⟨rest, h.symm⟩

theorem isPrefixOf_append_singleton_append_cons (nodePrefix rest : NibbleText) (nibble firstNibble : Nibble) :
    (nodePrefix ++ [nibble]).isPrefixOf (nodePrefix ++ firstNibble :: rest) = decide (nibble = firstNibble) := by
  induction nodePrefix with
  | nil => by_cases h : nibble = firstNibble <;> simp [List.isPrefixOf, h]
  | cons head tail ih => simp [ih]

theorem hexDigitNibbles_countP_eq_one (target : Nibble) :
    hexDigitNibbles.countP (fun nibble => decide (nibble = target)) = 1 := by
  revert target; decide

theorem mem_setInsert_iff {α : Type} [DecidableEq α] (element candidate : α) (set : List α) :
    candidate ∈ setInsert element set ↔ candidate = element ∨ candidate ∈ set := by
  unfold setInsert
  by_cases h : element ∈ set
  · simp only [h, ite_true]
    constructor
    · exact Or.inr
    · rintro (rfl | hmem) <;> assumption
  · simp [h]

theorem nodup_setInsert {α : Type} [DecidableEq α] (element : α) (set : List α) (hset : set.Nodup) :
    (setInsert element set).Nodup := by
  unfold setInsert
  by_cases h : element ∈ set
  · simp [h, hset]
  · simp [h, hset]

theorem parseDigestNibbleSuffix_of_length (nibbles : NibbleText)
    (hlow : 1 ≤ nibbles.length) (hhigh : nibbles.length ≤ 64) :
    parseDigestNibbleSuffix nibbles = .ok nibbles := by
  simp [parseDigestNibbleSuffix, digestNibbleCount, hlow, hhigh]

theorem parseDigestNibblePrefix_of_length (nibbles : NibbleText) (hhigh : nibbles.length ≤ 63) :
    parseDigestNibblePrefix nibbles = .ok nibbles := by
  simp [parseDigestNibblePrefix, maximumPrefixNibbles, hhigh]

theorem wellFormed_prefix_length_le {node : TrieNodeContent} (hwf : TrieNodeIsWellFormed node) :
    node.nodePrefix.length ≤ 63 := by
  have h := hwf.1
  simp only [checkTrieNodeShapeIsWellFormed, maximumPrefixNibbles, Bool.and_eq_true] at h
  exact of_decide_eq_true h.1

theorem wellFormed_suffix_length {node : TrieNodeContent} (hwf : TrieNodeIsWellFormed node)
    (suffix : NibbleText) (hmem : suffix ∈ node.consumed) :
    suffix.length = 64 - node.nodePrefix.length := by
  have h := hwf.1
  simp only [checkTrieNodeShapeIsWellFormed, maximumPrefixNibbles, digestNibbleCount, Bool.and_eq_true,
    List.all_eq_true, beq_iff_eq] at h
  exact (h.2 suffix hmem).2

theorem wellFormed_of_shape (node : TrieNodeContent) (hprefix : node.nodePrefix.length ≤ 63)
    (hsuffix : ∀ suffix ∈ node.consumed, suffix.length = 64 - node.nodePrefix.length)
    (hnodup : node.consumed.Nodup) : TrieNodeIsWellFormed node := by
  refine ⟨?_, hnodup⟩
  simp only [checkTrieNodeShapeIsWellFormed, maximumPrefixNibbles, digestNibbleCount, Bool.and_eq_true,
    List.all_eq_true, beq_iff_eq]
  refine ⟨decide_eq_true hprefix, fun suffix hmem => ?_⟩
  have := hsuffix suffix hmem
  refine ⟨decide_eq_true ⟨?_, ?_⟩, this⟩ <;> omega

/-! ### Failure cases of `consumeDigestIntoTrieNode`, in check order -/

theorem consume_fails_on_malformed_digest (nodePrefix : NibbleText) (consumed : List NibbleText)
    (digest : NibbleText) (hlength : digest.length ≠ 64) :
    consumeDigestIntoTrieNode nodePrefix consumed digest = .error .digestIsMalformed := by
  simp [consumeDigestIntoTrieNode, checkVaaDigestIsWellFormed, digestNibbleCount, hlength]
  rfl

theorem consume_fails_on_uncovered_digest (nodePrefix : NibbleText) (consumed : List NibbleText)
    (digest : NibbleText) (hlength : digest.length = 64) (huncovered : nodePrefix.isPrefixOf digest = false) :
    consumeDigestIntoTrieNode nodePrefix consumed digest = .error .nodeDoesNotCoverDigest := by
  simp [consumeDigestIntoTrieNode, checkVaaDigestIsWellFormed, digestNibbleCount, hlength, huncovered]
  rfl

theorem consume_fails_on_consumed_suffix (nodePrefix : NibbleText) (consumed : List NibbleText)
    (suffix : NibbleText) (hprefix : nodePrefix.length ≤ 63) (hlength : (nodePrefix ++ suffix).length = 64)
    (hconsumed : suffix ∈ consumed) :
    consumeDigestIntoTrieNode nodePrefix consumed (nodePrefix ++ suffix) = .error .digestAlreadyConsumed := by
  have hsuffixLength : suffix.length = 64 - nodePrefix.length := by simp at hlength; omega
  have hcovers : nodePrefix.isPrefixOf (nodePrefix ++ suffix) = true :=
    (isPrefixOf_eq_true_iff_exists_rest _ _).2 ⟨suffix, rfl⟩
  have hparse : parseDigestNibbleSuffix suffix = .ok suffix :=
    parseDigestNibbleSuffix_of_length suffix (by omega) (by omega)
  simp only [consumeDigestIntoTrieNode, checkVaaDigestIsWellFormed, digestNibbleCount, hlength, hcovers,
    List.drop_left, hparse, except_ok_bind]
  simp [hconsumed, except_throw_eq_error, except_error_bind]

/-! ### Success cases -/

theorem consume_grows_node (nodePrefix : NibbleText) (consumed : List NibbleText) (suffix : NibbleText)
    (hprefix : nodePrefix.length ≤ 63) (hlength : (nodePrefix ++ suffix).length = 64)
    (hfresh : suffix ∉ consumed)
    (hgrow : consumed.length < replayNodeSplitThreshold ∨ nodePrefix.length = maximumPrefixNibbles) :
    consumeDigestIntoTrieNode nodePrefix consumed (nodePrefix ++ suffix)
      = .ok (.trieNodeGrows { nodePrefix := nodePrefix, consumed := suffix :: consumed }) := by
  have hsuffixLength : suffix.length = 64 - nodePrefix.length := by simp at hlength; omega
  have hcovers : nodePrefix.isPrefixOf (nodePrefix ++ suffix) = true :=
    (isPrefixOf_eq_true_iff_exists_rest _ _).2 ⟨suffix, rfl⟩
  have hparse : parseDigestNibbleSuffix suffix = .ok suffix :=
    parseDigestNibbleSuffix_of_length suffix (by omega) (by omega)
  have hgrowBool : (decide (consumed.length < replayNodeSplitThreshold)
      || nodePrefix.length == maximumPrefixNibbles) = true := by
    rcases hgrow with h | h <;> simp [h]
  simp only [consumeDigestIntoTrieNode, checkVaaDigestIsWellFormed, digestNibbleCount, hlength, hcovers,
    List.drop_left, hparse, except_ok_bind]
  simp [setInsert, hfresh, hgrowBool]
  rfl

theorem addSuffixToNibbleBucket_ok (buckets : NibbleBuckets) (suffixToBucket : NibbleText)
    (hlow : 2 ≤ suffixToBucket.length) (hhigh : suffixToBucket.length ≤ 65) :
    addSuffixToNibbleBucket buckets suffixToBucket
      = .ok (fun key => if key = suffixToBucket.take 1
                          then setInsert (suffixToBucket.drop 1) (buckets key) else buckets key) := by
  have hparse : parseDigestNibbleSuffix (suffixToBucket.drop 1) = .ok (suffixToBucket.drop 1) :=
    parseDigestNibbleSuffix_of_length _ (by simp; omega) (by simp; omega)
  simp only [addSuffixToNibbleBucket, hparse]
  rfl

/-- Members and representation invariant of the buckets after the split fold. -/
theorem foldlM_addSuffixToNibbleBucket_ok (suffixes : List NibbleText) :
    ∀ (initialBuckets : NibbleBuckets),
      (∀ suffix ∈ suffixes, 2 ≤ suffix.length ∧ suffix.length ≤ 65) →
      ∃ buckets, suffixes.foldlM addSuffixToNibbleBucket initialBuckets = .ok buckets ∧
        (∀ key tail, tail ∈ buckets key ↔
            tail ∈ initialBuckets key ∨ ∃ suffix ∈ suffixes, suffix.take 1 = key ∧ suffix.drop 1 = tail) ∧
        ((∀ key, (initialBuckets key).Nodup) → ∀ key, (buckets key).Nodup) := by
  induction suffixes with
  | nil =>
    intro initialBuckets _
    exact ⟨initialBuckets, rfl, by simp, fun h => h⟩
  | cons head rest ih =>
    intro initialBuckets hlengths
    have hhead := hlengths head (by simp)
    obtain ⟨buckets, hfold, hmembers, hnodup⟩ :=
      ih (fun key => if key = head.take 1 then setInsert (head.drop 1) (initialBuckets key) else initialBuckets key)
        (fun suffix hmem => hlengths suffix (by simp [hmem]))
    refine ⟨buckets, ?_, ?_, ?_⟩
    · rw [List.foldlM_cons, addSuffixToNibbleBucket_ok _ _ hhead.1 hhead.2]
      exact hfold
    · intro key tail
      rw [hmembers key tail]
      by_cases hkey : key = head.take 1
      · subst hkey
        simp only [ite_true, mem_setInsert_iff, List.mem_cons]
        constructor
        · rintro ((h | h) | ⟨suffix, hmem, htake, hdrop⟩)
          · exact Or.inr ⟨head, Or.inl rfl, rfl, h.symm⟩
          · exact Or.inl h
          · exact Or.inr ⟨suffix, Or.inr hmem, htake, hdrop⟩
        · rintro (h | ⟨suffix, (rfl | hmem), htake, hdrop⟩)
          · exact Or.inl (Or.inr h)
          · exact Or.inl (Or.inl hdrop.symm)
          · exact Or.inr ⟨suffix, hmem, htake, hdrop⟩
      · simp only [hkey, ite_false, List.mem_cons]
        constructor
        · rintro (h | ⟨suffix, hmem, htake, hdrop⟩)
          · exact Or.inl h
          · exact Or.inr ⟨suffix, Or.inr hmem, htake, hdrop⟩
        · rintro (h | ⟨suffix, (rfl | hmem), htake, hdrop⟩)
          · exact Or.inl h
          · exact absurd htake.symm hkey
          · exact Or.inr ⟨suffix, hmem, htake, hdrop⟩
    · intro hinitial
      apply hnodup
      intro key
      by_cases hkey : key = head.take 1
      · simp only [hkey, ite_true]; exact nodup_setInsert _ _ (hinitial _)
      · simp only [hkey, ite_false]; exact hinitial key

theorem mapM_except_ok_of_forall {α β ε : Type} (function : α → Except ε β) (result : α → β) :
    ∀ (elements : List α), (∀ element ∈ elements, function element = .ok (result element)) →
      elements.mapM function = .ok (elements.map result) := by
  intro elements
  induction elements with
  | nil => intro _; rfl
  | cons head rest ih =>
    intro hall
    rw [List.mapM_cons, hall head (by simp), except_ok_bind, ih (fun element hmem => hall element (by simp [hmem]))]
    rfl

/-- The 16 children of a split of node `nodePrefix` with buckets `bucketsByNibble`. -/
def splitChildNodes (nodePrefix : NibbleText) (bucketsByNibble : NibbleBuckets) : List TrieNodeContent :=
  hexDigitNibbles.map (fun nibble => { nodePrefix := nodePrefix ++ [nibble], consumed := bucketsByNibble [nibble] })

theorem consume_splits_node (nodePrefix : NibbleText) (consumed : List NibbleText) (suffix : NibbleText)
    (hprefix : nodePrefix.length ≤ 63) (hlength : (nodePrefix ++ suffix).length = 64)
    (hfresh : suffix ∉ consumed)
    (hconsumedLengths : ∀ consumedSuffix ∈ consumed, consumedSuffix.length = 64 - nodePrefix.length)
    (hsplit : ¬ (consumed.length < replayNodeSplitThreshold ∨ nodePrefix.length = maximumPrefixNibbles)) :
    ∃ bucketsByNibble,
      (∀ key tail, tail ∈ bucketsByNibble key ↔
          ∃ bucketed ∈ suffix :: consumed, bucketed.take 1 = key ∧ bucketed.drop 1 = tail) ∧
      (∀ key, (bucketsByNibble key).Nodup) ∧
      consumeDigestIntoTrieNode nodePrefix consumed (nodePrefix ++ suffix)
        = .ok (.trieNodeSplits (splitChildNodes nodePrefix bucketsByNibble) (nodePrefix ++ suffix.take 1)) := by
  simp only [maximumPrefixNibbles, not_or] at hsplit
  have hdepth : nodePrefix.length ≤ 62 := by omega
  have hsuffixLength : suffix.length = 64 - nodePrefix.length := by simp at hlength; omega
  have hcovers : nodePrefix.isPrefixOf (nodePrefix ++ suffix) = true :=
    (isPrefixOf_eq_true_iff_exists_rest _ _).2 ⟨suffix, rfl⟩
  have hparse : parseDigestNibbleSuffix suffix = .ok suffix :=
    parseDigestNibbleSuffix_of_length suffix (by omega) (by omega)
  have hsplitBool : (decide (consumed.length < replayNodeSplitThreshold)
      || nodePrefix.length == maximumPrefixNibbles) = false := by
    simp [maximumPrefixNibbles]; omega
  obtain ⟨bucketsWithoutSuffix, hfold, hmembers, hnodup⟩ :=
    foldlM_addSuffixToNibbleBucket_ok consumed emptyNibbleBuckets
      (fun consumedSuffix hmem => by have := hconsumedLengths consumedSuffix hmem; omega)
  have hadd := addSuffixToNibbleBucket_ok bucketsWithoutSuffix suffix (by omega) (by omega)
  let bucketsByNibble : NibbleBuckets := fun key =>
    if key = suffix.take 1 then setInsert (suffix.drop 1) (bucketsWithoutSuffix key) else bucketsWithoutSuffix key
  have hchildren : hexDigitNibbles.mapM (childNodeOf nodePrefix bucketsByNibble)
      = .ok (splitChildNodes nodePrefix bucketsByNibble) := by
    apply mapM_except_ok_of_forall
    intro nibble _
    simp only [childNodeOf, parseDigestNibblePrefix_of_length (nodePrefix ++ [nibble]) (by simp; omega)]
    rfl
  have hcovering : parseDigestNibblePrefix (nodePrefix ++ suffix.take 1) = .ok (nodePrefix ++ suffix.take 1) :=
    parseDigestNibblePrefix_of_length _ (by simp; omega)
  refine ⟨bucketsByNibble, ?_, ?_, ?_⟩
  · intro key tail
    simp only [bucketsByNibble]
    by_cases hkey : key = suffix.take 1
    · simp only [hkey, ite_true, mem_setInsert_iff, hmembers, emptyNibbleBuckets, List.not_mem_nil, false_or,
        List.mem_cons]
      constructor
      · rintro (h | ⟨bucketed, hmem, htake, hdrop⟩)
        · exact ⟨suffix, Or.inl rfl, rfl, h.symm⟩
        · exact ⟨bucketed, Or.inr hmem, htake, hdrop⟩
      · rintro ⟨bucketed, (rfl | hmem), htake, hdrop⟩
        · exact Or.inl hdrop.symm
        · exact Or.inr ⟨bucketed, hmem, htake, hdrop⟩
    · simp only [hkey, ite_false, hmembers, emptyNibbleBuckets, List.not_mem_nil, false_or, List.mem_cons]
      constructor
      · rintro ⟨bucketed, hmem, htake, hdrop⟩
        exact ⟨bucketed, Or.inr hmem, htake, hdrop⟩
      · rintro ⟨bucketed, (rfl | hmem), htake, hdrop⟩
        · exact absurd htake.symm hkey
        · exact ⟨bucketed, hmem, htake, hdrop⟩
  · intro key
    have hbase : ∀ key, (bucketsWithoutSuffix key).Nodup := hnodup (fun _ => List.nodup_nil)
    simp only [bucketsByNibble]
    by_cases hkey : key = suffix.take 1
    · simp only [hkey, ite_true]; exact nodup_setInsert _ _ (hbase _)
    · simp only [hkey, ite_false]; exact hbase key
  · simp only [consumeDigestIntoTrieNode, checkVaaDigestIsWellFormed, digestNibbleCount, hlength, hcovers,
      List.drop_left, hparse, except_ok_bind]
    simp only [hfresh, decide_false, Bool.not_true, Bool.false_eq_true, ite_false]
    simp only [hfold, hadd, except_ok_bind]
    simp only [bucketsByNibble] at hchildren
    rw [hchildren]
    simp only [except_ok_bind, hcovering]
    simp [hsplitBool, bucketsByNibble]
    rfl

end ReplayRegistry
