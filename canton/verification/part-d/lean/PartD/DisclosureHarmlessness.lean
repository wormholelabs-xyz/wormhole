/-! Item 3: a disclosed-contract blob can make a transaction fail, never succeed with other semantics.

A choice body reads contracts by id (`fetch`, `exercise`). The disclosure service supplies blobs that the submitter's
engine uses for these reads (Replay.daml:51-53, State.daml:207-208: "a stale or wrong node only fails"). The engine
lookup is an arbitrary function here: disclosure blobs, a stale cache, or a forgery.

Canton assumptions (named hypotheses below, not axioms):
* `ContractIdBindsContents`: a contract id authenticates at most one contract instance (the id suffix is a hash of the
  instance; each validating participant checks it for a disclosed contract).
* `ActiveContractsAuthenticate`: each active contract authenticates under its own id.
* Acceptance: each contract the transaction reads authenticates under its id and is active. The confirmers of the
  contract's signatories check activeness. -/

namespace PartD.DisclosureHarmlessness

/-- The contract reads of a choice body, then a result or an abort. -/
inductive ContractReadingProgram (Contract Result : Type) where
  | finish (result : Result)
  | abort
  | fetchThen (contractId : Nat) (continueWith : Contract → ContractReadingProgram Contract Result)

/-- Run a program against a contract lookup. Returns the result and the contracts it read. -/
def runWithContractLookup {Contract Result : Type} (lookupContract : Nat → Option Contract) :
    ContractReadingProgram Contract Result → Option (Result × List (Nat × Contract))
  | .finish result => some (result, [])
  | .abort => none
  | .fetchThen contractId continueWith =>
    match lookupContract contractId with
    | none => none
    | some contract =>
      (runWithContractLookup lookupContract (continueWith contract)).map
        (fun outcome => (outcome.1, (contractId, contract) :: outcome.2))

/-- Canton: a contract id authenticates at most one contract instance. -/
def ContractIdBindsContents {Contract : Type} (authenticates : Nat → Contract → Prop) : Prop :=
  ∀ contractId first second, authenticates contractId first → authenticates contractId second → first = second

/-- Each active contract authenticates under its own id. -/
def ActiveContractsAuthenticate {Contract : Type} (authenticates : Nat → Contract → Prop)
    (activeContracts : Nat → Option Contract) : Prop :=
  ∀ contractId contract, activeContracts contractId = some contract → authenticates contractId contract

/-- Canton acceptance: each read contract authenticates under its id and is active. -/
def ReadContractsAreAccepted {Contract : Type} (authenticates : Nat → Contract → Prop)
    (activeContracts : Nat → Option Contract) (readContracts : List (Nat × Contract)) : Prop :=
  ∀ read ∈ readContracts, authenticates read.1 read.2 ∧ (activeContracts read.1).isSome = true

/-- Main theorem. If a run against any lookup (disclosure blobs included) is accepted, the run against the true active
contract set gives the same result and reads the same contracts. -/
theorem accepted_run_with_any_lookup_equals_run_on_active_contracts {Contract Result : Type}
    (authenticates : Nat → Contract → Prop) (activeContracts : Nat → Option Contract)
    (hBinding : ContractIdBindsContents authenticates)
    (hActiveAuthentic : ActiveContractsAuthenticate authenticates activeContracts)
    (untrustedLookup : Nat → Option Contract) (program : ContractReadingProgram Contract Result)
    (result : Result) (readContracts : List (Nat × Contract))
    (hRun : runWithContractLookup untrustedLookup program = some (result, readContracts))
    (hAccepted : ReadContractsAreAccepted authenticates activeContracts readContracts) :
    runWithContractLookup activeContracts program = some (result, readContracts) := by
  induction program generalizing result readContracts with
  | finish finalResult => exact hRun
  | abort => cases hRun
  | fetchThen contractId continueWith ih =>
    unfold runWithContractLookup at hRun ⊢
    cases hUntrusted : untrustedLookup contractId with
    | none => simp [hUntrusted] at hRun
    | some contract =>
      simp only [hUntrusted] at hRun
      cases hRest : runWithContractLookup untrustedLookup (continueWith contract) with
      | none => simp [hRest] at hRun
      | some restOutcome =>
        simp only [hRest, Option.map_some, Option.some.injEq] at hRun
        obtain ⟨hResult, hReads⟩ := Prod.mk.inj hRun
        subst hResult hReads
        have hHead := hAccepted (contractId, contract) List.mem_cons_self
        obtain ⟨activeContract, hActive⟩ := Option.isSome_iff_exists.1 hHead.2
        have hSame : activeContract = contract :=
          hBinding contractId activeContract contract (hActiveAuthentic contractId activeContract hActive) hHead.1
        subst hSame
        simp only [hActive]
        have hTail : ReadContractsAreAccepted authenticates activeContracts restOutcome.2 :=
          fun read hRead => hAccepted read (List.mem_cons_of_mem _ hRead)
        rw [ih activeContract restOutcome.1 restOutcome.2 (by rw [hRest]) hTail]
        rfl

/-- A forged blob (wrong contents for its id) or a stale blob (archived contract) among the reads is rejected. -/
theorem forged_or_stale_read_is_rejected {Contract : Type} (authenticates : Nat → Contract → Prop)
    (activeContracts : Nat → Option Contract) (readContracts : List (Nat × Contract)) (read : Nat × Contract)
    (hRead : read ∈ readContracts)
    (hForgedOrStale : ¬ authenticates read.1 read.2 ∨ activeContracts read.1 = none) :
    ¬ ReadContractsAreAccepted authenticates activeContracts readContracts := by
  intro hAccepted
  obtain ⟨hAuthentic, hActive⟩ := hAccepted read hRead
  rcases hForgedOrStale with hForged | hStale
  · exact hForged hAuthentic
  · rw [hStale] at hActive; cases hActive

/-- The hypotheses of the main theorem are satisfiable: ids that equal their contract. -/
theorem disclosure_hypotheses_are_satisfiable :
    ContractIdBindsContents (fun (contractId : Nat) (contract : Nat) => contractId = contract) ∧
    ActiveContractsAuthenticate (fun (contractId : Nat) (contract : Nat) => contractId = contract)
      (fun contractId => if contractId < 3 then some contractId else none) := by
  refine ⟨fun contractId first second hFirst hSecond => hFirst.symm.trans hSecond, ?_⟩
  intro contractId contract hActive
  by_cases hBelow : contractId < 3
  · simp only [hBelow, ite_true, Option.some.injEq] at hActive; exact hActive
  · simp [hBelow] at hActive

end PartD.DisclosureHarmlessness
