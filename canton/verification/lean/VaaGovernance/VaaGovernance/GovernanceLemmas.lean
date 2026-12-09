import VaaGovernance.StateLemmas
import VaaGovernance.VerifyVaaTheorems

/-! Step lemmas of `governanceOutcomeFor` and `applyGovernance`. -/

namespace VaaGovernance

theorem currentGuardianSetOf_ok_iff (coreState : CoreState) (currentSet : GuardianSet) :
    currentGuardianSetOf coreState = .ok currentSet ↔
      coreState.guardianSets.lookup coreState.guardianSetIndex = some currentSet := by
  unfold currentGuardianSetOf
  split
  · rename_i foundSet hFound
    rw [hFound]
    constructor
    · intro h; cases h; rfl
    · intro h; cases h; rfl
  · rename_i hMissing
    rw [hMissing]
    simp

theorem alterOrFail_expireCurrent_ok_iff (storedSets : OrderedMap GuardianSet) (expiry : Option Time)
    (currentIndex : Int) (result : OrderedMap GuardianSet) :
    storedSets.alterOrFail (expireCurrent expiry) currentIndex = .ok result ↔
      ∃ currentSet, storedSets.lookup currentIndex = some currentSet ∧
        result = storedSets.insert currentIndex { currentSet with expirationTime := expiry } := by
  unfold OrderedMap.alterOrFail expireCurrent
  cases hLookup : storedSets.lookup currentIndex with
  | none => simp [bind, Except.bind]
  | some currentSet =>
    simp only [bind, Except.bind, pure, Except.pure]
    constructor
    · intro h; cases h; exact ⟨currentSet, rfl, rfl⟩
    · rintro ⟨foundSet, hFound, rfl⟩; cases hFound; rfl

/-- The guardian set a `GuardianSetUpgrade` installs. -/
def upgradedGuardianSet (coreState : CoreState) (newKeys : List GuardianAddress) : GuardianSet :=
  { members := guardianSetMembersWithKnownKeys coreState.guardianSets.values newKeys, expirationTime := none }

/-- The stored sets after a `GuardianSetUpgrade`, before pruning. -/
def upgradedGuardianSets (coreState : CoreState) (now : Time) (currentSet : GuardianSet) (newIndex : Int)
    (newKeys : List GuardianAddress) : OrderedMap GuardianSet :=
  (coreState.guardianSets.insert coreState.guardianSetIndex
      { currentSet with expirationTime := some (expiryOfReplacedGuardianSet now) }).insert
    newIndex (upgradedGuardianSet coreState newKeys)

theorem applyGovernance_guardianSetUpgrade_ok_iff (crypto : CryptoPrimitives) (before : CoreState) (now : Time)
    (vaaTimestampSeconds chain newIndex : Int) (newKeys : List GuardianAddress) (applied : CoreState) :
    applyGovernance crypto before now vaaTimestampSeconds (.guardianSetUpgrade chain newIndex newKeys) = .ok applied ↔
      (chain = before.chainId ∨ chain = 0) ∧ newIndex = before.guardianSetIndex + 1 ∧
      checkGuardianAddressesAreWellFormed newKeys = .ok () ∧
      guardianAddressesOf (upgradedGuardianSet before newKeys) = newKeys ∧
      checkGuardianSetMembersAreWellFormed crypto (upgradedGuardianSet before newKeys).members = .ok () ∧
      ∃ currentSet, before.guardianSets.lookup before.guardianSetIndex = some currentSet ∧
        applied = { before with
          guardianSetIndex := newIndex
          guardianSets := upgradedGuardianSets before now currentSet newIndex newKeys } := by
  unfold applyGovernance
  unfold upgradedGuardianSets upgradedGuardianSet
  simp only [unit_bind_ok_iff, assertMsg_ok_iff, Bool.or_eq_true, beq_iff_eq]
  simp only [except_bind_ok_iff, alterOrFail_expireCurrent_ok_iff]
  constructor
  · rintro ⟨hChain, hIndex, hAddresses, hSameAddresses, hMembers, expiredSets, ⟨currentSet, hLookup, rfl⟩, hApplied⟩
    refine ⟨hChain, hIndex, hAddresses, hSameAddresses, hMembers, currentSet, hLookup, ?_⟩
    simp only [pure, Except.pure, Except.ok.injEq] at hApplied
    rw [← hApplied]
  · rintro ⟨hChain, hIndex, hAddresses, hSameAddresses, hMembers, currentSet, hLookup, rfl⟩
    exact ⟨hChain, hIndex, hAddresses, hSameAddresses, hMembers, _, ⟨currentSet, hLookup, rfl⟩, rfl⟩

theorem applyGovernance_setMessageFee_ok_iff (crypto : CryptoPrimitives) (before : CoreState) (now : Time)
    (vaaTimestampSeconds chain fee : Int) (applied : CoreState) :
    applyGovernance crypto before now vaaTimestampSeconds (.setMessageFee chain fee) = .ok applied ↔
      chain = before.chainId ∧
      checkTimestampIsAfterLastMessageFeeChange before.messageFeeGovernanceTimestampSeconds vaaTimestampSeconds = true ∧
      applied = { before with messageFee := fee, messageFeeGovernanceTimestampSeconds := some vaaTimestampSeconds } := by
  unfold applyGovernance
  simp only [assertMsg_bind_ok_iff, beq_iff_eq, pure, Except.pure, Except.ok.injEq]
  constructor
  · rintro ⟨h1, h2, h3⟩; exact ⟨h1, h2, h3.symm⟩
  · rintro ⟨h1, h2, h3⟩; exact ⟨h1, h2, h3.symm⟩

theorem applyGovernance_transferFees_ok_iff (crypto : CryptoPrimitives) (before : CoreState) (now : Time)
    (vaaTimestampSeconds chain amount : Int) (recipient : UniversalAddress) (applied : CoreState) :
    applyGovernance crypto before now vaaTimestampSeconds (.transferFees chain amount recipient) = .ok applied ↔
      (chain = before.chainId ∨ chain = 0) ∧ applied = before := by
  unfold applyGovernance
  simp only [assertMsg_bind_ok_iff, Bool.or_eq_true, beq_iff_eq, pure, Except.pure, Except.ok.injEq]
  constructor
  · rintro ⟨h1, h2⟩; exact ⟨h1, h2.symm⟩
  · rintro ⟨h1, h2⟩; exact ⟨h1, h2.symm⟩

theorem applyGovernance_contractUpgrade_ok_iff (crypto : CryptoPrimitives) (before : CoreState) (now : Time)
    (vaaTimestampSeconds chain : Int) (newContract : UniversalAddress) (applied : CoreState) :
    applyGovernance crypto before now vaaTimestampSeconds (.contractUpgrade chain newContract) = .ok applied ↔
      chain = before.chainId ∧ applied = before := by
  unfold applyGovernance
  simp only [assertMsg_bind_ok_iff, beq_iff_eq, pure, Except.pure, Except.ok.injEq]
  constructor
  · rintro ⟨h1, h2⟩; exact ⟨h1, h2.symm⟩
  · rintro ⟨h1, h2⟩; exact ⟨h1, h2.symm⟩

/-- The fields that `applyGovernance` keeps, whatever the action. -/
def KeepsGenesisFields (before after : CoreState) : Prop :=
  after.guardianGovernance = before.guardianGovernance ∧ after.chainId = before.chainId ∧
  after.governanceChainId = before.governanceChainId ∧ after.governanceContract = before.governanceContract ∧
  after.feeInstrument = before.feeInstrument ∧ after.feeRecipient = before.feeRecipient ∧
  after.genesisGuardianSetIndex = before.genesisGuardianSetIndex

theorem applyGovernance_keeps_genesis_fields (crypto : CryptoPrimitives) (before : CoreState) (now : Time)
    (vaaTimestampSeconds : Int) (action : GovernanceAction) (applied : CoreState)
    (h : applyGovernance crypto before now vaaTimestampSeconds action = .ok applied) :
    KeepsGenesisFields before applied := by
  cases action with
  | guardianSetUpgrade chain newIndex newKeys =>
    obtain ⟨_, _, _, _, _, _, _, rfl⟩ := (applyGovernance_guardianSetUpgrade_ok_iff ..).1 h
    exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩
  | setMessageFee chain fee =>
    obtain ⟨_, _, rfl⟩ := (applyGovernance_setMessageFee_ok_iff ..).1 h
    exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩
  | transferFees chain amount recipient =>
    obtain ⟨_, rfl⟩ := (applyGovernance_transferFees_ok_iff ..).1 h
    exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩
  | contractUpgrade chain newContract =>
    obtain ⟨_, rfl⟩ := (applyGovernance_contractUpgrade_ok_iff ..).1 h
    exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

theorem checkGovernanceKeepsGenesisFields_ok_iff (before after : CoreState) :
    checkGovernanceKeepsGenesisFields before after = .ok () ↔ KeepsGenesisFields before after := by
  unfold checkGovernanceKeepsGenesisFields KeepsGenesisFields
  simp only [unit_bind_ok_iff, assertMsg_ok_iff, beq_iff_eq]

/-- The successor `CoreState` of `governanceOutcomeFor`: the applied state with pruned sets. -/
def prunedSuccessor (applied : CoreState) (now : Time) : CoreState :=
  { applied with guardianSets := pruneStoredGuardianSets now applied.guardianSets }

/-- Each step of an accepted `governanceOutcomeFor`. -/
structure GovernanceOutcomeSteps (crypto : CryptoPrimitives) (parsers : WireFormatParsers) (before : CoreState)
    (now : Time) (encodedVaa : EncodedVaa) (outcome : GovernanceOutcome) (vaa : VAA) (currentSet : GuardianSet)
    (action : GovernanceAction) (applied : CoreState) : Prop where
  vaaParsed : parsers.parseVAA encodedVaa = .ok vaa
  signedByCurrentSetIndex : vaa.guardianSetIndex = before.guardianSetIndex
  currentSetFound : before.guardianSets.lookup before.guardianSetIndex = some currentSet
  verifiedAgainstCurrentSet : verifyVAA crypto currentSet vaa now = .ok ()
  emitterChainIsGovernanceChain : vaa.emitterChain = before.governanceChainId
  emitterAddressIsGovernanceContract : vaa.emitterAddress = before.governanceContract
  actionParsed : parsers.parseGovernance vaa.payload = .ok action
  actionApplied : applyGovernance crypto before now vaa.timestamp action = .ok applied
  keepsGenesisFields : checkGovernanceKeepsGenesisFields before (prunedSuccessor applied now) = .ok ()
  onlySetMessageFeeChangesTheFee :
    checkOnlySetMessageFeeChangesTheMessageFee before (prunedSuccessor applied now) action vaa.timestamp = .ok ()
  boundsGuardianSets : checkGovernanceBoundsGuardianSets applied (prunedSuccessor applied now) now = .ok ()
  outcomeIsBuilt : outcome =
    { successor := prunedSuccessor applied now, vaaDigest := vaa.hash, feeWithdrawal := feeWithdrawalFor before vaa action }

theorem governanceOutcomeFor_ok_iff (crypto : CryptoPrimitives) (parsers : WireFormatParsers) (before : CoreState)
    (now : Time) (encodedVaa : EncodedVaa) (outcome : GovernanceOutcome) :
    governanceOutcomeFor crypto parsers before now encodedVaa = .ok outcome ↔
      ∃ vaa currentSet action applied,
        GovernanceOutcomeSteps crypto parsers before now encodedVaa outcome vaa currentSet action applied := by
  unfold governanceOutcomeFor
  simp only [except_bind_ok_iff, exists_unit_iff, assertMsg_ok_iff, beq_iff_eq, currentGuardianSetOf_ok_iff,
    pure, Except.pure, Except.ok.injEq]
  constructor
  · rintro ⟨vaa, hParse, hIndex, currentSet, hCurrent, hVerify, hChain, hAddress, action, hAction, applied, hApplied,
      hGenesis, hFee, hBounds, hOutcome⟩
    exact ⟨vaa, currentSet, action, applied, hParse, hIndex, hCurrent, hVerify, hChain, hAddress, hAction, hApplied,
      hGenesis, hFee, hBounds, hOutcome.symm⟩
  · rintro ⟨vaa, currentSet, action, applied, hSteps⟩
    exact ⟨vaa, hSteps.vaaParsed, hSteps.signedByCurrentSetIndex, currentSet, hSteps.currentSetFound,
      hSteps.verifiedAgainstCurrentSet, hSteps.emitterChainIsGovernanceChain, hSteps.emitterAddressIsGovernanceContract,
      action, hSteps.actionParsed, applied, hSteps.actionApplied, hSteps.keepsGenesisFields,
      hSteps.onlySetMessageFeeChangesTheFee, hSteps.boundsGuardianSets, hSteps.outcomeIsBuilt.symm⟩

end VaaGovernance
