import Differential.Support

/-!
Differential run of the generated core choices. Mirrors `TranslatorDifferential.ChoiceScenarios`
(`differential/daml`): same genesis, same scenarios from `differential/choice-scenarios.json`, same outcome lines.
Usage: `lake env lean --run Differential/CoreChoices.lean <choice-scenarios.json> <daml-output.json>`.
A Lean rejection passes when the Daml rejection message contains the Lean message.
-/

open Lean
open DamlLF (Party ContractId)
open LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core

abbrev InstrumentId := LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId

def coreStateTemplateId : String := "wormhole-core:Wormhole.Core.State:CoreState"

inductive ChoiceKind where
  | parseAndVerify
  | submitGovernance
  | verifyAndConsume

structure ChoiceScenario where
  kind : ChoiceKind
  encodedVaaHex : String
  replayNamespace : String
  consumerIsGuardianGovernance : Bool
  repeatChoice : Bool

def choiceScenarioOfJson (scenario : Json) : Except String ChoiceScenario := do
  let kind ← match ← scenario.getObjValAs? String "kind" with
    | "ParseAndVerify" => pure ChoiceKind.parseAndVerify
    | "SubmitGovernance" => pure ChoiceKind.submitGovernance
    | "VerifyAndConsume" => pure ChoiceKind.verifyAndConsume
    | other => throw s!"unknown choice kind {other}"
  let encodedVaa ← scenario.getObjVal? "encodedVAA"
  pure {
    kind
    encodedVaaHex := ← encodedVaa.getObjValAs? String "value"
    replayNamespace := ← scenario.getObjValAs? String "namespace"
    consumerIsGuardianGovernance := ← scenario.getObjValAs? Bool "consumerIsGuardianGovernance"
    repeatChoice := ← scenario.getObjValAs? Bool "repeatChoice" }

structure Fixture where
  guardianGovernance : Party
  relayer : Party
  coreStateCid : ContractId State.CoreState
  governanceNodeCid : ContractId Replay.GuardianGovernanceReplayNode
  replayRootCid : ContractId Replay.ReplayNode

def parseHexTextOrFail {α : Type} [DamlLF.DamlType α] (dictionary : Bytes.HexEncodedValue α) (text : String) : DamlLF.M α := do
  match ← parseHexTextAs dictionary text with
  | .Left reason => throw (.userError reason)
  | .Right parsed => pure parsed

def submitAs {α : Type} (actAs : List Party) (update : DamlLF.Update α) (state : DamlLF.LedgerState) :
    DamlLF.M (α × DamlLF.LedgerState) :=
  DamlLF.Ledger.runSubmission actAs DamlLF.Ledger.noForeignInstances update state

def setupFixture : DamlLF.M (Fixture × DamlLF.LedgerState) := do
  let guardianGovernance : Party := ⟨"GuardianGovernance"⟩
  let feeCustody : Party := ⟨"FeeCustody"⟩
  let feeInstrumentAdmin : Party := ⟨"FeeInstrumentAdmin"⟩
  let relayer : Party := ⟨"Relayer"⟩
  let guardianAddress ← parseHexTextOrFail Bytes.«$$fHexEncodedValueGuardianAddress» "befa429d57cd18b7f8a4d91a2da9ab4af05d0fbe"
  let guardianPublicKey ← parseHexTextOrFail Bytes.«$$fHexEncodedValueGuardianPublicKey»
    "04d4a4629979f0c9fa0f0bb54edf33f87c8c5a1f42c0350a30d68f7e967023e34e495a8ebf5101036d0fd66e3b0a8c7c61b65fceeaf487ab3cd1b5b7b50beb7970"
  let genesisSet : Setup.GenesisGuardianSet := ⟨0, [⟨guardianAddress, guardianPublicKey⟩]⟩
  let feeInstrument : InstrumentId := ⟨feeInstrumentAdmin, "UNUSED"⟩
  let coreState ← Setup.mkInitialCoreState guardianGovernance >>= (· Setup.solanaGovernanceChainId)
    >>= (fun withChain => do withChain (← Setup.defaultGovernanceContract)) >>= (· genesisSet)
    >>= (· feeInstrument) >>= (· feeCustody)
  let governanceNode ← Setup.mkInitialCoreGovernanceReplayNode guardianGovernance
  let rootPrefix ← parseHexTextOrFail Bytes.«$$fHexEncodedValueDigestNibblePrefix» ""
  let emptyConsumed ← LF_daml_stdlib_3_7_3_dcdd7130.DA.Set.empty Bytes.DigestNibbleSuffix
  let replayRoot : Replay.ReplayNode := ⟨relayer, guardianGovernance, "forged", rootPrefix, emptyConsumed⟩
  let genesis : DamlLF.LedgerState := { activeContracts := [], nextContractId := 0, ledgerTime := ⟨0⟩ }
  let (coreStateCid, afterCoreState) ← submitAs [guardianGovernance, feeCustody] (State.CoreState.«$create» coreState) genesis
  let (governanceNodeCid, afterNode) ←
    submitAs [guardianGovernance] (Replay.GuardianGovernanceReplayNode.«$create» governanceNode) afterCoreState
  let (replayRootCid, afterRoot) ← submitAs [guardianGovernance, relayer] (Replay.ReplayNode.«$create» replayRoot) afterNode
  pure (⟨guardianGovernance, relayer, coreStateCid, governanceNodeCid, replayRootCid⟩, afterRoot)

/-- The message a Daml rejection must contain: the thrown message, or the error itself for ledger-model failures. -/
def rejectionOf : DamlLF.DamlError → String
  | .thrown _ message => message
  | .userError message => message
  | other => reprStr other

def outcomeLine {α : Type} (describe : α → DamlLF.M String) : DamlLF.M α → DamlLF.M String
  | .ok accepted => describe accepted
  | .error .outOfFuel => throw .outOfFuel
  | .error failure => pure s!"rejected: {rejectionOf failure}"

def parseAndVerifyOutcome (fixture : Fixture) (state : DamlLF.LedgerState) (encodedVaa : Bytes.EncodedVaa) : DamlLF.M String :=
  outcomeLine
    (fun (vaa, _) => do
      pure s!"accepted sequence={← hexTextOfValue Bytes.«$$fHexEncodedValueVaaSequence» vaa.sequence} emitterChain={vaa.emitterChain}")
    (submitAs [fixture.relayer]
      (State.CoreState.«$choice_ParseAndVerifyVAA».exercise fixture.coreStateCid ⟨fixture.relayer, encodedVaa⟩) state)

def submitGovernance (fixture : Fixture) (coreStateCid : ContractId State.CoreState)
    (governanceNodeCid : ContractId Replay.GuardianGovernanceReplayNode) (encodedVaa : Bytes.EncodedVaa)
    (state : DamlLF.LedgerState) : DamlLF.M (State.GovernanceSubmission × DamlLF.LedgerState) :=
  submitAs [fixture.relayer]
    (State.CoreState.«$choice_SubmitGovernanceVAA».exercise coreStateCid ⟨fixture.relayer, encodedVaa, governanceNodeCid⟩) state

def describeGovernance (fixture : Fixture) : State.GovernanceSubmission × DamlLF.LedgerState → DamlLF.M String
  | (submission, state) => do
      let (successor, _) ← submitAs [fixture.guardianGovernance]
        (DamlLF.Ledger.fetchTemplate coreStateTemplateId submission.coreStateCid) state
      pure s!"accepted messageFee={successor.messageFee} guardianSetIndex={successor.guardianSetIndex} guardianSets={successor.guardianSets.entries.length}"

def verifyAndConsume (fixture : Fixture) (replayNodeCid : ContractId Replay.ReplayNode) (scenario : ChoiceScenario)
    (encodedVaa : Bytes.EncodedVaa) (state : DamlLF.LedgerState) :
    DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 VAA.VAA (ContractId Replay.ReplayNode)) × DamlLF.LedgerState) :=
  let consumer := if scenario.consumerIsGuardianGovernance then fixture.guardianGovernance else fixture.relayer
  submitAs [consumer]
    (State.CoreState.«$choice_VerifyAndConsumeVAA».exercise fixture.coreStateCid
      ⟨encodedVaa, consumer, scenario.replayNamespace, replayNodeCid⟩) state

def describeConsume (result : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 VAA.VAA (ContractId Replay.ReplayNode)) × DamlLF.LedgerState) :
    DamlLF.M String := do
  pure s!"accepted hash={← hexTextOfValue Bytes.«$$fHexEncodedValueVaaDigest» result.1._1.hash}"

def runChoiceScenario (scenario : ChoiceScenario) : DamlLF.M String := do
  let (fixture, state) ← setupFixture
  let encodedVaa := Bytes.EncodedVaa.EncodedVaa scenario.encodedVaaHex
  match scenario.kind with
  | .parseAndVerify => parseAndVerifyOutcome fixture state encodedVaa
  | .submitGovernance =>
      let first := submitGovernance fixture fixture.coreStateCid fixture.governanceNodeCid encodedVaa state
      match scenario.repeatChoice, first with
      | true, .ok (submission, afterFirst) =>
          outcomeLine (describeGovernance fixture)
            (submitGovernance fixture submission.coreStateCid submission.recordingNodeCid encodedVaa afterFirst)
      | true, .error failure => do pure s!"first {← outcomeLine (fun _ => pure "") (.error failure : DamlLF.M Unit)}"
      | false, _ => outcomeLine (describeGovernance fixture) first
  | .verifyAndConsume =>
      let first := verifyAndConsume fixture fixture.replayRootCid scenario encodedVaa state
      match scenario.repeatChoice, first with
      | true, .ok (result, afterFirst) =>
          outcomeLine describeConsume (verifyAndConsume fixture result._2 scenario encodedVaa afterFirst)
      | true, .error failure => do pure s!"first {← outcomeLine (fun _ => pure "") (.error failure : DamlLF.M Unit)}"
      | false, _ => outcomeLine describeConsume first

def outcomesAgree (leanOutcome damlOutcome : String) : Bool :=
  if leanOutcome.startsWith "accepted" then leanOutcome == damlOutcome
  else
    let (leanPrefix, leanMessage) :=
      if leanOutcome.startsWith "first rejected: " then ("first rejected: ", leanOutcome.drop "first rejected: ".length)
      else ("rejected: ", leanOutcome.drop "rejected: ".length)
    damlOutcome.startsWith leanPrefix && (damlOutcome.splitOn leanMessage.toString).length > 1

def main (arguments : List String) : IO UInt32 := do
  let [scenariosPath, damlOutputPath] := arguments
    | IO.eprintln "usage: CoreChoices <choice-scenarios.json> <daml-output.json>"; pure 2
  let scenarios ← IO.ofExcept ((← IO.ofExcept (Json.parse (← IO.FS.readFile scenariosPath))).getArr?)
  let damlOutcomes ← IO.ofExcept ((← IO.ofExcept (Json.parse (← IO.FS.readFile damlOutputPath))).getArr?)
  if scenarios.isEmpty then IO.eprintln "no scenarios"; return 1
  if scenarios.size != damlOutcomes.size then
    IO.eprintln s!"{scenarios.size} scenarios but {damlOutcomes.size} Daml outcomes"; return 1
  let mut failures := 0
  let mut accepted := 0
  for (entry, damlOutcomeJson) in scenarios.zip damlOutcomes do
    let name := (entry.getObjValAs? String "name").toOption.getD "?"
    let scenario ← IO.ofExcept (entry.getObjVal? "scenario" >>= choiceScenarioOfJson)
    let damlOutcome ← IO.ofExcept damlOutcomeJson.getStr?
    match runChoiceScenario scenario with
    | .error failure =>
        IO.eprintln s!"FAIL {name}: harness error {reprStr failure}"; failures := failures + 1
    | .ok leanOutcome =>
        if leanOutcome.startsWith "accepted" then accepted := accepted + 1
        if outcomesAgree leanOutcome damlOutcome then IO.println s!"ok: {name}: {leanOutcome.take 120}"
        else
          IO.eprintln s!"FAIL {name}: Lean '{leanOutcome.take 300}' Daml '{damlOutcome.take 300}'"
          failures := failures + 1
  IO.println s!"choice scenarios: {scenarios.size}, accepted {accepted}, rejected {scenarios.size - accepted}, fail {failures}"
  pure (if failures == 0 then 0 else 1)
