/-
Daml ledger library: transaction trees, the Daml authorization rules, an
`Update` interpreter, and two library theorems.

Authorization rules (Daml ledger model, "Authorization"):
* `create c` needs every signatory of `c` in the authorizing set; `ensure` is checked.
* `fetch c` needs one authorizer that is a stakeholder of `c`.
* `exercise c ch` needs every controller in the authorizing set. The choice body
  runs with the signatories of `c` plus the controllers, and nothing else.
* A consuming exercise archives `c`; `archive` is the consuming `Archive` choice.
* An abort anywhere discards the whole transaction.
-/
namespace DamlLedger

abbrev Party := Nat
abbrev Cid := Nat

/-- The template semantics a set of Daml packages fixes. `controllers` is `none`
when the choice does not belong to the contract's template or interfaces. -/
structure LedgerSpec (Contract Choice : Type) where
  signatories : Contract → List Party
  observers : Contract → List Party
  controllers : Contract → Choice → Option (List Party)
  consuming : Choice → Bool
  ensure : Contract → Bool
  archiveChoice : Choice

inductive Node (Contract Choice : Type) where
  | create (cid : Cid) (contract : Contract)
  | fetch (cid : Cid) (contract : Contract)
  | exercise (cid : Cid) (contract : Contract) (choice : Choice) (actors : List Party)
      (children : List (Node Contract Choice))

variable {Contract Choice : Type}

/-- Parties whose authority the node itself consumes. -/
def Node.requiredAuthorizers (spec : LedgerSpec Contract Choice) :
    Node Contract Choice → List Party
  | .create _ contract => spec.signatories contract
  | .fetch _ _ => []
  | .exercise _ _ _ actors _ => actors

/-- Declarative Daml authorization of a transaction tree under `authorizers`. -/
inductive WellAuthorized (spec : LedgerSpec Contract Choice) :
    List Party → Node Contract Choice → Prop
  | create {authorizers cid contract} :
      (∀ party ∈ spec.signatories contract, party ∈ authorizers) →
      spec.ensure contract = true →
      WellAuthorized spec authorizers (.create cid contract)
  | fetch {authorizers cid contract} :
      (∃ party ∈ authorizers, party ∈ spec.signatories contract ++ spec.observers contract) →
      WellAuthorized spec authorizers (.fetch cid contract)
  | exercise {authorizers cid contract choice actors children} :
      spec.controllers contract choice = some actors →
      (∀ party ∈ actors, party ∈ authorizers) →
      (∀ child ∈ children, WellAuthorized spec (spec.signatories contract ++ actors) child) →
      WellAuthorized spec authorizers (.exercise cid contract choice actors children)

/-- `Within spec rootAuth root auth node`: `node` occurs in `root` and runs under `auth`. -/
inductive Within (spec : LedgerSpec Contract Choice) (rootAuthorizers : List Party)
    (root : Node Contract Choice) : List Party → Node Contract Choice → Prop
  | here : Within spec rootAuthorizers root rootAuthorizers root
  | child {authorizers cid contract choice actors children child} :
      Within spec rootAuthorizers root authorizers (.exercise cid contract choice actors children) →
      child ∈ children →
      Within spec rootAuthorizers root (spec.signatories contract ++ actors) child

theorem WellAuthorized.within {spec : LedgerSpec Contract Choice} {rootAuthorizers root}
    (hroot : WellAuthorized spec rootAuthorizers root) :
    ∀ {authorizers node}, Within spec rootAuthorizers root authorizers node →
      WellAuthorized spec authorizers node := by
  intro authorizers node hwithin
  induction hwithin with
  | here => exact hroot
  | child _ hmem ih =>
    cases ih with
    | exercise _ _ hchildren => exact hchildren _ hmem

/-- Some exercise above `node` (or `node` itself) acts on a contract that `party` signs. -/
def SignedAncestor (spec : LedgerSpec Contract Choice) (rootAuthorizers : List Party)
    (root : Node Contract Choice) (party : Party) : Prop :=
  ∃ authorizers cid contract choice actors children,
    Within spec rootAuthorizers root authorizers (.exercise cid contract choice actors children) ∧
    party ∈ spec.signatories contract

/-- Authority non-amplification. A party in the authorizing set of any node in a
well-authorized tree is a submitter, or signs a contract that an enclosing
exercise acts on. Daml has no other source of authority. -/
theorem authority_provenance {spec : LedgerSpec Contract Choice} {rootAuthorizers root}
    (hroot : WellAuthorized spec rootAuthorizers root) :
    ∀ {authorizers node}, Within spec rootAuthorizers root authorizers node →
      ∀ party ∈ authorizers,
        party ∈ rootAuthorizers ∨ SignedAncestor spec rootAuthorizers root party := by
  intro authorizers node hwithin
  induction hwithin with
  | here => intro party hparty; exact Or.inl hparty
  | @child authorizers cid contract choice actors children child hparent hmem ih =>
    intro party hparty
    rcases List.mem_append.mp hparty with hsig | hactor
    · exact Or.inr ⟨authorizers, cid, contract, choice, actors, children, hparent, hsig⟩
    · have hwa := hroot.within hparent
      cases hwa with
      | exercise _ hactors _ => exact ih party (hactors party hactor)

/-- Corollary for the node's own requirement: every party a node needs is a
submitter or a signatory of an enclosing exercised contract. -/
theorem required_authorizer_provenance {spec : LedgerSpec Contract Choice} {rootAuthorizers root}
    (hroot : WellAuthorized spec rootAuthorizers root) {authorizers node}
    (hwithin : Within spec rootAuthorizers root authorizers node) :
    ∀ party ∈ node.requiredAuthorizers spec,
      party ∈ rootAuthorizers ∨ SignedAncestor spec rootAuthorizers root party := by
  intro party hparty
  have hwa := hroot.within hwithin
  apply authority_provenance hroot hwithin
  cases hwa with
  | create hsigs _ => exact hsigs party hparty
  | fetch _ => simp [Node.requiredAuthorizers] at hparty
  | exercise _ hactors _ => exact hactors party hparty

/-! ## Operational semantics -/

/-- Daml `Update` as a free monad; continuations receive the new contract id or
the fetched contract. Exercise results are not threaded. -/
inductive Update (Contract Choice : Type) where
  | done
  | abort
  | create (contract : Contract) (next : Cid → Update Contract Choice)
  | fetch (cid : Cid) (next : Contract → Update Contract Choice)
  | exercise (cid : Cid) (choice : Choice) (next : Update Contract Choice)

/-- Daml `archive cid`: the consuming `Archive` choice. -/
def Update.archive (spec : LedgerSpec Contract Choice) (cid : Cid)
    (next : Update Contract Choice) : Update Contract Choice :=
  .exercise cid spec.archiveChoice next

structure LedgerState (Contract : Type) where
  active : List (Cid × Contract)
  nextCid : Cid

def LedgerState.lookupActive (state : LedgerState Contract) (cid : Cid) : Option Contract :=
  (state.active.find? (fun entry => entry.1 == cid)).map (·.2)

def LedgerState.removeActive (state : LedgerState Contract) (cid : Cid) : LedgerState Contract :=
  { state with active := state.active.filter (fun entry => entry.1 != cid) }

def allAuthorized (parties authorizers : List Party) : Bool :=
  parties.all (fun party => decide (party ∈ authorizers))

theorem allAuthorized_iff {parties authorizers : List Party} :
    allAuthorized parties authorizers = true ↔ ∀ party ∈ parties, party ∈ authorizers := by
  simp [allAuthorized]

abbrev Runner (Contract Choice : Type) :=
  List Party → Update Contract Choice → LedgerState Contract →
    Option (List (Node Contract Choice) × LedgerState Contract)

/-- One level of interpretation. Nested choice bodies go to `nested`. -/
def interpretStep (spec : LedgerSpec Contract Choice)
    (body : Contract → Choice → Update Contract Choice)
    (nested : Runner Contract Choice) (authorizers : List Party) :
    Update Contract Choice → LedgerState Contract →
      Option (List (Node Contract Choice) × LedgerState Contract)
  | .done, state => some ([], state)
  | .abort, _ => none
  | .create contract next, state =>
    if allAuthorized (spec.signatories contract) authorizers && spec.ensure contract then
      let cid := state.nextCid
      match interpretStep spec body nested authorizers (next cid)
          { active := (cid, contract) :: state.active, nextCid := cid + 1 } with
      | some (nodes, final) => some (.create cid contract :: nodes, final)
      | none => none
    else none
  | .fetch cid next, state =>
    match state.lookupActive cid with
    | none => none
    | some contract =>
      if (spec.signatories contract ++ spec.observers contract).any
          (fun party => decide (party ∈ authorizers)) then
        match interpretStep spec body nested authorizers (next contract) state with
        | some (nodes, final) => some (.fetch cid contract :: nodes, final)
        | none => none
      else none
  | .exercise cid choice next, state =>
    match state.lookupActive cid with
    | none => none
    | some contract =>
      match spec.controllers contract choice with
      | none => none
      | some actors =>
        if allAuthorized actors authorizers then
          let afterArchive := if spec.consuming choice then state.removeActive cid else state
          match nested (spec.signatories contract ++ actors) (body contract choice) afterArchive with
          | none => none
          | some (children, afterBody) =>
            match interpretStep spec body nested authorizers next afterBody with
            | none => none
            | some (nodes, final) =>
              some (.exercise cid contract choice actors children :: nodes, final)
        else none

/-- Interpreter with a bound on choice nesting depth. -/
def interpret (spec : LedgerSpec Contract Choice)
    (body : Contract → Choice → Update Contract Choice) : Nat → Runner Contract Choice
  | 0 => fun _ _ _ => none
  | depth + 1 => fun authorizers program state =>
    interpretStep spec body (interpret spec body depth) authorizers program state

/-- Submit a transaction: commit its final state, or keep the old one on abort. -/
def submit (spec : LedgerSpec Contract Choice)
    (body : Contract → Choice → Update Contract Choice) (depth : Nat)
    (submitters : List Party) (program : Update Contract Choice)
    (state : LedgerState Contract) : LedgerState Contract :=
  match interpret spec body depth submitters program state with
  | some (_, final) => final
  | none => state

theorem interpretStep_wellAuthorized (spec : LedgerSpec Contract Choice)
    (body : Contract → Choice → Update Contract Choice) (nested : Runner Contract Choice)
    (hnested : ∀ authorizers program state nodes final,
      nested authorizers program state = some (nodes, final) →
        ∀ node ∈ nodes, WellAuthorized spec authorizers node) :
    ∀ (program : Update Contract Choice) (authorizers : List Party) (state nodes final),
      interpretStep spec body nested authorizers program state = some (nodes, final) →
        ∀ node ∈ nodes, WellAuthorized spec authorizers node := by
  intro program
  induction program with
  | done =>
    intro authorizers state nodes final h node hnode
    simp [interpretStep] at h
    obtain ⟨rfl, -⟩ := h
    simp at hnode
  | abort =>
    intro authorizers state nodes final h
    simp [interpretStep] at h
  | create contract next ih =>
    intro authorizers state nodes final h node hnode
    simp only [interpretStep] at h
    split at h
    · rename_i hcheck
      simp only [Bool.and_eq_true] at hcheck
      split at h
      · rename_i rest final' hrest
        simp only [Option.some.injEq, Prod.mk.injEq] at h
        obtain ⟨rfl, -⟩ := h
        rcases List.mem_cons.mp hnode with rfl | hmem
        · exact .create (allAuthorized_iff.mp hcheck.1) hcheck.2
        · exact ih _ _ _ _ _ hrest node hmem
      · simp at h
    · simp at h
  | fetch cid next ih =>
    intro authorizers state nodes final h node hnode
    simp only [interpretStep] at h
    split at h
    · simp at h
    · rename_i contract _
      split at h
      · rename_i hany
        split at h
        · rename_i rest final' hrest
          simp only [Option.some.injEq, Prod.mk.injEq] at h
          obtain ⟨rfl, -⟩ := h
          rcases List.mem_cons.mp hnode with rfl | hmem
          · simp only [List.any_eq_true, decide_eq_true_eq] at hany
            obtain ⟨party, hmem', hauth⟩ := hany
            exact .fetch ⟨party, hauth, hmem'⟩
          · exact ih _ _ _ _ _ hrest node hmem
        · simp at h
      · simp at h
  | exercise cid choice next ih =>
    intro authorizers state nodes final h node hnode
    simp only [interpretStep] at h
    split at h
    · simp at h
    · rename_i contract _
      split at h
      · simp at h
      · rename_i actors hcontrollers
        split at h
        · rename_i hauth
          split at h
          · simp at h
          · rename_i children afterBody hbody
            split at h
            · simp at h
            · rename_i rest final' hrest
              simp only [Option.some.injEq, Prod.mk.injEq] at h
              obtain ⟨rfl, -⟩ := h
              rcases List.mem_cons.mp hnode with rfl | hmem
              · exact .exercise hcontrollers (allAuthorized_iff.mp hauth)
                  (hnested _ _ _ _ _ hbody)
              · exact ih _ _ _ _ hrest node hmem
        · simp at h

/-- Library theorem: every transaction the interpreter accepts is well-authorized
under the submitters; each nested body ran with exactly signatories plus controllers. -/
theorem interpret_wellAuthorized (spec : LedgerSpec Contract Choice)
    (body : Contract → Choice → Update Contract Choice) :
    ∀ depth authorizers program state nodes final,
      interpret spec body depth authorizers program state = some (nodes, final) →
        ∀ node ∈ nodes, WellAuthorized spec authorizers node := by
  intro depth
  induction depth with
  | zero => intro authorizers program state nodes final h; simp [interpret] at h
  | succ depth ih =>
    intro authorizers program state nodes final h
    exact interpretStep_wellAuthorized spec body _ ih program authorizers state nodes final h

/-- Library theorem: atomicity. An aborted transaction leaves the ledger state as it
was, including contracts its earlier steps created or archived. -/
theorem submit_of_abort (spec : LedgerSpec Contract Choice)
    (body : Contract → Choice → Update Contract Choice) (depth : Nat)
    (submitters : List Party) (program : Update Contract Choice) (state : LedgerState Contract)
    (habort : interpret spec body depth submitters program state = none) :
    submit spec body depth submitters program state = state := by
  simp [submit, habort]

/-- A create followed by an abort leaves no trace. -/
theorem create_then_abort_commits_nothing (spec : LedgerSpec Contract Choice)
    (body : Contract → Choice → Update Contract Choice) (depth : Nat)
    (submitters : List Party) (contract : Contract) (state : LedgerState Contract) :
    submit spec body (depth + 1) submitters (.create contract (fun _ => .abort)) state = state := by
  apply submit_of_abort
  simp only [interpret, interpretStep]
  split <;> simp

/-- An abort inside a nested choice body aborts the whole transaction. -/
theorem nested_abort_aborts (spec : LedgerSpec Contract Choice)
    (body : Contract → Choice → Update Contract Choice) (nested : Runner Contract Choice)
    (authorizers : List Party) (cid : Cid) (choice : Choice) (next : Update Contract Choice)
    (state : LedgerState Contract)
    (hnested : ∀ contract, state.lookupActive cid = some contract →
      ∀ bodyAuthorizers afterArchive, nested bodyAuthorizers (body contract choice) afterArchive = none) :
    interpretStep spec body nested authorizers (.exercise cid choice next) state = none := by
  simp only [interpretStep]
  split
  · rfl
  · rename_i contract hlookup
    split
    · rfl
    · split
      · simp [hnested contract hlookup]
      · rfl

theorem removeActive_lookup (state : LedgerState Contract) (cid : Cid) :
    (state.removeActive cid).lookupActive cid = none := by
  simp only [LedgerState.removeActive, LedgerState.lookupActive, Option.map_eq_none_iff,
    List.find?_eq_none, List.mem_filter, bne_iff_ne, ne_eq, beq_iff_eq]
  intro entry hentry
  exact hentry.2

/-- A consuming exercise archives its contract before the body runs. -/
theorem consuming_exercise_archives (state : LedgerState Contract) (cid : Cid)
    (consuming : Bool) (hconsuming : consuming = true) :
    (if consuming then state.removeActive cid else state).lookupActive cid = none := by
  simp [hconsuming, removeActive_lookup]

end DamlLedger
