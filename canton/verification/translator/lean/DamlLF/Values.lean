/-!
Daml-LF runtime values for generated code.

A Daml-LF expression of type `τ` becomes a Lean term of type `M ⟦τ⟧`.
`M` is `Except DamlError`: Daml-LF evaluation is strict and can fail.
A Daml-LF function type `a -> b` becomes `⟦a⟧ → M ⟦b⟧`.
-/

namespace DamlLF

/-- A Daml-LF evaluation failure. -/
inductive DamlError where
  /-- The `ERROR` builtin. -/
  | userError (message : String)
  /-- `throw` of an exception value. -/
  | thrown (exceptionType : String) (message : String)
  /-- Int64 or Numeric overflow, division by zero, precision loss. -/
  | arithmetic (message : String)
  /-- Recursion deeper than the fuel bound of the generated code. -/
  | outOfFuel
  /-- A `case` without a matching alternative. -/
  | matchFailure
  | contractNotActive (contractId : Nat)
  | wronglyTypedContract (expected : String) (actual : String)
  | authorizationFailed (message : String)
  | templatePreconditionViolated (templateId : String)
  | noSignatories (templateId : String)
  | missingInterfaceInstance (templateId : String) (interfaceId : String)
  /-- An operation on a value kind that Daml-LF rejects at run time, e.g. comparing functions. -/
  | invalidOperation (message : String)
  deriving Repr, DecidableEq, Inhabited

universe u v

abbrev M (α : Type u) := Except DamlError α

/-- Bind across universes: generated code binds small values while building dictionaries of a larger universe. -/
@[inline] def bindM {α : Type u} {β : Type v} (computation : M α) (continuation : α → M β) : M β :=
  match computation with
  | .ok value => continuation value
  | .error failure => .error failure

@[inline] def pureM {α : Type u} (value : α) : M α := .ok value

@[inline] def failM {α : Type u} (failure : DamlError) : M α := .error failure

/-- `thenCompare first rest`: `first`, or `rest ()` when `first` is `eq`. -/
@[inline] def thenCompare (first : M Ordering) (rest : Unit → M Ordering) : M Ordering :=
  bindM first fun ordering => if ordering == .eq then rest () else pureM ordering

/-- Fuel of a recursive group of generated definitions: the maximum call depth. -/
def defaultFuel : Nat := 1000000

/-- Daml-LF struct `<key: k, value: v>` (result of `TEXTMAP_TO_LIST`). -/
structure KeyValue (κ : Type u) (α : Type v) where
  key : κ
  value : α

def int64MinValue : Int := -9223372036854775808
def int64MaxValue : Int := 9223372036854775807

/-- Daml-LF `Int64`. Generated code keeps every value in `int64MinValue ..= int64MaxValue`. -/
abbrev Int64 := Int

/-- Daml-LF `Numeric n`: the value `mantissa / 10^scale`. `|mantissa| < 10^38`. -/
structure Numeric (scale : Nat) where
  mantissa : Int
  deriving DecidableEq, Repr, Inhabited

def numericMantissaBound : Int := 10 ^ 38

structure Party where
  text : String
  deriving DecidableEq, Repr, Inhabited

/-- Microseconds since 1970-01-01T00:00:00Z. -/
structure Timestamp where
  microseconds : Int
  deriving DecidableEq, Repr, Inhabited

/-- Days since 1970-01-01. -/
structure Date where
  days : Int
  deriving DecidableEq, Repr, Inhabited

structure ContractId (α : Type) where
  raw : Nat
  deriving DecidableEq, Repr, Inhabited

/-- Daml-LF `TextMap`: entries with strictly ascending keys. -/
structure TextMap (α : Type) where
  entries : List (String × α)
  deriving Inhabited

/-- Daml-LF `GenMap`: entries with strictly ascending keys in the Daml-LF value order. -/
structure GenMap (κ : Type) (α : Type) where
  entries : List (κ × α)
  deriving Inhabited

/-- Run-time type representation (`TypeRep`, and the type tag of `Any`). -/
inductive TypeRep where
  | con (name : String) (args : List TypeRep)
  | nat (value : Nat)
  deriving Repr, Inhabited

mutual
def TypeRep.beq : TypeRep → TypeRep → Bool
  | .con leftName leftArgs, .con rightName rightArgs => leftName == rightName && TypeRep.beqList leftArgs rightArgs
  | .nat leftValue, .nat rightValue => leftValue == rightValue
  | _, _ => false
def TypeRep.beqList : List TypeRep → List TypeRep → Bool
  | [], [] => true
  | left :: leftRest, right :: rightRest => TypeRep.beq left right && TypeRep.beqList leftRest rightRest
  | _, _ => false
end

instance : BEq TypeRep := ⟨TypeRep.beq⟩

/-- A serializable Daml-LF value, as stored on the ledger. Records and variants carry their type name. -/
inductive Value where
  | unit
  | bool (value : Bool)
  | int64 (value : Int)
  | numeric (mantissa : Int)
  | text (value : String)
  | party (value : String)
  | contractId (raw : Nat)
  | timestamp (microseconds : Int)
  | date (days : Int)
  | list (elements : List Value)
  | optional (element : Option Value)
  | textMap (entries : List (String × Value))
  | genMap (entries : List (Value × Value))
  | record (typeName : String) (fields : List Value)
  | variant (typeName : String) (constructorRank : Nat) (argument : Value)
  | enum (typeName : String) (constructorRank : Nat)
  deriving Repr, Inhabited

/-- Daml-LF `Any`. -/
structure AnyValue where
  typeRep : TypeRep
  value : Value
  deriving Repr, Inhabited

/-- Daml-LF `AnyException`. Every exception type in scope is a record with one `message : Text` field. -/
structure AnyException where
  exceptionType : String
  message : String
  deriving Repr, Inhabited, DecidableEq

/--
Run-time operations that Daml-LF defines on every value of kind `*`:
the type representation, the generic order of `EQUAL` and `LESS`, and the ledger encoding.
Generated code passes one instance for each type variable of kind `*`.
-/
class DamlType (α : Type) where
  typeRep : TypeRep
  compareValues : α → α → M Ordering
  toValue : α → M Value
  fromValue : Value → Option α

def notComparable (typeName : String) : M Ordering :=
  throw (.invalidOperation s!"comparison of {typeName} values")

def notSerializable (typeName : String) : M Value :=
  throw (.invalidOperation s!"{typeName} values are not serializable")

def compareLexicographic {α : Type} (compareElements : α → α → M Ordering) : List α → List α → M Ordering
  | [], [] => pure .eq
  | [], _ :: _ => pure .lt
  | _ :: _, [] => pure .gt
  | left :: leftRest, right :: rightRest => do
      match ← compareElements left right with
      | .eq => compareLexicographic compareElements leftRest rightRest
      | unequal => pure unequal

def mapM' {α β : Type} (transform : α → M β) : List α → M (List β)
  | [] => pure []
  | element :: rest => do
      let transformed ← transform element
      let transformedRest ← mapM' transform rest
      pure (transformed :: transformedRest)

def optionMapM' {α β : Type} (transform : α → Option β) : List α → Option (List β)
  | [] => some []
  | element :: rest => do
      let transformed ← transform element
      let transformedRest ← optionMapM' transform rest
      some (transformed :: transformedRest)

/-- Daml-LF struct `<key, value>`: compared field by field; structs are not serializable. -/
instance {κ α : Type} [DamlType κ] [DamlType α] : DamlType (KeyValue κ α) where
  typeRep := .con "Struct<key,value>" [DamlType.typeRep κ, DamlType.typeRep α]
  compareValues left right := do
    match ← DamlType.compareValues left.key right.key with
    | .eq => DamlType.compareValues left.value right.value
    | unequal => pure unequal
  toValue _ := notSerializable "struct"
  fromValue _ := none

instance : DamlType Unit where
  typeRep := .con "Unit" []
  compareValues _ _ := pure .eq
  toValue _ := pure .unit
  fromValue | .unit => some () | _ => none

instance : DamlType Bool where
  typeRep := .con "Bool" []
  compareValues left right := pure (compare left right)
  toValue value := pure (.bool value)
  fromValue | .bool value => some value | _ => none

instance : DamlType Int where
  typeRep := .con "Int64" []
  compareValues left right := pure (compare left right)
  toValue value := pure (.int64 value)
  fromValue | .int64 value => some value | _ => none

instance (scale : Nat) : DamlType (Numeric scale) where
  typeRep := .con "Numeric" [.nat scale]
  compareValues left right := pure (compare left.mantissa right.mantissa)
  toValue value := pure (.numeric value.mantissa)
  fromValue | .numeric mantissa => some ⟨mantissa⟩ | _ => none

instance : DamlType String where
  typeRep := .con "Text" []
  compareValues left right := pure (compare left right)
  toValue value := pure (.text value)
  fromValue | .text value => some value | _ => none

instance : DamlType Party where
  typeRep := .con "Party" []
  compareValues left right := pure (compare left.text right.text)
  toValue value := pure (.party value.text)
  fromValue | .party value => some ⟨value⟩ | _ => none

instance : DamlType Timestamp where
  typeRep := .con "Timestamp" []
  compareValues left right := pure (compare left.microseconds right.microseconds)
  toValue value := pure (.timestamp value.microseconds)
  fromValue | .timestamp value => some ⟨value⟩ | _ => none

instance : DamlType Date where
  typeRep := .con "Date" []
  compareValues left right := pure (compare left.days right.days)
  toValue value := pure (.date value.days)
  fromValue | .date value => some ⟨value⟩ | _ => none

instance {α : Type} [DamlType α] : DamlType (ContractId α) where
  typeRep := .con "ContractId" [DamlType.typeRep α]
  compareValues left right := pure (compare left.raw right.raw)
  toValue value := pure (.contractId value.raw)
  fromValue | .contractId raw => some ⟨raw⟩ | _ => none

instance {α : Type} [DamlType α] : DamlType (List α) where
  typeRep := .con "List" [DamlType.typeRep α]
  compareValues := compareLexicographic DamlType.compareValues
  toValue elements := do pure (.list (← mapM' DamlType.toValue elements))
  fromValue | .list elements => optionMapM' DamlType.fromValue elements | _ => none

instance {α : Type} [DamlType α] : DamlType (Option α) where
  typeRep := .con "Optional" [DamlType.typeRep α]
  compareValues
    | none, none => pure .eq
    | none, some _ => pure .lt
    | some _, none => pure .gt
    | some left, some right => DamlType.compareValues left right
  toValue
    | none => pure (.optional none)
    | some element => do pure (.optional (some (← DamlType.toValue element)))
  fromValue
    | .optional none => some none
    | .optional (some element) => (DamlType.fromValue element).map some
    | _ => none

def compareEntries {κ α : Type} [DamlType κ] [DamlType α] (left right : κ × α) : M Ordering := do
  match ← DamlType.compareValues left.1 right.1 with
  | .eq => DamlType.compareValues left.2 right.2
  | unequal => pure unequal

instance {α : Type} [DamlType α] : DamlType (TextMap α) where
  typeRep := .con "TextMap" [DamlType.typeRep α]
  compareValues left right := compareLexicographic compareEntries left.entries right.entries
  toValue textMap := do
    pure (.textMap (← mapM' (fun entry => do pure (entry.1, ← DamlType.toValue entry.2)) textMap.entries))
  fromValue
    | .textMap entries =>
        (optionMapM' (fun entry => (DamlType.fromValue entry.2).map (entry.1, ·)) entries).map TextMap.mk
    | _ => none

instance {κ α : Type} [DamlType κ] [DamlType α] : DamlType (GenMap κ α) where
  typeRep := .con "GenMap" [DamlType.typeRep κ, DamlType.typeRep α]
  compareValues left right := compareLexicographic compareEntries left.entries right.entries
  toValue genMap := do
    pure (.genMap (← mapM' (fun entry => do pure (← DamlType.toValue entry.1, ← DamlType.toValue entry.2)) genMap.entries))
  fromValue
    | .genMap entries =>
        (optionMapM' (fun entry => do some (← DamlType.fromValue entry.1, ← DamlType.fromValue entry.2)) entries).map GenMap.mk
    | _ => none

instance {α β : Type} [DamlType α] [DamlType β] : DamlType (α → M β) where
  typeRep := .con "->" [DamlType.typeRep α, DamlType.typeRep β]
  compareValues _ _ := notComparable "function"
  toValue _ := notSerializable "function"
  fromValue _ := none

instance : DamlType AnyValue where
  typeRep := .con "Any" []
  compareValues _ _ := notComparable "Any"
  toValue _ := notSerializable "Any"
  fromValue _ := none

instance : DamlType AnyException where
  typeRep := .con "AnyException" []
  compareValues _ _ := notComparable "AnyException"
  toValue _ := notSerializable "AnyException"
  fromValue _ := none

instance : DamlType TypeRep where
  typeRep := .con "TypeRep" []
  compareValues _ _ := notComparable "TypeRep"
  toValue _ := notSerializable "TypeRep"
  fromValue _ := none

/-- `TypeRep` of a type, for `type_rep` and `to_any`. -/
def typeRepOf (α : Type) [DamlType α] : TypeRep := DamlType.typeRep α

/-- Curried application helpers for builtins used unsaturated. -/
def curry2 {α β γ : Type} (function : α → β → M γ) : α → M (β → M γ) :=
  fun first => pure (fun second => function first second)

def curry3 {α β γ δ : Type} (function : α → β → γ → M δ) : α → M (β → M (γ → M δ)) :=
  fun first => pure (fun second => pure (fun third => function first second third))

def curry4 {α β γ δ ε : Type} (function : α → β → γ → δ → M ε) : α → M (β → M (γ → M (δ → M ε))) :=
  fun first => pure (fun second => pure (fun third => pure (fun fourth => function first second third fourth)))

end DamlLF
