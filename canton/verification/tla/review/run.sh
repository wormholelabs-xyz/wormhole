#!/bin/sh
# Usage: run.sh <cfg> [timeout_seconds]; runs TLC on CoreLedgerReview.tla, log in logs/<name>.log
set -u
here=$(cd "$(dirname "$0")" && pwd)
jar=/Users/smurf/WormholeLabs/CoreTeam/CantonIntegration/.claude/toolchains/tla2tools.jar
cfg=$1; limit=${2:-1200}
name=$(basename "${cfg%.cfg}")
mkdir -p "$here/logs"
meta=$(mktemp -d)
start=$(date +%s)
(cd "$here" && exec timeout "$limit" java -Xmx12g -XX:+UseParallelGC -cp "$jar" tlc2.TLC -workers ${WORKERS:-auto} -deadlock -noGenerateSpecTE \
   -metadir "$meta" CoreLedgerReview.tla -config "$cfg") > "$here/logs/$name.log" 2>&1
status=$?
elapsed=$(( $(date +%s) - start ))
rm -rf "$meta"
gen=$(grep -E "states generated, .* distinct states found" "$here/logs/$name.log" | tail -1)
[ -z "$gen" ] && gen=$(grep -E "^Progress" "$here/logs/$name.log" | tail -1)
depth=$(grep -E "depth of the complete state graph" "$here/logs/$name.log" | tail -1 | sed 's/.* is //; s/\.$//')
verdict=$(grep -E "^Error: Invariant .* is violated|No error has been found|^Error: " "$here/logs/$name.log" | sort -u | tr '\n' ' ')
[ $status -eq 124 ] && verdict="TIMEOUT after ${limit}s $verdict"
echo "$name | exit $status | $gen | depth $depth | ${elapsed}s | $verdict"
