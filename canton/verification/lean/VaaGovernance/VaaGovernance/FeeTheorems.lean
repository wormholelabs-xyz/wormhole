import VaaGovernance.Fees

/-! P11: `chargeFee`. -/

namespace VaaGovernance

/-- P11: at a fee of zero or below, a charge succeeds exactly when no allocation is attached, and it consumes none. -/
theorem chargeFee_nonpositive_fee_succeeds_iff_no_allocation (parties : FeeChargeParties) (instrument : InstrumentId)
    (feeUnits : Int) (maybeFeeAllocation : Option FetchedAllocation) (hNonPositive : feeUnits ≤ 0) :
    (∃ effect, chargeFee parties instrument feeUnits maybeFeeAllocation = .ok effect) ↔ maybeFeeAllocation = none := by
  unfold chargeFee
  rw [ite_eq_left hNonPositive]
  cases maybeFeeAllocation with
  | none => simp [assertMsg, bind, Except.bind, pure, Except.pure]
  | some allocation => simp [assertMsg, bind, Except.bind]

theorem chargeFee_nonpositive_fee_consumes_no_allocation (parties : FeeChargeParties) (instrument : InstrumentId)
    (feeUnits : Int) (maybeFeeAllocation : Option FetchedAllocation) (effect : FeeChargeEffect)
    (hNonPositive : feeUnits ≤ 0) (hCharged : chargeFee parties instrument feeUnits maybeFeeAllocation = .ok effect) :
    effect = .noAllocationConsumed := by
  unfold chargeFee at hCharged
  rw [ite_eq_left hNonPositive, unit_bind_ok_iff] at hCharged
  simp only [pure, Except.pure, Except.ok.injEq] at hCharged
  exact hCharged.2.symm

/-- What a successful positive-fee charge guarantees about the allocation and the parties. -/
structure PositiveFeeChargeFacts (parties : FeeChargeParties) (instrument : InstrumentId) (feeUnits : Int)
    (allocation : FetchedAllocation) (effect : FeeChargeEffect) : Prop where
  receiverIsFeeRecipient : allocation.receiver = parties.feeRecipient
  instrumentIsConfigured : allocation.instrumentId = instrument
  amountCoversFee : allocation.amountInTenToMinusTenUnits ≥ feeUnits
  senderIsPayer : allocation.sender = parties.payer
  executorIsPayer : allocation.executor = parties.payer
  instrumentAdminSigned : instrument.admin ∈ allocation.signatories
  payerIsNotGuardianGovernance : parties.payer ≠ parties.guardianGovernance
  feeRecipientIsNotGuardianGovernance : parties.feeRecipient ≠ parties.guardianGovernance
  instrumentAdminIsNotGuardianGovernance : instrument.admin ≠ parties.guardianGovernance
  instrumentAdminIsNotFeeRecipient : instrument.admin ≠ parties.feeRecipient
  controllersAreExactlyPayerAndFeeRecipient :
    ∀ party, party ∈ allocationControllersOf allocation ↔ party = parties.payer ∨ party = parties.feeRecipient
  controllersExcludeGuardianGovernance : parties.guardianGovernance ∉ allocationControllersOf allocation

theorem mem_allocationControllersOf (allocation : FetchedAllocation) (party : Party) :
    party ∈ allocationControllersOf allocation ↔
      party = allocation.executor ∨ party = allocation.sender ∨ party = allocation.receiver := by
  unfold allocationControllersOf
  rw [mem_dedupSort]
  simp

/-- P11: a successful charge of a positive fee executed an allocation that pays at least the fee, in the configured
instrument, from the payer to the fee recipient, signed by the instrument admin, with controllers exactly the payer and
the fee recipient; guardianGovernance is none of payer, fee recipient, instrument admin or controller. -/
theorem chargeFee_positive_fee_accepted_implies_checked_allocation (parties : FeeChargeParties)
    (instrument : InstrumentId) (feeUnits : Int) (maybeFeeAllocation : Option FetchedAllocation)
    (effect : FeeChargeEffect) (hPositive : feeUnits > 0)
    (hCharged : chargeFee parties instrument feeUnits maybeFeeAllocation = .ok effect) :
    ∃ allocation, maybeFeeAllocation = some allocation ∧
      PositiveFeeChargeFacts parties instrument feeUnits allocation effect := by
  unfold chargeFee at hCharged
  rw [ite_eq_right (by omega)] at hCharged
  cases maybeFeeAllocation with
  | none => simp at hCharged
  | some allocation =>
    simp only at hCharged
    unfold checkFeeRegistryGetsNoPrivilegedAuthority executeFeeAllocationInScope checkFeeAllocationControllersAreExactly
      feeChargeAuthorityScopeEnsure at hCharged
    simp only [unit_bind_ok_iff, assertMsg_ok_iff, decide_eq_true_eq, beq_iff_eq, Bool.and_eq_true, pure,
      Except.pure, Except.ok.injEq] at hCharged
    obtain ⟨⟨hPayer, hRecipient, hAdmin, hAdminRecipient⟩, hReceiver, hInstrument, hAmount, hSender, hExecutor,
      hSigned, ⟨_, _⟩, ⟨hNoGovernance, _⟩, _⟩ := hCharged
    refine ⟨allocation, rfl, hReceiver, hInstrument, hAmount, hSender, hExecutor, hSigned, hPayer, hRecipient, hAdmin,
      hAdminRecipient, ?_, hNoGovernance⟩
    intro party
    rw [mem_allocationControllersOf, hExecutor, hSender, hReceiver]
    constructor
    · rintro (h | h | h)
      · exact Or.inl h
      · exact Or.inl h
      · exact Or.inr h
    · rintro (h | h)
      · exact Or.inl h
      · exact Or.inr (Or.inr h)

/-- Assumption on Splice (outside the model): `Allocation_ExecuteTransfer` has controller
`allocationControllers (view this)` = `[settlement.executor, transferLeg.sender, transferLeg.receiver]`, the view fields
that `FetchedAllocation` carries. Source: `canton/dars/splice-api-token-allocation-v1-1.0.0.dar`, file
`Splice/Api/Token/AllocationV1.daml`, lines 100-102 (`allocationControllers`) and 113-120 (the choice). -/
def SpliceExecuteTransferControllersAreExecutorSenderReceiver
    (executeTransferControllers : FetchedAllocation → List Party) : Prop :=
  ∀ allocation, executeTransferControllers allocation = [allocation.executor, allocation.sender, allocation.receiver]

/-- P11 authority: under the Splice controller assumption, a successful positive-fee charge exercises
`Allocation_ExecuteTransfer` whose controllers, and so the controller authority its registry body receives, are
exactly the payer and the fee recipient. guardianGovernance is not among them. -/
theorem chargeFee_positive_fee_grants_controller_authority_of_payer_and_feeRecipient_only
    (executeTransferControllers : FetchedAllocation → List Party)
    (hSplice : SpliceExecuteTransferControllersAreExecutorSenderReceiver executeTransferControllers)
    (parties : FeeChargeParties) (instrument : InstrumentId) (feeUnits : Int)
    (maybeFeeAllocation : Option FetchedAllocation) (effect : FeeChargeEffect) (hPositive : feeUnits > 0)
    (hCharged : chargeFee parties instrument feeUnits maybeFeeAllocation = .ok effect) :
    ∃ allocation, maybeFeeAllocation = some allocation ∧
      (∀ party, party ∈ executeTransferControllers allocation ↔ party = parties.payer ∨ party = parties.feeRecipient) ∧
      parties.guardianGovernance ∉ executeTransferControllers allocation := by
  obtain ⟨allocation, hSome, hFacts⟩ :=
    chargeFee_positive_fee_accepted_implies_checked_allocation parties instrument feeUnits maybeFeeAllocation effect
      hPositive hCharged
  have hSameMembers : ∀ party, party ∈ executeTransferControllers allocation ↔ party ∈ allocationControllersOf allocation := by
    intro party
    rw [hSplice allocation, mem_allocationControllersOf]
    simp
  refine ⟨allocation, hSome, fun party => (hSameMembers party).trans (hFacts.controllersAreExactlyPayerAndFeeRecipient party),
    fun hMem => hFacts.controllersExcludeGuardianGovernance ((hSameMembers _).1 hMem)⟩

/-- P11 liveness: a positive fee with a well-formed allocation and non-privileged parties is charged. -/
theorem chargeFee_positive_fee_accepts_well_formed_allocation (parties : FeeChargeParties) (instrument : InstrumentId)
    (feeUnits : Int) (allocation : FetchedAllocation) (hPositive : feeUnits > 0)
    (hPayer : parties.payer ≠ parties.guardianGovernance)
    (hRecipient : parties.feeRecipient ≠ parties.guardianGovernance)
    (hAdmin : instrument.admin ≠ parties.guardianGovernance)
    (hAdminRecipient : instrument.admin ≠ parties.feeRecipient)
    (hReceiver : allocation.receiver = parties.feeRecipient) (hInstrument : allocation.instrumentId = instrument)
    (hAmount : allocation.amountInTenToMinusTenUnits ≥ feeUnits) (hSender : allocation.sender = parties.payer)
    (hExecutor : allocation.executor = parties.payer) (hSigned : instrument.admin ∈ allocation.signatories) :
    chargeFee parties instrument feeUnits (some allocation) =
      .ok (.allocationExecuted [parties.payer, parties.feeRecipient] parties.payer (allocationControllersOf allocation)) := by
  have hControllersSame : allocationControllersOf allocation = dedupSort partyIsLessThan [parties.payer, parties.feeRecipient] := by
    unfold allocationControllersOf
    rw [hExecutor, hSender, hReceiver]
    have hIrreflexive : partyIsLessThan parties.payer parties.payer = false := by
      simp [partyIsLessThan, Std.lt_irrefl]
    simp only [dedupSort, List.foldr_cons, List.foldr_nil, insertSortedWithoutDuplicate]
    by_cases hLess : partyIsLessThan parties.payer parties.feeRecipient = true
    · simp [hLess, insertSortedWithoutDuplicate, hIrreflexive]
    · by_cases hEq : parties.payer = parties.feeRecipient
      · rw [← hEq] at hLess ⊢
        simp [hIrreflexive, insertSortedWithoutDuplicate]
      · simp [hLess, hEq, insertSortedWithoutDuplicate, hIrreflexive]
  unfold chargeFee
  rw [ite_eq_right (by omega)]
  simp only
  unfold checkFeeRegistryGetsNoPrivilegedAuthority executeFeeAllocationInScope checkFeeAllocationControllersAreExactly
    feeChargeAuthorityScopeEnsure
  have hNotMem : parties.guardianGovernance ∉ allocationControllersOf allocation := by
    rw [mem_allocationControllersOf, hExecutor, hSender, hReceiver]
    rintro (h | h | h)
    · exact hPayer h.symm
    · exact hPayer h.symm
    · exact hRecipient h.symm
  rw [hControllersSame] at hNotMem
  simp [assertMsg, bind, Except.bind, pure, Except.pure, hPayer, hRecipient, hAdmin, hAdminRecipient, hReceiver,
    hInstrument, hAmount, hSender, hExecutor, hSigned, hNotMem, hControllersSame]

end VaaGovernance

#print axioms VaaGovernance.chargeFee_nonpositive_fee_succeeds_iff_no_allocation
#print axioms VaaGovernance.chargeFee_nonpositive_fee_consumes_no_allocation
#print axioms VaaGovernance.chargeFee_positive_fee_accepted_implies_checked_allocation
#print axioms VaaGovernance.chargeFee_positive_fee_accepts_well_formed_allocation
#print axioms VaaGovernance.chargeFee_positive_fee_grants_controller_authority_of_payer_and_feeRecipient_only
