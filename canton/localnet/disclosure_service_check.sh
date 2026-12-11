#!/usr/bin/env bash
# LocalNet suite of `guardiand canton-disclosure-service` (the core disclosure service). LocalNet only.
#
# Usage: disclosure_service_check.sh check [<current-set-key-indices>]
#        disclosure_service_check.sh hosting-change [<owner-name> <owner-name>]
#        disclosure_service_check.sh down
#   check           D1 to D5, D7 to D11 against a service that reads sv as guardianGovernance. The default key indices
#                   are 1 (the guardian set after gg_operator_independence.sh 0 1).
#   hosting-change  D6: replicates the guardian namespace parties to guardian4, removes app-user as a host, and compares
#                   service instances on sv, app-user and guardian4 with the ledger. Run it after check. It changes
#                   the hosting of guardianGovernance until a LocalNet reset.
#   down            Stops the service instances, removes the auth proxy containers and guardian4.
#
# Checks:
#   D1 bootstrap and /v1/readyz 200          D2 singletons equal the ACS of sv (contract id, blob, template)
#   D3 the claimed-roots node of each claimed (consumer, namespace) pair equals the ledger
#   D4 the claimed-roots node served after a claim is active, not the node that the claim archived
#   D5 submissions with served blobs: VerifyAndConsumeVAA until the integrator trie splits (more than 128 digests; the
#      integrator takes its node from its own ACS), and ClaimReplayRoot by a party on app-user that is not a
#      stakeholder; a stale claimed-roots blob fails with LOCAL_VERDICT_INACTIVE_CONTRACTS
#   D6 hosting change (hosting-change): sv and guardian4 are consistent; app-user reports read_party_not_hosted
#   D7 idle ledger lag, resnapshot metrics and the core package count
#   D8 restart rebuilds the same answers
#   D9 a small byte cap serves the singletons; a claimed-roots lookup that misses after a skip gives 503
#   D10 /v1/replay-node for a consumer other than guardianGovernance gives 404 with the fixed message
#   D11 SubmitGovernanceVAA with the CoreState and the covering core governance node that the service serves, until the
#       core governance trie of guardianGovernance splits; the served node equals the ledger covering node at each relay
#
# The service binary is built from this checkout. The LocalNet Ledger API needs a JWT, and the service supports only
# OAuth2 over TLS or no authentication. An nginx container per participant (the pinned image of images.lock) therefore
# adds the LocalNet JWT of a read-only user to each gRPC call. The service dials that proxy with --unsafePlaintext.
#
# Evidence: $LOCALNET_STATE_DIR/evidence/disclosure-service/<subcommand>-<UTC time>/ has results.jsonl (one line for each
# check row), one JSON file for each measurement, and the log of each service instance.
# Precondition: gg_host.sh, custody_host.sh for feeCustody and nttCustody, and gg_operator_independence.sh 0 1 ran.
# D11 needs a core governance trie that has not split; after D11 it has split until a LocalNet reset.
set -euo pipefail
# shellcheck source=ntt_lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/ntt_lib.sh"
# shellcheck source=disclosure_service_offline_lib.sh
source "$LOCALNET_SCRIPT_DIR/disclosure_service_offline_lib.sh"
# shellcheck source=core_disclosure_service_lib.sh
source "$LOCALNET_SCRIPT_DIR/core_disclosure_service_lib.sh"

readonly SUITE_STATE_DIR="$LOCALNET_STATE_DIR/disclosure-service"
readonly SUITE_CONTEXT_FILE="$SUITE_STATE_DIR/check-context.json"
readonly GUARDIAND_BINARY="$SUITE_STATE_DIR/guardiand"
readonly SUITE_VAA_TOOL="$SUITE_STATE_DIR/canton_localnet_vaa"
readonly AUTH_PROXY_CONTAINER_PREFIX="disclosure-auth-proxy"
readonly SERVICE_LISTEN_PORT_BASE=7610
readonly SERVICE_STATUS_PORT_BASE=7630
readonly AUTH_PROXY_PORT_BASE=7690
readonly MAX_SERVICE_INSTANCES=8
readonly LOOKUP_CATCH_UP_POLLS=120
readonly LOOKUP_CATCH_UP_POLL_SECONDS=0.5
readonly RESNAPSHOT_INTERVAL="1m"
readonly RESNAPSHOT_INTERVAL_SECONDS=60
# DefaultLedgerLagBound of node/pkg/cantondisclosure. The suite runs the service with its default bound.
readonly LEDGER_LAG_BOUND_SECONDS=180
# Wormhole.Core.Replay.replayNodeSplitThreshold, the node capacity of every trie: the 129th consume in one namespace splits the root.
readonly REPLAY_SPLIT_THRESHOLD=128
readonly CONSUMES_AFTER_SPLIT=8
readonly MAX_CONSUMES=$((REPLAY_SPLIT_THRESHOLD + CONSUMES_AFTER_SPLIT))
readonly IDLE_LAG_MINIMUM_SECONDS=300
readonly IDLE_LAG_SECONDS="${DISCLOSURE_IDLE_LAG_SECONDS:-$IDLE_LAG_MINIMUM_SECONDS}"
readonly IDLE_LAG_SAMPLE_SECONDS=5
readonly HOSTING_SETTLE_SECONDS=$((RESNAPSHOT_INTERVAL_SECONDS * 3))
readonly HOSTING_CONSUMES_AFTER_CHANGE=3
readonly INDEX_ENTRY_OVERHEAD_BYTES=1536
readonly INACTIVE_CONTRACT_ERROR="LOCAL_VERDICT_INACTIVE_CONTRACTS"
readonly APPROVED_CORE_PACKAGES_FILE="$REPO_ROOT/node/pkg/cantonclient/approved_core_packages.json"
(( IDLE_LAG_SECONDS >= IDLE_LAG_MINIMUM_SECONDS && IDLE_LAG_SECONDS <= 3600 )) \
  || fail "DISCLOSURE_IDLE_LAG_SECONDS must be $IDLE_LAG_MINIMUM_SECONDS to 3600"

subcommand="${1:-}"
mkdir -p "$SUITE_STATE_DIR"
chmod 700 "$SUITE_STATE_DIR"
SUITE_EVIDENCE_DIR="$EVIDENCE_DIR/disclosure-service/${subcommand:-none}-$(date -u +%Y%m%dT%H%M%SZ)"
readonly SUITE_EVIDENCE_DIR
SUITE_RESULTS_FILE="$SUITE_EVIDENCE_DIR/results.jsonl"
readonly SUITE_RESULTS_FILE

# Service instances that this shell started: name -> index, validator.
declare -A SERVICE_INDEX_OF=()
declare -A SERVICE_VALIDATOR_OF=()
STARTED_SERVICE_INSTANCES=()
STARTED_AUTH_PROXY_VALIDATORS=()
check_passes=0
check_failures=0

# record_check <check-id> <PASS|FAIL|OBSERVED|NOT_TESTED> <description> [<detail-json>]
record_check() {
  local check_id="$1" outcome="$2" description="$3" detail="${4:-null}"
  jq -cn --arg check "$check_id" --arg outcome "$outcome" --arg description "$description" --argjson detail "$detail" \
    --arg recordedAt "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
    '{check: $check, outcome: $outcome, description: $description, detail: $detail, recordedAt: $recordedAt}' >> "$SUITE_RESULTS_FILE"
  case "$outcome" in
    PASS) check_passes=$((check_passes + 1)); echo "PASS $check_id: $description" ;;
    FAIL) check_failures=$((check_failures + 1)); echo "FAIL $check_id: $description" >&2 ;;
    OBSERVED | NOT_TESTED) echo "$outcome $check_id: $description" ;;
    *) fail "record_check: unknown outcome $outcome" ;;
  esac
}

# check_or_record <check-id> <description> <command...>: PASS when the command succeeds, FAIL otherwise.
check_or_record() {
  local check_id="$1" description="$2"
  shift 2
  if "$@"; then record_check "$check_id" PASS "$description"; else record_check "$check_id" FAIL "$description"; fi
}

# write_evidence_json <file-name> <json>
write_evidence_json() {
  jq . <<<"$2" > "$SUITE_EVIDENCE_DIR/$1"
}

# --- build ---

build_suite_binaries() {
  build_guardiand_binary "$GUARDIAND_BINARY"
  (cd "$REPO_ROOT/node" && GOTOOLCHAIN="$CORE_DISCLOSURE_GO_TOOLCHAIN" GOFLAGS=-mod=readonly GOPROXY=off \
    go build -o "$SUITE_VAA_TOOL" ./hack/canton_localnet_vaa)
  echo "built $SUITE_VAA_TOOL at commit $(git -C "$REPO_ROOT" describe --always --dirty)"
}

# suite_vaa <canton_localnet_vaa flags...>: generate_vaa of gg_lib.sh with the prebuilt tool.
suite_vaa() {
  "$SUITE_VAA_TOOL" "$@"
}

# --- read-only ledger user and auth proxy ---

auth_proxy_container_of() { echo "$AUTH_PROXY_CONTAINER_PREFIX-$1"; }

auth_proxy_port_of() { echo $((AUTH_PROXY_PORT_BASE + $(validator_port_prefix "$1"))); }

# start_auth_proxy <validator>: the auth proxy of the validator (start_auth_proxy_container).
start_auth_proxy() {
  local validator_name="$1" container_name
  container_name="$(auth_proxy_container_of "$validator_name")"
  ! container_exists "$container_name" || fail "$container_name exists; run disclosure_service_check.sh down first"
  STARTED_AUTH_PROXY_VALIDATORS+=("$validator_name")
  start_auth_proxy_container "$validator_name" "$container_name" "$(auth_proxy_port_of "$validator_name")" \
    "$SUITE_STATE_DIR/$container_name.conf"
}

remove_auth_proxy() {
  remove_container_if_present "$(auth_proxy_container_of "$1")"
}

# --- service instances ---

service_url_of() { echo "http://127.0.0.1:$((SERVICE_LISTEN_PORT_BASE + SERVICE_INDEX_OF[$1]))"; }
service_status_url_of() { echo "http://127.0.0.1:$((SERVICE_STATUS_PORT_BASE + SERVICE_INDEX_OF[$1]))"; }
service_pid_file_of() { echo "$SUITE_STATE_DIR/$1.pid"; }
service_log_of() { echo "$SUITE_EVIDENCE_DIR/service-$1.log"; }

# start_service_instance <name> <index> <validator> [extra service flags...]: starts the service with its own listen and
# status ports and waits until /v1/healthz answers. The auth proxy of the validator must run.
start_service_instance() {
  local name="$1" instance_index="$2" validator_name="$3"
  shift 3
  (( instance_index >= 0 && instance_index < MAX_SERVICE_INSTANCES )) || fail "service instance index $instance_index"
  SERVICE_INDEX_OF[$name]="$instance_index"
  SERVICE_VALIDATOR_OF[$name]="$validator_name"
  STARTED_SERVICE_INSTANCES+=("$name")
  start_core_disclosure_process "$GUARDIAND_BINARY" "$(service_pid_file_of "$name")" "$(service_log_of "$name")" \
    "$(auth_proxy_port_of "$validator_name")" "127.0.0.1:$((SERVICE_LISTEN_PORT_BASE + instance_index))" \
    "127.0.0.1:$((SERVICE_STATUS_PORT_BASE + instance_index))" --resnapshotInterval "$RESNAPSHOT_INTERVAL" "$@"
  echo "service $name reads $validator_name"
}

# stop_service_instance <name>: stop_core_disclosure_process of the instance.
stop_service_instance() {
  local name="$1" kept_names=() started_name
  stop_core_disclosure_process "$GUARDIAND_BINARY" "$(service_pid_file_of "$name")"
  for started_name in "${STARTED_SERVICE_INSTANCES[@]}"; do
    [[ "$started_name" == "$name" ]] || kept_names+=("$started_name")
  done
  STARTED_SERVICE_INSTANCES=("${kept_names[@]}")
}

# stop_leftover_service_instances: instances of an earlier run that left a pid file, so that the ports are free.
stop_leftover_service_instances() {
  local pid_file
  for pid_file in "$SUITE_STATE_DIR"/*.pid; do
    [[ -f "$pid_file" ]] || continue
    stop_core_disclosure_process "$GUARDIAND_BINARY" "$pid_file"
  done
}

cleanup_suite() {
  local exit_status=$? name validator_name
  for name in "${STARTED_SERVICE_INSTANCES[@]}"; do
    stop_service_instance "$name" || true
  done
  for validator_name in "${STARTED_AUTH_PROXY_VALIDATORS[@]}"; do
    remove_auth_proxy "$validator_name" || true
  done
  rm -rf "$gg_work_dir"
  exit "$exit_status"
}

# service_get <name> <path>: the body, then the HTTP status on the last line.
service_get() {
  curl_bounded -sS -w '\n%{http_code}' "$(service_url_of "$1")$2"
}

# service_metrics <name>: the /metrics text of the instance.
service_metrics() {
  curl_bounded -sSf "$(service_status_url_of "$1")/metrics"
}

# service_readyz <name>: {httpStatus, status}.
service_readyz() {
  core_disclosure_readyz "$(service_url_of "$1")"
}

# await_service_ready <name> <check-id>: polls /v1/readyz each second until 200. Records the statuses it saw.
await_service_ready() {
  local name="$1" check_id="$2" waited_seconds readiness statuses="[]" started_seconds
  started_seconds="$(date +%s)"
  for ((waited_seconds = 0; waited_seconds < CORE_DISCLOSURE_SERVICE_READY_SECONDS; waited_seconds++)); do
    readiness="$(service_readyz "$name")"
    statuses="$(jq -c --argjson readiness "$readiness" '. + [$readiness.status] | unique' <<<"$statuses")"
    if [[ "$(jq -r .httpStatus <<<"$readiness")" == 200 ]]; then
      record_check "$check_id" PASS "$name: /v1/readyz 200 $(jq -r .status <<<"$readiness") after $(( $(date +%s) - started_seconds ))s" \
        "$(jq -cn --argjson statuses "$statuses" --argjson seconds "$(( $(date +%s) - started_seconds ))" '{statusesSeen: $statuses, secondsToReady: $seconds}')"
      return 0
    fi
    sleep 1
  done
  record_check "$check_id" FAIL "$name: /v1/readyz is not 200 after ${CORE_DISCLOSURE_SERVICE_READY_SECONDS}s" "$(jq -cn --argjson statuses "$statuses" '{statusesSeen: $statuses}')"
  tail -n 20 "$(service_log_of "$name")" >&2
  return 1
}

# service_lookup_at_offset <name> <path> <minimum-offset>: the 200 body once activeAtOffset is at least the offset.
# Polls LOOKUP_CATCH_UP_POLLS times. Fails on a non-200 answer after the last poll.
service_lookup_at_offset() {
  local name="$1" path="$2" minimum_offset="$3" poll response body
  for ((poll = 1; poll <= LOOKUP_CATCH_UP_POLLS; poll++)); do
    response="$(service_get "$name" "$path")" || response=$'\n000'
    body="$(sed '$d' <<<"$response")"
    if [[ "$(tail -n 1 <<<"$response")" == 200 ]] && check_lookup_response "$body" 2> /dev/null \
        && (( $(jq -r .activeAtOffset <<<"$body") >= minimum_offset )); then
      printf '%s\n' "$body"
      return 0
    fi
    sleep "$LOOKUP_CATCH_UP_POLL_SECONDS"
  done
  echo "$name GET $path: HTTP $(tail -n 1 <<<"$response") $(head -c 200 <<<"$body"), wanted 200 at offset $minimum_offset or later" >&2
  return 1
}

# --- ledger reads on sv ---

ledger_end_of() {
  curl_bounded -sSf "$(json_api_url "$1")/v2/state/ledger-end" -H "@$SCRIPT_AUTH_HEADER" | jq -er .offset
}

# instance_ledger_end_of <name>: the ledger end of the participant that the instance reads. Offsets are per participant.
instance_ledger_end_of() {
  ledger_end_of "${SERVICE_VALIDATOR_OF[$1]}"
}

# check_json_matches <jq-filter> <json>
check_json_matches() {
  jq -e "$1" <<<"$2" > /dev/null
}

# ledger_singleton_with_blob <qualified-template-suffix>: {contractId, templateId, createdEventBlob, synchronizerId} of
# the one active contract of guardianGovernance on sv.
ledger_singleton_with_blob() {
  active_contracts_with_blobs "$SUBMITTING_VALIDATOR" "$GG_PARTY" "$1" \
    | jq -ec --arg gg "$GG_PARTY" '[.[] | select(.createArgument.guardianGovernance == $gg)]
        | if length == 1 then .[0] | {contractId, templateId, createdEventBlob, synchronizerId}
          else error("expected one active contract, found \(length)") end'
}

# --- D1, D2 ---

readonly SINGLETON_ROUTES=("/v1/core-state|:Wormhole.Core.State:CoreState" "/v1/emitter-registry|:Wormhole.Core.State:EmitterRegistry"
  "/v1/replay-root-registry|:Wormhole.Core.State:ReplayRootRegistry")

# compare_singletons_with_ledger <check-id> <name>: each singleton route equals the ACS of sv.
compare_singletons_with_ledger() {
  local check_id="$1" name="$2" route_entry route template_suffix ledger_offset served ledger comparison
  for route_entry in "${SINGLETON_ROUTES[@]}"; do
    IFS='|' read -r route template_suffix <<<"$route_entry"
    ledger_offset="$(instance_ledger_end_of "$name")"
    ledger="$(ledger_singleton_with_blob "$template_suffix")" || { record_check "$check_id" FAIL "$name $route: no single ledger contract"; continue; }
    served="$(service_lookup_at_offset "$name" "$route" "$ledger_offset")" || { record_check "$check_id" FAIL "$name $route: no answer"; continue; }
    comparison="$(jq -cn --argjson served "$served" --argjson ledger "$ledger" --arg route "$route" '{route: $route,
      servedContractId: $served.contractId, ledgerContractId: $ledger.contractId,
      contractIdEqual: ($served.contractId == $ledger.contractId),
      blobEqual: ($served.createdEventBlob == $ledger.createdEventBlob),
      servedTemplateId: $served.templateId, ledgerTemplateId: $ledger.templateId,
      templateIdEqual: ($served.templateId == $ledger.templateId),
      servedSynchronizerId: $served.synchronizerId, ledgerSynchronizerId: $ledger.synchronizerId,
      synchronizerIdEqual: ($served.synchronizerId == $ledger.synchronizerId),
      activeAtOffset: $served.activeAtOffset}')"
    if jq -e '.contractIdEqual and .blobEqual and .templateIdEqual and .synchronizerIdEqual' <<<"$comparison" > /dev/null; then
      record_check "$check_id" PASS "$name $route equals the ACS of sv (contract id, blob, template id, synchronizer id)" "$comparison"
    else
      record_check "$check_id" FAIL "$name $route differs from the ACS of sv" "$comparison"
    fi
  done
}

# --- D3, D4, D5 ---

# claim_replay_root_command <registry-cid> <claimed-roots-node-cid> <consumer> <namespace> <core-state-cid>
# <amulet-fee-allocation-json>
claim_replay_root_command() {
  exercise_command "$REPLAY_ROOT_REGISTRY_TEMPLATE" "$1" ClaimReplayRoot "$(jq -n --arg consumer "$3" --arg gg "$GG_PARTY" \
    --arg namespace "$4" --arg claimedRootsNode "$2" --arg coreState "$5" --argjson feeAllocation "$(jq -c .feeAllocation <<<"$6")" \
    '{consumer: $consumer, namespace: $namespace, payer: $consumer, coreStateCid: $coreState,
      feeAllocation: $feeAllocation, expectedGuardianGovernance: $gg, claimedRootsNodeCid: $claimedRootsNode}')"
}

# served_claim_disclosures <name> <consumer> <namespace> <minimum-offset>: prints {registry, claimedRootsNode, coreState}
# bodies.
served_claim_disclosures() {
  local registry claimed_roots_node core_state
  registry="$(service_lookup_at_offset "$1" /v1/replay-root-registry "$4")" || return 1
  claimed_roots_node="$(service_lookup_at_offset "$1" "$(claimed_roots_node_query_path "$2" "$3")" "$4")" || return 1
  core_state="$(service_lookup_at_offset "$1" /v1/core-state "$4")" || return 1
  jq -cn --argjson registry "$registry" --argjson claimedRootsNode "$claimed_roots_node" --argjson coreState "$core_state" \
    '{registry: $registry, claimedRootsNode: $claimedRootsNode, coreState: $coreState}'
}

# submit_claim_response <validator> <command-id> <consumer> <namespace> <served-claim-json> <amulet-fee-allocation-json>:
# response and HTTP status. The gg contracts come from the service; the fee contracts come from Scan.
submit_claim_response() {
  local served="$5" claim_fee="$6"
  submit_local_response "$1" "$2" "$(json_array "\"$3\"")" \
    "$(claim_replay_root_command "$(jq -r .registry.contractId <<<"$served")" "$(jq -r .claimedRootsNode.contractId <<<"$served")" \
      "$3" "$4" "$(jq -r .coreState.contractId <<<"$served")" "$claim_fee")" \
    "$(merged_disclosures "$(json_array "$(lookup_response_disclosure "$(jq -c .registry <<<"$served")")" \
      "$(lookup_response_disclosure "$(jq -c .claimedRootsNode <<<"$served")")" \
      "$(lookup_response_disclosure "$(jq -c .coreState <<<"$served")")")" "$(jq -c .disclosures <<<"$claim_fee")")"
}

# verify_and_consume_command <core-state-cid> <vaa-hex> <replay-node-cid>
verify_and_consume_command() {
  exercise_command "$CORE_STATE_TEMPLATE" "$1" VerifyAndConsumeVAA "$(jq -n --arg vaa "$2" --arg consumer "$integrator_party" \
    --arg namespace "$replay_namespace" --arg node "$3" \
    '{encodedVAA: {tag: "EncodedVaa", value: $vaa}, consumer: $consumer, namespace: $namespace, replayNodeCid: $node}')"
}

# submit_consume_response <command-id> <vaa-hex> <served-core-state-json> <replay-node-cid>: the integrator signs its
# ReplayNode, thus only the CoreState needs a disclosure.
submit_consume_response() {
  submit_local_response "$SUBMITTING_VALIDATOR" "$1" "$(json_array "\"$integrator_party\"")" \
    "$(verify_and_consume_command "$(jq -r .contractId <<<"$3")" "$2" "$4")" \
    "$(json_array "$(lookup_response_disclosure "$3")")"
}

# integrator_covering_node <digest>: the contract id of the integrator ReplayNode that covers the digest, from the ACS of
# the integrator. The core service does not serve the nodes of a consumer other than guardianGovernance.
integrator_covering_node() {
  covering_replay_node_in_acs "$(active_contracts "$SUBMITTING_VALIDATOR" "$integrator_party" "$REPLAY_NODE_TEMPLATE_SUFFIX")" \
    "$integrator_party" "$replay_namespace" "$1"
}

# record_claimed_pair <consumer> <namespace>: a pair that ClaimReplayRoot recorded in the claimed-roots tree.
record_claimed_pair() {
  printf '%s\t%s\n' "$1" "$2" >> "$claimed_pairs_file"
}

# message_vaa <sequence>: a message VAA of the current guardian set.
message_vaa() {
  suite_vaa -kind message -signing-set-index "$guardian_set_index" -signing-key-indices "$guardian_key_indices" -sequence "$1"
}

# claim_integrator_replay_root: ClaimReplayRoot of (integrator, namespace) with the served registry and claimed-roots
# node only. D3 claimed-roots rows and the first D5 row.
claim_integrator_replay_root() {
  local ledger_offset served ledger_claimed_roots_node response transaction archived_claimed_roots_node claim_fee
  claim_fee="$(amulet_fee_allocation "$SUBMITTING_VALIDATOR" "$integrator_party" "" "$(claim_fee_units)" "disclosure-claim-fee-$run_label")" \
    || { record_check D5 FAIL "no claim fee allocation of the integrator"; return 1; }
  ledger_offset="$(ledger_end_of "$SUBMITTING_VALIDATOR")"
  served="$(served_claim_disclosures sv-main "$integrator_party" "$replay_namespace" "$ledger_offset")" \
    || { record_check D3 FAIL "no served claim disclosures"; return 1; }
  pre_claim_claimed_roots_node="$(jq -c .claimedRootsNode <<<"$served")"
  ledger_claimed_roots_node="$(claimed_roots_node_covering "$integrator_party" "$replay_namespace")"
  if [[ "$(jq -r .claimedRootsNode.contractId <<<"$served")" == "$ledger_claimed_roots_node" ]]; then
    record_check D3 PASS "/v1/claimed-roots-node equals the ledger covering node of claimedRootDigest(integrator, namespace)" \
      "$(jq -cn --arg cid "$ledger_claimed_roots_node" '{contractId: $cid}')"
  else
    record_check D3 FAIL "/v1/claimed-roots-node $(jq -r .claimedRootsNode.contractId <<<"$served"), ledger $ledger_claimed_roots_node"
  fi
  response="$(submit_claim_response "$SUBMITTING_VALIDATOR" "disclosure-claim-$run_label" "$integrator_party" "$replay_namespace" "$served" "$claim_fee")"
  if [[ "$(tail -n 1 <<<"$response")" != 200 ]]; then
    record_check D5 FAIL "ClaimReplayRoot with served blobs: HTTP $(tail -n 1 <<<"$response") $(sed '$d' <<<"$response" | head -c 300)"
    return 1
  fi
  transaction="$(sed '$d' <<<"$response" | jq -c .transaction)"
  record_check D5 PASS "ClaimReplayRoot by the integrator (no stakeholder of the registry and the claimed-roots node) with served blobs only" \
    "$(jq -c '{updateId, offset}' <<<"$transaction")"
  archived_claimed_roots_node="$(archived_replay_node_ids "$transaction" | tr '\n' ' ' | sed 's/ $//')"
  if [[ "$archived_claimed_roots_node" == "$(jq -r .claimedRootsNode.contractId <<<"$served")" ]]; then
    record_check D3 PASS "ClaimReplayRoot consumed the claimed-roots node that the service served"
  else
    record_check D3 FAIL "ClaimReplayRoot archived '$archived_claimed_roots_node', served $(jq -r .claimedRootsNode.contractId <<<"$served")"
  fi
  archived_replay_node_ids "$transaction" >> "$archived_node_ids_file"
  record_claimed_pair "$integrator_party" "$replay_namespace"
  last_core_offset="$(jq -r .offset <<<"$transaction")"
  check_claimed_roots_node_after_claim "$archived_claimed_roots_node"
}

# check_claimed_roots_node_after_claim <archived-node-id>: D4 once the index offset is at the claim offset, the served
# claimed-roots node of the claimed pair is the ledger covering node, not the node that the claim archived.
check_claimed_roots_node_after_claim() {
  local archived_node_id="$1" served served_node_id ledger_node_id
  served="$(service_lookup_at_offset sv-main "$(claimed_roots_node_query_path "$integrator_party" "$replay_namespace")" "$last_core_offset")" \
    || { record_check D4 FAIL "no served claimed-roots node at or past the claim offset $last_core_offset"; return 1; }
  served_node_id="$(jq -r .contractId <<<"$served")"
  ledger_node_id="$(claimed_roots_node_covering "$integrator_party" "$replay_namespace")"
  check_or_record D4 "claimed-roots node served at or past the claim offset $last_core_offset is not the archived node ${archived_node_id:0:16}" \
    test "$served_node_id" != "$archived_node_id"
  check_or_record D4 "claimed-roots node served at or past the claim offset equals the ledger covering node" \
    test "$served_node_id" == "$ledger_node_id"
}

# check_third_party_replay_node_is_not_served <check-id> <name> <digest>: /v1/replay-node for the integrator gives 404 with
# REPLAY_CONSUMER_NOT_SERVED_MESSAGE.
check_third_party_replay_node_is_not_served() {
  local check_id="$1" name="$2" response
  response="$(service_get "$name" "$(replay_node_query_path "$integrator_party" "$replay_namespace" "$3")")"
  write_evidence_json "third-party-replay-node-$name.json" "$(jq -cn --arg status "$(tail -n 1 <<<"$response")" --arg body "$(sed '$d' <<<"$response")" \
    '{httpStatus: $status, body: ($body | fromjson? // $body)}')"
  check_or_record "$check_id" "$name: /v1/replay-node for the integrator gives 404 \"$REPLAY_CONSUMER_NOT_SERVED_MESSAGE\"" \
    check_replay_consumer_not_served_response "$response"
}

# consume_until_split: VerifyAndConsumeVAA MAX_CONSUMES times with the served CoreState and the covering node from the ACS
# of the integrator.
consume_until_split() {
  local consume_number vaa digest replay_node_id served_core_state response transaction created_count rejected_consumes=0
  for ((consume_number = 1; consume_number <= MAX_CONSUMES; consume_number++)); do
    vaa="$(message_vaa "$((run_label * 1000 + consume_number))")"
    digest="$(jq -er .digestHex <<<"$vaa")"
    if (( consume_number == 1 )); then
      check_third_party_replay_node_is_not_served D10 sv-main "$digest"
    fi
    served_core_state="$(service_lookup_at_offset sv-main /v1/core-state "$last_core_offset")" \
      || { record_check D5 FAIL "consume $consume_number: no served CoreState"; return 1; }
    replay_node_id="$(integrator_covering_node "$digest")" \
      || { record_check D5 FAIL "consume $consume_number: the integrator ACS has no single covering node"; return 1; }
    response="$(submit_consume_response "disclosure-consume-$run_label-$consume_number" "$(jq -r .vaaHex <<<"$vaa")" \
      "$served_core_state" "$replay_node_id")"
    if [[ "$(tail -n 1 <<<"$response")" != 200 ]]; then
      rejected_consumes=$((rejected_consumes + 1))
      echo "consume $consume_number rejected: $(sed '$d' <<<"$response" | head -c 400)" >&2
      break
    fi
    transaction="$(sed '$d' <<<"$response" | jq -c .transaction)"
    last_core_offset="$(jq -r .offset <<<"$transaction")"
    printf '%s\n' "$digest" >> "$consumed_digests_file"
    created_count="$(created_replay_node_count_in "$transaction" "$replay_namespace")"
    if (( created_count == 16 )); then
      split_offset="$last_core_offset"
      echo "consume $consume_number split the integrator root into 16 nodes at offset $split_offset"
    fi
    (( consume_number % 16 == 0 )) && echo "consumed $consume_number digests; last offset $last_core_offset"
  done
  write_evidence_json consume-flood.json "$(jq -cn --argjson consumes "$(wc -l < "$consumed_digests_file" | tr -d ' ')" \
    --argjson rejected "$rejected_consumes" --arg splitOffset "${split_offset:-}" --argjson threshold "$REPLAY_SPLIT_THRESHOLD" \
    '{consumedDigests: $consumes, splitThreshold: $threshold, rejectedConsumes: $rejected, splitOffset: $splitOffset}')"
  check_or_record D5 "each of $MAX_CONSUMES VerifyAndConsumeVAA submissions with the served CoreState commits" \
    test "$rejected_consumes" -eq 0
  check_or_record D5 "the integrator trie split: more than $REPLAY_SPLIT_THRESHOLD digests in one namespace" test -n "${split_offset:-}"
}

# compare_claimed_roots_nodes <check-id> <name>: for each claimed pair, the served claimed-roots node equals the ledger
# covering node and is active. Writes claimed-roots-nodes-<name>.json.
compare_claimed_roots_nodes() {
  local check_id="$1" name="$2" ledger_offset consumer namespace served ledger_node rows_file mismatches archived_rows
  rows_file="$gg_work_dir/claimed-roots-rows-$name.jsonl"
  : > "$rows_file"
  ledger_offset="$(instance_ledger_end_of "$name")"
  while IFS=$'\t' read -r consumer namespace; do
    served="$(service_lookup_at_offset "$name" "$(claimed_roots_node_query_path "$consumer" "$namespace")" "$ledger_offset")" \
      || served='{"contractId": "none"}'
    ledger_node="$(claimed_roots_node_covering "$consumer" "$namespace" 2>&1)" || true
    jq -cn --arg consumer "$consumer" --arg namespace "$namespace" --arg served "$(jq -r .contractId <<<"$served")" --arg ledger "$ledger_node" \
      --argjson archived "$(grep -qxF "$(jq -r .contractId <<<"$served")" "$archived_node_ids_file" && echo true || echo false)" \
      '{consumer: $consumer, namespace: $namespace, servedNode: $served, ledgerNode: $ledger, equal: ($served == $ledger),
        servedNodeIsArchived: $archived}' >> "$rows_file"
  done < "$claimed_pairs_file"
  mismatches="$(jq -s '[.[] | select(.equal | not)] | length' "$rows_file")"
  archived_rows="$(jq -s '[.[] | select(.servedNodeIsArchived)] | length' "$rows_file")"
  write_evidence_json "claimed-roots-nodes-$name.json" "$(jq -sc --argjson offset "$ledger_offset" '{ledgerOffset: $offset, rows: .}' "$rows_file")"
  check_or_record "$check_id" "$name: $(wc -l < "$rows_file" | tr -d ' ') claimed pairs, served claimed-roots node equals the ledger ($mismatches mismatches)" \
    test "$mismatches" -eq 0
  check_or_record D4 "$name: no served claimed-roots node is archived ($archived_rows rows)" test "$archived_rows" -eq 0
}

# check_claim_from_app_user: a party on app-user that only reads served blobs claims a root, and a
# claim with the claimed-roots node served before the integrator claim fails.
check_claim_from_app_user() {
  local claimant_party served response stale_served claim_fee
  claimant_party="$(allocate_local_party app-user "DisclosureClaimant-$run_label")"
  # The stale claim fails, so its allocation stays active for the next claim.
  claim_fee="$(amulet_fee_allocation app-user "$claimant_party" "" "$(claim_fee_units)" "disclosure-claim-app-user-fee-$run_label")" \
    || { record_check D5 FAIL "no claim fee allocation of the app-user claimant"; return 1; }
  served="$(served_claim_disclosures sv-main "$claimant_party" "$replay_namespace" "$last_core_offset")" \
    || { record_check D5 FAIL "no served claim disclosures for the app-user claimant"; return 1; }
  stale_served="$(jq -c --argjson stale "$pre_claim_claimed_roots_node" '.claimedRootsNode = $stale' <<<"$served")"
  response="$(submit_claim_response app-user "disclosure-claim-stale-$run_label" "$claimant_party" "$replay_namespace-stale" "$stale_served" "$claim_fee")"
  write_evidence_json stale-claimed-roots-node-response.json "$(jq -cn --arg status "$(tail -n 1 <<<"$response")" --arg body "$(sed '$d' <<<"$response")" \
    '{httpStatus: $status, body: ($body | fromjson? // $body)}')"
  if classify_submit_response "$response" "$INACTIVE_CONTRACT_ERROR"; then
    record_check D5 PASS "ClaimReplayRoot on app-user with the claimed-roots node served before an earlier claim: $INACTIVE_CONTRACT_ERROR"
  else
    record_check D5 FAIL "stale claimed-roots node on app-user: HTTP $(tail -n 1 <<<"$response") $(sed '$d' <<<"$response" | head -c 300)"
  fi
  served="$(served_claim_disclosures sv-main "$claimant_party" "$replay_namespace" "$last_core_offset")" || return 1
  response="$(submit_claim_response app-user "disclosure-claim-app-user-$run_label" "$claimant_party" "$replay_namespace" "$served" "$claim_fee")"
  if [[ "$(tail -n 1 <<<"$response")" == 200 ]]; then
    record_check D5 PASS "ClaimReplayRoot on app-user by $claimant_party, no stakeholder of the registry or the claimed-roots node, with served blobs only"
    archived_replay_node_ids "$(sed '$d' <<<"$response" | jq -c .transaction)" >> "$archived_node_ids_file"
    record_claimed_pair "$claimant_party" "$replay_namespace"
  else
    record_check D5 FAIL "ClaimReplayRoot on app-user with served blobs: HTTP $(tail -n 1 <<<"$response") $(sed '$d' <<<"$response" | head -c 300)"
  fi
}

# --- D11 ---

# core_governance_trie_node_count: the live nodes of the core governance trie of guardianGovernance on sv.
core_governance_trie_node_count() {
  active_contracts "$CORE_ROLE_VALIDATOR" "$GG_PARTY" "$GUARDIAN_GOVERNANCE_REPLAY_NODE_TEMPLATE_SUFFIX" \
    | jq -er --arg gg "$GG_PARTY" --arg namespace "$CORE_GOVERNANCE_REPLAY_NAMESPACE" \
      '[.[] | select(.createArgument.guardianGovernance == $gg and .createArgument.namespace == $namespace)] | length'
}

# current_message_fee: the messageFee of the CoreState of guardianGovernance on sv.
current_message_fee() {
  active_contracts "$CORE_ROLE_VALIDATOR" "$GG_PARTY" :Wormhole.Core.State:CoreState \
    | jq -er --arg gg "$GG_PARTY" '[.[] | select(.createArgument.guardianGovernance == $gg)]
        | if length == 1 then .[0].createArgument.messageFee else error("expected one CoreState, found \(length)") end'
}

# submit_served_governance_relay_response <command-id> <vaa-hex> <served-core-state-json> <served-governance-node-json>:
# SubmitGovernanceVAA by GovernanceRelayer with served blobs only. Prints the response, then the HTTP status.
submit_served_governance_relay_response() {
  local command
  command="$(relay_governance_vaa_command "$(jq -r .contractId <<<"$3")" "$GOVERNANCE_RELAYER_PARTY" "$2" \
    "$(jq -r .contractId <<<"$4")")" || return 1
  submit_local_response "$CORE_ROLE_VALIDATOR" "$1" "$(json_array "\"$GOVERNANCE_RELAYER_PARTY\"")" "$command" \
    "$(json_array "$(lookup_response_disclosure "$3")" "$(lookup_response_disclosure "$4")")"
}

# relay_governance_until_split: D11. SetMessageFee VAAs with the current fee, relayed with the CoreState and the covering
# core governance node that sv-main serves, until the trie root splits, then CONSUMES_AFTER_SPLIT more.
relay_governance_until_split() {
  local relay_number message_fee vaa digest served_core_state served_node served_node_id ledger_node_id response transaction
  local split_offset="" split_root_id="" relays_after_split=0 mismatches=0 rejected_relays=0 node_count
  if [[ "$SUBMITTING_VALIDATOR" != "$CORE_ROLE_VALIDATOR" ]]; then
    record_check D11 NOT_TESTED "sv-main reads $SUBMITTING_VALIDATOR; GovernanceRelayer submits on $CORE_ROLE_VALIDATOR"
    return 0
  fi
  node_count="$(core_governance_trie_node_count)" || { record_check D11 FAIL "no core governance trie nodes on sv"; return 1; }
  if (( node_count != 1 )); then
    record_check D11 NOT_TESTED "the core governance trie has $node_count nodes, expected 1 (no split yet); reset LocalNet"
    return 0
  fi
  message_fee="$(current_message_fee)" || { record_check D11 FAIL "no single CoreState on sv"; return 1; }
  for ((relay_number = 1; relay_number <= MAX_CONSUMES; relay_number++)); do
    # SetMessageFee needs a VAA timestamp above the last fee change; the timestamp has one-second resolution.
    sleep 1
    vaa="$(suite_vaa -kind set-message-fee -fee "$message_fee" -signing-set-index "$guardian_set_index" \
      -signing-key-indices "$guardian_key_indices" -sequence "$((run_label * 1000 + relay_number))")"
    digest="$(jq -er .digestHex <<<"$vaa")"
    served_core_state="$(service_lookup_at_offset sv-main /v1/core-state "$last_core_offset")" \
      || { record_check D11 FAIL "relay $relay_number: no served CoreState"; return 1; }
    served_node="$(service_lookup_at_offset sv-main \
      "$(replay_node_query_path "$GG_PARTY" "$CORE_GOVERNANCE_REPLAY_NAMESPACE" "$digest")" "$last_core_offset")" \
      || { record_check D11 FAIL "relay $relay_number: no served core governance node"; return 1; }
    served_node_id="$(jq -r .contractId <<<"$served_node")"
    ledger_node_id="$(core_governance_node_id "$CORE_ROLE_VALIDATOR" "$digest")" \
      || { record_check D11 FAIL "relay $relay_number: the ledger has no single covering core governance node"; return 1; }
    if [[ "$served_node_id" != "$ledger_node_id" || "$served_node_id" == "$split_root_id" ]]; then
      mismatches=$((mismatches + 1))
      echo "relay $relay_number: served node $served_node_id, ledger node $ledger_node_id, split root ${split_root_id:-none}" >&2
    fi
    response="$(submit_served_governance_relay_response "disclosure-governance-$run_label-$relay_number" \
      "$(jq -r .vaaHex <<<"$vaa")" "$served_core_state" "$served_node")"
    if [[ "$(tail -n 1 <<<"$response")" != 200 ]]; then
      rejected_relays=$((rejected_relays + 1))
      echo "relay $relay_number rejected: $(sed '$d' <<<"$response" | head -c 400)" >&2
      break
    fi
    transaction="$(sed '$d' <<<"$response" | jq -c .transaction)"
    last_core_offset="$(jq -r .offset <<<"$transaction")"
    if [[ -n "$split_offset" ]]; then
      relays_after_split=$((relays_after_split + 1))
      (( relays_after_split == CONSUMES_AFTER_SPLIT )) && break
    elif (( $(created_replay_node_count_in "$transaction" "$CORE_GOVERNANCE_REPLAY_NAMESPACE") == 16 )); then
      split_offset="$last_core_offset"
      split_root_id="$served_node_id"
      echo "relay $relay_number split the core governance root into 16 nodes at offset $split_offset"
    fi
  done
  write_evidence_json governance-split.json "$(jq -cn --argjson relays "$relay_number" --argjson rejected "$rejected_relays" \
    --arg splitOffset "$split_offset" --arg splitRoot "$split_root_id" --argjson relaysAfterSplit "$relays_after_split" \
    --argjson mismatches "$mismatches" \
    '{relays: $relays, rejectedRelays: $rejected, splitOffset: $splitOffset, splitRootId: $splitRoot,
      relaysAfterSplit: $relaysAfterSplit, servedNodeMismatches: $mismatches}')"
  check_or_record D11 "each SubmitGovernanceVAA with the served CoreState and covering core governance node commits" \
    test "$rejected_relays" -eq 0
  check_or_record D11 "the core governance trie of guardianGovernance split" test -n "$split_offset"
  check_or_record D11 "$CONSUMES_AFTER_SPLIT relays after the split" test "$relays_after_split" -eq "$CONSUMES_AFTER_SPLIT"
  check_or_record D11 "the served covering node equals the ledger covering node at each relay, and is not the split root after the split ($mismatches mismatches)" \
    test "$mismatches" -eq 0
}

# --- D7 ---

# measure_idle_lag <name>: samples /v1/readyz and the lag gauges each IDLE_LAG_SAMPLE_SECONDS for IDLE_LAG_SECONDS. The suite
# submits no transaction meanwhile; the LocalNet background traffic of other parties moves the ledger end.
measure_idle_lag() {
  local name="$1" samples_file sample_count summary metrics_text readiness started_seconds
  samples_file="$SUITE_EVIDENCE_DIR/idle-lag-samples-$name.jsonl"
  : > "$samples_file"
  started_seconds="$(date +%s)"
  for ((sample_count = 0; sample_count < IDLE_LAG_SECONDS / IDLE_LAG_SAMPLE_SECONDS; sample_count++)); do
    sleep "$IDLE_LAG_SAMPLE_SECONDS"
    readiness="$(service_readyz "$name")"
    metrics_text="$(service_metrics "$name")" || metrics_text=""
    jq -cn --argjson readiness "$readiness" --argjson elapsed "$(( $(date +%s) - started_seconds ))" \
      --argjson lagSeconds "$(awk '$1 == "wormhole_canton_disclosure_ledger_lag_seconds" {print $2}' <<<"$metrics_text" | head -n 1 | grep -E '^[0-9.e+-]+$' || echo -1)" \
      --argjson lagOffsets "$(prometheus_metric_sum "$metrics_text" wormhole_canton_disclosure_ledger_lag_offsets)" \
      --argjson indexOffset "$(prometheus_metric_sum "$metrics_text" wormhole_canton_disclosure_index_offset)" \
      '{elapsedSeconds: $elapsed, readyzHttpStatus: $readiness.httpStatus, readyzStatus: $readiness.status,
        lagSeconds: $lagSeconds, lagOffsets: $lagOffsets, indexOffset: $indexOffset}' >> "$samples_file"
  done
  summary="$(ledger_lag_summary "$(cat "$samples_file")" | jq -c --argjson first "$(head -n 1 "$samples_file")" \
    --argjson last "$(tail -n 1 "$samples_file")" --argjson seconds "$IDLE_LAG_SECONDS" \
    '. + {measuredSeconds: $seconds, indexOffsetAdvance: ($last.indexOffset - $first.indexOffset)}')"
  write_evidence_json "idle-lag-$name.json" "$summary"
  echo "idle lag $name: $summary"
  summary="$(jq -c --slurpfile samples "$samples_file" '. + {minLagSeconds: ([$samples[].lagSeconds] | min)}' <<<"$summary")"
  check_or_record D7 "$name: the lag gauge is present at each sample and the index offset advanced $(jq -r .indexOffsetAdvance <<<"$summary") offsets by checkpoints" \
    check_json_matches '.minLagSeconds >= 0 and .indexOffsetAdvance > 0' "$summary"
  if check_idle_lag_summary "$summary" $((IDLE_LAG_SECONDS / IDLE_LAG_SAMPLE_SECONDS)) "$LEDGER_LAG_BOUND_SECONDS"; then
    record_check D7 PASS "$name: ${IDLE_LAG_SECONDS}s without core traffic, /v1/readyz 200 at each sample, largest lag $(jq -r .maxLagSeconds <<<"$summary")s below ${LEDGER_LAG_BOUND_SECONDS}s" "$summary"
  else
    record_check D7 FAIL "$name: idle lag samples $(jq -c . <<<"$summary")" "$summary"
  fi
}

# resnapshot_metrics_json <name>: the resnapshot and rebuild counters, and the resnapshot log counts of the instance.
resnapshot_metrics_json() {
  local name="$1" metrics_text log_file
  metrics_text="$(service_metrics "$name")" || metrics_text=""
  log_file="$(service_log_of "$name")"
  jq -cn \
    --argjson missing "$(prometheus_metric_sum "$metrics_text" wormhole_canton_disclosure_resnapshot_differences_total 'kind="missing_from_index"')" \
    --argjson stale "$(prometheus_metric_sum "$metrics_text" wormhole_canton_disclosure_resnapshot_differences_total 'kind="stale_in_index"')" \
    --argjson contentMismatch "$(prometheus_metric_sum "$metrics_text" wormhole_canton_disclosure_resnapshot_differences_total 'kind="content_mismatch"')" \
    --argjson resnapshotFailures "$(prometheus_metric_sum "$metrics_text" wormhole_canton_disclosure_resnapshot_failures_total)" \
    --argjson rebuilds "$(prometheus_metric_sum "$metrics_text" wormhole_canton_disclosure_index_rebuilds_total)" \
    --argjson resnapshotRebuilds "$(prometheus_metric_sum "$metrics_text" wormhole_canton_disclosure_index_rebuilds_total 'reason="resnapshot_difference"')" \
    --argjson reconnects "$(prometheus_metric_sum "$metrics_text" wormhole_canton_disclosure_stream_reconnects_total)" \
    --argjson ignoredUnknownArchives "$(prometheus_metric_sum "$metrics_text" wormhole_canton_disclosure_index_ignored_unknown_archives)" \
    --argjson matchLogs "$(grep -c 'resnapshot matches the index' "$log_file" || true)" \
    --argjson differenceLogs "$(grep -c 'resnapshot differs from the index' "$log_file" || true)" \
    --argjson rebuildLogs "$(grep -c 'rebuilding the core disclosure index' "$log_file" || true)" \
    '{differences: {missingFromIndex: $missing, staleInIndex: $stale, contentMismatch: $contentMismatch},
      resnapshotFailures: $resnapshotFailures, rebuilds: $rebuilds, resnapshotRebuilds: $resnapshotRebuilds, streamReconnects: $reconnects,
      ignoredUnknownArchives: $ignoredUnknownArchives, resnapshotMatchLogs: $matchLogs, resnapshotDifferenceLogs: $differenceLogs,
      rebuildLogs: $rebuildLogs}'
}

check_resnapshots_match() {
  local name="$1" metrics
  metrics="$(resnapshot_metrics_json "$name")"
  write_evidence_json "resnapshot-$name.json" "$metrics"
  if jq -e '.resnapshotMatchLogs >= 2 and .differences.missingFromIndex == 0 and .differences.staleInIndex == 0
      and .differences.contentMismatch == 0 and .resnapshotFailures == 0 and .rebuilds == 0' <<<"$metrics" > /dev/null; then
    record_check D7 PASS "$name: $(jq -r .resnapshotMatchLogs <<<"$metrics") resnapshots match the index, no difference, no rebuild" "$metrics"
  else
    record_check D7 FAIL "$name: resnapshot metrics $(jq -c . <<<"$metrics")" "$metrics"
  fi
}

# check_core_package_count: D7 package-upgrade row. Needs a second approved core package.
check_core_package_count() {
  local approved_count served_packages
  approved_count="$(jq -er 'length' "$APPROVED_CORE_PACKAGES_FILE")"
  served_packages="$(for route_entry in "${SINGLETON_ROUTES[@]}"; do
      service_lookup_at_offset sv-main "${route_entry%%|*}" 0 | jq -r '.templateId | split(":")[0]'
    done | sort -u | jq -Rsc 'split("\n") | map(select(length > 0))')"
  if (( approved_count < 2 )); then
    record_check D7 NOT_TESTED "package upgrade: the approved list has $approved_count core package; served template package ids $served_packages" \
      "$(jq -cn --argjson approved "$(cat "$APPROVED_CORE_PACKAGES_FILE")" --argjson served "$served_packages" '{approvedCorePackages: $approved, servedTemplatePackageIds: $served}')"
  else
    record_check D7 NOT_TESTED "package upgrade: $approved_count approved core packages; the suite has no upgrade step"
  fi
}

# measure_replay_node_blob_sizes: createdEventBlob bytes of each active GuardianGovernanceReplayNode on sv, with the
# size of its consumed set. Writes replay-node-blob-sizes.json. The intercept of the least-squares line is the fixed
# bytes per node.
measure_replay_node_blob_sizes() {
  local rows_file node_events summary
  rows_file="$gg_work_dir/replay-node-blob-sizes.jsonl"
  : > "$rows_file"
  node_events="$(active_contracts_with_blobs "$SUBMITTING_VALIDATOR" "$GG_PARTY" "$GUARDIAN_GOVERNANCE_REPLAY_NODE_TEMPLATE_SUFFIX" \
    | jq -c --arg gg "$GG_PARTY" '[.[] | select(.createArgument.guardianGovernance == $gg)]')"
  while IFS=$'\t' read -r consumed_count namespace blob; do
    jq -cn --argjson consumed "$consumed_count" --arg namespace "$namespace" \
      --argjson bytes "$(printf '%s' "$blob" | base64 -d | wc -c | tr -d ' ')" \
      '{consumedCount: $consumed, namespaceBytes: ($namespace | utf8bytelength), blobBytes: $bytes}' >> "$rows_file"
  done < <(jq -r '.[] | [(.createArgument.consumed | if type == "object" then (.map | length) else length end),
    .createArgument.namespace, .createdEventBlob] | @tsv' <<<"$node_events")
  summary="$(jq -sc '(map(.blobBytes) | sort) as $sizes | (length) as $count
    | (map(.consumedCount) | add / $count) as $meanConsumed | (map(.blobBytes) | add / $count) as $meanBytes
    | (map((.consumedCount - $meanConsumed) * (.consumedCount - $meanConsumed)) | add) as $consumedVariance
    | (if $consumedVariance > 0 then (map((.consumedCount - $meanConsumed) * (.blobBytes - $meanBytes)) | add) / $consumedVariance else null end) as $slope
    | {nodeCount: $count, minBlobBytes: $sizes[0], medianBlobBytes: $sizes[($count / 2 | floor)], maxBlobBytes: $sizes[-1],
       bytesPerConsumedDigest: $slope, fixedBytesPerNode: (if $slope == null then null else $meanBytes - $slope * $meanConsumed end),
       rows: .}' "$rows_file")"
  write_evidence_json replay-node-blob-sizes.json "$summary"
  record_check D7 OBSERVED "GuardianGovernanceReplayNode createdEventBlob bytes: $(jq -c 'del(.rows)' <<<"$summary")" "$(jq -c 'del(.rows)' <<<"$summary")"
}

# --- D8, D9 ---

# capture_answers <name>: the contract ids of each singleton route and of the claimed-roots node of each claimed pair.
capture_answers() {
  local name="$1" route_entry consumer namespace minimum_offset path
  minimum_offset="$(instance_ledger_end_of "$name")"
  {
    for route_entry in "${SINGLETON_ROUTES[@]}"; do
      printf '%s %s\n' "${route_entry%%|*}" "$(service_lookup_at_offset "$name" "${route_entry%%|*}" "$minimum_offset" | jq -r .contractId)"
    done
    while IFS=$'\t' read -r consumer namespace; do
      path="$(claimed_roots_node_query_path "$consumer" "$namespace")"
      printf '%s %s\n' "$path" "$(service_lookup_at_offset "$name" "$path" "$minimum_offset" | jq -r .contractId)"
    done < "$claimed_pairs_file"
  }
}

check_restart_serves_same_answers() {
  local answers_before answers_after
  answers_before="$(capture_answers sv-main)"
  stop_service_instance sv-main
  start_service_instance sv-main 0 "$SUBMITTING_VALIDATOR"
  await_service_ready sv-main D8 || return 1
  answers_after="$(capture_answers sv-main)"
  printf '%s\n' "$answers_before" > "$SUITE_EVIDENCE_DIR/answers-before-restart.txt"
  printf '%s\n' "$answers_after" > "$SUITE_EVIDENCE_DIR/answers-after-restart.txt"
  check_or_record D8 "each answer before the restart has a contract id" check_answers_have_contract_ids "$answers_before"
  check_or_record D8 "each answer after the restart has a contract id" check_answers_have_contract_ids "$answers_after"
  check_or_record D8 "after a restart the service serves the same $(wc -l <<<"$answers_after" | tr -d ' ') answers" \
    test "$answers_before" == "$answers_after"
}

# check_small_byte_cap: a cap that holds exactly the three singletons plus one entry overhead. The replay node budget is
# 90 % of the cap, thus the index skips each claimed-roots node.
check_small_byte_cap() {
  local singleton_bytes=0 route_entry blob_bytes byte_cap readiness response
  for route_entry in "${SINGLETON_ROUTES[@]}"; do
    blob_bytes="$(service_lookup_at_offset sv-main "${route_entry%%|*}" 0 | jq -r .createdEventBlob | base64 -d | wc -c | tr -d ' ')"
    singleton_bytes=$((singleton_bytes + blob_bytes + INDEX_ENTRY_OVERHEAD_BYTES))
  done
  byte_cap=$((singleton_bytes + INDEX_ENTRY_OVERHEAD_BYTES))
  start_service_instance byte-cap 1 "$SUBMITTING_VALIDATOR" --indexByteCapBytes "$byte_cap"
  await_service_ready byte-cap D9 || return 1
  readiness="$(service_readyz byte-cap)"
  check_or_record D9 "byte cap $byte_cap: /v1/readyz $(jq -c . <<<"$readiness"), expected 200 ready_byte_cap_reached" \
    check_json_matches '.httpStatus == 200 and .status == "ready_byte_cap_reached"' "$readiness"
  response="$(service_get byte-cap /v1/core-state)"
  check_or_record D9 "byte cap: /v1/core-state HTTP $(tail -n 1 <<<"$response")" test "$(tail -n 1 <<<"$response")" == 200
  response="$(service_get byte-cap "$(claimed_roots_node_query_path "$integrator_party" "$replay_namespace")")"
  check_or_record D9 "byte cap: /v1/claimed-roots-node HTTP $(tail -n 1 <<<"$response"), expected 503 after the skip of the claimed-roots nodes" \
    test "$(tail -n 1 <<<"$response")" == 503
  check_third_party_replay_node_is_not_served D10 byte-cap "$(head -n 1 "$consumed_digests_file")"
  stop_service_instance byte-cap
}

# --- subcommands ---

write_check_context() {
  jq -cn --arg integrator "$integrator_party" --arg namespace "$replay_namespace" --arg setIndex "$guardian_set_index" \
    --arg keyIndices "$guardian_key_indices" --arg runLabel "$run_label" \
    --rawfile digests "$consumed_digests_file" --rawfile archived "$archived_node_ids_file" --rawfile claimedPairs "$claimed_pairs_file" \
    '{integratorParty: $integrator, replayNamespace: $namespace, guardianSetIndex: $setIndex, guardianKeyIndices: $keyIndices,
      runLabel: $runLabel, consumedDigests: ($digests | split("\n") | map(select(length > 0))),
      archivedNodeIds: ($archived | split("\n") | map(select(length > 0))),
      claimedPairs: ($claimedPairs | split("\n") | map(select(length > 0)))}' > "$SUITE_CONTEXT_FILE"
}

read_check_context() {
  [[ -f "$SUITE_CONTEXT_FILE" ]] || fail "missing $SUITE_CONTEXT_FILE; run disclosure_service_check.sh check first"
  integrator_party="$(jq -er .integratorParty "$SUITE_CONTEXT_FILE")"
  replay_namespace="$(jq -er .replayNamespace "$SUITE_CONTEXT_FILE")"
  guardian_set_index="$(jq -er .guardianSetIndex "$SUITE_CONTEXT_FILE")"
  guardian_key_indices="$(jq -er .guardianKeyIndices "$SUITE_CONTEXT_FILE")"
  jq -r '.consumedDigests[]' "$SUITE_CONTEXT_FILE" > "$consumed_digests_file"
  jq -r '.archivedNodeIds[]' "$SUITE_CONTEXT_FILE" > "$archived_node_ids_file"
  jq -r '.claimedPairs[]' "$SUITE_CONTEXT_FILE" > "$claimed_pairs_file"
}

report_summary() {
  local subcommand_name="$1"
  jq -sc 'group_by(.check) | map({check: .[0].check, outcomes: (group_by(.outcome) | map({(.[0].outcome): length}) | add)})' \
    "$SUITE_RESULTS_FILE" > "$SUITE_EVIDENCE_DIR/summary.json"
  echo "== summary ($SUITE_EVIDENCE_DIR)"
  jq -r '.[] | "\(.check) \(.outcomes | to_entries | map("\(.key)=\(.value)") | join(" "))"' "$SUITE_EVIDENCE_DIR/summary.json"
  echo "disclosure_service_check.sh $subcommand_name: $check_passes passed, $check_failures failed"
  if (( check_failures > 0 )); then
    echo "disclosure_service_check.sh $subcommand_name: FAIL" >&2
    exit 1
  fi
  echo "disclosure_service_check.sh $subcommand_name: PASS"
}

prepare_run() {
  mkdir -p "$SUITE_EVIDENCE_DIR"
  : > "$SUITE_RESULTS_FILE"
  trap cleanup_suite EXIT
  stop_leftover_service_instances
  consumed_digests_file="$gg_work_dir/consumed-digests.txt"
  archived_node_ids_file="$gg_work_dir/archived-node-ids.txt"
  claimed_pairs_file="$gg_work_dir/claimed-pairs.tsv"
  : > "$consumed_digests_file"
  : > "$archived_node_ids_file"
  : > "$claimed_pairs_file"
  run_label="$(date +%s)"
  last_core_offset=0
  echo "evidence $SUITE_EVIDENCE_DIR"
  build_suite_binaries
}

run_check() {
  guardian_key_indices="${1:-1}"
  [[ "$guardian_key_indices" =~ ^[0-9]+(,[0-9]+)*$ ]] || fail "key indices must be comma-separated integers: $guardian_key_indices"
  prepare_run
  guardian_set_index="$(active_contracts "$SUBMITTING_VALIDATOR" "$GG_PARTY" :Wormhole.Core.State:CoreState \
    | jq -er --arg gg "$GG_PARTY" '[.[] | select(.createArgument.guardianGovernance == $gg)]
        | if length == 1 then .[0].createArgument.guardianSetIndex else error("expected one CoreState, found \(length)") end')"
  integrator_party="$(allocate_local_party "$SUBMITTING_VALIDATOR" "DisclosureIntegrator-$run_label")"
  replay_namespace="disclosure-service-$run_label"
  echo "integrator $integrator_party, namespace $replay_namespace, guardian set $guardian_set_index keys $guardian_key_indices"

  echo "== D1. Bootstrap against $SUBMITTING_VALIDATOR as guardianGovernance"
  start_auth_proxy "$SUBMITTING_VALIDATOR"
  start_auth_proxy app-user
  start_service_instance sv-main 0 "$SUBMITTING_VALIDATOR"
  await_service_ready sv-main D1 || report_summary check

  echo "== D2. Singletons equal the ledger"
  compare_singletons_with_ledger D2 sv-main

  echo "== D3, D4, D5, D10. Claim, consume until a split, compare claimed-roots nodes"
  claim_integrator_replay_root || report_summary check
  consume_until_split || true
  write_check_context
  check_claim_from_app_user || true
  compare_claimed_roots_nodes D3 sv-main
  write_check_context

  echo "== D11. Served core governance nodes across a split of the core governance trie"
  relay_governance_until_split || true

  echo "== D7. Idle ledger lag for ${IDLE_LAG_SECONDS}s, resnapshots, core packages"
  measure_idle_lag sv-main
  check_resnapshots_match sv-main
  check_core_package_count
  measure_replay_node_blob_sizes

  echo "== D8. Restart"
  check_restart_serves_same_answers || true

  echo "== D9. Small byte cap"
  check_small_byte_cap || true

  echo "== D2 and D3 after the restart, on app-user"
  start_service_instance app-user-main 2 app-user
  await_service_ready app-user-main D1 || true
  compare_singletons_with_ledger D2 app-user-main
  compare_claimed_roots_nodes D3 app-user-main
  report_summary check
}

# hosting_answers_match_ledger <name>: singletons and claimed-roots nodes of the context pairs equal the ledger of sv.
hosting_answers_match_ledger() {
  local name="$1" route_entry served ledger consumer namespace ledger_offset mismatches=0
  ledger_offset="$(ledger_end_of "$SUBMITTING_VALIDATOR")"
  for route_entry in "${SINGLETON_ROUTES[@]}"; do
    served="$(service_get "$name" "${route_entry%%|*}" | sed '$d' | jq -r '.contractId // "none"' 2> /dev/null || echo none)"
    ledger="$(ledger_singleton_with_blob "${route_entry##*|}" | jq -r .contractId)"
    [[ "$served" == "$ledger" ]] || { mismatches=$((mismatches + 1)); echo "$name ${route_entry%%|*}: served $served, ledger $ledger" >&2; }
  done
  while IFS=$'\t' read -r consumer namespace; do
    served="$(service_get "$name" "$(claimed_roots_node_query_path "$consumer" "$namespace")" | sed '$d' | jq -r '.contractId // "none"' 2> /dev/null || echo none)"
    ledger="$(claimed_roots_node_covering "$consumer" "$namespace")"
    [[ "$served" == "$ledger" ]] || mismatches=$((mismatches + 1))
  done < "$claimed_pairs_file"
  echo "$name: $mismatches answers differ from the ledger of sv at offset $ledger_offset" >&2
  [[ "$mismatches" -eq 0 ]]
}

# record_hosting_outcome <name> <requirement>: requirement is consistent or safe (check_hosting_change_outcome).
record_hosting_outcome() {
  local name="$1" requirement="$2" readiness metrics answers_match=false outcome detail
  readiness="$(service_readyz "$name")"
  metrics="$(resnapshot_metrics_json "$name")"
  hosting_answers_match_ledger "$name" && answers_match=true
  outcome="$(hosting_change_outcome "$(jq -r .httpStatus <<<"$readiness")" "$answers_match" \
    "$(jq -r .resnapshotRebuilds <<<"$metrics")" "$(jq -r '.differences.missingFromIndex + .differences.staleInIndex' <<<"$metrics")")"
  detail="$(jq -cn --arg outcome "$outcome" --arg validator "${SERVICE_VALIDATOR_OF[$name]}" --argjson readiness "$readiness" \
    --argjson metrics "$metrics" --argjson answersMatch "$answers_match" \
    '{outcome: $outcome, validator: $validator, readiness: $readiness, answersMatchLedger: $answersMatch, resnapshot: $metrics}')"
  write_evidence_json "hosting-change-$name.json" "$detail"
  if check_hosting_change_outcome "$outcome" "$requirement"; then
    record_check D6 PASS "$name on ${SERVICE_VALIDATOR_OF[$name]}: $outcome, required $requirement (readyz $(jq -c . <<<"$readiness"))" "$detail"
  else
    record_check D6 FAIL "$name on ${SERVICE_VALIDATOR_OF[$name]}: $outcome, required $requirement" "$detail"
  fi
}

# consume_after_hosting_change: core traffic after the change, with the CoreState blob from the sv instance.
consume_after_hosting_change() {
  local consume_number vaa replay_node_id served_core_state response
  last_core_offset="$(ledger_end_of "$SUBMITTING_VALIDATOR")"
  for ((consume_number = 1; consume_number <= HOSTING_CONSUMES_AFTER_CHANGE; consume_number++)); do
    vaa="$(message_vaa "$((run_label * 1000 + consume_number))")"
    replay_node_id="$(integrator_covering_node "$(jq -r .digestHex <<<"$vaa")")" || return 1
    served_core_state="$(service_lookup_at_offset hosting-sv /v1/core-state "$last_core_offset")" || return 1
    response="$(submit_consume_response "disclosure-hosting-consume-$run_label-$consume_number" "$(jq -r .vaaHex <<<"$vaa")" "$served_core_state" "$replay_node_id")"
    [[ "$(tail -n 1 <<<"$response")" == 200 ]] || { echo "hosting consume $consume_number: $(sed '$d' <<<"$response" | head -c 300)" >&2; return 1; }
    last_core_offset="$(sed '$d' <<<"$response" | jq -r .transaction.offset)"
    jq -r .digestHex <<<"$vaa" >> "$consumed_digests_file"
  done
}

run_hosting_change() {
  local first_owner="${1:-owner1}" second_owner="${2:-owner2}" phase
  prepare_run
  read_check_context
  echo "integrator $integrator_party, namespace $replay_namespace; owners $first_owner $second_owner"

  echo "== D6. Instances on sv and app-user before the hosting change"
  start_auth_proxy "$SUBMITTING_VALIDATOR"
  start_auth_proxy app-user
  start_service_instance hosting-sv 3 "$SUBMITTING_VALIDATOR"
  start_service_instance hosting-app-user 4 app-user
  await_service_ready hosting-sv D6 || report_summary hosting-change
  await_service_ready hosting-app-user D6 || report_summary hosting-change

  echo "== D6. Replicate the guardian namespace parties to guardian4 (party_replication.sh)"
  "$LOCALNET_SCRIPT_DIR/guardian4.sh" start
  for phase in connect prepare complete; do
    "$LOCALNET_SCRIPT_DIR/party_replication.sh" "$phase" "$first_owner" "$second_owner"
  done
  start_auth_proxy guardian4
  start_service_instance hosting-guardian4 5 guardian4
  await_service_ready hosting-guardian4 D6 || true

  echo "== D6. Remove app-user as a host"
  REPLICATION_REMOVED_HOST=app-user "$LOCALNET_SCRIPT_DIR/party_replication.sh" remove-host "$first_owner" "$second_owner"
  if "$LOCALNET_SCRIPT_DIR/gg_hosting_change_check.sh" > "$SUITE_EVIDENCE_DIR/gg_hosting_change_check.log" 2>&1; then
    record_check D6 PASS "gg_hosting_change_check.sh: hosts sv, app-provider, guardian4"
  else
    record_check D6 FAIL "gg_hosting_change_check.sh failed; see gg_hosting_change_check.log"
  fi

  echo "== D6. Core traffic after the change, then ${HOSTING_SETTLE_SECONDS}s for resnapshots"
  if consume_after_hosting_change; then
    record_check D6 PASS "$HOSTING_CONSUMES_AFTER_CHANGE VerifyAndConsumeVAA after the change with blobs from hosting-sv"
  else
    record_check D6 FAIL "consumes after the hosting change"
  fi
  sleep "$HOSTING_SETTLE_SECONDS"
  record_hosting_outcome hosting-sv consistent
  record_hosting_outcome hosting-app-user safe
  record_hosting_outcome hosting-guardian4 consistent
  check_or_record D6 "hosting-app-user: /v1/readyz $(service_readyz hosting-app-user | jq -c .), expected 503 read_party_not_hosted" \
    check_json_matches '.httpStatus == 503 and .status == "read_party_not_hosted"' "$(service_readyz hosting-app-user)"
  report_summary hosting-change
}

run_down() {
  local validator_name
  mkdir -p "$SUITE_EVIDENCE_DIR"
  : > "$SUITE_RESULTS_FILE"
  stop_leftover_service_instances
  for validator_name in sv app-provider app-user guardian4; do
    remove_auth_proxy "$validator_name"
  done
  if container_exists guardian4 || container_exists guardian4-postgres; then
    "$LOCALNET_SCRIPT_DIR/guardian4.sh" remove
  fi
  rm -f "$SUITE_STATE_DIR"/*.conf
}

case "$subcommand" in
  check) run_check "${2:-1}" ;;
  hosting-change) run_hosting_change "${2:-owner1}" "${3:-owner2}" ;;
  down) run_down ;;
  *) echo "usage: disclosure_service_check.sh check [<key-indices>] | hosting-change [<owner> <owner>] | down" >&2; exit 2 ;;
esac
