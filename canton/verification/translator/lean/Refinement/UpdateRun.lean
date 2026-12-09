import Generated.Ntt.Part004

/-! Run lemmas for the `DamlLF.Update` monad: a successful run of a composite decomposes into successful runs of its parts. -/

namespace Refinement.UpdateRun

open DamlLF

universe u v

@[simp] theorem bindM_pureM {α : Type u} {β : Type v} {value : α} {continuation : α → M β} :
    bindM (pureM value) continuation = continuation value := rfl

theorem bindM_ok {α : Type u} {β : Type v} {computation : M α} {continuation : α → M β} {result : β}
    (hcomputation : bindM computation continuation = .ok result) :
    ∃ intermediate, computation = .ok intermediate ∧ continuation intermediate = .ok result := by
  cases hcases : computation with
  | error failure => rw [hcases] at hcomputation; cases hcomputation
  | ok intermediate => rw [hcases] at hcomputation; exact ⟨intermediate, rfl, hcomputation⟩

theorem pureM_ok {α : Type u} {value result : α} (hcomputation : pureM value = .ok result) : value = result := by
  cases hcomputation
  rfl

theorem bind_ok {α β : Type} {action : Update α} {continuation : α → Update β} {context : UpdateContext}
    {state final : LedgerState} {result : β}
    (hrun : (action >>= continuation) context state = .ok (result, final)) :
    ∃ intermediate middle, action context state = .ok (intermediate, middle) ∧
      continuation intermediate context middle = .ok (result, final) := by
  have unfolded : (action >>= continuation) context state =
      (match action context state with
        | .ok (intermediate, middle) => continuation intermediate context middle
        | .error failure => .error failure) := by
    show (do let (intermediate, middle) ← action context state; continuation intermediate context middle) = _
    cases action context state <;> rfl
  rw [unfolded] at hrun
  split at hrun
  · exact ⟨_, _, by assumption, hrun⟩
  · cases hrun

theorem pure_ok {α : Type} {value result : α} {context : UpdateContext} {state final : LedgerState}
    (hrun : (pure value : Update α) context state = .ok (result, final)) : result = value ∧ final = state := by
  have unfolded : (pure value : Update α) context state = .ok (value, state) := rfl
  rw [unfolded] at hrun
  cases hrun
  exact ⟨rfl, rfl⟩

theorem ofM_ok {α : Type} {computation : M α} {context : UpdateContext} {state final : LedgerState} {result : α}
    (hrun : Ledger.ofM computation context state = .ok (result, final)) : computation = .ok result ∧ final = state := by
  unfold Ledger.ofM at hrun
  cases hcomputation : computation with
  | error failure => rw [hcomputation] at hrun; cases hrun
  | ok value =>
    rw [hcomputation] at hrun
    cases hrun
    exact ⟨rfl, rfl⟩

/-- `ofM computation >>= id`: the generated form of running an `Update` that an `M` computation returns. -/
theorem ofM_join_ok {α : Type} {computation : M (Update α)} {context : UpdateContext} {state final : LedgerState}
    {result : α} (hrun : (Ledger.ofM computation >>= fun update => update) context state = .ok (result, final)) :
    ∃ update, computation = .ok update ∧ update context state = .ok (result, final) := by
  obtain ⟨update, middle, hlifted, hupdate⟩ := bind_ok hrun
  obtain ⟨hcomputation, hmiddle⟩ := ofM_ok hlifted
  subst hmiddle
  exact ⟨update, hcomputation, hupdate⟩

theorem fail_not_ok {α : Type} {failure : DamlError} {context : UpdateContext} {state final : LedgerState} {result : α}
    (hrun : Ledger.fail failure context state = .ok (result, final)) : False := by
  obtain ⟨hcomputation, _⟩ := ofM_ok hrun
  cases hcomputation

theorem logEvent_ok {kind : LoggedEventKind} {context : UpdateContext} {state final : LedgerState} {result : Unit}
    (hrun : Ledger.logEvent kind context state = .ok (result, final)) :
    final = { state with events := state.events ++ [⟨context.depth, kind⟩] } := by
  unfold Ledger.logEvent at hrun
  cases hrun
  rfl

theorem requireAuthorized_ok {what : String} {required : List Party} {context : UpdateContext}
    {state final : LedgerState} {result : Unit}
    (hrun : Ledger.requireAuthorized what required context state = .ok (result, final)) : final = state := by
  unfold Ledger.requireAuthorized at hrun
  obtain ⟨granted, middle, hgranted, hrest⟩ := bind_ok hrun
  have hmiddle : middle = state := by
    unfold Ledger.authorizers at hgranted
    cases hgranted
    rfl
  subst hmiddle
  split at hrest
  · exact (pure_ok hrest).2
  · exact (fail_not_ok hrest).elim

/-- A successful `createStored` logs exactly one `created` event at the current depth. -/
theorem createStored_ok {stored : StoredContract} {context : UpdateContext} {state final : LedgerState}
    {result : Nat} (hrun : Ledger.createStored stored context state = .ok (result, final)) :
    final.events = state.events ++
      [⟨context.depth, .created stored.templateId stored.signatories stored.payload⟩] ∧
    (result, stored) ∈ final.activeContracts := by
  unfold Ledger.createStored at hrun
  split at hrun
  · exact (fail_not_ok hrun).elim
  · obtain ⟨_, authorized, hauthorized, hrest⟩ := bind_ok hrun
    have hauthorizedState := requireAuthorized_ok hauthorized
    subst hauthorizedState
    obtain ⟨_, logged, hlogged, hstore⟩ := bind_ok hrest
    have hloggedState := logEvent_ok hlogged
    subst hloggedState
    cases hstore
    exact ⟨rfl, by simp⟩

/-- A successful `create`: the precondition held, and exactly one `created` event carries the encoded payload. -/
theorem createTemplate_ok {α : Type} [DamlType α] {templateId : String} {precondition : α → M Bool}
    {signatories observers : α → M (List Party)} {payload : α} {context : UpdateContext}
    {state final : LedgerState} {result : ContractId α}
    (hrun : Ledger.createTemplate templateId precondition signatories observers payload context state
      = .ok (result, final)) :
    precondition payload = .ok true ∧
    ∃ signatoryParties encoded, signatories payload = .ok signatoryParties ∧
      DamlType.toValue payload = .ok encoded ∧
      final.events = state.events ++
        [⟨context.depth, .created templateId (Ledger.dedupParties signatoryParties) encoded⟩] := by
  unfold Ledger.createTemplate at hrun
  obtain ⟨holds, afterPrecondition, hprecondition, hbranch⟩ := bind_ok hrun
  obtain ⟨hholds, hstate⟩ := ofM_ok hprecondition
  subst hstate
  clear hrun hprecondition
  cases holds with
  | false =>
    rw [ite_eq_left (by decide)] at hbranch
    exact (fail_not_ok hbranch).elim
  | true =>
    rw [ite_eq_right (by decide)] at hbranch
    dsimp only at hbranch
    refine ⟨hholds, ?_⟩
    obtain ⟨signatoryParties, afterSignatories, hsignatories, hobserve⟩ := bind_ok hbranch
    obtain ⟨hsignatoriesOk, hstate⟩ := ofM_ok hsignatories
    subst hstate
    clear hbranch hsignatories
    obtain ⟨_, afterObservers, hobservers, hencode⟩ := bind_ok hobserve
    obtain ⟨_, hstate⟩ := ofM_ok hobservers
    subst hstate
    clear hobserve hobservers
    obtain ⟨encoded, afterEncoding, hencoding, hcreate⟩ := bind_ok hencode
    obtain ⟨hencodingOk, hstate⟩ := ofM_ok hencoding
    subst hstate
    clear hencode hencoding
    obtain ⟨_, afterStore, hstore, hreturn⟩ := bind_ok hcreate
    obtain ⟨hevents, _⟩ := createStored_ok hstore
    have hfinal := (pure_ok hreturn).2
    subst hfinal
    exact ⟨signatoryParties, encoded, hsignatoriesOk, hencodingOk, hevents⟩

/-- The `assertMsg msg` value the generated code binds before each Daml `assert`. -/
def assertUpdateMsg (msg : String) : M (Bool → M (Update Unit)) :=
  bindM (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Assert.assertMsg Update (fun _ _ => inferInstance)) fun assertion =>
    bindM (assertion LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Assert.«$$fCanAssertUpdate») fun withMessage => withMessage msg

theorem assertUpdateMsg_run_keeps_state {msg : String} {condition : M Bool} {update : Update Unit}
    {context : UpdateContext} {state final : LedgerState} {result : Unit}
    (hcomputation : bindM (assertUpdateMsg msg) (fun assertion => bindM condition assertion) = .ok update)
    (hrun : update context state = .ok (result, final)) : condition = .ok true ∧ final = state := by
  obtain ⟨assertion, hassertion, hbound⟩ := bindM_ok hcomputation
  obtain ⟨holds, hcondition, hupdate⟩ := bindM_ok hbound
  simp [assertUpdateMsg, LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Assert.assertMsg, LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Assert.«$$fCanAssertUpdate», DamlLF.bindM,
    DamlLF.pureM, LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$fActionUpdate», LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$cp1Action»,
    LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$fApplicativeUpdate», DamlLF.defaultFuel, LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$$$sc_$$fApplicativeUpdate_1»,
    LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Assert.«$$cassertFail», LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.«$$cthrow»,
    LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Assert.«$$$$sc_$$cassertFail_1», LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.«$$fHasThrowAssertionFailed»,
    LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.«$$$$sc_$$fHasThrowAssertionFailed_1»] at hassertion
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

end Refinement.UpdateRun
