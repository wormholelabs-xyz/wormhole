/-
Model of the replay trie node rule in `canton/core/daml/Wormhole/Core/Replay.daml`.

Correspondence with Daml values:
* A well-formed lowercase hex `Text` is a `List Nibble`; nibble `n` stands for the character
  `"0123456789abcdef"[n]`. This map is a bijection on lowercase hex text, so `T.isPrefixOf`,
  `T.drop`, `T.take`, `<>`, `T.length` and `==` agree with `List.isPrefixOf`, `drop`, `take`,
  `++`, `length` and `=`. Every node field is lowercase hex by the template `ensure`, and the
  digest by the first `assertMsg`, so only well-formed text reaches the rule.
* A `DA.Set` is a duplicate-free list with the same members. `Set.size` is `length` under `Nodup`.
-/

namespace ReplayRegistry

/-- One lowercase hex digit. -/
abbrev Nibble := Fin 16

/-- Lowercase hex text as nibbles (`DigestNibblePrefix`, `DigestNibbleSuffix`, `VaaDigest`). -/
abbrev NibbleText := List Nibble

/-- Daml `digestNibbleCount`. -/
def digestNibbleCount : Nat := 64

/-- Daml `maximumPrefixNibbles`. -/
def maximumPrefixNibbles : Nat := 63

/-- Daml `replayNodeSplitThreshold`. -/
def replayNodeSplitThreshold : Nat := 128

/-- Failure of a modelled Daml function: one constructor per `assertMsg`, `error` or `abort` class. -/
inductive ReplayFailure where
  /-- "digest is not a well-formed VaaDigest" -/
  | digestIsMalformed
  /-- "replay node does not cover digest" -/
  | nodeDoesNotCoverDigest
  /-- "digest already consumed" -/
  | digestAlreadyConsumed
  /-- `parseHexTextOrAbort @DigestNibblePrefix` aborts -/
  | prefixParseAborts
  /-- `parseHexTextOrAbort @DigestNibbleSuffix` aborts -/
  | suffixParseAborts
  /-- "split does not yield 16 children" -/
  | splitDoesNotYield16Children
  /-- "unreachable: split lost the covering child" -/
  | splitLostCoveringChild
  /-- `create` fails the template `ensure` -/
  | createdNodeFailsEnsure
  /-- A wrapper `assertMsg` in `State.daml`; the text names it. -/
  | wrapperCheckFails (message : String)
  /-- An `error` in a Bytes.daml or Replay.daml encoding function; the text names it. -/
  | encodingAborts (message : String)
  deriving DecidableEq, Repr

/-- Daml `parseHexTextOrAbort @DigestNibblePrefix` (`parseNibbleCountInRange` 0 63). -/
def parseDigestNibblePrefix (nibbles : NibbleText) : Except ReplayFailure NibbleText :=
  if nibbles.length ≤ maximumPrefixNibbles then .ok nibbles else .error .prefixParseAborts

/-- Daml `parseHexTextOrAbort @DigestNibbleSuffix` (`parseNibbleCountInRange` 1 64). -/
def parseDigestNibbleSuffix (nibbles : NibbleText) : Except ReplayFailure NibbleText :=
  if 1 ≤ nibbles.length ∧ nibbles.length ≤ digestNibbleCount then .ok nibbles
  else .error .suffixParseAborts

/-- Daml `checkHexValueIsWellFormed` on a `VaaDigest` (`parseExactByteWidthHex` 32). -/
def checkVaaDigestIsWellFormed (digest : NibbleText) : Bool :=
  digest.length == digestNibbleCount

/-- Daml `Set.insert` on a duplicate-free list. -/
def setInsert {α : Type} [DecidableEq α] (element : α) (set : List α) : List α :=
  if element ∈ set then set else element :: set

/-- Daml `Set.fromList`. -/
def setFromList {α : Type} [DecidableEq α] (elements : List α) : List α :=
  elements.foldr setInsert []

/-- Daml `TrieNodeContent`; `nodePrefix` is the Daml field `prefix` (a Lean keyword). -/
structure TrieNodeContent where
  nodePrefix : NibbleText
  consumed : List NibbleText
  deriving DecidableEq, Repr

/-- Daml `TrieConsumeResult`. -/
inductive TrieConsumeResult where
  | trieNodeGrows (grownNode : TrieNodeContent)
  | trieNodeSplits (childNodes : List TrieNodeContent) (coveringChildPrefix : NibbleText)
  deriving DecidableEq, Repr

/-- Daml `checkTrieNodeShapeIsWellFormed`. -/
def checkTrieNodeShapeIsWellFormed (nodePrefix : NibbleText) (consumed : List NibbleText) : Bool :=
  decide (nodePrefix.length ≤ maximumPrefixNibbles)
    && consumed.all (fun suffix =>
        decide (1 ≤ suffix.length ∧ suffix.length ≤ digestNibbleCount)
          && suffix.length == digestNibbleCount - nodePrefix.length)

/-- Daml `Map Text (Set DigestNibbleSuffix)` of the split, keyed by `T.take 1`; a missing key reads as `Set.empty` (`fromOptional Set.empty`). -/
abbrev NibbleBuckets := NibbleText → List NibbleText

/-- Daml `Map.empty`. -/
def emptyNibbleBuckets : NibbleBuckets := fun _ => []

/-- Daml `addToBucket` in `consumeDigestIntoTrieNode`; `Set.union (Set.singleton tail)` is `setInsert tail`. -/
def addSuffixToNibbleBucket (buckets : NibbleBuckets) (suffixToBucket : NibbleText) :
    Except ReplayFailure NibbleBuckets := do
  let suffixTail ← parseDigestNibbleSuffix (suffixToBucket.drop 1)
  let bucketKey := suffixToBucket.take 1
  pure (fun key => if key = bucketKey then setInsert suffixTail (buckets key) else buckets key)

/-- Daml `T.explode "0123456789abcdef"`. -/
def hexDigitNibbles : List Nibble := List.finRange 16

/-- Daml `childNodeOf` in `consumeDigestIntoTrieNode`. -/
def childNodeOf (nodePrefix : NibbleText) (bucketsByNibble : NibbleBuckets) (nibble : Nibble) :
    Except ReplayFailure TrieNodeContent := do
  let childPrefix ← parseDigestNibblePrefix (nodePrefix ++ [nibble])
  pure { nodePrefix := childPrefix, consumed := bucketsByNibble [nibble] }

/-- Daml `consumeDigestIntoTrieNode`. -/
def consumeDigestIntoTrieNode (nodePrefix : NibbleText) (consumed : List NibbleText) (digest : NibbleText) :
    Except ReplayFailure TrieConsumeResult := do
  if !checkVaaDigestIsWellFormed digest then throw .digestIsMalformed
  if !nodePrefix.isPrefixOf digest then throw .nodeDoesNotCoverDigest
  let suffix ← parseDigestNibbleSuffix (digest.drop nodePrefix.length)
  if decide (suffix ∈ consumed) then throw .digestAlreadyConsumed
  if decide (consumed.length < replayNodeSplitThreshold) || nodePrefix.length == maximumPrefixNibbles then
    pure (.trieNodeGrows { nodePrefix := nodePrefix, consumed := setInsert suffix consumed })
  else do
    let bucketsWithoutSuffix ← consumed.foldlM addSuffixToNibbleBucket emptyNibbleBuckets
    let bucketsByNibble ← addSuffixToNibbleBucket bucketsWithoutSuffix suffix
    let childNodes ← hexDigitNibbles.mapM (childNodeOf nodePrefix bucketsByNibble)
    let coveringChildPrefix ← parseDigestNibblePrefix (nodePrefix ++ suffix.take 1)
    pure (.trieNodeSplits childNodes coveringChildPrefix)

/-- Daml `create this with prefix, consumed`: the `ensure` of either node template. `otherFieldsAreWellFormed` is
the `ensure` conjunct on the fields the create copies (namespace, parties); it held for the exercised node. -/
def createTrieNode (otherFieldsAreWellFormed : Bool) (content : TrieNodeContent) :
    Except ReplayFailure TrieNodeContent :=
  if otherFieldsAreWellFormed && checkTrieNodeShapeIsWellFormed content.nodePrefix content.consumed then .ok content
  else .error .createdNodeFailsEnsure

/-- Daml `createTrieConsumeResult`: the created nodes in creation order, and the node of the returned cid. -/
def createTrieConsumeResult (otherFieldsAreWellFormed : Bool) (consumeResult : TrieConsumeResult) :
    Except ReplayFailure (List TrieNodeContent × TrieNodeContent) :=
  match consumeResult with
  | .trieNodeGrows grownNode => do
      let createdNode ← createTrieNode otherFieldsAreWellFormed grownNode
      pure ([createdNode], createdNode)
  | .trieNodeSplits childNodes coveringChildPrefix => do
      if childNodes.length ≠ 16 then throw .splitDoesNotYield16Children
      let createdChildren ← childNodes.mapM (createTrieNode otherFieldsAreWellFormed)
      match (createdChildren.map (fun child => (child.nodePrefix, child))).lookup coveringChildPrefix with
      | some coveringChild => pure (createdChildren, coveringChild)
      | none => throw .splitLostCoveringChild

/-- Daml choice body of `ConsumeDigest` and `ConsumeGuardianGovernanceDigest` on an active node. -/
def exerciseConsumeDigest (otherFieldsAreWellFormed : Bool) (node : TrieNodeContent) (digest : NibbleText) :
    Except ReplayFailure (List TrieNodeContent × TrieNodeContent) := do
  let consumeResult ← consumeDigestIntoTrieNode node.nodePrefix node.consumed digest
  createTrieConsumeResult otherFieldsAreWellFormed consumeResult

/-- Daml `checkTrieNodeRecordsDigest`; `&&` is lazy, so the parse runs only on a covered digest. -/
def checkTrieNodeRecordsDigest (nodePrefix : NibbleText) (consumed : List NibbleText) (digest : NibbleText) :
    Except ReplayFailure Bool :=
  if nodePrefix.isPrefixOf digest then do
    let suffix ← parseDigestNibbleSuffix (digest.drop nodePrefix.length)
    pure (decide (suffix ∈ consumed))
  else pure false

end ReplayRegistry
