import Refinement.TrieText
import ReplayRegistry.Trie

/-! Semantics of the generated `Wormhole.Core.Bytes` hex functions, and the nibble abstraction of hex `Text`. -/

namespace Refinement

open LF_daml_stdlib_3_7_3_dcdd7130 LF_daml_prim_0_0_0_c83d3218 LF_daml_prim_DA_Types_1_0_0_5aee9b21
  LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core
open ReplayRegistry (Nibble NibbleText)

theorem notEqualInt_defaultFuel :
    GHC.Classes.«$$c$u002f$u003d19» 1000000 = .ok (fun left => .ok fun right => .ok (!decide (left = right))) := by
  have hunfold : GHC.Classes.«$$c$u002f$u003d19» 1000000
      = .ok (fun left => .ok fun right => DamlLF.bindM (DamlLF.Builtin.equal (α := Int) left right) GHC.Classes.not) := rfl
  rw [hunfold]
  congr; funext left; congr; funext right
  by_cases hsame : left = right <;> simp [hsame, GHC.Classes.not]


theorem codePointBounds_eq :
    Bytes.«$$$$sc_checkIsLowercaseHex_3» = .ok (DA.Types.Tuple4.mk 48 57 97 102) := by
  rfl

theorem foldl_all_eq {α : Type} (predicate : α → Bool) (step : Bool → DamlLF.M (α → DamlLF.M Bool))
    (hfalse : ∀ element, DamlLF.bindM (step false) (fun withElement => withElement element) = .ok false)
    (htrue : ∀ element, DamlLF.bindM (step true) (fun withElement => withElement element) = .ok (predicate element)) :
    ∀ (elements : List α) (accumulated : Bool),
      DamlLF.Builtin.foldl step accumulated elements = .ok (accumulated && elements.all predicate)
  | [], accumulated => by simp [DamlLF.Builtin.foldl]
  | element :: rest, accumulated => by
      have hstep : DamlLF.bindM (step accumulated) (fun withElement => withElement element)
          = .ok (accumulated && predicate element) := by
        cases accumulated
        · simpa using hfalse element
        · simpa using htrue element
      have hrest := foldl_all_eq predicate step hfalse htrue rest (accumulated && predicate element)
      rw [DamlLF.Builtin.foldl]
      cases hcall : step accumulated with
      | error failure => rw [hcall] at hstep; cases hstep
      | ok withElement =>
          rw [hcall] at hstep
          simp only [DamlLF.bindM_ok] at hstep
          simp only [bind, Except.bind, hstep, hrest, Bool.and_assoc, List.all_cons]

/-- A code point of a lowercase hex digit: `0`-`9` or `a`-`f`. -/
def isLowercaseHexCodePoint (codePoint : Int) : Bool :=
  (48 ≤ codePoint && codePoint ≤ 57) || (97 ≤ codePoint && codePoint ≤ 102)

/-- A lowercase hex digit. -/
def isLowercaseHexChar (character : Char) : Bool := isLowercaseHexCodePoint character.toNat

theorem checkIsLowercaseHex_eq (text : String) :
    Bytes.checkIsLowercaseHex text = .ok (text.toList.all isLowercaseHexChar) := by
  simp only [Bytes.checkIsLowercaseHex, codePointBounds_eq, DA.Internal.Prelude.all, DA.Internal.Prelude.foldl,
    DA.Text.toCodePoints, DamlLF.Builtin.textToCodePoints, DamlLF.bindM_ok, DamlLF.pureM_eq, pure_eq_ok]
  rw [foldl_all_eq isLowercaseHexCodePoint _ (fun _ => rfl) (fun codePoint => by
    by_cases hlow : 48 ≤ codePoint <;> by_cases hhigh : codePoint ≤ 57 <;>
      by_cases hletterLow : 97 ≤ codePoint <;> by_cases hletterHigh : codePoint ≤ 102 <;>
      simp [isLowercaseHexCodePoint, hlow, hhigh, hletterLow, hletterHigh])]
  simp only [List.all_map, Function.comp_def]; rfl

/-- `text` is lowercase hex. -/
def isLowercaseHex (text : String) : Bool := text.toList.all isLowercaseHexChar

theorem parseLowercaseHexNibbles_closed (typeName : String) :
    Bytes.parseLowercaseHexNibbles typeName = .ok (fun text =>
      .ok (if isLowercaseHex text then .Right text else .Left (typeName ++ ": not lowercase hex"))) := by
  simp only [Bytes.parseLowercaseHexNibbles, DamlLF.pureM_eq]
  congr; funext text
  simp only [checkIsLowercaseHex_eq, DamlLF.bindM_ok, isLowercaseHex]
  by_cases hhex : text.toList.all isLowercaseHexChar = true
  · simp [hhex, GHC.Classes.not]
  · simp only [Bool.not_eq_true] at hhex
    simp [hhex, GHC.Classes.not, DamlLF.Builtin.appendText]

/-- `checkHexValueIsWellFormed @VaaDigest` (the helper of the first `assertMsg` in `consumeDigestIntoTrieNode`). -/
def vaaDigestWellFormedCall (digest : Bytes.VaaDigest) : DamlLF.M Bool :=
  DamlLF.bindM Replay.«$$$$sc_consumeDigestIntoTrieNode_1» fun check => check digest

theorem vaaDigestWellFormedCall_eq (text : String) (hbound : text.length ≤ DamlLF.int64MaxValue) :
    vaaDigestWellFormedCall (.VaaDigest text) = .ok (isLowercaseHex text && text.length == 64) := by
  have hlength := textLength_eq text hbound
  have hsizeInt : ((text.length : Int) = 64) ↔ text.length = 64 := by omega
  by_cases hhex : isLowercaseHex text = true <;>
    by_cases heven : (text.length : Int).tmod 2 = 0 <;> by_cases hsize : text.length = 64 <;>
    simp [vaaDigestWellFormedCall, Replay.«$$$$sc_consumeDigestIntoTrieNode_1», Bytes.checkHexValueIsWellFormed,
      GHC.Classes.«$$fEqEither», Bytes.«$$fEqVaaDigest», GHC.Classes.«$$fEqText», Bytes.«$$fHexEncodedValueVaaDigest»,
      Bytes.«$$chexTextOf3», Bytes.«$$cparseHexText9», GHC.Base.«$u002e», DA.Internal.Prelude.«$$cfmap1»,
      Bytes.«$$WVaaDigest», Bytes.parseExactByteWidthHex, Bytes.parseLowercaseHexBytes,
      parseLowercaseHexNibbles_closed, DA.Internal.Prelude.«$$c$u003e$u003e$u003d1», DamlLF.defaultFuel,
      notEqualInt_defaultFuel, GHC.Classes.«$$c$u003d$u003d1», Bytes.«$$c$u003d$u003d4», textLength_closed, hlength,
      GHC.Num.«$u0025», DamlLF.Builtin.modInt64, DamlLF.Builtin.mulInt64, DamlLF.Builtin.checkInt64,
      DamlLF.int64MinValue, DamlLF.int64MaxValue, hhex, heven, hsize, hsizeInt, GHC.Classes.«$$$$sc_$$c$u003d$u003d2_1»,
      Bytes.«$$$$sc_parseExactByteWidthHex_1», Bytes.«$$$$sc_parseExactByteWidthHex_2»,
      Bytes.«$$$$sc_parseLowercaseHexBytes_1», DamlLF.Builtin.appendText, DamlLF.Builtin.int64ToText]
  all_goals omega

/-- `parseHexTextOrAbort @DigestNibblePrefix` applied to `text`. -/
def prefixParseOrAbortCall (text : String) : DamlLF.M Bytes.DigestNibblePrefix :=
  DamlLF.bindM Replay.«$$$$sc_consumeDigestIntoTrieNode_12» fun parse => parse text

theorem prefixParseOrAbort_closed : Replay.«$$$$sc_consumeDigestIntoTrieNode_12» = .ok prefixParseOrAbortCall := rfl

/-- `parseHexTextOrAbort @DigestNibbleSuffix` applied to `text`. -/
def suffixParseOrAbortCall (text : String) : DamlLF.M Bytes.DigestNibbleSuffix :=
  DamlLF.bindM Replay.«$$$$sc_consumeDigestIntoTrieNode_4» fun parse => parse text

theorem suffixParseOrAbort_closed : Replay.«$$$$sc_consumeDigestIntoTrieNode_4» = .ok suffixParseOrAbortCall := rfl

/-- The failure of a Daml `error` call. -/
def IsGeneralErrorFailure {α : Type} (outcome : DamlLF.M α) : Prop :=
  ∃ message, outcome = .error (.thrown "daml-prim-DA-Exception-GeneralError:DA.Exception.GeneralError:GeneralError" message)

theorem prefixParseOrAbortCall_accepts (text : String) (hhex : isLowercaseHex text = true) (hhigh : text.length ≤ 63) :
    prefixParseOrAbortCall text = .ok (.DigestNibblePrefix text) := by
  have hlength := textLength_eq text (by simp [DamlLF.int64MaxValue]; omega)
  have hlow : (0 : Int) ≤ text.length := by omega
  have hhighInt : (text.length : Int) ≤ 63 := by omega
  simp [prefixParseOrAbortCall, Replay.«$$$$sc_consumeDigestIntoTrieNode_12», Bytes.parseHexTextOrAbort,
      Bytes.«$$fHexEncodedValueDigestNibblePrefix», Bytes.«$$cparseHexText12», GHC.Base.«$u002e»,
      DA.Internal.Prelude.«$$cfmap1», Bytes.«$$WDigestNibblePrefix», Bytes.parseNibbleCountInRange,
      parseLowercaseHexNibbles_closed, DA.Internal.Prelude.«$$c$u003e$u003e$u003d1», textLength_closed, hlength,
      DA.Internal.Prelude.either, DA.Internal.Prelude.identity, GHC.Err.error,
      Bytes.«$$$$sc_parseNibbleCountInRange_1», Bytes.«$$$$sc_parseNibbleCountInRange_2»,
      Bytes.«$$$$sc_parseNibbleCountInRange_3», DamlLF.Builtin.appendText, DamlLF.Builtin.int64ToText, hhex, hlow, hhighInt]

theorem prefixParseOrAbortCall_rejects (text : String) (hreject : ¬ (isLowercaseHex text = true ∧ text.length ≤ 63))
    (hbound : text.length ≤ DamlLF.int64MaxValue) : IsGeneralErrorFailure (prefixParseOrAbortCall text) := by
  have hlength := textLength_eq text hbound
  have hlow : (0 : Int) ≤ text.length := by omega
  have hhighInt : ((text.length : Int) ≤ 63) ↔ text.length ≤ 63 := by omega
  unfold IsGeneralErrorFailure
  by_cases hhex : isLowercaseHex text = true
  · have hhigh : ¬ text.length ≤ 63 := fun hhigh => hreject ⟨hhex, hhigh⟩
    simp [prefixParseOrAbortCall, Replay.«$$$$sc_consumeDigestIntoTrieNode_12», Bytes.parseHexTextOrAbort,
      Bytes.«$$fHexEncodedValueDigestNibblePrefix», Bytes.«$$cparseHexText12», GHC.Base.«$u002e»,
      DA.Internal.Prelude.«$$cfmap1», Bytes.«$$WDigestNibblePrefix», Bytes.parseNibbleCountInRange,
      parseLowercaseHexNibbles_closed, DA.Internal.Prelude.«$$c$u003e$u003e$u003d1», textLength_closed, hlength,
      DA.Internal.Prelude.either, DA.Internal.Prelude.identity, GHC.Err.error,
      Bytes.«$$$$sc_parseNibbleCountInRange_1», Bytes.«$$$$sc_parseNibbleCountInRange_2»,
      Bytes.«$$$$sc_parseNibbleCountInRange_3», DamlLF.Builtin.appendText, DamlLF.Builtin.int64ToText, hhex, hlow, hhighInt, hhigh]
  · simp [prefixParseOrAbortCall, Replay.«$$$$sc_consumeDigestIntoTrieNode_12», Bytes.parseHexTextOrAbort,
      Bytes.«$$fHexEncodedValueDigestNibblePrefix», Bytes.«$$cparseHexText12», GHC.Base.«$u002e»,
      DA.Internal.Prelude.«$$cfmap1», Bytes.«$$WDigestNibblePrefix», Bytes.parseNibbleCountInRange,
      parseLowercaseHexNibbles_closed, DA.Internal.Prelude.«$$c$u003e$u003e$u003d1», textLength_closed,
      DA.Internal.Prelude.either, DA.Internal.Prelude.identity, GHC.Err.error,
      Bytes.«$$$$sc_parseNibbleCountInRange_1», Bytes.«$$$$sc_parseNibbleCountInRange_2»,
      Bytes.«$$$$sc_parseNibbleCountInRange_3», DamlLF.Builtin.appendText, DamlLF.Builtin.int64ToText, hhex]

theorem suffixParseOrAbortCall_accepts (text : String) (hhex : isLowercaseHex text = true) (hlow : 1 ≤ text.length)
    (hhigh : text.length ≤ 64) : suffixParseOrAbortCall text = .ok (.DigestNibbleSuffix text) := by
  have hlength := textLength_eq text (by simp [DamlLF.int64MaxValue]; omega)
  have hlowInt : (1 : Int) ≤ text.length := by omega
  have hhighInt : (text.length : Int) ≤ 64 := by omega
  simp [suffixParseOrAbortCall, Replay.«$$$$sc_consumeDigestIntoTrieNode_4», Bytes.parseHexTextOrAbort,
      Bytes.«$$fHexEncodedValueDigestNibbleSuffix», Bytes.«$$cparseHexText11», GHC.Base.«$u002e»,
      DA.Internal.Prelude.«$$cfmap1», Bytes.«$$WDigestNibbleSuffix», Bytes.parseNibbleCountInRange,
      parseLowercaseHexNibbles_closed, DA.Internal.Prelude.«$$c$u003e$u003e$u003d1», textLength_closed, hlength,
      DA.Internal.Prelude.either, DA.Internal.Prelude.identity, GHC.Err.error,
      Bytes.«$$$$sc_parseNibbleCountInRange_1», Bytes.«$$$$sc_parseNibbleCountInRange_2»,
      Bytes.«$$$$sc_parseNibbleCountInRange_3», DamlLF.Builtin.appendText, DamlLF.Builtin.int64ToText, hhex, hlowInt, hhighInt]

theorem suffixParseOrAbortCall_rejects (text : String)
    (hreject : ¬ (isLowercaseHex text = true ∧ 1 ≤ text.length ∧ text.length ≤ 64))
    (hbound : text.length ≤ DamlLF.int64MaxValue) : IsGeneralErrorFailure (suffixParseOrAbortCall text) := by
  have hlength := textLength_eq text hbound
  have hlowInt : ((1 : Int) ≤ text.length) ↔ 1 ≤ text.length := by omega
  have hhighInt : ((text.length : Int) ≤ 64) ↔ text.length ≤ 64 := by omega
  unfold IsGeneralErrorFailure
  by_cases hhex : isLowercaseHex text = true
  · by_cases hlow : 1 ≤ text.length
    · have hhigh : ¬ text.length ≤ 64 := fun hhigh => hreject ⟨hhex, hlow, hhigh⟩
      simp [suffixParseOrAbortCall, Replay.«$$$$sc_consumeDigestIntoTrieNode_4», Bytes.parseHexTextOrAbort,
      Bytes.«$$fHexEncodedValueDigestNibbleSuffix», Bytes.«$$cparseHexText11», GHC.Base.«$u002e»,
      DA.Internal.Prelude.«$$cfmap1», Bytes.«$$WDigestNibbleSuffix», Bytes.parseNibbleCountInRange,
      parseLowercaseHexNibbles_closed, DA.Internal.Prelude.«$$c$u003e$u003e$u003d1», textLength_closed, hlength,
      DA.Internal.Prelude.either, DA.Internal.Prelude.identity, GHC.Err.error,
      Bytes.«$$$$sc_parseNibbleCountInRange_1», Bytes.«$$$$sc_parseNibbleCountInRange_2»,
      Bytes.«$$$$sc_parseNibbleCountInRange_3», DamlLF.Builtin.appendText, DamlLF.Builtin.int64ToText, hhex, hlowInt, hhighInt, hlow, hhigh]
    · simp [suffixParseOrAbortCall, Replay.«$$$$sc_consumeDigestIntoTrieNode_4», Bytes.parseHexTextOrAbort,
      Bytes.«$$fHexEncodedValueDigestNibbleSuffix», Bytes.«$$cparseHexText11», GHC.Base.«$u002e»,
      DA.Internal.Prelude.«$$cfmap1», Bytes.«$$WDigestNibbleSuffix», Bytes.parseNibbleCountInRange,
      parseLowercaseHexNibbles_closed, DA.Internal.Prelude.«$$c$u003e$u003e$u003d1», textLength_closed, hlength,
      DA.Internal.Prelude.either, DA.Internal.Prelude.identity, GHC.Err.error,
      Bytes.«$$$$sc_parseNibbleCountInRange_1», Bytes.«$$$$sc_parseNibbleCountInRange_2»,
      Bytes.«$$$$sc_parseNibbleCountInRange_3», DamlLF.Builtin.appendText, DamlLF.Builtin.int64ToText, hhex, hlowInt, hlow]
  · simp [suffixParseOrAbortCall, Replay.«$$$$sc_consumeDigestIntoTrieNode_4», Bytes.parseHexTextOrAbort,
      Bytes.«$$fHexEncodedValueDigestNibbleSuffix», Bytes.«$$cparseHexText11», GHC.Base.«$u002e»,
      DA.Internal.Prelude.«$$cfmap1», Bytes.«$$WDigestNibbleSuffix», Bytes.parseNibbleCountInRange,
      parseLowercaseHexNibbles_closed, DA.Internal.Prelude.«$$c$u003e$u003e$u003d1», textLength_closed,
      DA.Internal.Prelude.either, DA.Internal.Prelude.identity, GHC.Err.error,
      Bytes.«$$$$sc_parseNibbleCountInRange_1», Bytes.«$$$$sc_parseNibbleCountInRange_2»,
      Bytes.«$$$$sc_parseNibbleCountInRange_3», DamlLF.Builtin.appendText, DamlLF.Builtin.int64ToText, hhex]

/-! ### Nibble abstraction: `hexOf` maps a nibble list to its lowercase hex `Text` -/

/-- The lowercase hex digit of `nibble`. -/
def nibbleChar (nibble : Nibble) : Char :=
  if nibble.val < 10 then Char.ofNat (48 + nibble.val) else Char.ofNat (87 + nibble.val)

/-- The one-character `Text` of `nibble`. -/
def nibbleText (nibble : Nibble) : String := String.singleton (nibbleChar nibble)

/-- The lowercase hex `Text` of a nibble list. -/
def hexOf (nibbles : NibbleText) : String := String.ofList (nibbles.map nibbleChar)

theorem nibbleChar_injective : ∀ first second : Nibble, nibbleChar first = nibbleChar second → first = second := by
  decide

theorem nibbleText_injective (first second : Nibble) (hsame : nibbleText first = nibbleText second) : first = second := by
  apply nibbleChar_injective
  have := congrArg String.toList hsame
  simpa [nibbleText, String.toList_singleton] using this

theorem isLowercaseHexChar_nibbleChar : ∀ nibble : Nibble, isLowercaseHexChar (nibbleChar nibble) = true := by decide

theorem exists_nibbleChar_of_isLowercaseHexChar (character : Char) (hhex : isLowercaseHexChar character = true) :
    ∃ nibble : Nibble, nibbleChar nibble = character := by
  simp only [isLowercaseHexChar, isLowercaseHexCodePoint, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at hhex
  rcases hhex with ⟨hlow, hhigh⟩ | ⟨hlow, hhigh⟩
  · refine ⟨⟨character.toNat - 48, by omega⟩, ?_⟩
    have hdigit : character.toNat - 48 < 10 := by omega
    simp only [nibbleChar, hdigit, ite_true]
    have hsum : 48 + (character.toNat - 48) = character.toNat := by omega
    rw [hsum, Char.ofNat_toNat]
  · refine ⟨⟨character.toNat - 87, by omega⟩, ?_⟩
    have hletter : ¬ character.toNat - 87 < 10 := by omega
    simp only [nibbleChar, hletter, ite_false]
    have hsum : 87 + (character.toNat - 87) = character.toNat := by omega
    rw [hsum, Char.ofNat_toNat]

theorem map_prefix_map_iff {α β : Type} (function : α → β) (hinjective : ∀ first second, function first = function second → first = second) :
    ∀ (candidatePrefix elements : List α), candidatePrefix.map function <+: elements.map function ↔ candidatePrefix <+: elements
  | [], elements => by simp
  | first :: rest, [] => by simp
  | first :: rest, element :: elementsRest => by
      simp only [List.map_cons, List.cons_prefix_cons, map_prefix_map_iff function hinjective rest elementsRest]
      constructor
      · rintro ⟨hsame, hrest⟩; exact ⟨hinjective _ _ hsame, hrest⟩
      · rintro ⟨hsame, hrest⟩; exact ⟨congrArg function hsame, hrest⟩

theorem toList_hexOf (nibbles : NibbleText) : (hexOf nibbles).toList = nibbles.map nibbleChar := by
  simp [hexOf]

theorem length_hexOf (nibbles : NibbleText) : (hexOf nibbles).length = nibbles.length := by
  rw [← String.length_toList, toList_hexOf, List.length_map]

theorem hexOf_append (first second : NibbleText) : hexOf (first ++ second) = hexOf first ++ hexOf second := by
  apply String.ext; simp [toList_hexOf]

theorem hexOf_injective (first second : NibbleText) (hsame : hexOf first = hexOf second) : first = second := by
  have hlists := congrArg String.toList hsame
  rw [toList_hexOf, toList_hexOf] at hlists
  have hprefix : first.map nibbleChar <+: second.map nibbleChar := hlists ▸ List.prefix_refl _
  have hprefixBack : second.map nibbleChar <+: first.map nibbleChar := hlists ▸ List.prefix_refl _
  have hforward := (map_prefix_map_iff nibbleChar nibbleChar_injective _ _).mp hprefix
  have hbackward := (map_prefix_map_iff nibbleChar nibbleChar_injective _ _).mp hprefixBack
  exact hforward.eq_of_length (Nat.le_antisymm hforward.length_le hbackward.length_le)

theorem isLowercaseHex_hexOf (nibbles : NibbleText) : isLowercaseHex (hexOf nibbles) = true := by
  simp [isLowercaseHex, toList_hexOf, isLowercaseHexChar_nibbleChar]

theorem exists_hexOf_of_isLowercaseHex (text : String) (hhex : isLowercaseHex text = true) :
    ∃ nibbles, hexOf nibbles = text := by
  have hchars : ∀ character ∈ text.toList, ∃ nibble : Nibble, nibbleChar nibble = character := by
    intro character hmember
    exact exists_nibbleChar_of_isLowercaseHexChar character (List.all_eq_true.mp hhex character hmember)
  suffices hlist : ∀ characters : List Char, (∀ character ∈ characters, ∃ nibble : Nibble, nibbleChar nibble = character) →
      ∃ nibbles : NibbleText, nibbles.map nibbleChar = characters by
    obtain ⟨nibbles, hmap⟩ := hlist text.toList hchars
    exact ⟨nibbles, String.ext (by rw [toList_hexOf, hmap])⟩
  intro characters
  induction characters with
  | nil => intro _; exact ⟨[], rfl⟩
  | cons character rest ih =>
      intro hall
      obtain ⟨nibble, hnibble⟩ := hall character (by simp)
      obtain ⟨nibbles, hnibbles⟩ := ih (fun other hmember => hall other (by simp [hmember]))
      exact ⟨nibble :: nibbles, by simp [hnibble, hnibbles]⟩

theorem explodedText_hexOf (nibbles : NibbleText) : explodedText (hexOf nibbles) = nibbles.map nibbleText := by
  simp [explodedText, toList_hexOf, nibbleText, Function.comp_def]

theorem ofList_drop_hexOf (nibbles : NibbleText) (count : Nat) :
    String.ofList ((hexOf nibbles).toList.drop count) = hexOf (nibbles.drop count) := by
  apply String.ext; simp [toList_hexOf, List.map_drop]

theorem ofList_take_hexOf (nibbles : NibbleText) (count : Nat) :
    String.ofList ((hexOf nibbles).toList.take count) = hexOf (nibbles.take count) := by
  apply String.ext; simp [toList_hexOf, List.map_take]

theorem explodedText_hexOf_prefix_iff (candidatePrefix elements : NibbleText) :
    explodedText (hexOf candidatePrefix) <+: explodedText (hexOf elements) ↔ candidatePrefix <+: elements := by
  rw [explodedText_hexOf, explodedText_hexOf]
  exact map_prefix_map_iff nibbleText nibbleText_injective candidatePrefix elements

theorem hexDigitTexts_eq : DA.Text.explode "0123456789abcdef" = .ok (ReplayRegistry.hexDigitNibbles.map nibbleText) := by
  rfl

end Refinement
