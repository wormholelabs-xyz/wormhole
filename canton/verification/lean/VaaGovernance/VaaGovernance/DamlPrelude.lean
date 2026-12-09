/-!
Daml standard-library operations used by the core bridge, as total Lean functions.
Daml failure (`error`, `abort`, `assertMsg`, `Left`) is `Except String`.
`DA.Map Int v` is a list of entries with strictly ascending keys.
-/

namespace VaaGovernance

/-- Daml: DA.Assert.assertMsg (in `Either Text` and `Update`) -/
def assertMsg (message : String) (condition : Bool) : Except String Unit :=
  if condition then .ok () else .error message

/-- Daml: DA.Either.optionalToEither -/
def optionalToEither {α : Type} (message : String) : Option α → Except String α
  | some value => .ok value
  | none => .error message

/-- Daml: DA.Foldable.forA_ over a list, in `Either Text` -/
def forEachOrFail {α : Type} (check : α → Except String Unit) : List α → Except String Unit
  | [] => .ok ()
  | element :: rest => do
      check element
      forEachOrFail check rest

/-- Daml: DA.Traversable.forA over a list, in `Either Text` -/
def mapOrFail {α β : Type} (transform : α → Except String β) : List α → Except String (List β)
  | [] => .ok []
  | element :: rest => do
      let transformed ← transform element
      let transformedRest ← mapOrFail transform rest
      pure (transformed :: transformedRest)

/-- Daml: `Set.size (Set.fromList elements)` -/
def distinctElementCount {α : Type} [DecidableEq α] : List α → Nat
  | [] => 0
  | element :: rest => if element ∈ rest then distinctElementCount rest else distinctElementCount rest + 1

/-- Daml: DA.List.elemIndex -/
def elemIndex {α : Type} [DecidableEq α] (target : α) : List α → Option Nat
  | [] => none
  | element :: rest =>
      if element = target then some 0 else (elemIndex target rest).map (· + 1)

/-- Daml: DA.List.Total.(!!) with an `Int` index -/
def listElementAt {α : Type} (elements : List α) (index : Int) : Option α :=
  if index < 0 then none else elements[index.toNat]?

/-- Daml: Ord instance of `Optional`: `None` is below every `Some`. -/
def optionalIsGreaterThan (left right : Option Int) : Bool :=
  match left, right with
  | none, _ => false
  | some _, none => true
  | some leftValue, some rightValue => decide (leftValue > rightValue)

/-! ### DA.Map with `Int` keys -/

/-- A `DA.Map Int v`; entries in ascending key order (`Map.toList`). -/
abbrev OrderedMap (valueType : Type) := List (Int × valueType)

/-- Representation invariant of `DA.Map`: keys strictly ascending. -/
def OrderedMap.KeysStrictlyAscending {valueType : Type} (entries : OrderedMap valueType) : Prop :=
  (entries.map Prod.fst).Pairwise (· < ·)

/-- Daml: DA.Map.lookup -/
def OrderedMap.lookup {valueType : Type} (key : Int) : OrderedMap valueType → Option valueType
  | [] => none
  | (entryKey, entryValue) :: rest => if entryKey = key then some entryValue else OrderedMap.lookup key rest

/-- Daml: DA.Map.insert (replaces the value of an existing key) -/
def OrderedMap.insert {valueType : Type} (key : Int) (value : valueType) :
    OrderedMap valueType → OrderedMap valueType
  | [] => [(key, value)]
  | (entryKey, entryValue) :: rest =>
      if key < entryKey then (key, value) :: (entryKey, entryValue) :: rest
      else if key = entryKey then (key, value) :: rest
      else (entryKey, entryValue) :: OrderedMap.insert key value rest

/-- Daml: DA.Map.delete -/
def OrderedMap.delete {valueType : Type} (key : Int) : OrderedMap valueType → OrderedMap valueType
  | [] => []
  | (entryKey, entryValue) :: rest =>
      if entryKey = key then rest else (entryKey, entryValue) :: OrderedMap.delete key rest

/-- Daml: DA.Map.fromList (later duplicates replace earlier ones) -/
def OrderedMap.fromList {valueType : Type} (entries : List (Int × valueType)) : OrderedMap valueType :=
  entries.foldl (fun accumulated entry => OrderedMap.insert entry.1 entry.2 accumulated) []

/-- Daml: DA.Map.filter -/
def OrderedMap.filterValues {valueType : Type} (keep : valueType → Bool)
    (entries : OrderedMap valueType) : OrderedMap valueType :=
  entries.filter (fun entry => keep entry.2)

/-- Daml: DA.Map.values -/
def OrderedMap.values {valueType : Type} (entries : OrderedMap valueType) : List valueType :=
  entries.map Prod.snd

/-- Daml: DA.Map.keys -/
def OrderedMap.keys {valueType : Type} (entries : OrderedMap valueType) : List Int :=
  entries.map Prod.fst

/-- Daml: DA.Map.alter, with an update function that may abort -/
def OrderedMap.alterOrFail {valueType : Type}
    (update : Option valueType → Except String (Option valueType)) (key : Int)
    (entries : OrderedMap valueType) : Except String (OrderedMap valueType) := do
  match ← update (entries.lookup key) with
  | none => pure (entries.delete key)
  | some updatedValue => pure (entries.insert key updatedValue)

/-! ### DA.List.dedupSort over a type with a strict order -/

/-- Daml: insertion step of DA.List.dedupSort -/
def insertSortedWithoutDuplicate {α : Type} [DecidableEq α] (lessThan : α → α → Bool) (element : α) :
    List α → List α
  | [] => [element]
  | head :: rest =>
      if lessThan element head then element :: head :: rest
      else if element = head then head :: rest
      else head :: insertSortedWithoutDuplicate lessThan element rest

/-- Daml: DA.List.dedupSort -/
def dedupSort {α : Type} [DecidableEq α] (lessThan : α → α → Bool) (elements : List α) : List α :=
  elements.foldr (insertSortedWithoutDuplicate lessThan) []

end VaaGovernance
