/-
P7: the trie invariant, the no-replay theorem, and induction over ledger steps.
A trie is the list of its active node contracts. One step is one of:
* a consume exercise on an active node: the node is archived and the nodes of the `TrieConsumeResult` are created;
* the implicit `Archive` choice on an active node (controllers: the template signatories).
Boundary: a direct `create` of a node and a second root are outside this model. The TLA+ model owns them
(`CreateContract`, `NoReplayPerTrie`, `OneRootPerConsumerNamespace` in `tla/CoreLedger.tla`).
-/
import ReplayRegistry.TrieConsume

namespace ReplayRegistry

/-- Every active node meets the template `ensure` shape and the `DA.Set` invariant. -/
def TrieIsWellFormed (trie : List TrieNodeContent) : Prop :=
  ∀ node ∈ trie, TrieNodeIsWellFormed node

/-- The partition invariant (Replay.daml header): every 64-nibble digest has exactly one covering active node. -/
def TrieIsPartitioned (trie : List TrieNodeContent) : Prop :=
  ∀ digest : NibbleText, digest.length = 64 → coveringNodeCount trie digest = 1

/-- The invariant kept by every step, archive included: every 64-nibble digest has at most one covering active node. -/
def TrieHasAtMostOneCoveringNode (trie : List TrieNodeContent) : Prop :=
  ∀ digest : NibbleText, digest.length = 64 → coveringNodeCount trie digest ≤ 1

/-- One consume exercise on an active node: archive it, create the result nodes. -/
inductive TrieConsumeStep : List TrieNodeContent → NibbleText → List TrieNodeContent → Prop where
  | exerciseOnActiveNode (nodesBefore nodesAfter createdNodes : List TrieNodeContent)
      (exercisedNode returnedNode : TrieNodeContent) (digest : NibbleText)
      (hexercise : exerciseConsumeDigest true exercisedNode digest = .ok (createdNodes, returnedNode)) :
      TrieConsumeStep (nodesBefore ++ exercisedNode :: nodesAfter) digest (nodesBefore ++ createdNodes ++ nodesAfter)

/-- The ledger action of one trie step. -/
inductive TrieStepAction where
  | consumeDigest (digest : NibbleText)
  | archiveNode (archivedNode : TrieNodeContent)

/-- One ledger step on the active nodes of one trie scope. -/
inductive TrieStep : List TrieNodeContent → TrieStepAction → List TrieNodeContent → Prop where
  | consume {trie nextTrie : List TrieNodeContent} {digest : NibbleText} :
      TrieConsumeStep trie digest nextTrie → TrieStep trie (.consumeDigest digest) nextTrie
  /-- Implicit `Archive`; the ledger checks the signatory authority. -/
  | archive (nodesBefore nodesAfter : List TrieNodeContent) (archivedNode : TrieNodeContent) :
      TrieStep (nodesBefore ++ archivedNode :: nodesAfter) (.archiveNode archivedNode) (nodesBefore ++ nodesAfter)

/-- Tries reachable from `initialTrie` by the successful steps `actions` (most recent first). -/
inductive TrieIsReachableFrom (initialTrie : List TrieNodeContent) :
    List TrieNodeContent → List TrieStepAction → Prop where
  | initial : TrieIsReachableFrom initialTrie initialTrie []
  | step {trie nextTrie : List TrieNodeContent} {actions : List TrieStepAction} {action : TrieStepAction} :
      TrieIsReachableFrom initialTrie trie actions → TrieStep trie action nextTrie →
      TrieIsReachableFrom initialTrie nextTrie (action :: actions)

def TrieStepAction.consumedDigest? : TrieStepAction → Option NibbleText
  | .consumeDigest digest => some digest
  | .archiveNode _ => none

/-- The digests consumed by `actions` (most recent first). -/
def consumedDigestsOf (actions : List TrieStepAction) : List NibbleText :=
  actions.filterMap TrieStepAction.consumedDigest?

def RunHasNoArchive (actions : List TrieStepAction) : Prop :=
  ∀ action ∈ actions, ∀ node, action ≠ .archiveNode node

/-- Recorded at some point of the run: by the initial trie, or by a consume step. -/
def RunEverRecordedDigest (initialTrie : List TrieNodeContent) (actions : List TrieStepAction)
    (digest : NibbleText) : Prop :=
  TrieRecordsDigest initialTrie digest ∨ digest ∈ consumedDigestsOf actions

/-- Daml root of a fresh trie (`ClaimReplayRoot`, `mkInitialGovernanceReplayNode`): empty prefix, empty set. -/
def emptyRootNode : TrieNodeContent := { nodePrefix := [], consumed := [] }

/-! ### Node-level failure and success -/

theorem exercise_ok_implies_fresh_covered_digest (node : TrieNodeContent) (hwf : TrieNodeIsWellFormed node)
    (digest : NibbleText) (createdNodes : List TrieNodeContent) (returnedNode : TrieNodeContent)
    (hexercise : exerciseConsumeDigest true node digest = .ok (createdNodes, returnedNode)) :
    digest.length = 64 ∧ ∃ suffix, digest = node.nodePrefix ++ suffix ∧ suffix ∉ node.consumed := by
  have hprefix := wellFormed_prefix_length_le hwf
  by_cases hlength : digest.length = 64
  · refine ⟨hlength, ?_⟩
    by_cases hcovers : node.nodePrefix.isPrefixOf digest = true
    · obtain ⟨suffix, rfl⟩ := (isPrefixOf_eq_true_iff_exists_rest _ _).1 hcovers
      refine ⟨suffix, rfl, fun hconsumed => ?_⟩
      have hfail := consume_fails_on_consumed_suffix _ _ _ hprefix hlength hconsumed
      simp only [exerciseConsumeDigest, hfail, except_error_bind] at hexercise
      cases hexercise
    · have hfail := consume_fails_on_uncovered_digest node.nodePrefix node.consumed digest hlength
        (Bool.eq_false_iff.2 hcovers)
      simp only [exerciseConsumeDigest, hfail, except_error_bind] at hexercise
      cases hexercise
  · have hfail := consume_fails_on_malformed_digest node.nodePrefix node.consumed digest hlength
    simp only [exerciseConsumeDigest, hfail, except_error_bind] at hexercise
    cases hexercise

/-- P7.1/P7.4 at node level: any successful exercise on a well-formed node is sound. -/
theorem exercise_ok_is_sound (node : TrieNodeContent) (hwf : TrieNodeIsWellFormed node)
    (digest : NibbleText) (createdNodes : List TrieNodeContent) (returnedNode : TrieNodeContent)
    (hexercise : exerciseConsumeDigest true node digest = .ok (createdNodes, returnedNode)) :
    ConsumeOutcomeIsSound node digest createdNodes returnedNode ∧
      (createdNodes.length = 1 ∨
        (createdNodes.length = 16 ∧ node.nodePrefix.length ≤ 62 ∧
          ∀ child ∈ createdNodes, ∃ nibble, child.nodePrefix = node.nodePrefix ++ [nibble])) := by
  obtain ⟨hlength, suffix, rfl, hfresh⟩ := exercise_ok_implies_fresh_covered_digest node hwf digest _ _ hexercise
  obtain ⟨created', returned', hexercise', hsound, hshape⟩ := exercise_of_fresh_covered_digest node hwf suffix hlength hfresh
  rw [hexercise'] at hexercise
  cases hexercise
  exact ⟨hsound, hshape⟩

/-- P7.4: a consume of a covered, unrecorded 64-nibble digest on a well-formed node always succeeds:
no `parseHexTextOrAbort` abort, no 16-children failure, no lost covering child, no `ensure` failure. -/
theorem exercise_succeeds_on_fresh_covered_digest (node : TrieNodeContent) (hwf : TrieNodeIsWellFormed node)
    (digest : NibbleText) (hlength : digest.length = 64) (hcovers : nodeCoversDigest node digest = true)
    (hfresh : ¬ TrieNodeRecordsDigest node digest) :
    ∃ createdNodes returnedNode, exerciseConsumeDigest true node digest = .ok (createdNodes, returnedNode) := by
  obtain ⟨suffix, rfl⟩ := (isPrefixOf_eq_true_iff_exists_rest _ _).1 hcovers
  obtain ⟨created, returned, hexercise, _⟩ :=
    exercise_of_fresh_covered_digest node hwf suffix hlength (fun hmem => hfresh ⟨suffix, hmem, rfl⟩)
  exact ⟨created, returned, hexercise⟩

/-- P7.4: a well-formed depth-63 node holds at most 16 suffixes. -/
theorem depth63_node_holds_at_most_16_suffixes (node : TrieNodeContent) (hwf : TrieNodeIsWellFormed node)
    (hdepth : node.nodePrefix.length = 63) : node.consumed.length ≤ 16 := by
  have hlengths := wellFormed_suffix_length hwf
  have hsingleton : ∀ suffix ∈ node.consumed, ∃ nibble, suffix = [nibble] := by
    intro suffix hmem
    have := hlengths suffix hmem
    rw [hdepth] at this
    match suffix, this with
    | [nibble], _ => exact ⟨nibble, rfl⟩
  have hsubset : node.consumed ⊆ (List.finRange 16).map (fun nibble => [nibble]) := by
    intro suffix hmem
    obtain ⟨nibble, rfl⟩ := hsingleton suffix hmem
    exact List.mem_map.2 ⟨nibble, List.mem_finRange _, rfl⟩
  have := List.Nodup.length_le_of_subset hwf.2 hsubset
  simpa using this


/-! ### Trie-level invariant -/

theorem coveringNodeCount_append (first second : List TrieNodeContent) (digest : NibbleText) :
    coveringNodeCount (first ++ second) digest = coveringNodeCount first digest + coveringNodeCount second digest := by
  simp [coveringNodeCount, List.countP_append]

theorem coveringNodeCount_cons (node : TrieNodeContent) (rest : List TrieNodeContent) (digest : NibbleText) :
    coveringNodeCount (node :: rest) digest
      = (if nodeCoversDigest node digest then 1 else 0) + coveringNodeCount rest digest := by
  simp [coveringNodeCount, List.countP_cons]; omega

theorem coveringNodeCount_pos_of_covering_member (trie : List TrieNodeContent) (digest : NibbleText)
    (node : TrieNodeContent) (hnode : node ∈ trie) (hcovers : nodeCoversDigest node digest = true) :
    1 ≤ coveringNodeCount trie digest := by
  obtain ⟨nodesBefore, nodesAfter, rfl⟩ := List.append_of_mem hnode
  rw [coveringNodeCount_append, coveringNodeCount_cons, hcovers]
  simp only [↓reduceIte]; omega

theorem trieRecordsDigest_append (first second : List TrieNodeContent) (digest : NibbleText) :
    TrieRecordsDigest (first ++ second) digest ↔ TrieRecordsDigest first digest ∨ TrieRecordsDigest second digest := by
  simp only [TrieRecordsDigest, List.mem_append]
  constructor
  · rintro ⟨node, (h | h), hrecords⟩
    · exact Or.inl ⟨node, h, hrecords⟩
    · exact Or.inr ⟨node, h, hrecords⟩
  · rintro (⟨node, h, hrecords⟩ | ⟨node, h, hrecords⟩)
    · exact ⟨node, Or.inl h, hrecords⟩
    · exact ⟨node, Or.inr h, hrecords⟩

theorem trieRecordsDigest_cons (node : TrieNodeContent) (rest : List TrieNodeContent) (digest : NibbleText) :
    TrieRecordsDigest (node :: rest) digest ↔ TrieNodeRecordsDigest node digest ∨ TrieRecordsDigest rest digest := by
  simp only [TrieRecordsDigest, List.mem_cons]
  constructor
  · rintro ⟨member, (rfl | h), hrecords⟩
    · exact Or.inl hrecords
    · exact Or.inr ⟨member, h, hrecords⟩
  · rintro (hrecords | ⟨member, h, hrecords⟩)
    · exact ⟨node, Or.inl rfl, hrecords⟩
    · exact ⟨member, Or.inr h, hrecords⟩

theorem recorded_digest_has_length_64 (trie : List TrieNodeContent) (hwf : TrieIsWellFormed trie)
    (digest : NibbleText) (hrecorded : TrieRecordsDigest trie digest) : digest.length = 64 := by
  obtain ⟨node, hnode, suffix, hsuffix, rfl⟩ := hrecorded
  have := wellFormed_suffix_length (hwf node hnode) suffix hsuffix
  have := wellFormed_prefix_length_le (hwf node hnode)
  simp; omega

theorem node_recording_digest_covers_it (node : TrieNodeContent) (digest : NibbleText)
    (hrecords : TrieNodeRecordsDigest node digest) : nodeCoversDigest node digest = true := by
  obtain ⟨suffix, _, hdigest⟩ := hrecords
  exact (isPrefixOf_eq_true_iff_exists_rest _ _).2 ⟨suffix, hdigest⟩

theorem partitioned_trie_has_at_most_one_covering_node (trie : List TrieNodeContent)
    (hpartitioned : TrieIsPartitioned trie) : TrieHasAtMostOneCoveringNode trie :=
  fun digest hlength => Nat.le_of_eq (hpartitioned digest hlength)

theorem eq_of_mem_of_length_le_one {α : Type} :
    ∀ {elements : List α} {first second : α}, elements.length ≤ 1 → first ∈ elements → second ∈ elements →
      first = second
  | [], _, _, _, hfirst, _ => by simp at hfirst
  | [_], _, _, _, hfirst, hsecond => by simp at hfirst hsecond; rw [hfirst, hsecond]
  | _ :: _ :: _, _, _, hlength, _, _ => by simp at hlength

/-- Two active nodes that cover one digest are equal. -/
theorem covering_node_is_unique (trie : List TrieNodeContent) (hatMostOne : TrieHasAtMostOneCoveringNode trie)
    (digest : NibbleText) (hlength : digest.length = 64)
    (first second : TrieNodeContent) (hfirst : first ∈ trie) (hsecond : second ∈ trie)
    (hfirstCovers : nodeCoversDigest first digest = true) (hsecondCovers : nodeCoversDigest second digest = true) :
    first = second := by
  have hcount := hatMostOne digest hlength
  unfold coveringNodeCount at hcount
  rw [List.countP_eq_length_filter] at hcount
  exact eq_of_mem_of_length_le_one hcount (List.mem_filter.2 ⟨hfirst, hfirstCovers⟩)
    (List.mem_filter.2 ⟨hsecond, hsecondCovers⟩)

/-- P7.3, the no-replay theorem for one trie state: if every digest has at most one covering active node, a
consume of a recorded digest fails on every active node. The covering node fails "digest already consumed";
every other node fails "replay node does not cover digest". -/
theorem consume_of_recorded_digest_fails_on_every_active_node (trie : List TrieNodeContent)
    (hwf : TrieIsWellFormed trie) (hatMostOne : TrieHasAtMostOneCoveringNode trie)
    (digest : NibbleText) (hrecorded : TrieRecordsDigest trie digest)
    (node : TrieNodeContent) (hnode : node ∈ trie) :
    consumeDigestIntoTrieNode node.nodePrefix node.consumed digest
      = .error (if nodeCoversDigest node digest then .digestAlreadyConsumed else .nodeDoesNotCoverDigest) := by
  have hlength := recorded_digest_has_length_64 trie hwf digest hrecorded
  obtain ⟨recordingNode, hrecordingNode, suffix, hsuffix, hdigest⟩ := hrecorded
  by_cases hcovers : nodeCoversDigest node digest = true
  · have hrecordingCovers : nodeCoversDigest recordingNode digest = true :=
      (isPrefixOf_eq_true_iff_exists_rest _ _).2 ⟨suffix, hdigest⟩
    have hsame := covering_node_is_unique trie hatMostOne digest hlength node recordingNode hnode
      hrecordingNode hcovers hrecordingCovers
    subst hsame
    rw [hcovers, hdigest]; simp only [↓reduceIte]
    exact consume_fails_on_consumed_suffix _ _ _ (wellFormed_prefix_length_le (hwf node hnode))
      (hdigest ▸ hlength) hsuffix
  · simp only [Bool.not_eq_true] at hcovers
    rw [hcovers]
    exact consume_fails_on_uncovered_digest _ _ _ hlength hcovers

/-- P7.3 for the whole choice body: the exercise fails with the same error. -/
theorem exercise_of_recorded_digest_fails_on_every_active_node (trie : List TrieNodeContent)
    (hwf : TrieIsWellFormed trie) (hatMostOne : TrieHasAtMostOneCoveringNode trie)
    (digest : NibbleText) (hrecorded : TrieRecordsDigest trie digest)
    (node : TrieNodeContent) (hnode : node ∈ trie) :
    exerciseConsumeDigest true node digest
      = .error (if nodeCoversDigest node digest then .digestAlreadyConsumed else .nodeDoesNotCoverDigest) := by
  simp only [exerciseConsumeDigest,
    consume_of_recorded_digest_fails_on_every_active_node trie hwf hatMostOne digest hrecorded node hnode,
    except_error_bind]

/-- P7.1 and P7.2 (consume): a consume step keeps well-formedness, keeps the covering-node count of every
64-nibble digest (so it keeps both the at-most-one and the partition invariant), consumes a covered 64-nibble
digest that was not recorded before, and grows the recorded set by exactly that digest. -/
theorem consume_step_preserves_invariant_and_records_exactly_the_digest
    (trie nextTrie : List TrieNodeContent) (digest : NibbleText) (hstep : TrieConsumeStep trie digest nextTrie)
    (hwf : TrieIsWellFormed trie) (hatMostOne : TrieHasAtMostOneCoveringNode trie) :
    TrieIsWellFormed nextTrie ∧ TrieHasAtMostOneCoveringNode nextTrie ∧
      (∀ otherDigest : NibbleText, otherDigest.length = 64 →
        coveringNodeCount nextTrie otherDigest = coveringNodeCount trie otherDigest) ∧
      digest.length = 64 ∧ 1 ≤ coveringNodeCount trie digest ∧ ¬ TrieRecordsDigest trie digest ∧
      ∀ otherDigest, TrieRecordsDigest nextTrie otherDigest ↔ TrieRecordsDigest trie otherDigest ∨ otherDigest = digest := by
  cases hstep with
  | exerciseOnActiveNode nodesBefore nodesAfter createdNodes exercisedNode returnedNode digest hexercise =>
  have hexercisedWellFormed : TrieNodeIsWellFormed exercisedNode := hwf exercisedNode (by simp)
  obtain ⟨hsound, _⟩ := exercise_ok_is_sound exercisedNode hexercisedWellFormed digest _ _ hexercise
  obtain ⟨hlength, suffix, hdigest, _⟩ :=
    exercise_ok_implies_fresh_covered_digest exercisedNode hexercisedWellFormed digest _ _ hexercise
  have hcoverage : ∀ otherDigest : NibbleText, otherDigest.length = 64 →
      coveringNodeCount (nodesBefore ++ createdNodes ++ nodesAfter) otherDigest
        = coveringNodeCount (nodesBefore ++ exercisedNode :: nodesAfter) otherDigest := by
    intro otherDigest hotherLength
    rw [coveringNodeCount_append, coveringNodeCount_append, coveringNodeCount_append, coveringNodeCount_cons,
      hsound.createdNodesCoverTheExercisedSubspace otherDigest hotherLength]
    omega
  refine ⟨?_, ?_, hcoverage, hlength, ?_, ?_, ?_⟩
  · intro node hnode
    simp only [List.mem_append] at hnode
    rcases hnode with (h | h) | h
    · exact hwf node (by simp [h])
    · exact hsound.createdNodesAreWellFormed node h
    · exact hwf node (by simp [h])
  · intro otherDigest hotherLength
    rw [hcoverage otherDigest hotherLength]
    exact hatMostOne otherDigest hotherLength
  · exact coveringNodeCount_pos_of_covering_member _ digest exercisedNode (by simp)
      ((isPrefixOf_eq_true_iff_exists_rest _ _).2 ⟨suffix, hdigest⟩)
  · intro hrecorded
    have hfail := exercise_of_recorded_digest_fails_on_every_active_node _ hwf hatMostOne digest hrecorded
      exercisedNode (by simp)
    rw [hfail] at hexercise
    cases hexercise
  · intro otherDigest
    rw [trieRecordsDigest_append, trieRecordsDigest_append, hsound.createdNodesRecordExactlyOneMoreDigest,
      trieRecordsDigest_append, trieRecordsDigest_cons]
    constructor
    · rintro ((h | (h | h)) | h)
      · exact Or.inl (Or.inl h)
      · exact Or.inl (Or.inr (Or.inl h))
      · exact Or.inr h
      · exact Or.inl (Or.inr (Or.inr h))
    · rintro ((h | (h | h)) | h)
      · exact Or.inl (Or.inl h)
      · exact Or.inl (Or.inr (Or.inl h))
      · exact Or.inr h
      · exact Or.inl (Or.inr (Or.inr h))

/-- P7.1 and P7.2 (archive): an archive keeps well-formedness and the at-most-one invariant, only lowers
covering-node counts, only removes recorded digests, removes only digests the archived node covered, and
leaves no covering node for any 64-nibble digest of the archived subspace (fail-closed). -/
theorem archive_step_keeps_invariant_and_fails_closed
    (nodesBefore nodesAfter : List TrieNodeContent) (archivedNode : TrieNodeContent)
    (hwf : TrieIsWellFormed (nodesBefore ++ archivedNode :: nodesAfter))
    (hatMostOne : TrieHasAtMostOneCoveringNode (nodesBefore ++ archivedNode :: nodesAfter)) :
    TrieIsWellFormed (nodesBefore ++ nodesAfter) ∧ TrieHasAtMostOneCoveringNode (nodesBefore ++ nodesAfter) ∧
      (∀ digest : NibbleText, coveringNodeCount (nodesBefore ++ nodesAfter) digest
        ≤ coveringNodeCount (nodesBefore ++ archivedNode :: nodesAfter) digest) ∧
      (∀ digest, TrieRecordsDigest (nodesBefore ++ nodesAfter) digest →
        TrieRecordsDigest (nodesBefore ++ archivedNode :: nodesAfter) digest) ∧
      (∀ digest, TrieRecordsDigest (nodesBefore ++ archivedNode :: nodesAfter) digest →
        TrieRecordsDigest (nodesBefore ++ nodesAfter) digest ∨ TrieNodeRecordsDigest archivedNode digest) ∧
      ∀ digest : NibbleText, digest.length = 64 → nodeCoversDigest archivedNode digest = true →
        coveringNodeCount (nodesBefore ++ nodesAfter) digest = 0 := by
  have hcountLe : ∀ digest : NibbleText, coveringNodeCount (nodesBefore ++ nodesAfter) digest
      ≤ coveringNodeCount (nodesBefore ++ archivedNode :: nodesAfter) digest := by
    intro digest
    rw [coveringNodeCount_append, coveringNodeCount_append, coveringNodeCount_cons]
    omega
  refine ⟨?_, ?_, hcountLe, ?_, ?_, ?_⟩
  · intro node hnode
    simp only [List.mem_append] at hnode
    rcases hnode with h | h
    · exact hwf node (by simp [h])
    · exact hwf node (by simp [h])
  · intro digest hlength
    exact Nat.le_trans (hcountLe digest) (hatMostOne digest hlength)
  · intro digest hrecorded
    rw [trieRecordsDigest_append] at hrecorded
    rw [trieRecordsDigest_append, trieRecordsDigest_cons]
    rcases hrecorded with h | h
    · exact Or.inl h
    · exact Or.inr (Or.inr h)
  · intro digest hrecorded
    rw [trieRecordsDigest_append, trieRecordsDigest_cons] at hrecorded
    rw [trieRecordsDigest_append]
    rcases hrecorded with h | h | h
    · exact Or.inl (Or.inl h)
    · exact Or.inr h
    · exact Or.inl (Or.inr h)
  · intro digest hlength hcovers
    have hcount := hatMostOne digest hlength
    rw [coveringNodeCount_append, coveringNodeCount_cons, hcovers] at hcount
    rw [coveringNodeCount_append]
    simp only [↓reduceIte] at hcount
    omega

theorem consumedDigestsOf_consume (digest : NibbleText) (actions : List TrieStepAction) :
    consumedDigestsOf (.consumeDigest digest :: actions) = digest :: consumedDigestsOf actions := rfl

theorem consumedDigestsOf_archive (archivedNode : TrieNodeContent) (actions : List TrieStepAction) :
    consumedDigestsOf (.archiveNode archivedNode :: actions) = consumedDigestsOf actions := rfl

/-- P7.5, general start, consume and archive steps: every reachable trie is well-formed and has at most one
covering node per digest. The consumed digests are pairwise distinct and were never recorded before. The
active nodes record only digests the run recorded. Every digest the run recorded has 64 nibbles and is still
recorded or has no covering node (fail-closed). Covering-node counts never rise above the initial ones. The
subspace of every node archived in the run has no covering node. -/
theorem reachable_trie_keeps_invariant (initialTrie : List TrieNodeContent)
    (hinitialWellFormed : TrieIsWellFormed initialTrie)
    (hinitialAtMostOne : TrieHasAtMostOneCoveringNode initialTrie)
    (trie : List TrieNodeContent) (actions : List TrieStepAction)
    (hreachable : TrieIsReachableFrom initialTrie trie actions) :
    TrieIsWellFormed trie ∧ TrieHasAtMostOneCoveringNode trie ∧ (consumedDigestsOf actions).Nodup ∧
      (∀ digest ∈ consumedDigestsOf actions, ¬ TrieRecordsDigest initialTrie digest) ∧
      (∀ digest, TrieRecordsDigest trie digest → RunEverRecordedDigest initialTrie actions digest) ∧
      (∀ digest, RunEverRecordedDigest initialTrie actions digest →
        digest.length = 64 ∧ (TrieRecordsDigest trie digest ∨ coveringNodeCount trie digest = 0)) ∧
      (∀ digest : NibbleText, digest.length = 64 →
        coveringNodeCount trie digest ≤ coveringNodeCount initialTrie digest) ∧
      ∀ archivedNode, .archiveNode archivedNode ∈ actions → ∀ digest : NibbleText, digest.length = 64 →
        nodeCoversDigest archivedNode digest = true → coveringNodeCount trie digest = 0 := by
  induction hreachable with
  | initial =>
    refine ⟨hinitialWellFormed, hinitialAtMostOne, List.nodup_nil, by simp [consumedDigestsOf], ?_, ?_, ?_, ?_⟩
    · exact fun digest h => Or.inl h
    · rintro digest (h | h)
      · exact ⟨recorded_digest_has_length_64 _ hinitialWellFormed digest h, Or.inl h⟩
      · simp [consumedDigestsOf] at h
    · exact fun _ _ => Nat.le_refl _
    · intro archivedNode hmem; simp at hmem
  | @step trie nextTrie actions action _ hstep ih =>
    obtain ⟨hwf, hatMostOne, hnodup, hnew, hrecordedIsEver, heverIsKept, hcountLe, harchivedUncovered⟩ := ih
    cases hstep with
    | consume hconsume =>
      rename_i digest
      obtain ⟨hwf', hatMostOne', hcoverage, hlength, hcovered, hfresh, hrecorded'⟩ :=
        consume_step_preserves_invariant_and_records_exactly_the_digest _ _ _ hconsume hwf hatMostOne
      have hneverRecorded : ¬ RunEverRecordedDigest initialTrie actions digest := by
        intro hever
        rcases (heverIsKept digest hever).2 with h | h
        · exact hfresh h
        · omega
      simp only [consumedDigestsOf_consume, RunEverRecordedDigest] at hneverRecorded ⊢
      refine ⟨hwf', hatMostOne', ?_, ?_, ?_, ?_, ?_, ?_⟩
      · exact List.nodup_cons.2 ⟨fun hmem => hneverRecorded (Or.inr hmem), hnodup⟩
      · intro otherDigest hmem
        simp only [List.mem_cons] at hmem
        rcases hmem with rfl | hmem
        · exact fun h => hneverRecorded (Or.inl h)
        · exact hnew otherDigest hmem
      · intro otherDigest hrecorded
        rcases (hrecorded' otherDigest).1 hrecorded with h | rfl
        · rcases hrecordedIsEver otherDigest h with h | h
          · exact Or.inl h
          · exact Or.inr (List.mem_cons_of_mem _ h)
        · exact Or.inr List.mem_cons_self
      · intro otherDigest hever
        by_cases hsame : otherDigest = digest
        · subst hsame
          exact ⟨hlength, Or.inl ((hrecorded' _).2 (Or.inr rfl))⟩
        · have hever' : RunEverRecordedDigest initialTrie actions otherDigest := by
            rcases hever with h | h
            · exact Or.inl h
            · simp only [List.mem_cons, hsame, false_or] at h
              exact Or.inr h
          obtain ⟨hotherLength, hkept⟩ := heverIsKept otherDigest hever'
          refine ⟨hotherLength, ?_⟩
          rcases hkept with h | h
          · exact Or.inl ((hrecorded' _).2 (Or.inl h))
          · exact Or.inr (by rw [hcoverage otherDigest hotherLength]; exact h)
      · intro otherDigest hotherLength
        rw [hcoverage otherDigest hotherLength]
        exact hcountLe otherDigest hotherLength
      · intro archivedNode hmem otherDigest hotherLength hcovers
        have hmem' : TrieStepAction.archiveNode archivedNode ∈ actions := by
          simpa using hmem
        rw [hcoverage otherDigest hotherLength]
        exact harchivedUncovered archivedNode hmem' otherDigest hotherLength hcovers
    | archive nodesBefore nodesAfter archivedNode =>
      obtain ⟨hwf', hatMostOne', hcountLe', hrecordedShrinks, hrecordedKept, hfailClosed⟩ :=
        archive_step_keeps_invariant_and_fails_closed nodesBefore nodesAfter archivedNode hwf hatMostOne
      simp only [consumedDigestsOf_archive, RunEverRecordedDigest] at hnodup hnew hrecordedIsEver heverIsKept ⊢
      refine ⟨hwf', hatMostOne', hnodup, hnew, ?_, ?_, ?_, ?_⟩
      · exact fun digest h => hrecordedIsEver digest (hrecordedShrinks digest h)
      · intro digest hever
        obtain ⟨hlength, hkept⟩ := heverIsKept digest hever
        refine ⟨hlength, ?_⟩
        rcases hkept with h | h
        · rcases hrecordedKept digest h with h | h
          · exact Or.inl h
          · exact Or.inr (hfailClosed digest hlength (node_recording_digest_covers_it _ _ h))
        · exact Or.inr (Nat.le_zero.1 (h ▸ hcountLe' digest))
      · intro digest hlength
        exact Nat.le_trans (hcountLe' digest) (hcountLe digest hlength)
      · intro otherArchivedNode hmem digest hlength hcovers
        rcases List.mem_cons.1 hmem with hsame | hmem'
        · cases hsame
          exact hfailClosed digest hlength hcovers
        · exact Nat.le_zero.1 ((harchivedUncovered otherArchivedNode hmem' digest hlength hcovers) ▸ hcountLe' digest)

/-- P7.3, the no-replay theorem for a run of consume and archive steps: a digest recorded at any point of the
run fails on every active node of the reachable trie. The covering node fails "digest already consumed"; every
other node fails "replay node does not cover digest" (after an archive of its subspace, no node covers it). -/
theorem ever_recorded_digest_fails_on_every_active_node_of_reachable_trie (initialTrie : List TrieNodeContent)
    (hinitialWellFormed : TrieIsWellFormed initialTrie)
    (hinitialAtMostOne : TrieHasAtMostOneCoveringNode initialTrie)
    (trie : List TrieNodeContent) (actions : List TrieStepAction)
    (hreachable : TrieIsReachableFrom initialTrie trie actions)
    (digest : NibbleText) (hever : RunEverRecordedDigest initialTrie actions digest)
    (node : TrieNodeContent) (hnode : node ∈ trie) :
    consumeDigestIntoTrieNode node.nodePrefix node.consumed digest
      = .error (if nodeCoversDigest node digest then .digestAlreadyConsumed else .nodeDoesNotCoverDigest) := by
  obtain ⟨hwf, hatMostOne, _, _, _, heverIsKept, _, _⟩ :=
    reachable_trie_keeps_invariant initialTrie hinitialWellFormed hinitialAtMostOne trie actions hreachable
  obtain ⟨hlength, hkept⟩ := heverIsKept digest hever
  rcases hkept with hrecorded | huncovered
  · exact consume_of_recorded_digest_fails_on_every_active_node trie hwf hatMostOne digest hrecorded node hnode
  · have hcovers : nodeCoversDigest node digest = false := by
      cases h : nodeCoversDigest node digest
      · rfl
      · have := coveringNodeCount_pos_of_covering_member trie digest node hnode h
        omega
    rw [hcovers]
    exact consume_fails_on_uncovered_digest _ _ _ hlength hcovers

/-- P7.3 for the whole choice body over a run of consume and archive steps. -/
theorem ever_recorded_digest_exercise_fails_on_every_active_node_of_reachable_trie
    (initialTrie : List TrieNodeContent)
    (hinitialWellFormed : TrieIsWellFormed initialTrie)
    (hinitialAtMostOne : TrieHasAtMostOneCoveringNode initialTrie)
    (trie : List TrieNodeContent) (actions : List TrieStepAction)
    (hreachable : TrieIsReachableFrom initialTrie trie actions)
    (digest : NibbleText) (hever : RunEverRecordedDigest initialTrie actions digest)
    (node : TrieNodeContent) (hnode : node ∈ trie) :
    exerciseConsumeDigest true node digest
      = .error (if nodeCoversDigest node digest then .digestAlreadyConsumed else .nodeDoesNotCoverDigest) := by
  simp only [exerciseConsumeDigest,
    ever_recorded_digest_fails_on_every_active_node_of_reachable_trie initialTrie hinitialWellFormed
      hinitialAtMostOne trie actions hreachable digest hever node hnode,
    except_error_bind]

/-- P7.5 for runs without archive, from a partitioned start: covering-node counts are unchanged, so the
trie stays partitioned, and the recorded set is exactly the initial set plus the consumed digests. -/
theorem consume_only_run_keeps_partition_and_records_exactly_its_digests (initialTrie : List TrieNodeContent)
    (hinitialWellFormed : TrieIsWellFormed initialTrie) (hinitialPartitioned : TrieIsPartitioned initialTrie)
    (trie : List TrieNodeContent) (actions : List TrieStepAction)
    (hreachable : TrieIsReachableFrom initialTrie trie actions) (hnoArchive : RunHasNoArchive actions) :
    TrieIsWellFormed trie ∧ TrieIsPartitioned trie ∧ (consumedDigestsOf actions).Nodup ∧
      (∀ digest ∈ consumedDigestsOf actions, ¬ TrieRecordsDigest initialTrie digest) ∧
      ∀ digest, TrieRecordsDigest trie digest ↔
        TrieRecordsDigest initialTrie digest ∨ digest ∈ consumedDigestsOf actions := by
  have hinitialAtMostOne := partitioned_trie_has_at_most_one_covering_node _ hinitialPartitioned
  have hcoverageKept : ∀ digest : NibbleText, digest.length = 64 →
      coveringNodeCount trie digest = coveringNodeCount initialTrie digest := by
    induction hreachable with
    | initial => exact fun _ _ => rfl
    | @step trie nextTrie actions action hprevious hstep ih =>
      have hnoArchive' : RunHasNoArchive actions := fun other hmem => hnoArchive other (List.mem_cons_of_mem _ hmem)
      obtain ⟨hwf, hatMostOne, _⟩ :=
        reachable_trie_keeps_invariant initialTrie hinitialWellFormed hinitialAtMostOne trie actions hprevious
      cases hstep with
      | consume hconsume =>
        obtain ⟨_, _, hcoverage, _⟩ :=
          consume_step_preserves_invariant_and_records_exactly_the_digest _ _ _ hconsume hwf hatMostOne
        intro digest hlength
        rw [hcoverage digest hlength, ih hnoArchive' digest hlength]
      | archive nodesBefore nodesAfter archivedNode =>
        exact absurd rfl (hnoArchive _ List.mem_cons_self archivedNode)
  have hpartitioned : TrieIsPartitioned trie := fun digest hlength =>
    (hcoverageKept digest hlength).trans (hinitialPartitioned digest hlength)
  obtain ⟨hwf, _, hnodup, hnew, hrecordedIsEver, heverIsKept, _, _⟩ :=
    reachable_trie_keeps_invariant initialTrie hinitialWellFormed hinitialAtMostOne trie actions hreachable
  refine ⟨hwf, hpartitioned, hnodup, hnew, fun digest => ⟨hrecordedIsEver digest, fun hever => ?_⟩⟩
  obtain ⟨hlength, hkept⟩ := heverIsKept digest hever
  rcases hkept with h | h
  · exact h
  · have := hpartitioned digest hlength
    omega

theorem emptyRootTrie_is_wellFormed_and_partitioned :
    TrieIsWellFormed [emptyRootNode] ∧ TrieIsPartitioned [emptyRootNode] := by
  refine ⟨?_, ?_⟩
  · intro node hnode
    simp at hnode; subst hnode
    exact wellFormed_of_shape _ (by simp [emptyRootNode]) (by simp [emptyRootNode]) (by simp [emptyRootNode])
  · intro digest _
    simp [coveringNodeCount, nodeCoversDigest, emptyRootNode, List.isPrefixOf]

/-- P7.5 from a single empty root, run without archive: the trie stays partitioned, records exactly the
consumed digests, and consumes each digest at most once. Absence in the covering node is absence in the trie. -/
theorem trie_from_empty_root_records_exactly_its_consumed_digests
    (trie : List TrieNodeContent) (actions : List TrieStepAction)
    (hreachable : TrieIsReachableFrom [emptyRootNode] trie actions) (hnoArchive : RunHasNoArchive actions) :
    TrieIsWellFormed trie ∧ TrieIsPartitioned trie ∧ (consumedDigestsOf actions).Nodup ∧
      (∀ digest, TrieRecordsDigest trie digest ↔ digest ∈ consumedDigestsOf actions) ∧
      (∀ digest, digest.length = 64 → ∀ node ∈ trie, nodeCoversDigest node digest = true →
        (TrieRecordsDigest trie digest ↔
          checkTrieNodeRecordsDigest node.nodePrefix node.consumed digest = .ok true)) := by
  obtain ⟨hwf, hpartitioned⟩ := emptyRootTrie_is_wellFormed_and_partitioned
  obtain ⟨hwf', hpartitioned', hnodup, _, hrecorded⟩ :=
    consume_only_run_keeps_partition_and_records_exactly_its_digests _ hwf hpartitioned trie actions hreachable
      hnoArchive
  have hrootRecordsNothing : ∀ digest, ¬ TrieRecordsDigest [emptyRootNode] digest := by
    rintro digest ⟨node, hnode, suffix, hsuffix, _⟩
    simp at hnode; subst hnode; simp [emptyRootNode] at hsuffix
  refine ⟨hwf', hpartitioned', hnodup, fun digest => ?_, ?_⟩
  · rw [hrecorded]; simp [hrootRecordsNothing]
  · intro digest hlength node hnode hcovers
    rw [← trieNodeRecordsDigest_iff_check node (hwf' node hnode) digest hlength]
    constructor
    · rintro ⟨recordingNode, hrecordingNode, hrecords⟩
      have hsame := covering_node_is_unique trie (partitioned_trie_has_at_most_one_covering_node _ hpartitioned')
        digest hlength node recordingNode hnode hrecordingNode hcovers
        (node_recording_digest_covers_it _ _ hrecords)
      subst hsame; exact hrecords
    · intro hrecords; exact ⟨node, hnode, hrecords⟩

end ReplayRegistry

#print axioms ReplayRegistry.exercise_ok_is_sound
#print axioms ReplayRegistry.exercise_succeeds_on_fresh_covered_digest
#print axioms ReplayRegistry.depth63_node_holds_at_most_16_suffixes
#print axioms ReplayRegistry.consume_of_recorded_digest_fails_on_every_active_node
#print axioms ReplayRegistry.exercise_of_recorded_digest_fails_on_every_active_node
#print axioms ReplayRegistry.consume_step_preserves_invariant_and_records_exactly_the_digest
#print axioms ReplayRegistry.archive_step_keeps_invariant_and_fails_closed
#print axioms ReplayRegistry.reachable_trie_keeps_invariant
#print axioms ReplayRegistry.ever_recorded_digest_fails_on_every_active_node_of_reachable_trie
#print axioms ReplayRegistry.ever_recorded_digest_exercise_fails_on_every_active_node_of_reachable_trie
#print axioms ReplayRegistry.consume_only_run_keeps_partition_and_records_exactly_its_digests
#print axioms ReplayRegistry.trie_from_empty_root_records_exactly_its_consumed_digests
