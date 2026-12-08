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
  | .exercised templateId choiceName _ _ => templateId = coreStateTemplateId ∧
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

end Refinement.NttManager
