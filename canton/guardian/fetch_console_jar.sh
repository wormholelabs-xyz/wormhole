#!/usr/bin/env bash
# Copy the Canton console jar out of your participant pod, so that the console has the release of your participant.
# Writes CANTON_CONSOLE_JAR and prints its SHA-256. Compare the SHA-256 with the value that Wormhole Labs publishes
# for the Splice release, and set CANTON_CONSOLE_JAR_SHA256 in guardian.env.
# Usage: fetch_console_jar.sh
# NOTE: written from the Splice image layout (/app/lib/canton-open-source-<release>.jar). Not yet run against a cluster.
set -euo pipefail
# shellcheck source=lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
load_config
require_tools kubectl openssl
require_vars KUBE_NAMESPACE CANTON_CONSOLE_JAR

[[ ! -e "$CANTON_CONSOLE_JAR" ]] || die "$CANTON_CONSOLE_JAR exists. Remove it to copy it again."
kubectl_arguments=(--namespace "$KUBE_NAMESPACE")
if [[ -n "${KUBE_CONTEXT:-}" ]]; then
  kubectl_arguments+=(--context "$KUBE_CONTEXT")
fi
readonly PARTICIPANT_TARGET="${KUBE_PARTICIPANT_WORKLOAD:-deploy/participant}"

jar_paths="$(kubectl "${kubectl_arguments[@]}" exec "$PARTICIPANT_TARGET" -- sh -c 'ls /app/lib/canton-open-source-*.jar')" ||
  die "cannot list /app/lib in $PARTICIPANT_TARGET"
[[ "$jar_paths" =~ ^/app/lib/canton-open-source-[0-9]+\.[0-9]+\.[0-9]+[A-Za-z0-9.-]*\.jar$ ]] ||
  die "expected one console jar in /app/lib, found: $jar_paths"
mkdir -p "$(dirname "$CANTON_CONSOLE_JAR")"
temporary_jar="$(mktemp "$(dirname "$CANTON_CONSOLE_JAR")/console-jar.XXXXXX")"
trap 'rm -f "$temporary_jar"; rm -rf "$SESSION_DIR"' EXIT
kubectl "${kubectl_arguments[@]}" exec "$PARTICIPANT_TARGET" -- cat "$jar_paths" > "$temporary_jar" || die "cannot copy $jar_paths"
# The jar is a zip archive: a cut copy fails this test.
unzip -tq "$temporary_jar" > /dev/null || die "the copy of $jar_paths is not a complete jar"
mv "$temporary_jar" "$CANTON_CONSOLE_JAR"
echo "Copied $(basename "$jar_paths") to $CANTON_CONSOLE_JAR"
echo "SHA-256 $(openssl dgst -sha256 -r "$CANTON_CONSOLE_JAR" | cut -d' ' -f1)"
