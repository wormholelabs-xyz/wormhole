/-
What each core and NTT choice body can do. `Emits W P parentCid parent choice child`
holds when the Daml body of `choice` on `parent` can produce `child` as a direct
sub-action. A body may emit each permitted child any number of times and may omit
any of them, so this over-approximates the Daml code: dropped asserts and dropped
sub-actions only add behaviours, which is sound for safety properties.

Fetches are omitted: a fetch moves no value and passes no authority.

`Pins` switches individual Daml checks off for the mutation counterexamples.
-/
import DamlLedger.Model

namespace DamlLedger.Ntt

open DamlLedger

abbrev Tx := DamlLedger.Node Contract Choice

/-- The ledger and the parties under analysis. -/
structure World where
  /-- Every contract ever created, by contract id. Contract ids are never reused. -/
  store : Cid → Option Contract
  guardianGovernance : Party
  nttCustody : Party
  /-- The guardians signed `AcceptAdminToGovernance` for (managerAddress, configEpoch). -/
  acceptAdminSigned : Nat → Nat → Prop
  /-- Manager.daml:245 `nttManagerAddressFor gg registeringAdmin managerId` (keccak). -/
  managerAddressFor : Party → Party → Nat → Nat
  /-- Manager.daml:377 `nttDeploymentNamespaceFor tokenConfig instrument registeringAdmin
  managerId` (keccak). -/
  deploymentNamespaceFor : TokenConfig → Party → Nat → Party → Nat → Nat

/-- Daml checks that the mutation counterexamples switch off one at a time. -/
structure Pins where
  /-- Governance.daml:193,285 `requireCanonicalFactory` at registration. -/
  canonicalFactoryOnRegistration : Bool := true
  /-- Manager.daml:698 `requireCanonicalFactory` in SetFactory. -/
  canonicalFactoryOnSetFactory : Bool := true
  /-- Manager.daml:935 `requireCanonicalFactory` in SetFactoryByVaa. -/
  canonicalFactoryOnRotation : Bool := true
  /-- Manager.daml:627,1005 "transceiver emitter is not this deployment's". -/
  transceiverEmitterIsOwn : Bool := true
  /-- Manager.daml:416 `resolveLedger`. Also covers SetAdmin on the cid that
  SetCustodyHoldings returns (Manager.daml:769): Ledger.daml:105 `create this`
  keeps gg and managerAddress. -/
  ledgerIsOwn : Bool := true
  /-- Manager.daml:1272-1274 pre-approval recipient and instrument. -/
  depositInstrumentIsOwn : Bool := true
  /-- Cip56.daml:109 "transfer sender must not be guardianGovernance". -/
  transferSenderIsNotGuardianGovernance : Bool := true
  /-- Fees.daml:121-124 fee allocation controllers. -/
  feeAllocationControllersArePayerAndRecipient : Bool := true
  /-- Manager.daml:212,534 the manager's own namespace. -/
  replayNamespaceIsOwn : Bool := true

def Pins.all : Pins := {}

/-- Ledger.daml:122 SetAdmin replaces the admin; every other choice keeps it. -/
def LedgerChoice.successorAdmin (admin : Party) : LedgerChoice → Party
  | .setAdmin newAdmin => newAdmin
  | _ => admin

def GovernanceChoice.registeringAdmin : GovernanceChoice → Party
  | .registerManager admin _ _ _ => admin
  | .registerManagerByVaa admin _ _ => admin

/-- Governance.daml:121,219 `initialAdmin`. -/
def GovernanceChoice.initialAdmin (guardianGovernance : Party) : GovernanceChoice → Party
  | .registerManager admin _ _ _ => admin
  | .registerManagerByVaa admin initialAdminIsGuardianGovernance _ =>
    if initialAdminIsGuardianGovernance then guardianGovernance else admin

def GovernanceChoice.tokenConfig : GovernanceChoice → TokenConfig
  | .registerManager _ tokenConfig _ _ => tokenConfig
  | .registerManagerByVaa .. => .burnMint

/-- Governance.daml:280 the by-VAA instrument admin is guardianGovernance. -/
def GovernanceChoice.instrumentAdmin (guardianGovernance : Party) : GovernanceChoice → Party
  | .registerManager _ _ instrumentAdmin _ => instrumentAdmin
  | .registerManagerByVaa .. => guardianGovernance

def GovernanceChoice.factory : GovernanceChoice → Cid
  | .registerManager _ _ _ factory => factory
  | .registerManagerByVaa _ _ factory => factory

/-- Manager choices that relay a governance VAA through the manager's trie. -/
def ManagerChoice.ConsumesVaa : ManagerChoice → Prop
  | .setPausedByVaa _ | .acceptAdminTransferByVaa _ | .proposeAdminTransferByVaa _ _
  | .setPeerByVaa _ | .setFactoryByVaa _ _ | .release _ _ | .mint _ _ => True
  | _ => False

/-- Manager choices whose successor keeps admin, reserve custodian and factory. -/
def ManagerChoice.KeepsAdminAndFactory : ManagerChoice → Prop
  | .setPeer _ | .setPaused | .setPausedByVaa _ | .proposeAdminTransfer _
  | .retractAdminTransfer | .proposeAdminTransferByVaa _ _ => True
  | _ => False

/-- Choices that move the reserve with `sender = reserveCustodian`. -/
def ManagerChoice.SpendsReserve : ManagerChoice → Prop
  | .transferAdmin _ | .transfer _ | .release _ _ | .consolidateCustody _ | .topUpCustody _ => True
  | _ => False

/-- The choice's controller whose holdings move into custody. -/
def ManagerChoice.depositor : ManagerChoice → Option Party
  | .transfer user => some user
  | .topUpCustody donor => some donor
  | .replaceCustodyByDonation donor => some donor
  | _ => none

/-- Choices that exercise a `LockedLedger` choice. -/
def ManagerChoice.WritesLedger : ManagerChoice → Prop
  | .transferAdmin _ | .transfer _ | .release _ _ | .consolidateCustody _ | .topUpCustody _
  | .replaceCustodyByDonation _ | .replaceCustodyHoldings | .adoptCustodyHoldings => True
  | _ => False

/-- The payer of the message a manager choice publishes. -/
def ManagerChoice.messagePayer : ManagerChoice → Option Party
  | .setPeer payer => some payer
  | .transfer user => some user
  | _ => none

def CoreStateChoice.feePayer : CoreStateChoice → Option Party
  | .chargeMessageFee payer => some payer
  | .chargeFee payer => some payer
  | _ => none

def RegistryChoice.claimPayer : RegistryChoice → Option Party
  | .claimReplayRoot _ payer _ _ => some payer
  | .claimGuardianGovernanceReplayRoot payer _ _ => some payer
  | _ => none

def RegistryChoice.ChangesFeeConfiguration : RegistryChoice → Prop
  | .setFee | .replaceFeeAdmin _ => True
  | _ => False

/-- Entry checks of the exercised choice that later reasoning reads. -/
def Pre : Contract → Choice → Prop
  | .nttManager manager, .manager (.transferAdmin newAdmin) =>
    newAdmin ≠ manager.admin ∧ newAdmin ≠ manager.nttCustody ∧
      reserveCustodianFor manager.guardianGovernance manager.nttCustody newAdmin ≠
        manager.guardianGovernance
  | .emitterRegistry guardianGovernance _, .registry (.registerEmitter _ _ expected) =>
    expected = guardianGovernance
  | .replayRootRegistry guardianGovernance _, .registry (.claimReplayRoot consumer _ expected _) =>
    expected = guardianGovernance ∧ consumer ≠ guardianGovernance
  | .replayRootRegistry guardianGovernance _,
      .registry (.claimGuardianGovernanceReplayRoot _ expected _) => expected = guardianGovernance
  | .coreState guardianGovernance _, .coreState (.verifyAndConsumeVaa consumer _) =>
    consumer ≠ guardianGovernance
  | _, _ => True

/-- Sub-actions a core or NTT choice body can produce. -/
inductive Emits (W : World) (P : Pins) : Cid → Contract → Choice → Tx → Prop
  /-- GetGuardianGovernance: read-only, used by every trust-anchor pin. -/
  | readsGuardianGovernance {parentCid parent choice cid coreState reader actors children} :
      parent.isOpaque = false →
      Emits W P parentCid parent choice
        (.exercise cid coreState (.coreState (.getGuardianGovernance reader)) actors children)
  /-- Governance.daml:289 RegisterEmitter with requester gg, payer the admin. -/
  | governanceRegistersEmitter {parentCid guardianGovernance nttCustody nextId choice cid registry
      actors children} :
      Emits W P parentCid (.nttGovernance guardianGovernance nttCustody nextId) (.governance choice)
        (.exercise cid registry
          (.registry (.registerEmitter guardianGovernance choice.registeringAdmin guardianGovernance))
          actors children)
  /-- Governance.daml:308 ClaimGuardianGovernanceReplayRoot for the deployment namespace. -/
  | governanceClaimsReplayRoot {parentCid guardianGovernance nttCustody nextId choice cid registry
      replayNamespace actors children} :
      Emits W P parentCid (.nttGovernance guardianGovernance nttCustody nextId) (.governance choice)
        (.exercise cid registry
          (.registry (.claimGuardianGovernanceReplayRoot choice.registeringAdmin guardianGovernance
            replayNamespace))
          actors children)
  /-- Governance.daml:361 TransceiverInit on the new gg-owned emitter (pinned at :297-300). -/
  | governancePublishesTransceiverInit {parentCid guardianGovernance nttCustody nextId choice cid
      emitter actors children} :
      (P.transceiverEmitterIsOwn = true →
        ∃ emitterId, emitter = .emitter guardianGovernance guardianGovernance emitterId) →
      Emits W P parentCid (.nttGovernance guardianGovernance nttCustody nextId) (.governance choice)
        (.exercise cid emitter (.emitter (.publishMessage choice.registeringAdmin)) actors children)
  /-- Governance.daml:331 the new NttManager. -/
  | governanceCreatesManager {parentCid guardianGovernance nttCustody nextId choice cid manager} :
      manager.guardianGovernance = guardianGovernance →
      manager.nttCustody = nttCustody →
      manager.admin = choice.initialAdmin guardianGovernance →
      manager.tokenConfig = choice.tokenConfig →
      manager.instrumentAdmin = choice.instrumentAdmin guardianGovernance →
      manager.factory = choice.factory →
      (manager.tokenConfig = .burnMint → manager.instrumentAdmin = guardianGovernance) →
      (manager.tokenConfig = .burnMint → P.canonicalFactoryOnRegistration = true →
        W.store manager.factory = some (.canonicalCoinFactory guardianGovernance)) →
      manager.registeringAdmin = choice.registeringAdmin →
      manager.managerId = nextId →
      /- Governance.daml:323-324. -/
      manager.managerAddress = W.managerAddressFor guardianGovernance choice.registeringAdmin nextId →
      manager.replayNamespace = W.deploymentNamespaceFor manager.tokenConfig manager.instrumentAdmin
        manager.instrumentKey choice.registeringAdmin nextId →
      /- Governance.daml:297-300 the fetched transceiver emitter. -/
      (∃ emitterCid, W.store emitterCid =
        some (.emitter guardianGovernance guardianGovernance manager.transceiverEmitterId)) →
      /- Governance.daml:318-321 the fetched replay root. -/
      (∃ rootCid, W.store rootCid =
        some (.guardianGovernanceReplayNode guardianGovernance manager.replayNamespace)) →
      manager.configEpoch = 0 →
      manager.pendingAdmin = none →
      Emits W P parentCid (.nttGovernance guardianGovernance nttCustody nextId) (.governance choice)
        (.create cid (.nttManager manager))
  /-- Governance.daml:351-357 the lock/unlock deployment's LockedLedger. -/
  | governanceCreatesLedger {parentCid guardianGovernance nttCustody nextId choice cid admin
      managerAddress} :
      choice.tokenConfig = .lockUnlock →
      admin = choice.initialAdmin guardianGovernance →
      managerAddress = W.managerAddressFor guardianGovernance choice.registeringAdmin nextId →
      Emits W P parentCid (.nttGovernance guardianGovernance nttCustody nextId) (.governance choice)
        (.create cid (.lockedLedger guardianGovernance admin managerAddress))
  /-- Governance.daml:122,222 the successor root. -/
  | governanceSucceeds {parentCid guardianGovernance nttCustody nextId choice cid successorId} :
      Emits W P parentCid (.nttGovernance guardianGovernance nttCustody nextId) (.governance choice)
        (.create cid (.nttGovernance guardianGovernance nttCustody successorId))
  /-- Governance.daml:164 the registration VAA, under the committed CoreState. -/
  | governanceConsumesVaa {parentCid guardianGovernance nttCustody nextId admin initialAdminIsGg
      factory cid feeRecipient replayNamespace actors children} :
      Emits W P parentCid (.nttGovernance guardianGovernance nttCustody nextId)
        (.governance (.registerManagerByVaa admin initialAdminIsGg factory))
        (.exercise cid (.coreState guardianGovernance feeRecipient)
          (.coreState (.verifyAndConsumeGuardianGovernanceVaa replayNamespace)) actors children)
  /-- Successor of SetPeer, SetPaused, the pause, propose and retract choices. -/
  | managerKeepsConfiguration {parentCid manager choice cid successor} :
      choice.KeepsAdminAndFactory →
      successor.SameDeployment manager →
      successor.admin = manager.admin →
      successor.reserveCustodian = manager.reserveCustodian →
      successor.factory = manager.factory →
      Emits W P parentCid (.nttManager manager) (.manager choice) (.create cid (.nttManager successor))
  /-- Manager.daml:690 SetFactory. -/
  | managerSetsFactory {parentCid manager newFactory cid successor} :
      successor.SameDeployment manager →
      successor.admin = manager.admin →
      successor.reserveCustodian = manager.reserveCustodian →
      successor.factory = newFactory →
      (manager.tokenConfig = .burnMint → P.canonicalFactoryOnSetFactory = true →
        W.store newFactory = some (.canonicalCoinFactory manager.guardianGovernance)) →
      Emits W P parentCid (.nttManager manager) (.manager (.setFactory newFactory))
        (.create cid (.nttManager successor))
  /-- Manager.daml:916 SetFactoryByVaa, burn/mint only. -/
  | managerRotatesFactory {parentCid manager executor newFactory cid successor} :
      manager.tokenConfig = .burnMint →
      successor.SameDeployment manager →
      successor.admin = manager.admin →
      successor.reserveCustodian = manager.reserveCustodian →
      successor.factory = newFactory →
      (P.canonicalFactoryOnRotation = true →
        W.store newFactory = some (.canonicalCoinFactory manager.guardianGovernance)) →
      Emits W P parentCid (.nttManager manager) (.manager (.setFactoryByVaa executor newFactory))
        (.create cid (.nttManager successor))
  /-- Manager.daml:727 TransferAdmin successor. -/
  | managerTransfersAdmin {parentCid manager newAdmin cid successor} :
      successor.SameDeployment manager →
      successor.admin = newAdmin →
      successor.reserveCustodian =
        reserveCustodianFor manager.guardianGovernance manager.nttCustody newAdmin →
      successor.factory = manager.factory →
      Emits W P parentCid (.nttManager manager) (.manager (.transferAdmin newAdmin))
        (.create cid (.nttManager successor))
  /-- Manager.daml:632,1076 PublishMessage on the deployment's transceiver. -/
  | managerPublishes {parentCid manager choice payer cid emitter actors children} :
      choice.messagePayer = some payer →
      (P.transceiverEmitterIsOwn = true →
        emitter = .emitter manager.guardianGovernance manager.guardianGovernance
          manager.transceiverEmitterId) →
      Emits W P parentCid (.nttManager manager) (.manager choice)
        (.exercise cid emitter (.emitter (.publishMessage payer)) actors children)
  /-- Manager.daml:212,534 the governance VAA through the committed CoreState. -/
  | managerConsumesVaa {parentCid manager choice cid feeRecipient replayNamespace actors children} :
      choice.ConsumesVaa →
      (P.replayNamespaceIsOwn = true → replayNamespace = manager.replayNamespace) →
      Emits W P parentCid (.nttManager manager) (.manager choice)
        (.exercise cid (.coreState manager.guardianGovernance feeRecipient)
          (.coreState (.verifyAndConsumeGuardianGovernanceVaa replayNamespace)) actors children)
  /-- Cip56.daml:112 TransferFactory_Transfer from the reserve custodian. -/
  | managerSpendsReserve {parentCid manager choice factoryContract actors children} :
      choice.SpendsReserve →
      manager.tokenConfig = .lockUnlock →
      (P.transferSenderIsNotGuardianGovernance = true →
        manager.reserveCustodian ≠ manager.guardianGovernance) →
      Emits W P parentCid (.nttManager manager) (.manager choice)
        (.exercise manager.factory factoryContract
          (.iface (.transferFactoryTransfer manager.reserveCustodian)) actors children)
  /-- Cip56.daml:112 TransferFactory_Transfer from the depositing controller. -/
  | managerTakesDeposit {parentCid manager choice depositor factoryContract actors children} :
      choice.depositor = some depositor →
      manager.tokenConfig = .lockUnlock →
      (P.transferSenderIsNotGuardianGovernance = true → depositor ≠ manager.guardianGovernance) →
      Emits W P parentCid (.nttManager manager) (.manager choice)
        (.exercise manager.factory factoryContract (.iface (.transferFactoryTransfer depositor))
          actors children)
  /-- Manager.daml:416 `resolveLedger`, then a LockedLedger choice. -/
  | managerWritesLedger {parentCid manager choice cid guardianGovernance admin managerAddress
      ledgerChoice actors children} :
      choice.WritesLedger →
      manager.tokenConfig = .lockUnlock →
      (P.ledgerIsOwn = true →
        guardianGovernance = manager.guardianGovernance ∧ managerAddress = manager.managerAddress) →
      Emits W P parentCid (.nttManager manager) (.manager choice)
        (.exercise cid (.lockedLedger guardianGovernance admin managerAddress) (.ledger ledgerChoice)
          actors children)
  /-- Manager.daml:1052 burn on the committed factory. -/
  | managerBurns {parentCid manager user factoryContract actors children} :
      manager.tokenConfig = .burnMint →
      Emits W P parentCid (.nttManager manager) (.manager (.transfer user))
        (.exercise manager.factory factoryContract
          (.iface (.burnMintFactoryBurnMint manager.instrumentAdmin manager.instrumentKey [user]))
          actors children)
  /-- Manager.daml:1280 Deposit on the recipient's pre-approval. -/
  | managerDeposits {parentCid manager executor recipient cid owner instrumentAdmin instrumentKey
      actors children} :
      manager.tokenConfig = .burnMint →
      (P.depositInstrumentIsOwn = true →
        instrumentAdmin = manager.instrumentAdmin ∧ instrumentKey = manager.instrumentKey) →
      Emits W P parentCid (.nttManager manager) (.manager (.mint executor recipient))
        (.exercise cid (.depositPreapproval owner instrumentAdmin instrumentKey)
          (.preapproval (.deposit manager.factory)) actors children)
  /-- Manager.daml:807 AcceptAdminTransfer nests TransferAdmin on the same contract. -/
  | managerAcceptsTransfer {parentCid manager newAdmin actors children} :
      manager.pendingAdmin = some newAdmin →
      Emits W P parentCid (.nttManager manager) (.manager (.acceptAdminTransfer newAdmin))
        (.exercise parentCid (.nttManager manager) (.manager (.transferAdmin newAdmin)) actors children)
  /-- Manager.daml:839 AcceptAdminTransferByVaa nests TransferAdmin to gg after the VAA. -/
  | managerAcceptsTransferByVaa {parentCid manager executor actors children} :
      manager.pendingAdmin = some manager.guardianGovernance →
      W.acceptAdminSigned manager.managerAddress manager.configEpoch →
      Emits W P parentCid (.nttManager manager) (.manager (.acceptAdminTransferByVaa executor))
        (.exercise parentCid (.nttManager manager)
          (.manager (.transferAdmin manager.guardianGovernance)) actors children)
  /-- Manager.daml:895 SetPeerByVaa nests SetPeer with the executor as payer. -/
  | managerSetsPeerByVaa {parentCid manager executor actors children} :
      manager.admin = manager.guardianGovernance →
      Emits W P parentCid (.nttManager manager) (.manager (.setPeerByVaa executor))
        (.exercise parentCid (.nttManager manager) (.manager (.setPeer executor)) actors children)
  /-- Ledger.daml: every LockedLedger choice recreates the ledger. -/
  | ledgerSucceeds {parentCid guardianGovernance admin managerAddress ledgerChoice cid} :
      Emits W P parentCid (.lockedLedger guardianGovernance admin managerAddress) (.ledger ledgerChoice)
        (.create cid (.lockedLedger guardianGovernance (ledgerChoice.successorAdmin admin)
          managerAddress))
  /-- Deposit.daml:37 BurnMintFactory_BurnMint on the factory argument. -/
  | preapprovalMints {parentCid owner instrumentAdmin instrumentKey factory factoryContract actors
      children} :
      Emits W P parentCid (.depositPreapproval owner instrumentAdmin instrumentKey)
        (.preapproval (.deposit factory))
        (.exercise factory factoryContract
          (.iface (.burnMintFactoryBurnMint instrumentAdmin instrumentKey [owner])) actors children)
  /-- Fees.daml:89 `createAndExercise FeeChargeAuthorityScope`. -/
  | coreStateCreatesFeeScope {parentCid guardianGovernance feeRecipient choice payer cid} :
      choice.feePayer = some payer →
      Emits W P parentCid (.coreState guardianGovernance feeRecipient) (.coreState choice)
        (.create cid (.feeChargeAuthorityScope guardianGovernance payer feeRecipient))
  | coreStateExecutesFeeScope {parentCid guardianGovernance feeRecipient choice payer cid actors
      children} :
      choice.feePayer = some payer →
      Emits W P parentCid (.coreState guardianGovernance feeRecipient) (.coreState choice)
        (.exercise cid (.feeChargeAuthorityScope guardianGovernance payer feeRecipient)
          .executeFeeAllocation actors children)
  /-- State.daml:231 ConsumeDigest on the pinned integrator trie node. -/
  | coreStateConsumesIntegratorDigest {parentCid guardianGovernance feeRecipient consumer
      replayNamespace cid actors children} :
      Emits W P parentCid (.coreState guardianGovernance feeRecipient)
        (.coreState (.verifyAndConsumeVaa consumer replayNamespace))
        (.exercise cid (.replayNode guardianGovernance consumer replayNamespace) .consumeDigest
          actors children)
  /-- State.daml:452 ConsumeGuardianGovernanceDigest on the pinned NTT trie node. -/
  | coreStateConsumesGovernanceDigest {parentCid guardianGovernance feeRecipient replayNamespace
      cid actors children} :
      Emits W P parentCid (.coreState guardianGovernance feeRecipient)
        (.coreState (.verifyAndConsumeGuardianGovernanceVaa replayNamespace))
        (.exercise cid (.guardianGovernanceReplayNode guardianGovernance replayNamespace)
          .consumeDigest actors children)
  /-- State.daml:436 the core governance trie. -/
  | coreStateConsumesCoreGovernanceDigest {parentCid guardianGovernance feeRecipient submitter cid
      replayNamespace actors children} :
      Emits W P parentCid (.coreState guardianGovernance feeRecipient)
        (.coreState (.submitGovernanceVaa submitter))
        (.exercise cid (.guardianGovernanceReplayNode guardianGovernance replayNamespace)
          .consumeDigest actors children)
  /-- State.daml:419 TransferFees authorization. -/
  | coreStateAuthorizesFeeWithdrawal {parentCid guardianGovernance feeRecipient submitter cid} :
      Emits W P parentCid (.coreState guardianGovernance feeRecipient)
        (.coreState (.submitGovernanceVaa submitter))
        (.create cid (.feeWithdrawalAuthorization guardianGovernance))
  /-- State.daml:279,420 successor; `checkGovernanceKeepsGenesisFields` keeps gg and feeRecipient. -/
  | coreStateSucceeds {parentCid guardianGovernance feeRecipient choice cid submitter} :
      (choice = .submitGovernanceVaa submitter ∨ choice = .attachGuardianPublicKeys submitter) →
      Emits W P parentCid (.coreState guardianGovernance feeRecipient) (.coreState choice)
        (.create cid (.coreState guardianGovernance feeRecipient))
  | emitterRegistrySucceeds {parentCid guardianGovernance feeAdmin choice cid successorFeeAdmin} :
      choice.ChangesFeeConfiguration ∨ (∃ requester payer expected,
        choice = .registerEmitter requester payer expected) →
      Emits W P parentCid (.emitterRegistry guardianGovernance feeAdmin) (.registry choice)
        (.create cid (.emitterRegistry guardianGovernance successorFeeAdmin))
  /-- State.daml:703 ChargeFee on the pinned CoreState. -/
  | emitterRegistryCharges {parentCid guardianGovernance feeAdmin requester payer expected cid
      feeRecipient actors children} :
      Emits W P parentCid (.emitterRegistry guardianGovernance feeAdmin)
        (.registry (.registerEmitter requester payer expected))
        (.exercise cid (.coreState guardianGovernance feeRecipient) (.coreState (.chargeFee payer))
          actors children)
  /-- State.daml:709 the new Emitter. -/
  | emitterRegistryIssuesEmitter {parentCid guardianGovernance feeAdmin requester payer expected cid
      emitterId} :
      Emits W P parentCid (.emitterRegistry guardianGovernance feeAdmin)
        (.registry (.registerEmitter requester payer expected))
        (.create cid (.emitter guardianGovernance requester emitterId))
  | replayRootRegistrySucceeds {parentCid guardianGovernance feeAdmin choice cid successorFeeAdmin} :
      choice.ChangesFeeConfiguration →
      Emits W P parentCid (.replayRootRegistry guardianGovernance feeAdmin) (.registry choice)
        (.create cid (.replayRootRegistry guardianGovernance successorFeeAdmin))
  /-- State.daml:854 the claimed-roots tree. -/
  | replayRootRegistryRecordsClaim {parentCid guardianGovernance feeAdmin choice payer cid
      replayNamespace actors children} :
      choice.claimPayer = some payer →
      Emits W P parentCid (.replayRootRegistry guardianGovernance feeAdmin) (.registry choice)
        (.exercise cid (.guardianGovernanceReplayNode guardianGovernance replayNamespace)
          .consumeDigest actors children)
  /-- State.daml:838 ChargeFee on the pinned CoreState. -/
  | replayRootRegistryCharges {parentCid guardianGovernance feeAdmin choice payer cid feeRecipient
      actors children} :
      choice.claimPayer = some payer →
      Emits W P parentCid (.replayRootRegistry guardianGovernance feeAdmin) (.registry choice)
        (.exercise cid (.coreState guardianGovernance feeRecipient) (.coreState (.chargeFee payer))
          actors children)
  /-- State.daml:783 the integrator trie root. -/
  | replayRootRegistryIssuesReplayRoot {parentCid guardianGovernance feeAdmin consumer payer expected
      replayNamespace cid} :
      Emits W P parentCid (.replayRootRegistry guardianGovernance feeAdmin)
        (.registry (.claimReplayRoot consumer payer expected replayNamespace))
        (.create cid (.replayNode guardianGovernance consumer replayNamespace))
  /-- State.daml:806 the guardianGovernance trie root. -/
  | replayRootRegistryIssuesGovernanceRoot {parentCid guardianGovernance feeAdmin payer expected
      replayNamespace cid} :
      Emits W P parentCid (.replayRootRegistry guardianGovernance feeAdmin)
        (.registry (.claimGuardianGovernanceReplayRoot payer expected replayNamespace))
        (.create cid (.guardianGovernanceReplayNode guardianGovernance replayNamespace))
  /-- State.daml:909 ChargeMessageFee on the pinned CoreState. -/
  | emitterCharges {parentCid guardianGovernance owner emitterId payer cid feeRecipient actors
      children} :
      Emits W P parentCid (.emitter guardianGovernance owner emitterId) (.emitter (.publishMessage payer))
        (.exercise cid (.coreState guardianGovernance feeRecipient)
          (.coreState (.chargeMessageFee payer)) actors children)
  /-- State.daml:913 the sequence-bumped emitter. -/
  | emitterSucceeds {parentCid guardianGovernance owner emitterId payer cid} :
      Emits W P parentCid (.emitter guardianGovernance owner emitterId) (.emitter (.publishMessage payer))
        (.create cid (.emitter guardianGovernance owner emitterId))
  | replayNodeSucceeds {parentCid guardianGovernance consumer replayNamespace cid} :
      Emits W P parentCid (.replayNode guardianGovernance consumer replayNamespace) .consumeDigest
        (.create cid (.replayNode guardianGovernance consumer replayNamespace))
  | governanceReplayNodeSucceeds {parentCid guardianGovernance replayNamespace cid} :
      Emits W P parentCid (.guardianGovernanceReplayNode guardianGovernance replayNamespace)
        .consumeDigest (.create cid (.guardianGovernanceReplayNode guardianGovernance replayNamespace))
  /-- Fees.daml:110 Allocation_ExecuteTransfer. -/
  | feeScopeExecutesAllocation {parentCid guardianGovernance payer feeRecipient cid allocation
      executor sender receiver actors children} :
      (P.feeAllocationControllersArePayerAndRecipient = true →
        guardianGovernance ∉ [executor, sender, receiver] ∧
        ∀ party ∈ [executor, sender, receiver], party = payer ∨ party = feeRecipient) →
      Emits W P parentCid (.feeChargeAuthorityScope guardianGovernance payer feeRecipient)
        .executeFeeAllocation
        (.exercise cid allocation (.iface (.allocationExecuteTransfer executor sender receiver))
          actors children)

/-- A well-formed transaction tree: Daml authorization, `ensure`, the store, and
conformance of every core and NTT body. Contracts created below an exercise have
larger ids than every enclosing exercised contract (`bound`). -/
inductive Valid (W : World) (P : Pins) : Nat → List Party → Tx → Prop
  | create {bound authorizers cid contract} :
      W.store cid = some contract →
      bound < cid →
      (∀ party ∈ signatories contract, party ∈ authorizers) →
      Ensure contract →
      Valid W P bound authorizers (.create cid contract)
  | exercise {bound authorizers cid contract choice actors children} :
      W.store cid = some contract →
      controllers contract choice = some actors →
      (∀ party ∈ actors, party ∈ authorizers) →
      (contract.isOpaque = false →
        Pre contract choice ∧ ∀ child ∈ children, Emits W P cid contract choice child) →
      (∀ child ∈ children, Valid W P (max bound cid) (signatories contract ++ actors) child) →
      Valid W P bound authorizers (.exercise cid contract choice actors children)

/-- Every valid tree is well-authorized in the library's Daml authorization model. -/
theorem Valid.wellAuthorized {W : World} {P : Pins} :
    ∀ {bound authorizers transaction}, Valid W P bound authorizers transaction →
      WellAuthorized spec authorizers transaction := by
  intro bound authorizers transaction hvalid
  induction hvalid with
  | create _ _ hsigs _ => exact .create hsigs rfl
  | exercise _ hcontrollers hactors _ _ ih =>
    exact .exercise hcontrollers hactors (fun child hmem => ih child hmem)

end DamlLedger.Ntt
