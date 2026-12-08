import Refinement.Governance
import VaaGovernance.GovernanceInvariant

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

/-- Every stored guardian set expiry is inside the Daml-LF timestamp range. -/
def GuardianSetExpiriesInRange (guardianSets : DamlLF.GenMap Int GuardianSet.GuardianSet) : Prop :=
  ∀ entry ∈ guardianSets.entries, ∀ expiry, entry.2.expirationTime = some expiry → TimestampInRange expiry

theorem mapEntryTuples_abstract (guardianSets : DamlLF.GenMap Int GuardianSet.GuardianSet) :
    (mapEntryTuples guardianSets).map (fun tuple => (tuple._1, handGuardianSet tuple._2))
      = handGuardianSets guardianSets := by
  simp [mapEntryTuples, handGuardianSets]

/-- The generated check returns a value, and it accepts exactly when the hand check accepts. -/
def CheckAgrees (generated : DamlLF.M (Either String Unit)) (hand : Except String Unit) : Prop :=
  ∃ result, generated = .ok result ∧ ResultsAgree result hand

theorem checkAgrees_bind (first : DamlLF.M (Either String Unit)) (rest : Either String Unit → DamlLF.M (Either String Unit))
    (handFirst handRest : Except String Unit) (hfirst : CheckAgrees first handFirst)
    (hleft : ∀ message, rest (.Left message) = .ok (.Left message)) (hright : CheckAgrees (rest (.Right ())) handRest) :
    CheckAgrees (DamlLF.bindM first rest) (handFirst >>= fun _ => handRest) := by
  obtain ⟨firstResult, hfirstEq, hfirstAgree⟩ := hfirst
  rw [hfirstEq, DamlLF.bindM_ok]
  cases firstResult with
  | Left message =>
    refine ⟨.Left message, hleft message, ?_⟩
    cases hhand : handFirst with
    | error => simp [ResultsAgree, bind, Except.bind]
    | ok => simp [ResultsAgree, hhand] at hfirstAgree
  | Right unitValue =>
    cases unitValue
    have hhand := hfirstAgree.mp rfl
    simpa [hhand, bind, Except.bind] using hright

theorem exceptOk_bind {β : Type} (next : Unit → Except String β) :
    ((Except.ok () : Except String Unit) >>= next) = next () := rfl

theorem checkAgrees_forEach {α β : Type} (check : α → DamlLF.M (Either String Unit))
    (handCheck : β → Except String Unit) (abstraction : α → β) (elements : List α)
    (hall : ∀ element ∈ elements, CheckAgrees (check element) (handCheck (abstraction element))) :
    CheckAgrees (forEachEither check elements) (VaaGovernance.forEachOrFail handCheck (elements.map abstraction)) :=
  forEachEither_agrees check handCheck abstraction elements hall

theorem checkAgrees_assert (message handMessage : String) (condition handCondition : Bool)
    (hcondition : condition = handCondition) :
    CheckAgrees (.ok (assertEither message condition)) (VaaGovernance.assertMsg handMessage handCondition) := by
  subst hcondition
  cases condition <;> simp [CheckAgrees, assertEither, ResultsAgree, VaaGovernance.assertMsg]

theorem checkGovernanceBoundsGuardianSets_agrees (applied after : State.CoreState) (now : DamlLF.Timestamp)
    (hnow : TimestampInRange now) (happliedExpiries : GuardianSetExpiriesInRange applied.guardianSets)
    (hafterExpiries : GuardianSetExpiriesInRange after.guardianSets)
    (happliedCount : applied.guardianSets.entries.length < DamlLF.defaultFuel)
    (hafterCount : after.guardianSets.entries.length < DamlLF.defaultFuel) :
    CheckAgrees (DamlLF.bindM (DamlLF.bindM (State.checkGovernanceBoundsGuardianSets applied)
          (fun withAfter => withAfter after)) (fun atTime => atTime now))
      (VaaGovernance.checkGovernanceBoundsGuardianSets (handCoreState applied) (handCoreState after)
        now.microseconds) := by
  simp only [State.checkGovernanceBoundsGuardianSets, DamlLF.pureM_eq, DamlLF.bindM_ok,
    DA.Internal.Prelude.«$$c$u003e$u003e$u003d1», assertMsgEitherWithMessage_eq, guardianSetMapSize_eq,
    DamlLF.Builtin.lessEq_int, State.«$$$$sc_checkGovernanceBoundsGuardianSets_1»,
    State.«$$$$sc_checkGovernanceBoundsGuardianSets_3», State.«$$$$sc_checkGovernanceBoundsGuardianSets_5»,
    State.«$$$$sc_checkGovernanceBoundsGuardianSets_7», optionalGuardianSetEqual_eq, lookupGuardianSet_eq,
    guardianSetMapToList_eq after.guardianSets hafterCount, guardianSetMapToList_eq applied.guardianSets happliedCount,
    forA_guardianSetEntries_eq, maxWithZero_eq]
  simp only [VaaGovernance.checkGovernanceBoundsGuardianSets, handCoreState]
  by_cases hcapacityFails : ¬ (after.guardianSets.entries.length : Int) ≤ GuardianSet.maxStoredGuardianSets
  · have hhandCapacity : ¬ (handGuardianSets after.guardianSets).length ≤ VaaGovernance.maxStoredGuardianSets := by
      simp only [handGuardianSets, List.length_map]
      simp only [GuardianSet.maxStoredGuardianSets, VaaGovernance.maxStoredGuardianSets] at hcapacityFails ⊢
      omega
    simp [CheckAgrees, hcapacityFails, hhandCapacity, assertEither, ResultsAgree, VaaGovernance.assertMsg, bind, Except.bind]
  have hcapacity := Classical.not_not.mp hcapacityFails
  have hhandCapacity : (handGuardianSets after.guardianSets).length ≤ VaaGovernance.maxStoredGuardianSets := by
    simp only [handGuardianSets, List.length_map]
    simp only [GuardianSet.maxStoredGuardianSets, VaaGovernance.maxStoredGuardianSets] at hcapacity ⊢
    omega
  simp only [hcapacity, hhandCapacity, decide_true, assertEither, ite_true, VaaGovernance.assertMsg, exceptOk_bind]
  rw [← mapEntryTuples_abstract after.guardianSets]
  apply checkAgrees_bind
  · apply checkAgrees_forEach
    intro element helement
    obtain ⟨entry, hentry, rfl⟩ := List.mem_map.mp helement
    rw [isActiveAt_eq entry.2 now hnow (hafterExpiries entry hentry)]
    simp only [DamlLF.bindM_ok, handGuardianSets, orderedMapLookup_map]
    cases hactive : VaaGovernance.isActiveAt (handGuardianSet entry.2) now.microseconds
    · simp [CheckAgrees, ResultsAgree, bind, Except.bind]
    · by_cases hpresent : Option.map handGuardianSet (VaaGovernance.OrderedMap.lookup entry.1 applied.guardianSets.entries)
          = some (handGuardianSet entry.2) <;>
        simp [CheckAgrees, ResultsAgree, hpresent, bind, Except.bind]
  · intro message; rfl
  · simp only []
    rw [mapEntryTuples_abstract after.guardianSets]
    have hkeep : ∀ tuple ∈ mapEntryTuples applied.guardianSets,
        DamlLF.bindM (GuardianSet.isActiveAt tuple._2) (fun atTime => atTime now)
          = .ok (VaaGovernance.isActiveAt (handGuardianSet tuple._2) now.microseconds) := by
      intro tuple htuple
      obtain ⟨entry, hentry, rfl⟩ := List.mem_map.mp htuple
      exact isActiveAt_eq _ _ hnow (happliedExpiries entry hentry)
    rw [filterList_eq _ (fun tuple => VaaGovernance.isActiveAt (handGuardianSet tuple._2) now.microseconds) _ hkeep]
    simp only [DamlLF.bindM_ok]
    have hactiveCount : ((mapEntryTuples applied.guardianSets).filter
        (fun tuple => VaaGovernance.isActiveAt (handGuardianSet tuple._2) now.microseconds)).length < DamlLF.defaultFuel := by
      have := List.length_filter_le (fun tuple : DA.Types.Tuple2 Int GuardianSet.GuardianSet =>
        VaaGovernance.isActiveAt (handGuardianSet tuple._2) now.microseconds) (mapEntryTuples applied.guardianSets)
      have htuplesCount : (mapEntryTuples applied.guardianSets).length = applied.guardianSets.entries.length := by
        simp [mapEntryTuples]
      omega
    rw [length_eq _ (by simp only [DamlLF.defaultFuel, DamlLF.int64MaxValue] at hactiveCount ⊢; omega)]
    simp only [DamlLF.bindM_ok]
    rw [subInt64_ok _ _ (by simp only [DamlLF.int64MinValue, GuardianSet.maxStoredGuardianSets]; omega)
      (by simp only [DamlLF.defaultFuel, DamlLF.int64MaxValue, GuardianSet.maxStoredGuardianSets] at hactiveCount ⊢; omega)]
    simp only [DamlLF.bindM_ok]
    rw [drop_eq _ _ _ hactiveCount (Int.max_le.mpr ⟨by decide,
      by simp only [DamlLF.defaultFuel, DamlLF.int64MaxValue, GuardianSet.maxStoredGuardianSets] at hactiveCount ⊢; omega⟩)]
    simp only [DamlLF.bindM_ok]
    rw [← mapEntryTuples_abstract applied.guardianSets, List.filter_map, ← List.map_drop, List.length_map]
    have hdropCount : (max 0 (((mapEntryTuples applied.guardianSets).filter
          (fun tuple => VaaGovernance.isActiveAt (handGuardianSet tuple._2) now.microseconds)).length
          - GuardianSet.maxStoredGuardianSets)).toNat
        = ((mapEntryTuples applied.guardianSets).filter
          (fun tuple => VaaGovernance.isActiveAt (handGuardianSet tuple._2) now.microseconds)).length
          - VaaGovernance.maxStoredGuardianSets := by
      simp only [GuardianSet.maxStoredGuardianSets, VaaGovernance.maxStoredGuardianSets]; omega
    rw [hdropCount]
    apply checkAgrees_forEach
    intro element _
    simp only [mapEntryTuples_abstract, handGuardianSets, orderedMapLookup_map]
    by_cases hpresent : Option.map handGuardianSet (VaaGovernance.OrderedMap.lookup element._1 after.guardianSets.entries)
        = some (handGuardianSet element._2) <;>
      simp [CheckAgrees, ResultsAgree, hpresent]

/-! ### `currentGuardianSetOf` and `pruneStoredGuardianSets` -/

theorem currentGuardianSetOf_present (coreState : State.CoreState) (currentSet : GuardianSet.GuardianSet)
    (hlookup : VaaGovernance.OrderedMap.lookup coreState.guardianSetIndex coreState.guardianSets.entries
      = some currentSet) :
    State.currentGuardianSetOf coreState = .ok currentSet := by
  simp [State.currentGuardianSetOf, State.«$$$$sc_currentGuardianSetOf_1», lookupGuardianSet_eq, hlookup,
    DA.Optional.fromSomeNote]

theorem currentGuardianSetOf_absent (coreState : State.CoreState)
    (hlookup : VaaGovernance.OrderedMap.lookup coreState.guardianSetIndex coreState.guardianSets.entries = none) :
    ∃ failure, State.currentGuardianSetOf coreState = .error failure := by
  simp only [State.currentGuardianSetOf, State.«$$$$sc_currentGuardianSetOf_1», lookupGuardianSet_eq, hlookup,
    DA.Optional.fromSomeNote, DamlLF.pureM_eq, DamlLF.bindM_ok]
  exact ⟨_, rfl⟩

/-- Generated map entries of a tuple list. -/
def tupleEntries {α : Type} (pairs : List (DA.Types.Tuple2 Int α)) : List (Int × α) :=
  pairs.map (fun pair => (pair._1, pair._2))

theorem foldlInsertIntEntries_eq {α : Type} :
    ∀ (pairs : List (DA.Types.Tuple2 Int α)) (accumulated : List (Int × α)),
      DamlLF.Builtin.foldl (fun accumulatedMap => .ok (fun pair =>
          DamlLF.Builtin.genMapInsert pair._1 pair._2 accumulatedMap)) ⟨accumulated⟩ pairs
        = .ok ⟨(tupleEntries pairs).foldl (fun entries entry => VaaGovernance.OrderedMap.insert entry.1 entry.2 entries)
            accumulated⟩
  | [], accumulated => rfl
  | pair :: rest, accumulated => by
    have hstep : DamlLF.Builtin.genMapInsert pair._1 pair._2 (⟨accumulated⟩ : DamlLF.GenMap Int α)
        = .ok ⟨VaaGovernance.OrderedMap.insert pair._1 pair._2 accumulated⟩ := by
      simp [DamlLF.Builtin.genMapInsert, insertIntEntries_eq, bind, Except.bind, pure, Except.pure]
    rw [DamlLF.Builtin.foldl]
    simp only [bind, Except.bind, hstep]
    simpa [tupleEntries] using foldlInsertIntEntries_eq rest (VaaGovernance.OrderedMap.insert pair._1 pair._2 accumulated)

theorem intMapFromListEntries_eq {α : Type} (pairs : List (DA.Types.Tuple2 Int α)) :
    mapFromListEntries pairs = .ok ⟨VaaGovernance.OrderedMap.fromList (tupleEntries pairs)⟩ := by
  simp only [mapFromListEntries, VaaGovernance.OrderedMap.fromList]
  exact foldlInsertIntEntries_eq pairs []

theorem pruneMaxWithZero_eq :
    State.«$$$$sc_pruneStoredGuardianSets_2» = .ok (fun count => .ok (max 0 count)) := by
  simp only [State.«$$$$sc_pruneStoredGuardianSets_2», DamlLF.defaultFuel]
  rw [GHC.Classes.«$$cmax2».eq_2, GHC.Classes.«$$fOrdInt».eq_2]
  simp only [DamlLF.pureM_eq, DamlLF.bindM_ok, GHC.Classes.«$$dmmax»]
  congr 1; funext count
  by_cases hnonNegative : 0 ≤ count
  · simp [DamlLF.Builtin.lessEq_int, hnonNegative, Int.max_eq_right hnonNegative]
  · have hnegative : count < 0 := by omega
    simp [DamlLF.Builtin.lessEq_int, hnonNegative, Int.max_eq_left (Int.le_of_lt hnegative)]

theorem tupleEntries_mapEntryTuples (guardianSets : DamlLF.GenMap Int GuardianSet.GuardianSet) :
    tupleEntries (mapEntryTuples guardianSets) = guardianSets.entries := by
  simp only [tupleEntries, mapEntryTuples, List.map_map]
  exact List.map_id' _ |>.trans rfl

theorem tupleEntries_filter_mapEntryTuples (guardianSets : DamlLF.GenMap Int GuardianSet.GuardianSet)
    (keep : GuardianSet.GuardianSet → Bool) :
    tupleEntries ((mapEntryTuples guardianSets).filter (fun tuple => keep tuple._2))
      = guardianSets.entries.filter (fun entry => keep entry.2) := by
  simp only [mapEntryTuples, tupleEntries, List.filter_map, List.map_map]
  have hidentity : ((fun pair : DA.Types.Tuple2 Int GuardianSet.GuardianSet => (pair._1, pair._2)) ∘
      fun entry : Int × GuardianSet.GuardianSet => DA.Types.Tuple2.mk entry.1 entry.2) = id := by
    funext entry; rfl
  rw [hidentity, List.map_id]
  rfl

theorem tupleEntries_drop {α : Type} (count : Nat) (pairs : List (DA.Types.Tuple2 Int α)) :
    tupleEntries (pairs.drop count) = (tupleEntries pairs).drop count := by
  simp [tupleEntries, List.map_drop]

theorem pruneStoredGuardianSets_generated (now : DamlLF.Timestamp) (storedSets : DamlLF.GenMap Int GuardianSet.GuardianSet)
    (hnow : TimestampInRange now) (hexpiries : GuardianSetExpiriesInRange storedSets)
    (hcount : storedSets.entries.length < DamlLF.defaultFuel)
    (hsorted : VaaGovernance.OrderedMap.KeysStrictlyAscending storedSets.entries) :
    DamlLF.bindM (State.pruneStoredGuardianSets now) (fun pruneOf => pruneOf storedSets)
      = .ok ⟨(storedSets.entries.filter (fun entry => VaaGovernance.isActiveAt (handGuardianSet entry.2) now.microseconds)).drop
          ((storedSets.entries.filter
            (fun entry => VaaGovernance.isActiveAt (handGuardianSet entry.2) now.microseconds)).length
            - VaaGovernance.maxStoredGuardianSets)⟩ := by
  obtain ⟨ordDictionary, hdictionary⟩ : ∃ dictionary, GHC.Classes.«$$fOrdInt» 1000000 = .ok dictionary := ⟨_, rfl⟩
  simp only [State.pruneStoredGuardianSets, DamlLF.pureM_eq, DamlLF.bindM_ok, State.«$$$$sc_pruneStoredGuardianSets_1»,
    DA.Map.filter, DA.Map.filterWithKey, DamlLF.defaultFuel, hdictionary, mapFromList_eq,
    guardianSetMapToList_eq storedSets hcount, GHC.Base.const, DA.Internal.Prelude.uncurry]
  have hkeep : ∀ tuple ∈ mapEntryTuples storedSets,
      DamlLF.bindM (GuardianSet.isActiveAt tuple._2) (fun atTime => atTime now)
        = .ok (VaaGovernance.isActiveAt (handGuardianSet tuple._2) now.microseconds) := by
    intro tuple htuple
    obtain ⟨entry, hentry, rfl⟩ := List.mem_map.mp htuple
    exact isActiveAt_eq _ _ hnow (hexpiries entry hentry)
  rw [filterList_eq _ (fun tuple => VaaGovernance.isActiveAt (handGuardianSet tuple._2) now.microseconds) _ hkeep]
  simp only [DamlLF.bindM_ok, intMapFromListEntries_eq,
    tupleEntries_filter_mapEntryTuples storedSets (fun storedSet => VaaGovernance.isActiveAt (handGuardianSet storedSet) now.microseconds)]
  have hactiveSorted := VaaGovernance.OrderedMap.sublist_ascending (List.filter_sublist (p :=
    fun entry : Int × GuardianSet.GuardianSet => VaaGovernance.isActiveAt (handGuardianSet entry.2) now.microseconds)) hsorted
  rw [VaaGovernance.OrderedMap.fromList_of_ascending _ hactiveSorted]
  have hactiveCount : (storedSets.entries.filter
      (fun entry => VaaGovernance.isActiveAt (handGuardianSet entry.2) now.microseconds)).length < DamlLF.defaultFuel :=
    Nat.lt_of_le_of_lt (List.length_filter_le _ _) hcount
  have htuplesCount : ∀ guardianSets : DamlLF.GenMap Int GuardianSet.GuardianSet,
      (mapEntryTuples guardianSets).length = guardianSets.entries.length := by
    intro guardianSets; simp [mapEntryTuples]
  rw [guardianSetMapToList_eq ⟨_⟩ hactiveCount]
  simp only [DamlLF.bindM_ok]
  rw [length_eq _ (by rw [htuplesCount]; simp only [DamlLF.defaultFuel, DamlLF.int64MaxValue] at hactiveCount ⊢; omega)]
  simp only [DamlLF.bindM_ok]
  rw [subInt64_ok _ _ (by simp only [DamlLF.int64MinValue, GuardianSet.maxStoredGuardianSets]; omega)
    (by rw [htuplesCount]
        simp only [DamlLF.defaultFuel, DamlLF.int64MaxValue, GuardianSet.maxStoredGuardianSets] at hactiveCount ⊢
        omega)]
  simp only [DamlLF.bindM_ok, pruneMaxWithZero_eq]
  rw [drop_eq _ _ _ (by rw [htuplesCount]; exact hactiveCount) (Int.max_le.mpr ⟨by decide, by
    rw [htuplesCount]
    simp only [DamlLF.defaultFuel, DamlLF.int64MaxValue, GuardianSet.maxStoredGuardianSets] at hactiveCount ⊢
    omega⟩)]
  simp only [DamlLF.bindM_ok, State.«$$$$sc_pruneStoredGuardianSets_3», mapFromList_eq, DamlLF.defaultFuel, hdictionary,
    DamlLF.pureM_eq, intMapFromListEntries_eq, tupleEntries_drop, tupleEntries_mapEntryTuples]
  rw [VaaGovernance.OrderedMap.fromList_of_ascending _
    (VaaGovernance.OrderedMap.sublist_ascending (List.drop_sublist _ _) hactiveSorted)]
  congr 3
  rw [htuplesCount]
  simp only [GuardianSet.maxStoredGuardianSets, VaaGovernance.maxStoredGuardianSets]
  omega

/-! ### Abstractions and hypotheses for `governanceOutcomeFor` -/

def handEncodedVaa : Bytes.EncodedVaa → VaaGovernance.EncodedVaa
  | .EncodedVaa hexText => ⟨hexText⟩

def handMessagePayload : Bytes.MessagePayload → VaaGovernance.MessagePayload
  | .MessagePayload hexText => ⟨hexText⟩

def handFeeWithdrawal (feeWithdrawal : State.FeeWithdrawalAuthorization) : VaaGovernance.FeeWithdrawalAuthorization :=
  { guardianGovernance := feeWithdrawal.guardianGovernance.text, amount := feeWithdrawal.amount,
    recipient := handUniversalAddress feeWithdrawal.recipient, vaaHash := handVaaDigest feeWithdrawal.vaaHash }

def handGovernanceOutcome (outcome : State.GovernanceOutcome) : VaaGovernance.GovernanceOutcome :=
  { successor := handCoreState outcome.successor, feeWithdrawal := outcome.feeWithdrawal.map handFeeWithdrawal,
    vaaDigest := handVaaDigest outcome.vaaDigest }

/-- A generated parser result matches a hand parser result: both succeed with abstracted-equal values, or both fail. -/
def ParseAgrees {α β : Type} (abstraction : α → β) (generated : DamlLF.M α) (hand : Except String β) : Prop :=
  match generated, hand with
  | .ok value, .ok handValue => abstraction value = handValue
  | .error _, .error _ => True
  | _, _ => False

/-- The generated wire-format parsers agree with the hand-model parsers on every input. -/
structure GeneratedParsersAgree (parsers : VaaGovernance.WireFormatParsers) : Prop where
  parseVAA : ∀ encodedVaa,
    ParseAgrees handVaa (VAA.parseVAA encodedVaa) (parsers.parseVAA (handEncodedVaa encodedVaa))
  parseGovernance : ∀ payload,
    ParseAgrees handGovernanceAction (Governance.parseGovernance payload)
      (parsers.parseGovernance (handMessagePayload payload))

/-- Hand-model stored sets: keys strictly ascending, expiries in the Daml-LF range, count within `bound`. -/
structure HandGuardianSetsWellFormed (guardianSets : VaaGovernance.OrderedMap VaaGovernance.GuardianSet)
    (bound : Nat) : Prop where
  keysAscending : guardianSets.KeysStrictlyAscending
  expiriesInRange : ∀ entry ∈ guardianSets, ∀ expiry, entry.2.expirationTime = some expiry →
    TimestampInRange ⟨expiry⟩
  countWithinBound : guardianSets.length ≤ bound

theorem applyGovernance_keeps_guardianSetsWellFormed (crypto : VaaGovernance.CryptoPrimitives)
    (before applied : VaaGovernance.CoreState) (now vaaTimestampSeconds : Int) (action : VaaGovernance.GovernanceAction)
    (bound : Nat) (hbefore : HandGuardianSetsWellFormed before.guardianSets bound)
    (hexpiry : TimestampInRange ⟨VaaGovernance.expiryOfReplacedGuardianSet now⟩)
    (happlied : VaaGovernance.applyGovernance crypto before now vaaTimestampSeconds action = .ok applied) :
    HandGuardianSetsWellFormed applied.guardianSets (bound + 2) := by
  cases action with
  | guardianSetUpgrade chain newIndex newKeys =>
    obtain ⟨_, _, _, _, _, currentSet, _, rfl⟩ :=
      (VaaGovernance.applyGovernance_guardianSetUpgrade_ok_iff ..).1 happlied
    refine ⟨VaaGovernance.upgradedGuardianSets_ascending _ _ _ _ _ hbefore.keysAscending, ?_, ?_⟩
    · intro entry hentry expiry hsome
      rcases VaaGovernance.OrderedMap.mem_insert _ _ _ _ hentry with hnew | hrest
      · subst hnew; simp [VaaGovernance.upgradedGuardianSet] at hsome
      · rcases VaaGovernance.OrderedMap.mem_insert _ _ _ _ hrest with hreplaced | hstored
        · subst hreplaced; simp only [Option.some.injEq] at hsome; subst hsome; exact hexpiry
        · exact hbefore.expiriesInRange entry hstored expiry hsome
    · have hfirst := VaaGovernance.OrderedMap.length_insert_le before.guardianSetIndex
        { currentSet with expirationTime := some (VaaGovernance.expiryOfReplacedGuardianSet now) } before.guardianSets
      have hsecond := VaaGovernance.OrderedMap.length_insert_le newIndex
        (VaaGovernance.upgradedGuardianSet before newKeys)
        (before.guardianSets.insert before.guardianSetIndex
          { currentSet with expirationTime := some (VaaGovernance.expiryOfReplacedGuardianSet now) })
      simp only [VaaGovernance.upgradedGuardianSets]
      have := hbefore.countWithinBound
      omega
  | setMessageFee chain fee =>
    obtain ⟨_, _, rfl⟩ := (VaaGovernance.applyGovernance_setMessageFee_ok_iff ..).1 happlied
    exact ⟨hbefore.keysAscending, hbefore.expiriesInRange, by have := hbefore.countWithinBound; (try simp only at this ⊢); omega⟩
  | transferFees chain amount recipient =>
    obtain ⟨_, rfl⟩ := (VaaGovernance.applyGovernance_transferFees_ok_iff ..).1 happlied
    exact ⟨hbefore.keysAscending, hbefore.expiriesInRange, by have := hbefore.countWithinBound; (try simp only at this ⊢); omega⟩
  | contractUpgrade chain newContract =>
    obtain ⟨_, rfl⟩ := (VaaGovernance.applyGovernance_contractUpgrade_ok_iff ..).1 happlied
    exact ⟨hbefore.keysAscending, hbefore.expiriesInRange, by have := hbefore.countWithinBound; (try simp only at this ⊢); omega⟩

theorem generatedGuardianSetsFacts (guardianSets : DamlLF.GenMap Int GuardianSet.GuardianSet) (bound : Nat)
    (hfacts : HandGuardianSetsWellFormed (handGuardianSets guardianSets) bound) :
    VaaGovernance.OrderedMap.KeysStrictlyAscending guardianSets.entries ∧
      GuardianSetExpiriesInRange guardianSets ∧ guardianSets.entries.length ≤ bound := by
  refine ⟨?_, ?_, ?_⟩
  · have := hfacts.keysAscending
    simpa [VaaGovernance.OrderedMap.KeysStrictlyAscending, handGuardianSets, List.map_map, Function.comp_def]
      using this
  · intro entry hentry expiry hsome
    have hmember : (entry.1, handGuardianSet entry.2) ∈ handGuardianSets guardianSets :=
      List.mem_map.mpr ⟨entry, hentry, rfl⟩
    have := hfacts.expiriesInRange _ hmember expiry.microseconds (by simp [handGuardianSet, hsome])
    exact this
  · have := hfacts.countWithinBound
    simpa [handGuardianSets] using this

/-! ### `governanceOutcomeFor` -/

theorem handVaa_fields (vaa : VAA.VAA) :
    (handVaa vaa).guardianSetIndex = vaa.guardianSetIndex ∧ (handVaa vaa).emitterChain = vaa.emitterChain ∧
      (handVaa vaa).timestamp = vaa.timestamp ∧ (handVaa vaa).emitterAddress = handEmitterAddress vaa.emitterAddress ∧
      (handVaa vaa).payload = handMessagePayload vaa.payload ∧ (handVaa vaa).hash = handVaaDigest vaa.hash := by
  obtain ⟨version, guardianSetIndex, signatures, timestamp, nonce, emitterChain, emitterAddress, sequence,
    consistencyLevel, payload, body, hash⟩ := vaa
  refine ⟨rfl, rfl, rfl, ?_, ?_, rfl⟩
  · cases emitterAddress; rfl
  · cases payload; rfl

def generatedGovernanceOutcomeFor (before : State.CoreState) (now : DamlLF.Timestamp) (encodedVaa : Bytes.EncodedVaa) :
    DamlLF.M (Either String State.GovernanceOutcome) :=
  DamlLF.bindM (DamlLF.bindM (State.governanceOutcomeFor before) (fun atTime => atTime now))
    (fun withVaa => withVaa encodedVaa)

/-- Bound on the stored guardian set count: two inserts and the fuel of the map and list builtins stay in range. -/
def storedGuardianSetCountBound : Nat := 999990

/-- Input bounds the generated `governanceOutcomeFor` needs. -/
structure GovernanceOutcomeInputsInRange (before : State.CoreState) (now : DamlLF.Timestamp)
    (encodedVaa : Bytes.EncodedVaa) : Prop where
  nowInRange : TimestampInRange now
  expiryInRange : TimestampInRange ⟨VaaGovernance.expiryOfReplacedGuardianSet now.microseconds⟩
  storedSetsWellFormed : HandGuardianSetsWellFormed (handGuardianSets before.guardianSets) storedGuardianSetCountBound
  vaaInRange : ∀ vaa, VAA.parseVAA encodedVaa = .ok vaa → ∀ currentSet,
    VaaGovernance.OrderedMap.lookup before.guardianSetIndex before.guardianSets.entries = some currentSet →
      VerifyVaaInputsInRange currentSet vaa now
  actionInRange : ∀ vaa action, VAA.parseVAA encodedVaa = .ok vaa → Governance.parseGovernance vaa.payload = .ok action →
    ApplyGovernanceInputsInRange before now action

theorem exists_error_of_ne_ok {handCheck : Except String Unit} (hfails : ¬handCheck = .ok ()) :
    ∃ failure, handCheck = .error failure := by
  cases handCheck with
  | error failure => exact ⟨failure, rfl⟩
  | ok => exact absurd rfl hfails

/-- Entries the generated `pruneStoredGuardianSets` keeps. -/
def prunedGuardianSetEntries (now : DamlLF.Timestamp) (storedSets : DamlLF.GenMap Int GuardianSet.GuardianSet) :
    List (Int × GuardianSet.GuardianSet) :=
  (storedSets.entries.filter (fun entry => VaaGovernance.isActiveAt (handGuardianSet entry.2) now.microseconds)).drop
    ((storedSets.entries.filter
      (fun entry => VaaGovernance.isActiveAt (handGuardianSet entry.2) now.microseconds)).length
      - VaaGovernance.maxStoredGuardianSets)

theorem prunedGuardianSetEntries_sublist (now : DamlLF.Timestamp)
    (storedSets : DamlLF.GenMap Int GuardianSet.GuardianSet) :
    (prunedGuardianSetEntries now storedSets).Sublist storedSets.entries :=
  (List.drop_sublist _ _).trans List.filter_sublist

theorem handGuardianSets_pruned (now : DamlLF.Timestamp) (storedSets : DamlLF.GenMap Int GuardianSet.GuardianSet)
    (hsorted : VaaGovernance.OrderedMap.KeysStrictlyAscending storedSets.entries) :
    handGuardianSets ⟨prunedGuardianSetEntries now storedSets⟩
      = VaaGovernance.pruneStoredGuardianSets now.microseconds (handGuardianSets storedSets) := by
  have hhandSorted : VaaGovernance.OrderedMap.KeysStrictlyAscending (handGuardianSets storedSets) := by
    simpa [VaaGovernance.OrderedMap.KeysStrictlyAscending, handGuardianSets, List.map_map, Function.comp_def]
      using hsorted
  rw [VaaGovernance.pruneStoredGuardianSets_eq _ _ hhandSorted]
  simp [prunedGuardianSetEntries, handGuardianSets, List.filter_map, Function.comp_def, List.map_drop]

theorem governanceOutcomeFor_refines (crypto : VaaGovernance.CryptoPrimitives) (hcrypto : GeneratedCryptoAgrees crypto)
    (parsers : VaaGovernance.WireFormatParsers) (hparsers : GeneratedParsersAgree parsers)
    (before : State.CoreState) (now : DamlLF.Timestamp) (encodedVaa : Bytes.EncodedVaa)
    (hrange : GovernanceOutcomeInputsInRange before now encodedVaa) :
    OutcomeAgrees handGovernanceOutcome (generatedGovernanceOutcomeFor before now encodedVaa)
      (VaaGovernance.governanceOutcomeFor crypto parsers (handCoreState before) now.microseconds
        (handEncodedVaa encodedVaa)) := by
  have hparseVaa := hparsers.parseVAA encodedVaa
  simp only [generatedGovernanceOutcomeFor, State.governanceOutcomeFor, DamlLF.pureM_eq, DamlLF.bindM_ok]
  simp only [VaaGovernance.governanceOutcomeFor]
  cases hgeneratedVaa : VAA.parseVAA encodedVaa with
  | error failure =>
    cases hhandVaa : parsers.parseVAA (handEncodedVaa encodedVaa) with
    | error message => simp [OutcomeAgrees, bind, Except.bind]
    | ok handVaaValue => simp [ParseAgrees, hgeneratedVaa, hhandVaa] at hparseVaa
  | ok vaa =>
  have hhandVaa : parsers.parseVAA (handEncodedVaa encodedVaa) = .ok (handVaa vaa) := by
    cases hhand : parsers.parseVAA (handEncodedVaa encodedVaa) <;> simp_all [ParseAgrees]
  obtain ⟨hindexField, hchainField, htimestampField, haddressField, hpayloadField, hhashField⟩ := handVaa_fields vaa
  simp only [hhandVaa, DamlLF.bindM_ok, bind, Except.bind, hindexField, hchainField, htimestampField, haddressField,
    hpayloadField, hhashField]
  simp only [DA.Internal.Prelude.«$$c$u003e$u003e$u003d1», DamlLF.pureM_eq, DamlLF.bindM_ok, assertMsgEitherWithMessage_eq,
    State.«$$$$sc_governanceOutcomeFor_1», State.«$$$$sc_governanceOutcomeFor_2», State.«$$$$sc_governanceOutcomeFor_3»,
    DamlLF.Builtin.equal_int, emitterAddressEqual_eq, VaaGovernance.assertMsg, handCoreState]
  by_cases hindexFails : vaa.guardianSetIndex ≠ before.guardianSetIndex
  · simp [hindexFails, assertEither, OutcomeAgrees]
  have hindex := Classical.not_not.mp hindexFails
  simp only [hindex, decide_true, assertEither, ite_true, beq_self_eq_true]
  have hhandLookup := orderedMapLookup_map handGuardianSet before.guardianSetIndex before.guardianSets.entries
  cases hcurrent : VaaGovernance.OrderedMap.lookup before.guardianSetIndex before.guardianSets.entries with
  | none =>
    obtain ⟨failure, hfailure⟩ := currentGuardianSetOf_absent before hcurrent
    simp [hfailure, OutcomeAgrees, VaaGovernance.currentGuardianSetOf, handGuardianSets, hhandLookup,
      hcurrent, DamlLF.bindM]
  | some currentSet =>
  have hhandCurrent : VaaGovernance.currentGuardianSetOf (handCoreState before) = .ok (handGuardianSet currentSet) := by
    simp [VaaGovernance.currentGuardianSetOf, handCoreState, handGuardianSets, hhandLookup, hcurrent, pure, Except.pure]
  simp only [handCoreState] at hhandCurrent
  obtain ⟨verifyResult, hverify, hverifyAgree⟩ :=
    verifyVAA_refines crypto hcrypto currentSet vaa now (hrange.vaaInRange vaa hgeneratedVaa currentSet hcurrent)
  simp only [currentGuardianSetOf_present before currentSet hcurrent, DamlLF.bindM_ok, hverify, hhandCurrent]
  rcases verifyResult with verifyError | ⟨⟨⟩⟩
  · cases hhandVerify : VaaGovernance.verifyVAA crypto (handGuardianSet currentSet) (handVaa vaa) now.microseconds with
    | error => simp [OutcomeAgrees]
    | ok => simp [ResultsAgree, hhandVerify] at hverifyAgree
  simp only [hverifyAgree.mp rfl]
  by_cases hchainFails : vaa.emitterChain ≠ before.governanceChainId
  · simp [hchainFails, OutcomeAgrees]
  have hchain := Classical.not_not.mp hchainFails
  simp only [hchain, decide_true, ite_true, beq_self_eq_true]
  by_cases haddressFails : handEmitterAddress vaa.emitterAddress ≠ handEmitterAddress before.governanceContract
  · simp [haddressFails, OutcomeAgrees]
  have haddress := Classical.not_not.mp haddressFails
  simp only [haddress, decide_true, ite_true, beq_self_eq_true]
  have hparseAction := hparsers.parseGovernance vaa.payload
  cases hgeneratedAction : Governance.parseGovernance vaa.payload with
  | error failure =>
    cases hhandAction : parsers.parseGovernance (handMessagePayload vaa.payload) with
    | error message => simp [OutcomeAgrees]
    | ok handAction => simp [ParseAgrees, hgeneratedAction, hhandAction] at hparseAction
  | ok action =>
  have hhandAction : parsers.parseGovernance (handMessagePayload vaa.payload) = .ok (handGovernanceAction action) := by
    cases hhand : parsers.parseGovernance (handMessagePayload vaa.payload) <;> simp_all [ParseAgrees]
  simp only [hhandAction, DamlLF.bindM_ok]
  have happly := applyGovernance_refines crypto hcrypto before now vaa.timestamp action
    (hrange.actionInRange vaa action hgeneratedVaa hgeneratedAction)
  have hfoldApply : DamlLF.bindM (DamlLF.bindM (DamlLF.bindM (State.applyGovernance before) fun atTime => atTime now)
      fun withTimestamp => withTimestamp vaa.timestamp) (fun withAction => withAction action)
      = generatedApplyGovernance before now vaa.timestamp action := rfl
  rw [hfoldApply]
  cases hhandApply : VaaGovernance.applyGovernance crypto (handCoreState before) now.microseconds vaa.timestamp
      (handGovernanceAction action) with
  | error message =>
    have hhandApplyUnfolded := hhandApply
    simp only [handCoreState] at hhandApplyUnfolded
    simp only [hhandApplyUnfolded]
    rw [hhandApply] at happly
    rcases hgeneratedApply : generatedApplyGovernance before now vaa.timestamp action with failure | applyResult
    · simp [OutcomeAgrees]
    cases applyResult with
    | Left => simp [OutcomeAgrees]
    | Right => simp [hgeneratedApply, OutcomeAgrees] at happly
  | ok handApplied =>
  have hhandApplyUnfolded := hhandApply
  simp only [handCoreState] at hhandApplyUnfolded
  simp only [hhandApplyUnfolded]
  rw [hhandApply] at happly
  rcases hgeneratedApply : generatedApplyGovernance before now vaa.timestamp action with failure | applyResult
  · simp [hgeneratedApply, OutcomeAgrees] at happly
  cases applyResult with
  | Left => simp [hgeneratedApply, OutcomeAgrees] at happly
  | Right applied =>
  simp only [hgeneratedApply, OutcomeAgrees] at happly
  subst happly
  have happliedHand : HandGuardianSetsWellFormed (handGuardianSets applied.guardianSets) (storedGuardianSetCountBound + 2) :=
    applyGovernance_keeps_guardianSetsWellFormed crypto (handCoreState before) (handCoreState applied) now.microseconds
      vaa.timestamp (handGovernanceAction action) storedGuardianSetCountBound hrange.storedSetsWellFormed
      hrange.expiryInRange hhandApply
  obtain ⟨happliedSorted, happliedExpiries, happliedCount⟩ := generatedGuardianSetsFacts applied.guardianSets _ happliedHand
  have happliedFuel : applied.guardianSets.entries.length < DamlLF.defaultFuel := by
    simp only [storedGuardianSetCountBound, DamlLF.defaultFuel] at happliedCount ⊢
    omega
  have hprune : DamlLF.bindM (State.pruneStoredGuardianSets now) (fun pruneOf => pruneOf applied.guardianSets)
      = .ok ⟨prunedGuardianSetEntries now applied.guardianSets⟩ :=
    pruneStoredGuardianSets_generated now applied.guardianSets hrange.nowInRange happliedExpiries happliedFuel
      happliedSorted
  simp only [hprune, DamlLF.bindM_ok]
  have hprunedSublist := prunedGuardianSetEntries_sublist now applied.guardianSets
  have hsuccessorHand : handCoreState { applied with guardianSets := ⟨prunedGuardianSetEntries now applied.guardianSets⟩ }
      = { handCoreState applied with
          guardianSets := VaaGovernance.pruneStoredGuardianSets now.microseconds (handCoreState applied).guardianSets } := by
    simp only [handCoreState, handGuardianSets_pruned now applied.guardianSets happliedSorted]
  obtain ⟨keepsResult, hkeeps, hkeepsAgree⟩ := checkGovernanceKeepsGenesisFields_agrees before
    { applied with guardianSets := ⟨prunedGuardianSetEntries now applied.guardianSets⟩ }
  rw [hsuccessorHand] at hkeepsAgree
  simp only [handCoreState] at hkeepsAgree
  simp only [hkeeps, DamlLF.bindM_ok]
  simp only [handCoreState]
  cases keepsResult with
  | Left message =>
    simp only [ResultsAgree, reduceCtorEq, false_iff] at hkeepsAgree
    obtain ⟨failure, hfailure⟩ := exists_error_of_ne_ok hkeepsAgree
    simp [hfailure, OutcomeAgrees]
  | Right =>
  rw [hkeepsAgree.mp rfl]
  obtain ⟨feeResult, hfee, hfeeAgree⟩ := checkOnlySetMessageFeeChangesTheMessageFee_agrees before
    { applied with guardianSets := ⟨prunedGuardianSetEntries now applied.guardianSets⟩ } action vaa.timestamp
  rw [hsuccessorHand] at hfeeAgree
  simp only [handCoreState] at hfeeAgree
  simp only [hfee, DamlLF.bindM_ok]
  cases feeResult with
  | Left message =>
    simp only [ResultsAgree, reduceCtorEq, false_iff] at hfeeAgree
    obtain ⟨failure, hfailure⟩ := exists_error_of_ne_ok hfeeAgree
    simp [hfailure, OutcomeAgrees]
  | Right =>
  rw [hfeeAgree.mp rfl]
  have hsuccessorExpiries : GuardianSetExpiriesInRange ⟨prunedGuardianSetEntries now applied.guardianSets⟩ :=
    fun entry hentry => happliedExpiries entry (hprunedSublist.subset hentry)
  have hsuccessorFuel : (prunedGuardianSetEntries now applied.guardianSets).length < DamlLF.defaultFuel :=
    Nat.lt_of_le_of_lt hprunedSublist.length_le happliedFuel
  obtain ⟨boundsResult, hbounds, hboundsAgree⟩ := checkGovernanceBoundsGuardianSets_agrees applied
    { applied with guardianSets := ⟨prunedGuardianSetEntries now applied.guardianSets⟩ } now hrange.nowInRange
    happliedExpiries hsuccessorExpiries happliedFuel hsuccessorFuel
  rw [hsuccessorHand] at hboundsAgree
  simp only [handCoreState] at hboundsAgree
  simp only [hbounds, DamlLF.bindM_ok]
  cases boundsResult with
  | Left message =>
    simp only [ResultsAgree, reduceCtorEq, false_iff] at hboundsAgree
    obtain ⟨failure, hfailure⟩ := exists_error_of_ne_ok hboundsAgree
    simp [hfailure, OutcomeAgrees]
  | Right =>
  rw [hboundsAgree.mp rfl]
  cases action <;> simp [DA.Types.«$$WRight», OutcomeAgrees, handGovernanceOutcome, handCoreState, handFeeWithdrawal,
    handGovernanceAction, VaaGovernance.feeWithdrawalFor, pure, Except.pure, hhashField,
    handGuardianSets_pruned now applied.guardianSets happliedSorted]

end Refinement
