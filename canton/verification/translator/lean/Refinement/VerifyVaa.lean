import Refinement.ForEach
import Refinement.StrictlyAscending
import VaaGovernance.Vaa

/-! Refinement of the generated `Wormhole.Core.VAA.verifyVAA` against the phase 1 hand model, modulo error messages. -/

namespace Refinement

open LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core

/-! ### Abstraction from generated values to hand-model values -/

def handGuardianAddress : Bytes.GuardianAddress → VaaGovernance.GuardianAddress
  | .GuardianAddress hexText => ⟨hexText⟩

def generatedGuardianAddress (address : VaaGovernance.GuardianAddress) : Bytes.GuardianAddress :=
  .GuardianAddress address.hexText

def handGuardianPublicKey : Bytes.GuardianPublicKey → VaaGovernance.GuardianPublicKey
  | .GuardianPublicKey hexText => ⟨hexText⟩

def handSignatureR : Bytes.EcdsaSignatureR → VaaGovernance.EcdsaSignatureR
  | .EcdsaSignatureR hexText => ⟨hexText⟩

def handSignatureS : Bytes.EcdsaSignatureS → VaaGovernance.EcdsaSignatureS
  | .EcdsaSignatureS hexText => ⟨hexText⟩

def handVaaDigest : Bytes.VaaDigest → VaaGovernance.VaaDigest
  | .VaaDigest hexText => ⟨hexText⟩

def handGuardianSetMember (member : GuardianSet.GuardianSetMember) : VaaGovernance.GuardianSetMember :=
  { address := handGuardianAddress member.address, publicKey := member.publicKey.map handGuardianPublicKey }

def handGuardianSet (guardianSet : GuardianSet.GuardianSet) : VaaGovernance.GuardianSet :=
  { members := guardianSet.members.map handGuardianSetMember,
    expirationTime := guardianSet.expirationTime.map (·.microseconds) }

def handSignature (signature : VAA.Signature) : VaaGovernance.Signature :=
  { guardianIndex := signature.guardianIndex, r := handSignatureR signature.r, s := handSignatureS signature.s,
    v := signature.v }

/-! ### Opaque crypto: the generated wrappers agree with a hand-model `CryptoPrimitives` -/

/-- The generated `derSignature`, `derPublicKey` and `verifySecp256k1Signature` chain inside `verifyGuardianSignature`. -/
def generatedSignatureVerifies (signatureR : Bytes.EcdsaSignatureR) (signatureS : Bytes.EcdsaSignatureS)
    (digest : Bytes.VaaDigest) (publicKey : Bytes.GuardianPublicKey) : DamlLF.M Bool :=
  DamlLF.bindM (DamlLF.bindM (VAA.derSignature signatureR) fun withS => withS signatureS) fun derEncodedSignature =>
    DamlLF.bindM (VAA.derPublicKey publicKey) fun derEncodedPublicKey =>
      DamlLF.bindM (DamlLF.bindM (VAA.verifySecp256k1Signature derEncodedSignature) fun withDigest => withDigest digest)
        fun withPublicKey => withPublicKey derEncodedPublicKey

/-- Hypothesis: the generated crypto wrappers succeed and compute the hand-model primitives. -/
structure GeneratedCryptoAgrees (crypto : VaaGovernance.CryptoPrimitives) : Prop where
  guardianAddress : ∀ publicKey,
    GuardianSet.guardianAddressFromPublicKey publicKey
      = .ok (generatedGuardianAddress (crypto.guardianAddressFromPublicKey (handGuardianPublicKey publicKey)))
  signatureVerifies : ∀ signatureR signatureS digest publicKey,
    generatedSignatureVerifies signatureR signatureS digest publicKey
      = .ok (crypto.verifySecp256k1Signature (handSignatureR signatureR) (handSignatureS signatureS)
          (handVaaDigest digest) (handGuardianPublicKey publicKey))

/-- The generated per-signature check, as `forA_` receives it. -/
def generatedSignatureCheck (guardianSet : GuardianSet.GuardianSet) (digest : Bytes.VaaDigest)
    (signature : VAA.Signature) : DamlLF.M (Either String Unit) :=
  DamlLF.bindM (DamlLF.bindM (VAA.verifyGuardianSignature guardianSet) fun withDigest => withDigest digest)
    fun withSignature => withSignature signature

/-- Generated and hand results agree: both succeed, or both fail. -/
def ResultsAgree (generated : Either String Unit) (hand : Except String Unit) : Prop :=
  generated = .Right () ↔ hand = .ok ()

open LF_daml_stdlib_3_7_3_dcdd7130 LF_daml_prim_DA_Types_1_0_0_5aee9b21 in
theorem assertMsgEither_eq :
    DamlLF.bindM (DA.Internal.Assert.assertMsg (Either String) (fun _ _ => inferInstance))
        (fun withDictionary => withDictionary DA.Internal.Assert.«$$fCanAssertEither»)
      = .ok (fun message => .ok (fun condition => .ok (assertEither message condition))) := by
  simp [DA.Internal.Assert.assertMsg, DA.Internal.Assert.«$$fCanAssertEither», assertEither,
    DA.Internal.Prelude.«$$fActionEither», DA.Internal.Assert.«$$cassertFail1», DamlLF.defaultFuel,
    DA.Internal.Prelude.«$$fApplicativeEither», DA.Types.«$$WLeft», DA.Types.«$$WRight»]
  funext message; congr 1; funext condition; cases condition <;> rfl

open LF_daml_stdlib_3_7_3_dcdd7130 in
theorem assertMsgEitherWithMessage_eq (message : String) :
    DamlLF.bindM (DA.Internal.Assert.assertMsg (Either String) (fun _ _ => inferInstance))
        (fun withDictionary => DamlLF.bindM (withDictionary DA.Internal.Assert.«$$fCanAssertEither»)
          (fun withMessage => withMessage message))
      = .ok (fun condition => .ok (assertEither message condition)) := by
  simp [DA.Internal.Assert.assertMsg, DA.Internal.Assert.«$$fCanAssertEither», assertEither,
    DA.Internal.Prelude.«$$fActionEither», DA.Internal.Assert.«$$cassertFail1», DamlLF.defaultFuel,
    DA.Internal.Prelude.«$$fApplicativeEither», LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.«$$WLeft»,
    LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.«$$WRight»]
  funext condition; cases condition <;> rfl

theorem guardianSetMemberAt_eq (guardianSet : GuardianSet.GuardianSet) (index : Int)
    (hfuel : guardianSet.members.length < DamlLF.defaultFuel) (hindex : index ≤ DamlLF.int64MaxValue) :
    DamlLF.bindM (GuardianSet.guardianSetMemberAt guardianSet) (fun atIndex => atIndex index)
      = .ok (listElementAt guardianSet.members index) := by
  have := totalIndex_eq guardianSet.members index DamlLF.defaultFuel hfuel hindex
  simpa [GuardianSet.guardianSetMemberAt] using this

@[simp] theorem exceptPure_eq {α : Type} (value : α) : (pure value : DamlLF.M α) = .ok value := rfl

theorem handListElementAt_map {α β : Type} (transform : α → β) (elements : List α) (index : Int) :
    VaaGovernance.listElementAt (elements.map transform) index = (listElementAt elements index).map transform := by
  unfold VaaGovernance.listElementAt listElementAt
  split <;> simp

theorem handGuardianAddress_generated (address : VaaGovernance.GuardianAddress) :
    handGuardianAddress (generatedGuardianAddress address) = address := rfl

theorem handGuardianAddress_eq_iff (generated : Bytes.GuardianAddress) (hand : VaaGovernance.GuardianAddress) :
    hand = handGuardianAddress generated ↔ hand.hexText = generated.1 := by
  cases generated; cases hand; simp [handGuardianAddress]

open LF_daml_stdlib_3_7_3_dcdd7130 in
theorem generatedSignatureCheck_agrees (crypto : VaaGovernance.CryptoPrimitives)
    (hcrypto : GeneratedCryptoAgrees crypto) (guardianSet : GuardianSet.GuardianSet) (digest : Bytes.VaaDigest)
    (signature : VAA.Signature) (hfuel : guardianSet.members.length < DamlLF.defaultFuel)
    (hindex : signature.guardianIndex ≤ DamlLF.int64MaxValue) :
    ∃ result, generatedSignatureCheck guardianSet digest signature = .ok result ∧
      ResultsAgree result (VaaGovernance.verifyGuardianSignature crypto (handGuardianSet guardianSet)
        (handVaaDigest digest) (handSignature signature)) := by
  unfold generatedSignatureCheck VAA.verifyGuardianSignature
  simp only [DamlLF.pureM_eq, DamlLF.bindM_ok]
  simp only [← generatedSignatureVerifies.eq_1, hcrypto.signatureVerifies, hcrypto.guardianAddress]
  simp only [VAA.«$$$$sc_verifyGuardianSignature_4», assertMsgEither_eq, guardianSetMemberAt_eq guardianSet _ hfuel hindex]
  simp [DA.Internal.Prelude.«$$c$u003e$u003e$u003d1», DA.Either.optionalToEither, VAA.«$$$$sc_verifyGuardianSignature_1»,
    VAA.«$$$$sc_verifyGuardianSignature_2», VAA.«$$$$sc_verifyGuardianSignature_3», VAA.«$$$$sc_verifyGuardianSignature_5»,
    DamlLF.Builtin.int64ToText, DamlLF.Builtin.appendText, Bytes.«$$c$u003d$u003d8»]
  simp only [VaaGovernance.verifyGuardianSignature, VaaGovernance.guardianSetMemberAt, handGuardianSet,
    handListElementAt_map, handSignature]
  cases listElementAt guardianSet.members signature.guardianIndex with
  | none => simp [ResultsAgree]
  | some member =>
    cases hkey : member.publicKey with
    | none => simp [ResultsAgree, hkey, handGuardianSetMember]
    | some publicKey =>
      simp [hkey, handGuardianSetMember, generatedGuardianAddress]
      have haddress : (crypto.guardianAddressFromPublicKey (handGuardianPublicKey publicKey) ==
          handGuardianAddress member.address)
          = decide ((crypto.guardianAddressFromPublicKey (handGuardianPublicKey publicKey)).hexText = member.address.1) := by
        rw [Bool.eq_iff_iff]; simp [handGuardianAddress_eq_iff]
      rw [haddress]
      by_cases hmatch : (crypto.guardianAddressFromPublicKey (handGuardianPublicKey publicKey)).hexText = member.address.1 <;>
        cases crypto.verifySecp256k1Signature (handSignatureR signature.r) (handSignatureS signature.s)
          (handVaaDigest digest) (handGuardianPublicKey publicKey) <;>
        simp [hmatch, assertEither, VaaGovernance.assertMsg, ResultsAgree] <;> first | rfl | (intro hcontra; cases hcontra)

end Refinement

namespace Refinement
open LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core

theorem unixEpoch_eq : GuardianSet.«$$$$sc_truncateToWholeSecond_1» = .ok ⟨0⟩ := by
  rfl

/-- A Daml `Time` value: inside the Daml-LF timestamp range. -/
def TimestampInRange (timestamp : DamlLF.Timestamp) : Prop :=
  DamlLF.Builtin.minTimestampMicroseconds ≤ timestamp.microseconds ∧
    timestamp.microseconds ≤ DamlLF.Builtin.maxTimestampMicroseconds

theorem flooredRemainder_eq (microseconds : Int) :
    (if microseconds.tmod 1000000 < 0 then microseconds.tmod 1000000 + 1000000 else microseconds.tmod 1000000)
      = microseconds % 1000000 := by
  rw [Int.tmod_eq_emod]
  split <;> split <;> omega

open LF_daml_stdlib_3_7_3_dcdd7130 in
theorem truncateToWholeSecond_eq (timestamp : DamlLF.Timestamp) (hrange : TimestampInRange timestamp) :
    GuardianSet.truncateToWholeSecond timestamp
      = .ok ⟨VaaGovernance.truncateToWholeSecond timestamp.microseconds⟩ := by
  obtain ⟨hlow, hhigh⟩ := hrange
  simp only [DamlLF.Builtin.minTimestampMicroseconds, DamlLF.Builtin.maxTimestampMicroseconds] at hlow hhigh
  have hremainder := flooredRemainder_eq timestamp.microseconds
  simp only [VaaGovernance.truncateToWholeSecond, VaaGovernance.microsecondsPerSecond]
  simp [GuardianSet.truncateToWholeSecond, unixEpoch_eq, DA.Time.subTime, DA.Time.addRelTime,
    DA.Internal.Time.timeToMicrosecondsSinceEpoch, DA.Time.convertMicrosecondsToRelTime,
    DA.Time.convertRelTimeToMicroseconds, DA.Internal.Time.microsecondsSinceEpochToTime,
    DamlLF.Builtin.timestampToUnixMicroseconds, LF_daml_prim_0_0_0_c83d3218.GHC.Num.«$u0025»,
    DamlLF.Builtin.modInt64, GuardianSet.microsecondsPerSecond]
  have hbounds : -1000000 < timestamp.microseconds.tmod 1000000 ∧ timestamp.microseconds.tmod 1000000 < 1000000 := by
    rw [Int.tmod_eq_emod]; split <;> omega
  have hsubZero := subInt64_ok timestamp.microseconds 0
    (by simp [DamlLF.int64MinValue]; omega) (by simp [DamlLF.int64MaxValue]; omega)
  simp only [hsubZero, DamlLF.bindM_ok]
  by_cases hneg : timestamp.microseconds.tmod 1000000 < 0
  · simp only [hneg, ite_true] at hremainder
    have hadd := addInt64_ok (timestamp.microseconds.tmod 1000000) 1000000
      (by simp [DamlLF.int64MinValue]; omega) (by simp [DamlLF.int64MaxValue]; omega)
    have hsub := subInt64_ok timestamp.microseconds (timestamp.microseconds.tmod 1000000 + 1000000)
      (by simp [DamlLF.int64MinValue]; omega) (by simp [DamlLF.int64MaxValue]; omega)
    have haddZero := addInt64_ok 0 (timestamp.microseconds - (timestamp.microseconds.tmod 1000000 + 1000000))
      (by simp [DamlLF.int64MinValue]; omega) (by simp [DamlLF.int64MaxValue]; omega)
    have hinRange : DamlLF.Builtin.minTimestampMicroseconds ≤ timestamp.microseconds - (timestamp.microseconds.tmod 1000000 + 1000000) ∧
        timestamp.microseconds - (timestamp.microseconds.tmod 1000000 + 1000000) ≤ DamlLF.Builtin.maxTimestampMicroseconds := by
      simp only [DamlLF.Builtin.minTimestampMicroseconds, DamlLF.Builtin.maxTimestampMicroseconds]; omega
    simp [hneg, hadd, hsub, haddZero, DamlLF.Builtin.unixMicrosecondsToTimestamp, hinRange]
  · simp only [hneg, ite_false] at hremainder
    have hsub := subInt64_ok timestamp.microseconds (timestamp.microseconds.tmod 1000000)
      (by simp [DamlLF.int64MinValue]; omega) (by simp [DamlLF.int64MaxValue]; omega)
    have haddZero := addInt64_ok 0 (timestamp.microseconds - timestamp.microseconds.tmod 1000000)
      (by simp [DamlLF.int64MinValue]; omega) (by simp [DamlLF.int64MaxValue]; omega)
    have hinRange : DamlLF.Builtin.minTimestampMicroseconds ≤ timestamp.microseconds - timestamp.microseconds.tmod 1000000 ∧
        timestamp.microseconds - timestamp.microseconds.tmod 1000000 ≤ DamlLF.Builtin.maxTimestampMicroseconds := by
      simp only [DamlLF.Builtin.minTimestampMicroseconds, DamlLF.Builtin.maxTimestampMicroseconds]; omega
    simp [hneg, hsub, haddZero, DamlLF.Builtin.unixMicrosecondsToTimestamp, hinRange]

theorem isActiveAt_eq (guardianSet : GuardianSet.GuardianSet) (now : DamlLF.Timestamp) (hnow : TimestampInRange now)
    (hexpiry : ∀ expiry, guardianSet.expirationTime = some expiry → TimestampInRange expiry) :
    DamlLF.bindM (GuardianSet.isActiveAt guardianSet) (fun atTime => atTime now)
      = .ok (VaaGovernance.isActiveAt (handGuardianSet guardianSet) now.microseconds) := by
  cases hcase : guardianSet.expirationTime with
  | none => simp [GuardianSet.isActiveAt, VaaGovernance.isActiveAt, handGuardianSet, hcase]
  | some expiry =>
    simp [GuardianSet.isActiveAt, VaaGovernance.isActiveAt, handGuardianSet, hcase, truncateToWholeSecond_eq now hnow,
      truncateToWholeSecond_eq expiry (hexpiry expiry hcase)]

theorem quorum_eq (guardianCount : Int) (hlow : 0 ≤ guardianCount) (hhigh : guardianCount ≤ 1000000) :
    GuardianSet.quorum guardianCount = .ok (VaaGovernance.quorum guardianCount) := by
  have hmul : DamlLF.Builtin.mulInt64 guardianCount 2 = .ok (guardianCount * 2) := by
    simp only [DamlLF.Builtin.mulInt64, DamlLF.Builtin.checkInt64]
    split
    · rfl
    · rename_i hcondition; exfalso; apply hcondition; simp only [DamlLF.int64MinValue, DamlLF.int64MaxValue]; omega
  have hdiv : DamlLF.Builtin.divInt64 (guardianCount * 2) 3 = .ok ((guardianCount * 2).tdiv 3) := by
    have hbounds : 0 ≤ (guardianCount * 2).tdiv 3 ∧ (guardianCount * 2).tdiv 3 ≤ guardianCount * 2 := by
      rw [Int.tdiv_eq_ediv_of_nonneg (by omega)]; omega
    simp only [DamlLF.Builtin.divInt64, DamlLF.Builtin.checkInt64, show (3 : Int) ≠ 0 by decide, ite_false]
    split
    · rfl
    · rename_i hcondition; exfalso; apply hcondition; simp only [DamlLF.int64MinValue, DamlLF.int64MaxValue]; omega
  have hadd := addInt64_ok ((guardianCount * 2).tdiv 3) 1
    (by rw [Int.tdiv_eq_ediv_of_nonneg (by omega)]; simp [DamlLF.int64MinValue]; omega)
    (by rw [Int.tdiv_eq_ediv_of_nonneg (by omega)]; simp [DamlLF.int64MaxValue]; omega)
  simp [GuardianSet.quorum, VaaGovernance.quorum, hmul, hdiv, hadd]

theorem forEachEither_agrees {α β : Type} (check : α → DamlLF.M (Either String Unit))
    (handCheck : β → Except String Unit) (abstraction : α → β) :
    ∀ elements : List α,
      (∀ element ∈ elements, ∃ result, check element = .ok result ∧ ResultsAgree result (handCheck (abstraction element))) →
      ∃ result, forEachEither check elements = .ok result ∧
        ResultsAgree result (VaaGovernance.forEachOrFail handCheck (elements.map abstraction))
  | [], _ => ⟨.Right (), rfl, by simp [ResultsAgree, VaaGovernance.forEachOrFail]⟩
  | element :: rest, hall => by
    obtain ⟨checked, hcheck, hagree⟩ := hall element (by simp)
    obtain ⟨restChecked, hrest, hrestAgree⟩ :=
      forEachEither_agrees check handCheck abstraction rest (fun other hother => hall other (by simp [hother]))
    simp only [forEachEither, hcheck, hrest, List.map_cons, VaaGovernance.forEachOrFail]
    cases checked with
    | Left message =>
      refine ⟨.Left message, rfl, ?_⟩
      simp only [ResultsAgree] at hagree ⊢
      cases hhand : handCheck (abstraction element) with
      | error failure => simp [bind, Except.bind]
      | ok success => simp [hhand] at hagree
    | Right success =>
      refine ⟨restChecked, rfl, ?_⟩
      simp only [ResultsAgree] at hagree hrestAgree
      simp only [ResultsAgree]
      have hhand : handCheck (abstraction element) = .ok () := hagree.mp trivial
      simp [hhand, hrestAgree, bind, Except.bind]

theorem foldr_mapPure {α β : Type} (transform : α → β) :
    ∀ elements : List α,
      DamlLF.Builtin.foldr (fun element => Except.ok fun (mapped : List β) => Except.ok (transform element :: mapped))
        [] elements = .ok (elements.map transform)
  | [] => rfl
  | element :: rest => by
    rw [DamlLF.Builtin.foldr, foldr_mapPure transform rest]; rfl

theorem signatureIndices_eq (signatures : List VAA.Signature) :
    DamlLF.bindM VAA.«$$$$sc_verifyVAA_5» (fun indicesOf => indicesOf signatures)
      = .ok (signatures.map (·.guardianIndex)) := by
  simp [VAA.«$$$$sc_verifyVAA_5», LF_daml_prim_0_0_0_c83d3218.GHC.Base.map, LF_daml_prim_0_0_0_c83d3218.GHC.Base.foldr,
    foldr_mapPure]

theorem verifyGuardianSignature_eq (guardianSet : GuardianSet.GuardianSet) :
    VAA.verifyGuardianSignature guardianSet
      = .ok (fun digest => .ok (fun signature => generatedSignatureCheck guardianSet digest signature)) := by
  rfl

def handVaa (vaa : VAA.VAA) : VaaGovernance.VAA :=
  { version := vaa.version, guardianSetIndex := vaa.guardianSetIndex, signatures := vaa.signatures.map handSignature,
    timestamp := vaa.timestamp, nonce := vaa.nonce, emitterChain := vaa.emitterChain,
    emitterAddress := match vaa.emitterAddress with | .EmitterAddress hexText => ⟨hexText⟩,
    sequenceHexText := match vaa.sequence with | .VaaSequence hexText => hexText,
    consistencyLevel := vaa.consistencyLevel,
    payload := match vaa.payload with | .MessagePayload hexText => ⟨hexText⟩,
    bodyHexText := match vaa.body with | .HexBytes hexText => hexText,
    hash := handVaaDigest vaa.hash }

/-- Bounds the generated code needs: Int64 arithmetic, fuel, and Daml-LF timestamp range. -/
structure VerifyVaaInputsInRange (guardianSet : GuardianSet.GuardianSet) (vaa : VAA.VAA) (now : DamlLF.Timestamp) : Prop where
  guardianCount : guardianSet.members.length < DamlLF.defaultFuel
  signatureCount : vaa.signatures.length < DamlLF.defaultFuel
  signatureIndex : ∀ signature ∈ vaa.signatures, signature.guardianIndex ≤ DamlLF.int64MaxValue
  nowInRange : TimestampInRange now
  expiryInRange : ∀ expiry, guardianSet.expirationTime = some expiry → TimestampInRange expiry

open LF_daml_stdlib_3_7_3_dcdd7130 in
/-- The generated `verifyVAA` always returns a value, and it accepts exactly when the hand model accepts. -/
theorem verifyVAA_refines (crypto : VaaGovernance.CryptoPrimitives) (hcrypto : GeneratedCryptoAgrees crypto)
    (guardianSet : GuardianSet.GuardianSet) (vaa : VAA.VAA) (now : DamlLF.Timestamp)
    (hrange : VerifyVaaInputsInRange guardianSet vaa now) :
    ∃ result,
      DamlLF.bindM (DamlLF.bindM (VAA.verifyVAA guardianSet) (fun withVaa => withVaa vaa)) (fun atTime => atTime now)
        = .ok result ∧
      ResultsAgree result (VaaGovernance.verifyVAA crypto (handGuardianSet guardianSet) (handVaa vaa) now.microseconds) := by
  have hmembers : guardianSet.members.length ≤ DamlLF.int64MaxValue := by
    have := hrange.guardianCount; simp [DamlLF.defaultFuel, DamlLF.int64MaxValue] at this ⊢; omega
  have hsignatures : vaa.signatures.length ≤ DamlLF.int64MaxValue := by
    have := hrange.signatureCount; simp [DamlLF.defaultFuel, DamlLF.int64MaxValue] at this ⊢; omega
  have hquorum := quorum_eq guardianSet.members.length (by omega)
    (by have := hrange.guardianCount; simp [DamlLF.defaultFuel] at this; omega)
  have hascending := checkIsStrictlyAscending_refines (vaa.signatures.map (·.guardianIndex)) DamlLF.defaultFuel
    (by simpa using hrange.signatureCount)
  simp only [VAA.verifyVAA, verifyGuardianSignature_eq, DamlLF.pureM_eq, DamlLF.bindM_ok]
  simp only [GuardianSet.numGuardians, length_eq _ hmembers, length_eq _ hsignatures, DamlLF.bindM_ok, hquorum,
    forA_signatures_eq, signatureIndices_eq, hascending, isActiveAt_eq guardianSet now hrange.nowInRange hrange.expiryInRange,
    VAA.«$$$$sc_verifyVAA_1», VAA.«$$$$sc_verifyVAA_2», VAA.«$$$$sc_verifyVAA_6», VAA.«$$$$sc_verifyGuardianSignature_4»,
    assertMsgEitherWithMessage_eq]
  simp only [DA.Internal.Prelude.«$$c$u003e$u003e$u003d1», VAA.«$$$$sc_verifyVAA_3», VAA.«$$$$sc_verifyVAA_4»,
    DamlLF.Builtin.int64ToText, DamlLF.Builtin.appendText, DamlLF.Builtin.greater_int, DamlLF.Builtin.greaterEq_int,
    exceptPure_eq, DamlLF.bindM_ok, DamlLF.pureM_eq, assertMsgEither_eq]
  obtain ⟨checksResult, hchecks, hchecksAgree⟩ :=
    forEachEither_agrees (generatedSignatureCheck guardianSet vaa.hash)
      (VaaGovernance.verifyGuardianSignature crypto (handGuardianSet guardianSet) (handVaaDigest vaa.hash))
      handSignature vaa.signatures
      (fun signature hmember => generatedSignatureCheck_agrees crypto hcrypto guardianSet vaa.hash signature
        hrange.guardianCount (hrange.signatureIndex signature hmember))
  simp only [hchecks]
  have hcount : VaaGovernance.numGuardians (handGuardianSet guardianSet) = guardianSet.members.length := by
    simp [VaaGovernance.numGuardians, handGuardianSet]
  simp only [VaaGovernance.verifyVAA, hcount, handVaa, List.length_map, List.map_map]
  have hindices : (VaaGovernance.Signature.guardianIndex ∘ handSignature) = (·.guardianIndex) := rfl
  rw [hindices]
  by_cases hnonEmpty : 0 < guardianSet.members.length <;>
  by_cases hactive : VaaGovernance.isActiveAt (handGuardianSet guardianSet) now.microseconds = true <;>
  by_cases hquorumMet : VaaGovernance.quorum guardianSet.members.length ≤ (vaa.signatures.length : Int) <;>
  by_cases hascendingMet :
    VaaGovernance.checkIsStrictlyAscending (vaa.signatures.map (·.guardianIndex)) = true <;>
  simp [assertEither, VaaGovernance.assertMsg, ResultsAgree, hnonEmpty, hactive, hquorumMet, hascendingMet,
    bind, Except.bind]
  exact hchecksAgree

end Refinement
