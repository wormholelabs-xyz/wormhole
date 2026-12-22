#!/usr/bin/env bash
# Open a private path from this host to the Ledger API (5001), the Admin API (5002) and the JSON Ledger API (7575)
# of your participant with kubectl port-forward. Keep it running in one terminal while you run the other scripts.
# The ports bind to 127.0.0.1 only. Stop it with Ctrl-C.
# The local ports are those of PARTICIPANT_LEDGER_API, PARTICIPANT_ADMIN_API and PARTICIPANT_JSON_API_URL, so that a
# host can reach several participants at once, each with its own guardian.env.
# Usage: connect.sh
set -euo pipefail
# shellcheck source=lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
load_config
require_tools kubectl
require_vars KUBE_NAMESPACE PARTICIPANT_LEDGER_API PARTICIPANT_ADMIN_API

# local_port <variable> <value>: the port of a 127.0.0.1 or localhost address, which kubectl can bind.
local_port() {
  local address="${2#http://}"
  address="${address%%/*}"
  [[ "$address" =~ ^(127\.0\.0\.1|localhost):([0-9]{1,5})$ ]] || die "$1 is not 127.0.0.1:<port> or localhost:<port>: $2"
  printf '%s\n' "${BASH_REMATCH[2]}"
}
ledger_port="$(local_port PARTICIPANT_LEDGER_API "$PARTICIPANT_LEDGER_API")"
admin_port="$(local_port PARTICIPANT_ADMIN_API "$PARTICIPANT_ADMIN_API")"
json_port="$(local_port PARTICIPANT_JSON_API_URL "$PARTICIPANT_JSON_API_URL")"

kubectl_arguments=(--namespace "$KUBE_NAMESPACE")
if [[ -n "${KUBE_CONTEXT:-}" ]]; then
  kubectl_arguments+=(--context "$KUBE_CONTEXT")
fi
log "forward 127.0.0.1:$ledger_port, :$admin_port and :$json_port to ${KUBE_PARTICIPANT_SERVICE:-svc/participant} in $KUBE_NAMESPACE"
exec kubectl "${kubectl_arguments[@]}" port-forward --address 127.0.0.1 "${KUBE_PARTICIPANT_SERVICE:-svc/participant}" \
  "$ledger_port:5001" "$admin_port:5002" "$json_port:7575"
