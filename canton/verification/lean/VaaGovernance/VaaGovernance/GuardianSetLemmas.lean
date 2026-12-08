import VaaGovernance.GuardianSet

/-! Characterisations of the guardian-set checks. -/

namespace VaaGovernance

theorem forEachOrFail_range_zip_ok_iff {α : Type} (check : α → Except String Unit) (elements : List α) :
    forEachOrFail (fun (positioned : Nat × α) => check positioned.2) ((List.range elements.length).zip elements)
      = .ok () ↔ ∀ element ∈ elements, check element = .ok () := by
  rw [forEachOrFail_ok_iff]
  have hSnd : ((List.range elements.length).zip elements).map Prod.snd = elements :=
    List.map_snd_zip (by simp)
  constructor
  · intro h element hElement
    rw [← hSnd] at hElement
    obtain ⟨positioned, hMem, rfl⟩ := List.mem_map.1 hElement
    exact h positioned hMem
  · intro h positioned hMem
    exact h positioned.2 (hSnd ▸ List.mem_map_of_mem hMem)

theorem checkGuardianAddressIsUsable_ok_iff (address : GuardianAddress) :
    checkGuardianAddressIsUsable address = .ok () ↔
      address.checkHexValueIsWellFormed = true ∧ address ≠ zeroGuardianAddress := by
  unfold checkGuardianAddressIsUsable
  simp only [unit_bind_ok_iff, assertMsg_ok_iff, decide_eq_true_eq]

theorem checkGuardianAddressesAreWellFormed_ok_iff (addresses : List GuardianAddress) :
    checkGuardianAddressesAreWellFormed addresses = .ok () ↔
      1 ≤ addresses.length ∧ (addresses.length : Int) ≤ maxGuardiansPerSet ∧
      (∀ address ∈ addresses, address.checkHexValueIsWellFormed = true ∧ address ≠ zeroGuardianAddress) ∧
      addresses.Nodup := by
  unfold checkGuardianAddressesAreWellFormed
  simp only [unit_bind_ok_iff, assertMsg_ok_iff, forEachOrFail_range_zip_ok_iff, checkGuardianAddressIsUsable_ok_iff,
    decide_eq_true_eq, beq_iff_eq, distinctElementCount_eq_length_iff_nodup]
  constructor
  · rintro ⟨h1, h2, h3, h4⟩; exact ⟨by omega, h2, h3, h4⟩
  · rintro ⟨h1, h2, h3, h4⟩; exact ⟨by omega, h2, h3, h4⟩

/-- The member facts that `checkGuardianSetMembersAreWellFormed` enforces. -/
def GuardianSetMembersAreWellFormed (crypto : CryptoPrimitives) (members : List GuardianSetMember) : Prop :=
  checkGuardianAddressesAreWellFormed (members.map (·.address)) = .ok () ∧
  ∀ member ∈ members, ∀ publicKey, member.publicKey = some publicKey →
    publicKey.checkHexValueIsWellFormed = true ∧ crypto.guardianAddressFromPublicKey publicKey = member.address

theorem checkMemberPublicKeyDerivesAddress_ok_iff (crypto : CryptoPrimitives) (member : GuardianSetMember) :
    checkMemberPublicKeyDerivesAddress crypto member = .ok () ↔
      ∀ publicKey, member.publicKey = some publicKey →
        publicKey.checkHexValueIsWellFormed = true ∧ crypto.guardianAddressFromPublicKey publicKey = member.address := by
  unfold checkMemberPublicKeyDerivesAddress
  cases hKey : member.publicKey with
  | none => simp [pure, Except.pure]
  | some publicKey =>
    simp only [unit_bind_ok_iff, assertMsg_ok_iff, beq_iff_eq, Option.some.injEq]
    constructor
    · rintro ⟨h1, h2⟩ _ rfl; exact ⟨h1, h2⟩
    · intro h; exact h publicKey rfl

theorem checkGuardianSetMembersAreWellFormed_ok_iff (crypto : CryptoPrimitives) (members : List GuardianSetMember) :
    checkGuardianSetMembersAreWellFormed crypto members = .ok () ↔ GuardianSetMembersAreWellFormed crypto members := by
  unfold checkGuardianSetMembersAreWellFormed GuardianSetMembersAreWellFormed
  rw [unit_bind_ok_iff, forEachOrFail_range_zip_ok_iff]
  simp only [checkMemberPublicKeyDerivesAddress_ok_iff]

theorem addresses_nodup_of_wellFormed {crypto : CryptoPrimitives} {members : List GuardianSetMember}
    (h : GuardianSetMembersAreWellFormed crypto members) : (members.map (·.address)).Nodup :=
  ((checkGuardianAddressesAreWellFormed_ok_iff _).1 h.1).2.2.2

theorem members_length_le_of_wellFormed {crypto : CryptoPrimitives} {members : List GuardianSetMember}
    (h : GuardianSetMembersAreWellFormed crypto members) :
    1 ≤ members.length ∧ (members.length : Int) ≤ maxGuardiansPerSet := by
  have := ((checkGuardianAddressesAreWellFormed_ok_iff _).1 h.1)
  simp only [List.length_map] at this
  exact ⟨this.1, this.2.1⟩

/-- Distinct positions of a well-formed set hold distinct addresses. -/
theorem address_injective_on_positions {crypto : CryptoPrimitives} {members : List GuardianSetMember}
    (h : GuardianSetMembersAreWellFormed crypto members) {firstPosition secondPosition : Nat}
    {firstMember secondMember : GuardianSetMember}
    (hFirst : members[firstPosition]? = some firstMember) (hSecond : members[secondPosition]? = some secondMember)
    (hSameAddress : firstMember.address = secondMember.address) : firstPosition = secondPosition := by
  have hNodup := addresses_nodup_of_wellFormed h
  have hFirstLength : firstPosition < (members.map (·.address)).length := by
    simp only [List.length_map]
    exact (List.getElem?_eq_some_iff.1 hFirst).1
  rw [← hNodup.getElem?_inj hFirstLength]
  simp [List.getElem?_map, hFirst, hSecond, hSameAddress]

end VaaGovernance
