/-
The authority-flow theorem: in every transaction tree whose submitters are not
gg or nttCustody, at any depth and with any number of deployments, gg and
nttCustody authority reaches only the allowlisted actions.
-/
import DamlLedger.Invariant

namespace DamlLedger.Ntt

open DamlLedger

/-! ## Argument facts of nested choices -/

theorem argsOK_iface {W : World} {contract : Contract} {choice : InterfaceChoice} :
    ArgsOK W contract (.iface choice) := by
  cases contract <;> trivial

theorem argsOK_consumeDigest {W : World} {contract : Contract} : ArgsOK W contract .consumeDigest := by
  cases contract <;> trivial

theorem argsOK_ledger {W : World} {contract : Contract} {choice : LedgerChoice} :
    ArgsOK W contract (.ledger choice) := by
  cases contract <;> trivial

theorem argsOK_executeFeeAllocation {W : World} {contract : Contract} :
    ArgsOK W contract .executeFeeAllocation := by
  cases contract <;> trivial

theorem argsOK_coreState_of_feePayer_clean {W : World} {contract : Contract}
    {choice : CoreStateChoice} (hclean : ∀ payer, choice.feePayer = some payer → Clean W [payer]) :
    ArgsOK W contract (.coreState choice) := by
  cases contract <;> first | trivial | exact hclean

theorem argsOK_getGuardianGovernance {W : World} {contract : Contract} {reader : Party} :
    ArgsOK W contract (.coreState (.getGuardianGovernance reader)) :=
  argsOK_coreState_of_feePayer_clean (by simp [CoreStateChoice.feePayer])

theorem argsOK_consumeGovernanceVaa {W : World} {contract : Contract} {replayNamespace : Nat} :
    ArgsOK W contract (.coreState (.verifyAndConsumeGuardianGovernanceVaa replayNamespace)) :=
  argsOK_coreState_of_feePayer_clean (by simp [CoreStateChoice.feePayer])

theorem argsOK_chargeFee {W : World} {contract : Contract} {payer : Party}
    (hclean : Clean W [payer]) : ArgsOK W contract (.coreState (.chargeFee payer)) :=
  argsOK_coreState_of_feePayer_clean (by
    intro payer' hpayer
    simp only [CoreStateChoice.feePayer, Option.some.injEq] at hpayer
    exact hpayer ▸ hclean)

theorem argsOK_chargeMessageFee {W : World} {contract : Contract} {payer : Party}
    (hclean : Clean W [payer]) : ArgsOK W contract (.coreState (.chargeMessageFee payer)) :=
  argsOK_coreState_of_feePayer_clean (by
    intro payer' hpayer
    simp only [CoreStateChoice.feePayer, Option.some.injEq] at hpayer
    exact hpayer ▸ hclean)

theorem argsOK_registerEmitter {W : World} {contract : Contract} {requester payer expected : Party}
    (hclean : Clean W [payer]) : ArgsOK W contract (.registry (.registerEmitter requester payer expected)) := by
  cases contract <;> first | trivial | exact hclean | (intro payer' hpayer; simp [RegistryChoice.claimPayer] at hpayer)

theorem argsOK_claimGuardianGovernanceReplayRoot {W : World} {contract : Contract}
    {payer expected : Party} {replayNamespace : Nat} (hclean : Clean W [payer]) :
    ArgsOK W contract (.registry (.claimGuardianGovernanceReplayRoot payer expected replayNamespace)) := by
  cases contract <;> first
    | trivial
    | (intro payer' hpayer
       simp only [RegistryChoice.claimPayer, Option.some.injEq] at hpayer
       exact hpayer ▸ hclean)

theorem argsOK_publishMessage {W : World} {contract : Contract} {payer : Party}
    (hclean : Clean W [payer]) : ArgsOK W contract (.emitter (.publishMessage payer)) := by
  cases contract <;> first | trivial | exact hclean

theorem party_protected_of_protected_cons {W : World} {party : Party} {rest : List Party}
    (hprotected : Protected W (party :: rest)) (hrest : Clean W rest) :
    party = W.guardianGovernance ∨ party = W.nttCustody := by
  rcases hprotected with h | h <;> simp only [List.mem_cons] at h
  · rcases h with h | h
    · exact Or.inl h.symm
    · exact absurd h hrest.1
  · rcases h with h | h
    · exact Or.inr h.symm
    · exact absurd h hrest.2

theorem clean_nil {W : World} : Clean W [] := ⟨List.not_mem_nil, List.not_mem_nil⟩

theorem clean_of_not_protected {W : World} {parties : List Party} (h : ¬ Protected W parties) :
    Clean W parties :=
  ⟨fun hmem => h (Or.inl hmem), fun hmem => h (Or.inr hmem)⟩

theorem clean_append {W : World} {left right : List Party} (hleft : Clean W left)
    (hright : Clean W right) : Clean W (left ++ right) :=
  ⟨fun h => (List.mem_append.mp h).elim hleft.1 hright.1,
    fun h => (List.mem_append.mp h).elim hleft.2 hright.2⟩

/-- A core or NTT body establishes the argument facts of every choice it nests. -/
theorem argsOK_of_emits {W : World} (hassume : Assumptions W) {parentCid : Cid} {parent : Contract}
    {parentChoice : Choice} {parentActors : List Party} {bound cid : Nat} {contract : Contract}
    {choice : Choice} {actors : List Party} {children : List Tx}
    (hemits : Emits W Pins.all parentCid parent parentChoice (.exercise cid contract choice actors children))
    (hargs : ArgsOK W parent parentChoice) (hinvParent : Inv W parent)
    (hparentControllers : controllers parent parentChoice = some parentActors)
    (hvalid : Valid W Pins.all bound (signatories parent ++ parentActors)
      (.exercise cid contract choice actors children)) : ArgsOK W contract choice := by
  cases hvalid with
  | exercise hstore hcontrollers hactors hconforms hchildren =>
  cases hemits
  case managerDeposits manager executor recipient owner instrumentAdmin instrumentKey hburn hpin =>
    intro hprotected
    obtain ⟨hinstrument, -⟩ := hpin rfl
    have hexecutor : Clean W [executor] := hargs
    simp only [controllers, Option.some.injEq] at hcontrollers
    subst hcontrollers
    simp only [controllers, managerControllers, Option.some.injEq] at hparentControllers
    subst hparentControllers
    have hparty := party_protected_of_protected_cons hprotected clean_nil
    have hsigs := protected_signatories_of_mem hparty (hactors instrumentAdmin (by simp)) hexecutor
    exact ((hinvParent.2 hsigs).2.2.1 hburn).2
  case managerAcceptsTransfer manager newAdmin hpending =>
    have hnew : Clean W [newAdmin] := hargs
    exact ⟨fun h => hnew.2 (by simp [h]), fun h => absurd (by simp [h]) hnew.1⟩
  case managerAcceptsTransferByVaa manager executor hpending hsigned =>
    refine ⟨?_, fun hgg => ⟨hgg, hassume.quorumVetsFactory manager hsigned hgg⟩⟩
    intro hcustody
    have hprotected : Protected W (signatories (.nttManager manager)) :=
      Or.inr (by simp [signatories, hcustody])
    obtain ⟨hgW, -⟩ := hinvParent.2 hprotected
    exact hassume.custodyIsNotGuardianGovernance (hgW.symm.trans hcustody)
  case managerSetsPeerByVaa => exact hargs
  case managerPublishes manager parentChoice payer hpayer hpin =>
    exact argsOK_publishMessage (messagePayer_clean hpayer hargs)
  case replayRootRegistryCharges guardianGovernance feeAdmin parentChoice payer feeRecipient hpayer =>
    exact argsOK_chargeFee (hargs payer hpayer)
  all_goals
    first
      | exact argsOK_iface
      | exact argsOK_consumeDigest
      | exact argsOK_ledger
      | exact argsOK_executeFeeAllocation
      | exact argsOK_getGuardianGovernance
      | exact argsOK_consumeGovernanceVaa
      | exact argsOK_registerEmitter hargs
      | exact argsOK_claimGuardianGovernanceReplayRoot hargs
      | exact argsOK_publishMessage hargs
      | exact argsOK_chargeFee hargs
      | exact argsOK_chargeMessageFee hargs

/-- Where gg or nttCustody authority may enter third-party code from a core or NTT body. -/
def PinnedOpaqueTarget (W : World) (parent : Contract) (cid : Cid) (choice : Choice) : Prop :=
  (CanonicalAt W cid ∧ ∃ instrumentAdmin instrumentKey extraActors,
      choice = .iface (.burnMintFactoryBurnMint instrumentAdmin instrumentKey extraActors)) ∨
  (VettedAt W cid ∧ choice = .iface (.transferFactoryTransfer W.nttCustody) ∧
    ∃ manager, parent = .nttManager manager ∧ manager.admin = W.guardianGovernance ∧
      manager.factory = cid ∧ manager.tokenConfig = .lockUnlock)

theorem interface_actors_of_opaque {contract : Contract} {interfaceChoice : InterfaceChoice}
    {actors : List Party} (hopaque : contract.isOpaque = true)
    (hcontrollers : controllers contract (.iface interfaceChoice) = some actors) :
    ∃ viewAdmin, actors = interfaceControllers viewAdmin interfaceChoice := by
  cases contract <;> simp [Contract.isOpaque] at hopaque <;>
    simp only [controllers, Option.some.injEq] at hcontrollers <;> exact ⟨_, hcontrollers.symm⟩

/-- Third-party code receives gg or nttCustody authority from a core or NTT body
only at the canonical factory's BurnMint, or as the quorum reserve's transfer on
a vetted factory. -/
theorem pinnedOpaqueTarget_of_emits {W : World} {parentCid : Cid} {parent : Contract}
    {parentChoice : Choice} {parentActors : List Party} {bound cid : Nat} {contract : Contract}
    {choice : Choice} {actors : List Party} {children : List Tx}
    (hemits : Emits W Pins.all parentCid parent parentChoice (.exercise cid contract choice actors children))
    (hargs : ArgsOK W parent parentChoice) (hinvParent : Inv W parent)
    (hparentControllers : controllers parent parentChoice = some parentActors)
    (hvalid : Valid W Pins.all bound (signatories parent ++ parentActors)
      (.exercise cid contract choice actors children))
    (hopaque : contract.isOpaque = true) (hprotected : Protected W actors) :
    PinnedOpaqueTarget W parent cid choice := by
  cases hvalid with
  | exercise hstore hcontrollers hactors hconforms hchildren =>
  cases hemits
  case managerSpendsReserve manager parentChoice hspends hlock hpin =>
    obtain ⟨viewAdmin, hactorsEq⟩ := interface_actors_of_opaque hopaque hcontrollers
    subst hactorsEq
    rcases reserveCustodian_clean_or_quorum hinvParent with hclean | ⟨hadmin, hcustodian, hvetted⟩
    · exact absurd hprotected (not_protected_of_clean hclean)
    · exact Or.inr ⟨hvetted, by rw [hcustodian], manager, rfl, hadmin, rfl, hlock⟩
  case managerTakesDeposit manager parentChoice depositor hdepositor hlock hpin =>
    obtain ⟨viewAdmin, hactorsEq⟩ := interface_actors_of_opaque hopaque hcontrollers
    subst hactorsEq
    exact absurd hprotected (not_protected_of_clean (depositor_clean hdepositor hargs))
  case managerBurns manager user hburn =>
    obtain ⟨viewAdmin, hactorsEq⟩ := interface_actors_of_opaque hopaque hcontrollers
    subst hactorsEq
    have huser : Clean W [user] := hargs
    simp only [managerControllers, controllers, Option.some.injEq] at hparentControllers
    subst hparentControllers
    have hparty := party_protected_of_protected_cons hprotected huser
    have hsigs := protected_signatories_of_mem hparty (hactors viewAdmin (by simp [interfaceControllers])) huser
    exact Or.inl ⟨((hinvParent.2 hsigs).2.2.1 hburn).2, _, _, _, rfl⟩
  case preapprovalMints owner instrumentAdmin instrumentKey =>
    obtain ⟨viewAdmin, hactorsEq⟩ := interface_actors_of_opaque hopaque hcontrollers
    subst hactorsEq
    have howner : Clean W [owner] := hinvParent.2
    simp only [controllers, Option.some.injEq] at hparentControllers
    subst hparentControllers
    have hparty := party_protected_of_protected_cons hprotected howner
    have hadminMem := hactors viewAdmin (by simp [interfaceControllers])
    simp only [signatories, List.mem_append, List.mem_singleton] at hadminMem
    rcases hadminMem with hviewOwner | hviewAdmin
    · rcases hparty with h | h
      · exact absurd (List.mem_singleton.mpr (h ▸ hviewOwner)) howner.1
      · exact absurd (List.mem_singleton.mpr (h ▸ hviewOwner)) howner.2
    · have hcanonical : CanonicalAt W cid := hargs (by
        rcases hparty with h | h
        · exact Or.inl (List.mem_singleton.mpr (h ▸ hviewAdmin))
        · exact Or.inr (List.mem_singleton.mpr (h ▸ hviewAdmin)))
      exact Or.inl ⟨hcanonical, _, _, _, rfl⟩
  case feeScopeExecutesAllocation guardianGovernance payer feeRecipient executor sender receiver hpin =>
    obtain ⟨viewAdmin, hactorsEq⟩ := interface_actors_of_opaque hopaque hcontrollers
    subst hactorsEq
    have hscope : Clean W [payer, feeRecipient] := hinvParent.2
    simp only [controllers, Option.some.injEq] at hparentControllers
    subst hparentControllers
    refine absurd hprotected (not_protected_of_clean (clean_of_subset hactors ⟨?_, ?_⟩)) <;>
      intro hmem <;>
      simp only [signatories, List.mem_append, List.mem_cons, List.not_mem_nil, or_false] at hmem
    · rcases hmem with (h | h) | h <;> exact hscope.1 (by simp [h])
    · rcases hmem with (h | h) | h <;> exact hscope.2 (by simp [h])
  all_goals
    first
      | (simp [Contract.isOpaque] at hopaque; done)
      | (cases contract <;> simp_all [controllers, Contract.isOpaque]; done)

/-! ## Per-node facts from the induction hypothesis -/

theorem Contract.isVetted_false_of_not_opaque {contract : Contract}
    (hopaque : contract.isOpaque = false) : contract.isVetted = false := by
  cases contract <;> simp_all [Contract.isOpaque, Contract.isVetted]

theorem vettedKeeps_of_clean {W : World} {bound : Nat} {authorizers : List Party} {node : Tx}
    (hvalid : Valid W Pins.all bound authorizers node) (hclean : Clean W authorizers) :
    VettedKeeps W node := by
  cases hvalid with
  | create _ _ hsigs _ => exact fun _ => clean_of_subset hsigs hclean
  | exercise _ _ hactors _ _ => exact fun _ => clean_of_subset hactors hclean

theorem argsOK_of_hyp {W : World} (hassume : Assumptions W) {authorizers : List Party}
    {origin : Origin} {bound cid : Nat} {contract : Contract} {choice : Choice}
    {actors : List Party} {children : List Tx}
    (hhyp : Hyp W Pins.all authorizers origin (.exercise cid contract choice actors children))
    (hvalid : Valid W Pins.all bound authorizers (.exercise cid contract choice actors children))
    (hopaque : contract.isOpaque = false) : ArgsOK W contract choice := by
  have hvalidNode := hvalid
  cases hvalidNode with
  | exercise hstore hcontrollers hactors _ _ =>
  cases origin with
  | submitted => exact argsOK_of_clean_controllers hcontrollers (clean_of_subset hactors hhyp)
  | opaqueBody parent =>
    simp only [Hyp] at hhyp
    split at hhyp
    · exact argsOK_of_clean_controllers hcontrollers
        (hhyp (Contract.isVetted_false_of_not_opaque hopaque))
    · exact argsOK_of_clean_controllers hcontrollers (clean_of_subset hactors hhyp)
  | honestBody parentCid parent parentChoice parentActors =>
    obtain ⟨hemits, hargs, hinvParent, -, hparentControllers, hauth, -⟩ := hhyp
    subst hauth
    exact argsOK_of_emits hassume hemits hargs hinvParent hparentControllers hvalid

theorem unvetted_actors_clean_of_hyp {W : World} {authorizers : List Party} {origin : Origin}
    {bound cid : Nat} {contract : Contract} {choice : Choice} {actors : List Party}
    {children : List Tx}
    (hhyp : Hyp W Pins.all authorizers origin (.exercise cid contract choice actors children))
    (hvalid : Valid W Pins.all bound authorizers (.exercise cid contract choice actors children))
    (hunvetted : contract.isUnvetted = true) : Clean W actors := by
  have hvalidNode := hvalid
  cases hvalidNode with
  | exercise hstore hcontrollers hactors _ _ =>
  cases origin with
  | submitted => exact clean_of_subset hactors hhyp
  | opaqueBody parent =>
    simp only [Hyp] at hhyp
    split at hhyp
    · exact hhyp (Contract.not_isVetted_of_isUnvetted hunvetted)
    · exact clean_of_subset hactors hhyp
  | honestBody parentCid parent parentChoice parentActors =>
    obtain ⟨hemits, hargs, hinvParent, -, hparentControllers, hauth, -⟩ := hhyp
    subst hauth
    exact unvetted_actors_clean_of_emits hemits hargs hinvParent hparentControllers hvalid hunvetted

/-- The trust assumption on vetted code, for every vetted exercise in a tree that
holds gg or nttCustody authority. -/
inductive VettedBodiesKeep (W : World) : Tx → Prop
  | create {cid contract} : VettedBodiesKeep W (.create cid contract)
  | fetch {cid contract} : VettedBodiesKeep W (.fetch cid contract)
  | exercise {cid contract choice actors children} :
      (contract.isVetted = true → Protected W (signatories contract ++ actors) →
        ∀ child ∈ children, VettedKeeps W child) →
      (∀ child ∈ children, VettedBodiesKeep W child) →
      VettedBodiesKeep W (.exercise cid contract choice actors children)

/-- The induction step: the hypothesis passes from an exercise to its children. -/
theorem hyp_children {W : World} (hassume : Assumptions W) {authorizers : List Party}
    {origin : Origin} {bound cid : Nat} {contract : Contract} {choice : Choice}
    {actors : List Party} {children : List Tx}
    (hhyp : Hyp W Pins.all authorizers origin (.exercise cid contract choice actors children))
    (hvalid : Valid W Pins.all bound authorizers (.exercise cid contract choice actors children))
    (hinv : Inv W contract)
    (hkeeps : VettedBodiesKeep W (.exercise cid contract choice actors children)) :
    ∀ child ∈ children,
      Hyp W Pins.all (signatories contract ++ actors) (Origin.ofExercise cid contract choice actors)
        child := by
  intro child hmem
  have hvalidNode := hvalid
  cases hvalidNode with
  | exercise hstore hcontrollers hactors hconforms hchildren =>
  cases hkeeps with
  | exercise hvettedKeeps _ =>
  unfold Origin.ofExercise
  split
  · rename_i hopaque
    simp only [Hyp]
    split
    · rename_i hvetted
      by_cases hprotected : Protected W (signatories contract ++ actors)
      · exact hvettedKeeps hvetted hprotected child hmem
      · exact vettedKeeps_of_clean (hchildren child hmem) (clean_of_not_protected hprotected)
    · rename_i hnotVetted
      have hunvetted :=
        Contract.isUnvetted_of_opaque_not_vetted hopaque (by simpa using hnotVetted)
      exact clean_append (signatories_clean_of_unvetted hinv hunvetted)
        (unvetted_actors_clean_of_hyp hhyp hvalid hunvetted)
  · rename_i hnotOpaque
    have hopaque : contract.isOpaque = false := by simpa using hnotOpaque
    obtain ⟨hpre, hemits⟩ := hconforms hopaque
    exact ⟨hemits child hmem, argsOK_of_hyp hassume hhyp hvalid hopaque, hinv, hpre, hcontrollers,
      rfl, hopaque⟩

/-! ## Reachable nodes -/

/-- `node` lies in `root`, with the bound, authorizers and origin it has there. -/
inductive Reach (rootBound : Nat) (rootAuthorizers : List Party) (rootOrigin : Origin) (root : Tx) :
    Nat → List Party → Origin → Tx → Prop
  | here : Reach rootBound rootAuthorizers rootOrigin root rootBound rootAuthorizers rootOrigin root
  | child {bound authorizers origin cid contract choice actors children child} :
      Reach rootBound rootAuthorizers rootOrigin root bound authorizers origin
        (.exercise cid contract choice actors children) →
      child ∈ children →
      Reach rootBound rootAuthorizers rootOrigin root (max bound cid) (signatories contract ++ actors)
        (Origin.ofExercise cid contract choice actors) child

theorem reach_valid {W : World} {rootBound : Nat} {rootAuthorizers : List Party}
    {rootOrigin : Origin} {root : Tx} (hvalid : Valid W Pins.all rootBound rootAuthorizers root)
    (hkeeps : VettedBodiesKeep W root) {bound : Nat} {authorizers : List Party} {origin : Origin}
    {node : Tx} (hreach : Reach rootBound rootAuthorizers rootOrigin root bound authorizers origin node) :
    Valid W Pins.all bound authorizers node ∧ VettedBodiesKeep W node := by
  induction hreach with
  | here => exact ⟨hvalid, hkeeps⟩
  | child _ hmem ih =>
    obtain ⟨hvalidParent, hkeepsParent⟩ := ih
    cases hvalidParent with
    | exercise _ _ _ _ hchildren =>
    cases hkeepsParent with
    | exercise _ hchildKeeps => exact ⟨hchildren _ hmem, hchildKeeps _ hmem⟩

/-- Every contract with id at most `bound` satisfies the invariant. -/
def InvUpTo (W : World) (bound : Nat) : Prop :=
  ∀ cid, cid ≤ bound → ∀ contract, W.store cid = some contract → Inv W contract

def StoreInv (W : World) : Prop :=
  ∀ cid contract, W.store cid = some contract → Inv W contract

theorem reach_hyp {W : World} (hassume : Assumptions W) {rootBound : Nat}
    {rootAuthorizers : List Party} {rootOrigin : Origin} {root : Tx}
    (hroot : Hyp W Pins.all rootAuthorizers rootOrigin root)
    (hvalid : Valid W Pins.all rootBound rootAuthorizers root) (hkeeps : VettedBodiesKeep W root)
    {bound : Nat} {authorizers : List Party} {origin : Origin} {node : Tx}
    (hreach : Reach rootBound rootAuthorizers rootOrigin root bound authorizers origin node) :
    InvUpTo W bound → Hyp W Pins.all authorizers origin node := by
  induction hreach with
  | here => exact fun _ => hroot
  | @child bound authorizers origin cid contract choice actors children child hparent hmem ih =>
    intro hinvUpTo
    have hhypParent := ih (fun c hc => hinvUpTo c (Nat.le_trans hc (Nat.le_max_left bound cid)))
    obtain ⟨hvalidParent, hkeepsParent⟩ := reach_valid hvalid hkeeps hparent
    have hstore : W.store cid = some contract := by
      cases hvalidParent with
      | exercise hstore _ _ _ _ => exact hstore
    exact hyp_children hassume hhypParent hvalidParent
      (hinvUpTo cid (Nat.le_max_right bound cid) contract hstore) hkeepsParent child hmem

/-! ## The authority-flow theorem -/

/-- The node needs gg or nttCustody authority. -/
def UsesProtectedAuthority (W : World) : Tx → Prop
  | .create _ contract => Protected W (signatories contract)
  | .exercise _ _ _ actors _ => Protected W actors
  | .fetch _ _ => False

def TargetsUnvettedCode : Tx → Prop
  | .create _ contract => contract.isUnvetted = true
  | .exercise _ contract _ _ _ => contract.isUnvetted = true
  | .fetch _ _ => False

/-- The allowlist. Vetted code may pass gg or nttCustody authority only to vetted
code. A core or NTT body may use it only for a child its Daml code emits with the
pinned arguments of `Emits`, inside a contract that satisfies the invariant, and
reaches third-party code only through `PinnedOpaqueTarget`. -/
def AllowedAction (W : World) : Origin → Tx → Prop
  | .submitted, _ => False
  | .opaqueBody parent, .create _ contract => parent.isVetted = true ∧ contract.isVetted = true
  | .opaqueBody parent, .exercise _ contract _ _ _ =>
    parent.isVetted = true ∧ contract.isVetted = true
  | .opaqueBody _, .fetch _ _ => False
  | .honestBody parentCid parent parentChoice _, node =>
    Emits W Pins.all parentCid parent parentChoice node ∧ Inv W parent ∧
      ∀ cid contract choice actors children, node = .exercise cid contract choice actors children →
        contract.isOpaque = true → PinnedOpaqueTarget W parent cid choice

/-- Authority flow. Take a valid transaction whose submitters are neither gg nor
nttCustody, over a store that satisfies the invariant. Then at every depth, every
action that uses gg or nttCustody authority is on the allowlist, and no action
on unvetted code uses that authority. -/
theorem authority_flow {W : World} (hassume : Assumptions W) (hstoreInv : StoreInv W)
    {rootBound : Nat} {submitters : List Party} {transaction : Tx}
    (hsubmitters : Clean W submitters) (hvalid : Valid W Pins.all rootBound submitters transaction)
    (hkeeps : VettedBodiesKeep W transaction) {bound : Nat} {authorizers : List Party}
    {origin : Origin} {node : Tx}
    (hreach : Reach rootBound submitters .submitted transaction bound authorizers origin node) :
    (UsesProtectedAuthority W node → AllowedAction W origin node) ∧
      (TargetsUnvettedCode node → ¬ UsesProtectedAuthority W node) := by
  have hhyp := reach_hyp hassume
    (show Hyp W Pins.all submitters .submitted transaction from hsubmitters) hvalid hkeeps hreach
    (fun cid _ contract hstore => hstoreInv cid contract hstore)
  obtain ⟨hvalidNode, -⟩ := reach_valid hvalid hkeeps hreach
  cases hvalidNode with
  | create hstore hbound hsigs hensure =>
    rename_i cid contract
    have hinv := hstoreInv cid contract hstore
    refine ⟨fun hprotected => ?_, fun hunvetted => ?_⟩
    · cases origin with
      | submitted =>
        exact absurd hprotected (not_protected_of_clean (clean_of_subset hsigs hhyp))
      | opaqueBody parent =>
        simp only [Hyp] at hhyp
        split at hhyp
        · rename_i hparentVetted
          refine ⟨hparentVetted, ?_⟩
          cases hcontractVetted : contract.isVetted
          · exact absurd hprotected (not_protected_of_clean (hhyp hcontractVetted))
          · rfl
        · exact absurd hprotected (not_protected_of_clean (clean_of_subset hsigs hhyp))
      | honestBody parentCid parent parentChoice parentActors =>
        obtain ⟨hemits, -, hinvParent, -⟩ := hhyp
        exact ⟨hemits, hinvParent, fun _ _ _ _ _ heq => by cases heq⟩
    · exact not_protected_of_clean (signatories_clean_of_unvetted hinv hunvetted)
  | exercise hstore hcontrollers hactors hconforms hchildren =>
    rename_i cid contract choice actors children
    have hvalidExercise : Valid W Pins.all bound authorizers
        (.exercise cid contract choice actors children) :=
      .exercise hstore hcontrollers hactors hconforms hchildren
    refine ⟨fun hprotected => ?_, fun hunvetted => ?_⟩
    · cases origin with
      | submitted =>
        exact absurd hprotected (not_protected_of_clean (clean_of_subset hactors hhyp))
      | opaqueBody parent =>
        simp only [Hyp] at hhyp
        split at hhyp
        · rename_i hparentVetted
          refine ⟨hparentVetted, ?_⟩
          cases hcontractVetted : contract.isVetted
          · exact absurd hprotected (not_protected_of_clean (hhyp hcontractVetted))
          · rfl
        · exact absurd hprotected (not_protected_of_clean (clean_of_subset hactors hhyp))
      | honestBody parentCid parent parentChoice parentActors =>
        obtain ⟨hemits, hargs, hinvParent, -, hparentControllers, hauth, -⟩ := hhyp
        subst hauth
        refine ⟨hemits, hinvParent, ?_⟩
        intro cid' contract' choice' actors' children' heq hopaque
        cases heq
        exact pinnedOpaqueTarget_of_emits hemits hargs hinvParent hparentControllers hvalidExercise
          hopaque hprotected
    · exact not_protected_of_clean (unvetted_actors_clean_of_hyp hhyp hvalidExercise hunvetted)

/-! ## The ledger history -/

/-- How every stored contract came to exist. Genesis contracts come from the
trusted genesis transactions (Genesis.daml) and are checked against the
invariant. Every other contract is created in a valid transaction whose
submitters are neither gg nor nttCustody. -/
structure History (W : World) where
  genesis : Cid → Prop
  genesisSatisfiesInv : ∀ cid contract, genesis cid → W.store cid = some contract → Inv W contract
  createdByCleanTransaction : ∀ cid contract, W.store cid = some contract → ¬ genesis cid →
    ∃ rootBound submitters transaction bound authorizers origin,
      Clean W submitters ∧ Valid W Pins.all rootBound submitters transaction ∧
      VettedBodiesKeep W transaction ∧
      Reach rootBound submitters .submitted transaction bound authorizers origin (.create cid contract)

/-- Every contract in the store satisfies the invariant. Strong induction on the
contract id: a create's enclosing exercises have smaller ids. -/
theorem storeInv_of_history {W : World} (hassume : Assumptions W) (history : History W) :
    StoreInv W := by
  intro cid
  induction cid using Nat.strongRecOn with
  | ind cid ih =>
  intro contract hstore
  by_cases hgenesis : history.genesis cid
  · exact history.genesisSatisfiesInv cid contract hgenesis hstore
  · obtain ⟨rootBound, submitters, transaction, bound, authorizers, origin, hsubmitters, hvalid,
      hkeeps, hreach⟩ := history.createdByCleanTransaction cid contract hstore hgenesis
    obtain ⟨hvalidNode, -⟩ := reach_valid hvalid hkeeps hreach
    have hboundLt : bound < cid := by
      cases hvalidNode with
      | create _ hbound _ _ => exact hbound
    have hhyp := reach_hyp hassume
      (show Hyp W Pins.all submitters .submitted transaction from hsubmitters) hvalid hkeeps hreach
      (fun smaller hle contract' hstore' => ih smaller (Nat.lt_of_le_of_lt hle hboundLt) contract' hstore')
    exact create_inv hhyp hvalidNode

/-- `authority_flow` over the whole history. -/
theorem authority_flow_of_history {W : World} (hassume : Assumptions W) (history : History W)
    {rootBound : Nat} {submitters : List Party} {transaction : Tx}
    (hsubmitters : Clean W submitters) (hvalid : Valid W Pins.all rootBound submitters transaction)
    (hkeeps : VettedBodiesKeep W transaction) {bound : Nat} {authorizers : List Party}
    {origin : Origin} {node : Tx}
    (hreach : Reach rootBound submitters .submitted transaction bound authorizers origin node) :
    (UsesProtectedAuthority W node → AllowedAction W origin node) ∧
      (TargetsUnvettedCode node → ¬ UsesProtectedAuthority W node) :=
  authority_flow hassume (storeInv_of_history hassume history) hsubmitters hvalid hkeeps hreach

/-! ## NTT isolation corollaries

Each holds at every node of every valid tree, so it holds for any number of
deployments, transfers and nesting levels. -/

section Isolation

variable {W : World} (hassume : Assumptions W) (history : History W)
  {rootBound : Nat} {submitters : List Party} {transaction : Tx}
  (hsubmitters : Clean W submitters) (hvalid : Valid W Pins.all rootBound submitters transaction)
  (hkeeps : VettedBodiesKeep W transaction)
  {bound : Nat} {authorizers : List Party} {origin : Origin}

include hassume history hsubmitters hvalid hkeeps

/-- Unvetted code never holds gg or nttCustody authority. -/
theorem unvetted_code_never_holds_protected_authority {cid : Cid} {contract : Contract}
    {choice : Choice} {actors : List Party} {children : List Tx}
    (hreach : Reach rootBound submitters .submitted transaction bound authorizers origin
      (.exercise cid contract choice actors children))
    (hunvetted : contract.isUnvetted = true) : Clean W actors :=
  clean_of_not_protected
    ((authority_flow_of_history hassume history hsubmitters hvalid hkeeps hreach).2 hunvetted)

/-- A gg-controlled LockedLedger write comes only from the NttManager of the same
deployment: same gg and same manager address. -/
theorem ledger_write_stays_in_deployment {cid : Cid} {admin : Party} {managerAddress : Nat}
    {ledgerChoice : LedgerChoice} {actors : List Party} {children : List Tx}
    (hreach : Reach rootBound submitters .submitted transaction bound authorizers origin
      (.exercise cid (.lockedLedger W.guardianGovernance admin managerAddress) (.ledger ledgerChoice)
        actors children)) :
    ∃ parentCid manager parentChoice parentActors,
      origin = .honestBody parentCid (.nttManager manager) (.manager parentChoice) parentActors ∧
      manager.guardianGovernance = W.guardianGovernance ∧
      manager.managerAddress = managerAddress := by
  obtain ⟨hvalidNode, -⟩ := reach_valid hvalid hkeeps hreach
  have hprotected : UsesProtectedAuthority W
      (.exercise cid (.lockedLedger W.guardianGovernance admin managerAddress) (.ledger ledgerChoice)
        actors children) := by
    cases hvalidNode with
    | exercise _ hcontrollers _ _ _ =>
      simp only [controllers, Option.some.injEq] at hcontrollers
      subst hcontrollers
      exact Or.inl (List.mem_singleton.mpr rfl)
  have hallowed := (authority_flow_of_history hassume history hsubmitters hvalid hkeeps hreach).1
    hprotected
  cases origin with
  | submitted => exact hallowed.elim
  | opaqueBody parent => simp [AllowedAction, Contract.isVetted] at hallowed
  | honestBody parentCid parent parentChoice parentActors =>
    obtain ⟨hemits, -⟩ := hallowed
    cases hemits with
    | managerWritesLedger hwrites hlock hpin =>
      rename_i manager parentChoice
      obtain ⟨hgg, haddress⟩ := hpin rfl
      exact ⟨parentCid, manager, parentChoice, parentActors, rfl, hgg.symm, haddress.symm⟩

/-- A core or NTT body publishes only on its deployment's own transceiver emitter. -/
theorem publish_stays_on_own_transceiver {cid : Cid} {emitter : Contract} {payer : Party}
    {actors : List Party} {children : List Tx} {parentCid : Cid} {manager : Manager}
    {parentChoice : ManagerChoice} {parentActors : List Party}
    (hreach : Reach rootBound submitters .submitted transaction bound authorizers
      (.honestBody parentCid (.nttManager manager) (.manager parentChoice) parentActors)
      (.exercise cid emitter (.emitter (.publishMessage payer)) actors children)) :
    emitter = .emitter manager.guardianGovernance manager.guardianGovernance
      manager.transceiverEmitterId := by
  have hhyp := reach_hyp hassume
    (show Hyp W Pins.all submitters .submitted transaction from hsubmitters) hvalid hkeeps hreach
    (fun cid _ contract hstore => storeInv_of_history hassume history cid contract hstore)
  obtain ⟨hemits, -⟩ := hhyp
  cases hemits with
  | managerPublishes _ hpin => exact hpin rfl

/-- nttCustody authority reaches third-party code from a core or NTT body only as
the reserve transfer of a quorum-administered lock/unlock manager, on its
committed and vetted factory. -/
theorem custody_authority_reaches_only_vetted_factory {cid : Cid} {contract : Contract}
    {choice : Choice} {actors : List Party} {children : List Tx} {parentCid : Cid}
    {parent : Contract} {parentChoice : Choice} {parentActors : List Party}
    (hreach : Reach rootBound submitters .submitted transaction bound authorizers
      (.honestBody parentCid parent parentChoice parentActors)
      (.exercise cid contract choice actors children))
    (hopaque : contract.isOpaque = true) (hcustody : W.nttCustody ∈ actors) :
    VettedAt W cid ∧ choice = .iface (.transferFactoryTransfer W.nttCustody) ∧
      ∃ manager, parent = .nttManager manager ∧ manager.admin = W.guardianGovernance ∧
        manager.factory = cid ∧ manager.tokenConfig = .lockUnlock := by
  obtain ⟨hvalidNode, -⟩ := reach_valid hvalid hkeeps hreach
  have hallowed := (authority_flow_of_history hassume history hsubmitters hvalid hkeeps hreach).1
    (Or.inr hcustody)
  obtain ⟨hemits, hinvParent, hpinned⟩ := hallowed
  rcases hpinned cid contract choice actors children rfl hopaque with
    ⟨hcanonical, instrumentAdmin, instrumentKey, extraActors, hchoice⟩ | hreserve
  · exfalso
    subst hchoice
    have hhyp := reach_hyp hassume
      (show Hyp W Pins.all submitters .submitted transaction from hsubmitters) hvalid hkeeps hreach
      (fun cid _ contract hstore => storeInv_of_history hassume history cid contract hstore)
    obtain ⟨-, hargs, -, -, hparentControllers, hauth, -⟩ := hhyp
    subst hauth
    cases hvalidNode with
    | exercise hstore hcontrollers hactors _ _ =>
    rw [CanonicalAt, hstore] at hcanonical
    cases hcanonical
    simp only [controllers, interfaceControllers, Option.some.injEq] at hcontrollers
    subst hcontrollers
    cases hemits
    all_goals
      rcases List.mem_cons.mp hcustody with h | h
      · exact hassume.custodyIsNotGuardianGovernance h.symm
      · first
          | exact hargs.2 h
          | exact hinvParent.2.2 h
  · exact hreserve

end Isolation

end DamlLedger.Ntt
