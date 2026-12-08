import Generated.Core.Part003
import DamlLF.Lemmas
import VaaGovernance.Vaa

/-! Generated `checkIsStrictlyAscending` against the hand model: the fuel bound and the result. -/

namespace Refinement

open LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core

theorem checkIsStrictlyAscending_refines :
    ∀ (indices : List Int) (fuel : Nat), indices.length < fuel →
      DamlLF.bindM (VAA.checkIsStrictlyAscending fuel) (fun check => check indices)
        = .ok (VaaGovernance.checkIsStrictlyAscending indices)
  | [], fuel + 1, _ => by
      simp [VAA.checkIsStrictlyAscending, VAA.«$$$$sc_checkIsStrictlyAscending_1», VaaGovernance.checkIsStrictlyAscending]
  | [_], fuel + 1, _ => by
      simp [VAA.checkIsStrictlyAscending, VAA.«$$$$sc_checkIsStrictlyAscending_1», VaaGovernance.checkIsStrictlyAscending]
  | first :: second :: rest, fuel + 1, hfuel => by
      have hrest := checkIsStrictlyAscending_refines (second :: rest) fuel (by simp at hfuel ⊢; omega)
      rw [VAA.checkIsStrictlyAscending]
      by_cases hless : first < second
      · simp only [DamlLF.bindM_ok, DamlLF.pureM_eq, DamlLF.Builtin.less_int, hless, decide_true] at hrest ⊢
        simpa [VaaGovernance.checkIsStrictlyAscending, hless] using hrest
      · simp [hless, VaaGovernance.checkIsStrictlyAscending]

end Refinement
