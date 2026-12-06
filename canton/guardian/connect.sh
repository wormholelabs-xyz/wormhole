#!/usr/bin/env bash
# Open a private path from this host to the Ledger API (5001), the Admin API (5002) and the JSON Ledger API (7575)
# of your participant with kubectl port-forward. Keep it running in one terminal while you run the other scripts.
# The ports bind to 127.0.0.1 only. Stop it with Ctrl-C.
# Usage: connect.sh
# NOTE: written from the Splice Helm chart layout (service `participant`). Not yet run against a cluster.
set -euo pipefail
# shellcheck source=lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
load_config
require_tools kubectl
require_vars KUBE_NAMESPACE

kubectl_arguments=(--namespace "$KUBE_NAMESPACE")
if [[ -n "${KUBE_CONTEXT:-}" ]]; then
  kubectl_arguments+=(--context "$KUBE_CONTEXT")
fi
log "forward 127.0.0.1:5001, :5002 and :7575 to ${KUBE_PARTICIPANT_SERVICE:-svc/participant} in $KUBE_NAMESPACE"
exec kubectl "${kubectl_arguments[@]}" port-forward --address 127.0.0.1 "${KUBE_PARTICIPANT_SERVICE:-svc/participant}" 5001:5001 5002:5002 7575:7575
