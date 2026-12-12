import Lean
import Refinement.UpdateRun

/-! Direct children of a choice body: the events a successful run logs at the body's own depth. Nested choice
bodies log deeper events, and `withBodyAuthorizers` keeps them below the parent. -/

namespace Refinement.DirectChildren

open DamlLF Refinement.UpdateRun

universe u

def AddedEventsAllowed (allowed : LoggedEventKind → Prop) (depth : Nat) (added : List LoggedEvent) : Prop :=
  ∀ event ∈ added, depth ≤ event.depth ∧ (event.depth = depth → allowed event.kind)

/-- Every successful run only appends events, and each event at the run's depth satisfies `allowed`. -/
def DirectChildrenWithin {α : Type} (allowed : LoggedEventKind → Prop) (update : Update α) : Prop :=
  ∀ context state result final, update context state = .ok (result, final) →
    ∃ added, final.events = state.events ++ added ∧ AddedEventsAllowed allowed context.depth added

/-- The same property for every update an `M` computation returns. -/
def ComputedChildrenWithin {α : Type} (allowed : LoggedEventKind → Prop) (computation : M (Update α)) : Prop :=
  ∀ update, computation = .ok update → DirectChildrenWithin allowed update

variable {allowed : LoggedEventKind → Prop}

theorem of_events_kept {α : Type} {update : Update α}
    (hkept : ∀ context state result final, update context state = .ok (result, final) → final.events = state.events) :
    DirectChildrenWithin allowed update := by
  intro context state result final hrun
  exact ⟨[], by rw [hkept context state result final hrun, List.append_nil], by simp [AddedEventsAllowed]⟩

theorem pure_within {α : Type} {value : α} : DirectChildrenWithin allowed (pure value : Update α) :=
  of_events_kept fun _ _ _ _ hrun => by rw [(pure_ok hrun).2]

theorem ofM_within {α : Type} {computation : M α} : DirectChildrenWithin allowed (Ledger.ofM computation) :=
  of_events_kept fun _ _ _ _ hrun => by rw [(ofM_ok hrun).2]

theorem bind_within {α β : Type} {action : Update α} {continuation : α → Update β}
    (haction : DirectChildrenWithin allowed action)
    (hcontinuation : ∀ intermediate, DirectChildrenWithin allowed (continuation intermediate)) :
    DirectChildrenWithin allowed (action >>= continuation) := by
  intro context state result final hrun
  obtain ⟨intermediate, middle, hfirst, hsecond⟩ := bind_ok hrun
  obtain ⟨addedFirst, hfirstEvents, hfirstAllowed⟩ := haction context state intermediate middle hfirst
  obtain ⟨addedSecond, hsecondEvents, hsecondAllowed⟩ :=
    hcontinuation intermediate context middle result final hsecond
  refine ⟨addedFirst ++ addedSecond, by rw [hsecondEvents, hfirstEvents, List.append_assoc], ?_⟩
  intro event hevent
  rcases List.mem_append.mp hevent with hmember | hmember
  · exact hfirstAllowed event hmember
  · exact hsecondAllowed event hmember

/-- A fact an earlier step of a run establishes: `action` can succeed with `result`. -/
def RanOk {α : Type} (action : Update α) (result : α) : Prop :=
  ∃ context state final, action context state = .ok (result, final)

/-- `bind_within`, with the fact that the first action produced the continuation's argument. -/
theorem bind_within_after {α β : Type} {action : Update α} {continuation : α → Update β}
    (haction : DirectChildrenWithin allowed action)
    (hcontinuation : ∀ intermediate, RanOk action intermediate →
      DirectChildrenWithin allowed (continuation intermediate)) :
    DirectChildrenWithin allowed (action >>= continuation) := by
  intro context state result final hrun
  obtain ⟨intermediate, middle, hfirst, hsecond⟩ := bind_ok hrun
  obtain ⟨addedFirst, hfirstEvents, hfirstAllowed⟩ := haction context state intermediate middle hfirst
  obtain ⟨addedSecond, hsecondEvents, hsecondAllowed⟩ :=
    hcontinuation intermediate ⟨context, state, middle, hfirst⟩ context middle result final hsecond
  refine ⟨addedFirst ++ addedSecond, by rw [hsecondEvents, hfirstEvents, List.append_assoc], ?_⟩
  intro event hevent
  rcases List.mem_append.mp hevent with hmember | hmember
  · exact hfirstAllowed event hmember
  · exact hsecondAllowed event hmember

theorem ofM_join_within {α : Type} {computation : M (Update α)}
    (hcomputed : ComputedChildrenWithin allowed computation) :
    DirectChildrenWithin allowed (Ledger.ofM computation >>= fun update => update) := by
  intro context state result final hrun
  obtain ⟨update, hupdate, hupdateRun⟩ := ofM_join_ok hrun
  exact hcomputed update hupdate context state result final hupdateRun

theorem bindM_computed {γ : Type u} {β : Type} {computation : M γ} {continuation : γ → M (Update β)}
    (hcontinuation : ∀ intermediate, computation = .ok intermediate →
      ComputedChildrenWithin allowed (continuation intermediate)) :
    ComputedChildrenWithin allowed (bindM computation continuation) := by
  intro update hupdate
  obtain ⟨intermediate, hcomputation, hcontinued⟩ := bindM_ok hupdate
  exact hcontinuation intermediate hcomputation update hcontinued

theorem pureM_computed {α : Type} {update : Update α} (hupdate : DirectChildrenWithin allowed update) :
    ComputedChildrenWithin allowed (pureM update) := by
  intro produced hproduced
  rw [← pureM_ok hproduced]
  exact hupdate

theorem failM_computed {α : Type} {failure : DamlError} :
    ComputedChildrenWithin allowed (.error failure : M (Update α)) := by
  intro _ hcontra
  cases hcontra

theorem failM_named_computed {α : Type} {failure : DamlError} :
    ComputedChildrenWithin allowed (failM failure : M (Update α)) := by
  intro _ hcontra
  cases hcontra

theorem fail_within {α : Type} {failure : DamlError} : DirectChildrenWithin allowed (Ledger.fail failure : Update α) :=
  ofM_within

theorem logEvent_within {kind : LoggedEventKind} (hallowed : allowed kind) :
    DirectChildrenWithin allowed (Ledger.logEvent kind) := by
  intro context state result final hrun
  rw [logEvent_ok hrun]
  refine ⟨[⟨context.depth, kind⟩], rfl, ?_⟩
  intro event hevent
  simp at hevent
  subst hevent
  exact ⟨Nat.le_refl _, fun _ => hallowed⟩

theorem withBodyAuthorizers_within {α : Type} {parties : List Party} {body : Update α} :
    DirectChildrenWithin allowed (Ledger.withBodyAuthorizers parties body) := by
  intro context state result final hrun
  unfold Ledger.withBodyAuthorizers at hrun
  cases hbody : body { context with authorizers := parties, depth := context.depth + 1 } state with
  | error failure =>
    rw [hbody] at hrun
    cases hrun
  | ok outcome =>
    rw [hbody] at hrun
    cases hrun
    refine ⟨Ledger.nestedEvents context.depth state.events outcome.2.events, rfl, ?_⟩
    intro event hevent
    unfold Ledger.nestedEvents at hevent
    obtain ⟨original, _, hlifted⟩ := List.mem_map.mp hevent
    subst hlifted
    refine ⟨by simp; omega, fun hdepth => ?_⟩
    simp at hdepth
    omega

theorem ite_within {α : Type} {condition : Prop} [Decidable condition] {whenTrue whenFalse : Update α}
    (htrue : DirectChildrenWithin allowed whenTrue) (hfalse : DirectChildrenWithin allowed whenFalse) :
    DirectChildrenWithin allowed (if condition then whenTrue else whenFalse) := by
  split
  · exact htrue
  · exact hfalse

theorem lookupActive_within {contractId : Nat} : DirectChildrenWithin allowed (Ledger.lookupActive contractId) := by
  apply of_events_kept
  intro context state result final hrun
  unfold Ledger.lookupActive at hrun
  split at hrun
  · cases hrun; rfl
  · cases hrun

theorem authorizers_within : DirectChildrenWithin allowed Ledger.authorizers :=
  of_events_kept fun _ _ _ _ hrun => by cases hrun; rfl

theorem foreignTable_within : DirectChildrenWithin allowed Ledger.foreignTable :=
  of_events_kept fun _ _ _ _ hrun => by cases hrun; rfl

theorem getTime_within : DirectChildrenWithin allowed Ledger.getTime :=
  of_events_kept fun _ _ _ _ hrun => by cases hrun; rfl

theorem archive_within {contractId : Nat} : DirectChildrenWithin allowed (Ledger.archive contractId) :=
  of_events_kept fun _ _ _ _ hrun => by cases hrun; rfl

theorem requireAuthorized_within {what : String} {required : List Party} :
    DirectChildrenWithin allowed (Ledger.requireAuthorized what required) := by
  unfold Ledger.requireAuthorized
  exact bind_within authorizers_within fun _ => ite_within pure_within fail_within

theorem requireStakeholderAuthorizer_within {stored : StoredContract} :
    DirectChildrenWithin allowed (Ledger.requireStakeholderAuthorizer stored) := by
  unfold Ledger.requireStakeholderAuthorizer
  exact bind_within authorizers_within fun _ => ite_within pure_within fail_within

theorem fetchTemplate_within {α : Type} [DamlType α] {templateId : String} {contractId : ContractId α} :
    DirectChildrenWithin allowed (Ledger.fetchTemplate templateId contractId) := by
  unfold Ledger.fetchTemplate
  refine bind_within lookupActive_within fun stored => ite_within fail_within ?_
  refine bind_within requireStakeholderAuthorizer_within fun _ => ?_
  split
  · exact pure_within
  · exact fail_within

theorem interfaceValueOf_within {interfaceId : String} {knownInstance : StoredContract → Option (M InterfaceValue)}
    {stored : StoredContract} :
    DirectChildrenWithin allowed (Ledger.interfaceValueOf interfaceId knownInstance stored) := by
  unfold Ledger.interfaceValueOf Ledger.foreignInterfaceValue
  split
  · exact ofM_within
  · refine bind_within foreignTable_within fun _ => ?_
    split
    · exact pure_within
    · exact fail_within

theorem fetchInterface_within {interfaceId : String} {knownInstance : StoredContract → Option (M InterfaceValue)}
    {contractId : Nat} :
    DirectChildrenWithin allowed (Ledger.fetchInterface interfaceId knownInstance contractId) := by
  unfold Ledger.fetchInterface
  refine bind_within lookupActive_within fun stored => bind_within requireStakeholderAuthorizer_within fun _ => ?_
  exact interfaceValueOf_within

theorem createStored_within {stored : StoredContract}
    (hallowed : allowed (.created stored.templateId stored.signatories stored.payload)) :
    DirectChildrenWithin allowed (Ledger.createStored stored) := by
  unfold Ledger.createStored
  refine ite_within fail_within ?_
  refine bind_within requireAuthorized_within fun _ => bind_within (logEvent_within hallowed) fun _ => ?_
  exact of_events_kept fun _ _ _ _ hrun => by cases hrun; rfl

/-- `create`: the created payload must be allowed for every signatory list. -/
theorem createTemplate_within {α : Type} [DamlType α] {templateId : String} {precondition : α → M Bool}
    {signatories observers : α → M (List Party)} {payload : α}
    (hallowed : ∀ signatoryParties encoded, DamlType.toValue payload = .ok encoded →
      allowed (.created templateId signatoryParties encoded)) :
    DirectChildrenWithin allowed (Ledger.createTemplate templateId precondition signatories observers payload) := by
  unfold Ledger.createTemplate
  refine bind_within ofM_within fun holds => ite_within fail_within ?_
  refine bind_within ofM_within fun _ => bind_within ofM_within fun _ => ?_
  intro context state result final hrun
  obtain ⟨encoded, middle, hencoded, hrest⟩ := bind_ok hrun
  obtain ⟨hencodedOk, hmiddle⟩ := ofM_ok hencoded
  subst hmiddle
  obtain ⟨_, afterStore, hstore, hreturn⟩ := bind_ok hrest
  have hfinal := (pure_ok hreturn).2
  subst hfinal
  exact createStored_within (hallowed _ encoded hencodedOk) _ _ _ _ hstore

/-- `exercise`: one exercised event at this depth, on `contractId`; the body runs one level deeper. -/
theorem exerciseTemplate_within {α β ρ : Type} [DamlType α] [DamlType β] {templateId choiceName : String}
    {consuming : Bool} {signatories : α → M (List Party)} {controllers : α → M (β → M (List Party))}
    {body : ContractId α → M (α → M (β → M (Update ρ)))} {contractId : ContractId α} {argument : β}
    (hallowed : ∀ controllerParties targetPayload, allowed (.exercised templateId choiceName consuming
      controllerParties contractId.raw targetPayload (Ledger.encodeArgument argument))) :
    DirectChildrenWithin allowed
      (Ledger.exerciseTemplate templateId choiceName consuming signatories controllers body contractId argument) := by
  unfold Ledger.exerciseTemplate
  refine bind_within lookupActive_within fun stored => ite_within fail_within ?_
  split
  · exact fail_within
  · refine bind_within ofM_within fun controllerParties => ite_within fail_within ?_
    refine bind_within requireAuthorized_within fun _ => bind_within (logEvent_within (hallowed _ _)) fun _ => ?_
    dsimp only
    split
    · exact bind_within archive_within fun _ => bind_within ofM_within fun _ => bind_within ofM_within fun _ =>
        withBodyAuthorizers_within
    · exact bind_within ofM_within fun _ => bind_within ofM_within fun _ => withBodyAuthorizers_within

/-- `exercise` of an interface choice: the event carries the template of the exercised contract, and its
controllers are the interface choice's controllers of some interface value. -/
theorem exerciseInterfaceChoice_within {β ρ : Type} [DamlType β] {interfaceId choiceName : String}
    {consuming : Bool} {knownInstance : StoredContract → Option (M InterfaceValue)}
    {controllers : InterfaceValue → M (β → M (List Party))}
    {body : ContractId InterfaceValue → M (InterfaceValue → M (β → M (Update ρ)))}
    {contractId : ContractId InterfaceValue} {argument : β}
    (hallowed : ∀ templateId controllerParties targetPayload,
      (∃ interfaceValue, bindM (controllers interfaceValue) (fun controllersOf => controllersOf argument) =
        .ok controllerParties) →
      allowed (.exercised templateId choiceName consuming controllerParties contractId.raw targetPayload
        (Ledger.encodeArgument argument))) :
    DirectChildrenWithin allowed (Ledger.exerciseInterfaceChoice interfaceId choiceName consuming knownInstance
      controllers body contractId argument) := by
  unfold Ledger.exerciseInterfaceChoice
  refine bind_within lookupActive_within fun stored => bind_within interfaceValueOf_within fun interfaceValue => ?_
  refine bind_within_after ofM_within fun controllerParties hcontrollers => ite_within fail_within ?_
  obtain ⟨_, _, _, hcomputed⟩ := hcontrollers
  refine bind_within requireAuthorized_within fun _ =>
    bind_within (logEvent_within (hallowed _ _ _ ⟨interfaceValue, (ofM_ok hcomputed).1⟩)) fun _ => ?_
  dsimp only
  split
  · exact bind_within archive_within fun _ => bind_within ofM_within fun _ => withBodyAuthorizers_within
  · exact bind_within ofM_within fun _ => withBodyAuthorizers_within

theorem within_of_weaker {α : Type} {weaker : LoggedEventKind → Prop} {update : Update α}
    (himplies : ∀ kind, weaker kind → allowed kind) (hwithin : DirectChildrenWithin weaker update) :
    DirectChildrenWithin allowed update := by
  intro context state result final hrun
  obtain ⟨added, hevents, hallowed⟩ := hwithin context state result final hrun
  exact ⟨added, hevents, fun event hevent =>
    ⟨(hallowed event hevent).1, fun hdepth => himplies _ ((hallowed event hevent).2 hdepth)⟩⟩

theorem assertion_computed {msg : String} {condition : M Bool} :
    ComputedChildrenWithin allowed (bindM (bindM (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Assert.assertMsg Update
        (fun _ _ => inferInstance)) fun assertion =>
      bindM (assertion LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Assert.«$$fCanAssertUpdate») fun withMessage =>
        withMessage msg) fun assertion => bindM condition fun holds => assertion holds) := by
  intro update hupdate
  exact of_events_kept fun _ _ _ _ hrun => by
    rw [(assertUpdateMsg_run_keeps_state (msg := msg) hupdate hrun).2]

theorem foldr_computed {α β : Type} {step : α → M (Update β → M (Update β))} {initial : Update β}
    (hinitial : DirectChildrenWithin allowed initial)
    (hstep : ∀ element accumulated stepFunction, DirectChildrenWithin allowed accumulated →
      step element = .ok stepFunction → ComputedChildrenWithin allowed (stepFunction accumulated)) :
    ∀ elements, ComputedChildrenWithin allowed (Builtin.foldr step initial elements) := by
  intro elements
  induction elements with
  | nil =>
    intro update hupdate
    cases hupdate
    exact hinitial
  | cons element rest hrest =>
    intro update hupdate
    simp only [Builtin.foldr] at hupdate
    cases hstepResult : step element with
    | error failure => rw [hstepResult] at hupdate; cases hupdate
    | ok stepFunction =>
      rw [hstepResult] at hupdate
      cases hrestResult : Builtin.foldr step initial rest with
      | error failure => rw [hrestResult] at hupdate; cases hupdate
      | ok accumulated =>
        rw [hrestResult] at hupdate
        exact hstep element accumulated stepFunction (hrest accumulated hrestResult) hstepResult update hupdate

/-- `assertMsg` with a computed message. -/
theorem assertion_message_computed {messageComputation : M String} {condition : M Bool} :
    ComputedChildrenWithin allowed (bindM (bindM (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Assert.assertMsg Update
        (fun _ _ => inferInstance)) fun assertion => bindM messageComputation fun msg =>
      bindM (assertion LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Assert.«$$fCanAssertUpdate») fun withMessage =>
        withMessage msg) fun assertion => bindM condition fun holds => assertion holds) := by
  intro update hupdate
  cases hmessage : messageComputation with
  | error failure =>
    rw [hmessage] at hupdate
    cases hassert : LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Assert.assertMsg Update (fun _ _ => inferInstance) <;>
      simp [hassert, bindM] at hupdate
  | ok msg =>
    rw [hmessage] at hupdate
    have hliteral : bindM (assertUpdateMsg msg) (fun assertion => bindM condition assertion) = .ok update := by
      unfold assertUpdateMsg
      cases hassert : LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Assert.assertMsg Update (fun _ _ => inferInstance) <;>
        simp_all [bindM]
    exact of_events_kept fun _ _ _ _ hrun => by
      rw [(assertUpdateMsg_run_keeps_state hliteral hrun).2]

open Lean Meta Elab Tactic in
/-- The `M τ` result type `τ` of an expression, if any. -/
def computedResultType? (expression : Expr) : MetaM (Option Expr) := do
  let expressionType ← whnfR (← inferType expression)
  if expressionType.isAppOfArity ``Except 2 then pure (some expressionType.appArg!) else pure none

open Lean Meta Elab Tactic in
/-- The constant to unfold in a children goal: the head of the update, or of the first computation of a chain of
`bindM`, when that computation returns a function or an `Update`. -/
partial def childrenUnfoldTarget? (expression : Expr) : MetaM (Option Name) := do
  let head := expression.getAppFn
  match head.constName? with
  | some ``DamlLF.bindM => childrenUnfoldTarget? (expression.getArg! 2)
  | some name =>
    if name == ``DamlLF.pureM || name.getPrefix == `DamlLF.Ledger ||
        name == ``LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Assert.assertMsg then
      return none
    let resultType ← whnfR (← inferType expression)
    if resultType.getAppFn.constName? == some ``DamlLF.Update then return some name
    match ← computedResultType? expression with
    | some computed =>
      let computed ← whnfR computed
      if computed.isForall || computed.getAppFn.constName? == some ``DamlLF.Update then return some name
      return none
    | none => return none
  | none => return none

open Lean Meta Elab Tactic in
/-- Unfolds the generated definition that blocks the next structural step. -/
elab "unfold_children_head" : tactic => withMainContext do
  let target ← instantiateMVars (← getMainTarget)
  let some subject := target.getAppArgs.back? | throwError "unfold_children_head: no subject"
  let some name ← childrenUnfoldTarget? subject | throwError "unfold_children_head: nothing to unfold"
  evalTactic (← `(tactic| unfold $(mkIdent name):ident))
  evalTactic (← `(tactic| try simp only [bindM_pureM]))

open Lean Meta Elab Tactic in
/-- Case-splits the major premise of a recursor at the head of the goal's subject, then reduces it. -/
elab "cases_children_recursor" : tactic => withMainContext do
  let target ← instantiateMVars (← getMainTarget)
  let some subject := target.getAppArgs.back? | throwError "cases_children_recursor: no subject"
  let some name := subject.getAppFn.constName? | throwError "cases_children_recursor: no constant head"
  let .recInfo recursor ← getConstInfo name | throwError "cases_children_recursor: not a recursor"
  let majorIndex := recursor.numParams + recursor.numMotives + recursor.numMinors + recursor.numIndices
  let some major := subject.getAppArgs[majorIndex]? | throwError "cases_children_recursor: partial application"
  let majorSyntax ← Term.exprToSyntax major
  evalTactic (← `(tactic| generalize $majorSyntax:term = scrutinee at *))
  evalTactic (← `(tactic| cases scrutinee <;> dsimp only))

open Lean Meta in
/-- The generated constant whose unfolding evaluates a computation further. -/
partial def computationHeadConstant? (expression : Expr) : MetaM (Option Name) := do
  let expression := expression.consumeMData
  match expression with
  | .proj _ _ projected => computationHeadConstant? projected
  | _ =>
    let head := expression.getAppFn.consumeMData
    match head with
    | .proj _ _ projected => computationHeadConstant? projected
    | .const ``DamlLF.bindM _ => computationHeadConstant? (expression.getArg! 2)
    | .const ``DamlLF.pureM _ => return none
    | .const name _ =>
      match (← getEnv).getProjectionFnInfo? name with
      | some projection =>
        match expression.getAppArgs[projection.numParams]? with
        | some projected => computationHeadConstant? projected
        | none => return none
      | none => return some name
    | _ => return none

open Lean Meta Elab Tactic in
/-- Evaluates a hypothesis `computation = .ok value`, whose value is a function or an `Update`, until it reads
`pureM result = .ok value`, then substitutes `value`. -/
elab "children_reduce_computed " hypothesisName:ident : tactic => withMainContext do
  let mut remaining := 12
  while remaining > 0 do
    remaining := remaining - 1
    let hypothesis ← withMainContext do getFVarId hypothesisName
    let hypothesisType ← withMainContext do instantiateMVars (← inferType (.fvar hypothesis))
    let some (_, lhs, rhs) := hypothesisType.eq? | throwError "children_reduce_computed: not an equation"
    let some value := rhs.getAppArgs.back? | throwError "children_reduce_computed: no value"
    let valueType ← withMainContext do whnf (← inferType value)
    let valueHead := valueType.getAppFn.constName?.getD .anonymous
    unless valueType.isForall || valueHead == ``DamlLF.Update || (`DamlLF.LFStruct).isPrefixOf valueHead do
      throwError "children_reduce_computed: value is data"
    if lhs.consumeMData.getAppFn.constName? == some ``DamlLF.pureM then
      evalTactic (← `(tactic| (have hvalue := pureM_ok $hypothesisName; subst hvalue)))
      return
    match ← withMainContext do computationHeadConstant? lhs with
    | some name =>
      evalTactic (← `(tactic| simp only [$(mkIdent name):ident, bindM_pureM, DamlLF.defaultFuel] at $hypothesisName:ident))
    | none => evalTactic (← `(tactic| simp only [bindM_pureM] at $hypothesisName:ident))
  throwError "children_reduce_computed: no value"

/-- One structural step of a direct-children proof over generated code. -/
syntax "children_step" : tactic
macro_rules
  | `(tactic| children_step) => `(tactic| first
      | with_reducible exact pure_within | with_reducible exact ofM_within | with_reducible exact fail_within
      | with_reducible exact failM_computed | with_reducible exact failM_named_computed | with_reducible exact assertion_computed
      | with_reducible exact assertion_message_computed
      | with_reducible exact fetchTemplate_within | with_reducible exact fetchInterface_within
      | with_reducible exact getTime_within | with_reducible exact lookupActive_within
      | with_reducible exact authorizers_within | with_reducible exact archive_within
      | with_reducible exact withBodyAuthorizers_within
      | with_reducible refine ofM_join_within ?_
      | with_reducible refine bind_within_after ?_ (fun _ _ => ?_)
      | with_reducible refine pureM_computed ?_
      | unfold_children_head
      | (with_reducible refine bindM_computed (fun _ hcomputed => ?_); try children_reduce_computed hcomputed)
      | with_reducible refine exerciseTemplate_within (fun _ _ => ?_)
      | with_reducible refine exerciseInterfaceChoice_within (fun _ _ _ _ => ?_)
      | with_reducible refine createTemplate_within (fun _ _ _ => ?_)
      | with_reducible refine ite_within ?_ ?_
      | (with_reducible refine foldr_computed ?_ (fun _ _ _ _ hcomputed => ?_) _ <;> try children_reduce_computed hcomputed)
      | assumption
      | split
      | cases_children_recursor
      | simp only [bindM_pureM])

end Refinement.DirectChildren
