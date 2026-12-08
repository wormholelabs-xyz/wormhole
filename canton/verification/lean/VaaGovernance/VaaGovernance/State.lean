import VaaGovernance.Vaa

/-! Transliteration of the `CoreState` governance and attach paths of `Wormhole.Core.State`. -/

namespace VaaGovernance

/-- Daml: Wormhole.Core.Governance.GovernanceAction -/
inductive GovernanceAction where
  | contractUpgrade (chain : Int) (newContract : UniversalAddress)
  | guardianSetUpgrade (chain : Int) (newIndex : Int) (newKeys : List GuardianAddress)
  | setMessageFee (chain : Int) (fee : Int)
  | transferFees (chain : Int) (amount : Int) (recipient : UniversalAddress)
  deriving DecidableEq, Repr

/-- The wire-format parsers `parseVAA` and `parseGovernance` (package WireFormat), abstract here. -/
structure WireFormatParsers where
  /-- Daml: Wormhole.Core.VAA.parseVAA -/
  parseVAA : EncodedVaa → Except String VAA
  /-- Daml: Wormhole.Core.Governance.parseGovernance -/
  parseGovernance : MessagePayload → Except String GovernanceAction

/-- Daml: Wormhole.Core.State.CoreState (template fields) -/
structure CoreState where
  guardianGovernance : Party
  chainId : Int
  governanceChainId : Int
  governanceContract : EmitterAddress
  guardianSetIndex : Int
  guardianSets : OrderedMap GuardianSet
  messageFee : Int
  messageFeeGovernanceTimestampSeconds : Option Int
  feeInstrument : InstrumentId
  feeRecipient : Party
  genesisGuardianSetIndex : Int
  deriving DecidableEq, Repr

/-- Daml: Wormhole.Core.State.maxVAATimestampUint32Seconds -/
def maxVAATimestampUint32Seconds : Int := 4294967295

/-- Daml: Wormhole.Core.State.checkTimestampFitsUint32 -/
def checkTimestampFitsUint32 (timestampSeconds : Int) : Bool :=
  decide (timestampSeconds ≥ 0) && decide (timestampSeconds ≤ maxVAATimestampUint32Seconds)

/-- Daml: Wormhole.Core.State.checkTimestampIsAfterLastMessageFeeChange -/
def checkTimestampIsAfterLastMessageFeeChange (lastChangeTimestampSeconds : Option Int) (timestampSeconds : Int) :
    Bool :=
  match lastChangeTimestampSeconds with
  | none => true
  | some lastSeconds => decide (timestampSeconds > lastSeconds)

/-- Daml: Wormhole.Core.State.checkGuardianSetsAreConsistent -/
def checkGuardianSetsAreConsistent (crypto : CryptoPrimitives) (currentIndex : Int)
    (storedSets : OrderedMap GuardianSet) : Bool :=
  let checkCurrentSetNeverExpires :=
    match storedSets.lookup currentIndex with
    | some currentSet => currentSet.expirationTime == none
    | none => false
  let checkStoredSet := fun (storedEntry : Int × GuardianSet) =>
    checkGuardianSetIndexFitsUint32 storedEntry.1
      && decide (storedEntry.1 ≤ currentIndex)
      && (decide (storedEntry.1 = currentIndex) || storedEntry.2.expirationTime.isSome)
      && (checkGuardianSetMembersAreWellFormed crypto storedEntry.2.members matches .ok _)
  checkGuardianSetIndexFitsUint32 currentIndex
    && checkCurrentSetNeverExpires
    && storedSets.all checkStoredSet

/-- Daml: Wormhole.Core.State.checkGenesisStateHasEveryGuardianKey -/
def checkGenesisStateHasEveryGuardianKey (genesisIndex currentIndex : Int) (storedSets : OrderedMap GuardianSet) :
    Bool :=
  let checkEveryMemberIsKeyed := fun (storedSet : GuardianSet) =>
    attachedPublicKeyCount storedSet == numGuardians storedSet
  decide (currentIndex ≠ genesisIndex) || storedSets.values.all checkEveryMemberIsKeyed

/-- Daml: Wormhole.Core.State.CoreState ensure clause -/
def coreStateEnsure (crypto : CryptoPrimitives) (coreState : CoreState) : Bool :=
  [ decide (coreState.feeRecipient ≠ coreState.guardianGovernance)
  , decide (coreState.feeInstrument.admin ≠ coreState.guardianGovernance)
  , decide (coreState.feeInstrument.admin ≠ coreState.feeRecipient)
  , decide (coreState.messageFee ≥ 0)
  , coreState.messageFeeGovernanceTimestampSeconds.toList.all checkTimestampFitsUint32
  , checkGuardianSetsAreConsistent crypto coreState.guardianSetIndex coreState.guardianSets
  , coreState.governanceContract.checkHexValueIsWellFormed
  , decide (coreState.guardianSets.length ≤ maxStoredGuardianSets)
  , checkGuardianSetIndexFitsUint32 coreState.genesisGuardianSetIndex
  , decide (coreState.guardianSetIndex ≥ coreState.genesisGuardianSetIndex)
  , checkGenesisStateHasEveryGuardianKey coreState.genesisGuardianSetIndex coreState.guardianSetIndex
      coreState.guardianSets
  ].all id

/-- A live `CoreState`: the template ensure holds and its `DA.Map` keys ascend. -/
def CoreStateIsLive (crypto : CryptoPrimitives) (coreState : CoreState) : Prop :=
  coreState.guardianSets.KeysStrictlyAscending ∧ coreStateEnsure crypto coreState = true

/-- Daml: `expireCurrent` in Wormhole.Core.State.applyGovernance -/
def expireCurrent (expiry : Option Time) (maybeCurrentSet : Option GuardianSet) :
    Except String (Option GuardianSet) :=
  match maybeCurrentSet with
  | some currentSet => pure (some { currentSet with expirationTime := expiry })
  | none => .error "no current guardian set"

/-- Daml: `addRelTime now (seconds guardianSetExpirySeconds)` -/
def expiryOfReplacedGuardianSet (now : Time) : Time := now + guardianSetExpirySeconds * microsecondsPerSecond

/-- Daml: Wormhole.Core.State.applyGovernance -/
def applyGovernance (crypto : CryptoPrimitives) (coreState : CoreState) (now : Time) (vaaTimestampSeconds : Int) :
    GovernanceAction → Except String CoreState
  | .guardianSetUpgrade chain newIndex newKeys => do
    assertMsg "guardianSetUpgrade: wrong target chain" (chain == coreState.chainId || chain == 0)
    assertMsg "guardianSetUpgrade: index must be current + 1" (newIndex == coreState.guardianSetIndex + 1)
    checkGuardianAddressesAreWellFormed newKeys
    let expiry := some (expiryOfReplacedGuardianSet now)
    let newSet : GuardianSet :=
      { members := guardianSetMembersWithKnownKeys coreState.guardianSets.values newKeys
        expirationTime := none }
    assertMsg "guardianSetUpgrade: new set addresses differ from the VAA" (guardianAddressesOf newSet == newKeys)
    checkGuardianSetMembersAreWellFormed crypto newSet.members
    let expiredSets ← coreState.guardianSets.alterOrFail (expireCurrent expiry) coreState.guardianSetIndex
    pure { coreState with
      guardianSetIndex := newIndex
      guardianSets := expiredSets.insert newIndex newSet }
  | .setMessageFee chain fee => do
    assertMsg "setMessageFee: wrong target chain" (chain == coreState.chainId)
    assertMsg "setMessageFee: VAA timestamp is not after the last applied message fee change"
      (checkTimestampIsAfterLastMessageFeeChange coreState.messageFeeGovernanceTimestampSeconds vaaTimestampSeconds)
    pure { coreState with
      messageFee := fee
      messageFeeGovernanceTimestampSeconds := some vaaTimestampSeconds }
  | .transferFees chain _amount _recipient => do
    assertMsg "transferFees: wrong target chain" (chain == coreState.chainId || chain == 0)
    pure coreState
  | .contractUpgrade chain _newContract => do
    assertMsg "contractUpgrade: wrong target chain" (chain == coreState.chainId)
    pure coreState

/-- Daml: Wormhole.Core.State.pruneStoredGuardianSets (`max 0 (n - 4)` is Nat subtraction) -/
def pruneStoredGuardianSets (now : Time) (storedSets : OrderedMap GuardianSet) : OrderedMap GuardianSet :=
  let activeSets := storedSets.filterValues (fun storedSet => isActiveAt storedSet now)
  let excessSetCount := activeSets.length - maxStoredGuardianSets
  OrderedMap.fromList (activeSets.drop excessSetCount)

/-- Daml: Wormhole.Core.State.currentGuardianSetOf -/
def currentGuardianSetOf (coreState : CoreState) : Except String GuardianSet :=
  match coreState.guardianSets.lookup coreState.guardianSetIndex with
  | some currentSet => pure currentSet
  | none => .error "no current guardian set"

/-- Daml: Wormhole.Core.State.checkGovernanceKeepsGenesisFields -/
def checkGovernanceKeepsGenesisFields (before after : CoreState) : Except String Unit := do
  assertMsg "governance: guardianGovernance changed" (after.guardianGovernance == before.guardianGovernance)
  assertMsg "governance: chainId changed" (after.chainId == before.chainId)
  assertMsg "governance: governanceChainId changed" (after.governanceChainId == before.governanceChainId)
  assertMsg "governance: governanceContract changed" (after.governanceContract == before.governanceContract)
  assertMsg "governance: feeInstrument changed" (after.feeInstrument == before.feeInstrument)
  assertMsg "governance: feeRecipient changed" (after.feeRecipient == before.feeRecipient)
  assertMsg "governance: genesisGuardianSetIndex changed"
    (after.genesisGuardianSetIndex == before.genesisGuardianSetIndex)

/-- Daml: Wormhole.Core.State.checkOnlySetMessageFeeChangesTheMessageFee -/
def checkOnlySetMessageFeeChangesTheMessageFee (before after : CoreState) (action : GovernanceAction)
    (vaaTimestampSeconds : Int) : Except String Unit :=
  match action with
  | .setMessageFee _ fee => do
    assertMsg "governance: SetMessageFee did not set the fee" (after.messageFee == fee)
    assertMsg "governance: SetMessageFee did not record the VAA timestamp"
      (after.messageFeeGovernanceTimestampSeconds == some vaaTimestampSeconds)
    assertMsg "governance: message fee governance timestamp did not rise"
      (optionalIsGreaterThan after.messageFeeGovernanceTimestampSeconds before.messageFeeGovernanceTimestampSeconds)
  | _ => do
    assertMsg "governance: message fee changed outside SetMessageFee" (after.messageFee == before.messageFee)
    assertMsg "governance: message fee governance timestamp changed outside SetMessageFee"
      (after.messageFeeGovernanceTimestampSeconds == before.messageFeeGovernanceTimestampSeconds)

/-- Daml: Wormhole.Core.State.checkGovernanceBoundsGuardianSets -/
def checkGovernanceBoundsGuardianSets (applied after : CoreState) (now : Time) : Except String Unit := do
  assertMsg "governance: stored guardian sets exceed their capacity"
    (decide (after.guardianSets.length ≤ maxStoredGuardianSets))
  forEachOrFail (fun (storedEntry : Int × GuardianSet) => do
      assertMsg "governance: stored guardian set expired" (isActiveAt storedEntry.2 now)
      assertMsg "governance: stored guardian set not in the applied state"
        (applied.guardianSets.lookup storedEntry.1 == some storedEntry.2))
    after.guardianSets
  let activeAppliedSets := applied.guardianSets.filter (fun appliedEntry => isActiveAt appliedEntry.2 now)
  let highestActiveAppliedSets := activeAppliedSets.drop (activeAppliedSets.length - maxStoredGuardianSets)
  forEachOrFail (fun (appliedEntry : Int × GuardianSet) =>
      assertMsg "governance: stored guardian set dropped while active and within capacity"
        (after.guardianSets.lookup appliedEntry.1 == some appliedEntry.2))
    highestActiveAppliedSets

/-- Daml: Wormhole.Core.State.verifyEncoded -/
def verifyEncoded (crypto : CryptoPrimitives) (parsers : WireFormatParsers) (coreState : CoreState)
    (encodedVaa : EncodedVaa) (now : Time) : Except String VAA := do
  let vaa ← parsers.parseVAA encodedVaa
  let signingSet ← optionalToEither "unknown guardian set index" (coreState.guardianSets.lookup vaa.guardianSetIndex)
  verifyVAA crypto signingSet vaa now
  pure vaa

/-- Daml: Wormhole.Core.State.FeeWithdrawalAuthorization (template fields) -/
structure FeeWithdrawalAuthorization where
  guardianGovernance : Party
  amount : Int
  recipient : UniversalAddress
  vaaHash : VaaDigest
  deriving DecidableEq, Repr

/-- Daml: Wormhole.Core.State.GovernanceOutcome -/
structure GovernanceOutcome where
  successor : CoreState
  feeWithdrawal : Option FeeWithdrawalAuthorization
  vaaDigest : VaaDigest
  deriving DecidableEq, Repr

/-- Daml: `feeWithdrawal` in Wormhole.Core.State.governanceOutcomeFor -/
def feeWithdrawalFor (before : CoreState) (vaa : VAA) : GovernanceAction → Option FeeWithdrawalAuthorization
  | .transferFees _ amount recipient =>
    some { guardianGovernance := before.guardianGovernance, amount, recipient, vaaHash := vaa.hash }
  | _ => none

/-- Daml: Wormhole.Core.State.governanceOutcomeFor -/
def governanceOutcomeFor (crypto : CryptoPrimitives) (parsers : WireFormatParsers) (before : CoreState)
    (now : Time) (encodedVaa : EncodedVaa) : Except String GovernanceOutcome := do
  let vaa ← parsers.parseVAA encodedVaa
  assertMsg "governance: not signed by current guardian set" (vaa.guardianSetIndex == before.guardianSetIndex)
  let currentSet ← currentGuardianSetOf before
  verifyVAA crypto currentSet vaa now
  assertMsg "governance: wrong emitter chain" (vaa.emitterChain == before.governanceChainId)
  assertMsg "governance: wrong emitter address" (vaa.emitterAddress == before.governanceContract)
  let action ← parsers.parseGovernance vaa.payload
  let applied ← applyGovernance crypto before now vaa.timestamp action
  let successor := { applied with guardianSets := pruneStoredGuardianSets now applied.guardianSets }
  checkGovernanceKeepsGenesisFields before successor
  checkOnlySetMessageFeeChangesTheMessageFee before successor action vaa.timestamp
  checkGovernanceBoundsGuardianSets applied successor now
  pure { successor, vaaDigest := vaa.hash, feeWithdrawal := feeWithdrawalFor before vaa action }

/-- Daml: Wormhole.Core.State.checkAttachChangesOnlyTargetSetKeys -/
def checkAttachChangesOnlyTargetSetKeys (before after : CoreState) (targetGuardianSetIndex : Int) (keyCount : Int) :
    Except String Unit := do
  assertMsg "attach: a field other than guardianSets changed"
    ({ after with guardianSets := before.guardianSets } == before)
  assertMsg "attach: stored set indices changed" (after.guardianSets.keys == before.guardianSets.keys)
  assertMsg "attach: a set other than the target changed"
    (after.guardianSets.delete targetGuardianSetIndex == before.guardianSets.delete targetGuardianSetIndex)
  match before.guardianSets.lookup targetGuardianSetIndex, after.guardianSets.lookup targetGuardianSetIndex with
  | some targetBefore, some targetAfter => do
    assertMsg "attach: target set addresses changed"
      (guardianAddressesOf targetAfter == guardianAddressesOf targetBefore)
    assertMsg "attach: target set expiry changed" (targetAfter.expirationTime == targetBefore.expirationTime)
    assertMsg "attach: attached key count must grow by exactly the submitted count"
      (attachedPublicKeyCount targetAfter == attachedPublicKeyCount targetBefore + keyCount)
  | _, _ => .error "attach: target set missing"

/-- Daml: Wormhole.Core.State.coreStateWithAttachedGuardianPublicKeys -/
def coreStateWithAttachedGuardianPublicKeys (crypto : CryptoPrimitives) (before : CoreState) (now : Time)
    (targetGuardianSetIndex : Int) (publicKeys : List GuardianPublicKey) : Except String CoreState := do
  let targetSet ← optionalToEither "attach: unknown guardian set index"
    (before.guardianSets.lookup targetGuardianSetIndex)
  assertMsg "attach: guardian set has expired" (isActiveAt targetSet now)
  let attachedSet ← attachGuardianPublicKeysToSet crypto publicKeys targetSet
  let after := { before with guardianSets := before.guardianSets.insert targetGuardianSetIndex attachedSet }
  checkAttachChangesOnlyTargetSetKeys before after targetGuardianSetIndex publicKeys.length
  pure after

end VaaGovernance
