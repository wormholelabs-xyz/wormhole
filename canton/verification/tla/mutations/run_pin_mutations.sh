#!/bin/sh
# Runs every mutation config in expected.tsv and compares TLC's verdict with the expected one.
# Prints PASS or FAIL per config. Usage: ./run_pin_mutations.sh [pattern]; TLC_TIMEOUT applies per run.
set -u
here=$(cd "$(dirname "$0")" && pwd)
pattern=${1:-.}
grep -E "$pattern" "$here/expected.tsv" | while IFS="$(printf '\t')" read -r config expected; do
  line=$("$here/../run_tlc.sh" "$config")
  name=$(basename "${config%.cfg}")
  log="$here/../logs/$name.log"
  if [ "$expected" = "holds" ]; then
    grep -q "No error has been found" "$log" && verdict=PASS || verdict=FAIL
  else
    grep -q "^Error: Invariant $expected is violated" "$log" && verdict=PASS || verdict=FAIL
  fi
  states=$(grep -c "^State [0-9]*:" "$log")
  echo "$verdict | expected $expected | trace $states states | $line"
done
