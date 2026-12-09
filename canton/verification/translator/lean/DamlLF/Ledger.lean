import DamlLF.Builtins

/-!
Thin ledger layer for generated `Update` code. Retarget this file to the `DamlLedger` library when it lands.

* An active contract set of first-order `StoredContract`s.
* An authorization context: the authorizers of the current action.
* A foreign interface table: implementations for templates outside the generated program.
  Proofs quantify over this table to model attacker-written interface instances.
-/

namespace DamlLF

structure StoredContract where
  templateId : String
  payload : Value
  signatories : List Party
  observers : List Party
  deriving Repr, Inhabited

/-- A transaction tree event, as the Daml transaction tree shows it. Fetches are not events. -/
inductive LoggedEventKind where
  | created (templateId : String) (signatories : List Party) (payload : Value)
  /-- `templateId` is the template of the exercised contract, also for an interface choice. `target` and
  `targetPayload` are the exercised contract id and its stored payload; `argument` is the encoded choice argument. -/
  | exercised (templateId choiceName : String) (consuming : Bool) (controllers : List Party) (target : Nat)
      (targetPayload : Value) (argument : Option Value)
  deriving Repr, Inhabited

/-- An event with its depth: the number of enclosing exercises. Pre-order. -/
structure LoggedEvent where
  depth : Nat
  kind : LoggedEventKind
  deriving Repr, Inhabited

structure LedgerState where
  activeContracts : List (Nat × StoredContract)
  nextContractId : Nat
  ledgerTime : Timestamp
  events : List LoggedEvent := []
  deriving Inhabited

/-- An update of a foreign implementation: gets the authorizers, threads the ledger state. -/
abbrev ForeignUpdate (α : Type) := List Party → LedgerState → M (α × LedgerState)

/-- An interface instance of a template outside the generated program. Arguments and results are ledger values. -/
structure ForeignInterfaceInstance where
  view : Value → M Value
  pureMethod : String → Value → List Value → M Value
  updateMethod : String → Value → List Value → ForeignUpdate Value

/-- Keyed by template id, then interface id. -/
abbrev ForeignTable := String → String → Option ForeignInterfaceInstance

structure UpdateContext where
  authorizers : List Party
  foreign : ForeignTable
  /-- The number of enclosing exercises. -/
  depth : Nat := 0

/-- Daml-LF `Update`. A definition, not an abbreviation, so that instances on `Update α` are found. -/
def Update (α : Type) : Type := ReaderT UpdateContext (StateT LedgerState M) α

instance : Monad Update := inferInstanceAs (Monad (ReaderT UpdateContext (StateT LedgerState M)))

instance {α : Type} [DamlType α] : DamlType (Update α) where
  typeRep := .con "Update" [DamlType.typeRep α]
  compareValues _ _ := notComparable "Update"
  toValue _ := notSerializable "Update"
  fromValue _ := none

/-- A Daml-LF interface value: the underlying contract and, for foreign templates, its instance. -/
structure InterfaceValue where
  templateId : String
  payload : Value
  signatories : List Party
  observers : List Party
  foreignInstance : Option ForeignInterfaceInstance

instance : Inhabited InterfaceValue := ⟨⟨"", .unit, [], [], none⟩⟩

instance : DamlType InterfaceValue where
  typeRep := .con "Interface" []
  compareValues _ _ := notComparable "interface"
  toValue _ := notSerializable "interface"
  fromValue _ := none

namespace Ledger

def ofM {α : Type} (computation : M α) : Update α := fun _ state => do pure (← computation, state)

def fail {α : Type} (failure : DamlError) : Update α := ofM (throw failure)

def authorizers : Update (List Party) := fun context state => pure (context.authorizers, state)

def foreignTable : Update ForeignTable := fun context state => pure (context.foreign, state)

def getTime : Update Timestamp := fun _ state => pure (state.ledgerTime, state)

def withAuthorizers {α : Type} (parties : List Party) (body : Update α) : Update α :=
  fun context state => body { context with authorizers := parties } state

/-- The events a nested body adds, below `parentDepth`. A no-op for bodies built from this file's operations. -/
def nestedEvents (parentDepth : Nat) (before after : List LoggedEvent) : List LoggedEvent :=
  (after.drop before.length).map fun event => { event with depth := max event.depth (parentDepth + 1) }

/-- Runs a choice body: its authorizers, one level deeper. The body cannot rewrite or lift the parent's events. -/
def withBodyAuthorizers {α : Type} (parties : List Party) (body : Update α) : Update α :=
  fun context state => do
    let (result, after) ← body { context with authorizers := parties, depth := context.depth + 1 } state
    pure (result, { after with events := state.events ++ nestedEvents context.depth state.events after.events })

def logEvent (kind : LoggedEventKind) : Update Unit := fun context state =>
  pure ((), { state with events := state.events ++ [⟨context.depth, kind⟩] })

def runForeign {α : Type} (foreignUpdate : ForeignUpdate α) : Update α :=
  fun context state => foreignUpdate context.authorizers state

def partiesSubset (required granted : List Party) : Bool := required.all (fun party => granted.contains party)

def dedupParties (parties : List Party) : List Party := parties.foldl (fun kept party => if kept.contains party then kept else kept ++ [party]) []

def requireAuthorized (what : String) (required : List Party) : Update Unit := do
  if partiesSubset required (← authorizers) then pure ()
  else fail (.authorizationFailed s!"{what}: {repr (required.map Party.text)} not all authorized")

def lookupActive (contractId : Nat) : Update StoredContract := fun _ state =>
  match state.activeContracts.find? (fun entry => entry.1 == contractId) with
  | some entry => pure (entry.2, state)
  | none => throw (.contractNotActive contractId)

/-- A fetch needs an authorizer that is a stakeholder. -/
def requireStakeholderAuthorizer (stored : StoredContract) : Update Unit := do
  let granted ← authorizers
  if (stored.signatories ++ stored.observers).any (fun party => granted.contains party) then pure ()
  else fail (.authorizationFailed s!"fetch of {stored.templateId}: no authorizer is a stakeholder")

def createStored (stored : StoredContract) : Update Nat := do
  if stored.signatories.isEmpty then fail (.noSignatories stored.templateId)
  else
    requireAuthorized s!"create {stored.templateId}" stored.signatories
    logEvent (.created stored.templateId stored.signatories stored.payload)
    fun _ state =>
      let contractId := state.nextContractId
      pure (contractId, { state with
        activeContracts := state.activeContracts ++ [(contractId, stored)],
        nextContractId := contractId + 1 })

def archive (contractId : Nat) : Update Unit := fun _ state =>
  pure ((), { state with activeContracts := state.activeContracts.filter (fun entry => entry.1 != contractId) })

/-- `create @T payload`: evaluates `ensure`, signatories and observers, then checks authorization. -/
def createTemplate {α : Type} [DamlType α] (templateId : String) (precondition : α → M Bool)
    (signatories observers : α → M (List Party)) (payload : α) : Update (ContractId α) := do
  if !(← ofM (precondition payload)) then fail (.templatePreconditionViolated templateId)
  else
    let signatoryParties := dedupParties (← ofM (signatories payload))
    let observerParties := dedupParties (← ofM (observers payload))
    let encoded ← ofM (DamlType.toValue payload)
    let raw ← createStored ⟨templateId, encoded, signatoryParties, observerParties⟩
    pure ⟨raw⟩

/-- `fetch @T cid`. -/
def fetchTemplate {α : Type} [DamlType α] (templateId : String) (contractId : ContractId α) : Update α := do
  let stored ← lookupActive contractId.raw
  if stored.templateId != templateId then fail (.wronglyTypedContract templateId stored.templateId)
  else
    requireStakeholderAuthorizer stored
    match DamlType.fromValue stored.payload with
    | some payload => pure payload
    | none => fail (.wronglyTypedContract templateId "payload does not decode")

/-- The encoded choice argument; `none` when it does not encode. -/
def encodeArgument {β : Type} [DamlType β] (argument : β) : Option Value :=
  match DamlType.toValue argument with
  | .ok encoded => some encoded
  | .error _ => none

/--
`exercise @T choice cid arg`: the contract is active and of template `T`; the controllers are non-empty
and authorized; a consuming choice archives the contract; the body runs with signatories plus controllers.
`controllers` and `body` are the curried generated forms.
-/
def exerciseTemplate {α β ρ : Type} [DamlType α] [DamlType β] (templateId choiceName : String) (consuming : Bool)
    (signatories : α → M (List Party)) (controllers : α → M (β → M (List Party)))
    (body : ContractId α → M (α → M (β → M (Update ρ)))) (contractId : ContractId α) (argument : β) : Update ρ := do
  let stored ← lookupActive contractId.raw
  if stored.templateId != templateId then fail (.wronglyTypedContract templateId stored.templateId)
  else
    match (DamlType.fromValue stored.payload : Option α) with
    | none => fail (.wronglyTypedContract templateId "payload does not decode")
    | some payload =>
      let controllerParties ← ofM (bindM (controllers payload) fun controllersOf => controllersOf argument)
      if controllerParties.isEmpty then fail (.authorizationFailed s!"{templateId}.{choiceName}: no controllers")
      else
        requireAuthorized s!"exercise {templateId}.{choiceName}" controllerParties
        logEvent (.exercised templateId choiceName consuming controllerParties contractId.raw stored.payload
          (encodeArgument argument))
        if consuming then archive contractId.raw
        let signatoryParties ← ofM (signatories payload)
        let action ← ofM (bindM (body contractId) fun withThis => bindM (withThis payload) fun withArgument => withArgument argument)
        withBodyAuthorizers (dedupParties (signatoryParties ++ controllerParties)) action

/-- An interface value of a stored contract whose template is outside the generated program. -/
def foreignInterfaceValue (interfaceId : String) (stored : StoredContract) : Update InterfaceValue := do
  match (← foreignTable) stored.templateId interfaceId with
  | some foreignInstance =>
      pure ⟨stored.templateId, stored.payload, stored.signatories, stored.observers, some foreignInstance⟩
  | none => fail (.missingInterfaceInstance stored.templateId interfaceId)

/--
`fetch_interface @I cid`. `knownInstance` converts a stored contract of a generated template that implements `I`;
it returns `none` for other templates.
-/
def fetchInterface (interfaceId : String) (knownInstance : StoredContract → Option (M InterfaceValue))
    (contractId : Nat) : Update InterfaceValue := do
  let stored ← lookupActive contractId
  requireStakeholderAuthorizer stored
  match knownInstance stored with
  | some conversion => ofM conversion
  | none => foreignInterfaceValue interfaceId stored


def interfaceValueOf (interfaceId : String) (knownInstance : StoredContract → Option (M InterfaceValue))
    (stored : StoredContract) : Update InterfaceValue :=
  match knownInstance stored with
  | some conversion => ofM conversion
  | none => foreignInterfaceValue interfaceId stored

/-- `exercise_interface @I choice cid arg`: as `exerciseTemplate`, with the interface choice's controllers and body. -/
def exerciseInterfaceChoice {β ρ : Type} [DamlType β] (interfaceId choiceName : String) (consuming : Bool)
    (knownInstance : StoredContract → Option (M InterfaceValue))
    (controllers : InterfaceValue → M (β → M (List Party)))
    (body : ContractId InterfaceValue → M (InterfaceValue → M (β → M (Update ρ))))
    (contractId : ContractId InterfaceValue) (argument : β) : Update ρ := do
  let stored ← lookupActive contractId.raw
  let interfaceValue ← interfaceValueOf interfaceId knownInstance stored
  let controllerParties ← ofM (bindM (controllers interfaceValue) fun controllersOf => controllersOf argument)
  if controllerParties.isEmpty then fail (.authorizationFailed s!"{interfaceId}.{choiceName}: no controllers")
  else
    requireAuthorized s!"exercise {interfaceId}.{choiceName}" controllerParties
    logEvent (.exercised stored.templateId choiceName consuming controllerParties contractId.raw stored.payload
      (encodeArgument argument))
    if consuming then archive contractId.raw
    let action ← ofM (bindM (body contractId) fun withThis => bindM (withThis interfaceValue) fun withArgument => withArgument argument)
    withBodyAuthorizers (dedupParties (stored.signatories ++ controllerParties)) action

/-- `to_interface`: the interface value of a payload of a generated template. -/
def templateInterfaceValue {α : Type} [DamlType α] (templateId : String) (signatories observers : α → M (List Party))
    (payload : α) : M InterfaceValue :=
  bindM (DamlType.toValue payload) fun encoded =>
  bindM (signatories payload) fun signatoryParties =>
  bindM (observers payload) fun observerParties =>
  pureM ⟨templateId, encoded, dedupParties signatoryParties, dedupParties observerParties, none⟩

def decodeStored {α : Type} [DamlType α] (stored : StoredContract) (convert : α → M InterfaceValue) : M InterfaceValue :=
  match (DamlType.fromValue stored.payload : Option α) with
  | some payload => convert payload
  | none => failM (.wronglyTypedContract stored.templateId "payload does not decode")

def decodeInterfacePayload {α ρ : Type} [DamlType α] (interfaceValue : InterfaceValue) (implementation : α → M ρ) : M ρ :=
  match (DamlType.fromValue interfaceValue.payload : Option α) with
  | some payload => implementation payload
  | none => failM (.wronglyTypedContract interfaceValue.templateId "payload does not decode")

def decodeForeignResult {ρ : Type} [DamlType ρ] (encoded : Value) : M ρ :=
  match (DamlType.fromValue encoded : Option ρ) with
  | some decoded => pureM decoded
  | none => failM (.wronglyTypedContract "foreign interface result" "result does not decode")

def foreignView {ρ : Type} [DamlType ρ] (foreignInstance : ForeignInterfaceInstance) (interfaceValue : InterfaceValue) : M ρ :=
  bindM (foreignInstance.view interfaceValue.payload) decodeForeignResult

def foreignPureMethod {ρ : Type} [DamlType ρ] (foreignInstance : ForeignInterfaceInstance) (methodName : String)
    (interfaceValue : InterfaceValue) (arguments : List (M Value)) : M ρ :=
  bindM (mapM' id arguments) fun encodedArguments =>
  bindM (foreignInstance.pureMethod methodName interfaceValue.payload encodedArguments) decodeForeignResult

def foreignUpdateMethod {ρ : Type} [DamlType ρ] (foreignInstance : ForeignInterfaceInstance) (methodName : String)
    (interfaceValue : InterfaceValue) (arguments : List (M Value)) : Update ρ := do
  let encodedArguments ← ofM (mapM' id arguments)
  let encoded ← runForeign (foreignInstance.updateMethod methodName interfaceValue.payload encodedArguments)
  ofM (decodeForeignResult encoded)

/-- `from_required_interface`: only templates of the generated program are recognised. -/
def requiringInterfaceValue (_requiringId : String) (knownInstance : StoredContract → Option (M InterfaceValue))
    (interfaceValue : InterfaceValue) : Option InterfaceValue :=
  match knownInstance ⟨interfaceValue.templateId, interfaceValue.payload, interfaceValue.signatories, interfaceValue.observers⟩ with
  | some _ => some interfaceValue
  | none => none

def ledgerTimeLt (bound : Timestamp) : Update Bool := do
  pure (decide ((← getTime).microseconds < bound.microseconds))

def arithmeticErrorTypeId : String := "daml-prim-DA-Exception-ArithmeticError:DA.Exception.ArithmeticError:ArithmeticError"

/-- `try`: a thrown exception (or arithmetic error) rolls back the body's ledger effects and runs the handler. -/
def tryCatch {ρ : Type} (body : Update ρ) (handler : AnyException → M (Option (Update ρ))) : Update ρ :=
  fun context state =>
    let recover (exception : AnyException) (original : DamlError) : M (ρ × LedgerState) :=
      match handler exception with
      | .ok (some recovery) => recovery context state
      | .ok none => .error original
      | .error failure => .error failure
    match body context state with
    | .ok result => .ok result
    | .error (.thrown exceptionType message) => recover ⟨exceptionType, message⟩ (.thrown exceptionType message)
    | .error (.arithmetic message) => recover ⟨arithmeticErrorTypeId, message⟩ (.arithmetic message)
    | .error failure => .error failure

/-- A top-level submission: `update` runs with the `actAs` parties as authorizers. Failure leaves `state` unchanged. -/
def runSubmission {α : Type} (actAs : List Party) (foreign : ForeignTable) (update : Update α) (state : LedgerState) :
    M (α × LedgerState) :=
  update { authorizers := actAs, foreign } state

/-- The foreign table with no instances: every interface value comes from a generated template. -/
def noForeignInstances : ForeignTable := fun _ _ => none

end Ledger

end DamlLF
