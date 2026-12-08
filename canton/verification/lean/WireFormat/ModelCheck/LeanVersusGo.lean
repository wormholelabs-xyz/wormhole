import Lean.Data.Json
import WireFormat

/-!
# Lean model against the Go vectors

Runs the Lean models on `differential/vectors.json` (written by Go `sdk/vaa`):
`goUnmarshal`, Daml `parseEncodedVaaText` and `marshalVaa` on every VAA vector, and Daml
`parseGovernance` on every governance vector. On every accepted VAA text it also runs raw `parseVAA`
on non-canonical variants (one trailing character; `0x`, uppercase, non-hex) against `RawParseVaa`. The digest is not compared: keccak is abstract in
the model (the Daml differential run compares it). Run from the package root:
`lake env lean ModelCheck/LeanVersusGo.lean` (`VECTORS_JSON` overrides the vector path).
-/

open Lean WireFormat

/-- A stand-in hash; the check skips the `hash` field. -/
def constantKeccak : Keccak256 := ⟨fun _ => List.replicate 32 0, fun _ => by simp⟩

def hexStringOfBytes (bytes : List Byte) : String := String.ofList (hexOfBytes bytes)

def expectField (vectorName fieldName : String) (actual expected : String) : Except String Unit :=
  if actual == expected then pure ()
  else throw s!"{vectorName}: {fieldName} is {actual}, Go has {expected}"

def checkSignature (vectorName : String) (signature : Signature) (expected : Json) : Except String Unit := do
  expectField vectorName "guardianIndex" (toString signature.guardianIndex)
    (toString (← expected.getObjValAs? Nat "guardianIndex"))
  expectField vectorName "r" (String.ofList signature.r.hexText) (← expected.getObjValAs? String "r")
  expectField vectorName "s" (String.ofList signature.s.hexText) (← expected.getObjValAs? String "s")
  expectField vectorName "v" (toString signature.v) (toString (← expected.getObjValAs? Nat "v"))

/-- Raw `parseVAA` (no constructor rule) on non-canonical variants of an accepted text, as `RawParseVaa` states. -/
def checkRawParseVaaVariants (vectorName hexText : String) (canonicalVaa : Vaa) : Except String Unit := do
  let rawParse (variantText : List Char) := parseVAA constantKeccak ⟨variantText⟩
  for trailing in ['0', ' ', 'Z'] do
    if rawParse (hexText.toList ++ [trailing]) ≠ some canonicalVaa then
      throw s!"{vectorName}: raw parseVAA on text ++ {repr trailing} differs from the canonical parse"
  let rejectedVariants : List (String × List Char) :=
    [("0x prefix", '0' :: 'x' :: hexText.toList), ("trailing 0g", hexText.toList ++ ['0', 'g']),
     ("last digit g", hexText.toList.dropLast ++ ['g'])] ++
    (if hexText.toUpper ≠ hexText then [("uppercase", hexText.toUpper.toList)] else [])
  for (variantName, variantText) in rejectedVariants do
    if (rawParse variantText).isSome then
      throw s!"{vectorName}: raw parseVAA accepts the {variantName} variant"

/-- Returns `true` for an accept vector, `false` for a reject vector; throws on a mismatch. -/
def checkVaaVector (vector : Json) : Except String Bool := do
  let vectorName ← vector.getObjValAs? String "name"
  let hexText ← vector.getObjValAs? String "hex"
  let expected ← vector.getObjVal? "expected"
  let data := decodeHex hexText.toList
  let damlResult := parseEncodedVaaText constantKeccak hexText.toList
  let goResult := goUnmarshal data
  match expected with
  | Json.null =>
    if goResult.isSome then throw s!"{vectorName}: Lean goUnmarshal accepts, Go rejects"
    if damlResult.isSome then throw s!"{vectorName}: Lean parseVAA accepts, Go rejects"
    pure false
  | _ =>
    let some goVaa := goResult | throw s!"{vectorName}: Lean goUnmarshal rejects, Go accepts"
    let some damlVaa := damlResult | throw s!"{vectorName}: Lean parseVAA rejects, Go accepts"
    expectField vectorName "marshalVaa round trip" (hexStringOfBytes (marshalVaa goVaa)) hexText
    let numberFields : List (String × Int) :=
      [("version", damlVaa.version), ("guardianSetIndex", damlVaa.guardianSetIndex),
       ("timestamp", damlVaa.timestamp), ("nonce", damlVaa.nonce), ("emitterChain", damlVaa.emitterChain),
       ("consistencyLevel", damlVaa.consistencyLevel)]
    for (fieldName, actual) in numberFields do
      expectField vectorName fieldName (toString actual) (toString (← expected.getObjValAs? Nat fieldName))
    let textFields : List (String × List Char) :=
      [("emitterAddress", damlVaa.emitterAddress.hexText), ("sequence", damlVaa.sequence.hexText),
       ("payload", damlVaa.payload.hexText), ("body", damlVaa.body.hexText)]
    for (fieldName, actual) in textFields do
      expectField vectorName fieldName (String.ofList actual) (← expected.getObjValAs? String fieldName)
    let expectedSignatures ← (← expected.getObjValAs? (Array Json) "signatures") |>.toList |> pure
    expectField vectorName "signature count" (toString damlVaa.signatures.length) (toString expectedSignatures.length)
    for (signature, expectedSignature) in damlVaa.signatures.zip expectedSignatures do
      checkSignature vectorName signature expectedSignature
    if damlVaa ≠ damlVaaOfGo constantKeccak goVaa then
      throw s!"{vectorName}: Daml view differs from goUnmarshal"
    checkRawParseVaaVariants vectorName hexText damlVaa
    pure true

def describeAction : GovernanceAction → List (String × String)
  | .contractUpgrade chain newContract =>
    [("action", "ContractUpgrade"), ("chain", toString chain), ("newContract", String.ofList newContract.hexText)]
  | .guardianSetUpgrade chain newIndex newKeys =>
    [("action", "GuardianSetUpgrade"), ("chain", toString chain), ("newIndex", toString newIndex),
     ("newKeys", toString (newKeys.map fun key => String.ofList key.hexText))]
  | .setMessageFee chain fee => [("action", "SetMessageFee"), ("chain", toString chain), ("amount", toString fee)]
  | .transferFees chain amount recipient =>
    [("action", "TransferFees"), ("chain", toString chain), ("amount", toString amount),
     ("recipient", String.ofList recipient.hexText)]

def describeExpected (expected : Json) : Except String (List (String × String)) := do
  let action ← expected.getObjValAs? String "action"
  let chain := toString (← expected.getObjValAs? Nat "chain")
  match action with
  | "ContractUpgrade" =>
    pure [("action", action), ("chain", chain), ("newContract", ← expected.getObjValAs? String "newContract")]
  | "GuardianSetUpgrade" =>
    let newKeys : List String := match expected.getObjValAs? (Array String) "newKeys" with
      | .ok keys => keys.toList
      | .error _ => []
    -- Go omits `newIndex` when it is 0 (`omitempty`).
    let newIndex : Nat := match expected.getObjValAs? Nat "newIndex" with
      | .ok index => index
      | .error _ => 0
    pure [("action", action), ("chain", chain), ("newIndex", toString newIndex),
      ("newKeys", toString newKeys)]
  | "SetMessageFee" => pure [("action", action), ("chain", chain), ("amount", ← expected.getObjValAs? String "amount")]
  | "TransferFees" =>
    pure [("action", action), ("chain", chain), ("amount", ← expected.getObjValAs? String "amount"),
      ("recipient", ← expected.getObjValAs? String "recipient")]
  | other => throw s!"unknown action {other}"

def checkGovernanceVector (vector : Json) : Except String Bool := do
  let vectorName ← vector.getObjValAs? String "name"
  let hexText ← vector.getObjValAs? String "hex"
  let expected ← vector.getObjVal? "expected"
  let parsed := (MessagePayload.parseHexText hexText.toList).bind parseGovernance
  match expected, parsed with
  | Json.null, none => pure false
  | Json.null, some action => throw s!"{vectorName}: Lean parseGovernance accepts {repr action}, expected reject"
  | _, none => throw s!"{vectorName}: Lean parseGovernance rejects, expected accept"
  | _, some action =>
    let actual := describeAction action
    let wanted ← describeExpected expected
    if actual ≠ wanted then throw s!"{vectorName}: Lean {actual}, expected {wanted}"
    pure true

def runChecks (checkVector : Json → Except String Bool) (vectors : List Json) : Nat × Nat × List String :=
  vectors.foldl (fun (accepted, rejected, mismatches) vector =>
    match checkVector vector with
    | .ok true => (accepted + 1, rejected, mismatches)
    | .ok false => (accepted, rejected + 1, mismatches)
    | .error message => (accepted, rejected, mismatches ++ [message])) (0, 0, [])

def main : IO Unit := do
  let vectorsPath := (← IO.getEnv "VECTORS_JSON").getD "../../differential/vectors.json"
  let contents ← IO.FS.readFile vectorsPath
  let json ← IO.ofExcept (Json.parse contents)
  let vaaVectors ← IO.ofExcept (json.getObjValAs? (Array Json) "vaa")
  let governanceVectors ← IO.ofExcept (json.getObjValAs? (Array Json) "governance")
  let (vaaAccepted, vaaRejected, vaaMismatches) := runChecks checkVaaVector vaaVectors.toList
  let (governanceAccepted, governanceRejected, governanceMismatches) :=
    runChecks checkGovernanceVector governanceVectors.toList
  IO.println s!"VAA vectors: {vaaVectors.size}, agree accept {vaaAccepted}, agree reject {vaaRejected}, mismatches {vaaMismatches.length}"
  IO.println s!"governance vectors: {governanceVectors.size}, agree accept {governanceAccepted}, agree reject {governanceRejected}, mismatches {governanceMismatches.length}"
  for message in vaaMismatches ++ governanceMismatches do
    IO.println s!"MISMATCH {message}"

#eval main
