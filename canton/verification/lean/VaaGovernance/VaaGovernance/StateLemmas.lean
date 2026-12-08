import VaaGovernance.State
import VaaGovernance.GuardianSetLemmas

/-! Characterisations of the `CoreState` ensure, time truncation and pruning. -/

namespace VaaGovernance

/-! ### Time -/

theorem truncateToWholeSecond_eq_floor (timestamp : Int) :
    truncateToWholeSecond timestamp = timestamp - timestamp % 1000000 := by
  unfold truncateToWholeSecond microsecondsPerSecond
  simp only
  rw [Int.tmod_eq_emod]
  have hRange : 0 ≤ timestamp % 1000000 ∧ timestamp % 1000000 < 1000000 := by omega
  by_cases hCase : 0 ≤ timestamp ∨ (1000000 : Int) ∣ timestamp
  · rw [ite_eq_left hCase]
    simp only [Int.natCast_zero, Int.sub_zero]
    rw [ite_eq_right (by omega)]
  · rw [ite_eq_right hCase]
    have hNotDvd : ¬ (1000000 : Int) ∣ timestamp := fun h => hCase (Or.inr h)
    have hNonZero : timestamp % 1000000 ≠ 0 := fun h => hNotDvd (Int.dvd_of_emod_eq_zero h)
    have hAbs : ((1000000 : Int).natAbs : Int) = 1000000 := rfl
    rw [hAbs, ite_eq_left (by omega)]
    rw [Int.sub_add_cancel]

theorem truncateToWholeSecond_monotone {earlier later : Int} (h : earlier ≤ later) :
    truncateToWholeSecond earlier ≤ truncateToWholeSecond later := by
  rw [truncateToWholeSecond_eq_floor, truncateToWholeSecond_eq_floor]
  show (earlier - earlier % 1000000 : Int) ≤ later - later % 1000000
  omega

/-- The replaced current set stays active at the upgrade time. -/
theorem isActiveAt_expiryOfReplacedGuardianSet (members : List GuardianSetMember) (now : Int) :
    isActiveAt { members, expirationTime := some (expiryOfReplacedGuardianSet now) } now = true := by
  simp only [isActiveAt, decide_eq_true_eq]
  apply truncateToWholeSecond_monotone
  unfold expiryOfReplacedGuardianSet guardianSetExpirySeconds microsecondsPerSecond
  show (now : Int) ≤ now + 86400 * 1000000
  omega

/-! ### Ensure clause -/

/-- Propositional form of `checkGuardianSetsAreConsistent`. -/
def GuardianSetsAreConsistent (crypto : CryptoPrimitives) (currentIndex : Int) (storedSets : OrderedMap GuardianSet) :
    Prop :=
  checkGuardianSetIndexFitsUint32 currentIndex = true ∧
  (∃ currentSet, storedSets.lookup currentIndex = some currentSet ∧ currentSet.expirationTime = none) ∧
  ∀ storedEntry ∈ storedSets,
    checkGuardianSetIndexFitsUint32 storedEntry.1 = true ∧ storedEntry.1 ≤ currentIndex ∧
    (storedEntry.1 = currentIndex ∨ storedEntry.2.expirationTime.isSome = true) ∧
    GuardianSetMembersAreWellFormed crypto storedEntry.2.members

theorem except_matches_ok_iff (result : Except String Unit) :
    (result matches .ok _) = true ↔ result = .ok () := by
  cases result with
  | error message => simp
  | ok value => cases value; simp

theorem checkGuardianSetsAreConsistent_iff (crypto : CryptoPrimitives) (currentIndex : Int)
    (storedSets : OrderedMap GuardianSet) :
    checkGuardianSetsAreConsistent crypto currentIndex storedSets = true ↔
      GuardianSetsAreConsistent crypto currentIndex storedSets := by
  unfold checkGuardianSetsAreConsistent GuardianSetsAreConsistent
  simp only [Bool.and_eq_true, List.all_eq_true, Bool.or_eq_true, decide_eq_true_eq]
  constructor
  · rintro ⟨⟨hFits, hCurrent⟩, hStored⟩
    refine ⟨hFits, ?_, fun storedEntry hMem => ?_⟩
    · split at hCurrent
      · rename_i currentSet hLookup
        exact ⟨currentSet, hLookup, by simpa using hCurrent⟩
      · simp at hCurrent
    · obtain ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩ := hStored storedEntry hMem
      refine ⟨h1, h2, h3, (checkGuardianSetMembersAreWellFormed_ok_iff crypto _).1 ?_⟩
      revert h4
      cases checkGuardianSetMembersAreWellFormed crypto storedEntry.2.members with
      | error _ => simp
      | ok _ => intro _; rfl
  · rintro ⟨hFits, ⟨currentSet, hLookup, hNoExpiry⟩, hStored⟩
    refine ⟨⟨hFits, ?_⟩, fun storedEntry hMem => ?_⟩
    · rw [hLookup]; simp [hNoExpiry]
    · obtain ⟨h1, h2, h3, h4⟩ := hStored storedEntry hMem
      refine ⟨⟨⟨h1, h2⟩, h3⟩, ?_⟩
      rw [(checkGuardianSetMembersAreWellFormed_ok_iff crypto _).2 h4]

/-- Propositional form of the `CoreState` ensure clause. -/
structure CoreStateEnsureHolds (crypto : CryptoPrimitives) (coreState : CoreState) : Prop where
  feeRecipientIsNotGuardianGovernance : coreState.feeRecipient ≠ coreState.guardianGovernance
  instrumentAdminIsNotGuardianGovernance : coreState.feeInstrument.admin ≠ coreState.guardianGovernance
  instrumentAdminIsNotFeeRecipient : coreState.feeInstrument.admin ≠ coreState.feeRecipient
  messageFeeIsNonNegative : coreState.messageFee ≥ 0
  messageFeeTimestampFitsUint32 :
    ∀ timestampSeconds, coreState.messageFeeGovernanceTimestampSeconds = some timestampSeconds →
      checkTimestampFitsUint32 timestampSeconds = true
  guardianSetsAreConsistent : GuardianSetsAreConsistent crypto coreState.guardianSetIndex coreState.guardianSets
  governanceContractIsWellFormed : coreState.governanceContract.checkHexValueIsWellFormed = true
  storedSetCountIsBounded : coreState.guardianSets.length ≤ maxStoredGuardianSets
  genesisIndexFitsUint32 : checkGuardianSetIndexFitsUint32 coreState.genesisGuardianSetIndex = true
  indexIsAtLeastGenesis : coreState.guardianSetIndex ≥ coreState.genesisGuardianSetIndex
  genesisStateHasEveryGuardianKey :
    coreState.guardianSetIndex = coreState.genesisGuardianSetIndex →
      ∀ storedEntry ∈ coreState.guardianSets, attachedPublicKeyCount storedEntry.2 = numGuardians storedEntry.2

theorem coreStateEnsure_iff (crypto : CryptoPrimitives) (coreState : CoreState) :
    coreStateEnsure crypto coreState = true ↔ CoreStateEnsureHolds crypto coreState := by
  unfold coreStateEnsure checkGenesisStateHasEveryGuardianKey OrderedMap.values
  simp only [List.all_cons, List.all_nil, id, Bool.and_true, Bool.and_eq_true, decide_eq_true_eq,
    checkGuardianSetsAreConsistent_iff, Bool.or_eq_true, List.all_eq_true, List.mem_map, beq_iff_eq]
  constructor
  · rintro ⟨h1, h2, h3, h4, h5, h6, h7, h8, h9, h10, h11⟩
    refine ⟨h1, h2, h3, h4, ?_, h6, h7, h8, h9, h10, ?_⟩
    · intro timestampSeconds hSome
      exact h5 timestampSeconds (by simp [hSome])
    · intro hGenesis storedEntry hMem
      rcases h11 with h | h
      · exact absurd hGenesis h
      · exact h storedEntry.2 ⟨storedEntry, hMem, rfl⟩
  · intro h
    refine ⟨h.1, h.2, h.3, h.4, ?_, h.6, h.7, h.8, h.9, h.10, ?_⟩
    · intro timestampSeconds hMem
      exact h.5 timestampSeconds (by simpa using hMem)
    · by_cases hGenesis : coreState.guardianSetIndex = coreState.genesisGuardianSetIndex
      · right
        rintro storedSet ⟨storedEntry, hMem, rfl⟩
        exact h.11 hGenesis storedEntry hMem
      · left; exact hGenesis

/-! ### Pruning -/

theorem pruneStoredGuardianSets_eq (now : Time) (storedSets : OrderedMap GuardianSet)
    (hSorted : storedSets.KeysStrictlyAscending) :
    pruneStoredGuardianSets now storedSets =
      (storedSets.filter (fun storedEntry => isActiveAt storedEntry.2 now)).drop
        ((storedSets.filter (fun storedEntry => isActiveAt storedEntry.2 now)).length - maxStoredGuardianSets) := by
  unfold pruneStoredGuardianSets OrderedMap.filterValues
  simp only
  apply OrderedMap.fromList_of_ascending
  exact OrderedMap.sublist_ascending ((List.drop_sublist _ _).trans (List.filter_sublist)) hSorted

theorem pruned_sublist (now : Time) (storedSets : OrderedMap GuardianSet)
    (hSorted : storedSets.KeysStrictlyAscending) :
    (pruneStoredGuardianSets now storedSets).Sublist storedSets := by
  rw [pruneStoredGuardianSets_eq now storedSets hSorted]
  exact (List.drop_sublist _ _).trans List.filter_sublist

theorem pruned_ascending (now : Time) (storedSets : OrderedMap GuardianSet)
    (hSorted : storedSets.KeysStrictlyAscending) :
    (pruneStoredGuardianSets now storedSets).KeysStrictlyAscending :=
  OrderedMap.sublist_ascending (pruned_sublist now storedSets hSorted) hSorted

theorem pruned_length_le (now : Time) (storedSets : OrderedMap GuardianSet)
    (hSorted : storedSets.KeysStrictlyAscending) :
    (pruneStoredGuardianSets now storedSets).length ≤ maxStoredGuardianSets := by
  rw [pruneStoredGuardianSets_eq now storedSets hSorted, List.length_drop]
  omega

theorem pruned_entries_are_active (now : Time) (storedSets : OrderedMap GuardianSet)
    (hSorted : storedSets.KeysStrictlyAscending) :
    ∀ storedEntry ∈ pruneStoredGuardianSets now storedSets, isActiveAt storedEntry.2 now = true := by
  rw [pruneStoredGuardianSets_eq now storedSets hSorted]
  intro storedEntry hMem
  exact (List.mem_filter.1 (List.mem_of_mem_drop hMem)).2

theorem length_filter_le_length_filter_cons {α : Type} (keep : α → Bool) (head : α) (rest : List α) :
    (rest.filter keep).length ≤ ((head :: rest).filter keep).length := by
  rw [List.filter_cons]
  split <;> simp

/-- An entry with at most `aboveBound` higher keys survives dropping `dropCount` lowest entries. -/
theorem mem_drop_of_few_higher_keys {valueType : Type} :
    ∀ (entries : OrderedMap valueType) (dropCount aboveBound : Nat) (entry : Int × valueType),
      entries.KeysStrictlyAscending → entry ∈ entries →
      (entries.filter (fun other => decide (entry.1 < other.1))).length ≤ aboveBound →
      dropCount + aboveBound < entries.length → entry ∈ entries.drop dropCount
  | entries, 0, _, _, _, hMem, _, _ => by simpa using hMem
  | [], _ + 1, _, _, _, hMem, _, _ => by simp at hMem
  | head :: rest, dropCount + 1, aboveBound, entry, hSorted, hMem, hAbove, hLength => by
    simp only [List.drop_succ_cons]
    have hRestSorted : OrderedMap.KeysStrictlyAscending rest := by
      unfold OrderedMap.KeysStrictlyAscending at hSorted ⊢
      exact (List.pairwise_cons.1 (by simpa using hSorted)).2
    have hHeadBelow : ∀ other ∈ rest, head.1 < other.1 := by
      unfold OrderedMap.KeysStrictlyAscending at hSorted
      simp only [List.map_cons, List.pairwise_cons, List.mem_map] at hSorted
      intro other hOther
      exact hSorted.1 other.1 ⟨other, hOther, rfl⟩
    have hFilterMonotone := length_filter_le_length_filter_cons (fun other => decide (entry.1 < other.1)) head rest
    simp only [List.length_cons] at hLength
    by_cases hEq : entry = head
    · subst hEq
      have hAll : rest.filter (fun other => decide (entry.1 < other.1)) = rest :=
        List.filter_eq_self.2 (fun other hOther => by simpa using hHeadBelow other hOther)
      rw [hAll] at hFilterMonotone
      omega
    · have hRestMem : entry ∈ rest := by
        rcases List.mem_cons.1 hMem with h | h
        · exact absurd h hEq
        · exact h
      exact mem_drop_of_few_higher_keys rest dropCount aboveBound entry hRestSorted hRestMem (by omega) (by omega)

theorem nodup_of_ascending {valueType : Type} {entries : OrderedMap valueType}
    (hSorted : entries.KeysStrictlyAscending) : entries.Nodup := by
  unfold OrderedMap.KeysStrictlyAscending at hSorted
  rw [List.pairwise_map] at hSorted
  exact hSorted.imp (fun hLess hEq => by subst hEq; omega)

/-- Pruning keeps an active entry when at most `aboveBound` other active entries have a higher key. -/
theorem prune_keeps_active_entry_with_few_higher_keys (now : Time) (storedSets : OrderedMap GuardianSet)
    (hSorted : storedSets.KeysStrictlyAscending) (storedEntry : Int × GuardianSet) (aboveBound : Nat)
    (hAboveBound : aboveBound < maxStoredGuardianSets)
    (hMem : storedEntry ∈ storedSets) (hActive : isActiveAt storedEntry.2 now = true)
    (hHigher : ((storedSets.filter (fun other => isActiveAt other.2 now)).filter
      (fun other => decide (storedEntry.1 < other.1))).length ≤ aboveBound) :
    storedEntry ∈ pruneStoredGuardianSets now storedSets := by
  rw [pruneStoredGuardianSets_eq now storedSets hSorted]
  have hActiveSorted : OrderedMap.KeysStrictlyAscending (storedSets.filter (fun other => isActiveAt other.2 now)) :=
    OrderedMap.sublist_ascending List.filter_sublist hSorted
  have hActiveMem : storedEntry ∈ storedSets.filter (fun other => isActiveAt other.2 now) :=
    List.mem_filter.2 ⟨hMem, hActive⟩
  have hBelowOrSelf : storedEntry ∈ (storedSets.filter (fun other => isActiveAt other.2 now)).filter
      (fun other => !decide (storedEntry.1 < other.1)) := List.mem_filter.2 ⟨hActiveMem, by simp⟩
  have hPartition := length_filter_add_length_filter_not (fun other => decide (storedEntry.1 < other.1))
    (storedSets.filter (fun other => isActiveAt other.2 now))
  have hPositive := List.length_pos_of_mem hBelowOrSelf
  apply mem_drop_of_few_higher_keys _ _ _ _ hActiveSorted hActiveMem (Nat.le_refl _)
  unfold maxStoredGuardianSets at hAboveBound ⊢
  omega

end VaaGovernance
