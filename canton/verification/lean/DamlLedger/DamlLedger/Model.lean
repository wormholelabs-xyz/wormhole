/-
Contracts and choices of wormhole-core (core f92ff1fff, canton/core/daml) and
NTT (9095d12a, canton/ntt/daml) that hold guardianGovernance or nttCustody
signatures, or receive their authority as controllers. Fields are the ones the
authorization argument reads. Third-party code (CIP-56 registries, allocations,
the canonical CoinFactory) is opaque: its bodies are arbitrary.
-/
import DamlLedger.Ledger

namespace DamlLedger.Ntt

open DamlLedger

inductive TokenConfig where
  | lockUnlock
  | burnMint
  deriving DecidableEq, Repr

/-- `template NttManager`, Manager.daml:554-590. -/
structure Manager where
  guardianGovernance : Party
  nttCustody : Party
  admin : Party
  reserveCustodian : Party
  /-- The registering admin; the address and namespace bind to it (Governance.daml:239). -/
  registeringAdmin : Party
  /-- The NttGovernance root's `nextId` at registration (Governance.daml:323). -/
  managerId : Nat
  managerAddress : Nat
  replayNamespace : Nat
  transceiverEmitterId : Nat
  instrumentAdmin : Party
  instrumentKey : Nat
  tokenConfig : TokenConfig
  factory : Cid
  configEpoch : Nat
  pendingAdmin : Option Party
  deriving DecidableEq, Repr

/-- Fields that no manager choice changes: the deployment identity. -/
def Manager.SameDeployment (successor manager : Manager) : Prop :=
  successor.guardianGovernance = manager.guardianGovernance ∧
  successor.nttCustody = manager.nttCustody ∧
  successor.managerAddress = manager.managerAddress ∧
  successor.replayNamespace = manager.replayNamespace ∧
  successor.transceiverEmitterId = manager.transceiverEmitterId ∧
  successor.instrumentAdmin = manager.instrumentAdmin ∧
  successor.instrumentKey = manager.instrumentKey ∧
  successor.tokenConfig = manager.tokenConfig ∧
  successor.registeringAdmin = manager.registeringAdmin ∧
  successor.managerId = manager.managerId

/-- The registration a manager descends from. Two managers belong to the same
deployment exactly when their keys are equal. -/
def Manager.deploymentKey (manager : Manager) : Party × Party × Nat :=
  (manager.guardianGovernance, manager.registeringAdmin, manager.managerId)

inductive Vetting where
  | vetted
  | unvetted
  deriving DecidableEq, Repr

inductive Contract where
  | nttManager (manager : Manager)
  /-- Ledger.daml:48 -/
  | lockedLedger (guardianGovernance admin : Party) (managerAddress : Nat)
  /-- Governance.daml:37 -/
  | nttGovernance (guardianGovernance nttCustody : Party) (nextId : Nat)
  /-- Deposit.daml:18 -/
  | depositPreapproval (owner instrumentAdmin : Party) (instrumentKey : Nat)
  /-- State.daml:115 -/
  | coreState (guardianGovernance feeRecipient : Party)
  /-- State.daml:861 -/
  | emitter (guardianGovernance owner : Party) (emitterId : Nat)
  /-- State.daml:636 -/
  | emitterRegistry (guardianGovernance onboardingFeeAdmin : Party)
  /-- State.daml:727 -/
  | replayRootRegistry (guardianGovernance onboardingFeeAdmin : Party)
  /-- Replay.daml:183 -/
  | guardianGovernanceReplayNode (guardianGovernance : Party) (replayNamespace : Nat)
  /-- Replay.daml:153 -/
  | replayNode (guardianGovernance consumer : Party) (replayNamespace : Nat)
  /-- State.daml:610 -/
  | feeWithdrawalAuthorization (guardianGovernance : Party)
  /-- Fees.daml:95 -/
  | feeChargeAuthorityScope (guardianGovernance payer feeRecipient : Party)
  /-- token-cip0056 CoinFactory; vetted; its BurnMintFactory view admin is `admin`. -/
  | canonicalCoinFactory (admin : Party)
  /-- Any other package's contract: registries, holdings, allocations, genesis
  offers. `viewAdmin` is the admin its interface views report. -/
  | thirdParty (vetting : Vetting) (signatories observers : List Party) (viewAdmin : Party)
  deriving DecidableEq, Repr

inductive GovernanceChoice where
  /-- Governance.daml:79 -/
  | registerManager (admin : Party) (tokenConfig : TokenConfig) (instrumentAdmin : Party)
      (factory : Cid)
  /-- Governance.daml:138 -/
  | registerManagerByVaa (admin : Party) (initialAdminIsGuardianGovernance : Bool) (factory : Cid)
  deriving DecidableEq, Repr

inductive ManagerChoice where
  | setPeer (payer : Party)
  | setPaused
  | setPausedByVaa (executor : Party)
  | setFactory (newFactory : Cid)
  | transferAdmin (newAdmin : Party)
  | proposeAdminTransfer (newAdmin : Party)
  | retractAdminTransfer
  | acceptAdminTransfer (newAdmin : Party)
  | acceptAdminTransferByVaa (executor : Party)
  | proposeAdminTransferByVaa (executor newAdmin : Party)
  | setPeerByVaa (executor : Party)
  | setFactoryByVaa (executor : Party) (newFactory : Cid)
  | transfer (user : Party)
  | release (executor recipient : Party)
  | consolidateCustody (caller : Party)
  | topUpCustody (donor : Party)
  | replaceCustodyByDonation (donor : Party)
  | replaceCustodyHoldings
  | adoptCustodyHoldings
  | mint (executor recipient : Party)
  deriving DecidableEq, Repr

inductive LedgerChoice where
  | credit
  | debit
  | setCustodyHoldings
  | recordConsolidation
  | setAdmin (newAdmin : Party)
  deriving DecidableEq, Repr

inductive PreapprovalChoice where
  | deposit (factory : Cid)
  | revoke
  deriving DecidableEq, Repr

inductive CoreStateChoice where
  | parseAndVerifyVaa (verifier : Party)
  | getGuardianGovernance (reader : Party)
  | chargeMessageFee (payer : Party)
  | chargeFee (payer : Party)
  | verifyAndConsumeVaa (consumer : Party) (replayNamespace : Nat)
  | verifyAndConsumeGuardianGovernanceVaa (replayNamespace : Nat)
  | submitGovernanceVaa (submitter : Party)
  | attachGuardianPublicKeys (submitter : Party)
  deriving DecidableEq, Repr

/-- Choices of `EmitterRegistry` and `ReplayRootRegistry`. -/
inductive RegistryChoice where
  | setFee
  | replaceFeeAdmin (newFeeAdmin : Party)
  | registerEmitter (requester payer expectedGuardianGovernance : Party)
  | claimReplayRoot (consumer payer expectedGuardianGovernance : Party) (replayNamespace : Nat)
  | claimGuardianGovernanceReplayRoot (payer expectedGuardianGovernance : Party)
      (replayNamespace : Nat)
  deriving DecidableEq, Repr

inductive EmitterChoice where
  | publishMessage (payer : Party)
  | retireEmitter
  deriving DecidableEq, Repr

/-- CIP-56 interface choices; controllers come from the interface definition. -/
inductive InterfaceChoice where
  /-- TransferFactory_Transfer: controller transfer.sender. -/
  | transferFactoryTransfer (sender : Party)
  /-- BurnMintFactory_BurnMint: controllers (view this).admin :: extraActors. -/
  | burnMintFactoryBurnMint (instrumentAdmin : Party) (instrumentKey : Nat) (extraActors : List Party)
  /-- Allocation_ExecuteTransfer: controllers executor, sender, receiver. -/
  | allocationExecuteTransfer (executor sender receiver : Party)
  /-- Any other choice of third-party code, with the controllers it declares. -/
  | other (controllers : List Party)
  deriving DecidableEq, Repr

inductive Choice where
  | archive
  | governance (choice : GovernanceChoice)
  | manager (choice : ManagerChoice)
  | ledger (choice : LedgerChoice)
  | preapproval (choice : PreapprovalChoice)
  | coreState (choice : CoreStateChoice)
  | registry (choice : RegistryChoice)
  | emitter (choice : EmitterChoice)
  /-- ReplayNode.ConsumeDigest and GuardianGovernanceReplayNode.ConsumeGuardianGovernanceDigest. -/
  | consumeDigest
  | executeFeeAllocation
  | iface (choice : InterfaceChoice)
  deriving DecidableEq, Repr

def signatories : Contract → List Party
  | .nttManager manager => [manager.admin, manager.guardianGovernance, manager.nttCustody]
  | .lockedLedger guardianGovernance _ _ => [guardianGovernance]
  | .nttGovernance guardianGovernance nttCustody _ => [guardianGovernance, nttCustody]
  | .depositPreapproval owner _ _ => [owner]
  | .coreState guardianGovernance feeRecipient => [guardianGovernance, feeRecipient]
  | .emitter guardianGovernance owner _ => [owner, guardianGovernance]
  | .emitterRegistry guardianGovernance _ => [guardianGovernance]
  | .replayRootRegistry guardianGovernance _ => [guardianGovernance]
  | .guardianGovernanceReplayNode guardianGovernance _ => [guardianGovernance]
  | .replayNode guardianGovernance consumer _ => [consumer, guardianGovernance]
  | .feeWithdrawalAuthorization guardianGovernance => [guardianGovernance]
  | .feeChargeAuthorityScope _ payer feeRecipient => [payer, feeRecipient]
  | .canonicalCoinFactory admin => [admin]
  | .thirdParty _ parties _ _ => parties

def observers : Contract → List Party
  | .nttManager manager => manager.pendingAdmin.toList
  | .lockedLedger _ admin _ => [admin]
  | .depositPreapproval _ instrumentAdmin _ => [instrumentAdmin]
  | .thirdParty _ _ parties _ => parties
  | _ => []

/-- Manager.daml choice controllers. -/
def managerControllers (manager : Manager) : ManagerChoice → List Party
  | .setPeer payer => [manager.admin, payer]
  | .setPaused => [manager.admin]
  | .setPausedByVaa executor => [executor]
  | .setFactory _ =>
    manager.admin :: (if manager.tokenConfig = .burnMint then [manager.guardianGovernance] else [])
  | .transferAdmin newAdmin => [manager.admin, newAdmin]
  | .proposeAdminTransfer _ => [manager.admin]
  | .retractAdminTransfer => [manager.admin]
  | .acceptAdminTransfer newAdmin => [newAdmin]
  | .acceptAdminTransferByVaa executor => [executor]
  | .proposeAdminTransferByVaa executor _ => [executor]
  | .setPeerByVaa executor => [executor]
  | .setFactoryByVaa executor _ => [executor]
  | .transfer user => [user]
  | .release executor _ => [executor]
  | .consolidateCustody caller => [caller]
  | .topUpCustody donor => [donor]
  | .replaceCustodyByDonation donor => [donor]
  | .replaceCustodyHoldings => [manager.admin]
  | .adoptCustodyHoldings => [manager.admin]
  | .mint executor _ => [executor]

def coreStateControllers (guardianGovernance : Party) : CoreStateChoice → List Party
  | .parseAndVerifyVaa verifier => [verifier]
  | .getGuardianGovernance reader => [reader]
  | .chargeMessageFee payer => [payer]
  | .chargeFee payer => [payer]
  | .verifyAndConsumeVaa consumer _ => [consumer]
  | .verifyAndConsumeGuardianGovernanceVaa _ => [guardianGovernance]
  | .submitGovernanceVaa submitter => [submitter]
  | .attachGuardianPublicKeys submitter => [submitter]

def interfaceControllers (viewAdmin : Party) : InterfaceChoice → List Party
  | .transferFactoryTransfer sender => [sender]
  | .burnMintFactoryBurnMint _ _ extraActors => viewAdmin :: extraActors
  | .allocationExecuteTransfer executor sender receiver => [executor, sender, receiver]
  | .other parties => parties

def controllers : Contract → Choice → Option (List Party)
  | contract, .archive => some (signatories contract)
  | .nttGovernance guardianGovernance _ _, .governance (.registerManager admin tokenConfig _ _) =>
    some (admin :: if tokenConfig = .burnMint then [guardianGovernance] else [])
  | .nttGovernance _ _ _, .governance (.registerManagerByVaa admin _ _) => some [admin]
  | .nttManager manager, .manager choice => some (managerControllers manager choice)
  | .lockedLedger guardianGovernance _ _, .ledger _ => some [guardianGovernance]
  | .depositPreapproval _ instrumentAdmin _, .preapproval (.deposit _) => some [instrumentAdmin]
  | .depositPreapproval owner _ _, .preapproval .revoke => some [owner]
  | .coreState guardianGovernance _, .coreState choice =>
    some (coreStateControllers guardianGovernance choice)
  | .emitterRegistry _ feeAdmin, .registry .setFee => some [feeAdmin]
  | .emitterRegistry guardianGovernance _, .registry (.replaceFeeAdmin _) => some [guardianGovernance]
  | .emitterRegistry _ _, .registry (.registerEmitter requester payer _) => some [requester, payer]
  | .replayRootRegistry _ feeAdmin, .registry .setFee => some [feeAdmin]
  | .replayRootRegistry guardianGovernance _, .registry (.replaceFeeAdmin _) =>
    some [guardianGovernance]
  | .replayRootRegistry _ _, .registry (.claimReplayRoot consumer payer _ _) => some [consumer, payer]
  | .replayRootRegistry guardianGovernance _,
      .registry (.claimGuardianGovernanceReplayRoot payer _ _) => some [guardianGovernance, payer]
  | .emitter _ owner _, .emitter (.publishMessage payer) => some [owner, payer]
  | .emitter _ owner _, .emitter .retireEmitter => some [owner]
  | .replayNode guardianGovernance consumer _, .consumeDigest => some [consumer, guardianGovernance]
  | .guardianGovernanceReplayNode guardianGovernance _, .consumeDigest => some [guardianGovernance]
  | .feeChargeAuthorityScope _ payer _, .executeFeeAllocation => some [payer]
  | .canonicalCoinFactory admin, .iface choice => some (interfaceControllers admin choice)
  | .thirdParty _ _ _ viewAdmin, .iface choice => some (interfaceControllers viewAdmin choice)
  | _, _ => none

/-- Manager.daml:392 `reserveCustodianFor`. -/
def reserveCustodianFor (guardianGovernance nttCustody admin : Party) : Party :=
  if admin = guardianGovernance then nttCustody else admin

/-- Template `ensure` clauses the argument reads: Manager.daml:580-585, Replay.daml:162,
Governance.daml:46, State.daml:144, Fees.daml:102. -/
def Ensure : Contract → Prop
  | .nttManager manager =>
    manager.reserveCustodian =
        reserveCustodianFor manager.guardianGovernance manager.nttCustody manager.admin ∧
      manager.reserveCustodian ≠ manager.guardianGovernance ∧
      manager.admin ≠ manager.nttCustody ∧
      manager.nttCustody ≠ manager.guardianGovernance ∧
      manager.pendingAdmin ≠ some manager.admin ∧
      manager.pendingAdmin ≠ some manager.nttCustody
  | .replayNode guardianGovernance consumer _ => consumer ≠ guardianGovernance
  | .nttGovernance guardianGovernance nttCustody _ => nttCustody ≠ guardianGovernance
  | .coreState guardianGovernance feeRecipient => feeRecipient ≠ guardianGovernance
  | .feeChargeAuthorityScope guardianGovernance payer feeRecipient =>
    payer ≠ guardianGovernance ∧ feeRecipient ≠ guardianGovernance
  | _ => True

/-- Third-party code: bodies are not modelled. -/
def Contract.isOpaque : Contract → Bool
  | .canonicalCoinFactory _ => true
  | .thirdParty .. => true
  | _ => false

/-- Code the guardian participants vetted: the canonical token package and vetted registries. -/
def Contract.isVetted : Contract → Bool
  | .canonicalCoinFactory _ => true
  | .thirdParty .vetted .. => true
  | _ => false

/-- Code the attacker wrote. -/
def Contract.isUnvetted : Contract → Bool
  | .thirdParty .unvetted .. => true
  | _ => false

theorem Contract.isUnvetted_isOpaque {contract : Contract} (h : contract.isUnvetted = true) :
    contract.isOpaque = true := by
  cases contract <;> simp_all [Contract.isUnvetted, Contract.isOpaque]

theorem Contract.isVetted_isOpaque {contract : Contract} (h : contract.isVetted = true) :
    contract.isOpaque = true := by
  cases contract <;> simp_all [Contract.isVetted, Contract.isOpaque]

theorem Contract.not_isVetted_of_isUnvetted {contract : Contract} (h : contract.isUnvetted = true) :
    contract.isVetted = false := by
  cases contract with
  | thirdParty vetting _ _ _ => cases vetting <;> simp_all [Contract.isUnvetted, Contract.isVetted]
  | _ => simp_all [Contract.isUnvetted]

/-- The model as a library `LedgerSpec`; `ensure` is decided by `Valid` instead. -/
def spec : LedgerSpec Contract Choice where
  signatories := signatories
  observers := observers
  controllers := controllers
  consuming := fun _ => false
  ensure := fun _ => true
  archiveChoice := .archive

end DamlLedger.Ntt
