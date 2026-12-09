import VaaGovernance.SignedBodyTheorems
import VaaGovernance.AttachTheorems
import VaaGovernance.Genesis

/-! P5 (b) over whole histories: every `CoreState` the modelled transitions create from genesis passes the ensure. -/

namespace VaaGovernance

/-- The `CoreState`s that genesis, accepted governance VAAs (Daml parsers) and accepted attaches create. -/
inductive CoreStateIsReachable (crypto : CryptoPrimitives) (keccak : WireFormat.Keccak256) : CoreState → Prop
  | genesis (guardianGovernance : Party) (governanceChainId : Int) (governanceContract : EmitterAddress)
      (genesisSet : GenesisGuardianSet) (feeInstrument : InstrumentId) (feeRecipient : Party)
      (hPreconditions : GenesisPreconditions crypto guardianGovernance governanceContract genesisSet feeInstrument
        feeRecipient) :
      CoreStateIsReachable crypto keccak
        (mkInitialCoreState guardianGovernance governanceChainId governanceContract genesisSet feeInstrument feeRecipient)
  | governance (before : CoreState) (now : Time) (encodedVaa : EncodedVaa) (outcome : GovernanceOutcome)
      (hBefore : CoreStateIsReachable crypto keccak before)
      (hAccepted : governanceOutcomeFor crypto (damlWireFormatParsers keccak) before now encodedVaa = .ok outcome) :
      CoreStateIsReachable crypto keccak outcome.successor
  | attach (before after : CoreState) (now : Time) (targetGuardianSetIndex : Int) (publicKeys : List GuardianPublicKey)
      (hBefore : CoreStateIsReachable crypto keccak before)
      (hAccepted :
        coreStateWithAttachedGuardianPublicKeys crypto before now targetGuardianSetIndex publicKeys = .ok after) :
      CoreStateIsReachable crypto keccak after

/-- P5 (b), liveness over histories: no `create` of a reachable `CoreState` aborts at the ensure. -/
theorem reachable_coreState_passes_coreState_ensure (crypto : CryptoPrimitives) (keccak : WireFormat.Keccak256)
    (coreState : CoreState) (hReachable : CoreStateIsReachable crypto keccak coreState) :
    CoreStateIsLive crypto coreState := by
  induction hReachable with
  | genesis guardianGovernance governanceChainId governanceContract genesisSet feeInstrument feeRecipient
      hPreconditions =>
    exact mkInitialCoreState_passes_coreState_ensure crypto guardianGovernance governanceChainId governanceContract
      genesisSet feeInstrument feeRecipient hPreconditions
  | governance before now encodedVaa outcome _ hAccepted hBeforeLive =>
    exact acceptedGovernanceVaa_never_aborts_at_successor_create crypto keccak before now encodedVaa outcome
      hBeforeLive hAccepted
  | attach before after now targetGuardianSetIndex publicKeys _ hAccepted hBeforeLive =>
    exact attach_preserves_coreState_ensure crypto before after now targetGuardianSetIndex publicKeys hBeforeLive
      hAccepted

end VaaGovernance

#print axioms VaaGovernance.reachable_coreState_passes_coreState_ensure
