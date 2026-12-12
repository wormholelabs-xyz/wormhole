import VaaGovernance.Types

/-! Transliteration of `Wormhole.Core.GuardianSet`. -/

namespace VaaGovernance

/-- Daml: Wormhole.Core.GuardianSet.guardianSetExpirySeconds -/
def guardianSetExpirySeconds : Int := 86400

/-- Daml: Wormhole.Core.GuardianSet.maxStoredGuardianSets -/
def maxStoredGuardianSets : Nat := 4

/-- Daml: Wormhole.Core.GuardianSet.maxGuardianSetIndex -/
def maxGuardianSetIndex : Int := 4294967295

/-- Daml: Wormhole.Core.GuardianSet.maxGuardiansPerSet -/
def maxGuardiansPerSet : Int := 255

/-- Daml: Wormhole.Core.GuardianSet.zeroGuardianAddress -/
def zeroGuardianAddress : GuardianAddress := ⟨"0000000000000000000000000000000000000000"⟩

/-- Daml: Wormhole.Core.GuardianSet.microsecondsPerSecond -/
def microsecondsPerSecond : Int := 1000000

/-- Daml: Wormhole.Core.GuardianSet.checkGuardianSetIndexFitsUint32 -/
def checkGuardianSetIndexFitsUint32 (index : Int) : Bool :=
  decide (index ≥ 0) && decide (index ≤ maxGuardianSetIndex)

/-- Daml: loop body of the `forA_` in Wormhole.Core.GuardianSet.checkGuardianAddressesAreWellFormed -/
def checkGuardianAddressIsUsable (address : GuardianAddress) : Except String Unit := do
  assertMsg "guardian set: address is not 20 bytes of lowercase hex" address.checkHexValueIsWellFormed
  assertMsg "guardian set: zero address" (decide (address ≠ zeroGuardianAddress))

/-- Daml: Wormhole.Core.GuardianSet.checkGuardianAddressesAreWellFormed -/
def checkGuardianAddressesAreWellFormed (addresses : List GuardianAddress) : Except String Unit := do
  let guardianCount : Int := addresses.length
  assertMsg "guardian set: empty set" (decide (guardianCount ≥ 1))
  assertMsg "guardian set: more than 255 guardians" (decide (guardianCount ≤ maxGuardiansPerSet))
  forEachOrFail (fun (positionedAddress : Nat × GuardianAddress) => checkGuardianAddressIsUsable positionedAddress.2)
    ((List.range addresses.length).zip addresses)
  assertMsg "guardian set: duplicate address" (distinctElementCount addresses == addresses.length)

/-- Daml: Wormhole.Core.GuardianSet.GuardianSetMember -/
structure GuardianSetMember where
  address : GuardianAddress
  publicKey : Option GuardianPublicKey
  deriving DecidableEq, Repr

/-- Daml: Wormhole.Core.GuardianSet.GuardianSet -/
structure GuardianSet where
  members : List GuardianSetMember
  expirationTime : Option Time
  deriving DecidableEq, Repr

/-- Daml: Wormhole.Core.GuardianSet.guardianAddressesOf -/
def guardianAddressesOf (guardianSet : GuardianSet) : List GuardianAddress :=
  guardianSet.members.map (·.address)

/-- Daml: Wormhole.Core.GuardianSet.numGuardians -/
def numGuardians (guardianSet : GuardianSet) : Int := guardianSet.members.length

/-- Daml: Wormhole.Core.GuardianSet.attachedPublicKeyCount -/
def attachedPublicKeyCount (guardianSet : GuardianSet) : Int :=
  (guardianSet.members.filter (fun member => member.publicKey.isSome)).length

/-- Daml: loop body of the `forA_` in Wormhole.Core.GuardianSet.checkGuardianSetMembersAreWellFormed -/
def checkMemberPublicKeyDerivesAddress (crypto : CryptoPrimitives) (member : GuardianSetMember) :
    Except String Unit :=
  match member.publicKey with
  | none => pure ()
  | some publicKey => do
      assertMsg "guardian set: public key is not a well-formed GuardianPublicKey"
        publicKey.checkHexValueIsWellFormed
      assertMsg "guardian set: public key does not derive its address"
        (crypto.guardianAddressFromPublicKey publicKey == member.address)

/-- Daml: Wormhole.Core.GuardianSet.checkGuardianSetMembersAreWellFormed -/
def checkGuardianSetMembersAreWellFormed (crypto : CryptoPrimitives) (members : List GuardianSetMember) :
    Except String Unit := do
  checkGuardianAddressesAreWellFormed (members.map (·.address))
  forEachOrFail (fun (positionedMember : Nat × GuardianSetMember) =>
      checkMemberPublicKeyDerivesAddress crypto positionedMember.2)
    ((List.range members.length).zip members)

/-- Daml: `Map.lookup address (Map.fromList entries)` for `GuardianAddress` keys (last entry wins) -/
def lookupLastEntryForAddress (entries : List (GuardianAddress × GuardianPublicKey)) (address : GuardianAddress) :
    Option GuardianPublicKey :=
  (entries.reverse.find? (fun entry => entry.1 == address)).map (·.2)

/-- Daml: Wormhole.Core.GuardianSet.guardianSetMembersWithKnownKeys -/
def guardianSetMembersWithKnownKeys (storedSets : List GuardianSet) (newAddresses : List GuardianAddress) :
    List GuardianSetMember :=
  let knownKeyEntries : List (GuardianAddress × GuardianPublicKey) :=
    storedSets.flatMap (fun storedSet =>
      storedSet.members.filterMap (fun member => member.publicKey.map (fun publicKey => (member.address, publicKey))))
  newAddresses.map (fun address => { address, publicKey := lookupLastEntryForAddress knownKeyEntries address })

/-- Daml: Wormhole.Core.GuardianSet.attachGuardianPublicKeysToSet -/
def attachGuardianPublicKeysToSet (crypto : CryptoPrimitives) (publicKeys : List GuardianPublicKey)
    (guardianSet : GuardianSet) : Except String GuardianSet := do
  let keyCount : Int := publicKeys.length
  let addresses := guardianAddressesOf guardianSet
  assertMsg "attach: no public keys" (decide (keyCount ≥ 1))
  assertMsg "attach: more public keys than guardians" (decide (keyCount ≤ numGuardians guardianSet))
  assertMsg "attach: duplicate public key" (decide ((distinctElementCount publicKeys : Int) = keyCount))
  let positionedKeys ← mapOrFail (fun publicKey =>
      match elemIndex (crypto.guardianAddressFromPublicKey publicKey) addresses with
      | none => Except.error "attach: public key derives no guardian address of the set"
      | some position => pure ((position : Int), publicKey))
    publicKeys
  forEachOrFail (fun (positionedKey : Int × GuardianPublicKey) =>
      assertMsg "attach: public key already attached"
        ((listElementAt guardianSet.members positionedKey.1).elim false (fun member => member.publicKey.isNone)))
    positionedKeys
  let keyByPosition := OrderedMap.fromList positionedKeys
  let attachAt := fun (positionedMember : Nat × GuardianSetMember) =>
    match keyByPosition.lookup (positionedMember.1 : Int) with
    | none => positionedMember.2
    | some publicKey => { positionedMember.2 with publicKey := some publicKey }
  let attached : GuardianSet :=
    { guardianSet with members := ((List.range guardianSet.members.length).zip guardianSet.members).map attachAt }
  assertMsg "attach: addresses changed" (guardianAddressesOf attached == addresses)
  assertMsg "attach: attached key count must grow by exactly the submitted count"
    (attachedPublicKeyCount attached == attachedPublicKeyCount guardianSet + keyCount)
  checkGuardianSetMembersAreWellFormed crypto attached.members
  pure attached

/-- Daml: Wormhole.Core.GuardianSet.quorum (Daml `/` truncates toward zero) -/
def quorum (guardianCount : Int) : Int := (guardianCount * 2).tdiv 3 + 1

/-- Daml: Wormhole.Core.GuardianSet.guardianSetMemberAt -/
def guardianSetMemberAt (guardianSet : GuardianSet) (index : Int) : Option GuardianSetMember :=
  listElementAt guardianSet.members index

/-- Daml: Wormhole.Core.GuardianSet.truncateToWholeSecond (Daml `%` is the truncated remainder) -/
def truncateToWholeSecond (timestamp : Time) : Time :=
  let microsecondsSinceEpoch := timestamp
  let subSecondMicroseconds := microsecondsSinceEpoch.tmod microsecondsPerSecond
  let flooredSubSecondMicroseconds :=
    if subSecondMicroseconds < 0 then subSecondMicroseconds + microsecondsPerSecond else subSecondMicroseconds
  microsecondsSinceEpoch - flooredSubSecondMicroseconds

/-- Daml: Wormhole.Core.GuardianSet.isActiveAt -/
def isActiveAt (guardianSet : GuardianSet) (now : Time) : Bool :=
  match guardianSet.expirationTime with
  | none => true
  | some expiry => decide (truncateToWholeSecond now ≤ truncateToWholeSecond expiry)

end VaaGovernance
