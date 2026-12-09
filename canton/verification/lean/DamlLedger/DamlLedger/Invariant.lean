/-
Ledger invariant, argument facts, and the per-node lemmas of the authority-flow proof.

`W.guardianGovernance` (gg) and `W.nttCustody` are the protected parties. A list
of parties is `Clean` when it holds neither.
-/
import DamlLedger.Conformance

namespace DamlLedger.Ntt

open DamlLedger

def Clean (W : World) (parties : List Party) : Prop :=
  W.guardianGovernance ∉ parties ∧ W.nttCustody ∉ parties

def Protected (W : World) (parties : List Party) : Prop :=
  W.guardianGovernance ∈ parties ∨ W.nttCustody ∈ parties

theorem not_protected_of_clean {W : World} {parties : List Party} (hclean : Clean W parties) :
    ¬ Protected W parties := by
  rintro (h | h)
  · exact hclean.1 h
  · exact hclean.2 h

theorem clean_of_subset {W : World} {parties authorizers : List Party}
    (hsubset : ∀ party ∈ parties, party ∈ authorizers) (hclean : Clean W authorizers) :
    Clean W parties :=
  ⟨fun h => hclean.1 (hsubset _ h), fun h => hclean.2 (hsubset _ h)⟩

def VettedAt (W : World) (cid : Cid) : Prop :=
  ∃ contract, W.store cid = some contract ∧ contract.isVetted = true

def CanonicalAt (W : World) (cid : Cid) : Prop :=
  W.store cid = some (.canonicalCoinFactory W.guardianGovernance)

theorem vettedAt_of_canonicalAt {W : World} {cid : Cid} (h : CanonicalAt W cid) : VettedAt W cid :=
  ⟨_, h, rfl⟩

/-- What every contract in the store satisfies, beyond `ensure`. -/
def InvCore (W : World) : Contract → Prop
  | .nttManager manager =>
    Protected W (signatories (.nttManager manager)) →
      manager.guardianGovernance = W.guardianGovernance ∧
      manager.nttCustody = W.nttCustody ∧
      (manager.tokenConfig = .burnMint →
        manager.instrumentAdmin = W.guardianGovernance ∧ CanonicalAt W manager.factory) ∧
      (manager.admin = W.guardianGovernance → VettedAt W manager.factory) ∧
      manager.managerAddress =
        W.managerAddressFor manager.guardianGovernance manager.registeringAdmin manager.managerId
  | .nttGovernance guardianGovernance nttCustody _ =>
    Protected W [guardianGovernance, nttCustody] →
      guardianGovernance = W.guardianGovernance ∧ nttCustody = W.nttCustody
  | .coreState guardianGovernance feeRecipient =>
    feeRecipient ≠ W.guardianGovernance ∧ feeRecipient ≠ W.nttCustody ∧
      guardianGovernance ≠ W.nttCustody
  | .depositPreapproval owner _ _ => Clean W [owner]
  | .feeChargeAuthorityScope _ payer feeRecipient => Clean W [payer, feeRecipient]
  | .thirdParty .unvetted parties _ _ => Clean W parties
  | _ => True

def Inv (W : World) (contract : Contract) : Prop := Ensure contract ∧ InvCore W contract

/-- Facts about choice arguments that the authority argument needs. Each holds
when the controllers are clean, and each core or NTT body that nests the choice
establishes it. -/
def ArgsOK (W : World) : Contract → Choice → Prop
  | .nttGovernance _ _ _, .governance choice => Clean W [choice.registeringAdmin]
  | .nttManager _, .manager (.setPeer payer) => Clean W [payer]
  | .nttManager _, .manager (.setPeerByVaa executor) => Clean W [executor]
  | .nttManager manager, .manager (.setFactory newFactory) =>
    manager.admin = W.guardianGovernance → manager.tokenConfig = .lockUnlock → VettedAt W newFactory
  | .nttManager manager, .manager (.transferAdmin newAdmin) =>
    newAdmin ≠ W.nttCustody ∧
      (newAdmin = W.guardianGovernance →
        manager.guardianGovernance = W.guardianGovernance ∧ VettedAt W manager.factory)
  | .nttManager _, .manager (.acceptAdminTransfer newAdmin) => Clean W [newAdmin]
  | .nttManager _, .manager (.transfer user) => Clean W [user]
  | .nttManager _, .manager (.topUpCustody donor) => Clean W [donor]
  | .nttManager _, .manager (.replaceCustodyByDonation donor) => Clean W [donor]
  | .nttManager _, .manager (.mint executor _) => Clean W [executor]
  | .depositPreapproval _ instrumentAdmin _, .preapproval (.deposit factory) =>
    Protected W [instrumentAdmin] → CanonicalAt W factory
  | .coreState _ _, .coreState choice => ∀ payer, choice.feePayer = some payer → Clean W [payer]
  | .emitterRegistry _ _, .registry (.registerEmitter _ payer _) => Clean W [payer]
  | .replayRootRegistry _ _, .registry choice =>
    ∀ payer, choice.claimPayer = some payer → Clean W [payer]
  | .emitter _ _ _, .emitter (.publishMessage payer) => Clean W [payer]
  | _, _ => True

/-- Trust assumption: vetted code never passes gg or nttCustody authority to
unvetted or core or NTT code, and never signs others' contracts with it. -/
def VettedKeeps (W : World) : Tx → Prop
  | .create _ contract => contract.isVetted = false → Clean W (signatories contract)
  | .exercise _ contract _ actors _ => contract.isVetted = false → Clean W actors
  | .fetch _ _ => True

/-- Where a node's authority comes from. -/
inductive Origin where
  | submitted
  | honestBody (cid : Cid) (contract : Contract) (choice : Choice) (actors : List Party)
  | opaqueBody (contract : Contract)

def Origin.ofExercise (cid : Cid) (contract : Contract) (choice : Choice) (actors : List Party) :
    Origin :=
  if contract.isOpaque then .opaqueBody contract else .honestBody cid contract choice actors

/-- Choices the quorum (gg) submits as admin of a gg-administered manager.
ASSUMPTION (`SetFactory`): the quorum names only a factory it vetted. Manager.daml:690
has no on-ledger check for lock/unlock. -/
def QuorumAdminChoice (W : World) (manager : Manager) : ManagerChoice → Prop
  | .setFactory newFactory => manager.tokenConfig = .lockUnlock → VettedAt W newFactory
  | .setPaused | .proposeAdminTransfer _ | .retractAdminTransfer => True
  | _ => False

/-- A transaction that gg alone submits: an admin choice on a manager it administers. -/
def QuorumSubmitted (W : World) (authorizers : List Party) : Tx → Prop
  | .exercise _ (.nttManager manager) (.manager choice) _ _ =>
    authorizers = [W.guardianGovernance] ∧ manager.admin = W.guardianGovernance ∧
      manager.guardianGovernance = W.guardianGovernance ∧ QuorumAdminChoice W manager choice
  | _ => False

/-- Who may submit a transaction in the ledger history. -/
def SubmittedBy (W : World) (submitters : List Party) (transaction : Tx) : Prop :=
  Clean W submitters ∨ QuorumSubmitted W submitters transaction

/-- Induction hypothesis for a node, given where its authority comes from. -/
def Hyp (W : World) (P : Pins) (authorizers : List Party) : Origin → Tx → Prop
  | .submitted, node => SubmittedBy W authorizers node
  | .honestBody parentCid parent choice parentActors, child =>
    Emits W P parentCid parent choice child ∧ ArgsOK W parent choice ∧ Inv W parent ∧
      Pre parent choice ∧ controllers parent choice = some parentActors ∧
      authorizers = signatories parent ++ parentActors ∧ parent.isOpaque = false
  | .opaqueBody parent, child =>
    if parent.isVetted then VettedKeeps W child else Clean W authorizers

/-- Global assumptions. -/
structure Assumptions (W : World) : Prop where
  /-- Genesis.daml:153 nttCustody is not gg. -/
  custodyIsNotGuardianGovernance : W.guardianGovernance ≠ W.nttCustody
  /-- The guardians sign AcceptAdminToGovernance for (managerAddress, configEpoch)
  only after they vet the factory of the manager at that configuration.
  Manager.daml:221-226 checks the action against the stored configuration. In Daml
  the pair names one factory: every choice that changes the factory consumes the
  manager and creates the successor with `configEpoch + 1` (Manager.daml:228-230).
  The model's store keeps archived contracts, so the rule quantifies over every
  stored manager at that pair. -/
  quorumVetsFactory : ∀ cid manager, W.store cid = some (.nttManager manager) →
    W.acceptAdminSigned manager.managerAddress manager.configEpoch →
    manager.guardianGovernance = W.guardianGovernance → VettedAt W manager.factory

/-! ## Basic lemmas -/

theorem inv_of_clean_signatories {W : World} {contract : Contract} (hensure : Ensure contract)
    (hclean : Clean W (signatories contract)) : Inv W contract := by
  refine ⟨hensure, ?_⟩
  cases contract with
  | nttManager manager => intro hprotected; exact absurd hprotected (not_protected_of_clean hclean)
  | nttGovernance guardianGovernance nttCustody nextId =>
    intro hprotected; exact absurd hprotected (not_protected_of_clean hclean)
  | coreState guardianGovernance feeRecipient =>
    simp only [Clean, signatories, List.mem_cons, List.not_mem_nil, or_false, not_or] at hclean
    exact ⟨fun h => hclean.1.2 h.symm, fun h => hclean.2.2 h.symm, fun h => hclean.2.1 h.symm⟩
  | depositPreapproval owner instrumentAdmin instrumentKey => exact hclean
  | feeChargeAuthorityScope guardianGovernance payer feeRecipient => exact hclean
  | thirdParty vetting parties observers viewAdmin =>
    cases vetting
    · trivial
    · exact hclean
  | _ => trivial

theorem argsOK_of_clean_controllers {W : World} {contract : Contract} {choice : Choice}
    {actors : List Party} (hcontrollers : controllers contract choice = some actors)
    (hclean : Clean W actors) : ArgsOK W contract choice := by
  cases contract with
  | nttGovernance guardianGovernance nttCustody nextId =>
    cases choice with
    | governance choice =>
      cases choice with
      | registerManager admin tokenConfig instrumentAdmin factory =>
        simp only [controllers, Option.some.injEq] at hcontrollers
        subst hcontrollers
        exact clean_of_subset (by simp [GovernanceChoice.registeringAdmin]) hclean
      | registerManagerByVaa admin initialAdminIsGg factory =>
        simp only [controllers, Option.some.injEq] at hcontrollers
        subst hcontrollers
        exact hclean
    | _ => simp [ArgsOK]
  | nttManager manager =>
    cases choice with
    | manager choice =>
      simp only [controllers, Option.some.injEq] at hcontrollers
      subst hcontrollers
      cases choice <;> simp only [ArgsOK, managerControllers] at hclean ⊢
      all_goals first
        | trivial
        | exact clean_of_subset (by simp) hclean
        | skip
      case setFactory newFactory =>
        intro h; exact absurd (by simp [h]) hclean.1
      case transferAdmin newAdmin =>
        refine ⟨fun h => hclean.2 (by simp [h]), fun h => absurd (by simp [h]) hclean.1⟩
    | _ => simp [ArgsOK]
  | depositPreapproval owner instrumentAdmin instrumentKey =>
    cases choice with
    | preapproval choice =>
      cases choice with
      | deposit factory =>
        simp only [controllers, Option.some.injEq] at hcontrollers
        subst hcontrollers
        intro hprotected; exact absurd hprotected (not_protected_of_clean hclean)
      | revoke => trivial
    | _ => simp [ArgsOK]
  | coreState guardianGovernance feeRecipient =>
    cases choice with
    | coreState choice =>
      simp only [controllers, Option.some.injEq] at hcontrollers
      subst hcontrollers
      intro payer hpayer
      cases choice <;> simp only [CoreStateChoice.feePayer, Option.some.injEq,
        reduceCtorEq] at hpayer
      all_goals (subst hpayer; exact hclean)
    | _ => simp [ArgsOK]
  | emitterRegistry guardianGovernance feeAdmin =>
    cases choice with
    | registry choice =>
      cases choice with
      | registerEmitter requester payer expected =>
        simp only [controllers, Option.some.injEq] at hcontrollers
        subst hcontrollers
        exact clean_of_subset (by simp) hclean
      | _ => trivial
    | _ => simp [ArgsOK]
  | replayRootRegistry guardianGovernance feeAdmin =>
    cases choice with
    | registry choice =>
      intro payer hpayer
      cases choice <;> simp only [RegistryChoice.claimPayer, Option.some.injEq,
        reduceCtorEq] at hpayer
      all_goals
        subst hpayer
        simp only [controllers, Option.some.injEq] at hcontrollers
        subst hcontrollers
        exact clean_of_subset (by simp) hclean
    | _ => simp [ArgsOK]
  | emitter guardianGovernance owner emitterId =>
    cases choice with
    | emitter choice =>
      cases choice with
      | publishMessage payer =>
        simp only [controllers, Option.some.injEq] at hcontrollers
        subst hcontrollers
        exact clean_of_subset (by simp) hclean
      | retireEmitter => trivial
    | _ => simp [ArgsOK]
  | _ => simp [ArgsOK]


theorem Contract.isUnvetted_of_opaque_not_vetted {contract : Contract}
    (hopaque : contract.isOpaque = true) (hvetted : contract.isVetted = false) :
    contract.isUnvetted = true := by
  cases contract with
  | canonicalCoinFactory admin => simp [Contract.isVetted] at hvetted
  | thirdParty vetting parties observers viewAdmin =>
    cases vetting <;> simp_all [Contract.isVetted, Contract.isUnvetted]
  | _ => simp [Contract.isOpaque] at hopaque

theorem invCore_of_vetted {W : World} {contract : Contract} (hvetted : contract.isVetted = true) :
    InvCore W contract := by
  cases contract with
  | canonicalCoinFactory admin => trivial
  | thirdParty vetting parties observers viewAdmin =>
    cases vetting
    · trivial
    · simp [Contract.isVetted] at hvetted
  | _ => simp [Contract.isVetted] at hvetted

theorem GovernanceChoice.initialAdmin_cases (guardianGovernance : Party) (choice : GovernanceChoice) :
    choice.initialAdmin guardianGovernance = choice.registeringAdmin ∨
      choice.initialAdmin guardianGovernance = guardianGovernance := by
  cases choice with
  | registerManager => simp [GovernanceChoice.initialAdmin, GovernanceChoice.registeringAdmin]
  | registerManagerByVaa admin isGg factory =>
    cases isGg <;> simp [GovernanceChoice.initialAdmin, GovernanceChoice.registeringAdmin]

theorem protected_manager_iff {W : World} {manager : Manager} :
    Protected W (signatories (.nttManager manager)) ↔
      (W.guardianGovernance = manager.admin ∨ W.guardianGovernance = manager.guardianGovernance ∨
        W.guardianGovernance = manager.nttCustody) ∨
      (W.nttCustody = manager.admin ∨ W.nttCustody = manager.guardianGovernance ∨
        W.nttCustody = manager.nttCustody) := by
  simp [Protected, signatories]

theorem protected_of_sameDeployment {W : World} {manager successor : Manager}
    (hsame : successor.SameDeployment manager) (hadmin : successor.admin = manager.admin)
    (hprotected : Protected W (signatories (.nttManager successor))) :
    Protected W (signatories (.nttManager manager)) := by
  obtain ⟨hgg, hnc, -⟩ := hsame
  rw [protected_manager_iff] at hprotected ⊢
  rw [hgg, hnc, hadmin] at hprotected
  exact hprotected

theorem canonicalAt_of_store {W : World} {cid : Cid} {guardianGovernance : Party}
    (hstore : W.store cid = some (.canonicalCoinFactory guardianGovernance))
    (hgg : guardianGovernance = W.guardianGovernance) : CanonicalAt W cid := by
  subst hgg; exact hstore

/-- Every contract a valid create node makes satisfies the invariant, given the
node's induction hypothesis. -/
theorem create_inv {W : World} {authorizers : List Party} {origin : Origin}
    {bound cid : Nat} {contract : Contract}
    (hhyp : Hyp W Pins.all authorizers origin (.create cid contract))
    (hvalid : Valid W Pins.all bound authorizers (.create cid contract)) : Inv W contract := by
  cases hvalid with
  | create hstore hbound hsigs hensure =>
  cases origin with
  | submitted =>
    rcases hhyp with hclean | hquorum
    · exact inv_of_clean_signatories hensure (clean_of_subset hsigs hclean)
    · simp [QuorumSubmitted] at hquorum
  | opaqueBody parent =>
    simp only [Hyp] at hhyp
    split at hhyp
    · by_cases hvetted : contract.isVetted = true
      · exact ⟨hensure, invCore_of_vetted hvetted⟩
      · exact inv_of_clean_signatories hensure (hhyp (by simpa using hvetted))
    · exact inv_of_clean_signatories hensure (clean_of_subset hsigs hhyp)
  | honestBody parentCid parent choice parentActors =>
    obtain ⟨hemits, hargs, hinvParent, hpre, hcontrollers, hauth, hopaque⟩ := hhyp
    refine ⟨hensure, ?_⟩
    cases hemits
    case governanceCreatesManager g n nextId choice manager hgg hnc hadmin hcfg hinstr hfactory
        hburnInstr hburnCanon hregistering hmanagerId haddress _hnamespace _hemitter _hroot _hepoch
        _hpending =>
      intro hprotected
      have hregisteringClean : Clean W [choice.registeringAdmin] := hargs
      have hrootProtected : Protected W [g, n] := by
        rw [protected_manager_iff, hgg, hnc, hadmin] at hprotected
        simp only [Protected, List.mem_cons, List.not_mem_nil, or_false]
        rcases GovernanceChoice.initialAdmin_cases g choice with hinit | hinit <;>
          rw [hinit] at hprotected
        · rcases hprotected with (h | h | h) | (h | h | h)
          · exact absurd (List.mem_singleton.mpr h) hregisteringClean.1
          · exact Or.inl (Or.inl h)
          · exact Or.inl (Or.inr h)
          · exact absurd (List.mem_singleton.mpr h) hregisteringClean.2
          · exact Or.inr (Or.inl h)
          · exact Or.inr (Or.inr h)
        · rcases hprotected with (h | h | h) | (h | h | h)
          · exact Or.inl (Or.inl h)
          · exact Or.inl (Or.inl h)
          · exact Or.inl (Or.inr h)
          · exact Or.inr (Or.inl h)
          · exact Or.inr (Or.inl h)
          · exact Or.inr (Or.inr h)
      obtain ⟨hgW, hnW⟩ := hinvParent.2 hrootProtected
      refine ⟨hgg.trans hgW, hnc.trans hnW, ?_, ?_, ?_⟩
      · intro hburn
        exact ⟨(hburnInstr hburn).trans hgW, canonicalAt_of_store (hburnCanon hburn rfl) hgW⟩
      · intro hadminGg
        cases choice with
        | registerManager admin tokenConfig instrumentAdmin factory =>
          have hgAdmin : W.guardianGovernance = admin := by
            rw [← hadminGg, hadmin]; rfl
          exact absurd (List.mem_singleton.mpr hgAdmin) hregisteringClean.1
        | registerManagerByVaa admin isGg factory =>
          exact vettedAt_of_canonicalAt (canonicalAt_of_store (hburnCanon hcfg rfl) hgW)
      · rw [haddress, hgg, hregistering, hmanagerId]
    case governanceCreatesLedger => trivial
    case governanceSucceeds => exact hinvParent.2
    case managerKeepsConfiguration manager choice successor hkeeps hsame hadmin hcustodian
        hfactory =>
      intro hprotected
      obtain ⟨hgW, hnW, hburn, hvetted, haddressParent⟩ :=
        hinvParent.2 (protected_of_sameDeployment hsame hadmin hprotected)
      obtain ⟨hgg, hnc, haddress, -, -, hinstr, -, hcfg, hregistering, hmanagerId⟩ := hsame
      refine ⟨hgg.trans hgW, hnc.trans hnW, ?_, ?_, ?_⟩
      · intro h; rw [hinstr, hfactory]; exact hburn (hcfg ▸ h)
      · intro h; rw [hfactory]; exact hvetted (hadmin ▸ h)
      · rw [haddress, hgg, hregistering, hmanagerId]; exact haddressParent
    case managerSetsFactory manager newFactory successor hsame hadmin hcustodian hfactory
        hcanonical =>
      intro hprotected
      obtain ⟨hgW, hnW, hburn, -, haddressParent⟩ :=
        hinvParent.2 (protected_of_sameDeployment hsame hadmin hprotected)
      obtain ⟨hgg, hnc, haddress, -, -, hinstr, -, hcfg, hregistering, hmanagerId⟩ := hsame
      refine ⟨hgg.trans hgW, hnc.trans hnW, ?_, ?_, ?_⟩
      · intro h
        have hburnParent : manager.tokenConfig = .burnMint := hcfg ▸ h
        refine ⟨hinstr ▸ (hburn hburnParent).1, ?_⟩
        rw [hfactory]; exact canonicalAt_of_store (hcanonical hburnParent rfl) hgW
      · intro h
        rw [hfactory]
        cases htoken : manager.tokenConfig with
        | burnMint => exact vettedAt_of_canonicalAt (canonicalAt_of_store (hcanonical htoken rfl) hgW)
        | lockUnlock => exact hargs (hadmin ▸ h) htoken
      · rw [haddress, hgg, hregistering, hmanagerId]; exact haddressParent
    case managerRotatesFactory manager executor newFactory successor hburnMint hsame hadmin
        hcustodian hfactory hcanonical =>
      intro hprotected
      obtain ⟨hgW, hnW, hburn, -, haddressParent⟩ :=
        hinvParent.2 (protected_of_sameDeployment hsame hadmin hprotected)
      obtain ⟨hgg, hnc, haddress, -, -, hinstr, -, hcfg, hregistering, hmanagerId⟩ := hsame
      have hcanonicalNew : CanonicalAt W successor.factory := by
        rw [hfactory]; exact canonicalAt_of_store (hcanonical rfl) hgW
      refine ⟨hgg.trans hgW, hnc.trans hnW, ?_, ?_, ?_⟩
      · intro _
        exact ⟨hinstr ▸ (hburn hburnMint).1, hcanonicalNew⟩
      · intro _
        exact vettedAt_of_canonicalAt hcanonicalNew
      · rw [haddress, hgg, hregistering, hmanagerId]; exact haddressParent
    case managerTransfersAdmin manager newAdmin successor hsame hadmin hcustodian hfactory =>
      intro hprotected
      obtain ⟨hnotCustody, hggVetted⟩ := hargs
      have hparentProtected : Protected W (signatories (.nttManager manager)) := by
        obtain ⟨hgg, hnc, -⟩ := hsame
        rw [protected_manager_iff, hgg, hnc, hadmin] at hprotected
        rw [protected_manager_iff]
        rcases hprotected with (h | h | h) | (h | h | h)
        · exact Or.inl (Or.inr (Or.inl ((hggVetted h.symm).1.symm)))
        · exact Or.inl (Or.inr (Or.inl h))
        · exact Or.inl (Or.inr (Or.inr h))
        · exact absurd h.symm hnotCustody
        · exact Or.inr (Or.inr (Or.inl h))
        · exact Or.inr (Or.inr (Or.inr h))
      obtain ⟨hgW, hnW, hburn, -, haddressParent⟩ := hinvParent.2 hparentProtected
      obtain ⟨hgg, hnc, haddress, -, -, hinstr, -, hcfg, hregistering, hmanagerId⟩ := hsame
      refine ⟨hgg.trans hgW, hnc.trans hnW, ?_, ?_, ?_⟩
      · intro h; rw [hinstr, hfactory]; exact hburn (hcfg ▸ h)
      · intro h; rw [hfactory]; exact (hggVetted (hadmin ▸ h)).2
      · rw [haddress, hgg, hregistering, hmanagerId]; exact haddressParent
    case ledgerSucceeds => trivial
    case coreStateCreatesFeeScope g f choice payer hpayer =>
      have hpayerClean : Clean W [payer] := hargs payer hpayer
      obtain ⟨hfg, hfn, -⟩ := hinvParent.2
      simp only [InvCore, Clean, List.mem_cons, List.not_mem_nil, or_false] at hpayerClean ⊢
      exact ⟨fun h => h.elim hpayerClean.1 (fun h' => hfg h'.symm),
        fun h => h.elim hpayerClean.2 (fun h' => hfn h'.symm)⟩
    case coreStateAuthorizesFeeWithdrawal => trivial
    case coreStateSucceeds => exact hinvParent.2
    all_goals trivial


theorem signatories_clean_of_unvetted {W : World} {contract : Contract} (hinv : Inv W contract)
    (hunvetted : contract.isUnvetted = true) : Clean W (signatories contract) := by
  cases contract with
  | thirdParty vetting parties observers viewAdmin =>
    cases vetting
    · simp [Contract.isUnvetted] at hunvetted
    · exact hinv.2
  | _ => simp [Contract.isUnvetted] at hunvetted

theorem protected_of_not_clean_singleton {W : World} {party : Party}
    (hnotClean : ¬ Clean W [party]) : party = W.guardianGovernance ∨ party = W.nttCustody := by
  by_cases hgg : party = W.guardianGovernance
  · exact Or.inl hgg
  · by_cases hnc : party = W.nttCustody
    · exact Or.inr hnc
    · exact absurd ⟨fun h => hgg (List.mem_singleton.mp h).symm,
        fun h => hnc (List.mem_singleton.mp h).symm⟩ hnotClean

/-- The reserve custodian is clean, unless the quorum administers the deployment
and the committed factory is vetted. -/
theorem reserveCustodian_clean_or_quorum {W : World} {manager : Manager}
    (hinv : Inv W (.nttManager manager)) :
    Clean W [manager.reserveCustodian] ∨
      (manager.admin = W.guardianGovernance ∧ manager.reserveCustodian = W.nttCustody ∧
        VettedAt W manager.factory) := by
  obtain ⟨⟨hcustodian, hnotGg, hadminNotCustody, -⟩, hcore⟩ := hinv
  by_cases hclean : Clean W [manager.reserveCustodian]
  · exact Or.inl hclean
  · right
    have hcustodianProtected := protected_of_not_clean_singleton hclean
    have hinSigs : manager.reserveCustodian = manager.admin ∨
        manager.reserveCustodian = manager.nttCustody := by
      rw [hcustodian]; unfold reserveCustodianFor; split <;> simp
    have hprotected : Protected W (signatories (.nttManager manager)) := by
      rw [protected_manager_iff]
      rcases hcustodianProtected with h | h <;> rcases hinSigs with h' | h'
      · exact Or.inl (Or.inl (h.symm.trans h'))
      · exact Or.inl (Or.inr (Or.inr (h.symm.trans h')))
      · exact Or.inr (Or.inl (h.symm.trans h'))
      · exact Or.inr (Or.inr (Or.inr (h.symm.trans h')))
    obtain ⟨hgW, hnW, -, hvetted, -⟩ := hcore hprotected
    have hadminGg : manager.admin = W.guardianGovernance := by
      apply Classical.byContradiction
      intro hne
      have hneParent : manager.admin ≠ manager.guardianGovernance := fun h => hne (h.trans hgW)
      have hcustodianAdmin : manager.reserveCustodian = manager.admin := by
        rw [hcustodian]; unfold reserveCustodianFor; simp [hneParent]
      rcases hcustodianProtected with h | h
      · exact hne (hcustodianAdmin ▸ h)
      · exact hadminNotCustody ((hcustodianAdmin ▸ h).trans hnW.symm)
    have hcustodianNtt : manager.reserveCustodian = W.nttCustody := by
      rw [hcustodian]; unfold reserveCustodianFor; simp [hadminGg, hgW, hnW]
    exact ⟨hadminGg, hcustodianNtt, hvetted hadminGg⟩

theorem protected_signatories_of_mem {W : World} {party : Party} {contract : Contract}
    {extra : List Party} (hparty : party = W.guardianGovernance ∨ party = W.nttCustody)
    (hmem : party ∈ signatories contract ++ extra) (hextra : Clean W extra) :
    Protected W (signatories contract) := by
  rcases List.mem_append.mp hmem with h | h
  · rcases hparty with rfl | rfl
    · exact Or.inl h
    · exact Or.inr h
  · rcases hparty with rfl | rfl
    · exact absurd h hextra.1
    · exact absurd h hextra.2

theorem depositor_clean {W : World} {manager : Manager} {choice : ManagerChoice} {depositor : Party}
    (hdepositor : choice.depositor = some depositor)
    (hargs : ArgsOK W (.nttManager manager) (.manager choice)) : Clean W [depositor] := by
  cases choice <;> simp only [ManagerChoice.depositor, Option.some.injEq, reduceCtorEq] at hdepositor
  all_goals (subst hdepositor; exact hargs)

theorem messagePayer_clean {W : World} {manager : Manager} {choice : ManagerChoice} {payer : Party}
    (hpayer : choice.messagePayer = some payer)
    (hargs : ArgsOK W (.nttManager manager) (.manager choice)) : Clean W [payer] := by
  cases choice <;> simp only [ManagerChoice.messagePayer, Option.some.injEq, reduceCtorEq] at hpayer
  all_goals (subst hpayer; exact hargs)

theorem clean_singleton_iff {W : World} {party : Party} :
    Clean W [party] ↔ party ≠ W.guardianGovernance ∧ party ≠ W.nttCustody := by
  simp only [Clean, List.mem_singleton]
  exact ⟨fun h => ⟨fun e => h.1 e.symm, fun e => h.2 e.symm⟩,
    fun h => ⟨fun e => h.1 e.symm, fun e => h.2 e.symm⟩⟩

/-- An unvetted contract exercised from a core or NTT body gets clean controllers. -/
theorem unvetted_actors_clean_of_emits {W : World} {parentCid : Cid} {parent : Contract}
    {parentChoice : Choice} {parentActors : List Party} {bound cid : Nat} {contract : Contract}
    {choice : Choice} {actors : List Party} {children : List Tx}
    (hemits : Emits W Pins.all parentCid parent parentChoice (.exercise cid contract choice actors children))
    (hargs : ArgsOK W parent parentChoice) (hinvParent : Inv W parent)
    (hparentControllers : controllers parent parentChoice = some parentActors)
    (hvalid : Valid W Pins.all bound (signatories parent ++ parentActors)
      (.exercise cid contract choice actors children))
    (hunvetted : contract.isUnvetted = true) : Clean W actors := by
  cases hvalid with
  | exercise hstore hcontrollers hactors hconforms hchildren =>
  cases hemits
  case managerSpendsReserve manager parentChoice hspends hlock hpin =>
    cases contract with
    | thirdParty vetting parties observers viewAdmin =>
      simp only [controllers, interfaceControllers, Option.some.injEq] at hcontrollers
      subst hcontrollers
      rcases reserveCustodian_clean_or_quorum hinvParent with hclean | ⟨-, -, hvetted⟩
      · exact hclean
      · obtain ⟨contract', hstore', hvetted'⟩ := hvetted
        rw [hstore] at hstore'
        cases hstore'
        exact absurd hvetted' (by simp [Contract.not_isVetted_of_isUnvetted hunvetted])
    | _ => simp [Contract.isUnvetted] at hunvetted
  case managerTakesDeposit manager parentChoice depositor hdepositor hlock hpin =>
    cases contract with
    | thirdParty vetting parties observers viewAdmin =>
      simp only [controllers, interfaceControllers, Option.some.injEq] at hcontrollers
      subst hcontrollers
      exact depositor_clean hdepositor hargs
    | _ => simp [Contract.isUnvetted] at hunvetted
  case managerBurns manager user hburn =>
    cases contract with
    | thirdParty vetting parties observers viewAdmin =>
      simp only [controllers, interfaceControllers, Option.some.injEq] at hcontrollers
      subst hcontrollers
      have huser : Clean W [user] := hargs
      simp only [managerControllers, controllers, Option.some.injEq] at hparentControllers
      subst hparentControllers
      refine ⟨?_, ?_⟩ <;> intro hmem <;> simp only [List.mem_cons, List.not_mem_nil, or_false] at hmem
      all_goals
        rcases hmem with hview | huserEq
        · have hprotected := protected_signatories_of_mem
            (by first | exact Or.inl hview.symm | exact Or.inr hview.symm)
            (hactors viewAdmin (by simp)) huser
          obtain ⟨-, -, hcanonical, -⟩ := hinvParent.2 hprotected
          have hstoreCanonical := (hcanonical hburn).2
          rw [CanonicalAt, hstore] at hstoreCanonical
          cases hstoreCanonical
        · first
            | exact huser.1 (List.mem_singleton.mpr huserEq)
            | exact huser.2 (List.mem_singleton.mpr huserEq)
    | _ => simp [Contract.isUnvetted] at hunvetted
  case preapprovalMints owner instrumentAdmin instrumentKey =>
    cases contract with
    | thirdParty vetting parties observers viewAdmin =>
      simp only [controllers, interfaceControllers, Option.some.injEq] at hcontrollers
      subst hcontrollers
      have howner : Clean W [owner] := hinvParent.2
      simp only [controllers, Option.some.injEq] at hparentControllers
      subst hparentControllers
      refine ⟨?_, ?_⟩ <;> intro hmem <;> simp only [List.mem_cons, List.not_mem_nil, or_false] at hmem
      all_goals
        rcases hmem with hview | hownerEq
        · have hadminMem := hactors viewAdmin (by simp)
          simp only [signatories, List.mem_append, List.mem_singleton] at hadminMem
          rcases hadminMem with hviewOwner | hviewAdmin
          · first
              | exact howner.1 (List.mem_singleton.mpr (hview.trans hviewOwner))
              | exact howner.2 (List.mem_singleton.mpr (hview.trans hviewOwner))
          · have hcanonical : CanonicalAt W cid := hargs (by
              first
                | exact Or.inl (List.mem_singleton.mpr (hview.trans hviewAdmin))
                | exact Or.inr (List.mem_singleton.mpr (hview.trans hviewAdmin)))
            rw [CanonicalAt, hstore] at hcanonical
            cases hcanonical
        · first
            | exact howner.1 (List.mem_singleton.mpr hownerEq)
            | exact howner.2 (List.mem_singleton.mpr hownerEq)
    | _ => simp [Contract.isUnvetted] at hunvetted
  case feeScopeExecutesAllocation guardianGovernance payer feeRecipient executor sender receiver hpin =>
    have hscope : Clean W [payer, feeRecipient] := hinvParent.2
    simp only [controllers, Option.some.injEq] at hparentControllers
    subst hparentControllers
    refine clean_of_subset hactors ⟨?_, ?_⟩ <;> intro hmem <;>
      simp only [signatories, List.mem_append, List.mem_cons, List.not_mem_nil, or_false] at hmem
    · rcases hmem with (h | h) | h
      · exact hscope.1 (by simp [h])
      · exact hscope.1 (by simp [h])
      · exact hscope.1 (by simp [h])
    · rcases hmem with (h | h) | h
      · exact hscope.2 (by simp [h])
      · exact hscope.2 (by simp [h])
      · exact hscope.2 (by simp [h])
  all_goals
    first
      | (simp [Contract.isUnvetted] at hunvetted; done)
      | (cases contract <;> simp_all [controllers, Contract.isUnvetted]; done)

end DamlLedger.Ntt
