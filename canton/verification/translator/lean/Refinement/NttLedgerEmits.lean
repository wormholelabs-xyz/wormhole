import Generated.Ntt.Part004
import DamlLedger.Conformance
import Refinement.UpdateRun

/-! Refinement of the generated `LockedLedger` choices to `DamlLedger.Ntt.Emits`: each successful run creates one
`LockedLedger` that keeps the guardian governance party and manager address, and keeps the admin except on
`SetAdmin`. -/

namespace Refinement.NttLedger

open DamlLF Refinement.UpdateRun
open LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt
open LF_daml_stdlib_3_7_3_dcdd7130

abbrev GeneratedLedger := Ledger.LockedLedger

def ledgerTemplateId : String := "ntt:Wormhole.Ntt.Ledger:LockedLedger"

/-- The generated `exercise` applies the curried body to the contract id, the payload and the argument. -/
def choiceAction {argument : Type} (body : ContractId GeneratedLedger → M (GeneratedLedger → M (argument →
    M (Update (ContractId GeneratedLedger))))) (self : ContractId GeneratedLedger) (this : GeneratedLedger)
    (arg : argument) : M (Update (ContractId GeneratedLedger)) :=
  bindM (bindM (body self) fun withThis => withThis this) fun withArgument => withArgument arg

/-- The `assertMsg msg` value the generated code binds before each Daml `assert`. -/
def assertUpdateMsg (msg : String) : M (Bool → M (Update Unit)) :=
  bindM (DA.Internal.Assert.assertMsg Update (fun _ _ => inferInstance)) fun assertion =>
    bindM (assertion DA.Internal.Assert.«$$fCanAssertUpdate») fun withMessage => withMessage msg

theorem assertUpdateMsg_run_keeps_state {msg : String} {condition : M Bool} {update : Update Unit}
    {context : UpdateContext} {state final : LedgerState} {result : Unit}
    (hcomputation : bindM (assertUpdateMsg msg) (fun assertion => bindM condition assertion) = .ok update)
    (hrun : update context state = .ok (result, final)) : condition = .ok true ∧ final = state := by
  obtain ⟨assertion, hassertion, hbound⟩ := bindM_ok hcomputation
  obtain ⟨holds, hcondition, hupdate⟩ := bindM_ok hbound
  simp [assertUpdateMsg, DA.Internal.Assert.assertMsg, DA.Internal.Assert.«$$fCanAssertUpdate», DamlLF.bindM,
    DamlLF.pureM, DA.Internal.LF.«$$fActionUpdate», DA.Internal.LF.«$$cp1Action»,
    DA.Internal.LF.«$$fApplicativeUpdate», DamlLF.defaultFuel, DA.Internal.LF.«$$$$sc_$$fApplicativeUpdate_1»,
    DA.Internal.Assert.«$$cassertFail», DA.Internal.Exception.«$$cthrow»,
    DA.Internal.Assert.«$$$$sc_$$cassertFail_1», DA.Internal.Exception.«$$fHasThrowAssertionFailed»,
    DA.Internal.Exception.«$$$$sc_$$fHasThrowAssertionFailed_1»] at hassertion
  subst hassertion
  cases holds with
  | true =>
    simp at hupdate
    subst hupdate
    exact ⟨hcondition, (pure_ok hrun).2⟩
  | false =>
    simp at hupdate
    subst hupdate
    obtain ⟨_, _, _, hthrow⟩ := bind_ok hrun
    obtain ⟨_, _, hfailure, _⟩ := bind_ok hthrow
    exact absurd (ofM_ok hfailure).1 (by intro hcontra; cases hcontra)

theorem ledgerSignatories (ledger : GeneratedLedger) :
    Ledger.LockedLedger.«$signatories» ledger = .ok [ledger.guardianGovernance] := by
  simp [Ledger.LockedLedger.«$signatories», Ledger.«$$csignatory»,
    DA.Internal.Template.Functions.«$$ctoParties»]

/-- Creating a `LockedLedger` logs exactly one creation, signed by its guardian governance party. -/
theorem ledgerCreate_ok {successor : GeneratedLedger} {context : UpdateContext} {state final : LedgerState}
    {result : ContractId GeneratedLedger}
    (hrun : Ledger.LockedLedger.«$create» successor context state = .ok (result, final)) :
    ∃ payload, DamlType.toValue successor = .ok payload ∧
      final.events = state.events ++
        [⟨context.depth, .created ledgerTemplateId [successor.guardianGovernance] payload⟩] := by
  obtain ⟨_, signatoryParties, payload, hsignatories, hpayload, hevents⟩ := createTemplate_ok hrun
  rw [ledgerSignatories] at hsignatories
  cases hsignatories
  refine ⟨payload, hpayload, ?_⟩
  rw [hevents]
  simp [Ledger.dedupParties, ledgerTemplateId]

/-- Refinement map to the Part B model; `partyCode` and `addressCode` name parties and manager addresses. -/
def abstractLedger (partyCode : Party → DamlLedger.Party) (addressCode : Bytes.NttManagerAddress → Nat)
    (ledger : GeneratedLedger) : DamlLedger.Ntt.Contract :=
  .lockedLedger (partyCode ledger.guardianGovernance) (partyCode ledger.admin) (addressCode ledger.managerAddress)

/-- A successful choice run logs one `LockedLedger` creation, signed by the same guardian governance party, and the
created contract is a child that `Emits` allows for `ledgerChoice`. -/
def RecreatesLedgerWithinEmits (W : DamlLedger.Ntt.World) (P : DamlLedger.Ntt.Pins)
    (partyCode : Party → DamlLedger.Party) (addressCode : Bytes.NttManagerAddress → Nat)
    (self : ContractId GeneratedLedger) (this : GeneratedLedger) (ledgerChoice : DamlLedger.Ntt.LedgerChoice)
    (context : UpdateContext) (state final : LedgerState) (result : ContractId GeneratedLedger) : Prop :=
  ∃ successor payload, DamlType.toValue successor = .ok payload ∧
    final.events = state.events ++
      [⟨context.depth, .created ledgerTemplateId [this.guardianGovernance] payload⟩] ∧
    successor.guardianGovernance = this.guardianGovernance ∧
    successor.managerAddress = this.managerAddress ∧
    DamlLedger.Ntt.Emits W P self.raw (abstractLedger partyCode addressCode this) (.ledger ledgerChoice)
      (.create result.raw (abstractLedger partyCode addressCode successor))

theorem recreation_within_emits {W : DamlLedger.Ntt.World} {P : DamlLedger.Ntt.Pins}
    {partyCode : Party → DamlLedger.Party} {addressCode : Bytes.NttManagerAddress → Nat}
    {self : ContractId GeneratedLedger} {this successor : GeneratedLedger}
    {ledgerChoice : DamlLedger.Ntt.LedgerChoice} {context : UpdateContext} {state final : LedgerState}
    {result : ContractId GeneratedLedger}
    (hrun : Ledger.LockedLedger.«$create» successor context state = .ok (result, final))
    (hguardianGovernance : successor.guardianGovernance = this.guardianGovernance)
    (hmanagerAddress : successor.managerAddress = this.managerAddress)
    (hadmin : partyCode successor.admin = ledgerChoice.successorAdmin (partyCode this.admin)) :
    RecreatesLedgerWithinEmits W P partyCode addressCode self this ledgerChoice context state final result := by
  obtain ⟨payload, hpayload, hevents⟩ := ledgerCreate_ok hrun
  refine ⟨successor, payload, hpayload, ?_, hguardianGovernance, hmanagerAddress, ?_⟩
  · rw [hevents, hguardianGovernance]
  · unfold abstractLedger
    rw [hguardianGovernance, hmanagerAddress, hadmin]
    exact .ledgerSucceeds

section ChoiceRefinement

variable {W : DamlLedger.Ntt.World} {P : DamlLedger.Ntt.Pins}
  {partyCode : Party → DamlLedger.Party} {addressCode : Bytes.NttManagerAddress → Nat}
  {self : ContractId GeneratedLedger} {this : GeneratedLedger} {action : Update (ContractId GeneratedLedger)}
  {context : UpdateContext} {state final : LedgerState} {result : ContractId GeneratedLedger}

theorem setAdmin_refines_emits {arg : Ledger.SetAdmin}
    (hbody : choiceAction Ledger.LockedLedger.«$choice_SetAdmin».body self this arg = .ok action)
    (hrun : action context state = .ok (result, final)) :
    RecreatesLedgerWithinEmits W P partyCode addressCode self this (.setAdmin (partyCode arg.newAdmin))
      context state final result := by
  simp only [choiceAction, Ledger.LockedLedger.«$choice_SetAdmin».body, Ledger.«$$$$sc_LockedLedger_20»,
    Ledger.«$$$$sc_LockedLedger_6», bindM_pureM] at hbody
  have haction := pureM_ok hbody
  subst haction
  exact recreation_within_emits hrun rfl rfl rfl

theorem setCustodyHoldings_refines_emits {arg : Ledger.SetCustodyHoldings}
    (hbody : choiceAction Ledger.LockedLedger.«$choice_SetCustodyHoldings».body self this arg = .ok action)
    (hrun : action context state = .ok (result, final)) :
    RecreatesLedgerWithinEmits W P partyCode addressCode self this .setCustodyHoldings context state final result := by
  simp only [choiceAction, Ledger.LockedLedger.«$choice_SetCustodyHoldings».body, Ledger.«$$$$sc_LockedLedger_14»,
    Ledger.«$$$$sc_LockedLedger_6», bindM_pureM] at hbody
  have haction := pureM_ok hbody
  subst haction
  exact recreation_within_emits hrun rfl rfl rfl

theorem recordConsolidation_refines_emits {arg : Ledger.RecordConsolidation}
    (hbody : choiceAction Ledger.LockedLedger.«$choice_RecordConsolidation».body self this arg = .ok action)
    (hrun : action context state = .ok (result, final)) :
    RecreatesLedgerWithinEmits W P partyCode addressCode self this .recordConsolidation context state final result := by
  simp only [choiceAction, Ledger.LockedLedger.«$choice_RecordConsolidation».body,
    Ledger.«$$$$sc_LockedLedger_16», Ledger.«$$$$sc_LockedLedger_6», bindM_pureM] at hbody
  have haction := pureM_ok hbody
  subst haction
  exact recreation_within_emits hrun rfl rfl rfl

theorem credit_refines_emits {arg : Ledger.Credit}
    (hbody : choiceAction Ledger.LockedLedger.«$choice_Credit».body self this arg = .ok action)
    (hrun : action context state = .ok (result, final)) :
    RecreatesLedgerWithinEmits W P partyCode addressCode self this .credit context state final result := by
  have hassert : Ledger.«$$$$sc_LockedLedger_4» = assertUpdateMsg "ntt: ledger credit must be positive" := rfl
  simp only [choiceAction, Ledger.LockedLedger.«$choice_Credit».body, Ledger.«$$$$sc_LockedLedger_7»,
    Ledger.«$$$$sc_LockedLedger_6», hassert, bindM_pureM] at hbody
  have haction := pureM_ok hbody
  subst haction
  obtain ⟨_, afterAssert, hasserted, hrecreated⟩ := bind_ok hrun
  obtain ⟨assertion, hassertion, hassertionRun⟩ := ofM_join_ok hasserted
  have hkept := (assertUpdateMsg_run_keeps_state hassertion hassertionRun).2
  subst hkept
  obtain ⟨recreate, hrecreate, hrecreateRun⟩ := ofM_join_ok hrecreated
  obtain ⟨successor, hsuccessor, hcreate⟩ := bindM_ok hrecreate
  have hcreateEq := pureM_ok hcreate
  subst hcreateEq
  obtain ⟨withBalance, hwithBalance, hwithHoldings⟩ := bindM_ok hsuccessor
  have hsuccessorEq := pureM_ok hwithHoldings
  subst hsuccessorEq
  obtain ⟨balance, _, hbalance⟩ := bindM_ok hwithBalance
  have hwithBalanceEq := pureM_ok hbalance
  subst hwithBalanceEq
  exact recreation_within_emits hrecreateRun rfl rfl rfl

theorem debit_refines_emits {arg : Ledger.Debit}
    (hbody : choiceAction Ledger.LockedLedger.«$choice_Debit».body self this arg = .ok action)
    (hrun : action context state = .ok (result, final)) :
    RecreatesLedgerWithinEmits W P partyCode addressCode self this .debit context state final result := by
  have hpositive : Ledger.«$$$$sc_LockedLedger_9» = assertUpdateMsg "ntt: ledger debit must be positive" := rfl
  have hcovered : Ledger.«$$$$sc_LockedLedger_10» =
      assertUpdateMsg "ntt: release exceeds this deployment's locked balance" := rfl
  simp only [choiceAction, Ledger.LockedLedger.«$choice_Debit».body, Ledger.«$$$$sc_LockedLedger_12»,
    Ledger.«$$$$sc_LockedLedger_6», hpositive, hcovered, bindM_pureM] at hbody
  have haction := pureM_ok hbody
  subst haction
  obtain ⟨_, afterPositive, hpositiveRun, hrest⟩ := bind_ok hrun
  obtain ⟨positiveAssertion, hpositiveAssertion, hpositiveAssertionRun⟩ := ofM_join_ok hpositiveRun
  have hkeptPositive := (assertUpdateMsg_run_keeps_state hpositiveAssertion hpositiveAssertionRun).2
  subst hkeptPositive
  obtain ⟨_, afterCovered, hcoveredRun, hrecreated⟩ := bind_ok hrest
  obtain ⟨coveredAssertion, hcoveredAssertion, hcoveredAssertionRun⟩ := ofM_join_ok hcoveredRun
  have hkeptCovered := (assertUpdateMsg_run_keeps_state hcoveredAssertion hcoveredAssertionRun).2
  subst hkeptCovered
  obtain ⟨recreate, hrecreate, hrecreateRun⟩ := ofM_join_ok hrecreated
  obtain ⟨successor, hsuccessor, hcreate⟩ := bindM_ok hrecreate
  have hcreateEq := pureM_ok hcreate
  subst hcreateEq
  obtain ⟨withBalance, hwithBalance, hwithHoldings⟩ := bindM_ok hsuccessor
  have hsuccessorEq := pureM_ok hwithHoldings
  subst hsuccessorEq
  obtain ⟨balance, _, hbalance⟩ := bindM_ok hwithBalance
  have hwithBalanceEq := pureM_ok hbalance
  subst hwithBalanceEq
  exact recreation_within_emits hrecreateRun rfl rfl rfl

end ChoiceRefinement

/-- The generated controllers of every `LockedLedger` choice are the guardian governance party, as in the model. -/
theorem ledgerChoiceControllers (this : GeneratedLedger) (credit : Ledger.Credit) (debit : Ledger.Debit)
    (setCustodyHoldings : Ledger.SetCustodyHoldings) (recordConsolidation : Ledger.RecordConsolidation)
    (setAdmin : Ledger.SetAdmin) :
    bindM (Ledger.LockedLedger.«$choice_Credit».controllers this) (· credit) = .ok [this.guardianGovernance] ∧
    bindM (Ledger.LockedLedger.«$choice_Debit».controllers this) (· debit) = .ok [this.guardianGovernance] ∧
    bindM (Ledger.LockedLedger.«$choice_SetCustodyHoldings».controllers this) (· setCustodyHoldings) =
      .ok [this.guardianGovernance] ∧
    bindM (Ledger.LockedLedger.«$choice_RecordConsolidation».controllers this) (· recordConsolidation) =
      .ok [this.guardianGovernance] ∧
    bindM (Ledger.LockedLedger.«$choice_SetAdmin».controllers this) (· setAdmin) = .ok [this.guardianGovernance] := by
  simp [Ledger.LockedLedger.«$choice_Credit».controllers, Ledger.LockedLedger.«$choice_Debit».controllers,
    Ledger.LockedLedger.«$choice_SetCustodyHoldings».controllers,
    Ledger.LockedLedger.«$choice_RecordConsolidation».controllers, Ledger.LockedLedger.«$choice_SetAdmin».controllers,
    Ledger.«$$$$sc_LockedLedger_3», Ledger.«$$$$sc_LockedLedger_8», Ledger.«$$$$sc_LockedLedger_13»,
    Ledger.«$$$$sc_LockedLedger_15», Ledger.«$$$$sc_LockedLedger_19», DA.Internal.Template.Functions.«$$ctoParties»,
    bindM, pureM]

end Refinement.NttLedger
