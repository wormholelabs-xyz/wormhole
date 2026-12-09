import VaaGovernance.GovernanceInvariant

/-! P5 (a): safety of `governanceOutcomeFor`, and liveness of its redundant post-checks. -/

namespace VaaGovernance

/-- P5 (a): an accepted governance VAA names and verifies against the current set and comes from the governance emitter. -/
theorem governanceOutcome_accepted_implies_verified_by_current_set_and_governance_emitter
    (crypto : CryptoPrimitives) (parsers : WireFormatParsers) (before : CoreState) (now : Time)
    (encodedVaa : EncodedVaa) (outcome : GovernanceOutcome)
    (hAccepted : governanceOutcomeFor crypto parsers before now encodedVaa = .ok outcome) :
    ∃ vaa currentSet, parsers.parseVAA encodedVaa = .ok vaa ∧
      vaa.guardianSetIndex = before.guardianSetIndex ∧
      before.guardianSets.lookup before.guardianSetIndex = some currentSet ∧
      verifyVAA crypto currentSet vaa now = .ok () ∧
      vaa.emitterChain = before.governanceChainId ∧ vaa.emitterAddress = before.governanceContract ∧
      outcome.vaaDigest = vaa.hash := by
  obtain ⟨vaa, currentSet, action, applied, hSteps⟩ := (governanceOutcomeFor_ok_iff ..).1 hAccepted
  refine ⟨vaa, currentSet, hSteps.vaaParsed, hSteps.signedByCurrentSetIndex, hSteps.currentSetFound,
    hSteps.verifiedAgainstCurrentSet, hSteps.emitterChainIsGovernanceChain, hSteps.emitterAddressIsGovernanceContract, ?_⟩
  rw [hSteps.outcomeIsBuilt]

/-- P5 (a) with P1: an accepted governance VAA carries a quorum of distinct verified signers of the active current set. -/
theorem governanceOutcome_accepted_implies_quorum_of_current_set
    (crypto : CryptoPrimitives) (Signed : GuardianPublicKey → VaaDigest → Prop)
    (hUnforgeable : Secp256k1VerifyImpliesSigned crypto Signed)
    (parsers : WireFormatParsers) (before : CoreState) (now : Time) (encodedVaa : EncodedVaa)
    (outcome : GovernanceOutcome) (hLive : CoreStateIsLive crypto before)
    (hAccepted : governanceOutcomeFor crypto parsers before now encodedVaa = .ok outcome) :
    ∃ vaa currentSet, parsers.parseVAA encodedVaa = .ok vaa ∧
      before.guardianSets.lookup before.guardianSetIndex = some currentSet ∧
      outcome.vaaDigest = vaa.hash ∧
      isActiveAt currentSet now = true ∧
      ∃ signers : List (Nat × GuardianPublicKey),
        (signers.length : Int) ≥ quorum (numGuardians currentSet) ∧
        (signers.map Prod.fst).Pairwise (· < ·) ∧
        (signers.map Prod.snd).Pairwise (· ≠ ·) ∧
        (∀ signer ∈ signers, signer.1 < currentSet.members.length) ∧
        ∀ signer ∈ signers, SignerIsVerified crypto Signed currentSet vaa.hash signer := by
  obtain ⟨vaa, currentSet, hParsed, _, hLookup, hVerified, _, _, hDigest⟩ :=
    governanceOutcome_accepted_implies_verified_by_current_set_and_governance_emitter crypto parsers before now
      encodedVaa outcome hAccepted
  have hWellFormed : checkGuardianSetMembersAreWellFormed crypto currentSet.members = .ok () :=
    (checkGuardianSetMembersAreWellFormed_ok_iff crypto _).2
      ((ensureHolds_of_live hLive).guardianSetsAreConsistent.2.2 _ (OrderedMap.lookup_some_mem _ _ _ hLookup)).2.2.2
  obtain ⟨hActive, hSigners⟩ := verifyVaa_accepted_implies_quorum_of_distinct_signers crypto Signed hUnforgeable
    currentSet vaa now hWellFormed hVerified
  exact ⟨vaa, currentSet, hParsed, hLookup, hDigest, hActive, hSigners⟩

/-- P1 at the choice level: `verifyEncoded` accepts only a VAA with a quorum of distinct verified signers of the stored,
active set it names. -/
theorem verifyEncoded_accepted_implies_quorum_of_named_stored_set
    (crypto : CryptoPrimitives) (Signed : GuardianPublicKey → VaaDigest → Prop)
    (hUnforgeable : Secp256k1VerifyImpliesSigned crypto Signed)
    (parsers : WireFormatParsers) (coreState : CoreState) (now : Time) (encodedVaa : EncodedVaa) (vaa : VAA)
    (hLive : CoreStateIsLive crypto coreState)
    (hAccepted : verifyEncoded crypto parsers coreState encodedVaa now = .ok vaa) :
    parsers.parseVAA encodedVaa = .ok vaa ∧
    ∃ signingSet, coreState.guardianSets.lookup vaa.guardianSetIndex = some signingSet ∧
      isActiveAt signingSet now = true ∧
      ∃ signers : List (Nat × GuardianPublicKey),
        (signers.length : Int) ≥ quorum (numGuardians signingSet) ∧
        (signers.map Prod.fst).Pairwise (· < ·) ∧
        (signers.map Prod.snd).Pairwise (· ≠ ·) ∧
        (∀ signer ∈ signers, signer.1 < signingSet.members.length) ∧
        ∀ signer ∈ signers, SignerIsVerified crypto Signed signingSet vaa.hash signer := by
  unfold verifyEncoded at hAccepted
  rw [except_bind_ok_iff] at hAccepted
  obtain ⟨parsedVaa, hParsed, hAccepted⟩ := hAccepted
  rw [except_bind_ok_iff] at hAccepted
  obtain ⟨signingSet, hSigningSet, hAccepted⟩ := hAccepted
  rw [unit_bind_ok_iff] at hAccepted
  obtain ⟨hVerified, hResult⟩ := hAccepted
  simp only [pure, Except.pure, Except.ok.injEq] at hResult
  subst hResult
  have hLookup := (optionalToEither_ok_iff _ _ _).1 hSigningSet
  have hWellFormed : checkGuardianSetMembersAreWellFormed crypto signingSet.members = .ok () :=
    (checkGuardianSetMembersAreWellFormed_ok_iff crypto _).2
      ((ensureHolds_of_live hLive).guardianSetsAreConsistent.2.2 _ (OrderedMap.lookup_some_mem _ _ _ hLookup)).2.2.2
  obtain ⟨hActive, hSigners⟩ := verifyVaa_accepted_implies_quorum_of_distinct_signers crypto Signed hUnforgeable
    signingSet parsedVaa now hWellFormed hVerified
  exact ⟨hParsed, signingSet, hLookup, hActive, hSigners⟩

theorem steps_of_parsed {crypto : CryptoPrimitives} {parsers : WireFormatParsers} {before : CoreState} {now : Time}
    {encodedVaa : EncodedVaa} {outcome : GovernanceOutcome} {vaa : VAA} {action : GovernanceAction}
    (hAccepted : governanceOutcomeFor crypto parsers before now encodedVaa = .ok outcome)
    (hParsed : parsers.parseVAA encodedVaa = .ok vaa) (hAction : parsers.parseGovernance vaa.payload = .ok action) :
    ∃ currentSet applied, GovernanceOutcomeSteps crypto parsers before now encodedVaa outcome vaa currentSet action applied := by
  obtain ⟨vaa', currentSet, action', applied, hSteps⟩ := (governanceOutcomeFor_ok_iff ..).1 hAccepted
  have hSameVaa : vaa' = vaa := by
    have := hSteps.vaaParsed.symm.trans hParsed; cases this; rfl
  subst hSameVaa
  have hSameAction : action' = action := by
    have := hSteps.actionParsed.symm.trans hAction; cases this; rfl
  subst hSameAction
  exact ⟨currentSet, applied, hSteps⟩

/-- Entries of the upgraded sets above the replaced index: only the new set. -/
theorem upgradedGuardianSets_higher_entries (crypto : CryptoPrimitives) (before : CoreState) (now : Time)
    (currentSet : GuardianSet) (newIndex : Int) (newKeys : List GuardianAddress) (hLive : CoreStateIsLive crypto before)
    (hNewIndex : newIndex = before.guardianSetIndex + 1) (storedEntry : Int × GuardianSet)
    (hMem : storedEntry ∈ upgradedGuardianSets before now currentSet newIndex newKeys)
    (hHigher : before.guardianSetIndex < storedEntry.1) :
    storedEntry = (newIndex, upgradedGuardianSet before newKeys) := by
  have hNe : newIndex ≠ before.guardianSetIndex := by omega
  have hSorted := upgradedGuardianSets_ascending before now currentSet newIndex newKeys hLive.1
  have hEntryLookup := (OrderedMap.lookup_some_iff_mem storedEntry.1 storedEntry.2 _ hSorted).2 hMem
  rw [lookup_upgradedGuardianSets before now currentSet newIndex newKeys hNe] at hEntryLookup
  by_cases hIsNew : storedEntry.1 = newIndex
  · rw [ite_eq_left hIsNew] at hEntryLookup
    obtain ⟨key, value⟩ := storedEntry
    simp only at hIsNew hEntryLookup
    rw [hIsNew, Option.some.inj hEntryLookup]
  · rw [ite_eq_right hIsNew] at hEntryLookup
    have hNotCurrent : storedEntry.1 ≠ before.guardianSetIndex := by omega
    rw [ite_eq_right hNotCurrent] at hEntryLookup
    have := ((ensureHolds_of_live hLive).guardianSetsAreConsistent.2.2 _
      (OrderedMap.lookup_some_mem _ _ _ hEntryLookup)).2.1
    simp only at this
    omega

/-- P5 (a): a GuardianSetUpgrade raises the index by exactly one, installs the VAA's addresses as a set with no expiry,
gives the replaced set an expiry one day after `now` and keeps it, and keeps or drops every other set unchanged. -/
theorem guardianSetUpgrade_accepted_installs_next_set (crypto : CryptoPrimitives) (parsers : WireFormatParsers)
    (before : CoreState) (now : Time) (encodedVaa : EncodedVaa) (outcome : GovernanceOutcome) (vaa : VAA)
    (chain newIndex : Int) (newKeys : List GuardianAddress) (hLive : CoreStateIsLive crypto before)
    (hAccepted : governanceOutcomeFor crypto parsers before now encodedVaa = .ok outcome)
    (hParsed : parsers.parseVAA encodedVaa = .ok vaa)
    (hAction : parsers.parseGovernance vaa.payload = .ok (.guardianSetUpgrade chain newIndex newKeys)) :
    outcome.successor.guardianSetIndex = before.guardianSetIndex + 1 ∧
    newIndex = before.guardianSetIndex + 1 ∧
    (∃ newSet, outcome.successor.guardianSets.lookup outcome.successor.guardianSetIndex = some newSet ∧
      newSet.expirationTime = none ∧ guardianAddressesOf newSet = newKeys) ∧
    (∃ replacedSet, before.guardianSets.lookup before.guardianSetIndex = some replacedSet ∧
      outcome.successor.guardianSets.lookup before.guardianSetIndex =
        some { replacedSet with expirationTime := some (now + 86400 * 1000000) }) ∧
    (∀ storedIndex storedSet, outcome.successor.guardianSets.lookup storedIndex = some storedSet →
      storedIndex = outcome.successor.guardianSetIndex ∨ storedIndex = before.guardianSetIndex ∨
      before.guardianSets.lookup storedIndex = some storedSet) := by
  obtain ⟨_, applied, hSteps⟩ := steps_of_parsed hAccepted hParsed hAction
  obtain ⟨_, hIndex, _, hSameAddresses, _, currentSet, hLookup, hApplied⟩ :=
    (applyGovernance_guardianSetUpgrade_ok_iff ..).1 hSteps.actionApplied
  have hNe : newIndex ≠ before.guardianSetIndex := by omega
  have hSorted := upgradedGuardianSets_ascending before now currentSet newIndex newKeys hLive.1
  have hPrunedSorted := pruned_ascending now _ hSorted
  have hLookupUpgraded := lookup_upgradedGuardianSets before now currentSet newIndex newKeys hNe
  rw [hSteps.outcomeIsBuilt, hApplied]
  simp only [prunedSuccessor]
  have hNewMem : (newIndex, upgradedGuardianSet before newKeys) ∈ upgradedGuardianSets before now currentSet newIndex newKeys :=
    OrderedMap.lookup_some_mem _ _ _ (by rw [hLookupUpgraded]; simp)
  have hReplacedMem : (before.guardianSetIndex, replacedGuardianSet currentSet now) ∈
      upgradedGuardianSets before now currentSet newIndex newKeys :=
    OrderedMap.lookup_some_mem _ _ _ (by rw [hLookupUpgraded, ite_eq_right (Ne.symm hNe)]; simp)
  have hNewKept : (newIndex, upgradedGuardianSet before newKeys) ∈
      pruneStoredGuardianSets now (upgradedGuardianSets before now currentSet newIndex newKeys) := by
    apply prune_keeps_active_entry_with_few_higher_keys now _ hSorted _ 0 (by decide) hNewMem
    · simp [isActiveAt, upgradedGuardianSet]
    · rw [List.filter_eq_nil_iff.2]
      · exact Nat.le_refl _
      · intro other hOther hHigher
        simp only [decide_eq_true_eq] at hHigher
        have hOtherMem := (List.mem_filter.1 hOther).1
        have := upgradedGuardianSets_higher_entries crypto before now currentSet newIndex newKeys hLive hIndex other
          hOtherMem (by omega)
        rw [this] at hHigher
        simp at hHigher
  have hReplacedKept : (before.guardianSetIndex, replacedGuardianSet currentSet now) ∈
      pruneStoredGuardianSets now (upgradedGuardianSets before now currentSet newIndex newKeys) := by
    apply prune_keeps_active_entry_with_few_higher_keys now _ hSorted _ 1 (by decide) hReplacedMem
    · exact isActiveAt_expiryOfReplacedGuardianSet currentSet.members now
    · have hHigherNodup : (((upgradedGuardianSets before now currentSet newIndex newKeys).filter
          (fun other => isActiveAt other.2 now)).filter
          (fun other => decide (before.guardianSetIndex < other.1))).Nodup :=
        (nodup_of_ascending hSorted).sublist (List.filter_sublist.trans List.filter_sublist)
      have hSubset : (((upgradedGuardianSets before now currentSet newIndex newKeys).filter
          (fun other => isActiveAt other.2 now)).filter
          (fun other => decide (before.guardianSetIndex < other.1))) ⊆
            [(newIndex, upgradedGuardianSet before newKeys)] := by
        intro other hOther
        have hOtherFacts := List.mem_filter.1 hOther
        have hOtherMem := (List.mem_filter.1 hOtherFacts.1).1
        have hHigher : before.guardianSetIndex < other.1 := by simpa using hOtherFacts.2
        rw [upgradedGuardianSets_higher_entries crypto before now currentSet newIndex newKeys hLive hIndex other
          hOtherMem hHigher]
        simp
      have := hHigherNodup.length_le_of_subset hSubset
      simpa using this
  refine ⟨hIndex, hIndex, ⟨upgradedGuardianSet before newKeys,
    (OrderedMap.lookup_some_iff_mem _ _ _ hPrunedSorted).2 hNewKept, rfl, hSameAddresses⟩,
    ⟨currentSet, hLookup, (OrderedMap.lookup_some_iff_mem _ _ _ hPrunedSorted).2 hReplacedKept⟩, ?_⟩
  intro storedIndex storedSet hStored
  have hStoredMem := (pruned_sublist now _ hSorted).subset (OrderedMap.lookup_some_mem _ _ _ hStored)
  have hStoredLookup := (OrderedMap.lookup_some_iff_mem _ _ _ hSorted).2 hStoredMem
  rw [hLookupUpgraded] at hStoredLookup
  by_cases hIsNew : storedIndex = newIndex
  · exact Or.inl hIsNew
  · rw [ite_eq_right hIsNew] at hStoredLookup
    by_cases hIsCurrent : storedIndex = before.guardianSetIndex
    · exact Or.inr (Or.inl hIsCurrent)
    · rw [ite_eq_right hIsCurrent] at hStoredLookup
      exact Or.inr (Or.inr hStoredLookup)

/-- P5 (a): every action other than GuardianSetUpgrade keeps the index and only prunes the stored sets. -/
theorem governance_other_than_upgrade_keeps_index_and_only_prunes (crypto : CryptoPrimitives)
    (parsers : WireFormatParsers) (before : CoreState) (now : Time) (encodedVaa : EncodedVaa)
    (outcome : GovernanceOutcome) (vaa : VAA) (action : GovernanceAction)
    (hAccepted : governanceOutcomeFor crypto parsers before now encodedVaa = .ok outcome)
    (hParsed : parsers.parseVAA encodedVaa = .ok vaa) (hAction : parsers.parseGovernance vaa.payload = .ok action)
    (hNotUpgrade : ∀ chain newIndex newKeys, action ≠ .guardianSetUpgrade chain newIndex newKeys) :
    outcome.successor.guardianSetIndex = before.guardianSetIndex ∧
    outcome.successor.guardianSets = pruneStoredGuardianSets now before.guardianSets := by
  obtain ⟨_, applied, hSteps⟩ := steps_of_parsed hAccepted hParsed hAction
  rw [hSteps.outcomeIsBuilt]
  have hApplied := hSteps.actionApplied
  cases action with
  | guardianSetUpgrade chain newIndex newKeys => exact absurd rfl (hNotUpgrade chain newIndex newKeys)
  | setMessageFee chain fee =>
    obtain ⟨_, _, rfl⟩ := (applyGovernance_setMessageFee_ok_iff ..).1 hApplied
    exact ⟨rfl, rfl⟩
  | transferFees chain amount recipient =>
    obtain ⟨_, rfl⟩ := (applyGovernance_transferFees_ok_iff ..).1 hApplied
    exact ⟨rfl, rfl⟩
  | contractUpgrade chain newContract =>
    obtain ⟨_, rfl⟩ := (applyGovernance_contractUpgrade_ok_iff ..).1 hApplied
    exact ⟨rfl, rfl⟩

/-- P5 (a): governance never changes a genesis-fixed field. -/
theorem governance_keeps_genesis_fields (crypto : CryptoPrimitives) (parsers : WireFormatParsers) (before : CoreState)
    (now : Time) (encodedVaa : EncodedVaa) (outcome : GovernanceOutcome)
    (hAccepted : governanceOutcomeFor crypto parsers before now encodedVaa = .ok outcome) :
    KeepsGenesisFields before outcome.successor := by
  obtain ⟨vaa, _, action, applied, hSteps⟩ := (governanceOutcomeFor_ok_iff ..).1 hAccepted
  rw [hSteps.outcomeIsBuilt]
  exact applyGovernance_keeps_genesis_fields crypto before now vaa.timestamp action applied hSteps.actionApplied

/-- P5 (a): SetMessageFee sets the fee and records a VAA timestamp strictly above the previous one. -/
theorem setMessageFee_accepted_sets_fee_and_raises_timestamp (crypto : CryptoPrimitives) (parsers : WireFormatParsers)
    (before : CoreState) (now : Time) (encodedVaa : EncodedVaa) (outcome : GovernanceOutcome) (vaa : VAA)
    (chain fee : Int)
    (hAccepted : governanceOutcomeFor crypto parsers before now encodedVaa = .ok outcome)
    (hParsed : parsers.parseVAA encodedVaa = .ok vaa)
    (hAction : parsers.parseGovernance vaa.payload = .ok (.setMessageFee chain fee)) :
    chain = before.chainId ∧
    outcome.successor.messageFee = fee ∧
    outcome.successor.messageFeeGovernanceTimestampSeconds = some vaa.timestamp ∧
    (∀ lastSeconds, before.messageFeeGovernanceTimestampSeconds = some lastSeconds → vaa.timestamp > lastSeconds) := by
  obtain ⟨_, applied, hSteps⟩ := steps_of_parsed hAccepted hParsed hAction
  obtain ⟨hChain, hAfter, rfl⟩ := (applyGovernance_setMessageFee_ok_iff ..).1 hSteps.actionApplied
  rw [hSteps.outcomeIsBuilt]
  refine ⟨hChain, rfl, rfl, ?_⟩
  intro lastSeconds hLast
  rw [hLast] at hAfter
  simpa [checkTimestampIsAfterLastMessageFeeChange] using hAfter

/-- P5 (a): every action other than SetMessageFee keeps the fee and its governance timestamp. -/
theorem governance_other_than_setMessageFee_keeps_fee (crypto : CryptoPrimitives) (parsers : WireFormatParsers)
    (before : CoreState) (now : Time) (encodedVaa : EncodedVaa) (outcome : GovernanceOutcome) (vaa : VAA)
    (action : GovernanceAction)
    (hAccepted : governanceOutcomeFor crypto parsers before now encodedVaa = .ok outcome)
    (hParsed : parsers.parseVAA encodedVaa = .ok vaa) (hAction : parsers.parseGovernance vaa.payload = .ok action)
    (hNotSetMessageFee : ∀ chain fee, action ≠ .setMessageFee chain fee) :
    outcome.successor.messageFee = before.messageFee ∧
    outcome.successor.messageFeeGovernanceTimestampSeconds = before.messageFeeGovernanceTimestampSeconds := by
  obtain ⟨_, applied, hSteps⟩ := steps_of_parsed hAccepted hParsed hAction
  rw [hSteps.outcomeIsBuilt]
  have hApplied := hSteps.actionApplied
  cases action with
  | setMessageFee chain fee => exact absurd rfl (hNotSetMessageFee chain fee)
  | guardianSetUpgrade chain newIndex newKeys =>
    obtain ⟨_, _, _, _, _, _, _, rfl⟩ := (applyGovernance_guardianSetUpgrade_ok_iff ..).1 hApplied
    exact ⟨rfl, rfl⟩
  | transferFees chain amount recipient =>
    obtain ⟨_, rfl⟩ := (applyGovernance_transferFees_ok_iff ..).1 hApplied
    exact ⟨rfl, rfl⟩
  | contractUpgrade chain newContract =>
    obtain ⟨_, rfl⟩ := (applyGovernance_contractUpgrade_ok_iff ..).1 hApplied
    exact ⟨rfl, rfl⟩

/-- P5 (a): pruning keeps the current set, keeps only sets active at `now`, keeps at most four, and adds or changes none. -/
theorem pruneStoredGuardianSets_keeps_current_and_only_unchanged_active_sets (crypto : CryptoPrimitives)
    (now : Time) (currentIndex : Int) (storedSets : OrderedMap GuardianSet)
    (hSorted : storedSets.KeysStrictlyAscending)
    (hConsistent : GuardianSetsAreConsistent crypto currentIndex storedSets) :
    (pruneStoredGuardianSets now storedSets).lookup currentIndex = storedSets.lookup currentIndex ∧
    (pruneStoredGuardianSets now storedSets).length ≤ 4 ∧
    ∀ storedIndex storedSet, (pruneStoredGuardianSets now storedSets).lookup storedIndex = some storedSet →
      isActiveAt storedSet now = true ∧ storedSets.lookup storedIndex = some storedSet := by
  obtain ⟨currentSet, hLookup, _⟩ := currentSet_of_consistent hConsistent
  have hKept := prune_keeps_current_set crypto now currentIndex storedSets hSorted hConsistent currentSet hLookup
  refine ⟨hKept.trans hLookup.symm, pruned_length_le now storedSets hSorted, ?_⟩
  intro storedIndex storedSet hPruned
  have hMem := OrderedMap.lookup_some_mem _ _ _ hPruned
  exact ⟨pruned_entries_are_active now storedSets hSorted _ hMem,
    (OrderedMap.lookup_some_iff_mem _ _ _ hSorted).2 ((pruned_sublist now storedSets hSorted).subset hMem)⟩

/-! ### Liveness: the redundant post-checks never reject -/

theorem checkGovernanceBoundsGuardianSets_passes (applied : CoreState) (now : Time)
    (hSorted : applied.guardianSets.KeysStrictlyAscending) :
    checkGovernanceBoundsGuardianSets applied (prunedSuccessor applied now) now = .ok () := by
  have hPrunedSorted := pruned_ascending now _ hSorted
  unfold checkGovernanceBoundsGuardianSets prunedSuccessor
  simp only [unit_bind_ok_iff, assertMsg_ok_iff, forEachOrFail_ok_iff, decide_eq_true_eq, beq_iff_eq]
  refine ⟨pruned_length_le now _ hSorted, ?_, ?_⟩
  · intro storedEntry hMem
    exact ⟨pruned_entries_are_active now _ hSorted _ hMem,
      (OrderedMap.lookup_some_iff_mem _ _ _ hSorted).2 ((pruned_sublist now _ hSorted).subset hMem)⟩
  · intro appliedEntry hMem
    rw [← pruneStoredGuardianSets_eq now _ hSorted] at hMem
    exact (OrderedMap.lookup_some_iff_mem _ _ _ hPrunedSorted).2 hMem

theorem checkOnlySetMessageFeeChangesTheMessageFee_passes (crypto : CryptoPrimitives) (before applied : CoreState)
    (now : Time) (vaaTimestampSeconds : Int) (action : GovernanceAction)
    (hApplied : applyGovernance crypto before now vaaTimestampSeconds action = .ok applied) :
    checkOnlySetMessageFeeChangesTheMessageFee before (prunedSuccessor applied now) action vaaTimestampSeconds = .ok () := by
  unfold checkOnlySetMessageFeeChangesTheMessageFee prunedSuccessor
  cases action with
  | setMessageFee chain fee =>
    obtain ⟨_, hAfter, rfl⟩ := (applyGovernance_setMessageFee_ok_iff ..).1 hApplied
    simp only [unit_bind_ok_iff, assertMsg_ok_iff, beq_iff_eq]
    refine ⟨trivial, trivial, ?_⟩
    unfold optionalIsGreaterThan
    cases hLast : before.messageFeeGovernanceTimestampSeconds with
    | none => rfl
    | some lastSeconds =>
      rw [hLast] at hAfter
      simpa [checkTimestampIsAfterLastMessageFeeChange] using hAfter
  | guardianSetUpgrade chain newIndex newKeys =>
    obtain ⟨_, _, _, _, _, _, _, rfl⟩ := (applyGovernance_guardianSetUpgrade_ok_iff ..).1 hApplied
    simp [unit_bind_ok_iff, assertMsg_ok_iff]
  | transferFees chain amount recipient =>
    obtain ⟨_, rfl⟩ := (applyGovernance_transferFees_ok_iff ..).1 hApplied
    simp [unit_bind_ok_iff, assertMsg_ok_iff]
  | contractUpgrade chain newContract =>
    obtain ⟨_, rfl⟩ := (applyGovernance_contractUpgrade_ok_iff ..).1 hApplied
    simp [unit_bind_ok_iff, assertMsg_ok_iff]

/-- P5 liveness: the post-checks of `governanceOutcomeFor` never reject. A governance VAA that parses, names the
current set, verifies, comes from the governance emitter and applies is accepted. -/
theorem governanceOutcome_accepts_verified_applicable_vaa (crypto : CryptoPrimitives) (parsers : WireFormatParsers)
    (before : CoreState) (now : Time) (encodedVaa : EncodedVaa) (vaa : VAA) (currentSet : GuardianSet)
    (action : GovernanceAction) (applied : CoreState) (hLive : CoreStateIsLive crypto before)
    (hParsed : parsers.parseVAA encodedVaa = .ok vaa)
    (hIndex : vaa.guardianSetIndex = before.guardianSetIndex)
    (hCurrent : before.guardianSets.lookup before.guardianSetIndex = some currentSet)
    (hVerified : verifyVAA crypto currentSet vaa now = .ok ())
    (hChain : vaa.emitterChain = before.governanceChainId)
    (hAddress : vaa.emitterAddress = before.governanceContract)
    (hAction : parsers.parseGovernance vaa.payload = .ok action)
    (hApplied : applyGovernance crypto before now vaa.timestamp action = .ok applied) :
    governanceOutcomeFor crypto parsers before now encodedVaa =
      .ok { successor := prunedSuccessor applied now, vaaDigest := vaa.hash,
            feeWithdrawal := feeWithdrawalFor before vaa action } := by
  have hAppliedSorted : applied.guardianSets.KeysStrictlyAscending := by
    cases action with
    | guardianSetUpgrade chain newIndex newKeys =>
      obtain ⟨_, _, _, _, _, currentSet', _, rfl⟩ := (applyGovernance_guardianSetUpgrade_ok_iff ..).1 hApplied
      exact upgradedGuardianSets_ascending before now currentSet' newIndex newKeys hLive.1
    | setMessageFee chain fee =>
      obtain ⟨_, _, rfl⟩ := (applyGovernance_setMessageFee_ok_iff ..).1 hApplied; exact hLive.1
    | transferFees chain amount recipient =>
      obtain ⟨_, rfl⟩ := (applyGovernance_transferFees_ok_iff ..).1 hApplied; exact hLive.1
    | contractUpgrade chain newContract =>
      obtain ⟨_, rfl⟩ := (applyGovernance_contractUpgrade_ok_iff ..).1 hApplied; exact hLive.1
  have hGenesis := applyGovernance_keeps_genesis_fields crypto before now vaa.timestamp action applied hApplied
  apply (governanceOutcomeFor_ok_iff ..).2
  exact ⟨vaa, currentSet, action, applied,
    { vaaParsed := hParsed
      signedByCurrentSetIndex := hIndex
      currentSetFound := hCurrent
      verifiedAgainstCurrentSet := hVerified
      emitterChainIsGovernanceChain := hChain
      emitterAddressIsGovernanceContract := hAddress
      actionParsed := hAction
      actionApplied := hApplied
      keepsGenesisFields := (checkGovernanceKeepsGenesisFields_ok_iff _ _).2 hGenesis
      onlySetMessageFeeChangesTheFee :=
        checkOnlySetMessageFeeChangesTheMessageFee_passes crypto before applied now vaa.timestamp action hApplied
      boundsGuardianSets := checkGovernanceBoundsGuardianSets_passes applied now hAppliedSorted
      outcomeIsBuilt := rfl }⟩

/-! ### Liveness: `applyGovernance` rejects only on its explicit rules -/

theorem lookupLastEntryForAddress_some (entries : List (GuardianAddress × GuardianPublicKey))
    (address : GuardianAddress) (publicKey : GuardianPublicKey)
    (h : lookupLastEntryForAddress entries address = some publicKey) : (address, publicKey) ∈ entries := by
  unfold lookupLastEntryForAddress at h
  cases hFind : entries.reverse.find? (fun entry => entry.1 == address) with
  | none => rw [hFind] at h; simp at h
  | some entry =>
    rw [hFind] at h
    simp only [Option.map_some, Option.some.injEq] at h
    have hMatch : entry.1 = address := by simpa using List.find?_some hFind
    have hMem := List.mem_reverse.1 (List.mem_of_find?_eq_some hFind)
    obtain ⟨entryAddress, entryKey⟩ := entry
    simp only at hMatch h
    subst hMatch; subst h
    exact hMem

theorem map_address_of_members_with_keys (lookupKey : GuardianAddress → Option GuardianPublicKey) :
    ∀ addresses : List GuardianAddress,
      (addresses.map (fun address => ({ address, publicKey := lookupKey address } : GuardianSetMember))).map
        (·.address) = addresses
  | [] => rfl
  | head :: rest => by simp [map_address_of_members_with_keys lookupKey rest]

theorem upgradedGuardianSet_members_wellFormed (crypto : CryptoPrimitives) (before : CoreState)
    (newKeys : List GuardianAddress) (hLive : CoreStateIsLive crypto before)
    (hAddresses : checkGuardianAddressesAreWellFormed newKeys = .ok ()) :
    checkGuardianSetMembersAreWellFormed crypto (upgradedGuardianSet before newKeys).members = .ok () := by
  have hEntries := (ensureHolds_of_live hLive).guardianSetsAreConsistent.2.2
  apply (checkGuardianSetMembersAreWellFormed_ok_iff crypto _).2
  unfold upgradedGuardianSet guardianSetMembersWithKnownKeys
  refine ⟨by rw [map_address_of_members_with_keys]; exact hAddresses, ?_⟩
  intro member hMember publicKey hKey
  simp only [List.mem_map] at hMember
  obtain ⟨address, _, rfl⟩ := hMember
  simp only at hKey ⊢
  have hEntry := lookupLastEntryForAddress_some _ _ _ hKey
  simp only [List.mem_flatMap, List.mem_filterMap, Option.map_eq_some_iff] at hEntry
  obtain ⟨storedSet, hStoredSet, storedMember, hStoredMember, storedKey, hStoredKey, hPair⟩ := hEntry
  simp only [Prod.mk.injEq] at hPair
  obtain ⟨hSameAddress, hSameKey⟩ := hPair
  subst hSameAddress; subst hSameKey
  unfold OrderedMap.values at hStoredSet
  obtain ⟨storedEntry, hStoredEntry, rfl⟩ := List.mem_map.1 hStoredSet
  exact (hEntries storedEntry hStoredEntry).2.2.2.2 storedMember hStoredMember storedKey hStoredKey

/-- P5 liveness: on a live state a GuardianSetUpgrade applies exactly when its chain, its index and its address list
pass the explicit rules. -/
theorem applyGovernance_guardianSetUpgrade_succeeds_iff (crypto : CryptoPrimitives) (before : CoreState) (now : Time)
    (vaaTimestampSeconds chain newIndex : Int) (newKeys : List GuardianAddress) (hLive : CoreStateIsLive crypto before) :
    (∃ applied, applyGovernance crypto before now vaaTimestampSeconds (.guardianSetUpgrade chain newIndex newKeys)
      = .ok applied) ↔
      (chain = before.chainId ∨ chain = 0) ∧ newIndex = before.guardianSetIndex + 1 ∧
      checkGuardianAddressesAreWellFormed newKeys = .ok () := by
  constructor
  · rintro ⟨applied, hApplied⟩
    obtain ⟨h1, h2, h3, _⟩ := (applyGovernance_guardianSetUpgrade_ok_iff ..).1 hApplied
    exact ⟨h1, h2, h3⟩
  · rintro ⟨hChain, hIndex, hAddresses⟩
    obtain ⟨currentSet, hLookup, _⟩ := currentSet_of_consistent (ensureHolds_of_live hLive).guardianSetsAreConsistent
    refine ⟨_, (applyGovernance_guardianSetUpgrade_ok_iff ..).2
      ⟨hChain, hIndex, hAddresses, ?_, upgradedGuardianSet_members_wellFormed crypto before newKeys hLive hAddresses,
        currentSet, hLookup, rfl⟩⟩
    unfold upgradedGuardianSet guardianSetMembersWithKnownKeys guardianAddressesOf
    exact map_address_of_members_with_keys _ newKeys

end VaaGovernance

#print axioms VaaGovernance.verifyEncoded_accepted_implies_quorum_of_named_stored_set
#print axioms VaaGovernance.governanceOutcome_accepted_implies_verified_by_current_set_and_governance_emitter
#print axioms VaaGovernance.governanceOutcome_accepted_implies_quorum_of_current_set
#print axioms VaaGovernance.guardianSetUpgrade_accepted_installs_next_set
#print axioms VaaGovernance.governance_other_than_upgrade_keeps_index_and_only_prunes
#print axioms VaaGovernance.governance_keeps_genesis_fields
#print axioms VaaGovernance.setMessageFee_accepted_sets_fee_and_raises_timestamp
#print axioms VaaGovernance.governance_other_than_setMessageFee_keeps_fee
#print axioms VaaGovernance.pruneStoredGuardianSets_keeps_current_and_only_unchanged_active_sets
#print axioms VaaGovernance.governanceOutcome_accepts_verified_applicable_vaa
#print axioms VaaGovernance.applyGovernance_guardianSetUpgrade_succeeds_iff
