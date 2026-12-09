import VaaGovernance.FeeTheorems

/-! Item 2: fee conservation of one charge.

`chargeFee` (Fees.lean of phase 1, Daml Fees.daml:64-91) is reached only through `ChargeMessageFee` and `ChargeFee`
(State.daml:183-203). Both pass `FeeChargeParties` with the `CoreState` fields `guardianGovernance` and `feeRecipient`,
the controller `payer`, and the `CoreState` field `feeInstrument`. The token movement is the transfer leg of the executed
allocation. -/

namespace PartD.FeeConservation

open VaaGovernance

/-- Token holdings of each party in each instrument, in 10^-10 units. -/
abbrev Holdings := Party → InstrumentId → Int

/-- Assumed CIP-0056 semantics of `Allocation_ExecuteTransfer` (Fees.daml:110): the registry moves the leg amount of the
leg instrument from the leg sender to the leg receiver and changes no other holding. -/
def holdingsAfterLegTransfer (holdings : Holdings) (allocation : FetchedAllocation) : Holdings :=
  fun party instrument =>
    if instrument = allocation.instrumentId then
      holdings party instrument
        - (if party = allocation.sender then allocation.amountInTenToMinusTenUnits else 0)
        + (if party = allocation.receiver then allocation.amountInTenToMinusTenUnits else 0)
    else holdings party instrument

/-- Holdings after a successful `chargeFee`: unchanged if no allocation executes, else the leg transfer. -/
def holdingsAfterFeeCharge (holdings : Holdings) (maybeFeeAllocation : Option FetchedAllocation) :
    FeeChargeEffect → Holdings
  | .noAllocationConsumed => holdings
  | .allocationExecuted _ _ _ =>
    match maybeFeeAllocation with
    | some allocation => holdingsAfterLegTransfer holdings allocation
    | none => holdings

/-- A charge of zero or less moves no token. -/
theorem nonpositive_fee_charge_moves_nothing (parties : FeeChargeParties) (instrument : InstrumentId) (feeUnits : Int)
    (maybeFeeAllocation : Option FetchedAllocation) (effect : FeeChargeEffect) (holdings : Holdings)
    (hNonPositive : feeUnits ≤ 0) (hCharged : chargeFee parties instrument feeUnits maybeFeeAllocation = .ok effect) :
    holdingsAfterFeeCharge holdings maybeFeeAllocation effect = holdings := by
  rw [chargeFee_nonpositive_fee_consumes_no_allocation parties instrument feeUnits maybeFeeAllocation effect
    hNonPositive hCharged]
  rfl

/-- A successful positive charge executes an allocation. -/
theorem positive_fee_charge_executes_allocation (parties : FeeChargeParties) (instrument : InstrumentId)
    (feeUnits : Int) (maybeFeeAllocation : Option FetchedAllocation) (effect : FeeChargeEffect)
    (hPositive : feeUnits > 0) (hCharged : chargeFee parties instrument feeUnits maybeFeeAllocation = .ok effect) :
    ∃ scopeSignatories executeController allocationControllers,
      effect = .allocationExecuted scopeSignatories executeController allocationControllers := by
  obtain ⟨allocation, hSome, hFacts⟩ :=
    chargeFee_positive_fee_accepted_implies_checked_allocation parties instrument feeUnits maybeFeeAllocation effect
      hPositive hCharged
  subst hSome
  have hExecuted := chargeFee_positive_fee_accepts_well_formed_allocation parties instrument feeUnits allocation
    hPositive hFacts.payerIsNotGuardianGovernance hFacts.feeRecipientIsNotGuardianGovernance
    hFacts.instrumentAdminIsNotGuardianGovernance hFacts.instrumentAdminIsNotFeeRecipient hFacts.receiverIsFeeRecipient
    hFacts.instrumentIsConfigured hFacts.amountCoversFee hFacts.senderIsPayer hFacts.executorIsPayer
    hFacts.instrumentAdminSigned
  rw [hExecuted] at hCharged
  cases hCharged
  exact ⟨_, _, _, rfl⟩

/-- Main conservation theorem. After a successful positive charge, with a payer other than the fee recipient:
the payer loses exactly the leg amount of the fee instrument, the fee recipient gains exactly that amount, the amount
covers the fee, and no other holding changes. guardianGovernance holdings do not change. -/
theorem positive_fee_charge_conserves_value (parties : FeeChargeParties) (instrument : InstrumentId) (feeUnits : Int)
    (maybeFeeAllocation : Option FetchedAllocation) (effect : FeeChargeEffect) (holdings : Holdings)
    (hPositive : feeUnits > 0) (hCharged : chargeFee parties instrument feeUnits maybeFeeAllocation = .ok effect)
    (hDistinct : parties.payer ≠ parties.feeRecipient) :
    ∃ allocation, maybeFeeAllocation = some allocation ∧
      allocation.amountInTenToMinusTenUnits ≥ feeUnits ∧
      holdingsAfterFeeCharge holdings maybeFeeAllocation effect parties.payer instrument =
        holdings parties.payer instrument - allocation.amountInTenToMinusTenUnits ∧
      holdingsAfterFeeCharge holdings maybeFeeAllocation effect parties.feeRecipient instrument =
        holdings parties.feeRecipient instrument + allocation.amountInTenToMinusTenUnits ∧
      (∀ party heldInstrument, (party ≠ parties.payer ∧ party ≠ parties.feeRecipient) ∨ heldInstrument ≠ instrument →
        holdingsAfterFeeCharge holdings maybeFeeAllocation effect party heldInstrument =
          holdings party heldInstrument) ∧
      (∀ heldInstrument, holdingsAfterFeeCharge holdings maybeFeeAllocation effect parties.guardianGovernance heldInstrument =
          holdings parties.guardianGovernance heldInstrument) := by
  obtain ⟨allocation, hSome, hFacts⟩ :=
    chargeFee_positive_fee_accepted_implies_checked_allocation parties instrument feeUnits maybeFeeAllocation effect
      hPositive hCharged
  obtain ⟨scopeSignatories, executeController, allocationControllers, hEffect⟩ :=
    positive_fee_charge_executes_allocation parties instrument feeUnits maybeFeeAllocation effect hPositive hCharged
  subst hSome hEffect
  have hOthers : ∀ party heldInstrument, (party ≠ parties.payer ∧ party ≠ parties.feeRecipient) ∨
      heldInstrument ≠ instrument →
      holdingsAfterLegTransfer holdings allocation party heldInstrument = holdings party heldInstrument := by
    intro party heldInstrument hOutside
    unfold holdingsAfterLegTransfer
    rw [hFacts.instrumentIsConfigured, hFacts.senderIsPayer, hFacts.receiverIsFeeRecipient]
    rcases hOutside with ⟨hNotPayer, hNotRecipient⟩ | hOtherInstrument
    · simp [hNotPayer, hNotRecipient]
    · simp [hOtherInstrument]
  refine ⟨allocation, rfl, hFacts.amountCoversFee, ?_, ?_, hOthers, ?_⟩
  · show holdingsAfterLegTransfer holdings allocation parties.payer instrument = _
    unfold holdingsAfterLegTransfer
    rw [hFacts.instrumentIsConfigured, hFacts.senderIsPayer, hFacts.receiverIsFeeRecipient]
    simp [hDistinct]
  · show holdingsAfterLegTransfer holdings allocation parties.feeRecipient instrument = _
    unfold holdingsAfterLegTransfer
    rw [hFacts.instrumentIsConfigured, hFacts.senderIsPayer, hFacts.receiverIsFeeRecipient]
    simp [Ne.symm hDistinct]
  · intro heldInstrument
    exact hOthers _ _ (Or.inl ⟨Ne.symm hFacts.payerIsNotGuardianGovernance,
      Ne.symm hFacts.feeRecipientIsNotGuardianGovernance⟩)

/-- If the payer is the fee recipient, a successful charge changes no holding. -/
theorem self_paid_fee_charge_moves_nothing (parties : FeeChargeParties) (instrument : InstrumentId) (feeUnits : Int)
    (maybeFeeAllocation : Option FetchedAllocation) (effect : FeeChargeEffect) (holdings : Holdings)
    (hPositive : feeUnits > 0) (hCharged : chargeFee parties instrument feeUnits maybeFeeAllocation = .ok effect)
    (hSame : parties.payer = parties.feeRecipient) :
    holdingsAfterFeeCharge holdings maybeFeeAllocation effect = holdings := by
  obtain ⟨allocation, hSome, hFacts⟩ :=
    chargeFee_positive_fee_accepted_implies_checked_allocation parties instrument feeUnits maybeFeeAllocation effect
      hPositive hCharged
  obtain ⟨scopeSignatories, executeController, allocationControllers, hEffect⟩ :=
    positive_fee_charge_executes_allocation parties instrument feeUnits maybeFeeAllocation effect hPositive hCharged
  subst hSome hEffect
  funext party heldInstrument
  show holdingsAfterLegTransfer holdings allocation party heldInstrument = holdings party heldInstrument
  unfold holdingsAfterLegTransfer
  rw [hFacts.senderIsPayer, hFacts.receiverIsFeeRecipient, hSame]
  by_cases hInstrument : heldInstrument = allocation.instrumentId <;>
    by_cases hParty : party = parties.feeRecipient <;> simp [hInstrument, hParty]

end PartD.FeeConservation
