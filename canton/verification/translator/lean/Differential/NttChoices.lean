import Generated.Ntt.Part004
import Lean.Data.Json

/-!
Differential run of the generated NTT choices. Replays the steps of
`TranslatorNttDifferential.ChoiceScenarios.runNttChoiceScenarios` (`differential/daml-ntt`) on one Lean ledger,
with the party ids, VAAs and digests that the Daml run exported, and compares each step:
the outcome (a Lean rejection passes when the Daml rejection message contains the Lean message)
and, for an accepted step, the transaction tree in pre-order.
Usage: `lake env lean --run Differential/NttChoices.lean <daml-choice-run.json>`.
-/

open Lean
open DamlLF (Party ContractId Numeric Timestamp)
open LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core
open LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt
open LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056
open LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token
open LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token
open LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token
open LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token
open LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token

abbrev Tuple2 := LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2
abbrev DamlSet := LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set
abbrev FeeAllocation := Tuple2 (ContractId AllocationV1.Allocation) MetadataV1.ExtraArgs

structure StepRecord where
  label : String
  outcome : String
  tree : List String

structure Harness where
  values : List (String × String)
  ledger : DamlLF.LedgerState
  records : Array StepRecord := #[]

abbrev HarnessM := StateT Harness DamlLF.M

def failHarness {α : Type} (message : String) : HarnessM α := throw (.userError message)

def valueOf (name : String) : HarnessM String := do
  match (← get).values.lookup name with
  | some text => pure text
  | none => failHarness s!"no exported value {name}"

def partyOf (name : String) : HarnessM Party := do pure ⟨← valueOf name⟩

def templateNameOf (templateId : String) : String :=
  match templateId.splitOn ":" with
  | [_, moduleName, entityName] => s!"{moduleName}:{entityName}"
  | _ => templateId

def treeLineOf (event : DamlLF.LoggedEvent) : String :=
  match event.kind with
  | .created templateId _ _ => s!"{event.depth}|created {templateNameOf templateId}"
  | .exercised templateId choiceName _ _ _ _ _ => s!"{event.depth}|exercised {templateNameOf templateId} {choiceName}"

/-- The message a Daml rejection must contain: the thrown message, or the error itself for ledger-model failures. -/
def rejectionOf : DamlLF.DamlError → String
  | .thrown _ message => message
  | .userError message => message
  | other => reprStr other

def submitAs {α : Type} (actAs : List Party) (update : DamlLF.Update α) (state : DamlLF.LedgerState) :
    DamlLF.M (α × DamlLF.LedgerState) :=
  DamlLF.Ledger.runSubmission actAs DamlLF.Ledger.noForeignInstances update { state with events := [] }

/-- A setup submission. It must succeed; it is not compared. -/
def setupSubmit {α : Type} (actAs : List Party) (update : DamlLF.Update α) : HarnessM α := do
  let harness ← get
  let (result, ledger) ← StateT.lift (submitAs actAs update harness.ledger)
  set { harness with ledger := { ledger with events := [] } }
  pure result

/-- A compared step: records the outcome and, when accepted, the tree. A rejection leaves the ledger unchanged. -/
def recordStep {α : Type} (label : String) (actAs : List Party) (update : DamlLF.Update α) : HarnessM (Option α) := do
  let harness ← get
  match submitAs actAs update harness.ledger with
  | .ok (result, ledger) =>
      set { harness with
        ledger := { ledger with events := [] },
        records := harness.records.push ⟨label, "accepted", ledger.events.map treeLineOf⟩ }
      pure (some result)
  | .error .outOfFuel => throw .outOfFuel
  | .error failure =>
      set { harness with records := harness.records.push ⟨label, s!"rejected: {rejectionOf failure}", []⟩ }
      pure none

def activeOf (α : Type) [DamlLF.DamlType α] (templateId : String) : HarnessM (List (ContractId α × α)) := do
  pure ((← get).ledger.activeContracts.filterMap fun (raw, stored) =>
    if stored.templateId == templateId then
      (DamlLF.DamlType.fromValue stored.payload : Option α).map (fun payload => (⟨raw⟩, payload))
    else none)

def exactlyOne {α : Type} (what : String) : List α → HarnessM α
  | [entry] => pure entry
  | found => failHarness s!"expected one {what}, got {found.length}"

def managerAddressText : Bytes.NttManagerAddress → String
  | .NttManagerAddress text => text

def prefixText : Bytes.DigestNibblePrefix → String
  | .DigestNibblePrefix text => text

def bytes32FromTail (tailHex : String) : String :=
  String.ofList (List.replicate (64 - tailHex.length) '0') ++ tailHex

def decimalOf (wholeUnits : Int) : Numeric 10 := ⟨wholeUnits * 10 ^ 10⟩

def instrumentsEqual (left right : HoldingV1.InstrumentId) : Bool :=
  left.admin == right.admin && left.id == right.id

----------------------------------------------------------------------
-- Lookups, mirroring the Daml queries
----------------------------------------------------------------------

def managerTemplateId : String := "ntt:Wormhole.Ntt.Manager:NttManager"

def managerAt (address : String) : HarnessM (ContractId Manager.NttManager × Manager.NttManager) := do
  exactlyOne "manager" ((← activeOf Manager.NttManager managerTemplateId).filter
    fun (_, manager) => managerAddressText manager.managerAddress == address)

def managerAddressOfAdmin (admin : Party) : HarnessM String := do
  let (_, manager) ← exactlyOne "manager of the admin"
    ((← activeOf Manager.NttManager managerTemplateId).filter fun (_, manager) => manager.admin == admin)
  pure (managerAddressText manager.managerAddress)

def ledgerOf (address : String) : HarnessM (ContractId Ledger.LockedLedger) := do
  let (ledgerCid, _) ← exactlyOne "ledger"
    ((← activeOf Ledger.LockedLedger "ntt:Wormhole.Ntt.Ledger:LockedLedger").filter
      fun (_, ledger) => managerAddressText ledger.managerAddress == address)
  pure ledgerCid

def emitterOf (emitterId : Int) : HarnessM (ContractId State.Emitter) := do
  let (emitterCid, _) ← exactlyOne "emitter"
    ((← activeOf State.Emitter "wormhole-core:Wormhole.Core.State:Emitter").filter
      fun (_, emitter) => emitter.emitterId == emitterId)
  pure emitterCid

def nodeCovering (replayNamespace digestHex : String) : HarnessM (ContractId Replay.GuardianGovernanceReplayNode) := do
  let (nodeCid, _) ← exactlyOne "covering node"
    ((← activeOf Replay.GuardianGovernanceReplayNode "wormhole-core:Wormhole.Core.Replay:GuardianGovernanceReplayNode").filter
      fun (_, node) => node.namespace == replayNamespace && (prefixText node.prefix).isPrefixOf digestHex)
  pure nodeCid

def onlyContractOf (α : Type) [DamlLF.DamlType α] (templateId : String) : HarnessM (ContractId α) := do
  pure (← exactlyOne templateId (← activeOf α templateId)).1

----------------------------------------------------------------------
-- World
----------------------------------------------------------------------

structure World where
  gg : Party
  nttCustody : Party
  issuer : Party
  feeCustody : Party
  feeInstrumentAdmin : Party
  relayer : Party
  user : Party
  recipient : Party
  cantonChainId : Int
  coreStateCid : ContractId State.CoreState
  issuerFactoryCid : ContractId CoinFactory.CoinFactory
  ggFactoryCid : ContractId CoinFactory.CoinFactory

def issuerInstrument (world : World) : HoldingV1.InstrumentId := ⟨world.issuer, "USDX"⟩

def testPeerManagerAddress : Bytes.NttManagerAddress := .NttManagerAddress (bytes32FromTail "bb")
def testPeerTransceiverAddress : Bytes.EmitterAddress := .EmitterAddress (bytes32FromTail "cc")

def emptyExtraArgs : HarnessM MetadataV1.ExtraArgs := do
  pure { context := { values := ⟨[]⟩ }, «meta» := ← StateT.lift MetadataV1.emptyMetadata }

def preapprovalOf (world : World) (owner : Party) : HarnessM (ContractId CoinTransfer.TransferPreapproval) := do
  let existing ← activeOf CoinTransfer.TransferPreapproval "token-cip0056:Token.CIP0056.CoinTransfer:TransferPreapproval"
  match existing.filter (fun (_, preapproval) =>
      preapproval.owner == owner && instrumentsEqual preapproval.instrumentId (issuerInstrument world)) with
  | (preapprovalCid, _) :: _ => pure preapprovalCid
  | [] => setupSubmit [owner] (CoinTransfer.TransferPreapproval.«$create» ⟨owner, issuerInstrument world⟩)

def preapprovalArgs (preapprovalCid : ContractId CoinTransfer.TransferPreapproval) : HarnessM MetadataV1.ExtraArgs := do
  pure {
    context := { values := ⟨[(CoinTransfer.transferPreapprovalContextKey, .AV_ContractId ⟨preapprovalCid.raw⟩)]⟩ }
    «meta» := ← StateT.lift MetadataV1.emptyMetadata }

def oneDayMicroseconds : Int := 86400 * 1000000

def feeAllocationOf (world : World) (payer : Party) : HarnessM FeeAllocation := do
  let now : Timestamp := (← get).ledger.ledgerTime
  let emptyMeta ← StateT.lift MetadataV1.emptyMetadata
  let allocationCid ← setupSubmit [world.feeInstrumentAdmin, payer] (CoinAllocation.CoinAllocation.«$create» {
    allocation := {
      settlement := {
        executor := payer
        settlementRef := { id := "wormhole-fee", cid := none }
        requestedAt := now
        allocateBefore := now
        settleBefore := ⟨now.microseconds + oneDayMicroseconds⟩
        «meta» := emptyMeta }
      transferLegId := "fee"
      transferLeg := {
        sender := payer
        receiver := world.feeCustody
        amount := decimalOf 1
        instrumentId := ⟨world.feeInstrumentAdmin, "UNUSED"⟩
        «meta» := emptyMeta } } })
  pure ⟨⟨allocationCid.raw⟩, ← emptyExtraArgs⟩

def mintCoin (factoryAdmin : Party) (factoryCid : ContractId CoinFactory.CoinFactory) (instrumentId : HoldingV1.InstrumentId)
    (owner : Party) (amount : Numeric 10) : HarnessM (ContractId HoldingV1.Holding) := do
  let extraArgs ← emptyExtraArgs
  let result ← setupSubmit [factoryAdmin, owner]
    (BurnMintV1.BurnMintFactory.«$choice_BurnMintFactory_BurnMint».exercise ⟨factoryCid.raw⟩ {
      expectedAdmin := factoryAdmin
      instrumentId
      inputHoldingCids := []
      outputs := [{ owner, amount, context := extraArgs.context }]
      extraActors := [owner]
      extraArgs })
  exactlyOne "minted coin" result.outputCids

----------------------------------------------------------------------
-- Steps
----------------------------------------------------------------------

def registerLockUnlock (world : World) (label : String) (admin : Party) : HarnessM Unit := do
  let governanceCid ← onlyContractOf Governance.NttGovernance "ntt:Wormhole.Ntt.Governance:NttGovernance"
  let emitterRegistryCid ← onlyContractOf State.EmitterRegistry "wormhole-core:Wormhole.Core.State:EmitterRegistry"
  let replayRootRegistryCid ← onlyContractOf State.ReplayRootRegistry "wormhole-core:Wormhole.Core.State:ReplayRootRegistry"
  let claimedRootsNodeCid ← nodeCovering (← valueOf "claimedRootsNamespace") (← valueOf s!"{label}.claimedDigest")
  let emitterFeeAllocation ← feeAllocationOf world admin
  let claimFeeAllocation ← feeAllocationOf world admin
  discard <| recordStep label [admin] (Governance.NttGovernance.«$choice_RegisterManager».exercise governanceCid {
    admin
    chainId := world.cantonChainId
    emitterRegistryCid
    replayRootRegistryCid
    claimedRootsNodeCid
    instrumentId := issuerInstrument world
    instrumentNonce := 0
    tokenConfig := .LockUnlock
    tokenDecimals := 8
    factory := .TransferFactoryCid ⟨world.issuerFactoryCid.raw⟩
    coreStateCid := world.coreStateCid
    consistencyLevel := 0
    emitterFeeAllocation
    claimFeeAllocation
    feeAllocation := none })

def registerBurnMintByVaa (world : World) (admin : Party) : HarnessM Unit := do
  let governanceCid ← onlyContractOf Governance.NttGovernance "ntt:Wormhole.Ntt.Governance:NttGovernance"
  let emitterRegistryCid ← onlyContractOf State.EmitterRegistry "wormhole-core:Wormhole.Core.State:EmitterRegistry"
  let replayRootRegistryCid ← onlyContractOf State.ReplayRootRegistry "wormhole-core:Wormhole.Core.State:ReplayRootRegistry"
  let claimedRootsNodeCid ← nodeCovering (← valueOf "claimedRootsNamespace") (← valueOf "register B.claimedDigest")
  let governanceReplayNodeCid ← nodeCovering (← valueOf "nttGovernanceNamespace") (← valueOf "registerVaa.digest")
  let emitterFeeAllocation ← feeAllocationOf world admin
  let claimFeeAllocation ← feeAllocationOf world admin
  discard <| recordStep "register B by VAA" [admin] (Governance.NttGovernance.«$choice_RegisterManagerByVaa».exercise governanceCid {
    admin
    emitterRegistryCid
    replayRootRegistryCid
    claimedRootsNodeCid
    instrumentNonce := 0
    factory := .BurnMintFactoryCid ⟨world.ggFactoryCid.raw⟩
    coreStateCid := world.coreStateCid
    consistencyLevel := 0
    emitterFeeAllocation
    claimFeeAllocation
    feeAllocation := none
    vaaBytes := .EncodedVaa (← valueOf "registerVaa")
    governanceReplayNodeCid
    extraArgs := ← emptyExtraArgs })

def setPeerStep (world : World) (label address : String) (emitterOwnerAddress : Option String) : HarnessM Unit := do
  let (managerCid, manager) ← managerAt address
  let emitterManager ← match emitterOwnerAddress with
    | none => pure manager
    | some other => do pure (← managerAt other).2
  let transceiverEmitterCid ← emitterOf emitterManager.transceiverEmitterId
  discard <| recordStep label [manager.admin] (Manager.NttManager.«$choice_SetPeer».exercise managerCid {
    chainId := 2
    peer := { managerAddress := testPeerManagerAddress, transceiverAddress := testPeerTransceiverAddress, decimals := 8 }
    transceiverEmitterCid
    coreStateCid := world.coreStateCid
    consistencyLevel := 0
    payer := manager.admin
    feeAllocation := none })

def transferStep (world : World) (label : String) (sender : Party) (address : String) (emitterOwnerAddress : Option String)
    (holdingCid : ContractId HoldingV1.Holding) : HarnessM Unit := do
  let (managerCid, manager) ← managerAt address
  let emitterManager ← match emitterOwnerAddress with
    | none => pure manager
    | some other => do pure (← managerAt other).2
  let transceiverEmitterCid ← emitterOf emitterManager.transceiverEmitterId
  let ledgerCid ← match manager.tokenConfig with
    | .LockUnlock => some <$> ledgerOf address
    | .BurnMint => pure none
  let custodianPreapprovalCid ← preapprovalOf world manager.reserveCustodian
  discard <| recordStep label [sender] (Manager.NttManager.«$choice_Transfer».exercise managerCid {
    user := sender
    transceiverEmitterCid
    coreStateCid := world.coreStateCid
    ledgerCid
    recipientChain := 2
    recipientAddress := .UniversalAddress (bytes32FromTail "ee")
    rawAmount := decimalOf 100000000
    nonce := 0
    consistencyLevel := 0
    inputHoldingCids := [holdingCid]
    feeAllocation := none
    extraArgs := ← preapprovalArgs custodianPreapprovalCid
    expectedManagerAddress := .NttManagerAddress address
    expectedRecipientManagerAddress := testPeerManagerAddress })

def releaseStep (world : World) (label address ledgerAddress vaaName : String) : HarnessM Unit := do
  let (managerCid, manager) ← managerAt address
  let ledgerCid ← ledgerOf ledgerAddress
  let replayNodeCid ← nodeCovering manager.namespace (← valueOf s!"{vaaName}.digest")
  let recipientPreapprovalCid ← preapprovalOf world world.recipient
  discard <| recordStep label [world.relayer] (Manager.NttManager.«$choice_Release».exercise managerCid {
    executor := world.relayer
    coreStateCid := world.coreStateCid
    replayNodeCid
    vaaBytes := .EncodedVaa (← valueOf vaaName)
    recipient := world.recipient
    ledgerCid
    extraArgs := ← preapprovalArgs recipientPreapprovalCid })

def mintStep (world : World) (label address : String) (depositPreapprovalCid : ContractId Deposit.DepositPreapproval)
    (vaaName : String) : HarnessM Unit := do
  let (managerCid, manager) ← managerAt address
  let replayNodeCid ← nodeCovering manager.namespace (← valueOf s!"{vaaName}.digest")
  discard <| recordStep label [world.relayer] (Manager.NttManager.«$choice_Mint».exercise managerCid {
    executor := world.relayer
    coreStateCid := world.coreStateCid
    replayNodeCid
    vaaBytes := .EncodedVaa (← valueOf vaaName)
    recipient := world.recipient
    depositPreapprovalCid
    extraArgs := ← emptyExtraArgs })

def setFactoryByVaaStep (world : World) (label : String) (executor : Party) (address : String)
    (newFactory : Manager.NttFactory) (vaaName : String) : HarnessM Unit := do
  let (managerCid, manager) ← managerAt address
  let replayNodeCid ← nodeCovering manager.namespace (← valueOf s!"{vaaName}.digest")
  discard <| recordStep label [executor] (Manager.NttManager.«$choice_SetFactoryByVaa».exercise managerCid {
    executor
    newFactory
    coreStateCid := world.coreStateCid
    replayNodeCid
    vaaBytes := .EncodedVaa (← valueOf vaaName)
    extraArgs := ← emptyExtraArgs })

def setupWorld : HarnessM World := do
  let gg ← partyOf "gg"
  let nttCustody ← partyOf "nttCustody"
  let issuer ← partyOf "issuer"
  let feeCustody ← partyOf "feeCustody"
  let feeInstrumentAdmin ← partyOf "feeInstrumentAdmin"
  let onboardingFeeAdmin ← partyOf "onboardingFeeAdmin"
  let cantonChainId := (← valueOf "cantonChainId").toInt!
  let guardianSet : GuardianSet.GuardianSet := {
    members := [{ address := .GuardianAddress (← valueOf "guardianAddress"),
                  publicKey := some (.GuardianPublicKey (← valueOf "guardianPublicKey")) }]
    expirationTime := none }
  let coreStateCid ← setupSubmit [gg, feeCustody] (State.CoreState.«$create» {
    guardianGovernance := gg
    chainId := cantonChainId
    governanceChainId := 1
    governanceContract := .EmitterAddress (← valueOf "defaultGovernanceContract")
    guardianSetIndex := 0
    guardianSets := ⟨[(0, guardianSet)]⟩
    messageFee := 0
    messageFeeGovernanceTimestampSeconds := none
    feeInstrument := ⟨feeInstrumentAdmin, "UNUSED"⟩
    feeRecipient := feeCustody
    genesisGuardianSetIndex := 0 })
  discard <| setupSubmit [gg] (State.EmitterRegistry.«$create» ⟨gg, onboardingFeeAdmin, 1, 0⟩)
  discard <| setupSubmit [gg] (State.ReplayRootRegistry.«$create» ⟨gg, onboardingFeeAdmin, 1⟩)
  let claimedRoots := [← valueOf "claimedRoot.core", ← valueOf "claimedRoot.ntt"].mergeSort (· ≤ ·)
  let claimedRootsSet : DamlSet Bytes.DigestNibbleSuffix := ⟨⟨claimedRoots.map fun digest => (.DigestNibbleSuffix digest, ())⟩⟩
  discard <| setupSubmit [gg] (Replay.GuardianGovernanceReplayNode.«$create»
    ⟨gg, ← valueOf "claimedRootsNamespace", .DigestNibblePrefix "", claimedRootsSet⟩)
  let emptySet : DamlSet Bytes.DigestNibbleSuffix := ⟨⟨[]⟩⟩
  discard <| setupSubmit [gg] (Replay.GuardianGovernanceReplayNode.«$create»
    ⟨gg, ← valueOf "coreGovernanceNamespace", .DigestNibblePrefix "", emptySet⟩)
  discard <| setupSubmit [gg] (Replay.GuardianGovernanceReplayNode.«$create»
    ⟨gg, ← valueOf "nttGovernanceNamespace", .DigestNibblePrefix "", emptySet⟩)
  discard <| setupSubmit [gg, nttCustody] (Governance.NttGovernance.«$create»
    ⟨gg, nttCustody, 0, .NttGovernanceRootIdentity (← valueOf "rootIdentity")⟩)
  let issuerFactoryCid ← setupSubmit [issuer] (CoinFactory.CoinFactory.«$create» ⟨issuer⟩)
  let ggFactoryCid ← setupSubmit [gg] (CoinFactory.CoinFactory.«$create» ⟨gg⟩)
  pure {
    gg, nttCustody, issuer, feeCustody, feeInstrumentAdmin
    relayer := ← partyOf "relayer"
    user := ← partyOf "user"
    recipient := ← partyOf "recipient"
    cantonChainId, coreStateCid, issuerFactoryCid, ggFactoryCid }

/-- Daml `show` of a `Decimal`: at least one fractional digit, no trailing zeros. -/
def decimalText (amount : Numeric 10) : String :=
  let sign := if amount.mantissa < 0 then "-" else ""
  let magnitude := amount.mantissa.natAbs
  let fraction := toString (magnitude % 10 ^ 10)
  let padded := String.ofList (List.replicate (10 - fraction.length) '0') ++ fraction
  let trimmed := String.ofList ((padded.toList.reverse.dropWhile (· == '0')).reverse)
  s!"{sign}{magnitude / 10 ^ 10}.{if trimmed.isEmpty then "0" else trimmed}"

def boolText (flag : Bool) : String := if flag then "True" else "False"

/-- Mirrors `finalStateOf`: one sorted line per active coin, ledger and manager. -/
def recordFinalState (partyLabels : List (Party × String)) : HarnessM Unit := do
  let labelOf (party : Party) : String := (partyLabels.lookup party).getD party.text
  let coins ← activeOf Coin.Coin "token-cip0056:Token.CIP0056.Coin:Coin"
  let ledgers ← activeOf Ledger.LockedLedger "ntt:Wormhole.Ntt.Ledger:LockedLedger"
  let managers ← activeOf Manager.NttManager managerTemplateId
  let coinLines := coins.map fun (_, coin) =>
    s!"Coin {labelOf coin.owner} {labelOf coin.instrumentId.admin} {decimalText coin.amount}"
  let ledgerLines := ledgers.map fun (_, ledger) =>
    s!"LockedLedger {labelOf ledger.admin} balance={decimalText ledger.balance} holdings={ledger.custodyHoldingCids.length}"
  let managerLines := managers.map fun (_, manager) =>
    s!"NttManager {labelOf manager.admin} epoch={manager.configEpoch} peers={manager.peers.entries.length} paused={boolText manager.paused}"
  modify fun harness => { harness with
    records := harness.records.push ⟨"final state", "accepted", (coinLines ++ ledgerLines ++ managerLines).mergeSort (· ≤ ·)⟩ }

/-- The steps of `runNttChoiceScenarios`, in its order. -/
def runSteps : HarnessM Unit := do
  let world ← setupWorld
  let adminA ← partyOf "adminA"
  let adminA2 ← partyOf "adminA2"
  let adminB ← partyOf "adminB"
  registerLockUnlock world "register A" adminA
  registerLockUnlock world "register A2" adminA2
  registerBurnMintByVaa world adminB
  let addressA ← managerAddressOfAdmin adminA
  let addressA2 ← managerAddressOfAdmin adminA2
  let addressB ← managerAddressOfAdmin adminB

  setPeerStep world "reject SetPeer foreign emitter (Manager.daml:627)" addressA (some addressA2)
  setPeerStep world "SetPeer A" addressA none
  setPeerStep world "SetPeer A2" addressA2 none
  setPeerStep world "SetPeer B" addressB none

  let userCoin ← mintCoin world.issuer world.issuerFactoryCid (issuerInstrument world) world.user (decimalOf 1)
  transferStep world "reject Transfer foreign emitter (Manager.daml:1005)" world.user addressA (some addressA2) userCoin
  transferStep world "Transfer lock A" world.user addressA none userCoin
  let ggCoin ← mintCoin world.issuer world.issuerFactoryCid (issuerInstrument world) world.gg (decimalOf 1)
  transferStep world "reject Transfer by gg (Cip56.daml:109)" world.gg addressA none ggCoin
  let userCoin2 ← mintCoin world.issuer world.issuerFactoryCid (issuerInstrument world) world.user (decimalOf 1)
  transferStep world "Transfer lock A2" world.user addressA2 none userCoin2

  releaseStep world "reject Release wrong emitter (Manager.daml:540)" addressA addressA "wrongEmitterVaa"
  releaseStep world "reject Release foreign ledger (Manager.daml:419)" addressA addressA2 "foreignLedgerVaa"
  releaseStep world "Release A" addressA addressA "releaseVaa"

  let (managerCidA, _) ← managerAt addressA
  let ledgerCidA ← ledgerOf addressA
  let custodianPreapprovalA ← preapprovalOf world adminA
  discard <| recordStep "ConsolidateCustody A" [world.relayer] (Manager.NttManager.«$choice_ConsolidateCustody».exercise managerCidA {
    caller := world.relayer, ledgerCid := ledgerCidA, extraArgs := ← preapprovalArgs custodianPreapprovalA })

  let topUpCoin ← mintCoin world.issuer world.issuerFactoryCid (issuerInstrument world) world.user (decimalOf 1)
  let ledgerCidTopUp ← ledgerOf addressA
  discard <| recordStep "TopUpCustody A" [world.user] (Manager.NttManager.«$choice_TopUpCustody».exercise managerCidA {
    donor := world.user, ledgerCid := ledgerCidTopUp, amount := decimalOf 1, donorHoldingCids := [topUpCoin]
    extraArgs := ← preapprovalArgs custodianPreapprovalA })
  let donationCoin ← mintCoin world.issuer world.issuerFactoryCid (issuerInstrument world) world.user (decimalOf 1)
  let ledgerCidDonation ← ledgerOf addressA
  discard <| recordStep "ReplaceCustodyByDonation A" [world.user]
    (Manager.NttManager.«$choice_ReplaceCustodyByDonation».exercise managerCidA {
      donor := world.user, ledgerCid := ledgerCidDonation, amount := decimalOf 1, donorHoldingCids := [donationCoin]
      extraArgs := ← preapprovalArgs custodianPreapprovalA })
  let ledgerCidReplace ← ledgerOf addressA
  let ledgers ← activeOf Ledger.LockedLedger "ntt:Wormhole.Ntt.Ledger:LockedLedger"
  let (_, ledgerReplace) ← exactlyOne "ledger A" (ledgers.filter fun (cid, _) => cid.raw == ledgerCidReplace.raw)
  discard <| recordStep "ReplaceCustodyHoldings A" [adminA]
    (Manager.NttManager.«$choice_ReplaceCustodyHoldings».exercise managerCidA {
      ledgerCid := ledgerCidReplace, replacementHoldingCids := ledgerReplace.custodyHoldingCids })
  let adoptedCoin ← mintCoin world.issuer world.issuerFactoryCid (issuerInstrument world) adminA (decimalOf 1)
  let ledgerCidAdopt ← ledgerOf addressA
  discard <| recordStep "AdoptCustodyHoldings A" [adminA]
    (Manager.NttManager.«$choice_AdoptCustodyHoldings».exercise managerCidA {
      ledgerCid := ledgerCidAdopt, adoptedHoldingCids := [adoptedCoin] })

  let burnMintInstrument : HoldingV1.InstrumentId := ⟨world.gg, ← valueOf "burnMintInstrumentId"⟩
  let recipientDeposit ← setupSubmit [world.recipient] (Deposit.DepositPreapproval.«$create» ⟨world.recipient, burnMintInstrument⟩)
  let userDeposit ← setupSubmit [world.user] (Deposit.DepositPreapproval.«$create» ⟨world.user, burnMintInstrument⟩)
  mintStep world "reject Mint foreign deposit pre-approval (Manager.daml:1274)" addressB userDeposit "foreignDepositVaa"
  mintStep world "Mint B" addressB recipientDeposit "mintVaa"

  let recipientCoins ← activeOf Coin.Coin "token-cip0056:Token.CIP0056.Coin:Coin"
  let (recipientCoin, _) ← exactlyOne "recipient coin" (recipientCoins.filter fun (_, coin) =>
    coin.owner == world.recipient && instrumentsEqual coin.instrumentId burnMintInstrument)
  transferStep world "Transfer burn B" world.recipient addressB none ⟨recipientCoin.raw⟩

  setFactoryByVaaStep world "reject SetFactoryByVaa non-canonical factory (Manager.daml:935)" world.issuer addressB
    (.BurnMintFactoryCid ⟨world.issuerFactoryCid.raw⟩) "rotateVaa"
  let ggFactory2 ← setupSubmit [world.gg] (CoinFactory.CoinFactory.«$create» ⟨world.gg⟩)
  setFactoryByVaaStep world "SetFactoryByVaa B" world.relayer addressB (.BurnMintFactoryCid ⟨ggFactory2.raw⟩) "rotateVaa"

  let (managerCidA2, _) ← managerAt addressA2
  let issuerFactory2 ← setupSubmit [world.issuer] (CoinFactory.CoinFactory.«$create» ⟨world.issuer⟩)
  discard <| recordStep "SetFactory A2" [adminA2] (Manager.NttManager.«$choice_SetFactory».exercise managerCidA2 {
    newFactory := .TransferFactoryCid ⟨issuerFactory2.raw⟩ })
  let (managerCidA2Paused, _) ← managerAt addressA2
  discard <| recordStep "SetPaused A2" [adminA2] (Manager.NttManager.«$choice_SetPaused».exercise managerCidA2Paused {
    newPaused := true })

  let (managerCidB, _) ← managerAt addressB
  discard <| recordStep "ProposeAdminTransfer B to gg" [adminB] (Manager.NttManager.«$choice_ProposeAdminTransfer».exercise managerCidB {
    newAdmin := world.gg })
  let (managerCidB2, managerB2) ← managerAt addressB
  let acceptNode ← nodeCovering managerB2.namespace (← valueOf "acceptVaa.digest")
  let custodyPreapproval ← preapprovalOf world world.nttCustody
  discard <| recordStep "AcceptAdminTransferByVaa B" [world.relayer] (Manager.NttManager.«$choice_AcceptAdminTransferByVaa».exercise managerCidB2 {
    executor := world.relayer
    coreStateCid := world.coreStateCid
    replayNodeCid := acceptNode
    vaaBytes := .EncodedVaa (← valueOf "acceptVaa")
    ledgerCid := none
    extraArgs := ← preapprovalArgs custodyPreapproval })
  let labels := ["gg", "nttCustody", "issuer", "feeCustody", "feeInstrumentAdmin", "relayer", "user", "recipient",
    "adminA", "adminA2", "adminB"]
  recordFinalState (← labels.mapM fun label => do pure (← partyOf label, label))

def outcomesAgree (leanOutcome damlOutcome : String) : Bool :=
  if leanOutcome == "accepted" then damlOutcome == "accepted"
  else
    let leanMessage := (leanOutcome.drop "rejected: ".length).toString
    damlOutcome.startsWith "rejected: " && (damlOutcome.splitOn leanMessage).length > 1

def stringPairOf (entry : Json) : Except String (String × String) := do
  pure (← entry.getObjValAs? String "name", ← entry.getObjValAs? String "value")

def damlStepOf (entry : Json) : Except String StepRecord := do
  pure ⟨← entry.getObjValAs? String "label", ← entry.getObjValAs? String "outcome",
    (← entry.getObjValAs? (Array String) "tree").toList⟩

def main (arguments : List String) : IO UInt32 := do
  let [runPath] := arguments
    | IO.eprintln "usage: NttChoices <daml-choice-run.json>"; pure 2
  let run ← IO.ofExcept (Json.parse (← IO.FS.readFile runPath))
  let values ← IO.ofExcept ((← IO.ofExcept (run.getObjValAs? (Array Json) "values")).toList.mapM stringPairOf)
  let damlSteps ← IO.ofExcept ((← IO.ofExcept (run.getObjValAs? (Array Json) "steps")).toList.mapM damlStepOf)
  let genesis : DamlLF.LedgerState := { activeContracts := [], nextContractId := 0, ledgerTime := ⟨0⟩ }
  let leanSteps ← match (runSteps.run { values, ledger := genesis }) with
    | .ok ((), harness) => pure harness.records.toList
    | .error failure => IO.eprintln s!"FAIL harness error {reprStr failure}"; return 1
  if damlSteps.isEmpty then IO.eprintln "no steps"; return 1
  if damlSteps.length != leanSteps.length then
    IO.eprintln s!"{damlSteps.length} Daml steps but {leanSteps.length} Lean steps"; return 1
  let mut failures := 0
  let mut accepted := 0
  let mut events := 0
  for (damlStep, leanStep) in damlSteps.zip leanSteps do
    if damlStep.label != leanStep.label then
      IO.eprintln s!"FAIL step order: Daml '{damlStep.label}' Lean '{leanStep.label}'"; failures := failures + 1
    else if !outcomesAgree leanStep.outcome damlStep.outcome then
      IO.eprintln s!"FAIL {leanStep.label}: Lean '{leanStep.outcome.take 300}' Daml '{damlStep.outcome.take 300}'"
      failures := failures + 1
    else if leanStep.tree != damlStep.tree then
      IO.eprintln s!"FAIL {leanStep.label}: trees differ\n  Lean {leanStep.tree}\n  Daml {damlStep.tree}"
      failures := failures + 1
    else
      if leanStep.outcome == "accepted" then accepted := accepted + 1
      events := events + leanStep.tree.length
      IO.println s!"ok: {leanStep.label}: {leanStep.outcome.take 100} ({leanStep.tree.length} lines)"
  IO.println s!"NTT choice steps: {leanSteps.length}, accepted {accepted}, rejected {leanSteps.length - accepted}, tree lines {events}, fail {failures}"
  pure (if failures == 0 then 0 else 1)
