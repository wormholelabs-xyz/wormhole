import Generated.Ntt.Part004
import Refinement.DirectChildren

/-! Direct children of the generated `NttManager` choices, against the kinds `DamlLedger.Ntt.Emits` allows. -/

namespace Refinement.NttManager

open DamlLF Refinement.UpdateRun Refinement.DirectChildren
open LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt
open LF_daml_stdlib_3_7_3_dcdd7130

abbrev GeneratedManager := Manager.NttManager

def managerChoiceAction {argument ρ : Type} (body : ContractId GeneratedManager → M (GeneratedManager → M (argument →
    M (Update ρ)))) (self : ContractId GeneratedManager) (this : GeneratedManager) (arg : argument) : M (Update ρ) :=
  bindM (bindM (body self) fun withThis => withThis this) fun withArgument => withArgument arg

def managerTemplateId : String := "ntt:Wormhole.Ntt.Manager:NttManager"
def coreStateTemplateId : String := "wormhole-core:Wormhole.Core.State:CoreState"

/-- The successor is the same deployment: `Manager.SameDeployment` in the model. -/
def KeepsDeployment (successor manager : GeneratedManager) : Prop :=
  successor.namespace = manager.namespace ∧ successor.guardianGovernance = manager.guardianGovernance ∧
  successor.nttCustody = manager.nttCustody ∧ successor.chainId = manager.chainId ∧
  successor.managerId = manager.managerId ∧ successor.managerAddress = manager.managerAddress ∧
  successor.transceiverEmitterId = manager.transceiverEmitterId ∧ successor.instrumentId = manager.instrumentId ∧
  successor.tokenConfig = manager.tokenConfig

/-- A created `NttManager` that `managerRotatesFactory`, `managerSetsFactory` or `managerKeepsConfiguration`
allows: same deployment, admin and reserve custodian, and the given factory. -/
def CreatesSuccessorManager (manager : GeneratedManager) (factory : Manager.NttFactory) (payload : Value) : Prop :=
  ∃ successor : GeneratedManager, DamlType.toValue successor = .ok payload ∧ KeepsDeployment successor manager ∧
    successor.admin = manager.admin ∧ successor.reserveCustodian = manager.reserveCustodian ∧
    successor.factory = factory

theorem nextConfigurationOf_keeps {manager successor : GeneratedManager}
    (hnext : Manager.nextConfigurationOf manager = .ok successor) :
    KeepsDeployment successor manager ∧ successor.admin = manager.admin ∧
      successor.reserveCustodian = manager.reserveCustodian ∧ successor.factory = manager.factory := by
  unfold Manager.nextConfigurationOf at hnext
  obtain ⟨bumped, hbumped, hsuccessor⟩ := bindM_ok hnext
  obtain ⟨epoch, _, hepoch⟩ := bindM_ok hbumped
  have hbumpedEq := pureM_ok hepoch
  subst hbumpedEq
  have hsuccessorEq := pureM_ok hsuccessor
  subst hsuccessorEq
  exact ⟨⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩, rfl, rfl, rfl⟩

/-- Direct children `Emits` allows for SetFactoryByVaa: `readsGuardianGovernance`, `managerConsumesVaa` and
`managerRotatesFactory`. -/
def SetFactoryByVaaChildren (manager : GeneratedManager) (arg : Manager.SetFactoryByVaa) : LoggedEventKind → Prop
  | .exercised templateId choiceName _ _ _ _ _ => templateId = coreStateTemplateId ∧
      (choiceName = "GetGuardianGovernance" ∨ choiceName = "VerifyAndConsumeGuardianGovernanceVAA")
  | .created templateId _ payload => templateId = managerTemplateId ∧
      CreatesSuccessorManager manager arg.newFactory payload

theorem setFactoryByVaa_children_within_emits (self : ContractId GeneratedManager) (this : GeneratedManager)
    (arg : Manager.SetFactoryByVaa) :
    ComputedChildrenWithin (SetFactoryByVaaChildren this arg)
      (managerChoiceAction Manager.NttManager.«$choice_SetFactoryByVaa».body self this arg) := by
  simp only [managerChoiceAction, Manager.NttManager.«$choice_SetFactoryByVaa».body, Manager.«$$$$sc_NttManager_80»,
    bindM_pureM]
  repeat' children_step
  · simp [SetFactoryByVaaChildren, coreStateTemplateId]
  · simp [SetFactoryByVaaChildren, coreStateTemplateId]
  · rename_i successor hsuccessor _ _ hpayload
    obtain ⟨next, hnext, hrecord⟩ := bindM_ok hsuccessor
    have hsuccessorEq := pureM_ok hrecord
    subst hsuccessorEq
    obtain ⟨hkeeps, hadmin, hreserve, _⟩ := nextConfigurationOf_keeps hnext
    exact ⟨rfl, _, hpayload, hkeeps, hadmin, hreserve, rfl⟩

def emitterTemplateId : String := "wormhole-core:Wormhole.Core.State:Emitter"
def preapprovalTemplateId : String := "ntt:Wormhole.Ntt.Deposit:DepositPreapproval"
def ledgerTemplateId : String := "ntt:Wormhole.Ntt.Ledger:LockedLedger"
def governanceTemplateId : String := "ntt:Wormhole.Ntt.Governance:NttGovernance"
def emitterRegistryTemplateId : String := "wormhole-core:Wormhole.Core.State:EmitterRegistry"
def replayRootRegistryTemplateId : String := "wormhole-core:Wormhole.Core.State:ReplayRootRegistry"

/-- Direct children by kind: each exercise matches a (template, choice) entry, where `none` admits any template
(an interface choice), and each creation satisfies `creates`. -/
def ChildKinds (exercises : List (Option String × String)) (creates : String → Value → Prop) :
    LoggedEventKind → Prop
  | .exercised templateId choiceName _ _ _ _ _ =>
      ∃ entry ∈ exercises, (entry.1 = none ∨ entry.1 = some templateId) ∧ entry.2 = choiceName
  | .created templateId _ payload => creates templateId payload

def NoCreation (_ : String) (_ : Value) : Prop := False

/-- `readsGuardianGovernance` and `managerConsumesVaa`. -/
def governanceVaaExercises : List (Option String × String) :=
  [(some coreStateTemplateId, "GetGuardianGovernance"),
   (some coreStateTemplateId, "VerifyAndConsumeGuardianGovernanceVAA")]

macro "close_child_kinds" : tactic => `(tactic| first
  | (simp [ChildKinds, governanceVaaExercises, coreStateTemplateId, managerTemplateId, emitterTemplateId,
      preapprovalTemplateId, ledgerTemplateId, governanceTemplateId, emitterRegistryTemplateId,
      replayRootRegistryTemplateId]; done)
  | (simp [ChildKinds]; done))

macro "close_successor_creation" : tactic => `(tactic| (
  rename_i successor hsuccessor _ _ hpayload
  obtain ⟨next, hnext, hrest⟩ := bindM_ok hsuccessor
  obtain ⟨hkeeps, hadmin, hreserve, hfactory⟩ := nextConfigurationOf_keeps hnext
  repeat (first
    | (have hsuccessorEq := pureM_ok hrest; subst hsuccessorEq)
    | (obtain ⟨_, _, hrest⟩ := bindM_ok hrest))
  first
    | exact ⟨rfl, _, hpayload, hkeeps, hadmin, hreserve, rfl⟩
    | exact ⟨rfl, _, hpayload, hkeeps, hadmin, hreserve, hfactory⟩))

/-- Mint: `readsGuardianGovernance`, `managerConsumesVaa`, `managerDeposits`. -/
theorem mint_children_within_emits (self : ContractId GeneratedManager) (this : GeneratedManager)
    (arg : Manager.Mint) :
    ComputedChildrenWithin (ChildKinds (governanceVaaExercises ++ [(some preapprovalTemplateId, "Deposit")]) NoCreation)
      (managerChoiceAction Manager.NttManager.«$choice_Mint».body self this arg) := by
  unfold managerChoiceAction Manager.NttManager.«$choice_Mint».body
  simp only [bindM_pureM]
  repeat' children_step
  all_goals close_child_kinds

/-- AcceptAdminTransferByVaa: `readsGuardianGovernance`, `managerConsumesVaa`, `managerAcceptsTransferByVaa`. -/
theorem acceptAdminTransferByVaa_children_within_emits (self : ContractId GeneratedManager) (this : GeneratedManager)
    (arg : Manager.AcceptAdminTransferByVaa) :
    ComputedChildrenWithin
      (ChildKinds (governanceVaaExercises ++ [(some managerTemplateId, "TransferAdmin")]) NoCreation)
      (managerChoiceAction Manager.NttManager.«$choice_AcceptAdminTransferByVaa».body self this arg) := by
  unfold managerChoiceAction Manager.NttManager.«$choice_AcceptAdminTransferByVaa».body
  simp only [bindM_pureM]
  repeat' children_step
  all_goals close_child_kinds

/-- AcceptAdminTransfer: `managerAcceptsTransfer`. -/
theorem acceptAdminTransfer_children_within_emits (self : ContractId GeneratedManager) (this : GeneratedManager)
    (arg : Manager.AcceptAdminTransfer) :
    ComputedChildrenWithin (ChildKinds [(some managerTemplateId, "TransferAdmin")] NoCreation)
      (managerChoiceAction Manager.NttManager.«$choice_AcceptAdminTransfer».body self this arg) := by
  unfold managerChoiceAction Manager.NttManager.«$choice_AcceptAdminTransfer».body
  simp only [bindM_pureM]
  repeat' children_step
  all_goals close_child_kinds

/-- SetFactory: `managerSetsFactory`. -/
theorem setFactory_children_within_emits (self : ContractId GeneratedManager) (this : GeneratedManager)
    (arg : Manager.SetFactory) :
    ComputedChildrenWithin
      (ChildKinds [] fun templateId payload => templateId = managerTemplateId ∧
        CreatesSuccessorManager this arg.newFactory payload)
      (managerChoiceAction Manager.NttManager.«$choice_SetFactory».body self this arg) := by
  unfold managerChoiceAction Manager.NttManager.«$choice_SetFactory».body
  simp only [bindM_pureM]
  repeat' children_step
  all_goals first | close_child_kinds | close_successor_creation

/-- SetPeer: `managerKeepsConfiguration` and `managerPublishes`. -/
theorem setPeer_children_within_emits (self : ContractId GeneratedManager) (this : GeneratedManager)
    (arg : Manager.SetPeer) :
    ComputedChildrenWithin
      (ChildKinds [(some emitterTemplateId, "PublishMessage")] fun templateId payload =>
        templateId = managerTemplateId ∧ CreatesSuccessorManager this this.factory payload)
      (managerChoiceAction Manager.NttManager.«$choice_SetPeer».body self this arg) := by
  unfold managerChoiceAction Manager.NttManager.«$choice_SetPeer».body
  simp only [bindM_pureM]
  repeat' children_step
  all_goals first | close_child_kinds | close_successor_creation

/-- DepositPreapproval.Deposit: `preapprovalMints`, an interface exercise of `BurnMintFactory_BurnMint`. -/
theorem deposit_children_within_emits (self : ContractId Deposit.DepositPreapproval) (this : Deposit.DepositPreapproval)
    (arg : Deposit.Deposit) :
    ComputedChildrenWithin (ChildKinds [(none, "BurnMintFactory_BurnMint")] NoCreation)
      (bindM (bindM (Deposit.DepositPreapproval.«$choice_Deposit».body self) fun withThis => withThis this)
        fun withArgument => withArgument arg) := by
  unfold Deposit.DepositPreapproval.«$choice_Deposit».body
  simp only [bindM_pureM]
  repeat' children_step
  all_goals close_child_kinds

/-- Transfer: `managerPublishes`, `managerWritesLedger`, `managerBurns`, `managerTakesDeposit`. -/
theorem transfer_children_within_emits (self : ContractId GeneratedManager) (this : GeneratedManager)
    (arg : Manager.Transfer) :
    ComputedChildrenWithin (ChildKinds [(some emitterTemplateId, "PublishMessage"), (some ledgerTemplateId, "Credit"),
      (none, "BurnMintFactory_BurnMint"), (none, "TransferFactory_Transfer")] NoCreation)
      (bindM (bindM (Manager.NttManager.«$choice_Transfer».body self) fun withThis => withThis this)
        fun withArgument => withArgument arg) := by
  unfold Manager.NttManager.«$choice_Transfer».body
  simp only [bindM_pureM]
  repeat' children_step
  all_goals close_child_kinds

/-- Release: `readsGuardianGovernance`, `managerConsumesVaa`, `managerWritesLedger`, `managerSpendsReserve`. -/
theorem release_children_within_emits (self : ContractId GeneratedManager) (this : GeneratedManager)
    (arg : Manager.Release) :
    ComputedChildrenWithin (ChildKinds (governanceVaaExercises ++ [(some ledgerTemplateId, "Debit"), (none, "TransferFactory_Transfer")]) NoCreation)
      (bindM (bindM (Manager.NttManager.«$choice_Release».body self) fun withThis => withThis this)
        fun withArgument => withArgument arg) := by
  unfold Manager.NttManager.«$choice_Release».body
  simp only [bindM_pureM]
  repeat' children_step
  all_goals close_child_kinds

/-- ConsolidateCustody: `managerWritesLedger`, `managerSpendsReserve`. -/
theorem consolidateCustody_children_within_emits (self : ContractId GeneratedManager) (this : GeneratedManager)
    (arg : Manager.ConsolidateCustody) :
    ComputedChildrenWithin (ChildKinds [(some ledgerTemplateId, "RecordConsolidation"), (none, "TransferFactory_Transfer")] NoCreation)
      (bindM (bindM (Manager.NttManager.«$choice_ConsolidateCustody».body self) fun withThis => withThis this)
        fun withArgument => withArgument arg) := by
  unfold Manager.NttManager.«$choice_ConsolidateCustody».body
  simp only [bindM_pureM]
  repeat' children_step
  all_goals close_child_kinds

/-- TopUpCustody: `managerWritesLedger`, `managerTakesDeposit` or `managerSpendsReserve`. -/
theorem topUpCustody_children_within_emits (self : ContractId GeneratedManager) (this : GeneratedManager)
    (arg : Manager.TopUpCustody) :
    ComputedChildrenWithin (ChildKinds [(some ledgerTemplateId, "SetCustodyHoldings"), (none, "TransferFactory_Transfer")] NoCreation)
      (bindM (bindM (Manager.NttManager.«$choice_TopUpCustody».body self) fun withThis => withThis this)
        fun withArgument => withArgument arg) := by
  unfold Manager.NttManager.«$choice_TopUpCustody».body
  simp only [bindM_pureM]
  repeat' children_step
  all_goals close_child_kinds

/-- ReplaceCustodyByDonation: `managerWritesLedger`, `managerTakesDeposit`. -/
theorem replaceCustodyByDonation_children_within_emits (self : ContractId GeneratedManager) (this : GeneratedManager)
    (arg : Manager.ReplaceCustodyByDonation) :
    ComputedChildrenWithin (ChildKinds [(some ledgerTemplateId, "SetCustodyHoldings"), (none, "TransferFactory_Transfer")] NoCreation)
      (bindM (bindM (Manager.NttManager.«$choice_ReplaceCustodyByDonation».body self) fun withThis => withThis this)
        fun withArgument => withArgument arg) := by
  unfold Manager.NttManager.«$choice_ReplaceCustodyByDonation».body
  simp only [bindM_pureM]
  repeat' children_step
  all_goals close_child_kinds

/-- ReplaceCustodyHoldings: `managerWritesLedger`. -/
theorem replaceCustodyHoldings_children_within_emits (self : ContractId GeneratedManager) (this : GeneratedManager)
    (arg : Manager.ReplaceCustodyHoldings) :
    ComputedChildrenWithin (ChildKinds [(some ledgerTemplateId, "SetCustodyHoldings")] NoCreation)
      (bindM (bindM (Manager.NttManager.«$choice_ReplaceCustodyHoldings».body self) fun withThis => withThis this)
        fun withArgument => withArgument arg) := by
  unfold Manager.NttManager.«$choice_ReplaceCustodyHoldings».body
  simp only [bindM_pureM]
  repeat' children_step
  all_goals close_child_kinds

/-- AdoptCustodyHoldings: `managerWritesLedger`. -/
theorem adoptCustodyHoldings_children_within_emits (self : ContractId GeneratedManager) (this : GeneratedManager)
    (arg : Manager.AdoptCustodyHoldings) :
    ComputedChildrenWithin (ChildKinds [(some ledgerTemplateId, "SetCustodyHoldings")] NoCreation)
      (bindM (bindM (Manager.NttManager.«$choice_AdoptCustodyHoldings».body self) fun withThis => withThis this)
        fun withArgument => withArgument arg) := by
  unfold Manager.NttManager.«$choice_AdoptCustodyHoldings».body
  simp only [bindM_pureM]
  repeat' children_step
  all_goals close_child_kinds

/-- TransferAdmin: `managerTransfersAdmin`, `managerWritesLedger`, `managerSpendsReserve`. -/
theorem transferAdmin_children_within_emits (self : ContractId GeneratedManager) (this : GeneratedManager)
    (arg : Manager.TransferAdmin) :
    ComputedChildrenWithin (ChildKinds [(some ledgerTemplateId, "SetAdmin"), (some ledgerTemplateId, "SetCustodyHoldings"),
      (none, "TransferFactory_Transfer")] (fun templateId _ => templateId = managerTemplateId))
      (bindM (bindM (Manager.NttManager.«$choice_TransferAdmin».body self) fun withThis => withThis this)
        fun withArgument => withArgument arg) := by
  unfold Manager.NttManager.«$choice_TransferAdmin».body
  simp only [bindM_pureM]
  repeat' children_step
  all_goals close_child_kinds

/-- RegisterManager: `governanceRegistersEmitter`, `governanceClaimsReplayRoot`, `governancePublishesTransceiverInit`,
`governanceCreatesManager`, `governanceCreatesLedger`, `governanceSucceeds`. -/
theorem registerManager_children_within_emits (self : ContractId Governance.NttGovernance) (this : Governance.NttGovernance)
    (arg : Governance.RegisterManager) :
    ComputedChildrenWithin (ChildKinds [(some emitterTemplateId, "PublishMessage"), (some emitterRegistryTemplateId, "RegisterEmitter"),
      (some replayRootRegistryTemplateId, "ClaimGuardianGovernanceReplayRoot")] (fun templateId _ => templateId = governanceTemplateId ∨ templateId = ledgerTemplateId ∨
      templateId = managerTemplateId))
      (bindM (bindM (Governance.NttGovernance.«$choice_RegisterManager».body self) fun withThis => withThis this)
        fun withArgument => withArgument arg) := by
  unfold Governance.NttGovernance.«$choice_RegisterManager».body
  simp only [bindM_pureM]
  repeat' children_step
  all_goals close_child_kinds

/-- RegisterManagerByVaa: the RegisterManager children, `readsGuardianGovernance` and `governanceConsumesVaa`. -/
theorem registerManagerByVaa_children_within_emits (self : ContractId Governance.NttGovernance) (this : Governance.NttGovernance)
    (arg : Governance.RegisterManagerByVaa) :
    ComputedChildrenWithin (ChildKinds (governanceVaaExercises ++ [(some emitterTemplateId, "PublishMessage"), (some emitterRegistryTemplateId, "RegisterEmitter"),
      (some replayRootRegistryTemplateId, "ClaimGuardianGovernanceReplayRoot")]) (fun templateId _ => templateId = governanceTemplateId ∨ templateId = ledgerTemplateId ∨
      templateId = managerTemplateId))
      (bindM (bindM (Governance.NttGovernance.«$choice_RegisterManagerByVaa».body self) fun withThis => withThis this)
        fun withArgument => withArgument arg) := by
  unfold Governance.NttGovernance.«$choice_RegisterManagerByVaa».body
  simp only [bindM_pureM]
  repeat' children_step
  all_goals close_child_kinds

end Refinement.NttManager
