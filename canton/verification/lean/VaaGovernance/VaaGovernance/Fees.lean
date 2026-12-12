import VaaGovernance.Types

/-! Transliteration of `Wormhole.Core.Fees`. The allocation is its fetched view and signatories. -/

namespace VaaGovernance

/-- Daml: Wormhole.Core.Fees.FeeChargeParties -/
structure FeeChargeParties where
  guardianGovernance : Party
  feeRecipient : Party
  payer : Party
  deriving DecidableEq, Repr

/-- Daml: the fetched `Allocation` view (`AllocationSpecification`) and its signatories. Amounts are in 10^-10 units, the scale of `Decimal`. -/
structure FetchedAllocation where
  executor : Party
  sender : Party
  receiver : Party
  instrumentId : InstrumentId
  amountInTenToMinusTenUnits : Int
  signatories : List Party
  deriving DecidableEq, Repr

/-- The effect of a successful `chargeFee`. -/
inductive FeeChargeEffect where
  | noAllocationConsumed
  /-- `Allocation_ExecuteTransfer` exercised inside a `FeeChargeAuthorityScope` with these signatories and controller. -/
  | allocationExecuted (scopeSignatories : List Party) (executeController : Party)
      (allocationControllers : List Party)
  deriving DecidableEq, Repr

/-- Daml: Wormhole.Core.Fees.checkFeeRegistryGetsNoPrivilegedAuthority -/
def checkFeeRegistryGetsNoPrivilegedAuthority (parties : FeeChargeParties) (instrument : InstrumentId) :
    Except String Unit := do
  assertMsg "fee payer must not be guardianGovernance" (decide (parties.payer ≠ parties.guardianGovernance))
  assertMsg "fee recipient must not be guardianGovernance"
    (decide (parties.feeRecipient ≠ parties.guardianGovernance))
  assertMsg "fee instrument admin must not be guardianGovernance"
    (decide (instrument.admin ≠ parties.guardianGovernance))
  assertMsg "fee instrument admin must not be feeCustody" (decide (instrument.admin ≠ parties.feeRecipient))

/-- Daml: the controllers list of Wormhole.Core.Fees.checkFeeAllocationControllersAreExactly -/
def allocationControllersOf (allocation : FetchedAllocation) : List Party :=
  dedupSort partyIsLessThan [allocation.executor, allocation.sender, allocation.receiver]

/-- Daml: Wormhole.Core.Fees.checkFeeAllocationControllersAreExactly -/
def checkFeeAllocationControllersAreExactly (parties : FeeChargeParties) (allocation : FetchedAllocation) :
    Except String Unit := do
  let allocationControllers := allocationControllersOf allocation
  assertMsg "fee allocation controllers include guardianGovernance"
    (decide (parties.guardianGovernance ∉ allocationControllers))
  assertMsg "fee allocation controllers are not exactly the payer and the fee recipient"
    (allocationControllers == dedupSort partyIsLessThan [parties.payer, parties.feeRecipient])

/-- Daml: Wormhole.Core.Fees.FeeChargeAuthorityScope ensure -/
def feeChargeAuthorityScopeEnsure (parties : FeeChargeParties) : Bool :=
  decide (parties.payer ≠ parties.guardianGovernance) && decide (parties.feeRecipient ≠ parties.guardianGovernance)

/-- Daml: `createAndExercise FeeChargeAuthorityScope ExecuteFeeAllocation`; the re-fetch sees the same contract. -/
def executeFeeAllocationInScope (parties : FeeChargeParties) (allocation : FetchedAllocation) :
    Except String FeeChargeEffect := do
  assertMsg "FeeChargeAuthorityScope ensure" (feeChargeAuthorityScopeEnsure parties)
  checkFeeAllocationControllersAreExactly parties allocation
  pure (.allocationExecuted [parties.payer, parties.feeRecipient] parties.payer (allocationControllersOf allocation))

/-- Daml: Wormhole.Core.Fees.chargeFee -/
def chargeFee (parties : FeeChargeParties) (instrument : InstrumentId) (feeUnits : Int)
    (maybeFeeAllocation : Option FetchedAllocation) : Except String FeeChargeEffect :=
  if feeUnits ≤ 0 then do
    assertMsg "no fee due: do not attach a fee allocation" maybeFeeAllocation.isNone
    pure .noAllocationConsumed
  else
    match maybeFeeAllocation with
    | none => .error "fee required: attach a fee allocation"
    | some allocation => do
      checkFeeRegistryGetsNoPrivilegedAuthority parties instrument
      assertMsg "fee allocation pays the wrong receiver" (allocation.receiver == parties.feeRecipient)
      assertMsg "fee allocation uses the wrong instrument" (allocation.instrumentId == instrument)
      assertMsg "fee allocation amount below the fee" (decide (allocation.amountInTenToMinusTenUnits ≥ feeUnits))
      assertMsg "fee allocation not sent by the payer" (allocation.sender == parties.payer)
      assertMsg "fee allocation executor is not the payer" (allocation.executor == parties.payer)
      assertMsg "fee allocation not signed by the instrument admin" (decide (instrument.admin ∈ allocation.signatories))
      executeFeeAllocationInScope parties allocation

end VaaGovernance
