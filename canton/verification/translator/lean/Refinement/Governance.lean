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

end Refinement
