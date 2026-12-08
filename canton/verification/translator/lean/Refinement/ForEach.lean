import Refinement.Stdlib

/-! `forA_` over a list in `Either Text`, as generated for `verifyVAA`. -/

namespace Refinement

open LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core

open LF_daml_stdlib_3_7_3_dcdd7130 LF_daml_prim_0_0_0_c83d3218 in
theorem mapConstEither_eq (fuel : Nat) (e : Type) [DamlLF.DamlType e] :
    DamlLF.bindM (DA.Internal.Prelude.«$$c$u003c$$3» (fuel + 2)) (fun withError => withError e)
      = .ok (fun a _ => .ok (fun b _ => .ok (fun (replacement : a) => .ok (fun (functorValue : Either e b) =>
          .ok (match functorValue with
            | .Left message => .Left message
            | .Right _ => .Right replacement))))) := by
  simp [DA.Internal.Prelude.«$$c$u003c$$3», DA.Internal.Prelude.«$$fFunctorEither», GHC.Base.«$$dm$u003c$$»,
    DA.Internal.Prelude.«$$cfmap1», GHC.Base.«$u002e», GHC.Base.const]
  funext a _; congr 1; funext b _; congr 1; funext replacement; congr 1; funext functorValue
  cases functorValue <;> rfl

/-- Daml `*>` in `Either e`. -/
def thenEither {e a b : Type} (first : Either e a) (second : Either e b) : Either e b :=
  match first with
  | .Left message => .Left message
  | .Right _ => second

open LF_daml_stdlib_3_7_3_dcdd7130 in
theorem thenEither_eq (fuel : Nat) (e : Type) [DamlLF.DamlType e] :
    DamlLF.bindM (DA.Internal.Prelude.«$$c$u002a$u003e2» (fuel + 2)) (fun withError => withError e)
      = .ok (fun a _ => .ok (fun b _ => .ok (fun (first : Either e a) => .ok (fun (second : Either e b) =>
          .ok (thenEither first second))))) := by
  simp [DA.Internal.Prelude.«$$c$u002a$u003e2», DA.Internal.Prelude.«$$fApplicativeEither»,
    DA.Internal.Prelude.«$$dm$u002a$u003e», DA.Internal.Prelude.«$$fFunctorEither», mapConstEither_eq,
    DA.Internal.Prelude.«$$c$u003c$u002a$u003e1», DA.Internal.Prelude.«$$cfmap1», DA.Internal.Prelude.identity,
    DamlLF.defaultFuel]
  funext a _; congr 1; funext b _; congr 1; funext first; congr 1; funext second
  cases first <;> cases second <;> simp [thenEither]

/-- `forA_ elements check` in `Either Text`: every check runs, left to right; the first `Left` is the result. -/
def forEachEither {α : Type} (check : α → DamlLF.M (Either String Unit)) : List α → DamlLF.M (Either String Unit)
  | [] => .ok (.Right ())
  | element :: rest => do
      let checked ← check element
      let restChecked ← forEachEither check rest
      match checked with
      | .Left message => pure (.Left message)
      | .Right () => pure restChecked

theorem foldr_forEachEither {α : Type} (check : α → DamlLF.M (Either String Unit)) :
    ∀ elements : List α,
      DamlLF.Builtin.foldr
        (fun element => DamlLF.bindM (check element) fun checked =>
          Except.ok fun (second : Either String Unit) => Except.ok (thenEither checked second))
        (.Right ()) elements = forEachEither check elements
  | [] => rfl
  | element :: rest => by
      rw [DamlLF.Builtin.foldr, forEachEither, ← foldr_forEachEither check rest]
      cases check element with
      | error failure => rfl
      | ok checked =>
          generalize DamlLF.Builtin.foldr _ _ rest = restResult
          cases restResult <;> cases checked <;> rfl

theorem forA_signatures_eq (check : VAA.Signature → DamlLF.M (Either String Unit)) (signatures : List VAA.Signature) :
    DamlLF.bindM VAA.«$$$$sc_verifyVAA_7» (fun run => DamlLF.bindM (run signatures) (fun withCheck => withCheck check))
      = forEachEither check signatures := by
  simp [VAA.«$$$$sc_verifyVAA_7», DamlLF.defaultFuel, LF_daml_stdlib_3_7_3_dcdd7130.DA.Foldable.forA_,
    LF_daml_stdlib_3_7_3_dcdd7130.DA.Foldable.mapA_, LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.flip,
    LF_daml_stdlib_3_7_3_dcdd7130.DA.Foldable.«$$fFoldable$u005b$u005d»,
    LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.«$$fApplicativeEither»,
    LF_daml_prim_0_0_0_c83d3218.GHC.Base.foldr, LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e»,
    thenEither_eq, LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.«$$WRight»]
  exact foldr_forEachEither check signatures

end Refinement
