#!/bin/sh
# Checks one invariant at a time against a configuration's constants, and prints whether TLC
# reports it violated, with the depth of the first counterexample.
# Coverage witnesses (Unreached_X) and mutation runs must print "violated".
# Usage: ./check_single_invariant.sh Config.cfg Invariant [Invariant ...]
# A quoted argument with several names checks them in one run and reports the first violated one.
set -u
here=$(cd "$(dirname "$0")" && pwd)
jar=${TLA2TOOLS_JAR:-"$here/../../../../../.claude/toolchains/tla2tools.jar"}
config=$1; shift
work=$(mktemp -d)
for invariant in "$@"; do
  sed '/^INVARIANTS/,$d' "$here/$config" > "$work/single.cfg"
  printf 'INVARIANTS\n    %s\n' "$invariant" >> "$work/single.cfg"
  (cd "$here" && java -XX:+UseParallelGC -cp "$jar" tlc2.TLC -workers auto -deadlock -noGenerateSpecTE \
      -metadir "$work/meta" CoreLedger.tla -config "$work/single.cfg") > "$work/run.log" 2>&1
  if grep -q "^Error: Invariant .* is violated" "$work/run.log"; then
    steps=$(grep -c "^State [0-9]*:" "$work/run.log")
    violated=$(grep -m1 "^Error: Invariant .* is violated" "$work/run.log" | sed 's/^Error: Invariant //; s/ is violated.*//')
    echo "$config | $violated | violated (trace of $steps states)"
  elif grep -q "No error has been found" "$work/run.log"; then
    echo "$config | $invariant | holds"
  else
    echo "$config | $invariant | TLC error: $(grep -m1 '^Error' "$work/run.log")"
  fi
  rm -rf "$work/meta"
done
rm -rf "$work"
