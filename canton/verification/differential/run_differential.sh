#!/usr/bin/env bash
# Differential run of the Daml wire-format parsers against Go and the Lean model.
#   1. Rebuild the core and test DARs (`cd canton && dpm build --all`).
#   2. Regenerate the vectors with Go (sdk/vaa/canton_differential_vectors_test.go).
#   3. Build the differential package and run `dpm test` (Go vectors through parseVAA and parseGovernance).
#   4. Send non-canonical EncodedVaa text through the core choices (Test.ForgedByteValues:runForgedValueCases).
#   5. Send the same text through raw parseVAA (Differential.RawParse:runRawParseVaaCases).
#   6. Build both Lean packages and run the Lean model check on the vectors.
# Needs dpm, go, jq, and lake. LEAN_BIN and DPM_BIN override the tool locations.
# Usage: canton/verification/differential/run_differential.sh
set -euo pipefail
DIFFERENTIAL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly DIFFERENTIAL_DIR
readonly CANTON_DIR="$DIFFERENTIAL_DIR/../.."
readonly REPOSITORY_DIR="$CANTON_DIR/.."
readonly LEAN_DIR="$DIFFERENTIAL_DIR/../lean"
readonly DPM_BIN="${DPM_BIN:-$(command -v dpm || echo "$HOME/.dpm/bin/dpm")}"
# Lean's bin ships clang; keep it off PATH for the Go (cgo) step.
readonly LEAN_PATH="${LEAN_BIN:+$LEAN_BIN:}$PATH"
readonly TEST_DAR="$CANTON_DIR/test/.daml/dist/wormhole-core-test-0.1.0.dar"
readonly DIFFERENTIAL_DAR="$DIFFERENTIAL_DIR/daml/.daml/dist/wormhole-core-differential-0.1.0.dar"

# govSetFeeVAA of canton/test/daml/Test/TestCore.daml: signed by the devnet guardian key.
readonly SIGNED_VAA_HEX="01000000000100797d5065f8fef799fdfb8e1042eccc143a77b35a4d9d2689474cdbf8500bffe46678c27b114d015c45f175fb5bd687cff92c4238d31035bacb65ddf8ae99b6f8006553f100000000000001000000000000000000000000000000000000000000000000000000000000000400000000000000010000000000000000000000000000000000000000000000000000000000436f726503004b00000000000000000000000000000000000000000000000000000000000003e8"
readonly NOT_WELL_FORMED="encodedVAA is not a well-formed EncodedVaa"

# Columns: variant name | text | raw parseVAA expectation (Differential.RawParse.RawParseVaaExpectation).
readonly TEXT_VARIANTS=(
  "canonical|$SIGNED_VAA_HEX|SameAsEvenLengthPrefix"
  "uppercase|${SIGNED_VAA_HEX^^}|RawParseRejects"
  "odd length (trailing 0)|${SIGNED_VAA_HEX}0|SameAsEvenLengthPrefix"
  "0x prefix|0x$SIGNED_VAA_HEX|RawParseRejects"
  "trailing space|$SIGNED_VAA_HEX |SameAsEvenLengthPrefix"
  "trailing Z|${SIGNED_VAA_HEX}Z|SameAsEvenLengthPrefix"
  "trailing junk 0g|${SIGNED_VAA_HEX}0g|RawParseRejects"
  "non-hex last character|${SIGNED_VAA_HEX%?}g|RawParseRejects"
)
readonly CORE_VAA_CHOICE_CASES=(ParseAndVerifyEncodedVaa SubmitGovernanceEncodedVaa VerifyAndConsumeEncodedVaa)

work_dir="$(mktemp -d)"
trap 'rm -rf "$work_dir"' EXIT

echo "== 1. dpm build --all"
(cd "$CANTON_DIR" && "$DPM_BIN" build --all)

echo "== 2. Go vectors"
(cd "$REPOSITORY_DIR/sdk" && GOFLAGS=-mod=readonly CANTON_DIFF_OUT="$DIFFERENTIAL_DIR" \
  go test ./vaa -run TestCantonDifferentialVectors -count=1 -v > "$work_dir/go.log" 2>&1) \
  || { tail -20 "$work_dir/go.log" >&2; exit 1; }
grep -E "vectors:" "$work_dir/go.log"

echo "== 3. dpm test (differential package)"
(cd "$DIFFERENTIAL_DIR/daml" && "$DPM_BIN" build > "$work_dir/build.log" 2>&1 && "$DPM_BIN" test > "$work_dir/test.log" 2>&1) \
  || { tail -40 "$work_dir/build.log" "$work_dir/test.log" >&2; exit 1; }
grep -E "VAA: total|governance: total|Test Summary|tests passed" "$work_dir/test.log"

echo "== 4. non-canonical EncodedVaa through the core choices"
choice_case_names=()
choice_expected=()
choice_json_lines=()
for text_variant in "${TEXT_VARIANTS[@]}"; do
  IFS='|' read -r variant_name variant_text _ <<<"$text_variant"
  for choice_case in "${CORE_VAA_CHOICE_CASES[@]}"; do
    choice_case_names+=("$choice_case $variant_name")
    if [[ "$variant_name" == canonical ]]; then choice_expected+=("accepted"); else choice_expected+=("$NOT_WELL_FORMED"); fi
    choice_json_lines+=("$(jq -cn --arg caseTag "$choice_case" --arg forgedHex "$variant_text" \
      '{tag: $caseTag, value: {tag: "EncodedVaa", value: $forgedHex}}')")
  done
done
printf '%s\n' "${choice_json_lines[@]}" | jq -s . > "$work_dir/choice-input.json"
"$DPM_BIN" script --dar "$TEST_DAR" --script-name Test.ForgedByteValues:runForgedValueCases --ide-ledger \
  --input-file "$work_dir/choice-input.json" --output-file "$work_dir/choice-output.json" > "$work_dir/choice.log" 2>&1 \
  || { tail -20 "$work_dir/choice.log" >&2; exit 1; }
choice_failures=0
for case_index in "${!choice_case_names[@]}"; do
  outcome="$(jq -r --argjson caseIndex "$case_index" '.[$caseIndex]' "$work_dir/choice-output.json")"
  expected="${choice_expected[$case_index]}"
  if [[ "$expected" == accepted && "$outcome" == accepted ]] \
    || [[ "$expected" != accepted && "$outcome" == rejected:* && "$outcome" == *"$expected"* ]]; then
    echo "ok: ${choice_case_names[$case_index]}"
  else
    echo "FAIL: ${choice_case_names[$case_index]}: expected '$expected', got '$(head -c 300 <<<"$outcome")'" >&2
    choice_failures=$((choice_failures + 1))
  fi
done
echo "choice cases: ${#choice_case_names[@]}, failures: $choice_failures"

echo "== 5. raw parseVAA against the Lean lemma"
raw_json_lines=()
for text_variant in "${TEXT_VARIANTS[@]}"; do
  IFS='|' read -r variant_name variant_text raw_expectation <<<"$text_variant"
  raw_json_lines+=("$(jq -cn --arg caseName "$variant_name" --arg forgedHex "$variant_text" --arg expectation "$raw_expectation" \
    '{caseName: $caseName, forgedVaa: {tag: "EncodedVaa", value: $forgedHex}, expectation: $expectation}')")
done
printf '%s\n' "${raw_json_lines[@]}" | jq -s . > "$work_dir/raw-input.json"
"$DPM_BIN" script --dar "$DIFFERENTIAL_DAR" --script-name Differential.RawParse:runRawParseVaaCases --ide-ledger \
  --input-file "$work_dir/raw-input.json" --output-file "$work_dir/raw-output.json" > "$work_dir/raw.log" 2>&1 \
  || { tail -20 "$work_dir/raw.log" >&2; exit 1; }
jq -r '.[]' "$work_dir/raw-output.json"
raw_failures="$(jq '[.[] | select(startswith("FAIL"))] | length' "$work_dir/raw-output.json")"
echo "raw parseVAA cases: $(jq length "$work_dir/raw-output.json"), failures: $raw_failures"

echo "== 6. Lean"
(cd "$LEAN_DIR/WireFormat" && PATH="$LEAN_PATH" lake build 2>&1 | tail -1 \
  && PATH="$LEAN_PATH" lake env lean ModelCheck/LeanVersusGo.lean)
(cd "$LEAN_DIR/VaaGovernance" && PATH="$LEAN_PATH" lake build 2>&1 | tail -1)

if (( choice_failures > 0 || raw_failures > 0 )); then
  echo "FAIL: $choice_failures choice cases, $raw_failures raw parseVAA cases" >&2
  exit 1
fi
echo "differential run passed"
