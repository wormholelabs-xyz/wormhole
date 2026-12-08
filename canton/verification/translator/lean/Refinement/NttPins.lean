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
abbrev GeneratedLedger := Ledger.LockedLedger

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

deriving instance DecidableEq for Bytes.NttManagerAddress

theorem managerAddressEqual_eq (left right : Bytes.NttManagerAddress) :
    bindM (Bytes.«$$c$u003d$u003d3» left) (fun withRight => withRight right) = .ok (decide (left = right)) := by
  obtain ⟨leftText⟩ := left
  obtain ⟨rightText⟩ := right
  by_cases hequal : leftText = rightText <;> simp [Bytes.«$$c$u003d$u003d3», hequal]

abbrev GeneratedInstrumentId := LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId

deriving instance DecidableEq for LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId

theorem instrumentIdEqual_eq (left right : GeneratedInstrumentId) :
    bindM (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.«$$c$u003d$u003d1» left)
      (fun withRight => withRight right) = .ok (decide (left = right)) := by
  obtain ⟨leftAdmin, leftId⟩ := left
  obtain ⟨rightAdmin, rightId⟩ := right
  by_cases hadmin : leftAdmin = rightAdmin
  · by_cases hid : leftId = rightId <;>
      simp [LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.«$$c$u003d$u003d1»,
        equal_party_eq, hadmin, hid]
  · simp [LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.«$$c$u003d$u003d1»,
      equal_party_eq, hadmin, pureM]

/-- Manager.daml:416-420 `resolveLedger`: the run fetched the ledger, with the manager's gg and address. -/
theorem ranOk_resolveLedger {manager : GeneratedManager} {ledgerCid : ContractId GeneratedLedger}
    {ledger : GeneratedLedger}
    (hran : RanOk (Ledger.ofM (bindM (Manager.resolveLedger manager) fun resolve => resolve ledgerCid) >>=
      fun update => update) ledger) :
    FetchedAs ledgerTemplateId ledgerCid.raw ledger ∧ ledger.guardianGovernance = manager.guardianGovernance ∧
      ledger.managerAddress = manager.managerAddress := by
  obtain ⟨context, state, final, hrun⟩ := hran
  obtain ⟨update, hupdate, hupdateRun⟩ := ofM_join_ok hrun
  simp only [Manager.resolveLedger, bindM_pureM] at hupdate
  have hupdateEq := pureM_ok hupdate
  subst hupdateEq
  obtain ⟨fetched, afterFetch, hfetch, hrest⟩ := bind_ok hupdateRun
  obtain ⟨_, afterOwner, howner, hrest⟩ := bind_ok hrest
  obtain ⟨_, afterAdmin, _, hreturn⟩ := bind_ok hrest
  have hresult := (pure_ok hreturn).1
  subst hresult
  have hfetched := ranOk_fetched ⟨context, state, afterFetch, hfetch⟩
  have hfact := ranOk_asserted ⟨context, afterFetch, afterOwner, howner⟩
  simp only [equal_party_eq, managerAddressEqual_eq, bindM_ok_value] at hfact
  split at hfact
  · simp only [decide_eq_true_eq, Except.ok.injEq] at *
    exact ⟨hfetched, by assumption, hfact⟩
  · simp [pureM] at hfact

/-- Manager.daml:146-154 `requireCanonicalFactory gg factory` succeeded in some ledger state. -/
def CanonicalFactoryAccepted (guardianGovernance : Party) (factory : Manager.NttFactory) : Prop :=
  RanOk (Ledger.ofM (bindM (Manager.requireCanonicalFactory guardianGovernance) fun check => check factory) >>=
    fun update => update) ()

theorem ranOk_canonicalFactory {guardianGovernance : Party} {factory : Manager.NttFactory} {result : Unit}
    (hran : RanOk (Ledger.ofM (bindM (Manager.requireCanonicalFactory guardianGovernance) fun check =>
      check factory) >>= fun update => update) result) :
    CanonicalFactoryAccepted guardianGovernance factory := hran

abbrev GeneratedVaa := LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA
abbrev GeneratedReplayNode := LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode
abbrev GeneratedCoreState := LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState
abbrev VerifiedVaa := LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 GeneratedVaa (ContractId GeneratedReplayNode)

/-- Manager.daml:537 `Map.lookup vaa.emitterChain manager.peers`. -/
def lookupPeer (manager : GeneratedManager) (chain : Int) : M (Option Manager.Peer) :=
  bindM Manager.«$$$$sc_verifyInboundTransfer_2» fun lookup => bindM (lookup chain) fun withPeers =>
    withPeers manager.peers

/-- Manager.daml:533-541: the run verified and consumed the VAA on `coreStateCid`, and the VAA emitter is the
transceiver of the configured peer of its source chain. -/
def InboundFromConfiguredPeer (manager : GeneratedManager) (coreStateCid : ContractId GeneratedCoreState)
    (replayNodeCid : ContractId GeneratedReplayNode)
    (vaaBytes : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa) : Prop :=
  ∃ verified : VerifiedVaa,
    RanOk (Ledger.ofM (bindM (Manager.«$$$$sc_verifyAndConsumeManagerGovernanceVaa_1» coreStateCid) fun consume =>
      consume (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA.mk vaaBytes
        manager.namespace replayNodeCid)) >>= fun update => update) verified ∧
    ∃ peer : Manager.Peer, lookupPeer manager verified._1.emitterChain = .ok (some peer) ∧
      verified._1.emitterAddress = peer.transceiverAddress

deriving instance DecidableEq for LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress

theorem emitterAddressEqual_eq (left right : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress) :
    bindM (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$c$u003d$u003d6» left)
      (fun withRight => withRight right) = .ok (decide (left = right)) := by
  obtain ⟨leftText⟩ := left
  obtain ⟨rightText⟩ := right
  by_cases hequal : leftText = rightText <;>
    simp [LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$c$u003d$u003d6», hequal]

/-- Manager.daml:522-546 `verifyInboundTransfer`: its success implies `InboundFromConfiguredPeer`. -/
theorem ranOk_verifyInboundTransfer {manager : GeneratedManager} {executor : Party}
    {coreStateCid : ContractId GeneratedCoreState} {replayNodeCid : ContractId GeneratedReplayNode}
    {vaaBytes : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa} {recipient : Party}
    {nativeTransfer : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NativeTokenTransfer}
    (hran : RanOk (Ledger.ofM (bindM (bindM (bindM (bindM (bindM (Manager.verifyInboundTransfer manager)
      fun withExecutor => withExecutor executor) fun withCoreState => withCoreState coreStateCid)
      fun withReplayNode => withReplayNode replayNodeCid) fun withVaa => withVaa vaaBytes)
      fun withRecipient => withRecipient recipient) >>= fun update => update) nativeTransfer) :
    InboundFromConfiguredPeer manager coreStateCid replayNodeCid vaaBytes := by
  obtain ⟨context, state, final, hrun⟩ := hran
  obtain ⟨update, hupdate, hupdateRun⟩ := ofM_join_ok hrun
  simp only [Manager.verifyInboundTransfer, bindM_pureM] at hupdate
  have hupdateEq := pureM_ok hupdate
  subst hupdateEq
  obtain ⟨_, afterCheck, _, hrest⟩ := bind_ok hupdateRun
  obtain ⟨_, afterPin, _, hrest⟩ := bind_ok hrest
  obtain ⟨verified, afterConsume, hconsume, hrest⟩ := bind_ok hrest
  obtain ⟨peerUpdate, hpeerUpdate, hpeerRun⟩ := ofM_join_ok hrest
  obtain ⟨peer, hpeer, hpeerUpdateEq⟩ := bindM_ok hpeerUpdate
  have hpeerUpdateValue := pureM_ok hpeerUpdateEq
  subst hpeerUpdateValue
  obtain ⟨_, afterEmitter, hemitter, _⟩ := bind_ok hpeerRun
  have hcondition := ranOk_asserted ⟨context, afterConsume, afterEmitter, hemitter⟩
  simp only [emitterAddressEqual_eq, Except.ok.injEq, decide_eq_true_eq] at hcondition
  simp only [DA.Optional.fromSomeNote, bindM_pureM] at hpeer
  obtain ⟨_, _, hlookup⟩ := bindM_ok hpeer
  obtain ⟨optionalPeer, hoptional, hselect⟩ := bindM_ok hlookup
  refine ⟨verified, ⟨context, afterPin, afterConsume, hconsume⟩, peer, ?_, hcondition⟩
  cases optionalPeer with
  | none => simp [LF_daml_prim_0_0_0_c83d3218.GHC.Err.error] at hselect
  | some found =>
    simp only [pureM, Except.ok.injEq] at hselect
    subst hselect
    exact hoptional

open Lean Meta Elab Tactic in
/-- Adds the plain form of every `RanOk` fact of a fetch or an assertion: `FetchedAs` or `condition = .ok true`. -/
elab "harvest_facts" : tactic => withMainContext do
  for declaration in (← getLCtx) do
    if declaration.isImplementationDetail then continue
    let factType ← instantiateMVars declaration.type
    unless factType.isAppOf ``RanOk do continue
    let mentions (name : Name) := (factType.find? (·.isConstOf name)).isSome
    let extractors :=
      if mentions ``Manager.resolveLedger then [``ranOk_resolveLedger]
      else if mentions ``Manager.verifyInboundTransfer then [``ranOk_verifyInboundTransfer]
      else if mentions ``Manager.requireCanonicalFactory then [``ranOk_canonicalFactory]
      else [``ranOk_fetched, ``ranOk_asserted]
    for extractor in extractors do
      let extracted ← tryCatchRuntimeEx
        (withCurrHeartbeats <| withTheReader Core.Context (fun context => { context with maxHeartbeats := 20000000 })
          do
            let proof ← mkAppM extractor #[declaration.toExpr]
            let (_, goal) ← (← (← getMainGoal).assert `hfact (← inferType proof) proof).intro1P
            replaceMainGoal [← goal.casesAnd]
            pure true)
        (fun _ => pure false)
      if extracted then break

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

open Lean Meta Elab Tactic in
/-- Names `h` the latest hypothesis whose type mentions the constant `c`. -/
elab "name_hypothesis_mentioning " hypothesisName:ident c:ident : tactic => withMainContext do
  let constant ← realizeGlobalConstNoOverloadWithInfo c
  for declaration in (← getLCtx).decls.toList.reverse.filterMap id do
    if declaration.isImplementationDetail then continue
    if ((← instantiateMVars declaration.type).find? (·.isConstOf constant)).isSome then
      replaceMainGoal [← (← getMainGoal).rename declaration.fvarId hypothesisName.getId]
      return
  throwError "name_hypothesis_mentioning: no hypothesis mentions {constant}"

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

/-- The LockedLedger choices (Ledger.daml). -/
def ledgerChoiceNames : List String := ["Credit", "Debit", "SetCustodyHoldings", "RecordConsolidation", "SetAdmin"]

/-- `managerWritesLedger` (Manager.daml:416-420): a LockedLedger choice only on a ledger the run resolved, with the
manager's gg and address. -/
def WritesOwnLedger (manager : GeneratedManager) : LoggedEventKind → Prop
  | .exercised templateId choiceName _ _ target _ _ =>
      templateId = ledgerTemplateId → choiceName ∈ ledgerChoiceNames →
        ∃ ledger : GeneratedLedger, FetchedAs ledgerTemplateId target ledger ∧
          ledger.guardianGovernance = manager.guardianGovernance ∧ ledger.managerAddress = manager.managerAddress
  | .created _ _ _ => True

theorem transfer_writes_own_ledger (self : ContractId GeneratedManager) (this : GeneratedManager)
    (arg : Manager.Transfer) :
    ComputedChildrenWithin (WritesOwnLedger this)
      (managerChoiceAction Manager.NttManager.«$choice_Transfer».body self this arg) := by
  unfold managerChoiceAction Manager.NttManager.«$choice_Transfer».body
  simp only [bindM_pureM]
  repeat' children_step
  all_goals try (simp [WritesOwnLedger, ledgerTemplateId, ledgerChoiceNames]; done)
  all_goals
    simp only [WritesOwnLedger]
    intro _ _
    harvest_facts
    refine ⟨_, by assumption, by assumption, by assumption⟩

theorem release_writes_own_ledger (self : ContractId GeneratedManager) (this : GeneratedManager)
    (arg : Manager.Release) :
    ComputedChildrenWithin (WritesOwnLedger this)
      (managerChoiceAction Manager.NttManager.«$choice_Release».body self this arg) := by
  unfold managerChoiceAction Manager.NttManager.«$choice_Release».body
  simp only [bindM_pureM]
  repeat' children_step
  all_goals try (simp [WritesOwnLedger, ledgerTemplateId, ledgerChoiceNames]; done)
  all_goals
    simp only [WritesOwnLedger]
    intro _ _
    harvest_facts
    refine ⟨_, by assumption, by assumption, by assumption⟩

theorem consolidateCustody_writes_own_ledger (self : ContractId GeneratedManager) (this : GeneratedManager)
    (arg : Manager.ConsolidateCustody) :
    ComputedChildrenWithin (WritesOwnLedger this)
      (managerChoiceAction Manager.NttManager.«$choice_ConsolidateCustody».body self this arg) := by
  unfold managerChoiceAction Manager.NttManager.«$choice_ConsolidateCustody».body
  simp only [bindM_pureM]
  repeat' children_step
  all_goals try (simp [WritesOwnLedger, ledgerTemplateId, ledgerChoiceNames]; done)
  all_goals
    simp only [WritesOwnLedger]
    intro _ _
    harvest_facts
    refine ⟨_, by assumption, by assumption, by assumption⟩

theorem topUpCustody_writes_own_ledger (self : ContractId GeneratedManager) (this : GeneratedManager)
    (arg : Manager.TopUpCustody) :
    ComputedChildrenWithin (WritesOwnLedger this)
      (managerChoiceAction Manager.NttManager.«$choice_TopUpCustody».body self this arg) := by
  unfold managerChoiceAction Manager.NttManager.«$choice_TopUpCustody».body
  simp only [bindM_pureM]
  repeat' children_step
  all_goals try (simp [WritesOwnLedger, ledgerTemplateId, ledgerChoiceNames]; done)
  all_goals
    simp only [WritesOwnLedger]
    intro _ _
    harvest_facts
    refine ⟨_, by assumption, by assumption, by assumption⟩

theorem replaceCustodyByDonation_writes_own_ledger (self : ContractId GeneratedManager) (this : GeneratedManager)
    (arg : Manager.ReplaceCustodyByDonation) :
    ComputedChildrenWithin (WritesOwnLedger this)
      (managerChoiceAction Manager.NttManager.«$choice_ReplaceCustodyByDonation».body self this arg) := by
  unfold managerChoiceAction Manager.NttManager.«$choice_ReplaceCustodyByDonation».body
  simp only [bindM_pureM]
  repeat' children_step
  all_goals try (simp [WritesOwnLedger, ledgerTemplateId, ledgerChoiceNames]; done)
  all_goals
    simp only [WritesOwnLedger]
    intro _ _
    harvest_facts
    refine ⟨_, by assumption, by assumption, by assumption⟩

theorem replaceCustodyHoldings_writes_own_ledger (self : ContractId GeneratedManager) (this : GeneratedManager)
    (arg : Manager.ReplaceCustodyHoldings) :
    ComputedChildrenWithin (WritesOwnLedger this)
      (managerChoiceAction Manager.NttManager.«$choice_ReplaceCustodyHoldings».body self this arg) := by
  unfold managerChoiceAction Manager.NttManager.«$choice_ReplaceCustodyHoldings».body
  simp only [bindM_pureM]
  repeat' children_step
  all_goals try (simp [WritesOwnLedger, ledgerTemplateId, ledgerChoiceNames]; done)
  all_goals
    simp only [WritesOwnLedger]
    intro _ _
    harvest_facts
    refine ⟨_, by assumption, by assumption, by assumption⟩

theorem adoptCustodyHoldings_writes_own_ledger (self : ContractId GeneratedManager) (this : GeneratedManager)
    (arg : Manager.AdoptCustodyHoldings) :
    ComputedChildrenWithin (WritesOwnLedger this)
      (managerChoiceAction Manager.NttManager.«$choice_AdoptCustodyHoldings».body self this arg) := by
  unfold managerChoiceAction Manager.NttManager.«$choice_AdoptCustodyHoldings».body
  simp only [bindM_pureM]
  repeat' children_step
  all_goals try (simp [WritesOwnLedger, ledgerTemplateId, ledgerChoiceNames]; done)
  all_goals
    simp only [WritesOwnLedger]
    intro _ _
    harvest_facts
    refine ⟨_, by assumption, by assumption, by assumption⟩

abbrev GeneratedPreapproval := Deposit.DepositPreapproval

/-- `managerDeposits` (Manager.daml:1270-1274): Deposit only on a pre-approval the run fetched, for the recipient and
the manager's instrument. -/
def DepositsOnOwnInstrument (manager : GeneratedManager) (recipient : Party) : LoggedEventKind → Prop
  | .exercised templateId choiceName _ _ target _ _ =>
      templateId = preapprovalTemplateId → choiceName = "Deposit" →
        ∃ preapproval : GeneratedPreapproval, FetchedAs preapprovalTemplateId target preapproval ∧
          preapproval.owner = recipient ∧ preapproval.instrumentId = manager.instrumentId
  | .created _ _ _ => True

theorem mint_deposits_on_own_instrument (self : ContractId GeneratedManager) (this : GeneratedManager)
    (arg : Manager.Mint) :
    ComputedChildrenWithin (DepositsOnOwnInstrument this arg.recipient)
      (managerChoiceAction Manager.NttManager.«$choice_Mint».body self this arg) := by
  unfold managerChoiceAction Manager.NttManager.«$choice_Mint».body
  simp only [bindM_pureM]
  repeat' children_step
  all_goals try (simp [DepositsOnOwnInstrument, preapprovalTemplateId]; done)
  all_goals
    simp only [DepositsOnOwnInstrument]
    intro _ _
    harvest_facts
    refine ⟨_, by assumption, ?_, ?_⟩
    · simp only [equal_party_eq, Except.ok.injEq, decide_eq_true_eq] at *
      assumption
    · simp only [instrumentIdEqual_eq, Except.ok.injEq, decide_eq_true_eq] at *
      assumption

/-- `managerRotatesFactory` (Manager.daml:935): every created NttManager has a factory that
`requireCanonicalFactory` accepted for the manager's gg. -/
def CommitsCanonicalFactory (manager : GeneratedManager) : LoggedEventKind → Prop
  | .created templateId _ payload =>
      templateId = managerTemplateId →
        ∃ successor : GeneratedManager, DamlType.toValue successor = .ok payload ∧
          CanonicalFactoryAccepted manager.guardianGovernance successor.factory
  | .exercised _ _ _ _ _ _ _ => True

theorem setFactoryByVaa_commits_canonical_factory (self : ContractId GeneratedManager) (this : GeneratedManager)
    (arg : Manager.SetFactoryByVaa) :
    ComputedChildrenWithin (CommitsCanonicalFactory this)
      (managerChoiceAction Manager.NttManager.«$choice_SetFactoryByVaa».body self this arg) := by
  simp only [managerChoiceAction, Manager.NttManager.«$choice_SetFactoryByVaa».body, Manager.«$$$$sc_NttManager_80»,
    bindM_pureM]
  repeat' children_step
  all_goals try (simp [CommitsCanonicalFactory]; done)
  all_goals
    simp only [CommitsCanonicalFactory]
    intro _
    harvest_facts
    name_hypothesis_mentioning hcomputed Manager.nextConfigurationOf
    name_hypothesis_mentioning hpayload DamlType.toValue
    obtain ⟨_, _, hrecord⟩ := bindM_ok hcomputed
    have hsuccessor := pureM_ok hrecord
    subst hsuccessor
    exact ⟨_, hpayload, hfact⟩

abbrev GeneratedTransferFactoryTransfer :=
  LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactory_Transfer

theorem notEqual_party_eq (fuel : Nat) (left right : Party) :
    bindM (DA.Internal.LF.«$$c$u002f$u003d» (fuel + 2)) (fun notEqual => bindM (notEqual left) fun withRight =>
      withRight right) = .ok (!decide (left = right)) := by
  simp only [DA.Internal.LF.«$$c$u002f$u003d», DA.Internal.LF.«$$fEqParty»,
    LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$dm$u002f$u003d», bindM_pureM, equal_party_eq, bindM_ok_value]
  by_cases hequal : left = right <;> simp [hequal, LF_daml_prim_0_0_0_c83d3218.GHC.Classes.not]

theorem notEqual_party_default (left right : Party) :
    bindM (DA.Internal.LF.«$$c$u002f$u003d» defaultFuel) (fun notEqual => bindM (notEqual left) fun withRight =>
      withRight right) = .ok (!decide (left = right)) :=
  notEqual_party_eq 999998 left right

/-- The TransferFactory_Transfer controller is the transfer's sender. -/
theorem transferFactoryTransfer_controllers {interfaceValue : InterfaceValue}
    {argument : GeneratedTransferFactoryTransfer} {controllerParties : List Party}
    (hcontrollers : bindM (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactory.«$choice_TransferFactory_Transfer».controllers
      interfaceValue) (fun controllersOf => controllersOf argument) = .ok controllerParties) :
    controllerParties = [argument.transfer.sender] := by
  simp [LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactory.«$choice_TransferFactory_Transfer».controllers,
    LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Template.Functions.toParties,
    LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Template.Functions.«$$fIsPartiesParty»,
    LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Template.Functions.«$$ctoParties»] at hcontrollers
  exact hcontrollers.symm

open Lean Meta Elab Tactic in
/-- The head constant of the left side of a hypothesis `lhs = rhs`, after beta reduction. -/
def equationLeftHead? (hypothesisName : Name) : TacticM (Option Name) := withMainContext do
  let some declaration := (← getLCtx).findFromUserName? hypothesisName | return none
  let some (_, lhs, _) := (← instantiateMVars declaration.type).eq? | return none
  return lhs.headBeta.getAppFn.constName?

open Lean Meta Elab Tactic in
/-- Splits `h : bindM computation continuation = .ok result` into its syntactic steps, at most 64 of them, and
substitutes each `pureM value = .ok result` whose result is a local. Generated definitions stay folded. -/
elab "peel_ok " hypothesisName:ident : tactic => do
  let mut pending : List Name := [hypothesisName.getId]
  let mut remaining := 64
  while remaining > 0 do
    remaining := remaining - 1
    match pending with
    | [] => return
    | current :: rest =>
      pending := rest
      let currentIdent := mkIdent current
      match ← equationLeftHead? current with
      | some ``DamlLF.bindM =>
        let firstName ← mkFreshUserName `hpeel
        let secondName ← mkFreshUserName `hpeel
        evalTactic (← `(tactic| obtain ⟨_, $(mkIdent firstName):ident, $(mkIdent secondName):ident⟩ :=
          bindM_ok $currentIdent))
        evalTactic (← `(tactic| try simp only [] at $(mkIdent secondName):ident))
        pending := secondName :: firstName :: pending
      | some ``DamlLF.pureM =>
        try evalTactic (← `(tactic| (have hvalue := pureM_ok $currentIdent; subst hvalue)))
        catch _ => pure ()
      | _ => pure ()

/-- `managerSpendsReserve` and `managerTakesDeposit` (Cip56.daml:109): a TransferFactory_Transfer child never has
the manager's gg among its controllers. -/
def TransferSenderIsNotGuardianGovernance (manager : GeneratedManager) : LoggedEventKind → Prop
  | .exercised _ choiceName _ controllers _ _ _ =>
      choiceName = "TransferFactory_Transfer" → manager.guardianGovernance ∉ controllers
  | .created _ _ _ => True

theorem release_transfer_sender_is_not_guardianGovernance (self : ContractId GeneratedManager)
    (this : GeneratedManager) (arg : Manager.Release) :
    ComputedChildrenWithin (TransferSenderIsNotGuardianGovernance this)
      (managerChoiceAction Manager.NttManager.«$choice_Release».body self this arg) := by
  unfold managerChoiceAction Manager.NttManager.«$choice_Release».body
  simp only [bindM_pureM]
  repeat' children_step
  all_goals try (simp [TransferSenderIsNotGuardianGovernance]; done)
  all_goals
    simp only [TransferSenderIsNotGuardianGovernance]
    intro _
    harvest_facts
    name_hypothesis_mentioning hcontrollers LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactory.«$choice_TransferFactory_Transfer».controllers
    obtain ⟨_, hcontrollers⟩ := hcontrollers
    rw [transferFactoryTransfer_controllers hcontrollers]
    name_hypothesis_mentioning hargument Cip56.transferValidity
    peel_ok hargument
    name_hypothesis_mentioning hsender DA.Internal.LF.«$$c$u002f$u003d»
    simp only [notEqual_party_default, Except.ok.injEq, Bool.not_eq_true', decide_eq_false_iff_not] at hsender
    simp only [List.mem_singleton]
    exact fun hequal => hsender hequal.symm

theorem transfer_transfer_sender_is_not_guardianGovernance (self : ContractId GeneratedManager)
    (this : GeneratedManager) (arg : Manager.Transfer) :
    ComputedChildrenWithin (TransferSenderIsNotGuardianGovernance this)
      (managerChoiceAction Manager.NttManager.«$choice_Transfer».body self this arg) := by
  unfold managerChoiceAction Manager.NttManager.«$choice_Transfer».body
  simp only [bindM_pureM]
  repeat' children_step
  all_goals try (simp [TransferSenderIsNotGuardianGovernance]; done)
  all_goals
    simp only [TransferSenderIsNotGuardianGovernance]
    intro _
    harvest_facts
    name_hypothesis_mentioning hcontrollers LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactory.«$choice_TransferFactory_Transfer».controllers
    obtain ⟨_, hcontrollers⟩ := hcontrollers
    rw [transferFactoryTransfer_controllers hcontrollers]
    name_hypothesis_mentioning hargument Cip56.transferValidity
    peel_ok hargument
    name_hypothesis_mentioning hsender DA.Internal.LF.«$$c$u002f$u003d»
    simp only [notEqual_party_default, Except.ok.injEq, Bool.not_eq_true', decide_eq_false_iff_not] at hsender
    simp only [List.mem_singleton]
    exact fun hequal => hsender hequal.symm

theorem consolidateCustody_transfer_sender_is_not_guardianGovernance (self : ContractId GeneratedManager)
    (this : GeneratedManager) (arg : Manager.ConsolidateCustody) :
    ComputedChildrenWithin (TransferSenderIsNotGuardianGovernance this)
      (managerChoiceAction Manager.NttManager.«$choice_ConsolidateCustody».body self this arg) := by
  unfold managerChoiceAction Manager.NttManager.«$choice_ConsolidateCustody».body
  simp only [bindM_pureM]
  repeat' children_step
  all_goals try (simp [TransferSenderIsNotGuardianGovernance]; done)
  all_goals
    simp only [TransferSenderIsNotGuardianGovernance]
    intro _
    harvest_facts
    name_hypothesis_mentioning hcontrollers LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactory.«$choice_TransferFactory_Transfer».controllers
    obtain ⟨_, hcontrollers⟩ := hcontrollers
    rw [transferFactoryTransfer_controllers hcontrollers]
    name_hypothesis_mentioning hargument Cip56.transferValidity
    peel_ok hargument
    name_hypothesis_mentioning hsender DA.Internal.LF.«$$c$u002f$u003d»
    simp only [notEqual_party_default, Except.ok.injEq, Bool.not_eq_true', decide_eq_false_iff_not] at hsender
    simp only [List.mem_singleton]
    exact fun hequal => hsender hequal.symm

theorem topUpCustody_transfer_sender_is_not_guardianGovernance (self : ContractId GeneratedManager)
    (this : GeneratedManager) (arg : Manager.TopUpCustody) :
    ComputedChildrenWithin (TransferSenderIsNotGuardianGovernance this)
      (managerChoiceAction Manager.NttManager.«$choice_TopUpCustody».body self this arg) := by
  unfold managerChoiceAction Manager.NttManager.«$choice_TopUpCustody».body
  simp only [bindM_pureM]
  repeat' children_step
  all_goals try (simp [TransferSenderIsNotGuardianGovernance]; done)
  all_goals
    simp only [TransferSenderIsNotGuardianGovernance]
    intro _
    harvest_facts
    name_hypothesis_mentioning hcontrollers LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactory.«$choice_TransferFactory_Transfer».controllers
    obtain ⟨_, hcontrollers⟩ := hcontrollers
    rw [transferFactoryTransfer_controllers hcontrollers]
    name_hypothesis_mentioning hargument Cip56.transferValidity
    peel_ok hargument
    name_hypothesis_mentioning hsender DA.Internal.LF.«$$c$u002f$u003d»
    simp only [notEqual_party_default, Except.ok.injEq, Bool.not_eq_true', decide_eq_false_iff_not] at hsender
    simp only [List.mem_singleton]
    exact fun hequal => hsender hequal.symm

theorem replaceCustodyByDonation_transfer_sender_is_not_guardianGovernance (self : ContractId GeneratedManager)
    (this : GeneratedManager) (arg : Manager.ReplaceCustodyByDonation) :
    ComputedChildrenWithin (TransferSenderIsNotGuardianGovernance this)
      (managerChoiceAction Manager.NttManager.«$choice_ReplaceCustodyByDonation».body self this arg) := by
  unfold managerChoiceAction Manager.NttManager.«$choice_ReplaceCustodyByDonation».body
  simp only [bindM_pureM]
  repeat' children_step
  all_goals try (simp [TransferSenderIsNotGuardianGovernance]; done)
  all_goals
    simp only [TransferSenderIsNotGuardianGovernance]
    intro _
    harvest_facts
    name_hypothesis_mentioning hcontrollers LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactory.«$choice_TransferFactory_Transfer».controllers
    obtain ⟨_, hcontrollers⟩ := hcontrollers
    rw [transferFactoryTransfer_controllers hcontrollers]
    name_hypothesis_mentioning hargument Cip56.transferValidity
    peel_ok hargument
    name_hypothesis_mentioning hsender DA.Internal.LF.«$$c$u002f$u003d»
    simp only [notEqual_party_default, Except.ok.injEq, Bool.not_eq_true', decide_eq_false_iff_not] at hsender
    simp only [List.mem_singleton]
    exact fun hequal => hsender hequal.symm

theorem replaceCustodyHoldings_transfer_sender_is_not_guardianGovernance (self : ContractId GeneratedManager)
    (this : GeneratedManager) (arg : Manager.ReplaceCustodyHoldings) :
    ComputedChildrenWithin (TransferSenderIsNotGuardianGovernance this)
      (managerChoiceAction Manager.NttManager.«$choice_ReplaceCustodyHoldings».body self this arg) := by
  unfold managerChoiceAction Manager.NttManager.«$choice_ReplaceCustodyHoldings».body
  simp only [bindM_pureM]
  repeat' children_step
  all_goals try (simp [TransferSenderIsNotGuardianGovernance]; done)
  all_goals
    simp only [TransferSenderIsNotGuardianGovernance]
    intro _
    harvest_facts
    name_hypothesis_mentioning hcontrollers LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactory.«$choice_TransferFactory_Transfer».controllers
    obtain ⟨_, hcontrollers⟩ := hcontrollers
    rw [transferFactoryTransfer_controllers hcontrollers]
    name_hypothesis_mentioning hargument Cip56.transferValidity
    peel_ok hargument
    name_hypothesis_mentioning hsender DA.Internal.LF.«$$c$u002f$u003d»
    simp only [notEqual_party_default, Except.ok.injEq, Bool.not_eq_true', decide_eq_false_iff_not] at hsender
    simp only [List.mem_singleton]
    exact fun hequal => hsender hequal.symm

theorem adoptCustodyHoldings_transfer_sender_is_not_guardianGovernance (self : ContractId GeneratedManager)
    (this : GeneratedManager) (arg : Manager.AdoptCustodyHoldings) :
    ComputedChildrenWithin (TransferSenderIsNotGuardianGovernance this)
      (managerChoiceAction Manager.NttManager.«$choice_AdoptCustodyHoldings».body self this arg) := by
  unfold managerChoiceAction Manager.NttManager.«$choice_AdoptCustodyHoldings».body
  simp only [bindM_pureM]
  repeat' children_step
  all_goals try (simp [TransferSenderIsNotGuardianGovernance]; done)
  all_goals
    simp only [TransferSenderIsNotGuardianGovernance]
    intro _
    harvest_facts
    name_hypothesis_mentioning hcontrollers LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactory.«$choice_TransferFactory_Transfer».controllers
    obtain ⟨_, hcontrollers⟩ := hcontrollers
    rw [transferFactoryTransfer_controllers hcontrollers]
    name_hypothesis_mentioning hargument Cip56.transferValidity
    peel_ok hargument
    name_hypothesis_mentioning hsender DA.Internal.LF.«$$c$u002f$u003d»
    simp only [notEqual_party_default, Except.ok.injEq, Bool.not_eq_true', decide_eq_false_iff_not] at hsender
    simp only [List.mem_singleton]
    exact fun hequal => hsender hequal.symm

theorem transferAdmin_transfer_sender_is_not_guardianGovernance (self : ContractId GeneratedManager)
    (this : GeneratedManager) (arg : Manager.TransferAdmin) :
    ComputedChildrenWithin (TransferSenderIsNotGuardianGovernance this)
      (managerChoiceAction Manager.NttManager.«$choice_TransferAdmin».body self this arg) := by
  unfold managerChoiceAction Manager.NttManager.«$choice_TransferAdmin».body
  simp only [bindM_pureM]
  repeat' children_step
  all_goals try (simp [TransferSenderIsNotGuardianGovernance]; done)
  all_goals
    simp only [TransferSenderIsNotGuardianGovernance]
    intro _
    harvest_facts
    name_hypothesis_mentioning hcontrollers LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactory.«$choice_TransferFactory_Transfer».controllers
    obtain ⟨_, hcontrollers⟩ := hcontrollers
    rw [transferFactoryTransfer_controllers hcontrollers]
    name_hypothesis_mentioning hargument Cip56.transferValidity
    peel_ok hargument
    name_hypothesis_mentioning hsender DA.Internal.LF.«$$c$u002f$u003d»
    simp only [notEqual_party_default, Except.ok.injEq, Bool.not_eq_true', decide_eq_false_iff_not] at hsender
    simp only [List.mem_singleton]
    exact fun hequal => hsender hequal.symm

/-- Manager.daml:540: every direct child other than a CoreState read or VAA consumption comes after the check
that the VAA emitter is the configured peer transceiver. -/
def PaysOutOnlyFromConfiguredPeer (manager : GeneratedManager) (coreStateCid : ContractId GeneratedCoreState)
    (replayNodeCid : ContractId GeneratedReplayNode)
    (vaaBytes : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa) : LoggedEventKind → Prop
  | .exercised templateId _ _ _ _ _ _ =>
      templateId = coreStateTemplateId ∨ InboundFromConfiguredPeer manager coreStateCid replayNodeCid vaaBytes
  | .created _ _ _ => InboundFromConfiguredPeer manager coreStateCid replayNodeCid vaaBytes

theorem release_pays_out_only_from_configured_peer (self : ContractId GeneratedManager) (this : GeneratedManager)
    (arg : Manager.Release) :
    ComputedChildrenWithin (PaysOutOnlyFromConfiguredPeer this arg.coreStateCid arg.replayNodeCid arg.vaaBytes)
      (managerChoiceAction Manager.NttManager.«$choice_Release».body self this arg) := by
  unfold managerChoiceAction Manager.NttManager.«$choice_Release».body
  simp only [bindM_pureM]
  repeat' children_step
  all_goals try (simp [PaysOutOnlyFromConfiguredPeer, coreStateTemplateId]; done)
  all_goals
    simp only [PaysOutOnlyFromConfiguredPeer]
    try right
    harvest_facts
    assumption

theorem mint_pays_out_only_from_configured_peer (self : ContractId GeneratedManager) (this : GeneratedManager)
    (arg : Manager.Mint) :
    ComputedChildrenWithin (PaysOutOnlyFromConfiguredPeer this arg.coreStateCid arg.replayNodeCid arg.vaaBytes)
      (managerChoiceAction Manager.NttManager.«$choice_Mint».body self this arg) := by
  unfold managerChoiceAction Manager.NttManager.«$choice_Mint».body
  simp only [bindM_pureM]
  repeat' children_step
  all_goals try (simp [PaysOutOnlyFromConfiguredPeer, coreStateTemplateId]; done)
  all_goals
    simp only [PaysOutOnlyFromConfiguredPeer]
    try right
    harvest_facts
    assumption

theorem reserveCustodianFor_eq (parties : Manager.ReserveCustodyParties) :
    Manager.reserveCustodianFor parties =
      .ok (if parties.admin = parties.guardianGovernance then parties.nttCustody else parties.admin) := by
  by_cases hadmin : parties.admin = parties.guardianGovernance <;>
    simp [Manager.reserveCustodianFor, equal_party_eq, hadmin, pureM]

/-- `managerTransfersAdmin` (Manager.daml:770-772): the created NttManager is the same deployment with the new
admin, the reserve custodian for the new admin, and the same factory. -/
def TransfersAdminTo (manager : GeneratedManager) (newAdmin : Party) : LoggedEventKind → Prop
  | .created templateId _ payload =>
      templateId = managerTemplateId →
        ∃ successor : GeneratedManager, DamlType.toValue successor = .ok payload ∧
          KeepsDeployment successor manager ∧ successor.admin = newAdmin ∧
          successor.reserveCustodian =
            (if newAdmin = manager.guardianGovernance then manager.nttCustody else newAdmin) ∧
          successor.factory = manager.factory
  | .exercised _ _ _ _ _ _ _ => True

theorem transferAdmin_creates_successor (self : ContractId GeneratedManager) (this : GeneratedManager)
    (arg : Manager.TransferAdmin) :
    ComputedChildrenWithin (TransfersAdminTo this arg.newAdmin)
      (managerChoiceAction Manager.NttManager.«$choice_TransferAdmin».body self this arg) := by
  unfold managerChoiceAction Manager.NttManager.«$choice_TransferAdmin».body
  simp only [bindM_pureM]
  repeat' children_step
  all_goals try (simp [TransfersAdminTo]; done)
  all_goals
    simp only [TransfersAdminTo]
    intro _
    name_hypothesis_mentioning hcustodian Manager.reserveCustodianFor
    name_hypothesis_mentioning hcomputed Manager.nextConfigurationOf
    name_hypothesis_mentioning hpayload DamlType.toValue
    rw [reserveCustodianFor_eq, Except.ok.injEq] at hcustodian
    subst hcustodian
    obtain ⟨_, hbase, hrest⟩ := bindM_ok hcomputed
    obtain ⟨_, hnext, hrecord⟩ := bindM_ok hbase
    have hbaseEq := pureM_ok hrecord
    subst hbaseEq
    have hsuccessorEq := pureM_ok hrest
    subst hsuccessorEq
    obtain ⟨hkeeps, _, _, hfactory⟩ := nextConfigurationOf_keeps hnext
    exact ⟨_, hpayload, hkeeps, rfl, rfl, hfactory⟩

abbrev GeneratedGovernance := Governance.NttGovernance

theorem addInt64_ok {left right sum : Int} (hsum : Builtin.addInt64 left right = .ok sum) : sum = left + right := by
  unfold Builtin.addInt64 Builtin.checkInt64 at hsum
  split at hsum
  · cases hsum
    rfl
  · cases hsum

/-- Governance.daml:122,222,331,351: the created NttManager, LockedLedger and successor root keep the root's gg and
custody party; the manager takes the root's next id. Governance.daml:297-300,361: TransceiverInit only on an
emitter the run fetched with the root's gg as owner and gg. -/
def RegistersUnderOwnRoot (governance : GeneratedGovernance) : LoggedEventKind → Prop
  | .created templateId _ payload =>
      (templateId = managerTemplateId →
        ∃ manager : GeneratedManager, DamlType.toValue manager = .ok payload ∧
          manager.guardianGovernance = governance.guardianGovernance ∧ manager.nttCustody = governance.nttCustody ∧
          manager.managerId = governance.nextId ∧ manager.configEpoch = 0 ∧ manager.pendingAdmin = none) ∧
      (templateId = ledgerTemplateId →
        ∃ ledger : GeneratedLedger, DamlType.toValue ledger = .ok payload ∧
          ledger.guardianGovernance = governance.guardianGovernance) ∧
      (templateId = governanceTemplateId →
        ∃ successor : GeneratedGovernance, DamlType.toValue successor = .ok payload ∧
          successor.guardianGovernance = governance.guardianGovernance ∧
          successor.nttCustody = governance.nttCustody ∧ successor.nextId = governance.nextId + 1)
  | .exercised templateId choiceName _ _ target _ _ =>
      templateId = emitterTemplateId → choiceName = "PublishMessage" →
        ∃ emitter : GeneratedEmitter, FetchedAs emitterTemplateId target emitter ∧
          emitter.guardianGovernance = governance.guardianGovernance ∧
          emitter.owner = governance.guardianGovernance

set_option hygiene false in
/-- Closes one `RegistersUnderOwnRoot` leaf: the TransceiverInit exercise or a created payload. -/
macro "close_registration_child" : tactic => `(tactic| first
  | (intro _ _
     try (name_hypothesis_mentioning hregistration Governance.ManagerRegistration.mk
          peel_ok hregistration)
     harvest_facts
     refine ⟨_, by assumption, ?_, ?_⟩
     · name_hypothesis_mentioning hguardianGovernance
         LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.guardianGovernance
       simp only [equal_party_eq, Except.ok.injEq, decide_eq_true_eq] at hguardianGovernance
       exact hguardianGovernance
     · name_hypothesis_mentioning howner LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.owner
       simp only [equal_party_eq, Except.ok.injEq, decide_eq_true_eq] at howner
       exact howner)
  | (try (name_hypothesis_mentioning hregistration Governance.ManagerRegistration.mk
          peel_ok hregistration)
     refine ⟨fun htemplate => ?_, fun htemplate => ?_, fun htemplate => ?_⟩
     all_goals first
       | (simp [managerTemplateId, ledgerTemplateId, governanceTemplateId] at htemplate; done)
       | (name_hypothesis_mentioning hpayload DamlType.toValue
          exact ⟨_, hpayload, rfl⟩)
       | (name_hypothesis_mentioning hpayload DamlType.toValue
          name_hypothesis_mentioning hcomputed Payload.nttTokenAddressFor
          peel_ok hcomputed
          exact ⟨_, hpayload, rfl, rfl, rfl, rfl, rfl⟩)
       | (name_hypothesis_mentioning hpayload DamlType.toValue
          name_hypothesis_mentioning hcomputed Builtin.addInt64
          obtain ⟨_, hnext, hrecord⟩ := bindM_ok hcomputed
          have hsuccessor := pureM_ok hrecord
          subst hsuccessor
          exact ⟨_, hpayload, rfl, rfl, addInt64_ok hnext⟩)))

theorem registerManager_registers_under_own_root (self : ContractId GeneratedGovernance)
    (this : GeneratedGovernance) (arg : Governance.RegisterManager) :
    ComputedChildrenWithin (RegistersUnderOwnRoot this)
      (bindM (bindM (Governance.NttGovernance.«$choice_RegisterManager».body self) fun withThis => withThis this)
        fun withArgument => withArgument arg) := by
  unfold Governance.NttGovernance.«$choice_RegisterManager».body
  simp only [bindM_pureM]
  repeat' children_step
  all_goals try (simp [RegistersUnderOwnRoot, emitterTemplateId]; done)
  all_goals
    simp only [RegistersUnderOwnRoot]
    close_registration_child

set_option maxHeartbeats 1000000 in
theorem registerManagerByVaa_registers_under_own_root (self : ContractId GeneratedGovernance)
    (this : GeneratedGovernance) (arg : Governance.RegisterManagerByVaa) :
    ComputedChildrenWithin (RegistersUnderOwnRoot this)
      (bindM (bindM (Governance.NttGovernance.«$choice_RegisterManagerByVaa».body self) fun withThis => withThis this)
        fun withArgument => withArgument arg) := by
  unfold Governance.NttGovernance.«$choice_RegisterManagerByVaa».body
  simp only [bindM_pureM]
  repeat' children_step
  all_goals try (simp [RegistersUnderOwnRoot, emitterTemplateId]; done)
  all_goals
    simp only [RegistersUnderOwnRoot]
    close_registration_child

end Refinement.NttPins
