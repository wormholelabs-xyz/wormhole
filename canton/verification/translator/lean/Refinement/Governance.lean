import Refinement.GovernanceStdlib

/-! Refinement of the generated `applyGovernance` and `governanceOutcomeFor` against the phase 1 hand model. -/

namespace Refinement
open LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core

abbrev Instrument := LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId

def handInstrumentId (instrument : Instrument) : VaaGovernance.InstrumentId :=
  { admin := instrument.admin.text, instrumentName := instrument.id }

def handEmitterAddress : Bytes.EmitterAddress → VaaGovernance.EmitterAddress
  | .EmitterAddress hexText => ⟨hexText⟩

def handUniversalAddress : Bytes.UniversalAddress → VaaGovernance.UniversalAddress
  | .UniversalAddress hexText => ⟨hexText⟩

def handGuardianSets (guardianSets : DamlLF.GenMap Int GuardianSet.GuardianSet) :
    VaaGovernance.OrderedMap VaaGovernance.GuardianSet :=
  guardianSets.entries.map (fun entry => (entry.1, handGuardianSet entry.2))

def handCoreState (coreState : State.CoreState) : VaaGovernance.CoreState :=
  { guardianGovernance := coreState.guardianGovernance.text
    chainId := coreState.chainId
    governanceChainId := coreState.governanceChainId
    governanceContract := handEmitterAddress coreState.governanceContract
    guardianSetIndex := coreState.guardianSetIndex
    guardianSets := handGuardianSets coreState.guardianSets
    messageFee := coreState.messageFee
    messageFeeGovernanceTimestampSeconds := coreState.messageFeeGovernanceTimestampSeconds
    feeInstrument := handInstrumentId coreState.feeInstrument
    feeRecipient := coreState.feeRecipient.text
    genesisGuardianSetIndex := coreState.genesisGuardianSetIndex }

def handGovernanceAction : Governance.GovernanceAction → VaaGovernance.GovernanceAction
  | .«ContractUpgrade'» action => .contractUpgrade action.chain (handUniversalAddress action.newContract)
  | .«GuardianSetUpgrade'» action => .guardianSetUpgrade action.chain action.newIndex (action.newKeys.map handGuardianAddress)
  | .«SetMessageFee'» action => .setMessageFee action.chain action.fee
  | .«TransferFees'» action => .transferFees action.chain action.amount (handUniversalAddress action.recipient)

/-- Generated accepts exactly when the hand model accepts, with abstracted-equal values. -/
def OutcomeAgrees {α β : Type} (abstraction : α → β) (generated : DamlLF.M (Either String α))
    (hand : Except String β) : Prop :=
  match generated, hand with
  | .ok (.Right value), .ok handValue => abstraction value = handValue
  | .ok (.Right _), .error _ => False
  | _, .ok _ => False
  | _, .error _ => True

def generatedApplyGovernance (coreState : State.CoreState) (now : DamlLF.Timestamp) (vaaTimestampSeconds : Int)
    (action : Governance.GovernanceAction) : DamlLF.M (Either String State.CoreState) :=
  DamlLF.bindM (DamlLF.bindM (DamlLF.bindM (State.applyGovernance coreState) fun atTime => atTime now)
    fun withTimestamp => withTimestamp vaaTimestampSeconds) fun withAction => withAction action

open LF_daml_stdlib_3_7_3_dcdd7130 in
theorem applyGovernance_setMessageFee (crypto : VaaGovernance.CryptoPrimitives) (coreState : State.CoreState)
    (now : DamlLF.Timestamp) (vaaTimestampSeconds : Int) (action : Governance.GovernanceAction.SetMessageFee) :
    OutcomeAgrees handCoreState (generatedApplyGovernance coreState now vaaTimestampSeconds (.«SetMessageFee'» action))
      (VaaGovernance.applyGovernance crypto (handCoreState coreState) now.microseconds vaaTimestampSeconds
        (handGovernanceAction (.«SetMessageFee'» action))) := by
  simp only [generatedApplyGovernance, State.applyGovernance, DamlLF.pureM_eq, DamlLF.bindM_ok]
  simp [State.«$$$$sc_applyGovernance_10», State.«$$$$sc_applyGovernance_11», assertMsgEitherWithMessage_eq,
    DA.Internal.Prelude.«$$c$u003e$u003e$u003d1», State.checkTimestampIsAfterLastMessageFeeChange]
  simp only [VaaGovernance.applyGovernance, handGovernanceAction, VaaGovernance.assertMsg, handCoreState,
    VaaGovernance.checkTimestampIsAfterLastMessageFeeChange]
  obtain ⟨_, chainId, _, _, _, _, _, lastChange, _, _, _⟩ := coreState
  by_cases hchain : action.chain = chainId <;>
    cases lastChange <;>
    simp [hchain, assertEither, OutcomeAgrees, handCoreState, LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.«$$WRight», bind,
      Except.bind, pure, Except.pure]
  all_goals rename_i lastSeconds
  all_goals by_cases hlater : lastSeconds < vaaTimestampSeconds <;> simp [hlater]

open LF_daml_stdlib_3_7_3_dcdd7130 in
theorem applyGovernance_transferFees (crypto : VaaGovernance.CryptoPrimitives) (coreState : State.CoreState)
    (now : DamlLF.Timestamp) (vaaTimestampSeconds : Int) (action : Governance.GovernanceAction.TransferFees) :
    OutcomeAgrees handCoreState (generatedApplyGovernance coreState now vaaTimestampSeconds (.«TransferFees'» action))
      (VaaGovernance.applyGovernance crypto (handCoreState coreState) now.microseconds vaaTimestampSeconds
        (handGovernanceAction (.«TransferFees'» action))) := by
  simp only [generatedApplyGovernance, State.applyGovernance, DamlLF.pureM_eq, DamlLF.bindM_ok]
  simp [State.«$$$$sc_applyGovernance_12», assertMsgEitherWithMessage_eq, DA.Internal.Prelude.«$$c$u003e$u003e$u003d1»]
  simp only [VaaGovernance.applyGovernance, handGovernanceAction, VaaGovernance.assertMsg, handCoreState]
  by_cases hzero : action.chain = 0 <;> cases hcurrent : decide (action.chain = coreState.chainId) <;>
    simp_all [assertEither, OutcomeAgrees, handCoreState, LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.«$$WRight»,
      bind, Except.bind, pure, Except.pure]

open LF_daml_stdlib_3_7_3_dcdd7130 in
theorem applyGovernance_contractUpgrade (crypto : VaaGovernance.CryptoPrimitives) (coreState : State.CoreState)
    (now : DamlLF.Timestamp) (vaaTimestampSeconds : Int) (action : Governance.GovernanceAction.ContractUpgrade) :
    OutcomeAgrees handCoreState (generatedApplyGovernance coreState now vaaTimestampSeconds (.«ContractUpgrade'» action))
      (VaaGovernance.applyGovernance crypto (handCoreState coreState) now.microseconds vaaTimestampSeconds
        (handGovernanceAction (.«ContractUpgrade'» action))) := by
  simp only [generatedApplyGovernance, State.applyGovernance, DamlLF.pureM_eq, DamlLF.bindM_ok]
  simp [State.«$$$$sc_applyGovernance_1», assertMsgEitherWithMessage_eq, DA.Internal.Prelude.«$$c$u003e$u003e$u003d1»]
  simp only [VaaGovernance.applyGovernance, handGovernanceAction, VaaGovernance.assertMsg, handCoreState]
  by_cases hchain : action.chain = coreState.chainId <;>
    simp [hchain, assertEither, OutcomeAgrees, handCoreState, LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.«$$WRight»,
      bind, Except.bind, pure, Except.pure]

open Classical in
theorem lastPairValue_mem {κ α : Type} (target : κ) (pairs : List (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 κ α))
    (value : α) (hvalue : lastPairValue target pairs = some value) : ∃ pair ∈ pairs, pair._2 = value := by
  simp only [lastPairValue, Option.map_eq_some_iff] at hvalue
  obtain ⟨pair, hfind, rfl⟩ := hvalue
  exact ⟨pair, List.mem_reverse.mp (List.mem_of_find?_eq_some hfind), rfl⟩

theorem knownKeyPairs_mem (storedSets : List GuardianSet.GuardianSet)
    (pair : LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 Bytes.GuardianAddress Bytes.GuardianPublicKey)
    (hpair : pair ∈ knownKeyPairs storedSets) :
    ∃ storedSet ∈ storedSets, ∃ member ∈ storedSet.members, member.publicKey = some pair._2 := by
  simp only [knownKeyPairs, List.mem_flatMap] at hpair
  obtain ⟨storedSet, hset, member, hmember, hin⟩ := hpair
  refine ⟨storedSet, hset, member, hmember, ?_⟩
  cases hkey : member.publicKey with
  | none => simp [hkey] at hin
  | some publicKey => simp [hkey] at hin; rw [hin]

theorem guardianSetValues_eq (guardianSets : DamlLF.GenMap Int GuardianSet.GuardianSet) :
    DamlLF.bindM (DamlLF.bindM (LF_daml_stdlib_3_7_3_dcdd7130.DA.Map.values Int)
        (fun withValueType => withValueType GuardianSet.GuardianSet)) (fun valuesOf => valuesOf guardianSets)
      = .ok (guardianSets.entries.map Prod.snd) := rfl

theorem handGuardianSetValues_eq (guardianSets : DamlLF.GenMap Int GuardianSet.GuardianSet) :
    VaaGovernance.OrderedMap.values (handGuardianSets guardianSets)
      = (guardianSets.entries.map Prod.snd).map handGuardianSet := by
  simp [VaaGovernance.OrderedMap.values, handGuardianSets]

/-- Bounds the generated `GuardianSetUpgrade` branch needs: Int64 arithmetic, Daml-LF timestamps and text lengths. -/
structure GuardianSetUpgradeInputsInRange (coreState : State.CoreState) (now : DamlLF.Timestamp)
    (action : Governance.GovernanceAction.GuardianSetUpgrade) : Prop where
  nextIndexFitsInt64 : DamlLF.int64MinValue ≤ coreState.guardianSetIndex + 1 ∧
    coreState.guardianSetIndex + 1 ≤ DamlLF.int64MaxValue
  nowInRange : TimestampInRange now
  expiryInRange : TimestampInRange ⟨VaaGovernance.expiryOfReplacedGuardianSet now.microseconds⟩
  newKeyCount : (action.newKeys.length : Int) ≤ DamlLF.int64MaxValue
  newKeyLengths : ∀ address ∈ action.newKeys, (address.1.length : Int) ≤ DamlLF.int64MaxValue
  storedKeyLengths : ∀ entry ∈ coreState.guardianSets.entries, ∀ member ∈ entry.2.members, ∀ publicKey,
    member.publicKey = some publicKey → (publicKey.1.length : Int) ≤ DamlLF.int64MaxValue

open LF_daml_stdlib_3_7_3_dcdd7130 in
theorem applyGovernance_guardianSetUpgrade (crypto : VaaGovernance.CryptoPrimitives)
    (hcrypto : GeneratedCryptoAgrees crypto) (coreState : State.CoreState) (now : DamlLF.Timestamp)
    (vaaTimestampSeconds : Int) (action : Governance.GovernanceAction.GuardianSetUpgrade)
    (hrange : GuardianSetUpgradeInputsInRange coreState now action) :
    OutcomeAgrees handCoreState
      (generatedApplyGovernance coreState now vaaTimestampSeconds (.«GuardianSetUpgrade'» action))
      (VaaGovernance.applyGovernance crypto (handCoreState coreState) now.microseconds vaaTimestampSeconds
        (handGovernanceAction (.«GuardianSetUpgrade'» action))) := by
  have hnext := addInt64_ok coreState.guardianSetIndex 1 hrange.nextIndexFitsInt64.1 hrange.nextIndexFitsInt64.2
  simp only [generatedApplyGovernance, State.applyGovernance, DamlLF.pureM_eq, DamlLF.bindM_ok]
  simp only [State.«$$$$sc_applyGovernance_2», State.«$$$$sc_applyGovernance_3», assertMsgEitherWithMessage_eq,
    DA.Internal.Prelude.«$$c$u003e$u003e$u003d1», DamlLF.bindM_ok, DamlLF.pureM_eq, DamlLF.Builtin.equal_int, hnext]
  simp only [VaaGovernance.applyGovernance, handGovernanceAction, VaaGovernance.assertMsg, handCoreState]
  by_cases hchainFails : ¬(action.chain = coreState.chainId ∨ action.chain = 0)
  · have hnotCurrent : action.chain ≠ coreState.chainId := fun h => hchainFails (.inl h)
    have hnotZero : action.chain ≠ 0 := fun h => hchainFails (.inr h)
    simp [hnotCurrent, hnotZero, assertEither, OutcomeAgrees, bind, Except.bind]
  have hchain := Classical.not_not.mp hchainFails
  have hhandChain : (action.chain == coreState.chainId || action.chain == 0) = true := by
    rcases hchain with h | h <;> simp [h]
  simp only [hhandChain, ite_true]
  have hzeroOf : decide (action.chain = coreState.chainId) = false → decide (action.chain = 0) = true := by
    intro hcurrent
    rcases hchain with h | h
    · simp [h] at hcurrent
    · simp [h]
  by_cases hindexFails : action.newIndex ≠ coreState.guardianSetIndex + 1
  · cases hcurrent : decide (action.chain = coreState.chainId) <;>
      simp [hzeroOf, hcurrent, assertEither, hindexFails, OutcomeAgrees, bind, Except.bind]
  have hindex := Classical.not_not.mp hindexFails
  have hhandIndex : (action.newIndex == coreState.guardianSetIndex + 1) = true := by simp [hindex]
  cases hcurrent : decide (action.chain = coreState.chainId) <;>
    simp only [hzeroOf, hcurrent, DamlLF.bindM_ok, assertEither, ite_true, decide_eq_true hindex, hhandIndex,
      bind, Except.bind]
  all_goals
    obtain ⟨addressesResult, haddresses, haddressesAgree⟩ :=
      checkGuardianAddressesAreWellFormed_agrees action.newKeys hrange.newKeyLengths hrange.newKeyCount
    rw [haddresses, DamlLF.bindM_ok]
    rcases addressesResult with addressesError | ⟨⟨⟩⟩
    · cases hhandAddresses : VaaGovernance.checkGuardianAddressesAreWellFormed
          (List.map handGuardianAddress action.newKeys) with
      | error => simp [OutcomeAgrees]
      | ok => simp [ResultsAgree, hhandAddresses] at haddressesAgree
    have hhandAddresses := haddressesAgree.mp rfl
    simp only [hhandAddresses, replacedSetExpiry_eq now hrange.nowInRange hrange.expiryInRange, DamlLF.bindM_ok,
      guardianSetValues_eq, handGuardianSetValues_eq]
    obtain ⟨newMembers, hnewMembers, hnewMembersAgree, hnewMembersForm⟩ :=
      guardianSetMembersWithKnownKeys_agrees (coreState.guardianSets.entries.map Prod.snd) action.newKeys
    have hnewAddresses : newMembers.map (·.address) = action.newKeys := by
      rw [hnewMembersForm, List.map_map]; exact List.map_id' _ |>.symm ▸ rfl
    have hhandAddressesOf : (VaaGovernance.guardianAddressesOf
        { members := newMembers.map handGuardianSetMember, expirationTime := none }
          == action.newKeys.map handGuardianAddress) = true := by
      rw [beq_iff_eq, ← hnewAddresses]
      simp [VaaGovernance.guardianAddressesOf, handGuardianSetMember]
    simp only [hnewMembers, DamlLF.bindM_ok, ← hnewMembersAgree, guardianAddressesOf_eq, guardianAddressListEqual_eq,
      State.«$$$$sc_applyGovernance_6», assertMsgEitherWithMessage_eq, hnewAddresses, decide_true, assertEither,
      ite_true, hhandAddressesOf]
    have hmemberKeyLengths : ∀ member ∈ newMembers, ∀ publicKey, member.publicKey = some publicKey →
        (publicKey.1.length : Int) ≤ DamlLF.int64MaxValue := by
      intro member hmember publicKey hkey
      rw [hnewMembersForm] at hmember
      obtain ⟨address, _, rfl⟩ := List.mem_map.mp hmember
      obtain ⟨pair, hpair, rfl⟩ := lastPairValue_mem _ _ _ hkey
      obtain ⟨storedSet, hstoredSet, storedMember, hstoredMember, hstoredKey⟩ := knownKeyPairs_mem _ pair hpair
      obtain ⟨entry, hentry, rfl⟩ := List.mem_map.mp hstoredSet
      exact hrange.storedKeyLengths entry hentry storedMember hstoredMember _ hstoredKey
    have hmemberAddressLengths : ∀ member ∈ newMembers, (member.address.1.length : Int) ≤ DamlLF.int64MaxValue := by
      intro member hmember
      exact hrange.newKeyLengths _ (hnewAddresses ▸ List.mem_map_of_mem hmember)
    have hmemberCount : (newMembers.length : Int) ≤ DamlLF.int64MaxValue := by
      have := congrArg List.length hnewAddresses
      simp only [List.length_map] at this
      rw [this]; exact hrange.newKeyCount
    obtain ⟨membersResult, hmembersCheck, hmembersAgree⟩ :=
      checkGuardianSetMembersAreWellFormed_agrees crypto hcrypto newMembers hmemberAddressLengths
        hmemberKeyLengths hmemberCount
    rw [hmembersCheck, DamlLF.bindM_ok]
    rcases membersResult with membersError | ⟨⟨⟩⟩
    · cases hhandMembers : VaaGovernance.checkGuardianSetMembersAreWellFormed crypto
          (List.map handGuardianSetMember newMembers) with
      | error => simp [OutcomeAgrees]
      | ok => simp [ResultsAgree, hhandMembers] at hmembersAgree
    have hhandMembers := hmembersAgree.mp rfl
    simp only [hhandMembers]
    obtain ⟨insertAt, hinsertAt, hinsert⟩ := insertGuardianSet_eq
    obtain ⟨wrapRight, hwrapRight⟩ :
        ∃ wrapRight, LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.«$$WRight» String = .ok wrapRight := ⟨_, rfl⟩
    have hhandLookup :=
      orderedMapLookup_map handGuardianSet coreState.guardianSetIndex coreState.guardianSets.entries
    cases hcurrentSet : VaaGovernance.OrderedMap.lookup coreState.guardianSetIndex coreState.guardianSets.entries with
    | none =>
      obtain ⟨failure, hfailure⟩ : ∃ failure, State.«$$$$sc_applyGovernance_8» = .error failure := ⟨_, rfl⟩
      simp only [hinsertAt, DamlLF.bindM_ok,
        alterGuardianSets_absent _ _ _ failure hcurrentSet, hfailure]
      simp only [VaaGovernance.OrderedMap.alterOrFail, handGuardianSets, hhandLookup, hcurrentSet, Option.map_none,
        VaaGovernance.expireCurrent, bind, Except.bind, hwrapRight, DamlLF.bindM_ok]
      cases wrapRight State.CoreState <;> simp [OutcomeAgrees, DamlLF.bindM]
    | some currentSet =>
      simp only [hinsertAt, DamlLF.bindM_ok, hinsert,
        alterGuardianSets_present _ _ _ currentSet
          { members := currentSet.members,
            expirationTime := some ⟨VaaGovernance.expiryOfReplacedGuardianSet now.microseconds⟩ } hcurrentSet]
      simp only [VaaGovernance.OrderedMap.alterOrFail, handGuardianSets, hhandLookup, hcurrentSet, Option.map_some,
        VaaGovernance.expireCurrent, bind, Except.bind, pure, Except.pure]
      simp [OutcomeAgrees, LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.«$$WRight», handCoreState,
        handGuardianSets, orderedMapInsert_map, handGuardianSet]
      exact (orderedMapInsert_map handGuardianSet _ _ _).trans
        (congrArg _ (orderedMapInsert_map handGuardianSet _ _ _))

/-- Input bounds for one governance action; only the guardian set upgrade has any. -/
def ApplyGovernanceInputsInRange (coreState : State.CoreState) (now : DamlLF.Timestamp) :
    Governance.GovernanceAction → Prop
  | .«GuardianSetUpgrade'» action => GuardianSetUpgradeInputsInRange coreState now action
  | _ => True

theorem applyGovernance_refines (crypto : VaaGovernance.CryptoPrimitives) (hcrypto : GeneratedCryptoAgrees crypto)
    (coreState : State.CoreState) (now : DamlLF.Timestamp) (vaaTimestampSeconds : Int)
    (action : Governance.GovernanceAction) (hrange : ApplyGovernanceInputsInRange coreState now action) :
    OutcomeAgrees handCoreState (generatedApplyGovernance coreState now vaaTimestampSeconds action)
      (VaaGovernance.applyGovernance crypto (handCoreState coreState) now.microseconds vaaTimestampSeconds
        (handGovernanceAction action)) := by
  cases action with
  | «ContractUpgrade'» action => exact applyGovernance_contractUpgrade crypto coreState now vaaTimestampSeconds action
  | «GuardianSetUpgrade'» action =>
    exact applyGovernance_guardianSetUpgrade crypto hcrypto coreState now vaaTimestampSeconds action hrange
  | «SetMessageFee'» action => exact applyGovernance_setMessageFee crypto coreState now vaaTimestampSeconds action
  | «TransferFees'» action => exact applyGovernance_transferFees crypto coreState now vaaTimestampSeconds action

end Refinement
