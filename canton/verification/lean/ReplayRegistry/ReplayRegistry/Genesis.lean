/-
P8.5: the genesis claimed-roots node (Setup.daml `mkInitialClaimedRootsNode`) and the root claims of
State.daml (`consumeClaimedRootDigestAndChargeClaimFee`, `ClaimReplayRoot`, `ClaimGuardianGovernanceReplayRoot`).
-/
import ReplayRegistry.Encoding

namespace ReplayRegistry

noncomputable section

variable {Party : Type} [DecidableEq Party]

/-- Daml `mkInitialClaimedRootsNode`. -/
def mkInitialClaimedRootsNode (keccak : HexBytes → HexBytes) (partyToText : Party → List Char)
    (guardianGovernance : Party) (governanceNamespaces : List NamespaceText) :
    Except ReplayFailure (GuardianGovernanceReplayNode Party) := do
  let rootPrefix ← parseDigestNibblePrefix []
  let claimSuffixes ← (coreGovernanceReplayNamespace :: governanceNamespaces).mapM (fun governanceNamespace => do
    let claimDigest ← claimedRootDigest keccak partyToText guardianGovernance governanceNamespace
    parseDigestNibbleSuffix claimDigest)
  pure { guardianGovernance := guardianGovernance, namespaceText := claimedRootsNamespace,
         trieNode := { nodePrefix := rootPrefix, consumed := setFromList claimSuffixes } }

/-- Daml `consumeClaimedRootDigestAndChargeClaimFee`. `claimFeeIsAtLeastMinimum` is
`registry.claimFee >= minimumClaimFee`; `chargeClaimFee` stands for the steps after the consume
(`GetGuardianGovernance`, `ChargeFee` and their checks). -/
def consumeClaimedRootDigestAndChargeClaimFee (keccak : HexBytes → HexBytes) (partyToText : Party → List Char)
    (registryGuardianGovernance expectedGuardianGovernance consumer : Party) (namespaceText : NamespaceText)
    (claimFeeIsAtLeastMinimum : Bool) (claimedRootsNode : GuardianGovernanceReplayNode Party)
    (chargeClaimFee : Except ReplayFailure Unit) : Except ReplayFailure Unit := do
  assertWrapperCheck (decide (expectedGuardianGovernance = registryGuardianGovernance))
    "replay root registry guardianGovernance mismatch"
  assertWrapperCheck (decide (namespaceText.length ≥ replayNamespaceMinLength)) "replay namespace must not be empty"
  assertWrapperCheck (decide (namespaceText.length ≤ replayNamespaceMaxLength)) "replay namespace exceeds 128 chars"
  assertWrapperCheck (checkReplayNamespaceIsOutsideTheCore namespaceText) "replay namespace is reserved for the core"
  assertWrapperCheck claimFeeIsAtLeastMinimum "claim fee below minimumClaimFee"
  let pairDigest ← claimedRootDigest keccak partyToText consumer namespaceText
  let _ ← consumeClaimedRootDigest registryGuardianGovernance claimedRootsNode pairDigest
  chargeClaimFee

/-- Daml `ClaimReplayRoot` up to the root `create`. -/
def claimReplayRoot (keccak : HexBytes → HexBytes) (partyToText : Party → List Char)
    (registryGuardianGovernance expectedGuardianGovernance consumer : Party) (namespaceText : NamespaceText)
    (claimFeeIsAtLeastMinimum : Bool) (claimedRootsNode : GuardianGovernanceReplayNode Party)
    (chargeClaimFee : Except ReplayFailure Unit) : Except ReplayFailure Unit := do
  assertWrapperCheck (decide (consumer ≠ registryGuardianGovernance)) "replay consumer is guardianGovernance"
  consumeClaimedRootDigestAndChargeClaimFee keccak partyToText registryGuardianGovernance expectedGuardianGovernance
    consumer namespaceText claimFeeIsAtLeastMinimum claimedRootsNode chargeClaimFee

/-- Daml `ClaimGuardianGovernanceReplayRoot` up to the root `create`. -/
def claimGuardianGovernanceReplayRoot (keccak : HexBytes → HexBytes) (partyToText : Party → List Char)
    (registryGuardianGovernance expectedGuardianGovernance : Party) (namespaceText : NamespaceText)
    (claimFeeIsAtLeastMinimum : Bool) (claimedRootsNode : GuardianGovernanceReplayNode Party)
    (chargeClaimFee : Except ReplayFailure Unit) : Except ReplayFailure Unit := do
  assertWrapperCheck (checkReplayNamespaceIsNttGuardianGovernanceTrie namespaceText)
    "replay namespace is not an NTT guardianGovernance trie"
  consumeClaimedRootDigestAndChargeClaimFee keccak partyToText registryGuardianGovernance expectedGuardianGovernance
    registryGuardianGovernance namespaceText claimFeeIsAtLeastMinimum claimedRootsNode chargeClaimFee

/-! ### Helper lemmas -/

theorem mem_setFromList_iff {α : Type} [DecidableEq α] (elements : List α) (candidate : α) :
    candidate ∈ setFromList elements ↔ candidate ∈ elements := by
  induction elements with
  | nil => simp [setFromList]
  | cons head rest ih =>
    simp only [setFromList, List.foldr_cons] at ih ⊢
    rw [mem_setInsert_iff, ih, List.mem_cons]

theorem nodup_setFromList {α : Type} [DecidableEq α] (elements : List α) : (setFromList elements).Nodup := by
  induction elements with
  | nil => exact List.nodup_nil
  | cons head rest ih =>
    simp only [setFromList, List.foldr_cons] at ih ⊢
    exact nodup_setInsert _ _ ih

theorem mapM_except_ok_members {α β ε : Type} (function : α → Except ε β) :
    ∀ (elements : List α) (results : List β), elements.mapM function = .ok results →
      (∀ result ∈ results, ∃ element ∈ elements, function element = .ok result) ∧
      (∀ element ∈ elements, ∃ result ∈ results, function element = .ok result) := by
  intro elements
  induction elements with
  | nil =>
    intro results h
    cases h
    simp
  | cons head rest ih =>
    intro results h
    rw [List.mapM_cons] at h
    obtain ⟨headResult, hhead, h⟩ := except_bind_ok h
    obtain ⟨restResults, hrest, h⟩ := except_bind_ok h
    cases h
    obtain ⟨hforward, hbackward⟩ := ih restResults hrest
    constructor
    · intro result hresult
      simp only [List.mem_cons] at hresult
      rcases hresult with rfl | hresult
      · exact ⟨head, List.mem_cons_self, hhead⟩
      · obtain ⟨element, helement, hok⟩ := hforward result hresult
        exact ⟨element, List.mem_cons_of_mem _ helement, hok⟩
    · intro element helement
      simp only [List.mem_cons] at helement
      rcases helement with rfl | helement
      · exact ⟨headResult, List.mem_cons_self, hhead⟩
      · obtain ⟨result, hresult, hok⟩ := hbackward element helement
        exact ⟨result, List.mem_cons_of_mem _ hresult, hok⟩

omit [DecidableEq Party] in
theorem claimSuffix_of_ok (keccak : HexBytes → HexBytes) (partyToText : Party → List Char)
    (guardianGovernance : Party) (governanceNamespace : NamespaceText) (suffix : NibbleText)
    (h : (do
      let claimDigest ← claimedRootDigest keccak partyToText guardianGovernance governanceNamespace
      parseDigestNibbleSuffix claimDigest) = Except.ok suffix) :
    claimedRootDigest keccak partyToText guardianGovernance governanceNamespace = .ok suffix ∧ suffix.length = 64 := by
  obtain ⟨claimDigest, hdigest, hparse⟩ := except_bind_ok h
  obtain ⟨_, _, _, _, hlength, _⟩ := claimedRootDigest_ok_inversion _ _ _ _ _ hdigest
  rw [parseDigestNibbleSuffix_of_length _ (by omega) (by omega)] at hparse
  cases hparse
  exact ⟨hdigest, hlength⟩

/-! ### Genesis claimed-roots node -/

omit [DecidableEq Party] in
/-- P8.5: the genesis claimed-roots node is well formed, covers the whole digest space alone, and records
exactly the claim digests of (guardianGovernance, namespace) for `coreGovernanceReplayNamespace` and each
given governance namespace. -/
theorem genesis_claimed_roots_node_records_exactly_the_governance_claims (keccak : HexBytes → HexBytes)
    (partyToText : Party → List Char) (guardianGovernance : Party) (governanceNamespaces : List NamespaceText)
    (genesisNode : GuardianGovernanceReplayNode Party)
    (h : mkInitialClaimedRootsNode keccak partyToText guardianGovernance governanceNamespaces = .ok genesisNode) :
    genesisNode.guardianGovernance = guardianGovernance ∧ genesisNode.namespaceText = claimedRootsNamespace ∧
      TrieIsWellFormed [genesisNode.trieNode] ∧ TrieIsPartitioned [genesisNode.trieNode] ∧
      ∀ digest, TrieRecordsDigest [genesisNode.trieNode] digest ↔
        ∃ governanceNamespace ∈ coreGovernanceReplayNamespace :: governanceNamespaces,
          claimedRootDigest keccak partyToText guardianGovernance governanceNamespace = .ok digest := by
  unfold mkInitialClaimedRootsNode at h
  rw [parseDigestNibblePrefix_of_length [] (by simp), except_ok_bind] at h
  obtain ⟨claimSuffixes, hsuffixes, h⟩ := except_bind_ok h
  cases h
  obtain ⟨hforward, hbackward⟩ := mapM_except_ok_members _ _ _ hsuffixes
  have hsuffixLength : ∀ suffix ∈ claimSuffixes, suffix.length = 64 := by
    intro suffix hsuffix
    obtain ⟨_, _, hok⟩ := hforward suffix hsuffix
    exact (claimSuffix_of_ok _ _ _ _ _ hok).2
  refine ⟨rfl, rfl, ?_, ?_, ?_⟩
  · intro node hnode
    simp only [List.mem_singleton] at hnode
    subst hnode
    apply wellFormed_of_shape _ (by simp)
    · intro suffix hsuffix
      rw [mem_setFromList_iff] at hsuffix
      simpa using hsuffixLength suffix hsuffix
    · exact nodup_setFromList _
  · intro digest _
    simp [coveringNodeCount, nodeCoversDigest, List.isPrefixOf]
  · intro digest
    constructor
    · rintro ⟨node, hnode, suffix, hsuffix, hdigest⟩
      simp only [List.mem_singleton] at hnode
      subst hnode
      simp only [List.nil_append] at hdigest
      subst hdigest
      rw [mem_setFromList_iff] at hsuffix
      obtain ⟨governanceNamespace, hmem, hok⟩ := hforward _ hsuffix
      exact ⟨governanceNamespace, hmem, (claimSuffix_of_ok _ _ _ _ _ hok).1⟩
    · rintro ⟨governanceNamespace, hmem, hdigest⟩
      obtain ⟨suffix, hsuffix, hok⟩ := hbackward governanceNamespace hmem
      have hsame := (claimSuffix_of_ok _ _ _ _ _ hok).1
      rw [hdigest] at hsame
      cases hsame
      exact ⟨_, List.mem_singleton_self _, digest, (mem_setFromList_iff _ _).2 hsuffix, rfl⟩

omit [DecidableEq Party] in
/-- A `ConsumeGuardianGovernanceDigest` on a node with well-formed fields is the content-level exercise. -/
theorem exerciseConsumeGuardianGovernanceDigest_projects_to_content (node : GuardianGovernanceReplayNode Party)
    (hfields : guardianGovernanceReplayNodeOtherFieldsAreWellFormed node = true) (digest : NibbleText)
    (createdNodes : List (GuardianGovernanceReplayNode Party)) (recordingNode : GuardianGovernanceReplayNode Party)
    (h : exerciseConsumeGuardianGovernanceDigest node digest = .ok (createdNodes, recordingNode)) :
    exerciseConsumeDigest true node.trieNode digest
      = .ok (createdNodes.map (·.trieNode), recordingNode.trieNode) := by
  unfold exerciseConsumeGuardianGovernanceDigest at h
  rw [hfields] at h
  obtain ⟨⟨createdContents, returnedContent⟩, hexercise, hpure⟩ := except_bind_ok h
  cases hpure
  rw [hexercise]
  simp [List.map_map, Function.comp_def]

omit [DecidableEq Party] in
/-- P8.5 with P7.3: on a claimed-roots trie reachable from the genesis node by consume and archive steps, a
consume of the claim digest of (guardianGovernance, namespace), for any namespace recorded at genesis, fails on
every active node. -/
theorem genesis_claims_fail_on_every_reachable_claimed_roots_node (keccak : HexBytes → HexBytes)
    (partyToText : Party → List Char) (guardianGovernance : Party) (governanceNamespaces : List NamespaceText)
    (genesisNode : GuardianGovernanceReplayNode Party)
    (hgenesis : mkInitialClaimedRootsNode keccak partyToText guardianGovernance governanceNamespaces = .ok genesisNode)
    (trie : List TrieNodeContent) (actions : List TrieStepAction)
    (hreachable : TrieIsReachableFrom [genesisNode.trieNode] trie actions)
    (governanceNamespace : NamespaceText) (hmem : governanceNamespace ∈ coreGovernanceReplayNamespace :: governanceNamespaces)
    (claimDigest : NibbleText)
    (hclaimDigest : claimedRootDigest keccak partyToText guardianGovernance governanceNamespace = .ok claimDigest)
    (node : TrieNodeContent) (hnode : node ∈ trie) :
    consumeDigestIntoTrieNode node.nodePrefix node.consumed claimDigest
      = .error (if nodeCoversDigest node claimDigest then .digestAlreadyConsumed else .nodeDoesNotCoverDigest) := by
  obtain ⟨_, _, hwf, hpartitioned, hrecords⟩ :=
    genesis_claimed_roots_node_records_exactly_the_governance_claims _ _ _ _ _ hgenesis
  exact ever_recorded_digest_fails_on_every_active_node_of_reachable_trie _ hwf
    (partitioned_trie_has_at_most_one_covering_node _ hpartitioned) trie actions hreachable claimDigest
    (Or.inl ((hrecords claimDigest).2 ⟨governanceNamespace, hmem, hclaimDigest⟩)) node hnode

/-- P8.5 for the claim choice: `ClaimGuardianGovernanceReplayRoot` of a namespace recorded at genesis fails on
every node of a claimed-roots trie reachable from the genesis node by consume and archive steps. -/
theorem claimGuardianGovernanceReplayRoot_of_genesis_namespace_fails (keccak : HexBytes → HexBytes)
    (partyToText : Party → List Char) (guardianGovernance expectedGuardianGovernance : Party)
    (governanceNamespaces : List NamespaceText) (genesisNode : GuardianGovernanceReplayNode Party)
    (hgenesis : mkInitialClaimedRootsNode keccak partyToText guardianGovernance governanceNamespaces = .ok genesisNode)
    (trie : List TrieNodeContent) (actions : List TrieStepAction)
    (hreachable : TrieIsReachableFrom [genesisNode.trieNode] trie actions)
    (governanceNamespace : NamespaceText) (hmem : governanceNamespace ∈ governanceNamespaces)
    (claimFeeIsAtLeastMinimum : Bool) (claimedRootsNode : GuardianGovernanceReplayNode Party)
    (hclaimedRootsNode : claimedRootsNode.trieNode ∈ trie) (chargeClaimFee : Except ReplayFailure Unit) :
    ∀ result, claimGuardianGovernanceReplayRoot keccak partyToText guardianGovernance expectedGuardianGovernance
      governanceNamespace claimFeeIsAtLeastMinimum claimedRootsNode chargeClaimFee ≠ .ok result := by
  intro result h
  unfold claimGuardianGovernanceReplayRoot consumeClaimedRootDigestAndChargeClaimFee at h
  obtain ⟨_, h⟩ := assertWrapperCheck_bind_ok h
  obtain ⟨_, h⟩ := assertWrapperCheck_bind_ok h
  obtain ⟨_, h⟩ := assertWrapperCheck_bind_ok h
  obtain ⟨_, h⟩ := assertWrapperCheck_bind_ok h
  obtain ⟨_, h⟩ := assertWrapperCheck_bind_ok h
  obtain ⟨_, h⟩ := assertWrapperCheck_bind_ok h
  obtain ⟨claimDigest, hclaimDigest, h⟩ := except_bind_ok h
  obtain ⟨⟨createdNodes, recordingNode⟩, hconsume, _⟩ := except_bind_ok h
  obtain ⟨_, hnamespace, hexercise⟩ :=
    consumeClaimedRootDigest_only_consumes_into_claimed_roots_tree _ _ _ _ _ hconsume
  have hfields : guardianGovernanceReplayNodeOtherFieldsAreWellFormed claimedRootsNode = true := by
    rw [guardianGovernanceReplayNodeOtherFieldsAreWellFormed, hnamespace]; decide
  have hcontent := exerciseConsumeGuardianGovernanceDigest_projects_to_content _ hfields _ _ _ hexercise
  have hfail := genesis_claims_fail_on_every_reachable_claimed_roots_node keccak partyToText guardianGovernance
    governanceNamespaces genesisNode hgenesis trie actions hreachable governanceNamespace
    (List.mem_cons_of_mem _ hmem) claimDigest hclaimDigest claimedRootsNode.trieNode hclaimedRootsNode
  simp only [exerciseConsumeDigest, hfail, except_error_bind] at hcontent
  cases hcontent

/-- Both root claims reject every core namespace, so no claim targets the claimed-roots tree or the core
governance trie. -/
theorem consumeClaimedRootDigestAndChargeClaimFee_rejects_core_namespace (keccak : HexBytes → HexBytes)
    (partyToText : Party → List Char) (registryGuardianGovernance expectedGuardianGovernance consumer : Party)
    (namespaceText : NamespaceText) (hcore : coreReplayNamespacePrefix.isPrefixOf namespaceText = true)
    (claimFeeIsAtLeastMinimum : Bool) (claimedRootsNode : GuardianGovernanceReplayNode Party)
    (chargeClaimFee : Except ReplayFailure Unit) :
    ∀ result, consumeClaimedRootDigestAndChargeClaimFee keccak partyToText registryGuardianGovernance
      expectedGuardianGovernance consumer namespaceText claimFeeIsAtLeastMinimum claimedRootsNode chargeClaimFee
      ≠ .ok result := by
  intro result h
  unfold consumeClaimedRootDigestAndChargeClaimFee at h
  obtain ⟨_, h⟩ := assertWrapperCheck_bind_ok h
  obtain ⟨_, h⟩ := assertWrapperCheck_bind_ok h
  obtain ⟨_, h⟩ := assertWrapperCheck_bind_ok h
  obtain ⟨houtside, _⟩ := assertWrapperCheck_bind_ok h
  simp [checkReplayNamespaceIsOutsideTheCore, hcore] at houtside

omit [DecidableEq Party] in
/-- An integrator claim (`ClaimReplayRoot`, consumer ≠ guardianGovernance) consumes a claim digest that differs
from every claim digest of guardianGovernance, unless the two named claim preimages are a keccak collision. So no integrator
claim pre-empts an NTT root claim of guardianGovernance. -/
theorem integrator_claim_digest_differs_from_guardianGovernance_claim_digest (keccak : HexBytes → HexBytes)
    (partyToText : Party → List Char)
    (partyToTextIsInjective : ∀ first second, partyToText first = partyToText second → first = second)
    (guardianGovernance consumer : Party) (hconsumer : consumer ≠ guardianGovernance)
    (namespaceText guardianGovernanceNamespace : NamespaceText) (digest : NibbleText)
    (hconsumerDigest : claimedRootDigest keccak partyToText consumer namespaceText = .ok digest)
    (hguardianGovernanceDigest :
      claimedRootDigest keccak partyToText guardianGovernance guardianGovernanceNamespace = .ok digest) :
    ∃ preimage otherPreimage,
      claimedRootPreimage (partyToText consumer) namespaceText = .ok preimage ∧
      claimedRootPreimage (partyToText guardianGovernance) guardianGovernanceNamespace = .ok otherPreimage ∧
      IsKeccakCollision keccak preimage otherPreimage := by
  rcases claimedRootDigest_injective_or_keccak_collision keccak partyToText partyToTextIsInjective _ _ _ _ _
      hconsumerDigest hguardianGovernanceDigest with ⟨hsame, _⟩ | hcollision
  · exact absurd hsame hconsumer
  · exact hcollision

end

end ReplayRegistry

#print axioms ReplayRegistry.genesis_claimed_roots_node_records_exactly_the_governance_claims
#print axioms ReplayRegistry.genesis_claims_fail_on_every_reachable_claimed_roots_node
#print axioms ReplayRegistry.claimGuardianGovernanceReplayRoot_of_genesis_namespace_fails
#print axioms ReplayRegistry.consumeClaimedRootDigestAndChargeClaimFee_rejects_core_namespace
#print axioms ReplayRegistry.integrator_claim_digest_differs_from_guardianGovernance_claim_digest
