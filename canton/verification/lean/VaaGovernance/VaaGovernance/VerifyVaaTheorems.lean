import VaaGovernance.Vaa
import VaaGovernance.GuardianSetLemmas
import VaaGovernance.QuorumTheorems

/-! P1: soundness and completeness of `verifyVAA`. -/

namespace VaaGovernance

/-- A guardian at `position` holds `publicKey`, the key derives its address, and the key signed `digest`. -/
def SignerIsVerified (crypto : CryptoPrimitives) (Signed : GuardianPublicKey → VaaDigest → Prop)
    (guardianSet : GuardianSet) (digest : VaaDigest) (signer : Nat × GuardianPublicKey) : Prop :=
  ∃ member, guardianSet.members[signer.1]? = some member ∧ member.publicKey = some signer.2 ∧
    crypto.guardianAddressFromPublicKey signer.2 = member.address ∧ Signed signer.2 digest

/-- ECDSA unforgeability, as a hypothesis on the abstract builtin. -/
def Secp256k1VerifyImpliesSigned (crypto : CryptoPrimitives) (Signed : GuardianPublicKey → VaaDigest → Prop) : Prop :=
  ∀ signatureR signatureS digest publicKey,
    crypto.verifySecp256k1Signature signatureR signatureS digest publicKey = true → Signed publicKey digest

theorem checkIsStrictlyAscending_iff_pairwise : ∀ indices : List Int,
    checkIsStrictlyAscending indices = true ↔ indices.Pairwise (· < ·)
  | [] => by simp [checkIsStrictlyAscending]
  | [_] => by simp [checkIsStrictlyAscending]
  | first :: second :: rest => by
    have ih := checkIsStrictlyAscending_iff_pairwise (second :: rest)
    simp only [checkIsStrictlyAscending, Bool.and_eq_true, decide_eq_true_eq, ih]
    constructor
    · rintro ⟨hLess, hRest⟩
      refine List.Pairwise.cons ?_ hRest
      intro other hOther
      rcases List.mem_cons.1 hOther with h | h
      · omega
      · have := List.rel_of_pairwise_cons hRest h; omega
    · intro h
      exact ⟨List.rel_of_pairwise_cons h (List.mem_cons_self ..), h.of_cons⟩

theorem verifyGuardianSignature_ok_iff (crypto : CryptoPrimitives) (guardianSet : GuardianSet)
    (digest : VaaDigest) (signature : Signature) :
    verifyGuardianSignature crypto guardianSet digest signature = .ok () ↔
      ∃ member publicKey, guardianSetMemberAt guardianSet signature.guardianIndex = some member ∧
        member.publicKey = some publicKey ∧ crypto.guardianAddressFromPublicKey publicKey = member.address ∧
        crypto.verifySecp256k1Signature signature.r signature.s digest publicKey = true := by
  unfold verifyGuardianSignature
  split
  · rename_i hNone; simp [hNone]
  · rename_i member hMember
    split
    · rename_i hNoKey; simp [hMember, hNoKey]
    · rename_i publicKey hKey
      simp only [unit_bind_ok_iff, assertMsg_ok_iff, beq_iff_eq]
      constructor
      · rintro ⟨h1, h2⟩; exact ⟨member, publicKey, hMember, hKey, h1, h2⟩
      · rintro ⟨member', publicKey', hMember', hKey', h1, h2⟩
        rw [hMember] at hMember'; cases hMember'
        rw [hKey] at hKey'; cases hKey'
        exact ⟨h1, h2⟩

theorem verifyVAA_ok_iff (crypto : CryptoPrimitives) (guardianSet : GuardianSet) (vaa : VAA) (now : Time) :
    verifyVAA crypto guardianSet vaa now = .ok () ↔
      numGuardians guardianSet > 0 ∧ isActiveAt guardianSet now = true ∧
      (vaa.signatures.length : Int) ≥ quorum (numGuardians guardianSet) ∧
      (vaa.signatures.map (·.guardianIndex)).Pairwise (· < ·) ∧
      ∀ signature ∈ vaa.signatures, verifyGuardianSignature crypto guardianSet vaa.hash signature = .ok () := by
  unfold verifyVAA
  simp only [unit_bind_ok_iff, assertMsg_ok_iff, decide_eq_true_eq, forEachOrFail_ok_iff,
    checkIsStrictlyAscending_iff_pairwise]

/-- The verified signer of one signature, when its member and key exist. -/
def signerOfSignature (guardianSet : GuardianSet) (signature : Signature) : Option (Nat × GuardianPublicKey) :=
  (guardianSetMemberAt guardianSet signature.guardianIndex).bind
    (fun member => member.publicKey.map (fun publicKey => (signature.guardianIndex.toNat, publicKey)))

theorem filterMap_length_of_all_some {α β : Type} (transform : α → Option β) :
    ∀ elements : List α, (∀ element ∈ elements, (transform element).isSome) →
      (elements.filterMap transform).length = elements.length
  | [], _ => rfl
  | head :: rest, hAll => by
    have hHead := hAll head (List.mem_cons_self ..)
    have ih := filterMap_length_of_all_some transform rest (fun element h => hAll element (List.mem_cons_of_mem _ h))
    cases hTransform : transform head with
    | none => rw [hTransform] at hHead; simp at hHead
    | some value => simp [hTransform, ih]

theorem pairwise_filterMap_of_pairwise {α β : Type} (transform : α → Option β) (relation : α → α → Prop)
    (targetRelation : β → β → Prop)
    (hTransfer : ∀ first second firstImage secondImage, relation first second → transform first = some firstImage →
      transform second = some secondImage → targetRelation firstImage secondImage) :
    ∀ elements : List α, elements.Pairwise relation → (elements.filterMap transform).Pairwise targetRelation
  | [], _ => by simp
  | head :: rest, hPairwise => by
    have ih := pairwise_filterMap_of_pairwise transform relation targetRelation hTransfer rest hPairwise.of_cons
    cases hTransform : transform head with
    | none => simpa [List.filterMap_cons, hTransform] using ih
    | some headImage =>
      simp only [List.filterMap_cons, hTransform]
      refine List.Pairwise.cons ?_ ih
      intro otherImage hOther
      obtain ⟨other, hOtherMem, hOtherTransform⟩ := List.mem_filterMap.1 hOther
      exact hTransfer head other headImage otherImage (List.rel_of_pairwise_cons hPairwise hOtherMem)
        hTransform hOtherTransform

/-- P1 (soundness): an accepted VAA carries a quorum of distinct verified guardian signatures from an active set. -/
theorem verifyVaa_accepted_implies_quorum_of_distinct_signers
    (crypto : CryptoPrimitives) (Signed : GuardianPublicKey → VaaDigest → Prop)
    (hUnforgeable : Secp256k1VerifyImpliesSigned crypto Signed)
    (guardianSet : GuardianSet) (vaa : VAA) (now : Time)
    (hWellFormed : checkGuardianSetMembersAreWellFormed crypto guardianSet.members = .ok ())
    (hAccepted : verifyVAA crypto guardianSet vaa now = .ok ()) :
    isActiveAt guardianSet now = true ∧
    ∃ signers : List (Nat × GuardianPublicKey),
      (signers.length : Int) ≥ quorum (numGuardians guardianSet) ∧
      (signers.map Prod.fst).Pairwise (· < ·) ∧
      (signers.map Prod.snd).Pairwise (· ≠ ·) ∧
      (∀ signer ∈ signers, signer.1 < guardianSet.members.length) ∧
      ∀ signer ∈ signers, SignerIsVerified crypto Signed guardianSet vaa.hash signer := by
  have hMembers := (checkGuardianSetMembersAreWellFormed_ok_iff crypto _).1 hWellFormed
  obtain ⟨_, hActive, hQuorum, hAscending, hEachSignature⟩ := (verifyVAA_ok_iff crypto guardianSet vaa now).1 hAccepted
  have hSignature := fun signature (hMem : signature ∈ vaa.signatures) =>
    (verifyGuardianSignature_ok_iff crypto guardianSet vaa.hash signature).1 (hEachSignature signature hMem)
  refine ⟨hActive, vaa.signatures.filterMap (signerOfSignature guardianSet), ?_, ?_, ?_, ?_, ?_⟩
  · rw [filterMap_length_of_all_some]
    · exact hQuorum
    · intro signature hMem
      obtain ⟨member, publicKey, hMember, hKey, _, _⟩ := hSignature signature hMem
      simp [signerOfSignature, hMember, hKey]
  · rw [List.pairwise_map] at hAscending ⊢
    refine pairwise_filterMap_of_pairwise _ _ _ ?_ _ (hAscending.imp_of_mem (S := fun first second =>
      first.guardianIndex < second.guardianIndex ∧ 0 ≤ first.guardianIndex) ?_)
    · intro first second firstSigner secondSigner hRelation hFirst hSecond
      simp only [signerOfSignature, Option.bind_eq_some_iff, Option.map_eq_some_iff] at hFirst hSecond
      obtain ⟨_, _, _, _, rfl⟩ := hFirst
      obtain ⟨_, _, _, _, rfl⟩ := hSecond
      simp only
      omega
    · intro first second hFirstMem _ hLess
      obtain ⟨member, _, hMember, _⟩ := hSignature first hFirstMem
      exact ⟨hLess, (listElementAt_some hMember).1⟩
  · rw [List.pairwise_map]
    rw [List.pairwise_map] at hAscending
    refine pairwise_filterMap_of_pairwise _ (fun first second => first ∈ vaa.signatures ∧ second ∈ vaa.signatures ∧
      first.guardianIndex < second.guardianIndex) _ ?_ _ (hAscending.imp_of_mem (fun hFirst hSecond hLess =>
        ⟨hFirst, hSecond, hLess⟩))
    intro first second firstSigner secondSigner ⟨hFirstMem, hSecondMem, hLess⟩ hFirst hSecond hSameKey
    simp only [signerOfSignature, Option.bind_eq_some_iff, Option.map_eq_some_iff] at hFirst hSecond
    obtain ⟨firstMember, hFirstMember, firstKey, hFirstKey, rfl⟩ := hFirst
    obtain ⟨secondMember, hSecondMember, secondKey, hSecondKey, rfl⟩ := hSecond
    simp only at hSameKey
    subst hSameKey
    obtain ⟨_, _, hFirstMember', hFirstKey', hFirstDerives, _⟩ := hSignature first hFirstMem
    obtain ⟨_, _, hSecondMember', hSecondKey', hSecondDerives, _⟩ := hSignature second hSecondMem
    rw [hFirstMember] at hFirstMember'; cases hFirstMember'
    rw [hSecondMember] at hSecondMember'; cases hSecondMember'
    rw [hFirstKey] at hFirstKey'; cases hFirstKey'
    rw [hSecondKey] at hSecondKey'; cases hSecondKey'
    have hFirstAt := listElementAt_some hFirstMember
    have hSecondAt := listElementAt_some hSecondMember
    have hSamePosition := address_injective_on_positions hMembers hFirstAt.2 hSecondAt.2
      (hFirstDerives.symm.trans hSecondDerives)
    omega
  · intro signer hSigner
    obtain ⟨signature, hMem, hSignerOf⟩ := List.mem_filterMap.1 hSigner
    simp only [signerOfSignature, Option.bind_eq_some_iff, Option.map_eq_some_iff] at hSignerOf
    obtain ⟨member, hMember, publicKey, _, rfl⟩ := hSignerOf
    exact (List.getElem?_eq_some_iff.1 (listElementAt_some hMember).2).1
  · intro signer hSigner
    obtain ⟨signature, hMem, hSignerOf⟩ := List.mem_filterMap.1 hSigner
    simp only [signerOfSignature, Option.bind_eq_some_iff, Option.map_eq_some_iff] at hSignerOf
    obtain ⟨member, hMember, publicKey, hKey, rfl⟩ := hSignerOf
    obtain ⟨member', publicKey', hMember', hKey', hDerives, hVerify⟩ := hSignature signature hMem
    rw [hMember] at hMember'; cases hMember'
    rw [hKey] at hKey'; cases hKey'
    exact ⟨member, (listElementAt_some hMember).2, hKey, hDerives, hUnforgeable _ _ _ _ hVerify⟩

/-- P1 (completeness): a well-formed submission against an active non-empty set is accepted. -/
theorem verifyVaa_accepts_ascending_quorum_of_valid_keyed_signatures
    (crypto : CryptoPrimitives) (guardianSet : GuardianSet) (vaa : VAA) (now : Time)
    (hNonEmpty : guardianSet.members ≠ [])
    (hActive : isActiveAt guardianSet now = true)
    (hQuorum : (vaa.signatures.length : Int) ≥ quorum (numGuardians guardianSet))
    (hAscending : (vaa.signatures.map (·.guardianIndex)).Pairwise (· < ·))
    (hValid : ∀ signature ∈ vaa.signatures, ∃ member publicKey,
      guardianSetMemberAt guardianSet signature.guardianIndex = some member ∧
      member.publicKey = some publicKey ∧ crypto.guardianAddressFromPublicKey publicKey = member.address ∧
      crypto.verifySecp256k1Signature signature.r signature.s vaa.hash publicKey = true) :
    verifyVAA crypto guardianSet vaa now = .ok () := by
  rw [verifyVAA_ok_iff]
  refine ⟨?_, hActive, hQuorum, hAscending, fun signature hMem =>
    (verifyGuardianSignature_ok_iff crypto guardianSet vaa.hash signature).2 (hValid signature hMem)⟩
  unfold numGuardians
  have : guardianSet.members.length ≠ 0 := by simpa using hNonEmpty
  omega

end VaaGovernance

#print axioms VaaGovernance.verifyVaa_accepted_implies_quorum_of_distinct_signers
#print axioms VaaGovernance.verifyVaa_accepts_ascending_quorum_of_valid_keyed_signatures
