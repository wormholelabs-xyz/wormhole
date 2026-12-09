import VaaGovernance.GovernanceTheorems
import VaaGovernance.Genesis

/-! Machine-checked witnesses for the findings in `canton/verification/FINDINGS.md` (area VaaGovernance). -/

namespace VaaGovernance

/-- F-VG-1: one signature by a member with no attached key rejects the whole VAA, whatever the other signatures. -/
theorem verifyVaa_rejects_signature_of_member_without_key (crypto : CryptoPrimitives) (guardianSet : GuardianSet)
    (vaa : VAA) (now : Time) (signature : Signature) (member : GuardianSetMember)
    (hSigned : signature ∈ vaa.signatures)
    (hMember : guardianSetMemberAt guardianSet signature.guardianIndex = some member)
    (hNoKey : member.publicKey = none) :
    verifyVAA crypto guardianSet vaa now ≠ .ok () := by
  intro hAccepted
  obtain ⟨_, _, _, _, hEach⟩ := (verifyVAA_ok_iff crypto guardianSet vaa now).1 hAccepted
  obtain ⟨foundMember, publicKey, hFound, hKey, _⟩ :=
    (verifyGuardianSignature_ok_iff crypto guardianSet vaa.hash signature).1 (hEach signature hSigned)
  rw [hMember] at hFound
  cases hFound
  rw [hNoKey] at hKey
  cases hKey

/-! ### F-VG-2 on reachable states: genesis, then four GuardianSetUpgrades within 24 hours -/

theorem checkIsExactByteWidthLowercaseHex_replicate (byteWidth : Nat) (digit : Char)
    (hDigit : isLowercaseHexDigit digit = true) :
    checkIsExactByteWidthLowercaseHex byteWidth (String.ofList (List.replicate (2 * byteWidth) digit)) = true := by
  simp [checkIsExactByteWidthLowercaseHex, String.length_ofList, String.all_bool_eq, hDigit]

/-- A 20-byte guardian address: forty copies of one hex digit. -/
def guardianAddressOfDigit (digit : Char) : GuardianAddress := ⟨String.ofList (List.replicate (2 * 20) digit)⟩

/-- The 64 bytes after the `04` prefix of `witnessGenesisKey`. -/
def witnessKeyTail : List Char := List.replicate 128 '1'

/-- The genesis guardian key of the VG-2 witness: `04` and 64 bytes. -/
def witnessGenesisKey : GuardianPublicKey := ⟨String.ofList ('0' :: '4' :: witnessKeyTail)⟩

theorem witnessGenesisKey_isWellFormed : witnessGenesisKey.checkHexValueIsWellFormed = true := by
  simp only [witnessGenesisKey, GuardianPublicKey.checkHexValueIsWellFormed, checkIsExactByteWidthLowercaseHex,
    Bool.and_eq_true, beq_iff_eq]
  refine ⟨⟨by rw [String.length_ofList]; simp [witnessKeyTail], ?_⟩, ?_⟩
  · rw [String.all_bool_eq, String.toList_ofList]
    simp [witnessKeyTail, isLowercaseHexDigit]
  · simp only [String.startsWith_string_iff, String.toList_ofList]
    exact ⟨witnessKeyTail, rfl⟩

theorem guardianAddressOfDigit_isWellFormed (digit : Char) (hDigit : isLowercaseHexDigit digit = true) :
    (guardianAddressOfDigit digit).checkHexValueIsWellFormed = true :=
  checkIsExactByteWidthLowercaseHex_replicate 20 digit hDigit

/-- One accepted GuardianSetUpgrade to the single guardian `newAddress`: the successor `governanceOutcomeFor` creates. -/
def stateAfterSingleGuardianUpgrade (before : CoreState) (now : Time) (newAddress : GuardianAddress) : CoreState :=
  match before.guardianSets.lookup before.guardianSetIndex with
  | some currentSet =>
    prunedSuccessor { before with
      guardianSetIndex := before.guardianSetIndex + 1
      guardianSets := upgradedGuardianSets before now currentSet (before.guardianSetIndex + 1) [newAddress] } now
  | none => before

theorem prunedSuccessor_live_of_guardianSetUpgrade (crypto : CryptoPrimitives) (before applied : CoreState)
    (now vaaTimestampSeconds chain newIndex : Int) (newKeys : List GuardianAddress) (hLive : CoreStateIsLive crypto before)
    (hFits : checkGuardianSetIndexFitsUint32 newIndex = true)
    (hApplied : applyGovernance crypto before now vaaTimestampSeconds (.guardianSetUpgrade chain newIndex newKeys) =
      .ok applied) :
    CoreStateIsLive crypto (prunedSuccessor applied now) := by
  have hBefore := appliedStateFacts_of_live crypto before hLive
  obtain ⟨_, hIndex, _, _, hMembers, currentSet, hLookup, rfl⟩ :=
    (applyGovernance_guardianSetUpgrade_ok_iff ..).1 hApplied
  exact prunedSuccessor_live crypto _ now
    { hBefore with
      keysAscend := upgradedGuardianSets_ascending before now currentSet newIndex newKeys hLive.1
      guardianSetsAreConsistent :=
        upgradedGuardianSets_consistent crypto before now currentSet newIndex newKeys hLive hLookup hIndex hFits hMembers
      indexIsAtLeastGenesis := by have := hBefore.indexIsAtLeastGenesis; simp only at this ⊢; omega
      genesisStateHasEveryGuardianKey := by
        intro hGenesis
        have := hBefore.indexIsAtLeastGenesis
        simp only at hGenesis this
        omega }

/-- On a live state, a GuardianSetUpgrade to one usable, unused address applies, its successor is
`stateAfterSingleGuardianUpgrade`, and the successor is live. -/
theorem singleGuardianUpgrade_applies_and_keeps_live (crypto : CryptoPrimitives) (before : CoreState)
    (now vaaTimestampSeconds : Int) (newAddress : GuardianAddress) (hLive : CoreStateIsLive crypto before)
    (hChain : before.chainId = cantonChainId)
    (hFits : checkGuardianSetIndexFitsUint32 (before.guardianSetIndex + 1) = true)
    (hUsable : checkGuardianAddressIsUsable newAddress = .ok ()) :
    ∃ applied, applyGovernance crypto before now vaaTimestampSeconds
        (.guardianSetUpgrade cantonChainId (before.guardianSetIndex + 1) [newAddress]) = .ok applied ∧
      prunedSuccessor applied now = stateAfterSingleGuardianUpgrade before now newAddress ∧
      CoreStateIsLive crypto (stateAfterSingleGuardianUpgrade before now newAddress) := by
  have hAddresses : checkGuardianAddressesAreWellFormed [newAddress] = .ok () := by
    rw [checkGuardianAddressesAreWellFormed_ok_iff]
    refine ⟨by simp, by simp [maxGuardiansPerSet], ?_, by simp⟩
    intro address hMem
    simp only [List.mem_singleton] at hMem
    subst hMem
    exact (checkGuardianAddressIsUsable_ok_iff _).1 hUsable
  obtain ⟨applied, hApplied⟩ := (applyGovernance_guardianSetUpgrade_succeeds_iff crypto before now vaaTimestampSeconds
    cantonChainId (before.guardianSetIndex + 1) [newAddress] hLive).2 ⟨Or.inl hChain.symm, rfl, hAddresses⟩
  have hSuccessorLive := prunedSuccessor_live_of_guardianSetUpgrade crypto before applied now vaaTimestampSeconds _ _ _
    hLive hFits hApplied
  obtain ⟨_, _, _, _, _, currentSet, hLookup, rfl⟩ := (applyGovernance_guardianSetUpgrade_ok_iff ..).1 hApplied
  have hSame : prunedSuccessor { before with
      guardianSetIndex := before.guardianSetIndex + 1
      guardianSets := upgradedGuardianSets before now currentSet (before.guardianSetIndex + 1) [newAddress] } now =
      stateAfterSingleGuardianUpgrade before now newAddress := by
    simp only [stateAfterSingleGuardianUpgrade, hLookup]
  exact ⟨_, hApplied, hSame, hSame ▸ hSuccessorLive⟩


theorem guardianAddressOfDigit_isUsable (digit : Char) (hDigit : isLowercaseHexDigit digit = true)
    (hNonZero : guardianAddressOfDigit digit ≠ zeroGuardianAddress) :
    checkGuardianAddressIsUsable (guardianAddressOfDigit digit) = .ok () :=
  (checkGuardianAddressIsUsable_ok_iff _).2 ⟨guardianAddressOfDigit_isWellFormed digit hDigit, hNonZero⟩

/-- The genesis guardian address of the VG-2 witness. -/
def witnessGenesisAddress : GuardianAddress := guardianAddressOfDigit '1'

/-- A well-formed governance emitter address. -/
def witnessGovernanceContract : EmitterAddress := ⟨String.ofList (List.replicate (2 * 32) '4')⟩

/-- Genesis at set index 0 with one keyed guardian. -/
def witnessGenesisState : CoreState :=
  mkInitialCoreState "guardianGovernance" 1 witnessGovernanceContract
    { guardianSetIndex := 0, guardians := [{ address := witnessGenesisAddress, publicKey := witnessGenesisKey }] }
    { admin := "feeInstrumentAdmin", instrumentName := "Amulet" } "feeCustody"

def witnessStateAfterFirstUpgrade : CoreState :=
  stateAfterSingleGuardianUpgrade witnessGenesisState 0 (guardianAddressOfDigit '2')
def witnessStateAfterSecondUpgrade : CoreState :=
  stateAfterSingleGuardianUpgrade witnessStateAfterFirstUpgrade 1000000 (guardianAddressOfDigit '3')
def witnessStateAfterThirdUpgrade : CoreState :=
  stateAfterSingleGuardianUpgrade witnessStateAfterSecondUpgrade 2000000 (guardianAddressOfDigit '4')
def witnessStateAfterFourthUpgrade : CoreState :=
  stateAfterSingleGuardianUpgrade witnessStateAfterThirdUpgrade 3000000 (guardianAddressOfDigit '5')

/-- The genesis set, replaced by the first upgrade at time 0: it expires at second 86400. -/
def witnessReplacedGenesisSet : GuardianSet :=
  { members := [{ address := witnessGenesisAddress, publicKey := some witnessGenesisKey }],
    expirationTime := some (86400 * 1000000) }

/-- `after` is the successor that `governanceOutcomeFor` creates for an accepted upgrade of `before` to the single
guardian `newAddress` at `now` (`governanceOutcome_accepts_verified_applicable_vaa`), and `after` passes the ensure. -/
def AcceptedSingleGuardianUpgradeStep (crypto : CryptoPrimitives) (before after : CoreState) (now : Time)
    (newAddress : GuardianAddress) : Prop :=
  (∃ applied, applyGovernance crypto before now 0
      (.guardianSetUpgrade cantonChainId (before.guardianSetIndex + 1) [newAddress]) = .ok applied ∧
    prunedSuccessor applied now = after) ∧
  CoreStateIsLive crypto after

theorem acceptedSingleGuardianUpgradeStep_of_live (crypto : CryptoPrimitives) (before : CoreState) (now : Time)
    (digit : Char) (hLive : CoreStateIsLive crypto before) (hChain : before.chainId = cantonChainId)
    (hFits : checkGuardianSetIndexFitsUint32 (before.guardianSetIndex + 1) = true)
    (hDigit : isLowercaseHexDigit digit = true) (hNonZero : guardianAddressOfDigit digit ≠ zeroGuardianAddress) :
    AcceptedSingleGuardianUpgradeStep crypto before
      (stateAfterSingleGuardianUpgrade before now (guardianAddressOfDigit digit)) now (guardianAddressOfDigit digit) := by
  obtain ⟨applied, hApplied, hSuccessor, hSuccessorLive⟩ := singleGuardianUpgrade_applies_and_keeps_live crypto before
    now 0 _ hLive hChain hFits (guardianAddressOfDigit_isUsable digit hDigit hNonZero)
  exact ⟨⟨applied, hApplied, hSuccessor⟩, hSuccessorLive⟩

theorem witnessGenesisState_live (crypto : CryptoPrimitives)
    (hDerives : crypto.guardianAddressFromPublicKey witnessGenesisKey = witnessGenesisAddress) :
    CoreStateIsLive crypto witnessGenesisState := by
  apply mkInitialCoreState_passes_coreState_ensure
  refine
    { addressesAreWellFormed := ?_
      everyKeyIsWellFormed := by simp [witnessGenesisKey_isWellFormed]
      everyKeyDerivesItsAddress := by simp [hDerives]
      indexFitsUint32 := by decide
      governanceContractIsWellFormed := checkIsExactByteWidthLowercaseHex_replicate 32 '4' (by decide)
      feeRecipientIsNotGuardianGovernance := by decide
      instrumentAdminIsNotGuardianGovernance := by decide
      instrumentAdminIsNotFeeRecipient := by decide }
  rw [checkGuardianAddressesAreWellFormed_ok_iff]
  refine ⟨by simp, by simp [maxGuardiansPerSet], ?_, by simp⟩
  intro address hMem
  simp only [List.map_cons, List.map_nil, List.mem_singleton] at hMem
  subst hMem
  exact ⟨guardianAddressOfDigit_isWellFormed '1' (by decide), by decide⟩

/-- F-VG-2 on reachable states. From a genesis that passes the ensure (set 0, one keyed guardian), four accepted
GuardianSetUpgrades at seconds 0, 1, 2 and 3 each give a live successor. After the third, set 0 is stored and active
until second 86400. The fourth prunes it at second 3: four upgrades within 24 hours drop an active set. -/
theorem fourGuardianSetUpgrades_drop_active_genesis_set (crypto : CryptoPrimitives)
    (hDerives : crypto.guardianAddressFromPublicKey witnessGenesisKey = witnessGenesisAddress) :
    CoreStateIsLive crypto witnessGenesisState ∧
    AcceptedSingleGuardianUpgradeStep crypto witnessGenesisState witnessStateAfterFirstUpgrade 0
      (guardianAddressOfDigit '2') ∧
    AcceptedSingleGuardianUpgradeStep crypto witnessStateAfterFirstUpgrade witnessStateAfterSecondUpgrade 1000000
      (guardianAddressOfDigit '3') ∧
    AcceptedSingleGuardianUpgradeStep crypto witnessStateAfterSecondUpgrade witnessStateAfterThirdUpgrade 2000000
      (guardianAddressOfDigit '4') ∧
    AcceptedSingleGuardianUpgradeStep crypto witnessStateAfterThirdUpgrade witnessStateAfterFourthUpgrade 3000000
      (guardianAddressOfDigit '5') ∧
    witnessStateAfterThirdUpgrade.guardianSets.keys = [0, 1, 2, 3] ∧
    (witnessStateAfterThirdUpgrade.guardianSets.lookup 0).map (fun storedSet => storedSet.expirationTime) =
      some (some (86400 * 1000000)) ∧
    (witnessStateAfterThirdUpgrade.guardianSets.lookup 0).map (fun storedSet => isActiveAt storedSet 3000000) =
      some true ∧
    witnessStateAfterFourthUpgrade.guardianSets.keys = [1, 2, 3, 4] ∧
    witnessStateAfterFourthUpgrade.guardianSets.lookup 0 = none := by
  have hGenesis := witnessGenesisState_live crypto hDerives
  have hFirst := acceptedSingleGuardianUpgradeStep_of_live crypto witnessGenesisState 0 '2' hGenesis
    (by decide) (by decide) (by decide) (by decide)
  have hSecond := acceptedSingleGuardianUpgradeStep_of_live crypto witnessStateAfterFirstUpgrade 1000000 '3' hFirst.2
    (by decide) (by decide) (by decide) (by decide)
  have hThird := acceptedSingleGuardianUpgradeStep_of_live crypto witnessStateAfterSecondUpgrade 2000000 '4' hSecond.2
    (by decide) (by decide) (by decide) (by decide)
  have hFourth := acceptedSingleGuardianUpgradeStep_of_live crypto witnessStateAfterThirdUpgrade 3000000 '5' hThird.2
    (by decide) (by decide) (by decide) (by decide)
  exact ⟨hGenesis, hFirst, hSecond, hThird, hFourth, by decide, by decide, by decide, by decide, by decide⟩

/-- The hypothesis of `fourGuardianSetUpgrades_drop_active_genesis_set` is satisfiable. -/
theorem fourGuardianSetUpgrades_witness_hypothesis_is_satisfiable :
    ∃ crypto : CryptoPrimitives, crypto.guardianAddressFromPublicKey witnessGenesisKey = witnessGenesisAddress :=
  ⟨{ guardianAddressFromPublicKey := fun _ => witnessGenesisAddress,
     verifySecp256k1Signature := fun _ _ _ _ => true }, rfl⟩

end VaaGovernance

#print axioms VaaGovernance.verifyVaa_rejects_signature_of_member_without_key
#print axioms VaaGovernance.fourGuardianSetUpgrades_drop_active_genesis_set
#print axioms VaaGovernance.fourGuardianSetUpgrades_witness_hypothesis_is_satisfiable
