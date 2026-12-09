#!/bin/sh
# Runs every row of runs.tsv and mutations/expected.tsv through TLC and compares the verdict.
# Exit status: 0 when every run matches its expected verdict, 1 otherwise.
# Usage: ./run_ntt_tlc.sh [row-name ...]; TLA2TOOLS_JAR overrides the jar path.
set -u
here=$(cd "$(dirname "$0")" && pwd)
jar=${TLA2TOOLS_JAR:-"$here/../../../../../.claude/toolchains/tla2tools.jar"}
logs="$here/logs"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$logs"
mismatches=0

# Columns: unvetted-acceptance vetted-acceptance attacker-instrument fake-receipts code-uses-authority
scenario_constants() {
  case "$1" in
    current)                  echo "FALSE FALSE \"luH\" FALSE TRUE" ;;
    current_own_instrument)   echo "FALSE FALSE \"luA\" FALSE TRUE" ;;
    vetted)                   echo "FALSE TRUE \"luH\" FALSE TRUE" ;;
    vetted_fake_receipts)     echo "FALSE TRUE \"luH\" TRUE TRUE" ;;
    unvetted)                 echo "TRUE FALSE \"luH\" FALSE TRUE" ;;
    unvetted_honest_registry) echo "TRUE FALSE \"luH\" FALSE FALSE" ;;
    unvetted_fake_receipts)   echo "TRUE FALSE \"luH\" TRUE FALSE" ;;
    *) echo "unknown scenario $1" >&2; exit 2 ;;
  esac
}

run_row() {
  name=$1 scenario=$2 pins=$3 invariants=$4 expected=$5
  set -- $(scenario_constants "$scenario")
  unvetted=$1 vetted=$2 instrument=$3 fake_receipts=$4 code_uses_authority=$5
  if [ "$pins" = "-" ]; then pin_set="{}"; else pin_set="{\"$(echo "$pins" | sed 's/,/", "/g')\"}"; fi
  cfg="$work/$name.cfg"
  {
    echo "SPECIFICATION Spec"
    echo "CONSTANTS"
    echo "  DisabledPins = $pin_set"
    echo "  QuorumAcceptsUnvettedRegistry = $unvetted"
    echo "  QuorumAcceptsVettedRegistry = $vetted"
    echo "  AttackerRegistryReportsExistingHoldings = $fake_receipts"
    echo "  AttackerCodeUsesAuthority = $code_uses_authority"
    echo "  AttackerInstrument = $instrument"
    echo "  AttackerBurnMintManagerRegistrable = TRUE"
    echo "  HonestRotationVaaRelayable = TRUE"
    echo "  MaxBalance = 3"
    echo "INVARIANTS"
    echo "$invariants" | tr ',' '\n' | sed 's/^/  /'
  } > "$cfg"
  cp "$cfg" "$logs/$name.cfg"
  meta=$(mktemp -d)
  (cd "$here" && java -Xmx${TLC_HEAP:-4g} -XX:+UseParallelGC -cp "$jar" tlc2.TLC -workers auto -deadlock \
      -noGenerateSpecTE -metadir "$meta" NttLedger.tla -config "$cfg") > "$logs/$name.log" 2>&1
  rm -rf "$meta"
  if grep -q "No error has been found" "$logs/$name.log"; then
    verdict=holds; detail=$(grep -E "distinct states found" "$logs/$name.log" | tail -1)
  elif grep -qE "^Error: Invariant .* is violated" "$logs/$name.log"; then
    verdict=violated; detail=$(grep -E "^Error: Invariant .* is violated" "$logs/$name.log" | head -1)
  else
    verdict=error; detail=$(grep -E "^Error" "$logs/$name.log" | head -1)
  fi
  if [ "$verdict" = "$expected" ]; then status=ok; else status=MISMATCH; mismatches=$((mismatches + 1)); fi
  echo "$status | $name | expected $expected | got $verdict | $detail"
}

for table in "$here/runs.tsv" "$here/mutations/expected.tsv"; do
  while IFS='	' read -r name scenario pins invariants expected; do
    case "$name" in ''|'#'*) continue ;; esac
    if [ $# -gt 0 ]; then
      match=0; for wanted in "$@"; do [ "$wanted" = "$name" ] && match=1; done
      [ $match -eq 1 ] || continue
    fi
    run_row "$name" "$scenario" "$pins" "$invariants" "$expected"
  done < "$table"
done
echo "mismatches: $mismatches"
[ "$mismatches" -eq 0 ]
