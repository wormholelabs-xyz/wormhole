/-
P7.6: replay namespaces (Replay.daml) and the consume wrappers of State.daml.
A Daml `Text` is its list of code points (`List Char`); `T.length`, `T.isPrefixOf` and `T.drop` count code points.
-/
import ReplayRegistry.TrieInvariant

namespace ReplayRegistry

/-- Daml `Text` of a replay namespace, as code points. -/
abbrev NamespaceText := List Char

/-- Daml `coreReplayNamespacePrefix`. -/
def coreReplayNamespacePrefix : NamespaceText := "wormhole-core:".toList

/-- Daml `claimedRootsNamespace`. -/
def claimedRootsNamespace : NamespaceText := "wormhole-core:replay-roots".toList

/-- Daml `coreGovernanceReplayNamespace`. -/
def coreGovernanceReplayNamespace : NamespaceText := "wormhole-core:governance".toList

/-- Daml `nttManagerReplayNamespacePrefix`. -/
def nttManagerReplayNamespacePrefix : NamespaceText := "ntt:".toList

/-- Daml `nttGovernanceReplayNamespacePrefix`. -/
def nttGovernanceReplayNamespacePrefix : NamespaceText := "ntt-governance:".toList

/-- Daml `nttReplayNamespaceHashNibbles`. -/
def nttReplayNamespaceHashNibbles : Nat := 64

/-- Daml `replayNamespaceMinLength`. -/
def replayNamespaceMinLength : Nat := 1

/-- Daml `replayNamespaceMaxLength`. -/
def replayNamespaceMaxLength : Nat := 128

/-- Daml `checkIsLowercaseHex` (code-point comparison). -/
def checkIsLowercaseHex (text : List Char) : Bool :=
  text.all (fun codePoint => decide (('0' ≤ codePoint ∧ codePoint ≤ '9') ∨ ('a' ≤ codePoint ∧ codePoint ≤ 'f')))

/-- Daml `checkReplayNamespaceLengthIsInBounds`. -/
def checkReplayNamespaceLengthIsInBounds (namespaceText : NamespaceText) : Bool :=
  decide (replayNamespaceMinLength ≤ namespaceText.length ∧ namespaceText.length ≤ replayNamespaceMaxLength)

/-- Daml `checkReplayNamespaceIsPrefixedHash`. -/
def checkReplayNamespaceIsPrefixedHash (namespacePrefix namespaceText : NamespaceText) : Bool :=
  namespacePrefix.isPrefixOf namespaceText
    && namespaceText.length == namespacePrefix.length + nttReplayNamespaceHashNibbles
    && checkIsLowercaseHex (namespaceText.drop namespacePrefix.length)

/-- Daml `checkReplayNamespaceIsNttManager`. -/
def checkReplayNamespaceIsNttManager (namespaceText : NamespaceText) : Bool :=
  checkReplayNamespaceIsPrefixedHash nttManagerReplayNamespacePrefix namespaceText

/-- Daml `checkReplayNamespaceIsNttGovernance`. -/
def checkReplayNamespaceIsNttGovernance (namespaceText : NamespaceText) : Bool :=
  checkReplayNamespaceIsPrefixedHash nttGovernanceReplayNamespacePrefix namespaceText

/-- Daml `checkReplayNamespaceIsNttGuardianGovernanceTrie`. -/
def checkReplayNamespaceIsNttGuardianGovernanceTrie (namespaceText : NamespaceText) : Bool :=
  checkReplayNamespaceIsNttManager namespaceText || checkReplayNamespaceIsNttGovernance namespaceText

/-- Daml `checkReplayNamespaceIsGuardianGovernanceOwned`. -/
def checkReplayNamespaceIsGuardianGovernanceOwned (namespaceText : NamespaceText) : Bool :=
  namespaceText == claimedRootsNamespace
    || namespaceText == coreGovernanceReplayNamespace
    || checkReplayNamespaceIsNttGuardianGovernanceTrie namespaceText

/-- Daml `checkReplayNamespaceIsOutsideTheCore`. -/
def checkReplayNamespaceIsOutsideTheCore (namespaceText : NamespaceText) : Bool :=
  !coreReplayNamespacePrefix.isPrefixOf namespaceText

/-! ### Namespace classes -/

theorem first_char_of_isPrefixOf {namespacePrefix namespaceText : NamespaceText} {first : Char}
    {rest : List Char} (hprefix : namespacePrefix = first :: rest)
    (h : namespacePrefix.isPrefixOf namespaceText = true) : namespaceText.head? = some first := by
  obtain ⟨tail, rfl⟩ := (List.isPrefixOf_iff_prefix.1 h)
  subst hprefix; rfl

theorem nttGuardianGovernanceTrie_starts_with_n (namespaceText : NamespaceText)
    (h : checkReplayNamespaceIsNttGuardianGovernanceTrie namespaceText = true) : namespaceText.head? = some 'n' := by
  simp only [checkReplayNamespaceIsNttGuardianGovernanceTrie, checkReplayNamespaceIsNttManager,
    checkReplayNamespaceIsNttGovernance, checkReplayNamespaceIsPrefixedHash, Bool.or_eq_true, Bool.and_eq_true] at h
  rcases h with ⟨⟨hprefix, _⟩, _⟩ | ⟨⟨hprefix, _⟩, _⟩
  · exact first_char_of_isPrefixOf (by rfl) hprefix
  · exact first_char_of_isPrefixOf (by rfl) hprefix

theorem core_namespace_starts_with_w (namespaceText : NamespaceText)
    (h : coreReplayNamespacePrefix.isPrefixOf namespaceText = true) : namespaceText.head? = some 'w' :=
  first_char_of_isPrefixOf (by rfl) h

/-- P7.6: an NTT guardianGovernance trie namespace is never a core namespace. -/
theorem nttGuardianGovernanceTrie_namespace_is_outside_the_core (namespaceText : NamespaceText)
    (h : checkReplayNamespaceIsNttGuardianGovernanceTrie namespaceText = true) :
    coreReplayNamespacePrefix.isPrefixOf namespaceText = false := by
  cases hcore : coreReplayNamespacePrefix.isPrefixOf namespaceText
  · rfl
  · have hn := nttGuardianGovernanceTrie_starts_with_n namespaceText h
    have hw := core_namespace_starts_with_w namespaceText hcore
    rw [hn] at hw; cases hw

theorem claimedRootsNamespace_is_core : coreReplayNamespacePrefix.isPrefixOf claimedRootsNamespace = true := by
  decide

theorem coreGovernanceReplayNamespace_is_core :
    coreReplayNamespacePrefix.isPrefixOf coreGovernanceReplayNamespace = true := by
  decide

theorem claimedRootsNamespace_ne_coreGovernanceReplayNamespace :
    claimedRootsNamespace ≠ coreGovernanceReplayNamespace := by
  decide

theorem nttManager_and_nttGovernance_are_disjoint (namespaceText : NamespaceText) :
    ¬ (checkReplayNamespaceIsNttManager namespaceText = true ∧ checkReplayNamespaceIsNttGovernance namespaceText = true) := by
  rintro ⟨hmanager, hgovernance⟩
  simp only [checkReplayNamespaceIsNttManager, checkReplayNamespaceIsNttGovernance, checkReplayNamespaceIsPrefixedHash,
    Bool.and_eq_true] at hmanager hgovernance
  obtain ⟨managerTail, hmanagerEq⟩ := List.isPrefixOf_iff_prefix.1 hmanager.1.1
  obtain ⟨governanceTail, hgovernanceEq⟩ := List.isPrefixOf_iff_prefix.1 hgovernance.1.1
  rw [← hgovernanceEq] at hmanagerEq
  have := congrArg (fun text => text[3]?) hmanagerEq
  simp [nttManagerReplayNamespacePrefix, nttGovernanceReplayNamespacePrefix] at this

/-- P7.6: the classes claimedRoots, coreGovernance, ntt manager and ntt governance are pairwise disjoint,
and the two core classes are not outside the core. -/
theorem guardianGovernance_namespace_classes_are_pairwise_disjoint (namespaceText : NamespaceText) :
    ¬ (namespaceText = claimedRootsNamespace ∧ namespaceText = coreGovernanceReplayNamespace) ∧
    ¬ (namespaceText = claimedRootsNamespace ∧ checkReplayNamespaceIsNttGuardianGovernanceTrie namespaceText = true) ∧
    ¬ (namespaceText = coreGovernanceReplayNamespace ∧ checkReplayNamespaceIsNttGuardianGovernanceTrie namespaceText = true) ∧
    ¬ (checkReplayNamespaceIsNttManager namespaceText = true ∧ checkReplayNamespaceIsNttGovernance namespaceText = true) ∧
    ¬ (namespaceText = claimedRootsNamespace ∧ checkReplayNamespaceIsOutsideTheCore namespaceText = true) ∧
    ¬ (namespaceText = coreGovernanceReplayNamespace ∧ checkReplayNamespaceIsOutsideTheCore namespaceText = true) := by
  refine ⟨?_, ?_, ?_, nttManager_and_nttGovernance_are_disjoint namespaceText, ?_, ?_⟩
  · rintro ⟨h1, h2⟩; exact claimedRootsNamespace_ne_coreGovernanceReplayNamespace (h1 ▸ h2)
  · rintro ⟨rfl, h⟩
    have := nttGuardianGovernanceTrie_namespace_is_outside_the_core _ h
    rw [claimedRootsNamespace_is_core] at this; cases this
  · rintro ⟨rfl, h⟩
    have := nttGuardianGovernanceTrie_namespace_is_outside_the_core _ h
    rw [coreGovernanceReplayNamespace_is_core] at this; cases this
  · rintro ⟨rfl, h⟩; simp [checkReplayNamespaceIsOutsideTheCore, claimedRootsNamespace_is_core] at h
  · rintro ⟨rfl, h⟩; simp [checkReplayNamespaceIsOutsideTheCore, coreGovernanceReplayNamespace_is_core] at h

/-- The NTT classes lie outside the core: "outside the core" is not disjoint from them. -/
theorem nttGuardianGovernanceTrie_namespaces_are_outside_the_core (namespaceText : NamespaceText)
    (h : checkReplayNamespaceIsNttGuardianGovernanceTrie namespaceText = true) :
    checkReplayNamespaceIsOutsideTheCore namespaceText = true := by
  simp [checkReplayNamespaceIsOutsideTheCore, nttGuardianGovernanceTrie_namespace_is_outside_the_core _ h]

/-- Concrete witness: `"ntt:" ++ 64 × '0'` is an NTT manager namespace and is outside the core. -/
def nttManagerNamespaceWitness : NamespaceText := nttManagerReplayNamespacePrefix ++ List.replicate 64 '0'

theorem nttManagerNamespaceWitness_is_nttManager_and_outside_the_core :
    checkReplayNamespaceIsNttManager nttManagerNamespaceWitness = true ∧
      checkReplayNamespaceIsOutsideTheCore nttManagerNamespaceWitness = true := by
  decide

/-! ### Node templates and the consume wrappers of State.daml -/

/-- Daml template `GuardianGovernanceReplayNode`; `trieNode` holds the fields `prefix` and `consumed`. -/
structure GuardianGovernanceReplayNode (Party : Type) where
  guardianGovernance : Party
  namespaceText : NamespaceText
  trieNode : TrieNodeContent

/-- Daml template `ReplayNode`; `trieNode` holds the fields `prefix` and `consumed`. -/
structure ReplayNode (Party : Type) where
  consumer : Party
  guardianGovernance : Party
  namespaceText : NamespaceText
  trieNode : TrieNodeContent

variable {Party : Type} [DecidableEq Party]

/-- The `ensure` conjuncts of `GuardianGovernanceReplayNode` on the fields a consume copies. -/
def guardianGovernanceReplayNodeOtherFieldsAreWellFormed (node : GuardianGovernanceReplayNode Party) : Bool :=
  checkReplayNamespaceIsGuardianGovernanceOwned node.namespaceText && checkReplayNamespaceLengthIsInBounds node.namespaceText

/-- The `ensure` conjuncts of `ReplayNode` on the fields a consume copies. -/
def replayNodeOtherFieldsAreWellFormed (node : ReplayNode Party) : Bool :=
  decide (node.consumer ≠ node.guardianGovernance) && checkReplayNamespaceLengthIsInBounds node.namespaceText

/-- Daml choice `ConsumeGuardianGovernanceDigest`: created nodes and the node of the returned cid. -/
def exerciseConsumeGuardianGovernanceDigest (node : GuardianGovernanceReplayNode Party) (digest : NibbleText) :
    Except ReplayFailure (List (GuardianGovernanceReplayNode Party) × GuardianGovernanceReplayNode Party) := do
  let (createdNodes, returnedNode) ←
    exerciseConsumeDigest (guardianGovernanceReplayNodeOtherFieldsAreWellFormed node) node.trieNode digest
  let withFields := fun (content : TrieNodeContent) => { node with trieNode := content }
  pure (createdNodes.map withFields, withFields returnedNode)

/-- Daml choice `ConsumeDigest`. -/
def exerciseConsumeReplayDigest (node : ReplayNode Party) (digest : NibbleText) :
    Except ReplayFailure (List (ReplayNode Party) × ReplayNode Party) := do
  let (createdNodes, returnedNode) ←
    exerciseConsumeDigest (replayNodeOtherFieldsAreWellFormed node) node.trieNode digest
  let withFields := fun (content : TrieNodeContent) => { node with trieNode := content }
  pure (createdNodes.map withFields, withFields returnedNode)

/-- Daml `assertMsg` in `Update`. -/
def assertWrapperCheck (condition : Bool) (message : String) : Except ReplayFailure Unit :=
  if condition then .ok () else .error (.wrapperCheckFails message)

/-- Daml `checkGuardianGovernanceReplayNodeRecordsDigest`. -/
def checkGuardianGovernanceReplayNodeRecordsDigest (node : GuardianGovernanceReplayNode Party) (digest : NibbleText) :
    Except ReplayFailure Bool :=
  checkTrieNodeRecordsDigest node.trieNode.nodePrefix node.trieNode.consumed digest

/-- Daml `consumeGovernanceDigest`; `governanceNode` is the fetched `governanceReplayNodeCid`. -/
def consumeGovernanceDigest (guardianGovernance : Party) (governanceNode : GuardianGovernanceReplayNode Party)
    (digest : NibbleText) :
    Except ReplayFailure (List (GuardianGovernanceReplayNode Party) × GuardianGovernanceReplayNode Party) := do
  assertWrapperCheck (decide (governanceNode.guardianGovernance = guardianGovernance))
    "governance replay node guardianGovernance mismatch"
  assertWrapperCheck (governanceNode.namespaceText == coreGovernanceReplayNamespace)
    "governance replay node namespace mismatch"
  assertWrapperCheck (governanceNode.trieNode.nodePrefix.isPrefixOf digest)
    "governance replay node does not cover the VAA digest"
  let alreadyRecorded ← checkGuardianGovernanceReplayNodeRecordsDigest governanceNode digest
  assertWrapperCheck (!alreadyRecorded) "governance: action already consumed"
  let (createdNodes, recordingNode) ← exerciseConsumeGuardianGovernanceDigest governanceNode digest
  let recorded ← checkGuardianGovernanceReplayNodeRecordsDigest recordingNode digest
  assertWrapperCheck recorded "governance: VAA digest not recorded"
  assertWrapperCheck (recordingNode.namespaceText == coreGovernanceReplayNamespace)
    "governance replay node namespace changed"
  pure (createdNodes, recordingNode)

/-- Daml `consumeNttGuardianGovernanceTrieDigest`; `replayNode` is the fetched `replayNodeCid`. -/
def consumeNttGuardianGovernanceTrieDigest (guardianGovernance : Party) (namespaceText : NamespaceText)
    (replayNode : GuardianGovernanceReplayNode Party) (digest : NibbleText) :
    Except ReplayFailure (List (GuardianGovernanceReplayNode Party) × GuardianGovernanceReplayNode Party) := do
  assertWrapperCheck (checkReplayNamespaceIsNttGuardianGovernanceTrie namespaceText)
    "replay namespace is not an NTT guardianGovernance trie"
  assertWrapperCheck (decide (replayNode.guardianGovernance = guardianGovernance))
    "replay node guardianGovernance mismatch"
  assertWrapperCheck (replayNode.namespaceText == namespaceText) "replay node namespace mismatch"
  let (createdNodes, recordingNode) ← exerciseConsumeGuardianGovernanceDigest replayNode digest
  let recorded ← checkGuardianGovernanceReplayNodeRecordsDigest recordingNode digest
  assertWrapperCheck recorded "replay node did not record the VAA digest"
  assertWrapperCheck (recordingNode.namespaceText == namespaceText) "replay node namespace changed"
  pure (createdNodes, recordingNode)

/-- Daml `consumeClaimedRootDigest`; `claimedRootsNode` is the fetched `claimedRootsNodeCid`. -/
def consumeClaimedRootDigest (guardianGovernance : Party) (claimedRootsNode : GuardianGovernanceReplayNode Party)
    (pairDigest : NibbleText) :
    Except ReplayFailure (List (GuardianGovernanceReplayNode Party) × GuardianGovernanceReplayNode Party) := do
  assertWrapperCheck (decide (claimedRootsNode.guardianGovernance = guardianGovernance))
    "claimed roots node guardianGovernance mismatch"
  assertWrapperCheck (claimedRootsNode.namespaceText == claimedRootsNamespace) "claimed roots node namespace mismatch"
  let (createdNodes, recordingNode) ← exerciseConsumeGuardianGovernanceDigest claimedRootsNode pairDigest
  let recorded ← checkGuardianGovernanceReplayNodeRecordsDigest recordingNode pairDigest
  assertWrapperCheck recorded "claimed roots tree did not record the pair"
  assertWrapperCheck (recordingNode.namespaceText == claimedRootsNamespace) "claimed roots tree changed namespace"
  pure (createdNodes, recordingNode)

/-- Daml `VerifyAndConsumeVAA` after `verifyEncoded`: the replay checks and the `ConsumeDigest` exercise.
`replayNode` is the fetched `replayNodeCid`; `digest` is `vaa.hash`. -/
def verifyAndConsumeVaaReplayStep (guardianGovernance consumer : Party) (namespaceText : NamespaceText)
    (replayNode : ReplayNode Party) (digest : NibbleText) :
    Except ReplayFailure (List (ReplayNode Party) × ReplayNode Party) := do
  assertWrapperCheck (decide (consumer ≠ guardianGovernance)) "replay consumer is guardianGovernance"
  assertWrapperCheck (checkReplayNamespaceIsOutsideTheCore namespaceText) "replay namespace is reserved for the core"
  assertWrapperCheck (decide (replayNode.consumer = consumer)) "replay node consumer mismatch"
  assertWrapperCheck (replayNode.namespaceText == namespaceText) "replay node namespace mismatch"
  assertWrapperCheck (decide (replayNode.guardianGovernance = guardianGovernance))
    "replay node guardianGovernance mismatch"
  exerciseConsumeReplayDigest replayNode digest

/-! ### Wrapper theorems -/

theorem assertWrapperCheck_bind_ok {α : Type} {condition : Bool} {message : String}
    {continuation : Unit → Except ReplayFailure α} {result : α}
    (h : (assertWrapperCheck condition message >>= continuation) = .ok result) :
    condition = true ∧ continuation () = .ok result := by
  unfold assertWrapperCheck at h
  cases condition
  · cases h
  · exact ⟨rfl, h⟩

theorem except_bind_ok {ε α β : Type} {first : Except ε α} {continuation : α → Except ε β} {result : β}
    (h : (first >>= continuation) = .ok result) : ∃ value, first = .ok value ∧ continuation value = .ok result := by
  cases first with
  | error failure => cases h
  | ok value => exact ⟨value, rfl, h⟩

omit [DecidableEq Party] in
theorem exerciseConsumeGuardianGovernanceDigest_keeps_fields (node : GuardianGovernanceReplayNode Party)
    (digest : NibbleText) (createdNodes : List (GuardianGovernanceReplayNode Party))
    (recordingNode : GuardianGovernanceReplayNode Party)
    (h : exerciseConsumeGuardianGovernanceDigest node digest = .ok (createdNodes, recordingNode)) :
    (∀ created ∈ createdNodes, created.guardianGovernance = node.guardianGovernance ∧
        created.namespaceText = node.namespaceText) ∧
      recordingNode.guardianGovernance = node.guardianGovernance ∧ recordingNode.namespaceText = node.namespaceText := by
  unfold exerciseConsumeGuardianGovernanceDigest at h
  obtain ⟨⟨created, returned⟩, _, hpure⟩ := except_bind_ok h
  cases hpure
  refine ⟨?_, rfl, rfl⟩
  intro member hmember
  simp only [List.mem_map] at hmember
  obtain ⟨_, _, rfl⟩ := hmember
  exact ⟨rfl, rfl⟩

/-- P7.6: `consumeGovernanceDigest` consumes only into a node of the core governance trie of `guardianGovernance`,
and every node it creates stays in that trie. -/
theorem consumeGovernanceDigest_only_consumes_into_core_governance_trie (guardianGovernance : Party)
    (governanceNode : GuardianGovernanceReplayNode Party) (digest : NibbleText)
    (createdNodes : List (GuardianGovernanceReplayNode Party)) (recordingNode : GuardianGovernanceReplayNode Party)
    (h : consumeGovernanceDigest guardianGovernance governanceNode digest = .ok (createdNodes, recordingNode)) :
    governanceNode.guardianGovernance = guardianGovernance ∧
      governanceNode.namespaceText = coreGovernanceReplayNamespace ∧
      exerciseConsumeGuardianGovernanceDigest governanceNode digest = .ok (createdNodes, recordingNode) ∧
      ∀ created ∈ createdNodes, created.guardianGovernance = guardianGovernance ∧
        created.namespaceText = coreGovernanceReplayNamespace := by
  unfold consumeGovernanceDigest at h
  obtain ⟨hparty, h⟩ := assertWrapperCheck_bind_ok h
  obtain ⟨hnamespace, h⟩ := assertWrapperCheck_bind_ok h
  obtain ⟨_, h⟩ := assertWrapperCheck_bind_ok h
  obtain ⟨_, _, h⟩ := except_bind_ok h
  obtain ⟨_, h⟩ := assertWrapperCheck_bind_ok h
  obtain ⟨⟨created, recording⟩, hexercise, h⟩ := except_bind_ok h
  obtain ⟨_, _, h⟩ := except_bind_ok h
  obtain ⟨_, h⟩ := assertWrapperCheck_bind_ok h
  obtain ⟨_, h⟩ := assertWrapperCheck_bind_ok h
  cases h
  have hpartyEq : governanceNode.guardianGovernance = guardianGovernance := of_decide_eq_true hparty
  have hnamespaceEq : governanceNode.namespaceText = coreGovernanceReplayNamespace := by simpa using hnamespace
  refine ⟨hpartyEq, hnamespaceEq, hexercise, ?_⟩
  intro member hmember
  obtain ⟨hfields, _⟩ := exerciseConsumeGuardianGovernanceDigest_keeps_fields _ _ _ _ hexercise
  rw [(hfields member hmember).1, (hfields member hmember).2]
  exact ⟨hpartyEq, hnamespaceEq⟩

/-- P7.6: `consumeNttGuardianGovernanceTrieDigest` consumes only into an NTT trie node of `guardianGovernance`,
never into a core namespace. -/
theorem consumeNttGuardianGovernanceTrieDigest_never_consumes_into_core_namespace (guardianGovernance : Party)
    (namespaceText : NamespaceText) (replayNode : GuardianGovernanceReplayNode Party) (digest : NibbleText)
    (createdNodes : List (GuardianGovernanceReplayNode Party)) (recordingNode : GuardianGovernanceReplayNode Party)
    (h : consumeNttGuardianGovernanceTrieDigest guardianGovernance namespaceText replayNode digest
      = .ok (createdNodes, recordingNode)) :
    checkReplayNamespaceIsNttGuardianGovernanceTrie replayNode.namespaceText = true ∧
      coreReplayNamespacePrefix.isPrefixOf replayNode.namespaceText = false ∧
      replayNode.namespaceText = namespaceText ∧ replayNode.guardianGovernance = guardianGovernance ∧
      exerciseConsumeGuardianGovernanceDigest replayNode digest = .ok (createdNodes, recordingNode) := by
  unfold consumeNttGuardianGovernanceTrieDigest at h
  obtain ⟨hntt, h⟩ := assertWrapperCheck_bind_ok h
  obtain ⟨hparty, h⟩ := assertWrapperCheck_bind_ok h
  obtain ⟨hnamespace, h⟩ := assertWrapperCheck_bind_ok h
  obtain ⟨⟨created, recording⟩, hexercise, h⟩ := except_bind_ok h
  obtain ⟨_, _, h⟩ := except_bind_ok h
  obtain ⟨_, h⟩ := assertWrapperCheck_bind_ok h
  obtain ⟨_, h⟩ := assertWrapperCheck_bind_ok h
  cases h
  have hnamespaceEq : replayNode.namespaceText = namespaceText := by simpa using hnamespace
  rw [hnamespaceEq]
  exact ⟨hntt, nttGuardianGovernanceTrie_namespace_is_outside_the_core _ hntt, rfl, of_decide_eq_true hparty,
    hexercise⟩

/-- P7.6: `consumeClaimedRootDigest` consumes only into the claimed-roots tree of `guardianGovernance`. -/
theorem consumeClaimedRootDigest_only_consumes_into_claimed_roots_tree (guardianGovernance : Party)
    (claimedRootsNode : GuardianGovernanceReplayNode Party) (pairDigest : NibbleText)
    (createdNodes : List (GuardianGovernanceReplayNode Party)) (recordingNode : GuardianGovernanceReplayNode Party)
    (h : consumeClaimedRootDigest guardianGovernance claimedRootsNode pairDigest = .ok (createdNodes, recordingNode)) :
    claimedRootsNode.guardianGovernance = guardianGovernance ∧ claimedRootsNode.namespaceText = claimedRootsNamespace ∧
      exerciseConsumeGuardianGovernanceDigest claimedRootsNode pairDigest = .ok (createdNodes, recordingNode) := by
  unfold consumeClaimedRootDigest at h
  obtain ⟨hparty, h⟩ := assertWrapperCheck_bind_ok h
  obtain ⟨hnamespace, h⟩ := assertWrapperCheck_bind_ok h
  obtain ⟨⟨created, recording⟩, hexercise, h⟩ := except_bind_ok h
  obtain ⟨_, _, h⟩ := except_bind_ok h
  obtain ⟨_, h⟩ := assertWrapperCheck_bind_ok h
  obtain ⟨_, h⟩ := assertWrapperCheck_bind_ok h
  cases h
  exact ⟨of_decide_eq_true hparty, by simpa using hnamespace, hexercise⟩

/-- P7.6: `VerifyAndConsumeVAA` rejects every core namespace: a success consumes into a `ReplayNode` of
`consumer` outside the core, so never into the claimed-roots tree or the core governance trie. -/
theorem verifyAndConsumeVaa_rejects_every_core_namespace (guardianGovernance consumer : Party)
    (namespaceText : NamespaceText) (replayNode : ReplayNode Party) (digest : NibbleText)
    (createdNodes : List (ReplayNode Party)) (recordingNode : ReplayNode Party)
    (h : verifyAndConsumeVaaReplayStep guardianGovernance consumer namespaceText replayNode digest
      = .ok (createdNodes, recordingNode)) :
    coreReplayNamespacePrefix.isPrefixOf namespaceText = false ∧ replayNode.namespaceText = namespaceText ∧
      namespaceText ≠ claimedRootsNamespace ∧ namespaceText ≠ coreGovernanceReplayNamespace ∧
      replayNode.consumer = consumer ∧ consumer ≠ guardianGovernance ∧
      replayNode.guardianGovernance = guardianGovernance := by
  unfold verifyAndConsumeVaaReplayStep at h
  obtain ⟨hconsumer, h⟩ := assertWrapperCheck_bind_ok h
  obtain ⟨houtside, h⟩ := assertWrapperCheck_bind_ok h
  obtain ⟨hnodeConsumer, h⟩ := assertWrapperCheck_bind_ok h
  obtain ⟨hnamespace, h⟩ := assertWrapperCheck_bind_ok h
  obtain ⟨hparty, _⟩ := assertWrapperCheck_bind_ok h
  have hcore : coreReplayNamespacePrefix.isPrefixOf namespaceText = false := by
    simpa [checkReplayNamespaceIsOutsideTheCore] using houtside
  refine ⟨hcore, by simpa using hnamespace, ?_, ?_, of_decide_eq_true hnodeConsumer, of_decide_eq_true hconsumer,
    of_decide_eq_true hparty⟩
  · rintro rfl; rw [claimedRootsNamespace_is_core] at hcore; cases hcore
  · rintro rfl; rw [coreGovernanceReplayNamespace_is_core] at hcore; cases hcore

end ReplayRegistry

#print axioms ReplayRegistry.nttGuardianGovernanceTrie_namespace_is_outside_the_core
#print axioms ReplayRegistry.guardianGovernance_namespace_classes_are_pairwise_disjoint
#print axioms ReplayRegistry.nttGuardianGovernanceTrie_namespaces_are_outside_the_core
#print axioms ReplayRegistry.nttManagerNamespaceWitness_is_nttManager_and_outside_the_core
#print axioms ReplayRegistry.consumeGovernanceDigest_only_consumes_into_core_governance_trie
#print axioms ReplayRegistry.consumeNttGuardianGovernanceTrieDigest_never_consumes_into_core_namespace
#print axioms ReplayRegistry.consumeClaimedRootDigest_only_consumes_into_claimed_roots_tree
#print axioms ReplayRegistry.verifyAndConsumeVaa_rejects_every_core_namespace
