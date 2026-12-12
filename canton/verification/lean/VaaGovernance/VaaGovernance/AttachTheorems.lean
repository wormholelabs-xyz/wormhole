import VaaGovernance.GovernanceInvariant

/-! P6: `coreStateWithAttachedGuardianPublicKeys` and `attachGuardianPublicKeysToSet`. -/

namespace VaaGovernance

theorem mem_fromList_aux {valueType : Type} :
    ∀ (entries accumulated : List (Int × valueType)) (entry : Int × valueType),
      entry ∈ entries.foldl (fun accumulatedMap element => OrderedMap.insert element.1 element.2 accumulatedMap)
        accumulated →
      entry ∈ accumulated ∨ entry ∈ entries
  | [], accumulated, entry, h => Or.inl h
  | head :: rest, accumulated, entry, h => by
    simp only [List.foldl_cons] at h
    rcases mem_fromList_aux rest _ entry h with hAccumulated | hRest
    · rcases OrderedMap.mem_insert _ _ accumulated entry hAccumulated with hHead | hOld
      · exact Or.inr (by simp [hHead])
      · exact Or.inl hOld
    · exact Or.inr (List.mem_cons_of_mem _ hRest)

theorem lookup_fromList_some_mem {valueType : Type} (entries : List (Int × valueType)) (key : Int)
    (value : valueType) (h : (OrderedMap.fromList entries).lookup key = some value) : (key, value) ∈ entries := by
  have hMem := OrderedMap.lookup_some_mem _ _ _ h
  unfold OrderedMap.fromList at hMem
  rcases mem_fromList_aux entries [] (key, value) hMem with hEmpty | hEntries
  · simp at hEmpty
  · exact hEntries

theorem getElem?_range_zip {α : Type} (elements : List α) (position : Nat) (element : α)
    (h : elements[position]? = some element) :
    ((List.range elements.length).zip elements)[position]? = some (position, element) := by
  rw [List.getElem?_zip_eq_some]
  refine ⟨?_, h⟩
  exact List.getElem?_range (List.getElem?_eq_some_iff.1 h).1

theorem attachedPublicKeyCount_le_numGuardians (guardianSet : GuardianSet) :
    attachedPublicKeyCount guardianSet ≤ numGuardians guardianSet := by
  unfold attachedPublicKeyCount numGuardians
  have := List.length_filter_le (fun member : GuardianSetMember => member.publicKey.isSome) guardianSet.members
  omega

/-- What a successful `attachGuardianPublicKeysToSet` guarantees. -/
structure AttachResultFacts (crypto : CryptoPrimitives) (publicKeys : List GuardianPublicKey)
    (guardianSet attached : GuardianSet) : Prop where
  submittedAtLeastOneKey : 1 ≤ publicKeys.length
  submittedKeysAreDistinct : publicKeys.Nodup
  expiryIsUnchanged : attached.expirationTime = guardianSet.expirationTime
  memberCountIsUnchanged : attached.members.length = guardianSet.members.length
  addressesAreUnchanged : guardianAddressesOf attached = guardianAddressesOf guardianSet
  attachedCountGrowsBySubmittedCount :
    attachedPublicKeyCount attached = attachedPublicKeyCount guardianSet + publicKeys.length
  membersAreWellFormed : GuardianSetMembersAreWellFormed crypto attached.members
  existingKeysAreKept : ∀ (position : Nat) (member : GuardianSetMember) (publicKey : GuardianPublicKey),
    guardianSet.members[position]? = some member → member.publicKey = some publicKey →
    ∃ attachedMember, attached.members[position]? = some attachedMember ∧ attachedMember.publicKey = some publicKey

theorem attachGuardianPublicKeysToSet_ok_facts (crypto : CryptoPrimitives) (publicKeys : List GuardianPublicKey)
    (guardianSet attached : GuardianSet)
    (h : attachGuardianPublicKeysToSet crypto publicKeys guardianSet = .ok attached) :
    AttachResultFacts crypto publicKeys guardianSet attached := by
  unfold attachGuardianPublicKeysToSet at h
  simp only [unit_bind_ok_iff, assertMsg_ok_iff, decide_eq_true_eq] at h
  obtain ⟨hAtLeastOne, _, hDistinct, h⟩ := h
  rw [except_bind_ok_iff] at h
  obtain ⟨positionedKeys, _, h⟩ := h
  rw [unit_bind_ok_iff, forEachOrFail_ok_iff] at h
  obtain ⟨hNotAttached, h⟩ := h
  simp only [unit_bind_ok_iff, assertMsg_ok_iff, beq_iff_eq, pure, Except.pure, Except.ok.injEq] at h
  obtain ⟨hAddresses, hCount, hWellFormed, rfl⟩ := h
  refine ⟨by omega, ?_, rfl, by simp, hAddresses, by omega,
    (checkGuardianSetMembersAreWellFormed_ok_iff crypto _).1 hWellFormed, ?_⟩
  · exact (distinctElementCount_eq_length_iff_nodup publicKeys).1 (by omega)
  · intro position member publicKey hMember hKey
    simp only [List.getElem?_map, getElem?_range_zip _ position member hMember, Option.map_some]
    refine ⟨_, rfl, ?_⟩
    split
    · exact hKey
    · rename_i attachedKey hLookup
      exfalso
      have hPositioned := lookup_fromList_some_mem positionedKeys position attachedKey hLookup
      have hCheck := (assertMsg_ok_iff _ _).1 (hNotAttached _ hPositioned)
      simp only [listElementAt, show ¬ ((position : Int) < 0) by omega, ite_false, Int.toNat_natCast, hMember,
        Option.elim_some] at hCheck
      rw [hKey] at hCheck
      simp at hCheck

/-- P6: what an accepted attach changes and keeps. -/
theorem attach_changes_only_target_set_keys (crypto : CryptoPrimitives) (before after : CoreState) (now : Time)
    (targetGuardianSetIndex : Int) (publicKeys : List GuardianPublicKey) (hLive : CoreStateIsLive crypto before)
    (hAccepted : coreStateWithAttachedGuardianPublicKeys crypto before now targetGuardianSetIndex publicKeys = .ok after) :
    { after with guardianSets := before.guardianSets } = before ∧
    (∀ storedIndex, storedIndex ≠ targetGuardianSetIndex →
      after.guardianSets.lookup storedIndex = before.guardianSets.lookup storedIndex) ∧
    ∃ targetBefore targetAfter,
      before.guardianSets.lookup targetGuardianSetIndex = some targetBefore ∧
      after.guardianSets.lookup targetGuardianSetIndex = some targetAfter ∧
      isActiveAt targetBefore now = true ∧
      guardianAddressesOf targetAfter = guardianAddressesOf targetBefore ∧
      targetAfter.expirationTime = targetBefore.expirationTime ∧
      attachedPublicKeyCount targetAfter = attachedPublicKeyCount targetBefore + publicKeys.length ∧
      (∀ member ∈ targetAfter.members, ∀ publicKey, member.publicKey = some publicKey →
        crypto.guardianAddressFromPublicKey publicKey = member.address) ∧
      AttachResultFacts crypto publicKeys targetBefore targetAfter := by
  have _ := hLive
  unfold coreStateWithAttachedGuardianPublicKeys at hAccepted
  rw [except_bind_ok_iff] at hAccepted
  obtain ⟨targetSet, hTarget, hAccepted⟩ := hAccepted
  have hLookup := (optionalToEither_ok_iff _ _ _).1 hTarget
  rw [assertMsg_bind_ok_iff] at hAccepted
  obtain ⟨hActive, hAccepted⟩ := hAccepted
  rw [except_bind_ok_iff] at hAccepted
  obtain ⟨attachedSet, hAttached, hAccepted⟩ := hAccepted
  rw [unit_bind_ok_iff] at hAccepted
  obtain ⟨_, hAccepted⟩ := hAccepted
  simp only [pure, Except.pure, Except.ok.injEq] at hAccepted
  subst hAccepted
  have hFacts := attachGuardianPublicKeysToSet_ok_facts crypto publicKeys targetSet attachedSet hAttached
  refine ⟨rfl, fun storedIndex hNe => OrderedMap.lookup_insert_other _ _ _ hNe _, targetSet, attachedSet, hLookup,
    OrderedMap.lookup_insert_same _ _ _, hActive, hFacts.addressesAreUnchanged, hFacts.expiryIsUnchanged,
    hFacts.attachedCountGrowsBySubmittedCount, ?_, hFacts⟩
  intro member hMember publicKey hKey
  exact (hFacts.membersAreWellFormed.2 member hMember publicKey hKey).2

/-- P6: an accepted attach yields a successor that passes the `CoreState` ensure at `create`. -/
theorem attach_preserves_coreState_ensure (crypto : CryptoPrimitives) (before after : CoreState) (now : Time)
    (targetGuardianSetIndex : Int) (publicKeys : List GuardianPublicKey) (hLive : CoreStateIsLive crypto before)
    (hAccepted : coreStateWithAttachedGuardianPublicKeys crypto before now targetGuardianSetIndex publicKeys = .ok after) :
    CoreStateIsLive crypto after := by
  obtain ⟨hOtherFields, hOthers, targetBefore, targetAfter, hLookupBefore, hLookupAfter, _, _, hExpiry, hCount, _,
    hFacts⟩ := attach_changes_only_target_set_keys crypto before after now targetGuardianSetIndex publicKeys hLive hAccepted
  have hEnsure := ensureHolds_of_live hLive
  have hSetsEq : after.guardianSets = before.guardianSets.insert targetGuardianSetIndex targetAfter := by
    unfold coreStateWithAttachedGuardianPublicKeys at hAccepted
    rw [except_bind_ok_iff] at hAccepted
    obtain ⟨targetSet, hTarget, hAccepted⟩ := hAccepted
    have hTargetSet : targetSet = targetBefore := by
      rw [optionalToEither_ok_iff, hLookupBefore] at hTarget; cases hTarget; rfl
    subst hTargetSet
    rw [assertMsg_bind_ok_iff, except_bind_ok_iff] at hAccepted
    obtain ⟨_, attachedSet, _, hAccepted⟩ := hAccepted
    rw [unit_bind_ok_iff] at hAccepted
    simp only [pure, Except.pure, Except.ok.injEq] at hAccepted
    obtain ⟨_, hAccepted⟩ := hAccepted
    subst hAccepted
    have : attachedSet = targetAfter := by
      have := hLookupAfter; simp only [OrderedMap.lookup_insert_same, Option.some.injEq] at this; exact this
    rw [this]
  have hSorted : after.guardianSets.KeysStrictlyAscending := by
    rw [hSetsEq]; exact OrderedMap.insert_ascending _ _ _ hLive.1
  have hSame : ∀ storedIndex, after.guardianSets.lookup storedIndex =
      if storedIndex = targetGuardianSetIndex then some targetAfter else before.guardianSets.lookup storedIndex := by
    intro storedIndex
    by_cases hIs : storedIndex = targetGuardianSetIndex
    · rw [ite_eq_left hIs, hIs, hLookupAfter]
    · rw [ite_eq_right hIs, hOthers storedIndex hIs]
  have hField : ∀ {fieldType : Type} (field : CoreState → fieldType),
      (∀ coreState sets, field { coreState with guardianSets := sets } = field coreState) →
      field after = field before := by
    intro fieldType field hIgnores
    exact (hIgnores after before.guardianSets).symm.trans (congrArg field hOtherFields)
  obtain ⟨hIndexFits, ⟨currentSet, hCurrent, hCurrentNoExpiry⟩, hEntries⟩ := hEnsure.guardianSetsAreConsistent
  have hTargetFacts := hEntries _ (OrderedMap.lookup_some_mem _ _ _ hLookupBefore)
  have hIndexSame : after.guardianSetIndex = before.guardianSetIndex := hField (·.guardianSetIndex) (fun _ _ => rfl)
  have hGenesisSame : after.genesisGuardianSetIndex = before.genesisGuardianSetIndex :=
    hField (·.genesisGuardianSetIndex) (fun _ _ => rfl)
  refine ⟨hSorted, (coreStateEnsure_iff crypto after).2 ?_⟩
  refine
    { feeRecipientIsNotGuardianGovernance := by
        rw [hField (·.feeRecipient) (fun _ _ => rfl), hField (·.guardianGovernance) (fun _ _ => rfl)]
        exact hEnsure.feeRecipientIsNotGuardianGovernance
      instrumentAdminIsNotGuardianGovernance := by
        rw [hField (·.feeInstrument) (fun _ _ => rfl), hField (·.guardianGovernance) (fun _ _ => rfl)]
        exact hEnsure.instrumentAdminIsNotGuardianGovernance
      instrumentAdminIsNotFeeRecipient := by
        rw [hField (·.feeInstrument) (fun _ _ => rfl), hField (·.feeRecipient) (fun _ _ => rfl)]
        exact hEnsure.instrumentAdminIsNotFeeRecipient
      messageFeeIsNonNegative := by
        rw [hField (·.messageFee) (fun _ _ => rfl)]; exact hEnsure.messageFeeIsNonNegative
      messageFeeTimestampFitsUint32 := by
        rw [hField (·.messageFeeGovernanceTimestampSeconds) (fun _ _ => rfl)]
        exact hEnsure.messageFeeTimestampFitsUint32
      guardianSetsAreConsistent := ?_
      governanceContractIsWellFormed := by
        rw [hField (·.governanceContract) (fun _ _ => rfl)]; exact hEnsure.governanceContractIsWellFormed
      storedSetCountIsBounded := by
        rw [hSetsEq, OrderedMap.length_insert_of_mem_keys _ _ _ hLive.1
          (OrderedMap.mem_keys_of_lookup_some _ _ _ hLookupBefore)]
        exact hEnsure.storedSetCountIsBounded
      genesisIndexFitsUint32 := by rw [hGenesisSame]; exact hEnsure.genesisIndexFitsUint32
      indexIsAtLeastGenesis := by rw [hIndexSame, hGenesisSame]; exact hEnsure.indexIsAtLeastGenesis
      genesisStateHasEveryGuardianKey := ?_ }
  · rw [hIndexSame]
    refine ⟨hIndexFits, ?_, ?_⟩
    · by_cases hIsTarget : before.guardianSetIndex = targetGuardianSetIndex
      · refine ⟨targetAfter, by rw [hSame, ite_eq_left hIsTarget], ?_⟩
        rw [hExpiry]
        rw [hIsTarget, hLookupBefore] at hCurrent
        cases hCurrent
        exact hCurrentNoExpiry
      · exact ⟨currentSet, by rw [hSame, ite_eq_right hIsTarget]; exact hCurrent, hCurrentNoExpiry⟩
    · intro storedEntry hMem
      have hEntryLookup := (OrderedMap.lookup_some_iff_mem _ _ _ hSorted).2 hMem
      rw [hSame] at hEntryLookup
      by_cases hIsTarget : storedEntry.1 = targetGuardianSetIndex
      · rw [ite_eq_left hIsTarget] at hEntryLookup
        have hValue : storedEntry.2 = targetAfter := (Option.some.inj hEntryLookup).symm
        rw [hIsTarget, hValue, hExpiry]
        exact ⟨hTargetFacts.1, hTargetFacts.2.1, hTargetFacts.2.2.1, hFacts.membersAreWellFormed⟩
      · rw [ite_eq_right hIsTarget] at hEntryLookup
        exact hEntries storedEntry (OrderedMap.lookup_some_mem _ _ _ hEntryLookup)
  · intro hGenesis
    rw [hIndexSame, hGenesisSame] at hGenesis
    have hTargetKeyed := hEnsure.genesisStateHasEveryGuardianKey hGenesis _
      (OrderedMap.lookup_some_mem _ _ _ hLookupBefore)
    have hBound := attachedPublicKeyCount_le_numGuardians targetAfter
    have hMembers := hFacts.memberCountIsUnchanged
    have hAtLeastOne := hFacts.submittedAtLeastOneKey
    simp only [numGuardians] at hTargetKeyed hBound
    rw [hMembers] at hBound
    omega

theorem keys_insert_of_mem_keys {valueType : Type} (key : Int) (value : valueType) :
    ∀ (entries : OrderedMap valueType), entries.KeysStrictlyAscending → key ∈ entries.map Prod.fst →
      (entries.insert key value).keys = entries.keys
  | [], _, h => by simp at h
  | (entryKey, entryValue) :: rest, hSorted, h => by
    unfold OrderedMap.KeysStrictlyAscending at hSorted
    simp only [List.map_cons, List.pairwise_cons] at hSorted
    simp only [List.map_cons, List.mem_cons] at h
    unfold OrderedMap.keys
    simp only [OrderedMap.insert]
    split
    · rcases h with h | h
      · omega
      · have := hSorted.1 key h; omega
    · split
      · rename_i _ hEq; simp [hEq]
      · rcases h with h | h
        · omega
        · have := keys_insert_of_mem_keys key value rest hSorted.2 h
          unfold OrderedMap.keys at this
          simp [this]

theorem delete_of_not_mem_keys {valueType : Type} (key : Int) :
    ∀ (entries : OrderedMap valueType), key ∉ entries.map Prod.fst → entries.delete key = entries
  | [], _ => rfl
  | (entryKey, entryValue) :: rest, h => by
    simp only [List.map_cons, List.mem_cons, not_or] at h
    simp only [OrderedMap.delete]
    rw [ite_eq_right (fun hEq => h.1 hEq.symm), delete_of_not_mem_keys key rest h.2]

theorem delete_insert_same {valueType : Type} (key : Int) (value : valueType) :
    ∀ (entries : OrderedMap valueType), entries.KeysStrictlyAscending →
      (entries.insert key value).delete key = entries.delete key
  | [], _ => by simp [OrderedMap.insert, OrderedMap.delete]
  | (entryKey, entryValue) :: rest, hSorted => by
    unfold OrderedMap.KeysStrictlyAscending at hSorted
    simp only [List.map_cons, List.pairwise_cons] at hSorted
    simp only [OrderedMap.insert]
    split
    · rename_i hLess
      have hAbsent : key ∉ ((entryKey, entryValue) :: rest).map Prod.fst := by
        simp only [List.map_cons, List.mem_cons, not_or]
        refine ⟨by omega, fun hMem => ?_⟩
        have := hSorted.1 key hMem; omega
      simp only [OrderedMap.delete, ite_true]
      exact (delete_of_not_mem_keys key _ hAbsent).symm
    · split
      · rename_i _ hEq
        subst hEq
        simp [OrderedMap.delete]
      · rename_i _ hNe
        simp only [OrderedMap.delete]
        rw [ite_eq_right (fun h => hNe h.symm), ite_eq_right (fun h => hNe h.symm), delete_insert_same key value rest hSorted.2]

/-- P6 liveness: the redundant `checkAttachChangesOnlyTargetSetKeys` never rejects a successful set attach. -/
theorem coreStateWithAttachedGuardianPublicKeys_accepts_successful_set_attach (crypto : CryptoPrimitives)
    (before : CoreState) (now : Time) (targetGuardianSetIndex : Int) (publicKeys : List GuardianPublicKey)
    (targetSet attachedSet : GuardianSet) (hLive : CoreStateIsLive crypto before)
    (hLookup : before.guardianSets.lookup targetGuardianSetIndex = some targetSet)
    (hActive : isActiveAt targetSet now = true)
    (hAttached : attachGuardianPublicKeysToSet crypto publicKeys targetSet = .ok attachedSet) :
    coreStateWithAttachedGuardianPublicKeys crypto before now targetGuardianSetIndex publicKeys =
      .ok { before with guardianSets := before.guardianSets.insert targetGuardianSetIndex attachedSet } := by
  have hFacts := attachGuardianPublicKeysToSet_ok_facts crypto publicKeys targetSet attachedSet hAttached
  have hKeyMem := OrderedMap.mem_keys_of_lookup_some _ _ _ hLookup
  unfold coreStateWithAttachedGuardianPublicKeys
  rw [except_bind_ok_iff]
  refine ⟨targetSet, (optionalToEither_ok_iff _ _ _).2 hLookup, ?_⟩
  rw [assertMsg_bind_ok_iff]
  refine ⟨hActive, ?_⟩
  rw [except_bind_ok_iff]
  refine ⟨attachedSet, hAttached, ?_⟩
  rw [unit_bind_ok_iff]
  refine ⟨?_, rfl⟩
  unfold checkAttachChangesOnlyTargetSetKeys
  simp only [unit_bind_ok_iff, assertMsg_ok_iff, beq_iff_eq]
  refine ⟨trivial, keys_insert_of_mem_keys _ _ _ hLive.1 hKeyMem, delete_insert_same _ _ _ hLive.1, ?_⟩
  rw [hLookup, OrderedMap.lookup_insert_same]
  simp only [unit_bind_ok_iff, assertMsg_ok_iff, beq_iff_eq]
  exact ⟨hFacts.addressesAreUnchanged, hFacts.expiryIsUnchanged, hFacts.attachedCountGrowsBySubmittedCount⟩

end VaaGovernance

#print axioms VaaGovernance.attach_changes_only_target_set_keys
#print axioms VaaGovernance.attach_preserves_coreState_ensure
#print axioms VaaGovernance.coreStateWithAttachedGuardianPublicKeys_accepts_successful_set_attach
