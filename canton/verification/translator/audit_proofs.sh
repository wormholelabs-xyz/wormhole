#!/usr/bin/env bash
# Proof gates for the translator Lean tree:
#   1. No `sorry`, `native_decide`, `admit` or `axiom` declaration in hand-written or generated Lean.
#   2. The refinement theorems use only propext, Classical.choice and Quot.sound.
# LEAN_BIN overrides the toolchain location. Build the Lean first (`lake build`).
set -euo pipefail
translator_dir="$(cd "$(dirname "$0")" && pwd)"
lean_dir="$translator_dir/lean"
if [[ -n "${LEAN_BIN:-}" ]]; then export PATH="$LEAN_BIN:$PATH"; fi

forbidden_pattern='\bsorry\b|\bnative_decide\b|\badmit\b|^\s*axiom\b'
if grep -rnE "$forbidden_pattern" --include='*.lean' "$lean_dir/DamlLF" "$lean_dir/Refinement" \
    "$lean_dir/Differential" "$lean_dir/Generated" "$lean_dir/DamlLF.lean"; then
  echo "FAIL: forbidden proof escape found" >&2
  exit 1
fi

cd "$lean_dir"
total_count=0
for audit_file in AxiomAudit.lean AxiomAuditNtt.lean; do
  # Lean wraps long axiom reports; join each report onto one line.
  audit_output="$(lake env lean "$audit_file" | awk '/^ / { joined = joined $0; next } { if (joined != "") print joined; joined = $0 } END { if (joined != "") print joined }')"
  echo "$audit_output"
  theorem_count="$(grep -c '^#print axioms' "$audit_file")"
  reported_count="$(grep -c 'depends on axioms\|does not depend on any axioms' <<<"$audit_output" || true)"
  if [[ "$theorem_count" != "$reported_count" ]]; then
    echo "FAIL: $audit_file: expected $theorem_count axiom reports, got $reported_count" >&2
    exit 1
  fi
  if grep 'depends on axioms' <<<"$audit_output" | sed 's/.*\[\(.*\)\]/\1/' | tr ',' '\n' | sed 's/ //g' \
      | grep -vxE 'propext|Classical.choice|Quot.sound'; then
    echo "FAIL: $audit_file: axiom outside propext, Classical.choice, Quot.sound" >&2
    exit 1
  fi
  total_count=$((total_count + theorem_count))
done
theorem_count="$total_count"
echo "PASS: $theorem_count theorems, no forbidden axioms or proof escapes"
