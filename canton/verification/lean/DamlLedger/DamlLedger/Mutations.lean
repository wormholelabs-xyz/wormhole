/-
Mutation check: switch off `requireCanonicalFactory` in SetFactoryByVaa
(Manager.daml:935) and the authority-flow theorem fails. The witness is two
transactions with clean submitters over a store that satisfies every other
hypothesis. The first rotates a quorum-administered burn/mint manager onto an
attacker factory whose view admin is gg. The second is an ordinary Transfer
whose burn hands gg authority to the attacker's code.
-/
import DamlLedger.AuthorityFlow

namespace DamlLedger.Ntt.Mutation

open DamlLedger DamlLedger.Ntt

def guardianGovernance : Party := 1
def nttCustody : Party := 2
def attacker : Party := 3
def user : Party := 4
def executor : Party := 5

def rotationUnpinned : Pins := { canonicalFactoryOnRotation := false }

def quorumManager : Manager where
  guardianGovernance := guardianGovernance
  nttCustody := nttCustody
  admin := guardianGovernance
  reserveCustodian := nttCustody
  registeringAdmin := attacker
  managerId := 0
  managerAddress := 7
  replayNamespace := 8
  transceiverEmitterId := 9
  instrumentAdmin := guardianGovernance
  instrumentKey := 10
  tokenConfig := .burnMint
  factory := 2
  configEpoch := 0
  pendingAdmin := none

def attackerFactory : Contract := .thirdParty .unvetted [attacker] [] guardianGovernance

def rotatedManager : Manager := { quorumManager with factory := 3 }

def store : Cid → Option Contract
  | 1 => some (.nttManager quorumManager)
  | 2 => some (.canonicalCoinFactory guardianGovernance)
  | 3 => some attackerFactory
  | 5 => some (.nttManager rotatedManager)
  | _ => none

def world : World where
  store := store
  guardianGovernance := guardianGovernance
  nttCustody := nttCustody
  acceptAdminSigned := fun _ _ => False
  managerAddressFor := fun _ _ _ => 7
  deploymentNamespaceFor := fun _ _ _ _ _ => 8

/-- SetFactoryByVaa onto the attacker factory. -/
def rotation : Tx :=
  .exercise 1 (.nttManager quorumManager) (.manager (.setFactoryByVaa executor 3)) [executor]
    [.create 5 (.nttManager rotatedManager)]

def attackerBurn : Tx :=
  .exercise 3 attackerFactory
    (.iface (.burnMintFactoryBurnMint guardianGovernance 10 [user])) [guardianGovernance, user] []

/-- A user's outbound Transfer on the rotated manager. -/
def transfer : Tx :=
  .exercise 5 (.nttManager rotatedManager) (.manager (.transfer user)) [user] [attackerBurn]

theorem world_assumptions : Assumptions world where
  custodyIsNotGuardianGovernance := by decide
  quorumVetsFactory := fun _ _ _ hsigned _ => hsigned.elim

theorem genesis_manager_satisfies_inv : Inv world (.nttManager quorumManager) := by
  refine ⟨by unfold Ensure; decide, fun _ => ⟨rfl, rfl, fun _ => ⟨rfl, rfl⟩, fun _ => ⟨_, rfl, rfl⟩, rfl⟩⟩

theorem rotation_valid : Valid world rotationUnpinned 0 [executor] rotation := by
  refine .exercise rfl rfl (by decide) (fun _ => ⟨trivial, ?_⟩) ?_
  · intro child hmem
    simp only [List.mem_singleton] at hmem
    subst hmem
    exact .managerRotatesFactory rfl ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩ rfl rfl rfl
      (fun h => by simp [rotationUnpinned] at h)
  · intro child hmem
    simp only [List.mem_singleton] at hmem
    subst hmem
    exact .create rfl (by decide) (by decide) (by unfold Ensure; decide)

theorem transfer_valid : Valid world rotationUnpinned 0 [user] transfer := by
  refine .exercise rfl rfl (by decide) (fun _ => ⟨trivial, ?_⟩) ?_
  · intro child hmem
    simp only [List.mem_singleton] at hmem
    subst hmem
    exact .managerBurns rfl
  · intro child hmem
    simp only [List.mem_singleton] at hmem
    subst hmem
    exact .exercise rfl rfl (by decide) (fun h => by simp [attackerFactory, Contract.isOpaque] at h)
      (fun _ h => by simp at h)

theorem vettedBodiesKeep_transfer : VettedBodiesKeep world transfer :=
  .exercise (fun h => by simp [Contract.isVetted] at h)
    (fun child hmem => by
      simp only [List.mem_singleton] at hmem
      subst hmem
      exact .exercise (fun h => by simp [attackerFactory, Contract.isVetted] at h)
        (fun _ h => by simp at h))

theorem vettedBodiesKeep_rotation : VettedBodiesKeep world rotation :=
  .exercise (fun h => by simp [Contract.isVetted] at h)
    (fun child hmem => by
      simp only [List.mem_singleton] at hmem
      subst hmem
      exact .create)

/-- With the rotation pin removed, every hypothesis of `authority_flow` holds
except the pin, and the conclusion fails: unvetted code holds gg authority. -/
theorem rotation_pin_is_load_bearing :
    Assumptions world ∧
    Clean world [executor] ∧ Valid world rotationUnpinned 0 [executor] rotation ∧
    VettedBodiesKeep world rotation ∧
    Reach 0 [executor] .submitted rotation 1 (signatories (.nttManager quorumManager) ++ [executor])
      (.honestBody 1 (.nttManager quorumManager) (.manager (.setFactoryByVaa executor 3)) [executor])
      (.create 5 (.nttManager rotatedManager)) ∧
    Clean world [user] ∧ Valid world rotationUnpinned 0 [user] transfer ∧
    VettedBodiesKeep world transfer ∧
    Reach 0 [user] .submitted transfer 5 (signatories (.nttManager rotatedManager) ++ [user])
      (.honestBody 5 (.nttManager rotatedManager) (.manager (.transfer user)) [user]) attackerBurn ∧
    TargetsUnvettedCode attackerBurn ∧ UsesProtectedAuthority world attackerBurn := by
  refine ⟨world_assumptions, by unfold Clean; decide, rotation_valid, vettedBodiesKeep_rotation, ?_,
    by unfold Clean; decide,
    transfer_valid, vettedBodiesKeep_transfer, ?_, rfl, Or.inl (by decide)⟩
  · exact .child .here (by simp)
  · have hreach := Reach.child (rootBound := 0) (rootAuthorizers := [user])
      (rootOrigin := .submitted) (root := transfer) .here (child := attackerBurn) (by simp)
    simpa [Origin.ofExercise, attackerFactory, Contract.isOpaque] using hreach

/-- With every pin on, the same rotation is not a valid transaction. -/
theorem rotation_rejected_with_pin : ¬ Valid world Pins.all 0 [executor] rotation := by
  intro hvalid
  cases hvalid with
  | exercise _ _ _ hconforms _ =>
    have hemits := (hconforms rfl).2 _ (List.mem_singleton.mpr rfl)
    cases hemits with
    | managerKeepsConfiguration hkeeps => simp [ManagerChoice.KeepsAdminAndFactory] at hkeeps
    | managerRotatesFactory _ _ _ _ _ hcanonical =>
      have hstore := hcanonical rfl
      simp [world, store, attackerFactory] at hstore

end DamlLedger.Ntt.Mutation
