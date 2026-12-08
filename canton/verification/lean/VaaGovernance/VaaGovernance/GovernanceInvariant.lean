import VaaGovernance.GovernanceLemmas

/-! P5 (b): the `CoreState` ensure is an inductive invariant of `governanceOutcomeFor`. -/

namespace VaaGovernance

/-- Widths that `parseVAA` and `parseGovernance` guarantee (uint32 timestamp and index, non-negative fee and amount).
`damlWireFormatParsers_respect_widths` proves them for the Daml parsers. -/
structure WireFormatParsersRespectWidths (parsers : WireFormatParsers) : Prop where
  vaaTimestampFitsUint32 :
    ∀ encodedVaa vaa, parsers.parseVAA encodedVaa = .ok vaa → checkTimestampFitsUint32 vaa.timestamp = true
  upgradeIndexFitsUint32 :
    ∀ payload chain newIndex newKeys, parsers.parseGovernance payload = .ok (.guardianSetUpgrade chain newIndex newKeys) →
      checkGuardianSetIndexFitsUint32 newIndex = true
  messageFeeIsNonNegative :
    ∀ payload chain fee, parsers.parseGovernance payload = .ok (.setMessageFee chain fee) → fee ≥ 0
  transferFeesAmountIsNonNegative :
    ∀ payload chain amount recipient,
      parsers.parseGovernance payload = .ok (.transferFees chain amount recipient) → amount ≥ 0

theorem upgradedGuardianSets_ascending (before : CoreState) (now : Time) (currentSet : GuardianSet) (newIndex : Int)
    (newKeys : List GuardianAddress) (hSorted : before.guardianSets.KeysStrictlyAscending) :
    OrderedMap.KeysStrictlyAscending (upgradedGuardianSets before now currentSet newIndex newKeys) :=
  OrderedMap.insert_ascending _ _ _ (OrderedMap.insert_ascending _ _ _ hSorted)

/-- The replaced current set: same members, expiry one day after `now`. -/
def replacedGuardianSet (currentSet : GuardianSet) (now : Time) : GuardianSet :=
  { currentSet with expirationTime := some (expiryOfReplacedGuardianSet now) }

theorem lookup_upgradedGuardianSets (before : CoreState) (now : Time) (currentSet : GuardianSet) (newIndex : Int)
    (newKeys : List GuardianAddress) (hNe : newIndex ≠ before.guardianSetIndex) (key : Int) :
    (upgradedGuardianSets before now currentSet newIndex newKeys).lookup key =
      if key = newIndex then some (upgradedGuardianSet before newKeys)
      else if key = before.guardianSetIndex then some (replacedGuardianSet currentSet now)
      else before.guardianSets.lookup key := by
  unfold upgradedGuardianSets replacedGuardianSet
  by_cases hNew : key = newIndex
  · subst hNew; simp [OrderedMap.lookup_insert_same]
  · rw [ite_eq_right hNew, OrderedMap.lookup_insert_other _ _ _ hNew]
    by_cases hCurrent : key = before.guardianSetIndex
    · subst hCurrent; simp [OrderedMap.lookup_insert_same]
    · rw [ite_eq_right hCurrent, OrderedMap.lookup_insert_other _ _ _ hCurrent]

theorem ensureHolds_of_live {crypto : CryptoPrimitives} {coreState : CoreState} (hLive : CoreStateIsLive crypto coreState) :
    CoreStateEnsureHolds crypto coreState :=
  (coreStateEnsure_iff crypto coreState).1 hLive.2

theorem upgradedGuardianSets_consistent (crypto : CryptoPrimitives) (before : CoreState) (now : Time)
    (currentSet : GuardianSet) (newIndex : Int) (newKeys : List GuardianAddress)
    (hLive : CoreStateIsLive crypto before)
    (hLookup : before.guardianSets.lookup before.guardianSetIndex = some currentSet)
    (hNewIndex : newIndex = before.guardianSetIndex + 1)
    (hNewIndexFits : checkGuardianSetIndexFitsUint32 newIndex = true)
    (hNewMembers : checkGuardianSetMembersAreWellFormed crypto (upgradedGuardianSet before newKeys).members = .ok ()) :
    GuardianSetsAreConsistent crypto newIndex (upgradedGuardianSets before now currentSet newIndex newKeys) := by
  have hEnsure := ensureHolds_of_live hLive
  obtain ⟨hCurrentFits, _, hEntries⟩ := hEnsure.guardianSetsAreConsistent
  have hNe : newIndex ≠ before.guardianSetIndex := by omega
  have hSorted := upgradedGuardianSets_ascending before now currentSet newIndex newKeys hLive.1
  refine ⟨hNewIndexFits, ⟨upgradedGuardianSet before newKeys, ?_, rfl⟩, ?_⟩
  · rw [lookup_upgradedGuardianSets before now currentSet newIndex newKeys hNe]; simp
  intro storedEntry hMem
  have hEntryLookup := (OrderedMap.lookup_some_iff_mem storedEntry.1 storedEntry.2 _ hSorted).2 hMem
  rw [lookup_upgradedGuardianSets before now currentSet newIndex newKeys hNe] at hEntryLookup
  by_cases hIsNew : storedEntry.1 = newIndex
  · rw [ite_eq_left hIsNew] at hEntryLookup
    rw [hIsNew]
    refine ⟨hNewIndexFits, Int.le_refl _, Or.inl rfl, ?_⟩
    rw [← Option.some.inj hEntryLookup]
    exact (checkGuardianSetMembersAreWellFormed_ok_iff crypto _).1 hNewMembers
  · rw [ite_eq_right hIsNew] at hEntryLookup
    by_cases hIsCurrent : storedEntry.1 = before.guardianSetIndex
    · rw [ite_eq_left hIsCurrent] at hEntryLookup
      have hCurrentFacts := hEntries (before.guardianSetIndex, currentSet)
        (OrderedMap.lookup_some_mem _ _ _ hLookup)
      rw [hIsCurrent, ← Option.some.inj hEntryLookup]
      refine ⟨hCurrentFits, by omega, Or.inr (by simp [replacedGuardianSet]), ?_⟩
      exact hCurrentFacts.2.2.2
    · rw [ite_eq_right hIsCurrent] at hEntryLookup
      obtain ⟨hFits, hBelow, hExpiry, hWellFormed⟩ :=
        hEntries storedEntry (OrderedMap.lookup_some_mem _ _ _ hEntryLookup)
      refine ⟨hFits, by omega, ?_, hWellFormed⟩
      rcases hExpiry with h | h
      · exact absurd h hIsCurrent
      · exact Or.inr h

theorem currentSet_of_consistent {crypto : CryptoPrimitives} {currentIndex : Int} {storedSets : OrderedMap GuardianSet}
    (hConsistent : GuardianSetsAreConsistent crypto currentIndex storedSets) :
    ∃ currentSet, storedSets.lookup currentIndex = some currentSet ∧ currentSet.expirationTime = none :=
  hConsistent.2.1

/-- Pruning keeps the current set: it has no expiry and the highest index. -/
theorem prune_keeps_current_set (crypto : CryptoPrimitives) (now : Time) (currentIndex : Int)
    (storedSets : OrderedMap GuardianSet) (hSorted : storedSets.KeysStrictlyAscending)
    (hConsistent : GuardianSetsAreConsistent crypto currentIndex storedSets)
    (currentSet : GuardianSet) (hLookup : storedSets.lookup currentIndex = some currentSet) :
    (pruneStoredGuardianSets now storedSets).lookup currentIndex = some currentSet := by
  obtain ⟨_, ⟨foundSet, hFound, hNoExpiry⟩, hEntries⟩ := hConsistent
  rw [hLookup] at hFound; cases hFound
  have hMem := OrderedMap.lookup_some_mem _ _ _ hLookup
  have hKept : (currentIndex, currentSet) ∈ pruneStoredGuardianSets now storedSets := by
    apply prune_keeps_active_entry_with_few_higher_keys now storedSets hSorted _ 0 (by decide) hMem
    · simp [isActiveAt, hNoExpiry]
    · rw [List.filter_eq_nil_iff.2]
      · exact Nat.le_refl _
      · intro other hOther
        have := (hEntries other (List.mem_filter.1 hOther).1).2.1
        simp only [decide_eq_true_eq]
        omega
  exact (OrderedMap.lookup_some_iff_mem _ _ _ (pruned_ascending now storedSets hSorted)).2 hKept

theorem prune_keeps_consistent (crypto : CryptoPrimitives) (now : Time) (currentIndex : Int)
    (storedSets : OrderedMap GuardianSet) (hSorted : storedSets.KeysStrictlyAscending)
    (hConsistent : GuardianSetsAreConsistent crypto currentIndex storedSets) :
    GuardianSetsAreConsistent crypto currentIndex (pruneStoredGuardianSets now storedSets) := by
  obtain ⟨currentSet, hLookup, hNoExpiry⟩ := currentSet_of_consistent hConsistent
  refine ⟨hConsistent.1, ⟨currentSet,
    prune_keeps_current_set crypto now currentIndex storedSets hSorted hConsistent currentSet hLookup, hNoExpiry⟩, ?_⟩
  intro storedEntry hMem
  exact hConsistent.2.2 storedEntry ((pruned_sublist now storedSets hSorted).subset hMem)

/-- The ensure facts of an applied state, before pruning bounds the stored set count. -/
structure AppliedStateFacts (crypto : CryptoPrimitives) (applied : CoreState) : Prop where
  keysAscend : applied.guardianSets.KeysStrictlyAscending
  feeRecipientIsNotGuardianGovernance : applied.feeRecipient ≠ applied.guardianGovernance
  instrumentAdminIsNotGuardianGovernance : applied.feeInstrument.admin ≠ applied.guardianGovernance
  instrumentAdminIsNotFeeRecipient : applied.feeInstrument.admin ≠ applied.feeRecipient
  messageFeeIsNonNegative : applied.messageFee ≥ 0
  messageFeeTimestampFitsUint32 :
    ∀ timestampSeconds, applied.messageFeeGovernanceTimestampSeconds = some timestampSeconds →
      checkTimestampFitsUint32 timestampSeconds = true
  guardianSetsAreConsistent : GuardianSetsAreConsistent crypto applied.guardianSetIndex applied.guardianSets
  governanceContractIsWellFormed : applied.governanceContract.checkHexValueIsWellFormed = true
  genesisIndexFitsUint32 : checkGuardianSetIndexFitsUint32 applied.genesisGuardianSetIndex = true
  indexIsAtLeastGenesis : applied.guardianSetIndex ≥ applied.genesisGuardianSetIndex
  genesisStateHasEveryGuardianKey :
    applied.guardianSetIndex = applied.genesisGuardianSetIndex →
      ∀ storedEntry ∈ applied.guardianSets, attachedPublicKeyCount storedEntry.2 = numGuardians storedEntry.2

theorem appliedStateFacts_of_live (crypto : CryptoPrimitives) (coreState : CoreState)
    (hLive : CoreStateIsLive crypto coreState) : AppliedStateFacts crypto coreState := by
  have h := ensureHolds_of_live hLive
  exact ⟨hLive.1, h.1, h.2, h.3, h.4, h.5, h.6, h.7, h.9, h.10, h.11⟩

theorem applyGovernance_appliedStateFacts (crypto : CryptoPrimitives) (parsers : WireFormatParsers)
    (hWidths : WireFormatParsersRespectWidths parsers) (before : CoreState) (now : Time) (encodedVaa : EncodedVaa)
    (vaa : VAA) (action : GovernanceAction) (applied : CoreState) (hLive : CoreStateIsLive crypto before)
    (hParsed : parsers.parseVAA encodedVaa = .ok vaa) (hAction : parsers.parseGovernance vaa.payload = .ok action)
    (hApplied : applyGovernance crypto before now vaa.timestamp action = .ok applied) :
    AppliedStateFacts crypto applied := by
  have hBefore := appliedStateFacts_of_live crypto before hLive
  cases action with
  | guardianSetUpgrade chain newIndex newKeys =>
    obtain ⟨_, hIndex, _, _, hMembers, currentSet, hLookup, rfl⟩ :=
      (applyGovernance_guardianSetUpgrade_ok_iff ..).1 hApplied
    have hFits := hWidths.upgradeIndexFitsUint32 _ _ _ _ hAction
    exact { hBefore with
      keysAscend := upgradedGuardianSets_ascending before now currentSet newIndex newKeys hLive.1
      guardianSetsAreConsistent :=
        upgradedGuardianSets_consistent crypto before now currentSet newIndex newKeys hLive hLookup hIndex hFits hMembers
      indexIsAtLeastGenesis := by have := hBefore.indexIsAtLeastGenesis; simp only at this ⊢; omega
      genesisStateHasEveryGuardianKey := by
        intro hGenesis
        have := hBefore.indexIsAtLeastGenesis
        simp only at hGenesis this
        omega }
  | setMessageFee chain fee =>
    obtain ⟨_, _, rfl⟩ := (applyGovernance_setMessageFee_ok_iff ..).1 hApplied
    exact { hBefore with
      messageFeeIsNonNegative := hWidths.messageFeeIsNonNegative _ _ _ hAction
      messageFeeTimestampFitsUint32 := by
        intro timestampSeconds hSome
        simp only [Option.some.injEq] at hSome
        subst hSome
        exact hWidths.vaaTimestampFitsUint32 _ _ hParsed }
  | transferFees chain amount recipient =>
    obtain ⟨_, rfl⟩ := (applyGovernance_transferFees_ok_iff ..).1 hApplied
    exact hBefore
  | contractUpgrade chain newContract =>
    obtain ⟨_, rfl⟩ := (applyGovernance_contractUpgrade_ok_iff ..).1 hApplied
    exact hBefore

theorem prunedSuccessor_live (crypto : CryptoPrimitives) (applied : CoreState) (now : Time)
    (hApplied : AppliedStateFacts crypto applied) : CoreStateIsLive crypto (prunedSuccessor applied now) := by
  refine ⟨pruned_ascending now _ hApplied.keysAscend, (coreStateEnsure_iff crypto _).2 ?_⟩
  exact
    { feeRecipientIsNotGuardianGovernance := hApplied.feeRecipientIsNotGuardianGovernance
      instrumentAdminIsNotGuardianGovernance := hApplied.instrumentAdminIsNotGuardianGovernance
      instrumentAdminIsNotFeeRecipient := hApplied.instrumentAdminIsNotFeeRecipient
      messageFeeIsNonNegative := hApplied.messageFeeIsNonNegative
      messageFeeTimestampFitsUint32 := hApplied.messageFeeTimestampFitsUint32
      guardianSetsAreConsistent :=
        prune_keeps_consistent crypto now _ _ hApplied.keysAscend hApplied.guardianSetsAreConsistent
      governanceContractIsWellFormed := hApplied.governanceContractIsWellFormed
      storedSetCountIsBounded := pruned_length_le now _ hApplied.keysAscend
      genesisIndexFitsUint32 := hApplied.genesisIndexFitsUint32
      indexIsAtLeastGenesis := hApplied.indexIsAtLeastGenesis
      genesisStateHasEveryGuardianKey := fun hGenesis storedEntry hMem =>
        hApplied.genesisStateHasEveryGuardianKey hGenesis storedEntry
          ((pruned_sublist now _ hApplied.keysAscend).subset hMem) }

/-- P5 (b) for any parsers that respect the widths: the successor passes the `CoreState` ensure at `create`.
`acceptedGovernanceVaa_never_aborts_at_successor_create` discharges the widths for the Daml parsers. -/
theorem governanceOutcome_preserves_coreState_ensure_of_parser_widths (crypto : CryptoPrimitives) (parsers : WireFormatParsers)
    (hWidths : WireFormatParsersRespectWidths parsers) (before : CoreState) (now : Time) (encodedVaa : EncodedVaa)
    (outcome : GovernanceOutcome) (hLive : CoreStateIsLive crypto before)
    (hAccepted : governanceOutcomeFor crypto parsers before now encodedVaa = .ok outcome) :
    CoreStateIsLive crypto outcome.successor := by
  obtain ⟨vaa, _, action, applied, hSteps⟩ := (governanceOutcomeFor_ok_iff ..).1 hAccepted
  rw [hSteps.outcomeIsBuilt]
  exact prunedSuccessor_live crypto applied now
    (applyGovernance_appliedStateFacts crypto parsers hWidths before now encodedVaa vaa action applied hLive
      hSteps.vaaParsed hSteps.actionParsed hSteps.actionApplied)

end VaaGovernance

#print axioms VaaGovernance.governanceOutcome_preserves_coreState_ensure_of_parser_widths
