#!/usr/bin/env bash
# Re-checks every verification artifact: Lean proofs, TLC model checks (main and mutation configs), differential tests, phase 2 packages.
# Needs LEAN_BIN (Lean 4.36.0 bin dir) and TLA2TOOLS_JAR; dpm, go, jq and java on PATH.
set -euo pipefail
readonly VERIFICATION_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export LEAN_BIN="${LEAN_BIN:?set LEAN_BIN to the Lean 4.36.0 bin directory}"
export TLA2TOOLS_JAR="${TLA2TOOLS_JAR:?set TLA2TOOLS_JAR to tla2tools.jar}"

echo "== Lean"
for package in WireFormat VaaGovernance ReplayRegistry; do
  rm -rf "$VERIFICATION_DIR/lean/$package/.lake/build"
  build_log="$(cd "$VERIFICATION_DIR/lean/$package" && PATH="$LEAN_BIN:$PATH" lake build 2>&1)"
  printf '%s\n' "$build_log" | tail -1
  if grep -rqE '\bsorry\b|^axiom |native_decide' "$VERIFICATION_DIR/lean/$package/$package"; then
    echo "FAIL $package: sorry, axiom or native_decide present"; exit 1
  fi
  axiom_lines="$(printf '%s\n' "$build_log" | tr -d '\n ' | grep -o 'dependsonaxioms:\[[^]]*\]' || true)"
  if [ -z "$axiom_lines" ]; then
    echo "FAIL $package: no #print axioms output (stale build?)"; exit 1
  fi
  nonstandard_axiom_lines="$(printf '%s\n' "$axiom_lines" \
    | grep -vE '^(dependsonaxioms:\[((propext|Classical\.choice|Quot\.sound),)*(propext|Classical\.choice|Quot\.sound)\])?$' || true)"
  if [ -n "$nonstandard_axiom_lines" ]; then
    echo "FAIL $package: non-standard axiom: $nonstandard_axiom_lines"; exit 1
  fi
done

echo "== TLC main configs (expect no error; VictimShadow is bounded by a 900 s cap)"
cd "$VERIFICATION_DIR/tla"
main_configs="$(ls *.cfg | grep -v '^VictimShadow\.cfg$')"
main_results="$(./run_tlc.sh $main_configs)"
printf '%s\n' "$main_results"
if printf '%s\n' "$main_results" | grep -v "No error has been found" | grep -q .; then
  echo "FAIL: a main config reported an error"; exit 1
fi
bounded_result="$(TLC_TIMEOUT=900 ./run_tlc.sh VictimShadow.cfg)"
printf '%s\n' "$bounded_result"
if grep -qE "^Error:" logs/VictimShadow.log; then
  echo "FAIL: VictimShadow reported an error"; exit 1
fi

echo "== TLC mutation configs (verdict must match mutations/expected.tsv; NoPins_* must violate, NoPins_Victim must hold)"
pin_results="$(mutations/run_pin_mutations.sh)"
printf '%s\n' "$pin_results"
if printf '%s\n' "$pin_results" | grep -q "^FAIL"; then
  echo "FAIL: a pin mutation verdict differs from expected.tsv"; exit 1
fi
nopins_results="$(./run_tlc.sh $(ls mutations/NoPins_*.cfg | grep -v NoPins_Victim))"
printf '%s\n' "$nopins_results"
if printf '%s\n' "$nopins_results" | grep -q "No error has been found"; then
  echo "FAIL: an all-pins-off config was not caught"; exit 1
fi
nopins_victim_result="$(./run_tlc.sh mutations/NoPins_Victim.cfg)"
printf '%s\n' "$nopins_victim_result"
printf '%s\n' "$nopins_victim_result" | grep -q "No error has been found" \
  || { echo "FAIL: NoPins_Victim must hold"; exit 1; }
cd "$VERIFICATION_DIR"

echo "== Differential"
"$VERIFICATION_DIR/differential/run_differential.sh" | tail -3

echo "== Phase 2: Lean DamlLedger and Part D (clean build, axiom gate)"
for package_dir in lean/DamlLedger part-d/lean; do
  gate_output="$(cd "$VERIFICATION_DIR/$package_dir" && ./check.sh 2>&1)" \
    || { printf '%s\n' "$gate_output" | tail -5; echo "FAIL $package_dir"; exit 1; }
  printf '%s\n' "$gate_output" | tail -1
done

echo "== Phase 2: NTT TLC runs and pin mutations"
ntt_output="$(cd "$VERIFICATION_DIR/tla-ntt" && ./run_ntt_tlc.sh 2>&1)" \
  || { printf '%s\n' "$ntt_output" | grep -v '^ok' | tail -10; echo "FAIL tla-ntt"; exit 1; }
printf '%s\n' "$ntt_output" | tail -1

echo "== Translator: clean build, proof audit, differential"
rm -rf "$VERIFICATION_DIR/translator/lean/.lake/build"
translator_build_log="$(cd "$VERIFICATION_DIR/translator/lean" && PATH="$LEAN_BIN:$PATH" lake build 2>&1)" \
  || { printf '%s\n' "$translator_build_log" | tail -5; echo "FAIL translator build"; exit 1; }
translator_audit_log="$("$VERIFICATION_DIR/translator/audit_proofs.sh" 2>&1)" \
  || { printf '%s\n' "$translator_audit_log" | tail -5; echo "FAIL translator audit"; exit 1; }
printf '%s\n' "$translator_audit_log" | grep PASS
translator_differential_log="$(PATH="$LEAN_BIN:$PATH" "$VERIFICATION_DIR/translator/differential/run_translator_differential.sh" 2>&1)" \
  || { printf '%s\n' "$translator_differential_log" | tail -10; echo "FAIL translator differential"; exit 1; }
printf '%s\n' "$translator_differential_log" | tail -1

echo "all verification checks passed"
