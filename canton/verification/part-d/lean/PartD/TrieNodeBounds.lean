/-! Item 1: replay trie node size bounds.

Transliteration of `consumeDigestIntoTrieNode` (Replay.daml:105-131). A suffix is the natural-number value of its hex
digits. A node at depth `d` holds suffixes of `64 - d` nibbles, so each suffix is below `16 ^ (64 - d)`. The first nibble
of a suffix is `suffix / 16 ^ (63 - d)` and the child suffix is `suffix % 16 ^ (63 - d)`. -/

namespace PartD.TrieNodeBounds

/-- Daml: Replay.daml:67-68 `replayNodeSplitThreshold` -/
def replayNodeSplitThreshold : Nat := 128

/-- Daml: Replay.daml:280-281 `digestNibbleCount` -/
def digestNibbleCount : Nat := 64

/-- Daml: Replay.daml:284-285 `maximumPrefixNibbles` -/
def maximumPrefixNibbles : Nat := 63

/-- Distinct suffix values of a node at `depth`. -/
def suffixSpaceAtDepth (depth : Nat) : Nat := 16 ^ (digestNibbleCount - depth)

/-- Daml: the `prefix` length and `consumed` set of `ReplayNode` (Replay.daml:153-159) and
`GuardianGovernanceReplayNode` (Replay.daml:183-188). `consumed` lists the set elements once each. -/
structure TrieNode where
  depth : Nat
  consumed : List Nat
  deriving DecidableEq, Repr

/-- Daml: the template ensure `checkTrieNodeShapeIsWellFormed` (Replay.daml:91-96) and `Set` semantics. -/
structure TrieNode.WellFormed (node : TrieNode) : Prop where
  depthIsAtMostMaximumPrefix : node.depth ≤ maximumPrefixNibbles
  consumedIsDuplicateFree : node.consumed.Nodup
  suffixesFitDepth : ∀ suffix ∈ node.consumed, suffix < suffixSpaceAtDepth node.depth

/-- Daml: Replay.daml:84-86 `TrieConsumeResult` -/
inductive TrieConsumeResult where
  | nodeGrows (grownNode : TrieNode)
  | nodeSplits (childNodes : List TrieNode)
  deriving DecidableEq, Repr

/-- The nodes a consume creates. -/
def TrieConsumeResult.createdNodes : TrieConsumeResult → List TrieNode
  | .nodeGrows grownNode => [grownNode]
  | .nodeSplits childNodes => childNodes

/-- Suffix values of a child of a node at `depth`. -/
def childSuffixSpace (depth : Nat) : Nat := 16 ^ (digestNibbleCount - depth - 1)

/-- Daml: `T.take 1 suffixHex` (Replay.daml:123) as a nibble value. -/
def firstNibbleOfSuffix (depth suffix : Nat) : Nat := suffix / childSuffixSpace depth

/-- Daml: `T.drop 1 suffixHex` (Replay.daml:124) as a value. -/
def childSuffixOf (depth suffix : Nat) : Nat := suffix % childSuffixSpace depth

/-- Daml: `childNodeOf` (Replay.daml:126-128) with the buckets of Replay.daml:121-125. -/
def splitChildOf (depth : Nat) (suffixes : List Nat) (nibble : Nat) : TrieNode :=
  { depth := depth + 1
    consumed := (suffixes.filter (fun suffix => firstNibbleOfSuffix depth suffix == nibble)).map (childSuffixOf depth) }

/-- Daml: Replay.daml:105-131 `consumeDigestIntoTrieNode`, after the cover check (Replay.daml:112). -/
def consumeSuffixIntoTrieNode (node : TrieNode) (suffix : Nat) : Except String TrieConsumeResult :=
  if suffix ∈ node.consumed then .error "digest already consumed"
  else if node.consumed.length < replayNodeSplitThreshold ∨ node.depth = maximumPrefixNibbles then
    .ok (.nodeGrows { node with consumed := suffix :: node.consumed })
  else
    .ok (.nodeSplits ((List.range 16).map (splitChildOf node.depth (suffix :: node.consumed))))

/-! ### Arithmetic lemmas -/

theorem childSuffixSpace_pos (depth : Nat) : 0 < childSuffixSpace depth :=
  Nat.pow_pos (by decide)

theorem childSuffixSpace_eq (depth : Nat) : childSuffixSpace depth = suffixSpaceAtDepth (depth + 1) := by
  unfold childSuffixSpace suffixSpaceAtDepth
  rw [Nat.sub_sub]

theorem suffixSpace_eq_sixteen_mul (depth : Nat) (hDepth : depth < maximumPrefixNibbles + 1) :
    suffixSpaceAtDepth depth = 16 * childSuffixSpace depth := by
  unfold suffixSpaceAtDepth childSuffixSpace digestNibbleCount
  unfold maximumPrefixNibbles at hDepth
  have : 64 - depth = (64 - depth - 1) + 1 := by omega
  conv => lhs; rw [this]
  rw [Nat.pow_succ, Nat.mul_comm]

theorem firstNibble_lt_sixteen (depth suffix : Nat) (hDepth : depth ≤ maximumPrefixNibbles)
    (hSuffix : suffix < suffixSpaceAtDepth depth) : firstNibbleOfSuffix depth suffix < 16 := by
  unfold firstNibbleOfSuffix
  rw [suffixSpace_eq_sixteen_mul depth (by omega)] at hSuffix
  exact Nat.div_lt_of_lt_mul (by rw [Nat.mul_comm]; exact hSuffix)

theorem suffix_eq_of_same_bucket (depth first second nibble : Nat)
    (hFirst : firstNibbleOfSuffix depth first = nibble) (hSecond : firstNibbleOfSuffix depth second = nibble)
    (hChild : childSuffixOf depth first = childSuffixOf depth second) : first = second := by
  unfold firstNibbleOfSuffix at hFirst hSecond
  unfold childSuffixOf at hChild
  rw [← Nat.div_add_mod first (childSuffixSpace depth), ← Nat.div_add_mod second (childSuffixSpace depth),
    hFirst, hSecond, hChild]

/-- A duplicate-free list of values below `bound` has at most `bound` elements. -/
theorem length_le_of_nodup_of_lt (bound : Nat) (values : List Nat) (hNodup : values.Nodup)
    (hBelow : ∀ value ∈ values, value < bound) : values.length ≤ bound := by
  have hSubset : values ⊆ List.range bound := fun value hMem => List.mem_range.2 (hBelow value hMem)
  have := hNodup.length_le_of_subset hSubset
  simpa using this

/-! ### Well-formedness is preserved -/

theorem splitChild_wellFormed (depth : Nat) (suffixes : List Nat) (nibble : Nat) (hDepth : depth < maximumPrefixNibbles)
    (hNodup : suffixes.Nodup) :
    (splitChildOf depth suffixes nibble).WellFormed := by
  refine ⟨show depth + 1 ≤ maximumPrefixNibbles by unfold maximumPrefixNibbles at *; omega, ?_, ?_⟩
  · unfold splitChildOf
    simp only
    have hFiltered := hNodup.sublist (List.filter_sublist (p := fun suffix => firstNibbleOfSuffix depth suffix == nibble))
    unfold List.Nodup at hFiltered ⊢
    rw [List.pairwise_map]
    refine hFiltered.imp_of_mem ?_
    intro first second hFirstMem hSecondMem hNe hSameChild
    have hFirstBucket := List.mem_filter.1 hFirstMem
    have hSecondBucket := List.mem_filter.1 hSecondMem
    simp only [beq_iff_eq] at hFirstBucket hSecondBucket
    exact hNe (suffix_eq_of_same_bucket depth first second nibble hFirstBucket.2 hSecondBucket.2 hSameChild)
  · intro childSuffix hMem
    unfold splitChildOf at hMem
    simp only [List.mem_map] at hMem
    obtain ⟨suffix, _, rfl⟩ := hMem
    show childSuffixOf depth suffix < suffixSpaceAtDepth (depth + 1)
    rw [← childSuffixSpace_eq]
    exact Nat.mod_lt _ (childSuffixSpace_pos depth)

theorem consume_keeps_wellFormed (node : TrieNode) (suffix : Nat) (result : TrieConsumeResult)
    (hWellFormed : node.WellFormed) (hSuffix : suffix < suffixSpaceAtDepth node.depth)
    (hConsumed : consumeSuffixIntoTrieNode node suffix = .ok result) :
    ∀ created ∈ result.createdNodes, created.WellFormed := by
  unfold consumeSuffixIntoTrieNode at hConsumed
  by_cases hMember : suffix ∈ node.consumed
  · simp [hMember] at hConsumed
  rw [ite_eq_right hMember] at hConsumed
  by_cases hGrows : node.consumed.length < replayNodeSplitThreshold ∨ node.depth = maximumPrefixNibbles
  · rw [ite_eq_left hGrows] at hConsumed
    cases hConsumed
    intro created hCreated
    simp only [TrieConsumeResult.createdNodes, List.mem_singleton] at hCreated
    subst hCreated
    refine ⟨hWellFormed.depthIsAtMostMaximumPrefix, List.nodup_cons.2 ⟨hMember, hWellFormed.consumedIsDuplicateFree⟩, ?_⟩
    intro value hValue
    rcases List.mem_cons.1 hValue with rfl | hOld
    · exact hSuffix
    · exact hWellFormed.suffixesFitDepth value hOld
  · rw [ite_eq_right hGrows] at hConsumed
    cases hConsumed
    intro created hCreated
    simp only [TrieConsumeResult.createdNodes, List.mem_map] at hCreated
    obtain ⟨nibble, _, rfl⟩ := hCreated
    have hDepth : node.depth < maximumPrefixNibbles := by
      have := hWellFormed.depthIsAtMostMaximumPrefix
      omega
    exact splitChild_wellFormed node.depth _ nibble hDepth
      (List.nodup_cons.2 ⟨hMember, hWellFormed.consumedIsDuplicateFree⟩)

/-! ### Size bound -/

/-- A node above the deepest level holds at most `128 + depth` suffixes. -/
def TrieNode.SizeBound (node : TrieNode) : Prop :=
  node.depth < maximumPrefixNibbles → node.consumed.length ≤ replayNodeSplitThreshold + node.depth

theorem consume_keeps_sizeBound (node : TrieNode) (suffix : Nat) (result : TrieConsumeResult)
    (hWellFormed : node.WellFormed) (hSizeBound : node.SizeBound)
    (hConsumed : consumeSuffixIntoTrieNode node suffix = .ok result) :
    ∀ created ∈ result.createdNodes, created.SizeBound := by
  unfold consumeSuffixIntoTrieNode at hConsumed
  by_cases hMember : suffix ∈ node.consumed
  · simp [hMember] at hConsumed
  rw [ite_eq_right hMember] at hConsumed
  by_cases hGrows : node.consumed.length < replayNodeSplitThreshold ∨ node.depth = maximumPrefixNibbles
  · rw [ite_eq_left hGrows] at hConsumed
    cases hConsumed
    intro created hCreated
    simp only [TrieConsumeResult.createdNodes, List.mem_singleton] at hCreated
    subst hCreated
    intro hDepth
    have hNodeDepth : node.depth < maximumPrefixNibbles := hDepth
    show (suffix :: node.consumed).length ≤ replayNodeSplitThreshold + node.depth
    simp only [List.length_cons]
    rcases hGrows with hBelow | hDeepest
    · omega
    · omega
  · rw [ite_eq_right hGrows] at hConsumed
    cases hConsumed
    intro created hCreated
    simp only [TrieConsumeResult.createdNodes, List.mem_map] at hCreated
    obtain ⟨nibble, _, rfl⟩ := hCreated
    have hDepth : node.depth < maximumPrefixNibbles := by
      have := hWellFormed.depthIsAtMostMaximumPrefix
      unfold maximumPrefixNibbles at hGrows this ⊢
      omega
    have hParent := hSizeBound hDepth
    intro _
    unfold splitChildOf
    simp only [List.length_map]
    have hFilter := List.length_filter_le (fun value => firstNibbleOfSuffix node.depth value == nibble)
      (suffix :: node.consumed)
    simp only [List.length_cons] at hFilter
    omega

/-- A well-formed node at the deepest level holds at most 16 single-nibble suffixes. -/
theorem deepest_node_holds_at_most_sixteen (node : TrieNode) (hWellFormed : node.WellFormed)
    (hDeepest : node.depth = maximumPrefixNibbles) : node.consumed.length ≤ 16 := by
  apply length_le_of_nodup_of_lt 16 node.consumed hWellFormed.consumedIsDuplicateFree
  intro value hValue
  have := hWellFormed.suffixesFitDepth value hValue
  unfold suffixSpaceAtDepth digestNibbleCount at this
  rw [hDeepest] at this
  simpa [maximumPrefixNibbles] using this

/-- Each well-formed node that meets the size bound holds at most 190 suffixes. -/
theorem node_holds_at_most_190 (node : TrieNode) (hWellFormed : node.WellFormed) (hSizeBound : node.SizeBound) :
    node.consumed.length ≤ 190 := by
  by_cases hDeepest : node.depth = maximumPrefixNibbles
  · have := deepest_node_holds_at_most_sixteen node hWellFormed hDeepest
    omega
  · have hDepth : node.depth < maximumPrefixNibbles := by
      have := hWellFormed.depthIsAtMostMaximumPrefix
      omega
    have := hSizeBound hDepth
    unfold replayNodeSplitThreshold at this
    unfold maximumPrefixNibbles at hDepth
    omega

/-! ### Payload bounds in hex nibbles -/

/-- Suffix hex nibbles that one node stores. -/
def TrieNode.suffixNibbles (node : TrieNode) : Nat := node.consumed.length * (digestNibbleCount - node.depth)

/-- Suffix hex nibbles that a list of created nodes stores. -/
def suffixNibblesOf (nodes : List TrieNode) : Nat := (nodes.map TrieNode.suffixNibbles).sum

theorem grown_payload_table : ∀ depth, depth < 63 → (128 + depth) * (64 - depth) ≤ 8192 := by decide

theorem split_payload_table : ∀ depth, depth < 63 → (129 + depth) * (63 - depth) ≤ 8192 := by decide

/-- Each well-formed node that meets the size bound stores at most 8192 suffix nibbles. -/
theorem node_stores_at_most_8192_nibbles (node : TrieNode) (hWellFormed : node.WellFormed) (hSizeBound : node.SizeBound) :
    node.suffixNibbles ≤ 8192 := by
  unfold TrieNode.suffixNibbles digestNibbleCount
  by_cases hDeepest : node.depth = maximumPrefixNibbles
  · have hCount := deepest_node_holds_at_most_sixteen node hWellFormed hDeepest
    rw [hDeepest]
    unfold maximumPrefixNibbles
    omega
  · have hDepth : node.depth < maximumPrefixNibbles := by
      have := hWellFormed.depthIsAtMostMaximumPrefix
      omega
    have hCount := hSizeBound hDepth
    unfold replayNodeSplitThreshold at hCount
    unfold maximumPrefixNibbles at hDepth
    exact Nat.le_trans (Nat.mul_le_mul_right _ hCount) (grown_payload_table node.depth hDepth)

theorem sum_map_add (keys : List Nat) (left right : Nat → Nat) :
    (keys.map (fun key => left key + right key)).sum = (keys.map left).sum + (keys.map right).sum := by
  induction keys with
  | nil => rfl
  | cons key rest ih => simp only [List.map_cons, List.sum_cons, ih]; omega

theorem sum_indicator_of_ge (bound target : Nat) (hAbove : bound ≤ target) :
    ((List.range bound).map (fun key => if target = key then 1 else 0)).sum = 0 := by
  induction bound with
  | zero => rfl
  | succ bound ih =>
    rw [List.range_succ, List.map_append, List.sum_append, ih (by omega)]
    simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil]
    rw [ite_eq_right (by omega)]
    omega

theorem sum_indicator_of_lt (bound target : Nat) (hBelow : target < bound) :
    ((List.range bound).map (fun key => if target = key then 1 else 0)).sum = 1 := by
  induction bound with
  | zero => omega
  | succ bound ih =>
    rw [List.range_succ, List.map_append, List.sum_append]
    simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil]
    by_cases hLast : target = bound
    · rw [ite_eq_left hLast, sum_indicator_of_ge bound target (by omega)]
      omega
    · rw [ite_eq_right hLast, ih (by omega)]
      omega

/-- The 16 buckets of a split partition the suffixes. -/
theorem bucket_lengths_sum (bucketOf : Nat → Nat) (bound : Nat) (values : List Nat)
    (hBelow : ∀ value ∈ values, bucketOf value < bound) :
    ((List.range bound).map (fun nibble => (values.filter (fun value => bucketOf value == nibble)).length)).sum =
      values.length := by
  induction values with
  | nil =>
    simp only [List.filter_nil, List.length_nil]
    generalize List.range bound = nibbles
    induction nibbles with
    | nil => rfl
    | cons nibble rest ih => simp only [List.map_cons, List.sum_cons, ih]
  | cons value rest ih =>
    have hRest := ih (fun other hOther => hBelow other (List.mem_cons_of_mem _ hOther))
    have hStep : ∀ nibble, ((value :: rest).filter (fun other => bucketOf other == nibble)).length =
        (if bucketOf value = nibble then 1 else 0) + (rest.filter (fun other => bucketOf other == nibble)).length := by
      intro nibble
      by_cases hBucket : bucketOf value = nibble
      · simp [hBucket]; omega
      · simp [hBucket]
    simp only [hStep]
    rw [sum_map_add, hRest, sum_indicator_of_lt bound _ (hBelow value List.mem_cons_self)]
    simp only [List.length_cons]
    omega

theorem split_children_suffixNibbles (depth : Nat) (suffixes : List Nat)
    (hBelow : ∀ value ∈ suffixes, firstNibbleOfSuffix depth value < 16) :
    suffixNibblesOf ((List.range 16).map (splitChildOf depth suffixes)) = suffixes.length * (63 - depth) := by
  unfold suffixNibblesOf
  have hEach : ∀ nibble, (splitChildOf depth suffixes nibble).suffixNibbles =
      (suffixes.filter (fun value => firstNibbleOfSuffix depth value == nibble)).length * (63 - depth) := by
    intro nibble
    unfold TrieNode.suffixNibbles splitChildOf digestNibbleCount
    simp only [List.length_map]
    congr 1
    omega
  rw [List.map_map]
  have hFun : (TrieNode.suffixNibbles ∘ splitChildOf depth suffixes) =
      (fun nibble => (suffixes.filter (fun value => firstNibbleOfSuffix depth value == nibble)).length * (63 - depth)) := by
    funext nibble
    exact hEach nibble
  rw [hFun, ← bucket_lengths_sum (firstNibbleOfSuffix depth) 16 suffixes hBelow]
  generalize 63 - depth = width
  generalize List.range 16 = nibbles
  induction nibbles with
  | nil => simp
  | cons nibble rest ih => simp only [List.map_cons, List.sum_cons, ih, Nat.add_mul]

/-- One consume on a well-formed, size-bounded node creates at most 8192 suffix nibbles in total. -/
theorem consume_writes_at_most_8192_nibbles (node : TrieNode) (suffix : Nat) (result : TrieConsumeResult)
    (hWellFormed : node.WellFormed) (hSizeBound : node.SizeBound) (hSuffix : suffix < suffixSpaceAtDepth node.depth)
    (hConsumed : consumeSuffixIntoTrieNode node suffix = .ok result) :
    suffixNibblesOf result.createdNodes ≤ 8192 := by
  have hCreatedFacts := consume_keeps_wellFormed node suffix result hWellFormed hSuffix hConsumed
  have hCreatedBounds := consume_keeps_sizeBound node suffix result hWellFormed hSizeBound hConsumed
  unfold consumeSuffixIntoTrieNode at hConsumed
  by_cases hMember : suffix ∈ node.consumed
  · simp [hMember] at hConsumed
  rw [ite_eq_right hMember] at hConsumed
  by_cases hGrows : node.consumed.length < replayNodeSplitThreshold ∨ node.depth = maximumPrefixNibbles
  · rw [ite_eq_left hGrows] at hConsumed
    cases hConsumed
    have hGrown := node_stores_at_most_8192_nibbles _ (hCreatedFacts _ (List.mem_singleton.2 rfl))
      (hCreatedBounds _ (List.mem_singleton.2 rfl))
    simpa [suffixNibblesOf, TrieConsumeResult.createdNodes] using hGrown
  · rw [ite_eq_right hGrows] at hConsumed
    cases hConsumed
    have hDepth : node.depth < maximumPrefixNibbles := by
      have := hWellFormed.depthIsAtMostMaximumPrefix
      omega
    have hBelow : ∀ value ∈ suffix :: node.consumed, firstNibbleOfSuffix node.depth value < 16 := by
      intro value hValue
      apply firstNibble_lt_sixteen node.depth value hWellFormed.depthIsAtMostMaximumPrefix
      rcases List.mem_cons.1 hValue with rfl | hOld
      · exact hSuffix
      · exact hWellFormed.suffixesFitDepth value hOld
    simp only [TrieConsumeResult.createdNodes]
    rw [split_children_suffixNibbles node.depth _ hBelow]
    have hParent := hSizeBound hDepth
    simp only [List.length_cons]
    unfold replayNodeSplitThreshold at hParent
    unfold maximumPrefixNibbles at hDepth
    exact Nat.le_trans (Nat.mul_le_mul_right _ (by omega)) (split_payload_table node.depth hDepth)

/-! ### Every reachable node -/

/-- Nodes that a trie can hold. A root is made by `ClaimReplayRoot`, `ClaimGuardianGovernanceReplayRoot`
(State.daml:783-788, :806-810, empty) or by genesis (Setup.daml:102-123, at most 128 suffixes). Every other node is
created by a consume of any suffix that the attacker chooses. -/
inductive TrieNodeIsReachable : TrieNode → Prop where
  | root (node : TrieNode) (hDepth : node.depth = 0) (hWellFormed : node.WellFormed)
      (hCount : node.consumed.length ≤ replayNodeSplitThreshold) : TrieNodeIsReachable node
  | created (parent : TrieNode) (suffix : Nat) (result : TrieConsumeResult) (created : TrieNode)
      (hParent : TrieNodeIsReachable parent) (hSuffix : suffix < suffixSpaceAtDepth parent.depth)
      (hConsumed : consumeSuffixIntoTrieNode parent suffix = .ok result) (hCreated : created ∈ result.createdNodes) :
      TrieNodeIsReachable created

theorem reachable_node_wellFormed_and_sizeBound (node : TrieNode) (hReachable : TrieNodeIsReachable node) :
    node.WellFormed ∧ node.SizeBound := by
  induction hReachable with
  | root node hDepth hWellFormed hCount =>
    exact ⟨hWellFormed, fun _ => by rw [hDepth]; exact hCount⟩
  | created parent suffix result created _ hSuffix hConsumed hCreated ih =>
    exact ⟨consume_keeps_wellFormed parent suffix result ih.1 hSuffix hConsumed created hCreated,
      consume_keeps_sizeBound parent suffix result ih.1 ih.2 hConsumed created hCreated⟩

/-- Main bound: whatever digests an attacker submits, each trie node holds at most 190 suffixes and at most 8192
suffix nibbles, and each consume creates at most 8192 suffix nibbles. -/
theorem replay_trie_node_and_write_bounds (node : TrieNode) (hReachable : TrieNodeIsReachable node) :
    node.consumed.length ≤ 190 ∧ node.suffixNibbles ≤ 8192 ∧
    ∀ suffix result, suffix < suffixSpaceAtDepth node.depth →
      consumeSuffixIntoTrieNode node suffix = .ok result → suffixNibblesOf result.createdNodes ≤ 8192 := by
  obtain ⟨hWellFormed, hSizeBound⟩ := reachable_node_wellFormed_and_sizeBound node hReachable
  exact ⟨node_holds_at_most_190 node hWellFormed hSizeBound, node_stores_at_most_8192_nibbles node hWellFormed hSizeBound,
    fun suffix result hSuffix hConsumed =>
      consume_writes_at_most_8192_nibbles node suffix result hWellFormed hSizeBound hSuffix hConsumed⟩

/-! ### Witness: an over-full child exists -/

/-- A root with 128 suffixes whose first nibble is 0. -/
def overfullWitnessRoot : TrieNode := { depth := 0, consumed := List.range 128 }

/-- Length of the first child after the witness consume, if the consume splits. -/
def overfullWitnessFirstChildLength : Option Nat :=
  match consumeSuffixIntoTrieNode overfullWitnessRoot 128 with
  | .ok (.nodeSplits childNodes) => childNodes.head?.map (fun child => child.consumed.length)
  | _ => none

/-- With digests that share a first nibble, a split makes a child with 129 suffixes, above the threshold.
`node_holds_at_most_190` is therefore not `≤ 128`. -/
theorem split_can_create_overfull_child : overfullWitnessFirstChildLength = some 129 := by
  set_option maxRecDepth 100000 in decide

end PartD.TrieNodeBounds
