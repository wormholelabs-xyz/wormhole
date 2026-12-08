/-
The full outcome of one `ConsumeDigest` / `ConsumeGuardianGovernanceDigest` exercise (Replay.daml),
for a well-formed node: which inputs fail, and what a success creates.
-/
import ReplayRegistry.TrieNode

namespace ReplayRegistry

/-- Number of nodes of `trie` whose prefix is a prefix of `digest`. -/
def coveringNodeCount (trie : List TrieNodeContent) (digest : NibbleText) : Nat :=
  trie.countP (fun node => nodeCoversDigest node digest)

/-- A list of active nodes records `digest`. -/
def TrieRecordsDigest (trie : List TrieNodeContent) (digest : NibbleText) : Prop :=
  ∃ node ∈ trie, TrieNodeRecordsDigest node digest

/-- What a successful exercise on `exercisedNode` creates and returns. -/
structure ConsumeOutcomeIsSound (exercisedNode : TrieNodeContent) (digest : NibbleText)
    (createdNodes : List TrieNodeContent) (returnedNode : TrieNodeContent) : Prop where
  createdNodesAreWellFormed : ∀ node ∈ createdNodes, TrieNodeIsWellFormed node
  createdNodesCoverTheExercisedSubspace : ∀ otherDigest : NibbleText, otherDigest.length = 64 →
    coveringNodeCount createdNodes otherDigest = if nodeCoversDigest exercisedNode otherDigest then 1 else 0
  createdNodesRecordExactlyOneMoreDigest : ∀ otherDigest : NibbleText,
    TrieRecordsDigest createdNodes otherDigest ↔ TrieNodeRecordsDigest exercisedNode otherDigest ∨ otherDigest = digest
  returnedNodeIsCreated : returnedNode ∈ createdNodes
  returnedNodeRecordsDigest : TrieNodeRecordsDigest returnedNode digest

theorem createTrieNode_of_wellFormed (node : TrieNodeContent) (hwf : TrieNodeIsWellFormed node) :
    createTrieNode true node = .ok node := by
  simp [createTrieNode, hwf.1]

theorem trieNodeRecordsDigest_iff_check (node : TrieNodeContent) (hwf : TrieNodeIsWellFormed node)
    (digest : NibbleText) (hlength : digest.length = 64) :
    TrieNodeRecordsDigest node digest ↔ checkTrieNodeRecordsDigest node.nodePrefix node.consumed digest = .ok true := by
  have hprefix := wellFormed_prefix_length_le hwf
  unfold checkTrieNodeRecordsDigest
  by_cases hcovers : node.nodePrefix.isPrefixOf digest = true
  · obtain ⟨rest, rfl⟩ := (isPrefixOf_eq_true_iff_exists_rest _ _).1 hcovers
    have hrest : rest.length = 64 - node.nodePrefix.length := by simp at hlength; omega
    simp only [hcovers, ite_true, List.drop_left,
      parseDigestNibbleSuffix_of_length rest (by omega) (by omega), except_ok_bind]
    constructor
    · rintro ⟨suffix, hmem, heq⟩
      have : rest = suffix := List.append_cancel_left heq
      subst this
      simp [hmem]; rfl
    · intro h
      refine ⟨rest, ?_, rfl⟩
      have h' : decide (rest ∈ node.consumed) = true := by
        cases hd : decide (rest ∈ node.consumed)
        · rw [hd] at h; cases h
        · rfl
      exact of_decide_eq_true h'
  · simp only [Bool.not_eq_true] at hcovers
    simp only [hcovers, Bool.false_eq_true, ite_false]
    constructor
    · rintro ⟨suffix, _, heq⟩
      have : node.nodePrefix.isPrefixOf digest = true := (isPrefixOf_eq_true_iff_exists_rest _ _).2 ⟨suffix, heq⟩
      rw [hcovers] at this; cases this
    · intro h; cases h

theorem coveringNodeCount_splitChildNodes (nodePrefix : NibbleText) (bucketsByNibble : NibbleBuckets)
    (hdepth : nodePrefix.length ≤ 62) (digest : NibbleText) (hlength : digest.length = 64) :
    coveringNodeCount (splitChildNodes nodePrefix bucketsByNibble) digest
      = if nodePrefix.isPrefixOf digest then 1 else 0 := by
  unfold coveringNodeCount splitChildNodes nodeCoversDigest
  rw [List.countP_map]
  by_cases hcovers : nodePrefix.isPrefixOf digest = true
  · obtain ⟨rest, rfl⟩ := (isPrefixOf_eq_true_iff_exists_rest _ _).1 hcovers
    have hrest : 2 ≤ rest.length := by simp at hlength; omega
    match rest, hrest with
    | firstNibble :: rest', _ =>
      simp only [hcovers, ite_true, Function.comp_def, isPrefixOf_append_singleton_append_cons]
      exact hexDigitNibbles_countP_eq_one firstNibble
  · simp only [Bool.not_eq_true] at hcovers
    simp only [hcovers, Bool.false_eq_true, ite_false, List.countP_eq_zero, Function.comp_def]
    intro nibble _ hchild
    obtain ⟨rest, hrest⟩ := (isPrefixOf_eq_true_iff_exists_rest _ _).1 hchild
    have : nodePrefix.isPrefixOf digest = true :=
      (isPrefixOf_eq_true_iff_exists_rest _ _).2 ⟨[nibble] ++ rest, by simp [hrest]⟩
    rw [hcovers] at this; cases this

theorem lookup_childNodes_of_mem (nodePrefix : NibbleText) (bucketsByNibble : NibbleBuckets) (target : Nibble) :
    ∀ (nibbles : List Nibble), target ∈ nibbles →
      ((nibbles.map (fun nibble =>
          ({ nodePrefix := nodePrefix ++ [nibble], consumed := bucketsByNibble [nibble] } : TrieNodeContent))).map
        (fun child => (child.nodePrefix, child))).lookup (nodePrefix ++ [target])
        = some { nodePrefix := nodePrefix ++ [target], consumed := bucketsByNibble [target] }
  | [], hmem => absurd hmem List.not_mem_nil
  | nibble :: rest, hmem => by
    simp only [List.map_cons, List.lookup_cons]
    by_cases hnibble : nibble = target
    · subst hnibble; simp
    · have hne : (nodePrefix ++ [target] == nodePrefix ++ [nibble]) = false := by
        simp [Ne.symm hnibble]
      rw [hne]
      exact lookup_childNodes_of_mem nodePrefix bucketsByNibble target rest
        (by simp at hmem; rcases hmem with h | h; exact absurd h.symm hnibble; exact h)

theorem exercise_of_fresh_covered_digest (node : TrieNodeContent) (hwf : TrieNodeIsWellFormed node)
    (suffix : NibbleText) (hlength : (node.nodePrefix ++ suffix).length = 64) (hfresh : suffix ∉ node.consumed) :
    ∃ createdNodes returnedNode,
      exerciseConsumeDigest true node (node.nodePrefix ++ suffix) = .ok (createdNodes, returnedNode) ∧
      ConsumeOutcomeIsSound node (node.nodePrefix ++ suffix) createdNodes returnedNode ∧
      (createdNodes.length = 1 ∨
        (createdNodes.length = 16 ∧ node.nodePrefix.length ≤ 62 ∧
          ∀ child ∈ createdNodes, ∃ nibble, child.nodePrefix = node.nodePrefix ++ [nibble])) := by
  have hprefix := wellFormed_prefix_length_le hwf
  have hsuffixLength : suffix.length = 64 - node.nodePrefix.length := by simp at hlength; omega
  have hconsumedLengths := wellFormed_suffix_length hwf
  by_cases hgrow : node.consumed.length < replayNodeSplitThreshold ∨ node.nodePrefix.length = maximumPrefixNibbles
  · -- grow
    let grownNode : TrieNodeContent := { nodePrefix := node.nodePrefix, consumed := suffix :: node.consumed }
    have hgrownWellFormed : TrieNodeIsWellFormed grownNode := by
      apply wellFormed_of_shape grownNode hprefix
      · intro member hmem
        simp only [grownNode, List.mem_cons] at hmem
        rcases hmem with rfl | hmem
        · exact hsuffixLength
        · exact hconsumedLengths member hmem
      · exact List.nodup_cons.2 ⟨hfresh, hwf.2⟩
    refine ⟨[grownNode], grownNode, ?_, ?_, Or.inl rfl⟩
    · have hcreate : createTrieNode true { nodePrefix := node.nodePrefix, consumed := suffix :: node.consumed }
          = .ok grownNode := createTrieNode_of_wellFormed _ hgrownWellFormed
      simp only [exerciseConsumeDigest, consume_grows_node _ _ _ hprefix hlength hfresh hgrow, except_ok_bind,
        createTrieConsumeResult, hcreate]
      rfl
    · refine ⟨?_, ?_, ?_, by simp, ⟨suffix, by simp [grownNode], rfl⟩⟩
      · intro member hmem; simp at hmem; subst hmem; exact hgrownWellFormed
      · intro otherDigest _
        simp [coveringNodeCount, nodeCoversDigest, grownNode]
      · intro otherDigest
        constructor
        · rintro ⟨recordingNode, hrecordingNode, member, hmem, heq⟩
          simp only [List.mem_singleton] at hrecordingNode
          subst hrecordingNode
          simp only [grownNode, List.mem_cons] at hmem heq
          rcases hmem with rfl | hmem
          · exact Or.inr heq
          · exact Or.inl ⟨member, hmem, heq⟩
        · rintro (⟨member, hmem, heq⟩ | heq)
          · exact ⟨grownNode, List.mem_singleton_self _, member, List.mem_cons_of_mem _ hmem, heq⟩
          · exact ⟨grownNode, List.mem_singleton_self _, suffix, List.mem_cons_self, heq⟩
  · -- split
    have hdepth : node.nodePrefix.length ≤ 62 := by
      simp only [maximumPrefixNibbles, not_or] at hgrow; omega
    obtain ⟨bucketsByNibble, hmembers, hnodup, hconsume⟩ :=
      consume_splits_node node.nodePrefix node.consumed suffix hprefix hlength hfresh hconsumedLengths hgrow
    obtain ⟨firstNibble, suffixTail, rfl⟩ : ∃ firstNibble suffixTail, suffix = firstNibble :: suffixTail := by
      cases suffix with
      | nil => simp at hsuffixLength; omega
      | cons firstNibble suffixTail => exact ⟨firstNibble, suffixTail, rfl⟩
    have hbucketMember : ∀ nibble tail, tail ∈ bucketsByNibble [nibble] ↔
        ∃ bucketed ∈ (firstNibble :: suffixTail) :: node.consumed, bucketed = nibble :: tail := by
      intro nibble tail
      rw [hmembers]
      constructor
      · rintro ⟨bucketed, hmem, htake, hdrop⟩
        refine ⟨bucketed, hmem, ?_⟩
        rw [← List.take_append_drop 1 bucketed, htake, hdrop]; rfl
      · rintro ⟨bucketed, hmem, rfl⟩
        exact ⟨nibble :: tail, hmem, rfl, rfl⟩
    have hchildWellFormed : ∀ child ∈ splitChildNodes node.nodePrefix bucketsByNibble, TrieNodeIsWellFormed child := by
      intro child hchild
      simp only [splitChildNodes, List.mem_map] at hchild
      obtain ⟨nibble, _, rfl⟩ := hchild
      apply wellFormed_of_shape _ (by simp; omega)
      · intro tail htail
        obtain ⟨bucketed, hmem, rfl⟩ := (hbucketMember nibble tail).1 htail
        simp only [List.mem_cons] at hmem
        rcases hmem with heq | hmem
        · rw [← heq] at hsuffixLength; simp at hsuffixLength ⊢; omega
        · have := hconsumedLengths _ hmem; simp at this ⊢; omega
      · exact hnodup _
    let returnedNode : TrieNodeContent :=
      { nodePrefix := node.nodePrefix ++ [firstNibble], consumed := bucketsByNibble [firstNibble] }
    have hlookup := lookup_childNodes_of_mem node.nodePrefix bucketsByNibble firstNibble hexDigitNibbles
      (List.mem_finRange _)
    have hsuffixTailMember : suffixTail ∈ bucketsByNibble [firstNibble] :=
      (hbucketMember firstNibble suffixTail).2 ⟨_, List.mem_cons_self, rfl⟩
    refine ⟨splitChildNodes node.nodePrefix bucketsByNibble, returnedNode, ?_, ?_, ?_⟩
    · simp only [exerciseConsumeDigest, hconsume, except_ok_bind, createTrieConsumeResult]
      have hsixteen : (splitChildNodes node.nodePrefix bucketsByNibble).length = 16 := by
        simp [splitChildNodes, hexDigitNibbles]
      have hcreate : (splitChildNodes node.nodePrefix bucketsByNibble).mapM (createTrieNode true)
          = .ok (splitChildNodes node.nodePrefix bucketsByNibble) := by
        have := mapM_except_ok_of_forall (createTrieNode true) id (splitChildNodes node.nodePrefix bucketsByNibble)
          (fun child hchild => createTrieNode_of_wellFormed child (hchildWellFormed child hchild))
        simpa using this
      simp only [hsixteen, ne_eq, not_true_eq_false, ite_false, hcreate, except_ok_bind]
      have htake : List.take 1 (firstNibble :: suffixTail) = [firstNibble] := rfl
      rw [htake]
      unfold splitChildNodes
      rw [hlookup]
      rfl
    · refine ⟨hchildWellFormed, ?_, ?_, ?_, ?_⟩
      · intro otherDigest hotherLength
        rw [coveringNodeCount_splitChildNodes _ _ hdepth _ hotherLength]
        rfl
      · intro otherDigest
        simp only [TrieRecordsDigest, TrieNodeRecordsDigest, splitChildNodes, List.mem_map]
        constructor
        · rintro ⟨child, ⟨nibble, _, rfl⟩, tail, htail, heq⟩
          obtain ⟨bucketed, hmem, rfl⟩ := (hbucketMember nibble tail).1 htail
          simp only [List.mem_cons] at hmem
          rcases hmem with hsame | hmem
          · right; rw [heq, ← hsame]; simp
          · left; exact ⟨nibble :: tail, hmem, by rw [heq]; simp⟩
        · rintro (⟨member, hmem, heq⟩ | heq)
          · have hmemberLength := hconsumedLengths member hmem
            obtain ⟨nibble, tail, rfl⟩ : ∃ nibble tail, member = nibble :: tail := by
              cases member with
              | nil => simp at hmemberLength; omega
              | cons nibble tail => exact ⟨nibble, tail, rfl⟩
            exact ⟨_, ⟨nibble, List.mem_finRange _, rfl⟩, tail,
                (hbucketMember nibble tail).2 ⟨_, List.mem_cons_of_mem _ hmem, rfl⟩, by rw [heq]; simp⟩
          · exact ⟨_, ⟨firstNibble, List.mem_finRange _, rfl⟩, suffixTail, hsuffixTailMember, by rw [heq]; simp⟩
      · simp only [splitChildNodes, List.mem_map]
        exact ⟨firstNibble, List.mem_finRange _, rfl⟩
      · exact ⟨suffixTail, hsuffixTailMember, by simp [returnedNode]⟩
    · right
      refine ⟨by simp [splitChildNodes, hexDigitNibbles], hdepth, ?_⟩
      intro child hchild
      simp only [splitChildNodes, List.mem_map] at hchild
      obtain ⟨nibble, _, rfl⟩ := hchild
      exact ⟨nibble, rfl⟩

end ReplayRegistry
