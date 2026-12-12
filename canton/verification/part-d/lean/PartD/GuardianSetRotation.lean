import VaaGovernance.GovernanceTheorems
import VaaGovernance.VerifyVaaTheorems

/-! Item 4: guardian set rotation continuity.

Builds on the phase 1 transliteration of `applyGovernance` (State.daml:314-333), `pruneStoredGuardianSets`
(State.daml:595-599), `isActiveAt` (GuardianSet.daml:135-138), `verifyVAA` (VAA.daml:83-95) and the signing-set lookup
of `verifyEncoded` (State.daml:112). -/

namespace PartD.GuardianSetRotation

open VaaGovernance

/-- The window of the replaced set in whole seconds: active at `time` iff the second of `time` is at most one day after
the second of the upgrade. -/
theorem replaced_set_active_iff_within_one_day (members : List GuardianSetMember) (upgradeTime time : Time) :
    isActiveAt { members, expirationTime := some (expiryOfReplacedGuardianSet upgradeTime) } time = true ↔
      time / 1000000 ≤ upgradeTime / 1000000 + 86400 := by
  unfold isActiveAt
  simp only [decide_eq_true_eq]
  rw [truncateToWholeSecond_eq_floor, truncateToWholeSecond_eq_floor]
  unfold expiryOfReplacedGuardianSet guardianSetExpirySeconds microsecondsPerSecond
  have hWindow : ∀ timeMicros upgradeMicros : Int,
      timeMicros - timeMicros % 1000000 ≤
          (upgradeMicros + 86400 * 1000000) - (upgradeMicros + 86400 * 1000000) % 1000000 ↔
        timeMicros / 1000000 ≤ upgradeMicros / 1000000 + 86400 := by
    intro timeMicros upgradeMicros
    constructor <;> intro hBound <;> omega
  exact hWindow time upgradeTime

/-- A set with an expiry verifies exactly what the same members verify without one, inside its window. -/
theorem verifyVAA_with_expiry_iff (crypto : CryptoPrimitives) (guardianSet : GuardianSet) (vaa : VAA) (time : Time)
    (expiry : Time) (hNoExpiry : guardianSet.expirationTime = none) :
    verifyVAA crypto { guardianSet with expirationTime := some expiry } vaa time = .ok () ↔
      isActiveAt { guardianSet with expirationTime := some expiry } time = true ∧
      verifyVAA crypto guardianSet vaa time = .ok () := by
  rw [verifyVAA_ok_iff, verifyVAA_ok_iff]
  have hActive : isActiveAt guardianSet time = true := by simp [isActiveAt, hNoExpiry]
  constructor
  · rintro ⟨hCount, hWindow, hQuorum, hAscending, hSigned⟩
    exact ⟨hWindow, hCount, hActive, hQuorum, hAscending, hSigned⟩
  · rintro ⟨hWindow, hCount, _, hQuorum, hAscending, hSigned⟩
    exact ⟨hCount, hWindow, hQuorum, hAscending, hSigned⟩

theorem verifyEncoded_ok_iff_of_parsed (crypto : CryptoPrimitives) (parsers : WireFormatParsers)
    (coreState : CoreState) (encodedVaa : EncodedVaa) (time : Time) (vaa accepted : VAA)
    (hParsed : parsers.parseVAA encodedVaa = .ok vaa) :
    verifyEncoded crypto parsers coreState encodedVaa time = .ok accepted ↔
      accepted = vaa ∧ ∃ signingSet, coreState.guardianSets.lookup vaa.guardianSetIndex = some signingSet ∧
        verifyVAA crypto signingSet vaa time = .ok () := by
  unfold verifyEncoded
  rw [except_bind_ok_iff]
  constructor
  · rintro ⟨parsedVaa, hParsedAgain, hRest⟩
    rw [hParsed] at hParsedAgain
    cases hParsedAgain
    rw [except_bind_ok_iff] at hRest
    obtain ⟨signingSet, hSigning, hVerifyThen⟩ := hRest
    rw [unit_bind_ok_iff] at hVerifyThen
    obtain ⟨hVerify, hPure⟩ := hVerifyThen
    simp only [pure, Except.pure, Except.ok.injEq] at hPure
    exact ⟨hPure.symm, signingSet, (optionalToEither_ok_iff _ _ _).1 hSigning, hVerify⟩
  · rintro ⟨hSame, signingSet, hSigning, hVerify⟩
    refine ⟨vaa, hParsed, ?_⟩
    rw [except_bind_ok_iff]
    refine ⟨signingSet, (optionalToEither_ok_iff _ _ _).2 hSigning, ?_⟩
    rw [unit_bind_ok_iff]
    exact ⟨hVerify, by rw [hSame]; rfl⟩

/-- Continuity. After an accepted GuardianSetUpgrade at `upgradeTime`, a VAA of the replaced set verifies at `time`
exactly when it verified against that set before the upgrade and `time` is at most one day after the upgrade, in whole
seconds. -/
theorem upgrade_keeps_replaced_set_verifying_for_one_day (crypto : CryptoPrimitives) (parsers : WireFormatParsers)
    (before : CoreState) (upgradeTime : Time) (upgradeVaa : EncodedVaa) (outcome : GovernanceOutcome) (vaa : VAA)
    (chain newIndex : Int) (newKeys : List GuardianAddress) (hLive : CoreStateIsLive crypto before)
    (hAccepted : governanceOutcomeFor crypto parsers before upgradeTime upgradeVaa = .ok outcome)
    (hParsed : parsers.parseVAA upgradeVaa = .ok vaa)
    (hAction : parsers.parseGovernance vaa.payload = .ok (.guardianSetUpgrade chain newIndex newKeys)) :
    ∃ previousSet, before.guardianSets.lookup before.guardianSetIndex = some previousSet ∧
      previousSet.expirationTime = none ∧
      ∀ encodedVaa signedVaa accepted time, parsers.parseVAA encodedVaa = .ok signedVaa →
        signedVaa.guardianSetIndex = before.guardianSetIndex →
        (verifyEncoded crypto parsers outcome.successor encodedVaa time = .ok accepted ↔
          accepted = signedVaa ∧ time / 1000000 ≤ upgradeTime / 1000000 + 86400 ∧
          verifyVAA crypto previousSet signedVaa time = .ok ()) := by
  obtain ⟨_, _, _, ⟨previousSet, hBefore, hAfter⟩, _⟩ :=
    guardianSetUpgrade_accepted_installs_next_set crypto parsers before upgradeTime upgradeVaa outcome vaa chain newIndex
      newKeys hLive hAccepted hParsed hAction
  have hConsistent := (ensureHolds_of_live hLive).guardianSetsAreConsistent
  obtain ⟨currentSet, hCurrent, hCurrentNoExpiry⟩ := currentSet_of_consistent hConsistent
  have hSame : currentSet = previousSet := by rw [hCurrent] at hBefore; cases hBefore; rfl
  subst hSame
  refine ⟨currentSet, hBefore, hCurrentNoExpiry, ?_⟩
  intro encodedVaa signedVaa accepted time hSignedParsed hIndex
  rw [verifyEncoded_ok_iff_of_parsed crypto parsers _ encodedVaa time signedVaa accepted hSignedParsed, hIndex, hAfter]
  have hExpiry : (upgradeTime + 86400 * 1000000 : Int) = expiryOfReplacedGuardianSet upgradeTime := by
    unfold expiryOfReplacedGuardianSet guardianSetExpirySeconds microsecondsPerSecond; rfl
  rw [hExpiry]
  constructor
  · rintro ⟨hAcceptedSame, signingSet, hSigning, hVerify⟩
    cases hSigning
    obtain ⟨hWindow, hVerifyBefore⟩ :=
      (verifyVAA_with_expiry_iff crypto currentSet signedVaa time _ hCurrentNoExpiry).1 hVerify
    exact ⟨hAcceptedSame, (replaced_set_active_iff_within_one_day currentSet.members upgradeTime time).1 hWindow,
      hVerifyBefore⟩
  · rintro ⟨hAcceptedSame, hWindow, hVerifyBefore⟩
    refine ⟨hAcceptedSame, _, rfl, ?_⟩
    exact (verifyVAA_with_expiry_iff crypto currentSet signedVaa time _ hCurrentNoExpiry).2
      ⟨(replaced_set_active_iff_within_one_day currentSet.members upgradeTime time).2 hWindow, hVerifyBefore⟩

/-- A stored set past its expiry second verifies no VAA. -/
theorem expired_set_verifies_no_vaa (crypto : CryptoPrimitives) (parsers : WireFormatParsers) (coreState : CoreState)
    (storedIndex : Int) (storedSet : GuardianSet) (expiry time : Time)
    (hStored : coreState.guardianSets.lookup storedIndex = some storedSet)
    (hExpiry : storedSet.expirationTime = some expiry)
    (hExpired : truncateToWholeSecond expiry < truncateToWholeSecond time)
    (encodedVaa : EncodedVaa) (accepted : VAA)
    (hAccepted : verifyEncoded crypto parsers coreState encodedVaa time = .ok accepted) :
    accepted.guardianSetIndex ≠ storedIndex := by
  intro hIndex
  cases hParse : parsers.parseVAA encodedVaa with
  | error message =>
    unfold verifyEncoded at hAccepted
    rw [hParse] at hAccepted
    cases hAccepted
  | ok vaa =>
    rw [verifyEncoded_ok_iff_of_parsed crypto parsers coreState encodedVaa time vaa accepted hParse] at hAccepted
    · obtain ⟨hSameVaa, signingSet, hSigning, hVerify⟩ := hAccepted
      subst hSameVaa
      rw [hIndex, hStored] at hSigning
      cases hSigning
      have hActive := ((verifyVAA_ok_iff crypto storedSet accepted time).1 hVerify).2.1
      unfold isActiveAt at hActive
      rw [hExpiry] at hActive
      simp only [decide_eq_true_eq] at hActive
      exact absurd hActive (Int.not_le.2 hExpired)

theorem lookup_pruned_implies_lookup (now : Time) (storedSets : OrderedMap GuardianSet)
    (hSorted : storedSets.KeysStrictlyAscending) (storedIndex : Int) (storedSet : GuardianSet)
    (hPruned : (pruneStoredGuardianSets now storedSets).lookup storedIndex = some storedSet) :
    storedSets.lookup storedIndex = some storedSet :=
  (OrderedMap.lookup_some_iff_mem _ _ _ hSorted).2
    ((pruned_sublist now storedSets hSorted).subset (OrderedMap.lookup_some_mem _ _ _ hPruned))

/-- No governance action extends an expiry. A stored set with an expiry after an accepted governance VAA was stored
unchanged before it, or it is the set that this upgrade replaced, with expiry one day after the upgrade. -/
theorem governance_never_extends_an_expiry (crypto : CryptoPrimitives) (parsers : WireFormatParsers)
    (before : CoreState) (now : Time) (encodedVaa : EncodedVaa) (outcome : GovernanceOutcome)
    (hLive : CoreStateIsLive crypto before)
    (hAccepted : governanceOutcomeFor crypto parsers before now encodedVaa = .ok outcome)
    (storedIndex : Int) (storedSet : GuardianSet) (expiry : Time)
    (hStored : outcome.successor.guardianSets.lookup storedIndex = some storedSet)
    (hExpiry : storedSet.expirationTime = some expiry) :
    before.guardianSets.lookup storedIndex = some storedSet ∨
      (storedIndex = before.guardianSetIndex ∧ expiry = expiryOfReplacedGuardianSet now) := by
  obtain ⟨vaa, currentSet, action, applied, hSteps⟩ := (governanceOutcomeFor_ok_iff ..).1 hAccepted
  cases action with
  | guardianSetUpgrade chain newIndex newKeys =>
    obtain ⟨hIndex, _, ⟨newSet, hNew, hNewNoExpiry, _⟩, ⟨replacedSet, _, hReplaced⟩, hOthers⟩ :=
      guardianSetUpgrade_accepted_installs_next_set crypto parsers before now encodedVaa outcome vaa chain newIndex
        newKeys hLive hAccepted hSteps.vaaParsed hSteps.actionParsed
    rcases hOthers storedIndex storedSet hStored with hIsNew | hIsReplaced | hKept
    · rw [hIsNew, hNew] at hStored
      cases hStored
      rw [hNewNoExpiry] at hExpiry
      cases hExpiry
    · rw [hIsReplaced, hReplaced] at hStored
      cases hStored
      simp only at hExpiry
      cases hExpiry
      right
      refine ⟨hIsReplaced, ?_⟩
      unfold expiryOfReplacedGuardianSet guardianSetExpirySeconds microsecondsPerSecond
      rfl
    · exact Or.inl hKept
  | setMessageFee chain fee =>
    left
    obtain ⟨_, hPruned⟩ := governance_other_than_upgrade_keeps_index_and_only_prunes crypto parsers before now
      encodedVaa outcome vaa _ hAccepted hSteps.vaaParsed hSteps.actionParsed (by intros; simp)
    rw [hPruned] at hStored
    exact lookup_pruned_implies_lookup now _ hLive.1 storedIndex storedSet hStored
  | transferFees chain amount recipient =>
    left
    obtain ⟨_, hPruned⟩ := governance_other_than_upgrade_keeps_index_and_only_prunes crypto parsers before now
      encodedVaa outcome vaa _ hAccepted hSteps.vaaParsed hSteps.actionParsed (by intros; simp)
    rw [hPruned] at hStored
    exact lookup_pruned_implies_lookup now _ hLive.1 storedIndex storedSet hStored
  | contractUpgrade chain newContract =>
    left
    obtain ⟨_, hPruned⟩ := governance_other_than_upgrade_keeps_index_and_only_prunes crypto parsers before now
      encodedVaa outcome vaa _ hAccepted hSteps.vaaParsed hSteps.actionParsed (by intros; simp)
    rw [hPruned] at hStored
    exact lookup_pruned_implies_lookup now _ hLive.1 storedIndex storedSet hStored

/-! ### A previous set survives while at most three sets are newer -/

/-- Strictly ascending keys inside `(lowest, highest]` number at most `highest - lowest`. -/
theorem ascending_keys_in_window_length_le {valueType : Type} :
    ∀ (entries : OrderedMap valueType) (lowest highest : Int), lowest ≤ highest → entries.KeysStrictlyAscending →
      (∀ entry ∈ entries, lowest < entry.1 ∧ entry.1 ≤ highest) → (entries.length : Int) ≤ highest - lowest
  | [], lowest, highest, hOrdered, _, hWindow => by
    simp only [List.length_nil, Int.ofNat_zero]
    omega
  | entry :: rest, lowest, highest, _, hSorted, hWindow => by
    unfold OrderedMap.KeysStrictlyAscending at hSorted
    simp only [List.map_cons, List.pairwise_cons, List.mem_map] at hSorted
    have hEntry := hWindow entry List.mem_cons_self
    have hRest := ascending_keys_in_window_length_le rest entry.1 highest hEntry.2 hSorted.2 (by
      intro other hOther
      refine ⟨hSorted.1 other.1 ⟨other, hOther, rfl⟩, (hWindow other (List.mem_cons_of_mem _ hOther)).2⟩)
    simp only [List.length_cons]
    omega

theorem higher_active_entries_length_le (now : Time) (storedSets : OrderedMap GuardianSet)
    (hSorted : storedSets.KeysStrictlyAscending) (storedIndex highestIndex : Int) (hOrdered : storedIndex ≤ highestIndex)
    (hHighest : ∀ entry ∈ storedSets, entry.1 ≤ highestIndex) :
    (((storedSets.filter (fun other => isActiveAt other.2 now)).filter
      (fun other => decide (storedIndex < other.1))).length : Int) ≤ highestIndex - storedIndex := by
  apply ascending_keys_in_window_length_le _ storedIndex highestIndex hOrdered
  · exact OrderedMap.sublist_ascending (List.filter_sublist.trans List.filter_sublist) hSorted
  · intro entry hEntry
    have hFacts := List.mem_filter.1 hEntry
    have hMem := (List.mem_filter.1 hFacts.1).1
    exact ⟨by simpa using hFacts.2, hHighest entry hMem⟩

theorem prune_keeps_set_within_three_of_highest (now : Time) (storedSets : OrderedMap GuardianSet)
    (hSorted : storedSets.KeysStrictlyAscending) (storedIndex highestIndex : Int) (storedSet : GuardianSet)
    (hHighest : ∀ entry ∈ storedSets, entry.1 ≤ highestIndex)
    (hStored : storedSets.lookup storedIndex = some storedSet) (hActive : isActiveAt storedSet now = true)
    (hRecent : highestIndex ≤ storedIndex + 3) :
    (pruneStoredGuardianSets now storedSets).lookup storedIndex = some storedSet := by
  have hMem := OrderedMap.lookup_some_mem _ _ _ hStored
  have hCount := higher_active_entries_length_le now storedSets hSorted storedIndex highestIndex (hHighest _ hMem)
    hHighest
  have hKept := prune_keeps_active_entry_with_few_higher_keys now storedSets hSorted (storedIndex, storedSet) 3
    (by decide) hMem hActive (by simp only; omega)
  exact (OrderedMap.lookup_some_iff_mem _ _ _ (pruned_ascending now storedSets hSorted)).2 hKept

/-- An accepted governance VAA keeps, unchanged, each previous set that is active at `now` and has at most three newer
indices after the step. With F-VG-2 (phase 1 `fourGuardianSetUpgrades_drop_active_genesis_set`) the bound three is
tight: a fourth upgrade within the window drops the set. -/
theorem governance_keeps_active_previous_set_within_three (crypto : CryptoPrimitives) (parsers : WireFormatParsers)
    (before : CoreState) (now : Time) (encodedVaa : EncodedVaa) (outcome : GovernanceOutcome)
    (hLive : CoreStateIsLive crypto before)
    (hAccepted : governanceOutcomeFor crypto parsers before now encodedVaa = .ok outcome)
    (storedIndex : Int) (storedSet : GuardianSet) (expiry : Time)
    (hStored : before.guardianSets.lookup storedIndex = some storedSet)
    (hExpiry : storedSet.expirationTime = some expiry) (hActive : isActiveAt storedSet now = true)
    (hRecent : outcome.successor.guardianSetIndex ≤ storedIndex + 3) :
    outcome.successor.guardianSets.lookup storedIndex = some storedSet := by
  have hConsistent := (ensureHolds_of_live hLive).guardianSetsAreConsistent
  obtain ⟨_, ⟨currentSet, hCurrent, hCurrentNoExpiry⟩, hEntries⟩ := hConsistent
  have hBelowCurrent : ∀ entry ∈ before.guardianSets, entry.1 ≤ before.guardianSetIndex :=
    fun entry hMem => (hEntries entry hMem).2.1
  have hNotCurrent : storedIndex ≠ before.guardianSetIndex := by
    intro hIsCurrent
    rw [hIsCurrent, hCurrent] at hStored
    cases hStored
    rw [hCurrentNoExpiry] at hExpiry
    cases hExpiry
  obtain ⟨vaa, _, action, applied, hSteps⟩ := (governanceOutcomeFor_ok_iff ..).1 hAccepted
  cases action with
  | guardianSetUpgrade chain newIndex newKeys =>
    obtain ⟨_, hIndex, _, _, _, upgradedFrom, hUpgradedFrom, hApplied⟩ :=
      (applyGovernance_guardianSetUpgrade_ok_iff ..).1 hSteps.actionApplied
    have hSorted := upgradedGuardianSets_ascending before now upgradedFrom newIndex newKeys hLive.1
    have hSuccessorSets : outcome.successor.guardianSets =
        pruneStoredGuardianSets now (upgradedGuardianSets before now upgradedFrom newIndex newKeys) := by
      rw [hSteps.outcomeIsBuilt, hApplied]; rfl
    have hSuccessorIndex : outcome.successor.guardianSetIndex = newIndex := by
      rw [hSteps.outcomeIsBuilt, hApplied]; rfl
    rw [hSuccessorIndex] at hRecent
    rw [hSuccessorSets]
    have hStoredBelow : storedIndex ≤ before.guardianSetIndex :=
      hBelowCurrent _ (OrderedMap.lookup_some_mem _ _ _ hStored)
    have hUpgradedLookup : (upgradedGuardianSets before now upgradedFrom newIndex newKeys).lookup storedIndex =
        some storedSet := by
      rw [lookup_upgradedGuardianSets before now upgradedFrom newIndex newKeys (by omega), ite_eq_right (by omega),
        ite_eq_right hNotCurrent]
      exact hStored
    apply prune_keeps_set_within_three_of_highest now _ hSorted storedIndex newIndex storedSet _ hUpgradedLookup
      hActive hRecent
    intro entry hMem
    by_cases hHigher : before.guardianSetIndex < entry.1
    · rw [upgradedGuardianSets_higher_entries crypto before now upgradedFrom newIndex newKeys hLive hIndex entry hMem
        hHigher]
      exact Int.le_refl _
    · omega
  | setMessageFee chain fee =>
    obtain ⟨hSameIndex, hPruned⟩ := governance_other_than_upgrade_keeps_index_and_only_prunes crypto parsers before now
      encodedVaa outcome vaa _ hAccepted hSteps.vaaParsed hSteps.actionParsed (by intros; simp)
    rw [hPruned]
    exact prune_keeps_set_within_three_of_highest now _ hLive.1 storedIndex before.guardianSetIndex storedSet
      hBelowCurrent hStored hActive (by omega)
  | transferFees chain amount recipient =>
    obtain ⟨hSameIndex, hPruned⟩ := governance_other_than_upgrade_keeps_index_and_only_prunes crypto parsers before now
      encodedVaa outcome vaa _ hAccepted hSteps.vaaParsed hSteps.actionParsed (by intros; simp)
    rw [hPruned]
    exact prune_keeps_set_within_three_of_highest now _ hLive.1 storedIndex before.guardianSetIndex storedSet
      hBelowCurrent hStored hActive (by omega)
  | contractUpgrade chain newContract =>
    obtain ⟨hSameIndex, hPruned⟩ := governance_other_than_upgrade_keeps_index_and_only_prunes crypto parsers before now
      encodedVaa outcome vaa _ hAccepted hSteps.vaaParsed hSteps.actionParsed (by intros; simp)
    rw [hPruned]
    exact prune_keeps_set_within_three_of_highest now _ hLive.1 storedIndex before.guardianSetIndex storedSet
      hBelowCurrent hStored hActive (by omega)

/-- The new set has no expiry, so it is active at each time from the upgrade on. -/
theorem upgrade_installs_set_active_at_every_time (crypto : CryptoPrimitives) (parsers : WireFormatParsers)
    (before : CoreState) (upgradeTime : Time) (upgradeVaa : EncodedVaa) (outcome : GovernanceOutcome) (vaa : VAA)
    (chain newIndex : Int) (newKeys : List GuardianAddress) (hLive : CoreStateIsLive crypto before)
    (hAccepted : governanceOutcomeFor crypto parsers before upgradeTime upgradeVaa = .ok outcome)
    (hParsed : parsers.parseVAA upgradeVaa = .ok vaa)
    (hAction : parsers.parseGovernance vaa.payload = .ok (.guardianSetUpgrade chain newIndex newKeys)) :
    ∃ newSet, outcome.successor.guardianSets.lookup newIndex = some newSet ∧
      guardianAddressesOf newSet = newKeys ∧ ∀ time, isActiveAt newSet time = true := by
  obtain ⟨hSuccessorIndex, hIndex, ⟨newSet, hNew, hNoExpiry, hAddresses⟩, _, _⟩ :=
    guardianSetUpgrade_accepted_installs_next_set crypto parsers before upgradeTime upgradeVaa outcome vaa chain newIndex
      newKeys hLive hAccepted hParsed hAction
  refine ⟨newSet, by rw [hIndex, ← hSuccessorIndex]; exact hNew, hAddresses, fun time => ?_⟩
  simp [isActiveAt, hNoExpiry]

end PartD.GuardianSetRotation
