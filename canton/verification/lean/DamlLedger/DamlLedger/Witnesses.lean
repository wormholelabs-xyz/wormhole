/-
Non-vacuity witnesses: concrete worlds where every hypothesis of the main
theorems holds together. Also the vacuity check of the superseded quorum rule.
-/
import DamlLedger.AuthorityFlow

namespace DamlLedger.Ntt.Witness

open DamlLedger DamlLedger.Ntt

/-! ## Burn/mint Mint (review regression) -/

namespace BurnMint

def burnMintManager : Manager where
  guardianGovernance := 1
  nttCustody := 2
  admin := 3
  reserveCustodian := 3
  registeringAdmin := 3
  managerId := 0
  managerAddress := 7
  replayNamespace := 8
  transceiverEmitterId := 9
  instrumentAdmin := 1
  instrumentKey := 10
  tokenConfig := .burnMint
  factory := 2
  configEpoch := 0
  pendingAdmin := none

def mintedCoin : Contract := .thirdParty .vetted [1, 4] [] 1

def store : Cid → Option Contract
  | 1 => some (.nttManager burnMintManager)
  | 2 => some (.canonicalCoinFactory 1)
  | 3 => some (.depositPreapproval 4 1 10)
  | 4 => some mintedCoin
  | _ => none

def world : World where
  store := store
  guardianGovernance := 1
  nttCustody := 2
  acceptAdminSigned := fun _ _ => False
  managerAddressFor := fun _ _ _ => 7
  deploymentNamespaceFor := fun _ _ _ _ _ => 8

def burn : Tx :=
  .exercise 2 (.canonicalCoinFactory 1) (.iface (.burnMintFactoryBurnMint 1 10 [4])) [1, 4]
    [.create 4 mintedCoin]
def deposit : Tx := .exercise 3 (.depositPreapproval 4 1 10) (.preapproval (.deposit 2)) [1] [burn]
def mint : Tx := .exercise 1 (.nttManager burnMintManager) (.manager (.mint 5 4)) [5] [deposit]

theorem mint_valid : Valid world Pins.all 0 [5] mint := by
  refine .exercise rfl rfl (by decide) (fun _ => ⟨trivial, ?_⟩) ?_
  · intro child hmem; simp only [List.mem_singleton] at hmem; subst hmem
    exact .managerDeposits rfl (fun _ => ⟨rfl, rfl⟩)
  · intro child hmem; simp only [List.mem_singleton] at hmem; subst hmem
    refine .exercise rfl rfl (by decide) (fun _ => ⟨trivial, ?_⟩) ?_
    · intro child hmem; simp only [List.mem_singleton] at hmem; subst hmem; exact .preapprovalMints
    · intro child hmem; simp only [List.mem_singleton] at hmem; subst hmem
      refine .exercise rfl rfl (by decide) (fun h => by simp [Contract.isOpaque] at h) ?_
      intro child hmem; simp only [List.mem_singleton] at hmem; subst hmem
      exact .create rfl (by decide) (by decide) trivial

theorem storeInv : StoreInv world := by
  intro cid contract hstore
  match cid, hstore with
  | 1, h =>
    cases h
    exact ⟨by unfold Ensure; decide,
      fun _ => ⟨rfl, rfl, fun _ => ⟨rfl, rfl⟩, fun h => absurd h (by decide), rfl⟩⟩
  | 2, h => cases h; exact ⟨trivial, trivial⟩
  | 3, h => cases h; exact ⟨trivial, by unfold InvCore Clean; decide⟩
  | 4, h => cases h; exact ⟨trivial, trivial⟩

theorem mint_vettedBodiesKeep : VettedBodiesKeep world mint := by
  refine .exercise (fun h => by simp [Contract.isVetted] at h) ?_
  intro child hmem; simp only [List.mem_singleton] at hmem; subst hmem
  refine .exercise (fun h => by simp [Contract.isVetted] at h) ?_
  intro child hmem; simp only [List.mem_singleton] at hmem; subst hmem
  refine .exercise (fun _ _ child hmem => ?_) ?_
  · simp only [List.mem_singleton] at hmem; subst hmem
    exact fun h => by simp [mintedCoin, Contract.isVetted] at h
  · intro child hmem; simp only [List.mem_singleton] at hmem; subst hmem; exact .create

theorem assumptions : Assumptions world := ⟨by decide, fun _ _ _ hsigned _ => hsigned.elim⟩

/-- Every hypothesis of `authority_flow` holds for a burn/mint Mint. -/
theorem mint_satisfies_authority_flow_hypotheses :
    Assumptions world ∧ StoreInv world ∧ Clean world [5] ∧ Valid world Pins.all 0 [5] mint ∧
      VettedBodiesKeep world mint :=
  ⟨assumptions, storeInv, by unfold Clean; decide, mint_valid, mint_vettedBodiesKeep⟩

end BurnMint

/-! ## AcceptAdminTransferByVaa with a signed acceptance (finding F1)

The guardians signed `AcceptAdminToGovernance` for (7, 0). The store holds
non-vetted contracts and empty cids. The scoped quorum rule holds; the superseded
rule does not. -/

namespace Acceptance

def attackerManager : Manager where
  guardianGovernance := 1
  nttCustody := 2
  admin := 3
  reserveCustodian := 3
  registeringAdmin := 3
  managerId := 0
  managerAddress := 7
  replayNamespace := 8
  transceiverEmitterId := 9
  instrumentAdmin := 6
  instrumentKey := 10
  tokenConfig := .lockUnlock
  factory := 2
  configEpoch := 0
  pendingAdmin := some 1

def quorumManager : Manager :=
  { attackerManager with admin := 1, reserveCustodian := 2, configEpoch := 1, pendingAdmin := none }

def vettedRegistry : Contract := .thirdParty .vetted [6] [] 6

def store : Cid → Option Contract
  | 1 => some (.nttManager attackerManager)
  | 2 => some vettedRegistry
  | 5 => some (.nttManager quorumManager)
  | _ => none

def world : World where
  store := store
  guardianGovernance := 1
  nttCustody := 2
  acceptAdminSigned := fun managerAddress configEpoch => managerAddress = 7 ∧ configEpoch = 0
  managerAddressFor := fun _ _ _ => 7
  deploymentNamespaceFor := fun _ _ _ _ _ => 8

def transferAdmin : Tx :=
  .exercise 1 (.nttManager attackerManager) (.manager (.transferAdmin 1)) [3, 1]
    [.create 5 (.nttManager quorumManager)]

def acceptance : Tx :=
  .exercise 1 (.nttManager attackerManager) (.manager (.acceptAdminTransferByVaa 5)) [5]
    [transferAdmin]

theorem acceptance_signed : world.acceptAdminSigned 7 0 := ⟨rfl, rfl⟩

theorem acceptance_valid : Valid world Pins.all 0 [5] acceptance := by
  refine .exercise rfl rfl (by decide) (fun _ => ⟨trivial, ?_⟩) ?_
  · intro child hmem; simp only [List.mem_singleton] at hmem; subst hmem
    exact .managerAcceptsTransferByVaa rfl acceptance_signed
  · intro child hmem; simp only [List.mem_singleton] at hmem; subst hmem
    refine .exercise rfl rfl (by decide) (fun _ => ⟨by unfold Pre; decide, ?_⟩) ?_
    · intro child hmem; simp only [List.mem_singleton] at hmem; subst hmem
      exact .managerTransfersAdmin ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩ rfl
        (by decide) rfl
    · intro child hmem; simp only [List.mem_singleton] at hmem; subst hmem
      exact .create rfl (by decide) (by decide) (by unfold Ensure; decide)

theorem vettedAt_registry : VettedAt world 2 := ⟨_, rfl, rfl⟩

theorem storeInv : StoreInv world := by
  intro cid contract hstore
  match cid, hstore with
  | 1, h =>
    cases h
    exact ⟨by unfold Ensure; decide,
      fun _ => ⟨rfl, rfl, fun h => absurd h (by decide), fun h => absurd h (by decide), rfl⟩⟩
  | 2, h => cases h; exact ⟨trivial, trivial⟩
  | 5, h =>
    cases h
    exact ⟨by unfold Ensure; decide,
      fun _ => ⟨rfl, rfl, fun h => absurd h (by decide), fun _ => vettedAt_registry, rfl⟩⟩

theorem assumptions : Assumptions world where
  custodyIsNotGuardianGovernance := by decide
  quorumVetsFactory := by
    intro cid manager hstore _ _
    match cid, hstore with
    | 1, h => cases h; exact vettedAt_registry
    | 5, h => cases h; exact vettedAt_registry

theorem acceptance_vettedBodiesKeep : VettedBodiesKeep world acceptance := by
  refine .exercise (fun h => by simp [Contract.isVetted] at h) ?_
  intro child hmem; simp only [List.mem_singleton] at hmem; subst hmem
  refine .exercise (fun h => by simp [Contract.isVetted] at h) ?_
  intro child hmem; simp only [List.mem_singleton] at hmem; subst hmem; exact .create

theorem identityAssumptions : IdentityAssumptions world := by
  have hkey : ∀ cid manager, world.store cid = some (.nttManager manager) →
      manager.deploymentKey = (1, 3, 0) := by
    intro cid manager hstore
    match cid, hstore with
    | 1, h => cases h; rfl
    | 5, h => cases h; rfl
  refine ⟨?_, ?_, ?_⟩ <;>
    intro firstCid secondCid first second hfirst hsecond <;>
    intros <;>
    rw [hkey firstCid first hfirst, hkey secondCid second hsecond]

/-- With a signed acceptance, every hypothesis of `authority_flow` and of the
isolation corollaries holds, and the run reaches the nttCustody hand-off. -/
theorem acceptance_satisfies_authority_flow_hypotheses :
    world.acceptAdminSigned 7 0 ∧ Assumptions world ∧ IdentityAssumptions world ∧
      StoreInv world ∧ Clean world [5] ∧ Valid world Pins.all 0 [5] acceptance ∧
      VettedBodiesKeep world acceptance :=
  ⟨acceptance_signed, assumptions, identityAssumptions, storeInv, by unfold Clean; decide,
    acceptance_valid, acceptance_vettedBodiesKeep⟩

end Acceptance

/-! ## The superseded quorum rule was vacuous

The rule before the review quantified over every `Manager` value, not over stored
managers. One signed acceptance then forces every cid to hold vetted code. -/

def UnscopedQuorumVetsFactory (W : World) : Prop :=
  ∀ manager : Manager, W.acceptAdminSigned manager.managerAddress manager.configEpoch →
    manager.guardianGovernance = W.guardianGovernance → VettedAt W manager.factory

/-- A manager value at the signed configuration that names `factory`. -/
def managerNaming (guardianGovernance : Party) (managerAddress configEpoch : Nat) (factory : Cid) :
    Manager :=
  { Acceptance.attackerManager with
    guardianGovernance := guardianGovernance
    managerAddress := managerAddress
    configEpoch := configEpoch
    factory := factory }

theorem unscoped_quorum_rule_forces_every_cid_vetted {W : World}
    (hrule : UnscopedQuorumVetsFactory W) {managerAddress configEpoch : Nat}
    (hsigned : W.acceptAdminSigned managerAddress configEpoch) (cid : Cid) : VettedAt W cid :=
  hrule (managerNaming W.guardianGovernance managerAddress configEpoch cid) hsigned rfl

/-- Under the superseded rule, one cid without vetted code rules out every
signed acceptance. -/
theorem unscoped_quorum_rule_is_vacuous {W : World} (hrule : UnscopedQuorumVetsFactory W)
    {cid : Cid} (hnotVetted : ∀ contract, W.store cid = some contract → contract.isVetted = false) :
    ∀ managerAddress configEpoch, ¬ W.acceptAdminSigned managerAddress configEpoch := by
  intro managerAddress configEpoch hsigned
  obtain ⟨contract, hstore, hvetted⟩ := unscoped_quorum_rule_forces_every_cid_vetted hrule hsigned cid
  rw [hnotVetted contract hstore] at hvetted
  cases hvetted

theorem acceptance_world_violates_unscoped_rule :
    ¬ UnscopedQuorumVetsFactory Acceptance.world := fun hrule =>
  unscoped_quorum_rule_is_vacuous hrule (cid := 0) (fun _ h => by cases h) 7 0
    Acceptance.acceptance_signed

/-! ## A quorum-submitted SetFactory in the history (finding F2)

gg alone submits SetFactory on a gg-administered lock/unlock manager. Its
successor is not a genesis contract, and `storeInv_of_history` covers it. -/

namespace QuorumSetFactory

def quorumManager : Manager where
  guardianGovernance := 1
  nttCustody := 2
  admin := 1
  reserveCustodian := 2
  registeringAdmin := 3
  managerId := 0
  managerAddress := 7
  replayNamespace := 8
  transceiverEmitterId := 9
  instrumentAdmin := 6
  instrumentKey := 10
  tokenConfig := .lockUnlock
  factory := 2
  configEpoch := 0
  pendingAdmin := none

def rotatedManager : Manager := { quorumManager with factory := 3, configEpoch := 1 }

def store : Cid → Option Contract
  | 1 => some (.nttManager quorumManager)
  | 2 => some (.thirdParty .vetted [6] [] 6)
  | 3 => some (.thirdParty .vetted [6] [] 6)
  | 4 => some (.nttManager rotatedManager)
  | _ => none

def world : World where
  store := store
  guardianGovernance := 1
  nttCustody := 2
  acceptAdminSigned := fun _ _ => False
  managerAddressFor := fun _ _ _ => 7
  deploymentNamespaceFor := fun _ _ _ _ _ => 8

def setFactory : Tx :=
  .exercise 1 (.nttManager quorumManager) (.manager (.setFactory 3)) [1]
    [.create 4 (.nttManager rotatedManager)]

theorem setFactory_submitted : SubmittedBy world [1] setFactory :=
  Or.inr ⟨rfl, rfl, rfl, fun _ => ⟨_, rfl, rfl⟩⟩

theorem setFactory_valid : Valid world Pins.all 0 [1] setFactory := by
  refine .exercise rfl rfl (by decide) (fun _ => ⟨trivial, ?_⟩) ?_
  · intro child hmem; simp only [List.mem_singleton] at hmem; subst hmem
    exact .managerSetsFactory ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩ rfl rfl rfl
      (fun h => by cases h)
  · intro child hmem; simp only [List.mem_singleton] at hmem; subst hmem
    exact .create rfl (by decide) (by decide) (by unfold Ensure; decide)

theorem setFactory_vettedBodiesKeep : VettedBodiesKeep world setFactory := by
  refine .exercise (fun h => by simp [Contract.isVetted] at h) ?_
  intro child hmem; simp only [List.mem_singleton] at hmem; subst hmem; exact .create

theorem assumptions : Assumptions world := ⟨by decide, fun _ _ _ hsigned _ => hsigned.elim⟩

def genesisCids (cid : Cid) : Prop := cid = 1 ∨ cid = 2 ∨ cid = 3

def history : History world where
  genesis := genesisCids
  genesisSatisfiesInv := by
    intro cid contract hgenesis hstore
    rcases hgenesis with rfl | rfl | rfl
    · cases hstore
      exact ⟨by unfold Ensure; decide,
        fun _ => ⟨rfl, rfl, fun h => absurd h (by decide), fun _ => ⟨_, rfl, rfl⟩, rfl⟩⟩
    · cases hstore; exact ⟨trivial, trivial⟩
    · cases hstore; exact ⟨trivial, trivial⟩
  createdByTransaction := by
    intro cid contract hstore hnotGenesis
    match cid, hstore with
    | 1, _ => exact absurd (Or.inl rfl) hnotGenesis
    | 2, _ => exact absurd (Or.inr (Or.inl rfl)) hnotGenesis
    | 3, _ => exact absurd (Or.inr (Or.inr rfl)) hnotGenesis
    | 4, h =>
      cases h
      exact ⟨0, [1], setFactory, _, _, _, setFactory_submitted, setFactory_valid,
        setFactory_vettedBodiesKeep, .child .here (List.mem_singleton.mpr rfl)⟩

/-- The successor of a quorum-submitted SetFactory satisfies the invariant through
the history theorem, not through the genesis set. -/
theorem rotated_manager_satisfies_inv : Inv world (.nttManager rotatedManager) :=
  storeInv_of_history assumptions history 4 _ rfl

end QuorumSetFactory

end DamlLedger.Ntt.Witness
