import Generated.Core.Part003
import Lean.Data.Json

/-! Calls into the generated core shared by the differential harnesses. -/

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

