import VaaGovernance.GuardianSet

/-! P2: arithmetic of `quorum`. -/

namespace VaaGovernance

theorem quorum_eq_floor (guardianCount : Int) (hNonNegative : 0 ≤ guardianCount) :
    quorum guardianCount = guardianCount * 2 / 3 + 1 := by
  unfold quorum
  rw [Int.tdiv_eq_ediv_of_nonneg (by omega)]

/-- P2: a quorum is at most the set size. -/
theorem quorum_le_guardianCount (guardianCount : Int) (hPositive : 1 ≤ guardianCount) :
    quorum guardianCount ≤ guardianCount := by
  rw [quorum_eq_floor _ (by omega)]; omega

/-- P2: a quorum is more than two thirds of the set. -/
theorem quorum_exceeds_two_thirds (guardianCount : Int) (hNonNegative : 0 ≤ guardianCount) :
    3 * quorum guardianCount > 2 * guardianCount := by
  rw [quorum_eq_floor _ hNonNegative]; omega

/-- P2: the guaranteed overlap of two quorums, `2 * quorum n - n`, is more than a third of the set. -/
theorem quorum_overlap_exceeds_one_third (guardianCount : Int) (hNonNegative : 0 ≤ guardianCount) :
    3 * (2 * quorum guardianCount - guardianCount) > guardianCount := by
  rw [quorum_eq_floor _ hNonNegative]; omega

/-- Daml `Int` overflow bound: `guardianCount * 2` fits a signed 64-bit integer for every set the ensure admits. -/
theorem quorum_computation_fits_int64 (guardianCount : Int) (hBound : guardianCount ≤ maxGuardiansPerSet) :
    guardianCount * 2 < 2 ^ 63 := by
  unfold maxGuardiansPerSet at hBound; omega

theorem length_filter_mem_add_length_filter_not_mem {α : Type} [DecidableEq α] (first second : List α) :
    (first.filter (· ∈ second)).length + (first.filter (· ∉ second)).length = first.length := by
  induction first with
  | nil => simp
  | cons head rest ih =>
    by_cases hMem : head ∈ second
    · have hNotNot : ¬ (head ∉ second) := fun h => h hMem
      rw [List.filter_cons_of_pos (by simpa using hMem), List.filter_cons_of_neg (by simpa using hNotNot)]
      simp only [List.length_cons]; omega
    · rw [List.filter_cons_of_neg (by simpa using hMem), List.filter_cons_of_pos (by simpa using hMem)]
      simp only [List.length_cons]; omega

/-- P2: two quorums of positions in an `n`-member set share more than `n / 3` positions. -/
theorem two_quorums_share_more_than_one_third (guardianCount : Nat)
    (firstQuorum secondQuorum : List Nat)
    (hFirstDistinct : firstQuorum.Nodup) (hSecondDistinct : secondQuorum.Nodup)
    (hFirstInRange : ∀ position ∈ firstQuorum, position < guardianCount)
    (hSecondInRange : ∀ position ∈ secondQuorum, position < guardianCount)
    (hFirstSize : (firstQuorum.length : Int) ≥ quorum guardianCount)
    (hSecondSize : (secondQuorum.length : Int) ≥ quorum guardianCount) :
    3 * (firstQuorum.filter (· ∈ secondQuorum)).length > guardianCount := by
  have hSplit := length_filter_mem_add_length_filter_not_mem firstQuorum secondQuorum
  have hUnionDistinct : ((firstQuorum.filter (· ∉ secondQuorum)) ++ secondQuorum).Nodup := by
    rw [List.nodup_append]
    refine ⟨hFirstDistinct.filter _, hSecondDistinct, ?_⟩
    intro position hInFirst otherPosition hInSecond hEq
    subst hEq
    simp at hInFirst
    exact hInFirst.2 hInSecond
  have hUnionInRange : ((firstQuorum.filter (· ∉ secondQuorum)) ++ secondQuorum) ⊆ List.range guardianCount := by
    intro position hMem
    rw [List.mem_range]
    rcases List.mem_append.1 hMem with h | h
    · exact hFirstInRange position (List.mem_filter.1 h).1
    · exact hSecondInRange position h
  have hUnionLength := hUnionDistinct.length_le_of_subset hUnionInRange
  simp only [List.length_append, List.length_range] at hUnionLength
  have hOverlap := quorum_overlap_exceeds_one_third (guardianCount : Int) (by omega)
  omega

end VaaGovernance

#print axioms VaaGovernance.quorum_le_guardianCount
#print axioms VaaGovernance.quorum_exceeds_two_thirds
#print axioms VaaGovernance.quorum_overlap_exceeds_one_third
#print axioms VaaGovernance.two_quorums_share_more_than_one_third
#print axioms VaaGovernance.quorum_computation_fits_int64
