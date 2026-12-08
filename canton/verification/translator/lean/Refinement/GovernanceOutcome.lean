import Refinement.Governance

/-! Refinement of the generated `governanceOutcomeFor` against `VaaGovernance.governanceOutcomeFor`. -/

namespace Refinement
open LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core
open LF_daml_stdlib_3_7_3_dcdd7130 LF_daml_prim_0_0_0_c83d3218 LF_daml_prim_DA_Types_1_0_0_5aee9b21

/-! ### Equality and order dictionaries -/

theorem optionalIntEqual_eq :
    State.«$$$$sc_checkOnlySetMessageFeeChangesTheMessageFee_2»
      = .ok (fun left => .ok (fun right => .ok (decide (left = right)))) := by
  have hdictionary : GHC.Classes.«$$fEqInt» 1000000 = .ok (DamlLF.LFStruct.S4.mk
      (fun _ => GHC.Classes.«$$c$u002f$u003d19» 999999)
      (fun _ => .ok (fun left => .ok (fun right => DamlLF.Builtin.equal (α := Int) left right)))) := rfl
  simp only [State.«$$$$sc_checkOnlySetMessageFeeChangesTheMessageFee_2», DamlLF.defaultFuel, hdictionary,
    DA.Internal.Prelude.«$$c$u003d$u003d», DamlLF.pureM_eq, DamlLF.bindM_ok]
  congr 1; funext left; congr 1; funext right
  cases left <;> cases right <;>
    simp [DA.Internal.Prelude.«$$$$sc_$$c$u003d$u003d_1»]

theorem optionalIntGreater_eq :
    State.«$$$$sc_checkOnlySetMessageFeeChangesTheMessageFee_4»
      = .ok (fun left => .ok (fun right => .ok (VaaGovernance.optionalIsGreaterThan left right))) := by
  simp only [State.«$$$$sc_checkOnlySetMessageFeeChangesTheMessageFee_4», DamlLF.defaultFuel]
  rw [DA.Internal.Prelude.«$$c$u003e».eq_2, DA.Internal.Prelude.«$$fOrdOptional».eq_2, GHC.Classes.«$$fOrdInt».eq_2]
  simp only [DamlLF.pureM_eq, DamlLF.bindM_ok, DA.Internal.Prelude.«$$c$u003c»]
  congr 1; funext left; congr 1; funext right
  cases left <;> cases right <;> simp [VaaGovernance.optionalIsGreaterThan]

theorem map_injective_of_injective {α β : Type} {transform : α → β} (hinjective : Function.Injective transform) :
    ∀ {lefts rights : List α}, lefts.map transform = rights.map transform → lefts = rights
  | [], [] , _ => rfl
  | [], _ :: _, hequal => by simp at hequal
  | _ :: _, [], hequal => by simp at hequal
  | left :: lefts, right :: rights, hequal => by
    simp only [List.map_cons, List.cons.injEq] at hequal
    rw [hinjective hequal.1, map_injective_of_injective hinjective hequal.2]

theorem handGuardianSetMember_injective : Function.Injective handGuardianSetMember := by
  intro left right hequal
  obtain ⟨leftAddress, leftKey⟩ := left
  obtain ⟨rightAddress, rightKey⟩ := right
  simp only [handGuardianSetMember, VaaGovernance.GuardianSetMember.mk.injEq] at hequal
  obtain ⟨haddress, hkey⟩ := hequal
  have haddressEqual := handGuardianAddress_injective haddress
  have hkeyEqual : leftKey = rightKey := by
    cases leftKey <;> cases rightKey <;> simp_all
    rename_i leftValue rightValue
    obtain ⟨leftText⟩ := leftValue; obtain ⟨rightText⟩ := rightValue
    simp_all [handGuardianPublicKey]
  subst haddressEqual; subst hkeyEqual; rfl

theorem handGuardianSet_injective : Function.Injective handGuardianSet := by
  intro left right hequal
  obtain ⟨leftMembers, leftExpiry⟩ := left
  obtain ⟨rightMembers, rightExpiry⟩ := right
  simp only [handGuardianSet, VaaGovernance.GuardianSet.mk.injEq] at hequal
  obtain ⟨hmembers, hexpiry⟩ := hequal
  have hmembersEqual := map_injective_of_injective handGuardianSetMember_injective hmembers
  have hexpiryEqual : leftExpiry = rightExpiry := by
    cases leftExpiry <;> cases rightExpiry <;> simp_all
    rename_i leftValue rightValue
    obtain ⟨leftMicroseconds⟩ := leftValue; obtain ⟨rightMicroseconds⟩ := rightValue
    simp_all
  subst hmembersEqual; subst hexpiryEqual; rfl

theorem guardianPublicKeyEqual_eq (left right : Bytes.GuardianPublicKey) :
    DamlLF.bindM (Bytes.«$$c$u003d$u003d9» left) (fun withRight => withRight right)
      = .ok (decide (handGuardianPublicKey left = handGuardianPublicKey right)) := by
  obtain ⟨leftText⟩ := left; obtain ⟨rightText⟩ := right
  by_cases hequal : leftText = rightText <;> simp [Bytes.«$$c$u003d$u003d9», handGuardianPublicKey, hequal]

theorem guardianSetMemberEqual_eq :
    GuardianSet.«$$c$u003d$u003d»
      = .ok (fun left => .ok (fun right =>
          .ok (decide (handGuardianSetMember left = handGuardianSetMember right)))) := by
  simp only [GuardianSet.«$$c$u003d$u003d», DamlLF.defaultFuel, eqGuardianPublicKeyDictionary_eq]
  rw [DA.Internal.Prelude.«$$fEqOptional».eq_2]
  simp only [DamlLF.pureM_eq, DamlLF.bindM_ok, DA.Internal.Prelude.«$$c$u003d$u003d»]
  congr 1; funext left; congr 1; funext right
  obtain ⟨⟨leftAddress⟩, leftKey⟩ := left
  obtain ⟨⟨rightAddress⟩, rightKey⟩ := right
  by_cases haddress : leftAddress = rightAddress
  · subst haddress
    cases leftKey <;> cases rightKey <;>
      simp [Bytes.«$$c$u003d$u003d8», handGuardianSetMember, handGuardianAddress,
        DA.Internal.Prelude.«$$$$sc_$$c$u003d$u003d_1», guardianPublicKeyEqual_eq]
  · simp [Bytes.«$$c$u003d$u003d8», haddress, handGuardianSetMember, handGuardianAddress]
  done

theorem equal_timestamp (left right : DamlLF.Timestamp) :
    DamlLF.Builtin.equal (α := DamlLF.Timestamp) left right = .ok (decide (left.microseconds = right.microseconds)) := by
  have hcompare : DamlLF.Builtin.equal (α := DamlLF.Timestamp) left right
      = .ok (compare left.microseconds right.microseconds == .eq) := rfl
  rw [hcompare]
  by_cases hequal : left.microseconds = right.microseconds
  · simp [hequal]
  · have : compare left.microseconds right.microseconds ≠ .eq := fun hc => hequal (Int.compare_eq_eq.mp hc)
    simp [hequal, this]

theorem equalList_decide {α β : Type} [DecidableEq β] (abstraction : α → β) :
    ∀ lefts rights : List α,
      DamlLF.Builtin.equalList (fun left => .ok (fun right => .ok (decide (abstraction left = abstraction right))))
        lefts rights = .ok (decide (lefts.map abstraction = rights.map abstraction))
  | [], [] => rfl
  | [], _ :: _ => by simp [DamlLF.Builtin.equalList]
  | _ :: _, [] => by simp [DamlLF.Builtin.equalList]
  | left :: lefts, right :: rights => by
    rw [DamlLF.Builtin.equalList, equalList_decide abstraction lefts rights]
    by_cases hhead : abstraction left = abstraction right <;> simp [hhead, bind, Except.bind] <;> rfl

theorem guardianSetMemberListEqual_eq :
    ∃ dictionary, GuardianSet.«$$$$sc_$$c$u003d$u003d1_1» = .ok dictionary ∧
      dictionary.«m_$u003d$u003d» () = .ok (fun lefts => .ok (fun rights =>
        .ok (decide (lefts.map handGuardianSetMember = rights.map handGuardianSetMember)))) := by
  simp only [GuardianSet.«$$$$sc_$$c$u003d$u003d1_1», DamlLF.defaultFuel]
  rw [GHC.Classes.«$$fEq$u005b$u005d».eq_2, GuardianSet.«$$fEqGuardianSetMember».eq_2]
  simp only [DamlLF.pureM_eq, DamlLF.bindM_ok]
  refine ⟨_, rfl, ?_⟩
  simp only [GHC.Classes.«$$c$u003d$u003d3», GHC.Classes.eqList, DamlLF.pureM_eq, DamlLF.bindM_ok,
    guardianSetMemberEqual_eq]
  congr 1; funext lefts; congr 1; funext rights
  exact equalList_decide handGuardianSetMember lefts rights

theorem guardianSetEqual_eq :
    GuardianSet.«$$c$u003d$u003d1»
      = .ok (fun left => .ok (fun right => .ok (decide (handGuardianSet left = handGuardianSet right)))) := by
  obtain ⟨listDictionary, hlistDictionary, hlistEqual⟩ := guardianSetMemberListEqual_eq
  simp only [GuardianSet.«$$c$u003d$u003d1», DamlLF.defaultFuel, hlistDictionary]
  rw [DA.Internal.Prelude.«$$fEqOptional».eq_2, DA.Internal.LF.«$$fEqTime».eq_2]
  simp only [DamlLF.pureM_eq, DamlLF.bindM_ok, DA.Internal.Prelude.«$$c$u003d$u003d», hlistEqual]
  congr 1; funext left; congr 1; funext right
  obtain ⟨leftMembers, leftExpiry⟩ := left
  obtain ⟨rightMembers, rightExpiry⟩ := right
  by_cases hmembers : leftMembers.map handGuardianSetMember = rightMembers.map handGuardianSetMember
  · cases leftExpiry <;> cases rightExpiry <;>
      simp [hmembers, handGuardianSet, DA.Internal.Prelude.«$$$$sc_$$c$u003d$u003d_1», equal_timestamp]
  · simp [hmembers, handGuardianSet]

theorem optionalGuardianSetEqual_eq :
    State.«$$$$sc_checkGovernanceBoundsGuardianSets_4»
      = .ok (fun left => .ok (fun right =>
          .ok (decide (left.map handGuardianSet = right.map handGuardianSet)))) := by
  simp only [State.«$$$$sc_checkGovernanceBoundsGuardianSets_4», DamlLF.defaultFuel]
  rw [GuardianSet.«$$fEqGuardianSet».eq_2]
  simp only [DamlLF.pureM_eq, DamlLF.bindM_ok, DA.Internal.Prelude.«$$c$u003d$u003d», guardianSetEqual_eq]
  congr 1; funext left; congr 1; funext right
  cases left <;> cases right <;> simp [DA.Internal.Prelude.«$$$$sc_$$c$u003d$u003d_1»]

theorem equal_party (left right : DamlLF.Party) :
    DamlLF.Builtin.equal (α := DamlLF.Party) left right = .ok (decide (left.text = right.text)) := by
  have hcompare : DamlLF.Builtin.equal (α := DamlLF.Party) left right = .ok (compare left.text right.text == .eq) := rfl
  rw [hcompare]
  by_cases hequal : left.text = right.text <;> simp [hequal]

theorem emitterAddressEqual_eq (left right : Bytes.EmitterAddress) :
    DamlLF.bindM (Bytes.«$$c$u003d$u003d6» left) (fun withRight => withRight right)
      = .ok (decide (handEmitterAddress left = handEmitterAddress right)) := by
  obtain ⟨leftText⟩ := left; obtain ⟨rightText⟩ := right
  by_cases hequal : leftText = rightText <;> simp [Bytes.«$$c$u003d$u003d6», handEmitterAddress, hequal]

theorem instrumentIdEqual_eq (left right : Instrument) :
    DamlLF.bindM (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.«$$c$u003d$u003d1» left)
        (fun withRight => withRight right)
      = .ok (decide (handInstrumentId left = handInstrumentId right)) := by
  obtain ⟨leftAdmin, leftName⟩ := left; obtain ⟨rightAdmin, rightName⟩ := right
  by_cases hadmin : leftAdmin.text = rightAdmin.text <;> by_cases hname : leftName = rightName <;>
    simp [LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.«$$c$u003d$u003d1», handInstrumentId,
      equal_party, hadmin, hname]

theorem checkGovernanceKeepsGenesisFields_agrees (before after : State.CoreState) :
    ∃ result, DamlLF.bindM (State.checkGovernanceKeepsGenesisFields before) (fun withAfter => withAfter after)
        = .ok result ∧
      ResultsAgree result
        (VaaGovernance.checkGovernanceKeepsGenesisFields (handCoreState before) (handCoreState after)) := by
  simp only [State.checkGovernanceKeepsGenesisFields, DamlLF.pureM_eq, DamlLF.bindM_ok,
    DA.Internal.Prelude.«$$c$u003e$u003e$u003d1», assertMsgEitherWithMessage_eq, equal_party, DamlLF.Builtin.equal_int,
    State.«$$$$sc_checkGovernanceKeepsGenesisFields_1», State.«$$$$sc_checkGovernanceKeepsGenesisFields_2»,
    State.«$$$$sc_checkGovernanceKeepsGenesisFields_3», State.«$$$$sc_checkGovernanceKeepsGenesisFields_4»,
    State.«$$$$sc_checkGovernanceKeepsGenesisFields_5», State.«$$$$sc_checkGovernanceKeepsGenesisFields_6»,
    State.«$$$$sc_checkGovernanceKeepsGenesisFields_7», emitterAddressEqual_eq, instrumentIdEqual_eq]
  simp only [VaaGovernance.checkGovernanceKeepsGenesisFields, VaaGovernance.assertMsg, handCoreState]
  by_cases hguardianGovernance : after.guardianGovernance.text = before.guardianGovernance.text <;>
    simp [hguardianGovernance, assertEither, ResultsAgree, bind, Except.bind]
  by_cases hchain : after.chainId = before.chainId <;> simp [hchain, assertEither, ResultsAgree]
  by_cases hgovernanceChain : after.governanceChainId = before.governanceChainId <;>
    simp [hgovernanceChain, assertEither, ResultsAgree]
  by_cases hcontract : handEmitterAddress after.governanceContract = handEmitterAddress before.governanceContract <;>
    simp [hcontract, assertEither, ResultsAgree]
  by_cases hinstrument : handInstrumentId after.feeInstrument = handInstrumentId before.feeInstrument <;>
    simp [hinstrument, assertEither, ResultsAgree]
  by_cases hrecipient : after.feeRecipient.text = before.feeRecipient.text <;>
    simp [hrecipient, assertEither, ResultsAgree]

theorem checkOnlySetMessageFeeChangesTheMessageFee_agrees (before after : State.CoreState)
    (action : Governance.GovernanceAction) (vaaTimestampSeconds : Int) :
    ∃ result, DamlLF.bindM (DamlLF.bindM (DamlLF.bindM
          (State.checkOnlySetMessageFeeChangesTheMessageFee before) (fun withAfter => withAfter after))
          (fun withAction => withAction action)) (fun withTimestamp => withTimestamp vaaTimestampSeconds)
        = .ok result ∧
      ResultsAgree result
        (VaaGovernance.checkOnlySetMessageFeeChangesTheMessageFee (handCoreState before) (handCoreState after)
          (handGovernanceAction action) vaaTimestampSeconds) := by
  simp only [State.checkOnlySetMessageFeeChangesTheMessageFee, DamlLF.pureM_eq, DamlLF.bindM_ok]
  cases action <;>
  simp only [DamlLF.pureM_eq, DamlLF.bindM_ok,
    DA.Internal.Prelude.«$$c$u003e$u003e$u003d1», assertMsgEitherWithMessage_eq, DamlLF.Builtin.equal_int,
    State.«$$$$sc_checkOnlySetMessageFeeChangesTheMessageFee_1», optionalIntEqual_eq,
    State.«$$$$sc_checkOnlySetMessageFeeChangesTheMessageFee_3», optionalIntGreater_eq,
    State.«$$$$sc_checkOnlySetMessageFeeChangesTheMessageFee_5», State.«$$$$sc_checkOnlySetMessageFeeChangesTheMessageFee_6»,
    State.«$$$$sc_checkOnlySetMessageFeeChangesTheMessageFee_7», VaaGovernance.checkOnlySetMessageFeeChangesTheMessageFee,
    VaaGovernance.assertMsg, handCoreState, handGovernanceAction]
  case «SetMessageFee'» action =>
    by_cases hfee : after.messageFee = action.fee <;> simp [hfee, assertEither, ResultsAgree, bind, Except.bind]
    by_cases htimestamp : after.messageFeeGovernanceTimestampSeconds = some vaaTimestampSeconds <;>
      simp [htimestamp, assertEither, ResultsAgree, bind, Except.bind]
    all_goals
      cases VaaGovernance.optionalIsGreaterThan (some vaaTimestampSeconds) before.messageFeeGovernanceTimestampSeconds <;>
        simp [assertEither, ResultsAgree, bind, Except.bind]
  all_goals
    by_cases hfee : after.messageFee = before.messageFee <;> simp [hfee, assertEither, ResultsAgree, bind, Except.bind]
    all_goals
      by_cases htimestamp : after.messageFeeGovernanceTimestampSeconds = before.messageFeeGovernanceTimestampSeconds <;>
        simp [htimestamp, assertEither, ResultsAgree, bind, Except.bind]

/-! ### `DA.Map Int GuardianSet` and list operations -/

/-- Generated map entries as the `(key, value)` tuples that `DA.Map.toList` returns. -/
def mapEntryTuples (guardianSets : DamlLF.GenMap Int GuardianSet.GuardianSet) :
    List (DA.Types.Tuple2 Int GuardianSet.GuardianSet) :=
  guardianSets.entries.map (fun entry => DA.Types.Tuple2.mk entry.1 entry.2)

theorem guardianSetMapSize_eq (guardianSets : DamlLF.GenMap Int GuardianSet.GuardianSet) :
    DamlLF.bindM (DamlLF.bindM (DA.Map.size Int) (fun withValueType => withValueType GuardianSet.GuardianSet))
        (fun sizeOf => sizeOf guardianSets) = .ok (guardianSets.entries.length : Int) := rfl

theorem guardianSetMapToList_eq (guardianSets : DamlLF.GenMap Int GuardianSet.GuardianSet)
    (hcount : guardianSets.entries.length < DamlLF.defaultFuel) :
    DamlLF.bindM (DamlLF.bindM (DA.Map.toList Int) (fun withValueType => withValueType GuardianSet.GuardianSet))
        (fun toListOf => toListOf guardianSets) = .ok (mapEntryTuples guardianSets) := by
  have hzip := zip_eq (α := Int) (β := GuardianSet.GuardianSet) DamlLF.defaultFuel
    (guardianSets.entries.map Prod.fst) (guardianSets.entries.map Prod.snd) (by simpa using hcount)
  simp only [DA.Map.toList, DamlLF.pureM_eq, DamlLF.bindM_ok, DA.Map.keys, DA.Map.values,
    DamlLF.Builtin.genMapKeys, DamlLF.Builtin.genMapValues] at hzip ⊢
  simp only [pure, Except.pure, DamlLF.bindM_ok] at hzip ⊢
  rw [hzip]
  simp only [mapEntryTuples]
  congr 1
  induction guardianSets.entries with
  | nil => rfl
  | cons entry rest ih => simp [ih]

theorem forA_guardianSetEntries_eq (check : DA.Types.Tuple2 Int GuardianSet.GuardianSet → DamlLF.M (Either String Unit))
    (entries : List (DA.Types.Tuple2 Int GuardianSet.GuardianSet)) :
    DamlLF.bindM State.«$$$$sc_checkGovernanceBoundsGuardianSets_2»
        (fun run => DamlLF.bindM (run entries) (fun withCheck => withCheck check))
      = forEachEither check entries := by
  simp [State.«$$$$sc_checkGovernanceBoundsGuardianSets_2», DamlLF.defaultFuel, DA.Foldable.forA_,
    DA.Foldable.mapA_, DA.Internal.Prelude.flip, DA.Foldable.«$$fFoldable$u005b$u005d»,
    DA.Internal.Prelude.«$$fApplicativeEither», GHC.Base.foldr, GHC.Base.«$u002e», thenEither_eq, DA.Types.«$$WRight»]
  exact foldr_forEachEither check entries

theorem lookupGuardianSet_eq :
    State.«$$$$sc_verifyEncoded_1»
      = .ok (fun index => .ok (fun guardianSets =>
          .ok (VaaGovernance.OrderedMap.lookup index guardianSets.entries))) := by
  obtain ⟨ordDictionary, hdictionary⟩ : ∃ dictionary, GHC.Classes.«$$fOrdInt» 1000000 = .ok dictionary := ⟨_, rfl⟩
  simp [State.«$$$$sc_verifyEncoded_1», DA.Map.lookup, DamlLF.defaultFuel, hdictionary, DamlLF.Builtin.genMapLookup,
    lookupIntEntries_eq]

theorem foldrFilter_eq {α : Type} (keepCheck : α → DamlLF.M Bool) (keep : α → Bool) :
    ∀ elements : List α, (∀ element ∈ elements, keepCheck element = .ok (keep element)) →
      DamlLF.Builtin.foldr (fun element => .ok (fun (kept : List α) =>
          DamlLF.bindM (keepCheck element) (fun keepElement =>
            match keepElement with
            | true => DamlLF.pureM (element :: kept)
            | false => DamlLF.pureM kept)))
        [] elements = .ok (elements.filter keep)
  | [], _ => rfl
  | element :: rest, hkeep => by
    rw [DamlLF.Builtin.foldr, foldrFilter_eq keepCheck keep rest (fun other hother => hkeep other (by simp [hother]))]
    have helement := hkeep element (by simp)
    cases hcase : keep element <;> simp [helement, hcase, List.filter_cons, bind, Except.bind]

theorem filterList_eq {α : Type} [DamlLF.DamlType α] (keepCheck : α → DamlLF.M Bool) (keep : α → Bool)
    (elements : List α) (hkeep : ∀ element ∈ elements, keepCheck element = .ok (keep element)) :
    DamlLF.bindM (DA.Internal.Prelude.filter α)
        (fun filterWith => DamlLF.bindM (filterWith keepCheck) (fun filterList => filterList elements))
      = .ok (elements.filter keep) := by
  simp only [DA.Internal.Prelude.filter, GHC.Base.foldr, DamlLF.pureM_eq, DamlLF.bindM_ok]
  exact foldrFilter_eq keepCheck keep elements hkeep

theorem maxWithZero_eq :
    State.«$$$$sc_checkGovernanceBoundsGuardianSets_6» = .ok (fun count => .ok (max 0 count)) := by
  simp only [State.«$$$$sc_checkGovernanceBoundsGuardianSets_6», DamlLF.defaultFuel]
  rw [GHC.Classes.«$$cmax2».eq_2, GHC.Classes.«$$fOrdInt».eq_2]
  simp only [DamlLF.pureM_eq, DamlLF.bindM_ok, GHC.Classes.«$$dmmax»]
  congr 1; funext count
  by_cases hnonNegative : 0 ≤ count
  · simp [DamlLF.Builtin.lessEq_int, hnonNegative, Int.max_eq_right hnonNegative]
  · have hnegative : count < 0 := by omega
    simp [DamlLF.Builtin.lessEq_int, hnonNegative, Int.max_eq_left (Int.le_of_lt hnegative)]

theorem drop_eq {α : Type} [DamlLF.DamlType α] :
    ∀ (fuel : Nat) (count : Int) (elements : List α), elements.length < fuel → count ≤ DamlLF.int64MaxValue →
      DamlLF.bindM (DamlLF.bindM (DA.Internal.Prelude.drop fuel) (fun withType => withType α))
          (fun dropFrom => DamlLF.bindM (dropFrom count) (fun dropCount => dropCount elements))
        = .ok (elements.drop count.toNat)
  | fuel + 1, count, elements, hfuel, hcount => by
    rw [DA.Internal.Prelude.drop]
    by_cases hnonPositive : count ≤ 0
    · have hzero : count.toNat = 0 := by omega
      simp [DamlLF.Builtin.lessEq_int, hnonPositive, hzero]
    · cases elements with
      | nil => simp [DamlLF.Builtin.lessEq_int, hnonPositive]
      | cons element rest =>
        have hsub := subInt64_ok count 1 (by simp [DamlLF.int64MinValue]; omega) (by omega)
        have hrest := drop_eq fuel (count - 1) rest (by simp at hfuel; omega) (by omega)
        have htoNat : count.toNat = (count - 1).toNat + 1 := by omega
        simp only [DamlLF.Builtin.lessEq_int, hnonPositive, decide_false, DamlLF.pureM_eq, DamlLF.bindM_ok, hsub]
        rw [htoNat, List.drop_succ_cons]
        exact hrest

end Refinement
