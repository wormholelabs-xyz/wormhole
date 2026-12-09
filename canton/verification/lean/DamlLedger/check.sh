#!/usr/bin/env bash
# Clean build of the DamlLedger package, then the axiom gate on every main theorem.
set -euo pipefail
cd "$(dirname "$0")"

# Toolchain directory: LEAN_BIN, else the lake on PATH.
LEAN_BIN="${LEAN_BIN:-$(dirname "$(command -v lake)")}"
LAKE="$LEAN_BIN/lake"
LEAN="$LEAN_BIN/lean"

rm -rf .lake/build
build_log="$("$LAKE" build 2>&1)" || { echo "$build_log"; echo "FAIL: build"; exit 1; }
if grep -q "warning\|error" <<<"$build_log"; then
  echo "$build_log"
  echo "FAIL: build has warnings or errors"
  exit 1
fi
echo "build: clean"

if grep -rnE '\bsorry\b|native_decide|^\s*axiom\b' DamlLedger DamlLedger.lean; then
  echo "FAIL: sorry, native_decide or axiom in sources"
  exit 1
fi
echo "sources: no sorry, no native_decide, no axiom"

axiom_log="$("$LAKE" env "$LEAN" Axioms.lean 2>&1)"
echo "$axiom_log"
theorem_count="$(grep -c '^#print axioms' Axioms.lean)"
report_count="$(grep -c "depends on axioms\|does not depend on any axioms" <<<"$axiom_log" || true)"
if [ "$theorem_count" != "$report_count" ]; then
  echo "FAIL: expected $theorem_count axiom reports, got $report_count"
  exit 1
fi
axioms_used="$(tr '\n' ' ' <<<"$axiom_log" | grep -oE 'depends on axioms: \[[^]]*\]' \
  | sed 's/.*\[//; s/\]//' | tr ',' '\n' | tr -d ' ' | grep . | sort -u)"
if grep -vxE 'propext|Classical\.choice|Quot\.sound' <<<"$axioms_used" | grep -q .; then
  echo "FAIL: axiom outside propext, Classical.choice, Quot.sound:"
  grep -vxE 'propext|Classical\.choice|Quot\.sound' <<<"$axioms_used"
  exit 1
fi
echo "PASS: $theorem_count theorems use only propext, Classical.choice, Quot.sound"
