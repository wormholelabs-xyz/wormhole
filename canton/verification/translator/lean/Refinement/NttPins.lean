import Refinement.NttManagerEmits

/-! Load-bearing pins of the generated `NttManager` choices, on the exercised target, the choice argument and
the created payload. Each pin is the pinned-argument premise of a `DamlLedger.Ntt.Emits` rule.

A target fact reads "the run fetched `target` as a contract with property P". `DamlLedger` stores one contract
per contract id (`World.store`), so the exercised contract is the fetched contract. -/

namespace Refinement.NttPins

universe u v

open DamlLF Refinement.UpdateRun Refinement.DirectChildren Refinement.NttManager
open LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt
open LF_daml_stdlib_3_7_3_dcdd7130

abbrev GeneratedEmitter := LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter

/-- A successful `fetch @T` of `target` in some ledger state returned `payload`. -/
def FetchedAs {α : Type} [DamlType α] (templateId : String) (target : Nat) (payload : α) : Prop :=
  RanOk (Ledger.fetchTemplate templateId (⟨target⟩ : ContractId α)) payload

theorem ranOk_fetched {α : Type} [DamlType α] {templateId : String} {contractId : ContractId α} {payload : α}
    (hran : RanOk (Ledger.ofM (pureM (Ledger.fetchTemplate templateId contractId)) >>= fun update => update)
      payload) :
    FetchedAs templateId contractId.raw payload := by
  obtain ⟨context, state, final, hrun⟩ := hran
  obtain ⟨update, hupdate, hupdateRun⟩ := ofM_join_ok hrun
  rw [← pureM_ok hupdate] at hupdateRun
  exact ⟨context, state, final, hupdateRun⟩

theorem ranOk_asserted {msg : String} {condition : M Bool} {result : Unit}
    (hran : RanOk (Ledger.ofM (bindM (assertUpdateMsg msg) fun assertion => bindM condition fun holds =>
      assertion holds) >>= fun update => update) result) :
    condition = .ok true := by
  obtain ⟨context, state, final, hrun⟩ := hran
  obtain ⟨update, hupdate, hupdateRun⟩ := ofM_join_ok hrun
  exact (assertUpdateMsg_run_keeps_state hupdate hupdateRun).1

theorem equal_party_eq (left right : Party) :
    Builtin.equal (α := Party) left right = .ok (decide (left = right)) := by
  have hcompare : Builtin.equal (α := Party) left right = .ok (compare left.text right.text == .eq) := rfl
  rw [hcompare]
  obtain ⟨leftText⟩ := left
  obtain ⟨rightText⟩ := right
  by_cases hequal : leftText = rightText <;> simp [hequal]

theorem equal_int_eq (left right : Int) : Builtin.equal (α := Int) left right = .ok (decide (left = right)) := by
  have hcompare : Builtin.equal (α := Int) left right = .ok (compare left right == .eq) := rfl
  rw [hcompare]
  by_cases hequal : left = right <;> simp [hequal]

theorem bindM_ok_value {α : Type u} {β : Type v} {value : α} {continuation : α → M β} :
    bindM (.ok value) continuation = continuation value := rfl

open Lean Meta Elab Tactic in
/-- Adds the plain form of every `RanOk` fact of a fetch or an assertion: `FetchedAs` or `condition = .ok true`. -/
elab "harvest_facts" : tactic => withMainContext do
  for declaration in (← getLCtx) do
    if declaration.isImplementationDetail then continue
    unless (← instantiateMVars declaration.type).isAppOf ``RanOk do continue
    for extractor in [``ranOk_fetched, ``ranOk_asserted] do
      try
        let proof ← mkAppM extractor #[declaration.toExpr]
        let (_, goal) ← (← (← getMainGoal).assert `hfact (← inferType proof) proof).intro1P
        replaceMainGoal [goal]
        break
      catch _ => pure ()

set_option hygiene false in
/-- Closes a conjunction of equalities from the assertion `hfact` that checks them in order. -/
macro "close_asserted_conjunction" : tactic => `(tactic| (
  simp only [equal_party_eq, equal_int_eq, bindM_ok_value] at hfact
  repeat' split at hfact
  all_goals first
    | (simp [pureM] at hfact; done)
    | (simp only [decide_eq_true_eq, Except.ok.injEq] at *
       repeat' constructor
       all_goals assumption)))

/-- `managerPublishes` (Manager.daml:627, :1005): PublishMessage only on an emitter the run fetched with the
manager's gg as owner and gg, and the manager's transceiver emitter id. -/
def PublishesOnOwnTransceiver (manager : GeneratedManager) : LoggedEventKind → Prop
  | .exercised templateId choiceName _ _ target _ _ =>
      templateId = emitterTemplateId → choiceName = "PublishMessage" →
        ∃ emitter : GeneratedEmitter, FetchedAs emitterTemplateId target emitter ∧
          emitter.owner = manager.guardianGovernance ∧ emitter.guardianGovernance = manager.guardianGovernance ∧
          emitter.emitterId = manager.transceiverEmitterId
  | .created _ _ _ => True

theorem setPeer_publishes_on_own_transceiver (self : ContractId GeneratedManager) (this : GeneratedManager)
    (arg : Manager.SetPeer) :
    ComputedChildrenWithin (PublishesOnOwnTransceiver this)
      (managerChoiceAction Manager.NttManager.«$choice_SetPeer».body self this arg) := by
  unfold managerChoiceAction Manager.NttManager.«$choice_SetPeer».body
  simp only [bindM_pureM]
  repeat' children_step
  all_goals try (simp [PublishesOnOwnTransceiver, emitterTemplateId]; done)
  all_goals
    simp only [PublishesOnOwnTransceiver]
    intro _ _
    harvest_facts
    refine ⟨_, by assumption, ?_⟩
    close_asserted_conjunction

theorem setPeerByVaa_publishes_on_own_transceiver (self : ContractId GeneratedManager) (this : GeneratedManager)
    (arg : Manager.SetPeerByVaa) :
    ComputedChildrenWithin (PublishesOnOwnTransceiver this)
      (managerChoiceAction Manager.NttManager.«$choice_SetPeerByVaa».body self this arg) := by
  unfold managerChoiceAction Manager.NttManager.«$choice_SetPeerByVaa».body
  simp only [bindM_pureM]
  repeat' children_step
  all_goals try (simp [PublishesOnOwnTransceiver, emitterTemplateId]; done)
  all_goals
    simp only [PublishesOnOwnTransceiver]
    intro _ _
    harvest_facts
    refine ⟨_, by assumption, ?_⟩
    close_asserted_conjunction

theorem transfer_publishes_on_own_transceiver (self : ContractId GeneratedManager) (this : GeneratedManager)
    (arg : Manager.Transfer) :
    ComputedChildrenWithin (PublishesOnOwnTransceiver this)
      (managerChoiceAction Manager.NttManager.«$choice_Transfer».body self this arg) := by
  unfold managerChoiceAction Manager.NttManager.«$choice_Transfer».body
  simp only [bindM_pureM]
  repeat' children_step
  all_goals try (simp [PublishesOnOwnTransceiver, emitterTemplateId]; done)
  all_goals
    simp only [PublishesOnOwnTransceiver]
    intro _ _
    harvest_facts
    refine ⟨_, by assumption, ?_⟩
    close_asserted_conjunction

end Refinement.NttPins
