#!/usr/bin/env bash
# Differential run of the generated Lean against Canton.
#   1. Regenerate the Lean from the core and NTT DARs and check it equals the committed trees.
#   2. Build the Lean (runtime, generated core and NTT, harnesses).
#   3. Generated parseVAA and parseGovernance on the Go vectors of ../../differential/vectors.json.
#   4. Run the choice scenarios on the Daml Script IDE ledger (Canton engine).
#   5. Run the same scenarios through the generated choices and compare the outcome lines.
#   6. Mutation check: a changed Daml outcome must make step 5 fail.
#   7. Run the NTT codec and amount cases on the Daml Script IDE ledger.
#   8. Run the same cases through the generated NTT, compare the outcome lines, and check a mutated outcome fails.
#   9. Run the NTT choice steps on the Daml Script IDE ledger: outcomes, transaction trees, final state.
#  10. Replay the same steps through the generated NTT choices and compare.
#  11. Mutation check: disable the Manager.daml:540 pin in a copy of the generated Lean; step 10 must fail.
#  12. On the same copy, the pin proofs must fail in the Manager.daml:540 lemma ranOk_verifyInboundTransfer and nowhere else.
# Needs python3, dpm and lake. Build the core DAR first: `cd canton && dpm build --all`.
# The NTT DAR is built from a copy of NTT_CANTON_DIR (the canton/ folder of the NTT branch; its ntt/ and dars/).
# LEAN_BIN, DPM_BIN and NTT_CANTON_DIR override the defaults.
# Usage: canton/verification/translator/differential/run_translator_differential.sh
set -euo pipefail
DIFFERENTIAL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly DIFFERENTIAL_DIR
readonly TRANSLATOR_DIR="$DIFFERENTIAL_DIR/.."
readonly LEAN_DIR="$TRANSLATOR_DIR/lean"
readonly CANTON_DIR="$TRANSLATOR_DIR/../.."
readonly CORE_DAR="$CANTON_DIR/core/.daml/dist/wormhole-core-0.15.0.dar"
readonly SCENARIO_DAR="$DIFFERENTIAL_DIR/daml/.daml/dist/wormhole-core-translator-differential-0.1.0.dar"
readonly DPM_BIN="${DPM_BIN:-$(command -v dpm || echo "$HOME/.dpm/bin/dpm")}"
readonly LEAN_PATH="${LEAN_BIN:+$LEAN_BIN:}$PATH"
readonly NTT_CANTON_DIR="${NTT_CANTON_DIR:-$CANTON_DIR/../../ntt-formal-verification/canton}"

work_dir="$(mktemp -d)"
trap 'rm -rf "$work_dir"' EXIT

echo "== 1. regenerate the Lean from $CORE_DAR"
python3 -I "$TRANSLATOR_DIR/translate.py" "$CORE_DAR" wormhole-core --out "$work_dir/Core" --module Generated.Core
diff -r "$work_dir/Core" "$LEAN_DIR/Generated/Core" > /dev/null \
  || { echo "FAIL: committed Generated/Core differs from the translator output" >&2; exit 1; }
[ -d "$NTT_CANTON_DIR/ntt" ] && [ -d "$NTT_CANTON_DIR/dars" ] \
  || { echo "FAIL: NTT_CANTON_DIR=$NTT_CANTON_DIR has no ntt/ and dars/" >&2; exit 1; }
mkdir -p "$work_dir/ntt-canton"
cp -R "$NTT_CANTON_DIR/ntt" "$NTT_CANTON_DIR/dars" "$work_dir/ntt-canton/"
rm -rf "$work_dir/ntt-canton/ntt/.daml"
(cd "$work_dir/ntt-canton/ntt" && "$DPM_BIN" build > "$work_dir/ntt-build.log" 2>&1) || { tail -20 "$work_dir/ntt-build.log" >&2; exit 1; }
python3 -I "$TRANSLATOR_DIR/translate.py" "$work_dir/ntt-canton/ntt/.daml/dist/ntt-0.13.0.dar" ntt --out "$work_dir/Ntt" --module Generated.Ntt
diff -r "$work_dir/Ntt" "$LEAN_DIR/Generated/Ntt" > /dev/null \
  || { echo "FAIL: committed Generated/Ntt differs from the translator output" >&2; exit 1; }
echo "generated Lean matches the committed trees"

echo "== 2. lake build"
(cd "$LEAN_DIR" && PATH="$LEAN_PATH" lake build DamlLF Generated Differential 2>&1 | tail -1)

echo "== 3. parser vectors"
(cd "$LEAN_DIR" && PATH="$LEAN_PATH" lake env lean --run Differential/CoreParsers.lean "$CANTON_DIR/verification/differential/vectors.json")

echo "== 4. choice scenarios on the Daml Script IDE ledger"
python3 -I "$DIFFERENTIAL_DIR/make_choice_scenarios.py" > /dev/null
python3 -I -c 'import json, sys; json.dump([entry["scenario"] for entry in json.load(open(sys.argv[1]))], open(sys.argv[2], "w"))' \
  "$DIFFERENTIAL_DIR/choice-scenarios.json" "$work_dir/daml-input.json"
(cd "$DIFFERENTIAL_DIR/daml" && "$DPM_BIN" build > "$work_dir/build.log" 2>&1) || { tail -20 "$work_dir/build.log" >&2; exit 1; }
"$DPM_BIN" script --dar "$SCENARIO_DAR" --script-name TranslatorDifferential.ChoiceScenarios:runChoiceScenarios --ide-ledger \
  --input-file "$work_dir/daml-input.json" --output-file "$work_dir/daml-output.json" > "$work_dir/script.log" 2>&1 \
  || { tail -20 "$work_dir/script.log" >&2; exit 1; }

echo "== 5. choice scenarios through the generated Lean"
(cd "$LEAN_DIR" && PATH="$LEAN_PATH" lake env lean --run Differential/CoreChoices.lean \
  "$DIFFERENTIAL_DIR/choice-scenarios.json" "$work_dir/daml-output.json") | tail -1

echo "== 6. mutation check"
python3 -I -c 'import json, sys; outcomes = json.load(open(sys.argv[1])); outcomes[0] = outcomes[0] + "0"; json.dump(outcomes, open(sys.argv[2], "w"))' \
  "$work_dir/daml-output.json" "$work_dir/daml-output-mutated.json"
if (cd "$LEAN_DIR" && PATH="$LEAN_PATH" lake env lean --run Differential/CoreChoices.lean \
  "$DIFFERENTIAL_DIR/choice-scenarios.json" "$work_dir/daml-output-mutated.json") > /dev/null 2>&1; then
  echo "FAIL: the choice comparison accepted a mutated Daml outcome" >&2
  exit 1
fi
echo "mutated outcome detected"

echo "== 7. NTT cases on the Daml Script IDE ledger"
python3 -I "$DIFFERENTIAL_DIR/make_ntt_cases.py" > /dev/null
python3 -I -c 'import json, sys; json.dump([entry["case"] for entry in json.load(open(sys.argv[1]))], open(sys.argv[2], "w"))' \
  "$DIFFERENTIAL_DIR/ntt-cases.json" "$work_dir/ntt-daml-input.json"
cp -R "$DIFFERENTIAL_DIR/daml-ntt" "$work_dir/ntt-canton/ntt-translator-differential"
rm -rf "$work_dir/ntt-canton/ntt-translator-differential/.daml"
(cd "$work_dir/ntt-canton/ntt-translator-differential" && "$DPM_BIN" build > "$work_dir/ntt-cases-build.log" 2>&1) \
  || { tail -20 "$work_dir/ntt-cases-build.log" >&2; exit 1; }
"$DPM_BIN" script --dar "$work_dir/ntt-canton/ntt-translator-differential/.daml/dist/ntt-translator-differential-0.1.0.dar" \
  --script-name TranslatorNttDifferential.PayloadCases:runNttCases --ide-ledger \
  --input-file "$work_dir/ntt-daml-input.json" --output-file "$work_dir/ntt-daml-output.json" > "$work_dir/ntt-script.log" 2>&1 \
  || { tail -20 "$work_dir/ntt-script.log" >&2; exit 1; }

echo "== 8. NTT cases through the generated Lean"
(cd "$LEAN_DIR" && PATH="$LEAN_PATH" lake env lean --run Differential/NttPayloads.lean \
  "$DIFFERENTIAL_DIR/ntt-cases.json" "$work_dir/ntt-daml-output.json") | tail -1
python3 -I -c 'import json, sys; outcomes = json.load(open(sys.argv[1])); outcomes[0] = outcomes[0] + "0"; json.dump(outcomes, open(sys.argv[2], "w"))' \
  "$work_dir/ntt-daml-output.json" "$work_dir/ntt-daml-output-mutated.json"
if (cd "$LEAN_DIR" && PATH="$LEAN_PATH" lake env lean --run Differential/NttPayloads.lean \
  "$DIFFERENTIAL_DIR/ntt-cases.json" "$work_dir/ntt-daml-output-mutated.json") > /dev/null 2>&1; then
  echo "FAIL: the NTT comparison accepted a mutated Daml outcome" >&2
  exit 1
fi
echo "mutated NTT outcome detected"

echo "== 9. NTT choice steps on the Daml Script IDE ledger"
"$DPM_BIN" script --dar "$work_dir/ntt-canton/ntt-translator-differential/.daml/dist/ntt-translator-differential-0.1.0.dar" \
  --script-name TranslatorNttDifferential.ChoiceScenarios:runNttChoiceScenarios --ide-ledger \
  --output-file "$work_dir/ntt-choice-run.json" > "$work_dir/ntt-choice-script.log" 2>&1 \
  || { tail -20 "$work_dir/ntt-choice-script.log" >&2; exit 1; }

echo "== 10. NTT choice steps through the generated Lean"
(cd "$LEAN_DIR" && PATH="$LEAN_PATH" lake env lean --run Differential/NttChoices.lean "$work_dir/ntt-choice-run.json") | tail -1

echo "== 11. generated-Lean pin mutation"
readonly MUTANT_LEAN_DIR="$work_dir/mutant/verification/translator/lean"
mkdir -p "$(dirname "$MUTANT_LEAN_DIR")"
cp -R "$LEAN_DIR" "$MUTANT_LEAN_DIR"
ln -s "$CANTON_DIR/verification/lean" "$work_dir/mutant/verification/lean"
python3 -I "$DIFFERENTIAL_DIR/mutate_generated_pin.py" "$MUTANT_LEAN_DIR/Generated/Ntt"
(cd "$MUTANT_LEAN_DIR" && PATH="$LEAN_PATH" lake build Generated 2>&1 | tail -1)
if (cd "$MUTANT_LEAN_DIR" && PATH="$LEAN_PATH" lake env lean --run Differential/NttChoices.lean "$work_dir/ntt-choice-run.json") \
  > "$work_dir/ntt-mutant.log" 2>&1; then
  echo "FAIL: the NTT choice comparison accepted generated Lean with the Manager.daml:540 pin disabled" >&2
  exit 1
fi
grep -q "FAIL reject Release wrong emitter (Manager.daml:540): Lean 'accepted'" "$work_dir/ntt-mutant.log" \
  || { echo "FAIL: the pin mutation failed for another reason" >&2; tail -5 "$work_dir/ntt-mutant.log" >&2; exit 1; }
echo "disabled pin detected"

echo "== 12. pin proofs against the generated-Lean pin mutation"
(cd "$MUTANT_LEAN_DIR" && PATH="$LEAN_PATH" lake build Refinement.NttManagerEmits 2>&1 | tail -1)
if (cd "$MUTANT_LEAN_DIR" && PATH="$LEAN_PATH" lake env lean Refinement/NttPins.lean) \
  > "$work_dir/ntt-pins-mutant.log" 2>&1; then
  echo "FAIL: the pin proofs accepted generated Lean with the Manager.daml:540 pin disabled" >&2
  exit 1
fi
failing_theorems="$(grep -o '^Refinement/NttPins.lean:[0-9]*:[0-9]*: error' "$work_dir/ntt-pins-mutant.log" \
  | cut -d: -f2 | sort -un | while read -r error_line; do
      awk -v target="$error_line" 'NR <= target && /^theorem / { name = $2 } NR == target { print name; exit }' \
        "$MUTANT_LEAN_DIR/Refinement/NttPins.lean"
    done | sort -u | tr '\n' ' ')"
readonly EXPECTED_FAILING_THEOREMS="ranOk_verifyInboundTransfer "
if [ "$failing_theorems" != "$EXPECTED_FAILING_THEOREMS" ]; then
  echo "FAIL: expected only the Manager.daml:540 pin lemma to fail, got: $failing_theorems" >&2
  tail -20 "$work_dir/ntt-pins-mutant.log" >&2
  exit 1
fi
echo "pin proofs reject the disabled pin: $failing_theorems"
echo "translator differential run passed"
