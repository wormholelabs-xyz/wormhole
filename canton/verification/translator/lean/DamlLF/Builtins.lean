import DamlLF.Values
import DamlLF.CryptoRuntime

/-!
Semantics of the Daml-LF builtin functions that the core and NTT packages reach.
Each builtin is uncurried here. Generated code uses `curry2` and friends when a builtin is not saturated.
Reference: the Daml-LF 2 specification and the Speedy engine of Canton 3.7.
-/

namespace DamlLF.Builtin

universe u

def checkInt64 (operation : String) (result : Int) : M Int :=
  if int64MinValue ≤ result ∧ result ≤ int64MaxValue then pure result
  else throw (.arithmetic s!"Int64 overflow in {operation}")

def error {α : Type u} (message : String) : M α := failM (.userError message)

/-! ### Generic comparison -/

def equal {α : Type} [DamlType α] (left right : α) : M Bool := do
  pure ((← DamlType.compareValues left right) == .eq)

def less {α : Type} [DamlType α] (left right : α) : M Bool := do
  pure ((← DamlType.compareValues left right) == .lt)

def lessEq {α : Type} [DamlType α] (left right : α) : M Bool := do
  pure ((← DamlType.compareValues left right) != .gt)

def greater {α : Type} [DamlType α] (left right : α) : M Bool := do
  pure ((← DamlType.compareValues left right) == .gt)

def greaterEq {α : Type} [DamlType α] (left right : α) : M Bool := do
  pure ((← DamlType.compareValues left right) != .lt)

def equalList {α : Type} (elementsEqual : α → M (α → M Bool)) : List α → List α → M Bool
  | [], [] => pure true
  | left :: leftRest, right :: rightRest => do
      if ← (← elementsEqual left) right then equalList elementsEqual leftRest rightRest else pure false
  | _, _ => pure false

/-! ### Int64 -/

def addInt64 (left right : Int) : M Int := checkInt64 "ADD_INT64" (left + right)
def subInt64 (left right : Int) : M Int := checkInt64 "SUB_INT64" (left - right)
def mulInt64 (left right : Int) : M Int := checkInt64 "MUL_INT64" (left * right)

/-- Truncates toward zero. -/
def divInt64 (dividend divisor : Int) : M Int :=
  if divisor = 0 then throw (.arithmetic "DIV_INT64 by zero")
  else checkInt64 "DIV_INT64" (dividend.tdiv divisor)

/-- The remainder has the sign of the dividend. -/
def modInt64 (dividend divisor : Int) : M Int :=
  if divisor = 0 then throw (.arithmetic "MOD_INT64 by zero")
  else pure (dividend.tmod divisor)

def int64ToText (value : Int) : M String := pure (toString value)

/-! ### Numeric -/

def checkNumeric (operation : String) (scale : Nat) (mantissa : Int) : M (Numeric scale) :=
  if -numericMantissaBound < mantissa ∧ mantissa < numericMantissaBound then pure ⟨mantissa⟩
  else throw (.arithmetic s!"Numeric overflow in {operation}")

/-- `numerator / denominator` rounded half to even. `denominator > 0`. -/
def divideRoundHalfEven (numerator : Int) (denominator : Nat) : Int :=
  let quotient := numerator / (denominator : Int)
  let remainder := numerator - quotient * (denominator : Int)
  if 2 * remainder < (denominator : Int) then quotient
  else if 2 * remainder > (denominator : Int) then quotient + 1
  else if quotient % 2 == 0 then quotient else quotient + 1

def addNumeric {scale : Nat} (left right : Numeric scale) : M (Numeric scale) :=
  checkNumeric "ADD_NUMERIC" scale (left.mantissa + right.mantissa)

def subNumeric {scale : Nat} (left right : Numeric scale) : M (Numeric scale) :=
  checkNumeric "SUB_NUMERIC" scale (left.mantissa - right.mantissa)

/-- `MUL_NUMERIC @s1 @s2 @s3 witness x y`, rounded half to even at scale `s3`. -/
def mulNumeric {leftScale rightScale resultScale : Nat} (_witness : Numeric resultScale)
    (left : Numeric leftScale) (right : Numeric rightScale) : M (Numeric resultScale) :=
  let exactProduct := left.mantissa * right.mantissa
  let exactScale := leftScale + rightScale
  let rescaled :=
    if resultScale ≥ exactScale then exactProduct * 10 ^ (resultScale - exactScale)
    else divideRoundHalfEven exactProduct (10 ^ (exactScale - resultScale))
  checkNumeric "MUL_NUMERIC" resultScale rescaled

/-- `DIV_NUMERIC @s1 @s2 @s3 witness x y`, rounded half to even at scale `s3`. -/
def divNumeric {leftScale rightScale resultScale : Nat} (_witness : Numeric resultScale)
    (dividend : Numeric leftScale) (divisor : Numeric rightScale) : M (Numeric resultScale) :=
  if divisor.mantissa = 0 then throw (.arithmetic "DIV_NUMERIC by zero")
  else
    -- result = (d / 10^s1) / (v / 10^s2) * 10^s3 = d * 10^(s2 + s3) / (v * 10^s1)
    let numerator := dividend.mantissa * 10 ^ (rightScale + resultScale)
    let denominator := divisor.mantissa * 10 ^ leftScale
    let sign : Int := if denominator < 0 then -1 else 1
    checkNumeric "DIV_NUMERIC" resultScale (divideRoundHalfEven (sign * numerator) (sign * denominator).toNat)

/-- `CAST_NUMERIC @s1 @s2 witness x`. Fails when the value is not exact at scale `s2`. -/
def castNumeric {sourceScale targetScale : Nat} (_witness : Numeric targetScale) (value : Numeric sourceScale) :
    M (Numeric targetScale) :=
  if targetScale ≥ sourceScale then
    checkNumeric "CAST_NUMERIC" targetScale (value.mantissa * 10 ^ (targetScale - sourceScale))
  else
    let divisor : Int := 10 ^ (sourceScale - targetScale)
    if value.mantissa % divisor = 0 then checkNumeric "CAST_NUMERIC" targetScale (value.mantissa / divisor)
    else throw (.arithmetic "CAST_NUMERIC loses precision")

/-- `INT64_TO_NUMERIC @s witness i`. -/
def int64ToNumeric {scale : Nat} (_witness : Numeric scale) (value : Int) : M (Numeric scale) :=
  checkNumeric "INT64_TO_NUMERIC" scale (value * 10 ^ scale)

/-- Truncates toward zero. -/
def numericToInt64 {scale : Nat} (value : Numeric scale) : M Int :=
  checkInt64 "NUMERIC_TO_INT64" (value.mantissa.tdiv (10 ^ scale))

def digitsPaddedLeft (digits : String) (width : Nat) : String :=
  String.ofList (List.replicate (width - digits.length) '0') ++ digits

/-- Plain decimal text with every scale digit, then trailing zeros dropped down to one fractional digit. -/
def numericToText {scale : Nat} (value : Numeric scale) : M String :=
  let sign := if value.mantissa < 0 then "-" else ""
  let magnitude := value.mantissa.natAbs
  if scale = 0 then pure s!"{sign}{magnitude}.0"
  else
    let integerPart := magnitude / 10 ^ scale
    let fractionDigits := digitsPaddedLeft (toString (magnitude % 10 ^ scale)) scale
    let trimmed := (fractionDigits.toList.reverse.dropWhile (· == '0')).reverse
    let fraction := if trimmed.isEmpty then "0" else String.ofList trimmed
    pure s!"{sign}{integerPart}.{fraction}"

/-- A Daml-LF numeric literal: decimal digits with one `.`; the scale is the digit count after it. -/
def parseNumericLiteral (scale : Nat) (literal : String) : M (Numeric scale) :=
  let characters := literal.toList
  let negative := characters.head? == some '-'
  let unsigned := if negative then characters.drop 1 else characters
  let integerDigits := unsigned.takeWhile (· != '.')
  let afterDigits := unsigned.dropWhile (· != '.')
  let fractionDigits := afterDigits.drop 1
  let allDigits := integerDigits ++ fractionDigits
  if afterDigits.head? != some '.' then throw (DamlError.invalidOperation s!"numeric literal {literal}")
  else if fractionDigits.length ≠ scale then throw (DamlError.invalidOperation s!"numeric literal {literal}: scale")
  else if allDigits.isEmpty || !allDigits.all Char.isDigit then throw (DamlError.invalidOperation s!"numeric literal {literal}")
  else
    let magnitude : Nat := allDigits.foldl (fun accumulated digit => accumulated * 10 + (digit.toNat - 48)) 0
    checkNumeric "numeric literal" scale (if negative then -(magnitude : Int) else magnitude)

/-! ### Text -/

def appendText (left right : String) : M String := pure (left ++ right)

def explodeText (text : String) : M (List String) := pure (text.toList.map (fun character => String.singleton character))

def implodeText (parts : List String) : M String := pure (String.join parts)

def textToCodePoints (text : String) : M (List Int) := pure (text.toList.map (fun character => (character.toNat : Int)))

def codePointToChar (codePoint : Int) : M Char :=
  if 0 ≤ codePoint ∧ codePoint.toNat.isValidChar then pure (Char.ofNat codePoint.toNat)
  else throw (.invalidOperation s!"invalid code point {codePoint}")

def codePointsToText (codePoints : List Int) : M String := do
  pure (String.ofList (← mapM' codePointToChar codePoints))

def hexDigit (nibble : Nat) : Char :=
  if nibble < 10 then Char.ofNat (48 + nibble) else Char.ofNat (87 + nibble)

def byteToHex (byte : UInt8) : String :=
  String.ofList [hexDigit (byte.toNat / 16), hexDigit (byte.toNat % 16)]

/-- Lowercase hex of the UTF-8 encoding. -/
def textToHex (text : String) : M String :=
  pure (String.join (text.toUTF8.toList.map byteToHex))

def partyToText (party : Party) : M String := pure party.text

def isPartyCharacter (character : Char) : Bool :=
  character.isAlphanum || character == ':' || character == '-' || character == '_' || character == ' '

/-- Party ids: 1 to 255 characters from `[a-zA-Z0-9:-_ ]`. -/
def textToParty (text : String) : M (Option Party) :=
  pure (if 0 < text.length ∧ text.length ≤ 255 ∧ text.all isPartyCharacter then some ⟨text⟩ else none)

/-- On a ledger, contract ids have no text form. -/
def contractIdToText {α : Type} (_contractId : ContractId α) : M (Option String) := pure none

def coerceContractId {α β : Type} (contractId : ContractId α) : M (ContractId β) := pure ⟨contractId.raw⟩

/-! ### Time -/

def minTimestampMicroseconds : Int := -62135596800000000
def maxTimestampMicroseconds : Int := 253402300799999999
def minDateDays : Int := -719162
def maxDateDays : Int := 2932896

def timestampToUnixMicroseconds (timestamp : Timestamp) : M Int := pure timestamp.microseconds

def unixMicrosecondsToTimestamp (microseconds : Int) : M Timestamp :=
  if minTimestampMicroseconds ≤ microseconds ∧ microseconds ≤ maxTimestampMicroseconds then pure ⟨microseconds⟩
  else throw (.invalidOperation s!"timestamp out of range: {microseconds}")

def dateToUnixDays (date : Date) : M Int := pure date.days

def unixDaysToDate (days : Int) : M Date :=
  if minDateDays ≤ days ∧ days ≤ maxDateDays then pure ⟨days⟩
  else throw (.invalidOperation s!"date out of range: {days}")

/-- Proleptic Gregorian (year, month, day) of a day count since 1970-01-01 (H. Hinnant, civil_from_days). -/
def civilFromDays (days : Int) : Int × Nat × Nat :=
  let shifted := days + 719468
  let era := (if shifted ≥ 0 then shifted else shifted - 146096) / 146097
  let dayOfEra := shifted - era * 146097
  let yearOfEra := (dayOfEra - dayOfEra / 1460 + dayOfEra / 36524 - dayOfEra / 146096) / 365
  let dayOfYear := dayOfEra - (365 * yearOfEra + yearOfEra / 4 - yearOfEra / 100)
  let monthIndex := (5 * dayOfYear + 2) / 153
  let day := dayOfYear - (153 * monthIndex + 2) / 5 + 1
  let month := if monthIndex < 10 then monthIndex + 3 else monthIndex - 9
  let year := yearOfEra + era * 400 + (if month ≤ 2 then 1 else 0)
  (year, month.toNat, day.toNat)

def dateText (days : Int) : String :=
  let (year, month, day) := civilFromDays days
  s!"{digitsPaddedLeft (toString year) 4}-{digitsPaddedLeft (toString month) 2}-{digitsPaddedLeft (toString day) 2}"

def dateToText (date : Date) : M String := pure (dateText date.days)

/-- ISO-8601 in UTC, as `java.time.Instant.toString`: fraction in groups of 3 digits, omitted when zero. -/
def timestampToText (timestamp : Timestamp) : M String :=
  let microsecondsPerDay : Int := 86400000000
  let days := timestamp.microseconds / microsecondsPerDay
  let microsecondOfDay := (timestamp.microseconds % microsecondsPerDay).toNat
  let secondOfDay := microsecondOfDay / 1000000
  let fractionMicroseconds := microsecondOfDay % 1000000
  let clock :=
    s!"{digitsPaddedLeft (toString (secondOfDay / 3600)) 2}:{digitsPaddedLeft (toString (secondOfDay / 60 % 60)) 2}:{digitsPaddedLeft (toString (secondOfDay % 60)) 2}"
  let fraction :=
    if fractionMicroseconds = 0 then ""
    else if fractionMicroseconds % 1000 = 0 then "." ++ digitsPaddedLeft (toString (fractionMicroseconds / 1000)) 3
    else "." ++ digitsPaddedLeft (toString fractionMicroseconds) 6
  pure s!"{dateText days}T{clock}{fraction}Z"

/-! ### Lists and maps -/

def foldl {α β : Type} (step : β → M (α → M β)) (initial : β) : List α → M β
  | [] => pure initial
  | element :: rest => do foldl step (← (← step initial) element) rest

def foldr {α β : Type} (step : α → M (β → M β)) (initial : β) : List α → M β
  | [] => pure initial
  | element :: rest => do (← step element) (← foldr step initial rest)

def textMapEmpty {α : Type} : M (TextMap α) := pure ⟨[]⟩

def textMapLookup {α : Type} (key : String) (textMap : TextMap α) : M (Option α) :=
  pure ((textMap.entries.find? (fun entry => entry.1 == key)).map Prod.snd)

def textMapToList {α : Type} (textMap : TextMap α) : M (List (KeyValue String α)) :=
  pure (textMap.entries.map (fun entry => ⟨entry.1, entry.2⟩))

def genMapEmpty {κ α : Type} : M (GenMap κ α) := pure ⟨[]⟩

def genMapInsertEntries {κ α : Type} [DamlType κ] (key : κ) (value : α) : List (κ × α) → M (List (κ × α))
  | [] => pure [(key, value)]
  | (entryKey, entryValue) :: rest => do
      match ← DamlType.compareValues key entryKey with
      | .lt => pure ((key, value) :: (entryKey, entryValue) :: rest)
      | .eq => pure ((key, value) :: rest)
      | .gt => pure ((entryKey, entryValue) :: (← genMapInsertEntries key value rest))

def genMapInsert {κ α : Type} [DamlType κ] (key : κ) (value : α) (genMap : GenMap κ α) : M (GenMap κ α) := do
  pure ⟨← genMapInsertEntries key value genMap.entries⟩

def genMapLookupEntries {κ α : Type} [DamlType κ] (key : κ) : List (κ × α) → M (Option α)
  | [] => pure none
  | (entryKey, entryValue) :: rest => do
      if ← equal key entryKey then pure (some entryValue) else genMapLookupEntries key rest

def genMapLookup {κ α : Type} [DamlType κ] (key : κ) (genMap : GenMap κ α) : M (Option α) :=
  genMapLookupEntries key genMap.entries

def genMapDeleteEntries {κ α : Type} [DamlType κ] (key : κ) : List (κ × α) → M (List (κ × α))
  | [] => pure []
  | (entryKey, entryValue) :: rest => do
      if ← equal key entryKey then pure rest else pure ((entryKey, entryValue) :: (← genMapDeleteEntries key rest))

def genMapDelete {κ α : Type} [DamlType κ] (key : κ) (genMap : GenMap κ α) : M (GenMap κ α) := do
  pure ⟨← genMapDeleteEntries key genMap.entries⟩

def genMapKeys {κ α : Type} (genMap : GenMap κ α) : M (List κ) := pure (genMap.entries.map Prod.fst)

def genMapValues {κ α : Type} (genMap : GenMap κ α) : M (List α) := pure (genMap.entries.map Prod.snd)

def genMapSize {κ α : Type} (genMap : GenMap κ α) : M Int := pure genMap.entries.length

/-! ### Crypto: uninterpreted in proofs, so theorems hold for every implementation. `implemented_by` supplies the executable version. -/

/-- `KECCAK256_TEXT`: hex text in, hex digest out. -/
@[implemented_by DamlLF.CryptoRuntime.keccak256Text]
opaque keccak256Text : String → M String

/-- `SECP256K1_WITH_ECDSA_BOOL signature message publicKey`, all hex. -/
@[implemented_by DamlLF.CryptoRuntime.secp256k1WithEcdsaBool]
opaque secp256k1WithEcdsaBool : String → String → String → M Bool

end DamlLF.Builtin
