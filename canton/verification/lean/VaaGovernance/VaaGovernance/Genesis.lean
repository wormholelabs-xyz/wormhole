import VaaGovernance.StateLemmas

/-! Transliteration of `Wormhole.Core.Setup.mkInitialCoreState`, and the P5 base case: genesis passes the ensure. -/

namespace VaaGovernance

/-- Daml: Wormhole.Core.Setup.cantonChainId -/
def cantonChainId : Int := 75

/-- Daml: Wormhole.Core.Setup.GenesisGuardian -/
structure GenesisGuardian where
  address : GuardianAddress
  publicKey : GuardianPublicKey
  deriving DecidableEq, Repr

/-- Daml: Wormhole.Core.Setup.GenesisGuardianSet -/
structure GenesisGuardianSet where
  guardianSetIndex : Int
  guardians : List GenesisGuardian
  deriving DecidableEq, Repr

/-- Daml: Wormhole.Core.Setup.guardianSetMemberOfGenesisGuardian -/
def guardianSetMemberOfGenesisGuardian (genesisGuardian : GenesisGuardian) : GuardianSetMember :=
  { address := genesisGuardian.address, publicKey := some genesisGuardian.publicKey }

/-- Daml: Wormhole.Core.Setup.mkInitialCoreState -/
def mkInitialCoreState (guardianGovernance : Party) (governanceChainId : Int) (governanceContract : EmitterAddress)
    (genesisSet : GenesisGuardianSet) (feeInstrument : InstrumentId) (feeRecipient : Party) : CoreState :=
  { guardianGovernance
    chainId := cantonChainId
    governanceChainId
    governanceContract
    guardianSetIndex := genesisSet.guardianSetIndex
    guardianSets := OrderedMap.fromList
      [ (genesisSet.guardianSetIndex,
          { members := genesisSet.guardians.map guardianSetMemberOfGenesisGuardian, expirationTime := none }) ]
    messageFee := 0
    messageFeeGovernanceTimestampSeconds := none
    feeInstrument
    feeRecipient
    genesisGuardianSetIndex := genesisSet.guardianSetIndex }

/-- The documented preconditions of `mkInitialCoreState`. -/
structure GenesisPreconditions (crypto : CryptoPrimitives) (guardianGovernance : Party)
    (governanceContract : EmitterAddress) (genesisSet : GenesisGuardianSet) (feeInstrument : InstrumentId)
    (feeRecipient : Party) : Prop where
  addressesAreWellFormed : checkGuardianAddressesAreWellFormed (genesisSet.guardians.map (·.address)) = .ok ()
  everyKeyIsWellFormed : ∀ genesisGuardian ∈ genesisSet.guardians,
    genesisGuardian.publicKey.checkHexValueIsWellFormed = true
  everyKeyDerivesItsAddress : ∀ genesisGuardian ∈ genesisSet.guardians,
    crypto.guardianAddressFromPublicKey genesisGuardian.publicKey = genesisGuardian.address
  indexFitsUint32 : checkGuardianSetIndexFitsUint32 genesisSet.guardianSetIndex = true
  governanceContractIsWellFormed : governanceContract.checkHexValueIsWellFormed = true
  feeRecipientIsNotGuardianGovernance : feeRecipient ≠ guardianGovernance
  instrumentAdminIsNotGuardianGovernance : feeInstrument.admin ≠ guardianGovernance
  instrumentAdminIsNotFeeRecipient : feeInstrument.admin ≠ feeRecipient

theorem mkInitialCoreState_guardianSets (guardianGovernance : Party) (governanceChainId : Int)
    (governanceContract : EmitterAddress) (genesisSet : GenesisGuardianSet) (feeInstrument : InstrumentId)
    (feeRecipient : Party) :
    (mkInitialCoreState guardianGovernance governanceChainId governanceContract genesisSet feeInstrument
      feeRecipient).guardianSets =
      [ (genesisSet.guardianSetIndex,
          { members := genesisSet.guardians.map guardianSetMemberOfGenesisGuardian, expirationTime := none }) ] := rfl

/-- P5 base case: under its documented preconditions, `mkInitialCoreState` passes the `CoreState` ensure, so the
genesis `create` does not abort and the P5 (b) induction starts. -/
theorem mkInitialCoreState_passes_coreState_ensure (crypto : CryptoPrimitives) (guardianGovernance : Party)
    (governanceChainId : Int) (governanceContract : EmitterAddress) (genesisSet : GenesisGuardianSet)
    (feeInstrument : InstrumentId) (feeRecipient : Party)
    (hPreconditions : GenesisPreconditions crypto guardianGovernance governanceContract genesisSet feeInstrument
      feeRecipient) :
    CoreStateIsLive crypto
      (mkInitialCoreState guardianGovernance governanceChainId governanceContract genesisSet feeInstrument feeRecipient) := by
  have hAddresses : (genesisSet.guardians.map guardianSetMemberOfGenesisGuardian).map (·.address) =
      genesisSet.guardians.map (·.address) := by
    simp [guardianSetMemberOfGenesisGuardian, Function.comp_def]
  have hMembers : GuardianSetMembersAreWellFormed crypto (genesisSet.guardians.map guardianSetMemberOfGenesisGuardian) := by
    refine ⟨by rw [hAddresses]; exact hPreconditions.addressesAreWellFormed, ?_⟩
    intro member hMember publicKey hKey
    obtain ⟨genesisGuardian, hGuardian, rfl⟩ := List.mem_map.1 hMember
    simp only [guardianSetMemberOfGenesisGuardian, Option.some.injEq] at hKey ⊢
    subst hKey
    exact ⟨hPreconditions.everyKeyIsWellFormed _ hGuardian, hPreconditions.everyKeyDerivesItsAddress _ hGuardian⟩
  refine ⟨?_, (coreStateEnsure_iff crypto _).2 ?_⟩
  · simp [OrderedMap.KeysStrictlyAscending, mkInitialCoreState_guardianSets]
  refine
    { feeRecipientIsNotGuardianGovernance := hPreconditions.feeRecipientIsNotGuardianGovernance
      instrumentAdminIsNotGuardianGovernance := hPreconditions.instrumentAdminIsNotGuardianGovernance
      instrumentAdminIsNotFeeRecipient := hPreconditions.instrumentAdminIsNotFeeRecipient
      messageFeeIsNonNegative := by simp [mkInitialCoreState]
      messageFeeTimestampFitsUint32 := by simp [mkInitialCoreState]
      guardianSetsAreConsistent := ?_
      governanceContractIsWellFormed := hPreconditions.governanceContractIsWellFormed
      storedSetCountIsBounded := by simp [mkInitialCoreState_guardianSets, maxStoredGuardianSets]
      genesisIndexFitsUint32 := hPreconditions.indexFitsUint32
      indexIsAtLeastGenesis := by simp [mkInitialCoreState]
      genesisStateHasEveryGuardianKey := ?_ }
  · refine ⟨hPreconditions.indexFitsUint32,
      ⟨{ members := genesisSet.guardians.map guardianSetMemberOfGenesisGuardian, expirationTime := none }, ?_, rfl⟩, ?_⟩
    · rw [mkInitialCoreState_guardianSets]
      simp [OrderedMap.lookup, mkInitialCoreState]
    · intro storedEntry hEntry
      simp only [mkInitialCoreState_guardianSets, List.mem_singleton] at hEntry
      subst hEntry
      exact ⟨hPreconditions.indexFitsUint32, by simp [mkInitialCoreState], Or.inl (by simp [mkInitialCoreState]), hMembers⟩
  · intro _ storedEntry hEntry
    simp only [mkInitialCoreState_guardianSets, List.mem_singleton] at hEntry
    subst hEntry
    have hAllKeyed : (genesisSet.guardians.map guardianSetMemberOfGenesisGuardian).filter
        (fun member => member.publicKey.isSome) = genesisSet.guardians.map guardianSetMemberOfGenesisGuardian :=
      List.filter_eq_self.2 (by simp [guardianSetMemberOfGenesisGuardian])
    simp [attachedPublicKeyCount, numGuardians, hAllKeyed]

end VaaGovernance

#print axioms VaaGovernance.mkInitialCoreState_passes_coreState_ensure
