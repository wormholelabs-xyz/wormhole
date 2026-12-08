#!/usr/bin/env bash
# Differential run of the generated Lean against Canton.
#   1. Regenerate the Lean from the core DAR and check it equals the committed tree.
#   2. Build the Lean (runtime, generated core, harnesses).
#   3. Generated parseVAA and parseGovernance on the Go vectors of ../../differential/vectors.json.
#   4. Run the choice scenarios on the Daml Script IDE ledger (Canton engine).
#   5. Run the same scenarios through the generated choices and compare the outcome lines.
#   6. Mutation check: a changed Daml outcome must make step 5 fail.
# Needs python3, dpm and lake. Build the core DAR first: `cd canton && dpm build --all`.
# LEAN_BIN and DPM_BIN override the tool locations.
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

work_dir="$(mktemp -d)"
trap 'rm -rf "$work_dir"' EXIT

echo "== 1. regenerate the Lean from $CORE_DAR"
python3 -I "$TRANSLATOR_DIR/translate.py" "$CORE_DAR" wormhole-core --out "$work_dir/Core" --module Generated.Core
diff -r "$work_dir/Core" "$LEAN_DIR/Generated/Core" > /dev/null \
  || { echo "FAIL: committed Generated/Core differs from the translator output" >&2; exit 1; }
echo "generated Lean matches the committed tree"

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
echo "translator differential run passed"
