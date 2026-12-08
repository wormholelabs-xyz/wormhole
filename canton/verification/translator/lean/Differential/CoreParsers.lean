import Generated.Core.Part003
import Lean.Data.Json

/-!
Differential run of the generated `parseVAA` and `parseGovernance` on the Go vectors of
`canton/verification/differential/vectors.json`. The Daml packages agree with the same vectors under Canton
(`Differential.Runner`), so agreement here ties the generated Lean to Canton.
Usage: `lake env lean --run Differential/CoreParsers.lean <vectors.json>`.
-/

open Lean
open LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core

abbrev Either := LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either

def hexTextOfValue {α : Type} [DamlLF.DamlType α] (dictionary : Bytes.HexEncodedValue α) (value : α) : DamlLF.M String := do
  let withDictionary ← Bytes.hexTextOf α
  let render ← withDictionary dictionary
  render value

def parseHexTextAs {α : Type} [DamlLF.DamlType α] (dictionary : Bytes.HexEncodedValue α) (text : String) :
    DamlLF.M (Either String α) := do
  let withDictionary ← Bytes.parseHexText α
  let parse ← withDictionary dictionary
  parse text

def signatureJson (signature : VAA.Signature) : DamlLF.M Json := do
  pure <| Json.mkObj [
    ("guardianIndex", signature.guardianIndex),
    ("r", ← hexTextOfValue Bytes.«$$fHexEncodedValueEcdsaSignatureR» signature.r),
    ("s", ← hexTextOfValue Bytes.«$$fHexEncodedValueEcdsaSignatureS» signature.s),
    ("v", signature.v)]

def vaaJson (vaa : VAA.VAA) : DamlLF.M Json := do
  let signatures ← DamlLF.mapM' signatureJson vaa.signatures
  pure <| Json.mkObj [
    ("version", vaa.version),
    ("guardianSetIndex", vaa.guardianSetIndex),
    ("signatures", Json.arr signatures.toArray),
    ("timestamp", vaa.timestamp),
    ("nonce", vaa.nonce),
    ("emitterChain", vaa.emitterChain),
    ("emitterAddress", ← hexTextOfValue Bytes.«$$fHexEncodedValueEmitterAddress» vaa.emitterAddress),
    ("sequence", ← hexTextOfValue Bytes.«$$fHexEncodedValueVaaSequence» vaa.sequence),
    ("consistencyLevel", vaa.consistencyLevel),
    ("payload", ← hexTextOfValue Bytes.«$$fHexEncodedValueMessagePayload» vaa.payload),
    ("body", ← hexTextOfValue Bytes.«$$fHexEncodedValueHexBytes» vaa.body),
    ("hash", ← hexTextOfValue Bytes.«$$fHexEncodedValueVaaDigest» vaa.hash)]

/-- Fields of the Go vector format: `SetMessageFee.fee` is `amount`, and an empty `newKeys` is absent. -/
def governanceJson : Governance.GovernanceAction → DamlLF.M Json
  | .«ContractUpgrade'» action => do
      pure <| Json.mkObj [("action", "ContractUpgrade"), ("chain", action.chain),
        ("newContract", ← hexTextOfValue Bytes.«$$fHexEncodedValueUniversalAddress» action.newContract)]
  | .«GuardianSetUpgrade'» action => do
      let newKeys ← DamlLF.mapM' (hexTextOfValue Bytes.«$$fHexEncodedValueGuardianAddress») action.newKeys
      let keyFields : List (String × Json) := if newKeys.isEmpty then [] else [("newKeys", Json.arr (newKeys.map Json.str).toArray)]
      pure <| Json.mkObj ([("action", Json.str "GuardianSetUpgrade"), ("chain", toJson action.chain), ("newIndex", toJson action.newIndex)] ++ keyFields)
  | .«SetMessageFee'» action =>
      pure <| Json.mkObj [("action", "SetMessageFee"), ("chain", action.chain), ("amount", toString action.fee)]
  | .«TransferFees'» action => do
      pure <| Json.mkObj [("action", "TransferFees"), ("chain", action.chain), ("amount", toString action.amount),
        ("recipient", ← hexTextOfValue Bytes.«$$fHexEncodedValueUniversalAddress» action.recipient)]

/-- `.error reason`: rejected (constructor `Left` or a Daml error). Fuel exhaustion is a harness failure. -/
def outcomeOf {α : Type} [DamlLF.DamlType α] (dictionary : Bytes.HexEncodedValue α) (parse : α → DamlLF.M β)
    (project : β → DamlLF.M Json) (hexText : String) : Except String (Except String Json) :=
  let run : DamlLF.M (Except String Json) := do
    match ← parseHexTextAs dictionary hexText with
    | .Left reason => pure (.error reason)
    | .Right encoded => .ok <$> (parse encoded >>= project)
  match run with
  | .ok outcome => .ok outcome
  | .error .outOfFuel => .error "out of fuel"
  | .error reason => .ok (.error (reprStr reason))

def compareVector (label : String) (outcome : Except String (Except String Json)) (vector : Json) : IO Bool := do
  let name := (vector.getObjValAs? String "name").toOption.getD "?"
  let expected := (vector.getObjVal? "expected").toOption.getD Json.null
  match outcome, expected with
  | .error reason, _ => IO.eprintln s!"FAIL {label} {name}: {reason}"; pure false
  | .ok (.error _), .null => pure true
  | .ok (.ok actual), .null => IO.eprintln s!"FAIL {label} {name}: expected reject, got {actual.compress}"; pure false
  | .ok (.error reason), _ => IO.eprintln s!"FAIL {label} {name}: expected accept, rejected: {reason}"; pure false
  | .ok (.ok actual), _ =>
      if actual.compress == expected.compress then pure true
      else IO.eprintln s!"FAIL {label} {name}: expected {expected.compress.take 300} got {actual.compress.take 300}"; pure false

def runVectors (label : String) (vectors : Array Json) (outcomeFor : String → Except String (Except String Json)) :
    IO (Nat × Nat) := do
  let mut failures := 0
  let mut accepted := 0
  for vector in vectors do
    let hexText := (vector.getObjValAs? String "hex").toOption.getD ""
    let outcome := outcomeFor hexText
    if let .ok (.ok _) := outcome then accepted := accepted + 1
    unless ← compareVector label outcome vector do failures := failures + 1
  IO.println s!"{label}: total {vectors.size}, accepted {accepted}, rejected {vectors.size - accepted}, fail {failures}"
  pure (vectors.size, failures)

def main (arguments : List String) : IO UInt32 := do
  let [vectorsPath] := arguments | IO.eprintln "usage: CoreParsers <vectors.json>"; pure 2
  let document ← IO.ofExcept (Json.parse (← IO.FS.readFile vectorsPath))
  let vaaVectors ← IO.ofExcept (document.getObjValAs? (Array Json) "vaa")
  let governanceVectors ← IO.ofExcept (document.getObjValAs? (Array Json) "governance")
  if vaaVectors.isEmpty || governanceVectors.isEmpty then IO.eprintln "no vectors"; return 1
  let (_, vaaFailures) ← runVectors "VAA" vaaVectors
    (outcomeOf Bytes.«$$fHexEncodedValueEncodedVaa» VAA.parseVAA vaaJson)
  let (_, governanceFailures) ← runVectors "governance" governanceVectors
    (outcomeOf Bytes.«$$fHexEncodedValueMessagePayload» Governance.parseGovernance governanceJson)
  pure (if vaaFailures + governanceFailures == 0 then 0 else 1)
