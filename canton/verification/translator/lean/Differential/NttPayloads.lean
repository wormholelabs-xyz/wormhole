import Generated.Ntt.Part004
import Lean.Data.Json

/-!
Differential run of the generated NTT wire codecs and amount conversions against the Daml Script IDE ledger.
Each case gives one outcome line, built as `TranslatorNttDifferential.PayloadCases.nttCaseOutcome` builds it;
the lines must be equal.
Usage: `lake env lean --run Differential/NttPayloads.lean <ntt-cases.json> <daml-output.json>`.
-/

open Lean
open LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core
open LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt

abbrev Either := LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either
abbrev ShowDictionary := LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show

def hexTextOfValue {α : Type} (dictionary : Bytes.HexEncodedValue α) (value : α) : DamlLF.M String := do
  let render ← dictionary.m_hexTextOf ()
  render value

def parseHexTextAs {α : Type} (dictionary : Bytes.HexEncodedValue α) (text : String) :
    DamlLF.M (Either String α) := do
  let parse ← dictionary.m_parseHexText ()
  parse text

def showWith {α : Type} (dictionary : DamlLF.M (ShowDictionary α)) (value : α) : DamlLF.M String := do
  let render ← (← dictionary).m_show ()
  render value

def runDecoder {α : Type} [DamlLF.DamlType α] (decoder : DamlLF.M (Get.Get α)) (buffer : Bytes.HexBytes) :
    DamlLF.M (Either String α) := do
  let withDecoder ← Get.runGet α
  let withBuffer ← withDecoder (← decoder)
  withBuffer buffer

def decodedOutcome {α : Type} [DamlLF.DamlType α] (decoder : DamlLF.M (Get.Get α)) (reencode : α → DamlLF.M String)
    (showDictionary : DamlLF.M (ShowDictionary α)) (hexText : String) : DamlLF.M String := do
  match ← parseHexTextAs Bytes.«$$fHexEncodedValueHexBytes» hexText with
  | .Left message => pure s!"err {message}"
  | .Right buffer =>
    match ← runDecoder decoder buffer with
    | .Left message => pure s!"err {message}"
    | .Right decoded => pure s!"ok {← reencode decoded} {← showWith showDictionary decoded}"

def hexBytesText (encoded : DamlLF.M Bytes.HexBytes) : DamlLF.M String := do
  hexTextOfValue Bytes.«$$fHexEncodedValueHexBytes» (← encoded)

def messagePayloadText (encoded : DamlLF.M Bytes.MessagePayload) : DamlLF.M String := do
  hexTextOfValue Bytes.«$$fHexEncodedValueMessagePayload» (← encoded)

def trimOutcome (rawAmount fromDecimals wireDecimals : Int) : DamlLF.M String := do
  let rawDecimal ← (← LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.intToDecimal) rawAmount
  let trimmed ← (← (← Amount.trimToDecimals rawDecimal) fromDecimals) wireDecimals
  let wireAmount ← Get.wireAmountUint64Decimal trimmed.amount
  let untrimmed ← (← Amount.untrimToDecimals trimmed) fromDecimals
  let untrimmedToToken ← (← (← Amount.untrimToDecimal trimmed.amount) trimmed.decimals) fromDecimals
  let trimmedDecimal ← Amount.trimmedToDecimal trimmed
  pure s!"ok {← showWith (Amount.«$$fShowTrimmedAmount» DamlLF.defaultFuel) trimmed} \
    {← DamlLF.Builtin.numericToText wireAmount} {← DamlLF.Builtin.numericToText untrimmed} \
    {← DamlLF.Builtin.numericToText untrimmedToToken} {← DamlLF.Builtin.numericToText trimmedDecimal}"

def intField (caseJson : Json) (field : String) : Except String Int := do
  let text ← caseJson.getObjValAs? String field
  match text.toInt? with
  | some parsed => pure parsed
  | none => throw s!"{field}: not an integer: {text}"

def nttCaseOutcome (caseJson : Json) : Except String (DamlLF.M String) := do
  let hexText ← caseJson.getObjValAs? String "hexText"
  match ← caseJson.getObjValAs? String "kind" with
  | "NativeTokenTransferCase" => pure (decodedOutcome Payload.getNativeTokenTransfer
      (fun decoded => hexBytesText (Payload.encodeNativeTokenTransfer decoded))
      (Payload.«$$fShowNativeTokenTransfer» DamlLF.defaultFuel) hexText)
  | "NttManagerMessageCase" => pure (decodedOutcome Payload.getNttManagerMessage
      (fun decoded => hexBytesText (Payload.encodeNttManagerMessage decoded))
      (Payload.«$$fShowNttManagerMessage» DamlLF.defaultFuel) hexText)
  | "WormholeTransceiverMessageCase" => pure (decodedOutcome Payload.getWormholeTransceiverMessage
      (fun decoded => messagePayloadText (Payload.encodeWormholeTransceiverMessage decoded))
      (Payload.«$$fShowWormholeTransceiverMessage» DamlLF.defaultFuel) hexText)
  | "NttGovernanceCase" => pure (decodedOutcome Payload.getNttGovernance
      (fun decoded => hexBytesText (Payload.nttGovernancePacketBytes decoded))
      (Payload.«$$fShowNttGovernanceAction» DamlLF.defaultFuel) hexText)
  | "TransceiverRegistrationCase" => pure (decodedOutcome Payload.getTransceiverRegistration
      (fun decoded => messagePayloadText (Payload.encodeTransceiverRegistration decoded))
      (Payload.«$$fShowTransceiverRegistration» DamlLF.defaultFuel) hexText)
  | "TransceiverInitCase" => pure (decodedOutcome Payload.getTransceiverInit
      (fun decoded => messagePayloadText (Payload.encodeTransceiverInit decoded))
      (Payload.«$$fShowTransceiverInit» DamlLF.defaultFuel) hexText)
  | "TrimAmountCase" =>
    let rawAmount ← intField caseJson "rawAmount"
    let fromDecimals ← intField caseJson "fromDecimals"
    let wireDecimals ← intField caseJson "wireDecimals"
    pure (trimOutcome rawAmount fromDecimals wireDecimals)
  | unknownKind => throw s!"unknown case kind {unknownKind}"

def main (arguments : List String) : IO UInt32 := do
  let [casesPath, damlOutputPath] := arguments
    | IO.eprintln "usage: NttPayloads <ntt-cases.json> <daml-output.json>"; pure 2
  let cases ← IO.ofExcept ((← IO.ofExcept (Json.parse (← IO.FS.readFile casesPath))).getArr?)
  let damlOutcomes ← IO.ofExcept ((← IO.ofExcept (Json.parse (← IO.FS.readFile damlOutputPath))).getArr?)
  if cases.isEmpty then IO.eprintln "no cases"; return 1
  if cases.size != damlOutcomes.size then
    IO.eprintln s!"{cases.size} cases but {damlOutcomes.size} Daml outcomes"; return 1
  let mut failures := 0
  let mut accepted := 0
  for (entry, damlOutcomeJson) in cases.zip damlOutcomes do
    let name := (entry.getObjValAs? String "name").toOption.getD "?"
    let outcome ← IO.ofExcept (entry.getObjVal? "case" >>= nttCaseOutcome)
    let damlOutcome ← IO.ofExcept damlOutcomeJson.getStr?
    match outcome with
    | .error failure =>
        IO.eprintln s!"FAIL {name}: Lean error {reprStr failure}"; failures := failures + 1
    | .ok leanOutcome =>
        if leanOutcome.startsWith "ok" then accepted := accepted + 1
        if leanOutcome == damlOutcome then IO.println s!"ok: {name}: {leanOutcome.take 120}"
        else
          IO.eprintln s!"FAIL {name}: Lean '{leanOutcome.take 300}' Daml '{damlOutcome.take 300}'"
          failures := failures + 1
  IO.println s!"ntt cases: {cases.size}, decoded {accepted}, rejected {cases.size - accepted}, fail {failures}"
  pure (if failures == 0 then 0 else 1)
