#!/bin/sh
# Runs TLC on each configuration given (default: all *.cfg) and prints a one-line summary per run.
# Usage: ./run_tlc.sh [Config.cfg ...]; extra TLC flags go in TLC_FLAGS (for example TLC_FLAGS=-continue).
# TLC_TIMEOUT=<seconds> caps each run; a capped run prints TIMEOUT and the last progress line.
set -u
here=$(cd "$(dirname "$0")" && pwd)
jar=${TLA2TOOLS_JAR:-"$here/../../../../../.claude/toolchains/tla2tools.jar"}
logs="$here/logs"
mkdir -p "$logs"
[ $# -eq 0 ] && set -- $(cd "$here" && ls *.cfg)
for config in "$@"; do
  name=$(basename "${config%.cfg}")
  meta=$(mktemp -d)
  start=$(date +%s)
  if [ -n "${TLC_TIMEOUT:-}" ]; then cap="timeout $TLC_TIMEOUT"; else cap=""; fi
  (cd "$here" && $cap java -Xmx${TLC_HEAP:-8g} -XX:+UseParallelGC -cp "$jar" tlc2.TLC -workers auto -deadlock -noGenerateSpecTE ${TLC_FLAGS:-} \
      -metadir "$meta" CoreLedger.tla -config "$config") > "$logs/$name.log" 2>&1
  status=$?
  elapsed=$(( $(date +%s) - start ))
  rm -rf "$meta"
  generated=$(grep -E "states generated, .* distinct states found" "$logs/$name.log" | tail -1)
  [ -z "$generated" ] && generated=$(grep -E "^Progress" "$logs/$name.log" | tail -1)
  depth=$(grep -E "depth of the complete state graph" "$logs/$name.log" | tail -1 | sed 's/.* is //; s/\.$//')
  verdict=$(grep -E "^Error: Invariant .* is violated|No error has been found|^Error: " "$logs/$name.log" | sort -u | tr '\n' ' ')
  [ "$status" -eq 124 ] && verdict="TIMEOUT after ${TLC_TIMEOUT}s $verdict"
  echo "$name | exit $status | $generated | depth $depth | ${elapsed}s | $verdict"
done
