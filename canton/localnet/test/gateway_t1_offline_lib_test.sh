#!/usr/bin/env bash
# Table-driven test of gateway_t1_offline_lib.sh. Needs bash and jq. docker and sleep are stubs.
# Usage: canton/localnet/test/gateway_t1_offline_lib_test.sh
set -uo pipefail
LOCALNET_TEST_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly LOCALNET_TEST_DIR
readonly GATEWAY_T1_OFFLINE_LIB="$LOCALNET_TEST_DIR/../gateway_t1_offline_lib.sh"
if [[ ! -f "$GATEWAY_T1_OFFLINE_LIB" ]]; then
  echo "FAIL: $GATEWAY_T1_OFFLINE_LIB does not exist" >&2
  exit 1
fi
# shellcheck source=SCRIPTDIR/../gateway_t1_offline_lib.sh
source "$GATEWAY_T1_OFFLINE_LIB"

failure_count=0
work_dir="$(mktemp -d)"
trap 'rm -rf "$work_dir"' EXIT
readonly DOCKER_CALLS_FILE="$work_dir/docker-calls"
readonly EXISTING_CONTAINERS_FILE="$work_dir/existing-containers"
readonly FAILING_REMOVALS_FILE="$work_dir/failing-removals"
readonly PROBE_COUNT_FILE="$work_dir/probe-count"

# docker stub: `container inspect <name>` succeeds for a name in EXISTING_CONTAINERS_FILE; `rm -f <name>` fails for a
# name in FAILING_REMOVALS_FILE. Each call is one line of DOCKER_CALLS_FILE.
docker() {
  echo "$*" >> "$DOCKER_CALLS_FILE"
  case "$1 ${2:-}" in
    "container inspect") grep -qxF -- "$3" "$EXISTING_CONTAINERS_FILE" ;;
    "rm -f") ! grep -qxF -- "$3" "$FAILING_REMOVALS_FILE" ;;
    *) echo "docker stub: unexpected call: $*" >&2; return 99 ;;
  esac
}
sleep() { :; }

# check_case <case-name> <expected-status> <expected-stdout or "-"> <stderr-fragment or "-"> <command...>
check_case() {
  local case_name="$1" expected_status="$2" expected_stdout="$3" stderr_fragment="$4" actual_status=0 actual_stdout
  shift 4
  actual_stdout="$("$@" 2> "$work_dir/stderr")" || actual_status=$?
  if [[ "$actual_status" != "$expected_status" ]]; then
    echo "FAIL: $case_name: status $actual_status, expected $expected_status ($(head -c 300 "$work_dir/stderr"))" >&2
    failure_count=$((failure_count + 1))
    return
  fi
  if [[ "$expected_stdout" != "-" && "$actual_stdout" != "$expected_stdout" ]]; then
    echo "FAIL: $case_name: output '$actual_stdout', expected '$expected_stdout'" >&2
    failure_count=$((failure_count + 1))
    return
  fi
  if [[ "$stderr_fragment" != "-" ]] && ! grep -qF -- "$stderr_fragment" "$work_dir/stderr"; then
    echo "FAIL: $case_name: stderr '$(head -c 300 "$work_dir/stderr")' lacks '$stderr_fragment'" >&2
    failure_count=$((failure_count + 1))
    return
  fi
  echo "ok: $case_name"
}

# check_equal <case-name> <actual> <expected>
check_equal() {
  if [[ "$2" == "$3" ]]; then
    echo "ok: $1"
  else
    echo "FAIL: $1: '$2', expected '$3'" >&2
    failure_count=$((failure_count + 1))
  fi
}

# --- check_core_disclosure_url ---

# Columns: case | URL | expected status | stderr fragment
while IFS='|' read -r case_name core_url expected_status stderr_fragment; do
  check_case "check_core_disclosure_url: $case_name" "$expected_status" "" "$stderr_fragment" \
    check_core_disclosure_url "$core_url"
done <<'EOF_TABLE'
https to the T1 core proxy|https://t1-core-disclosure-proxy:7444|0|-
http to a loopback IP|http://127.0.0.1:7660|0|-
https with a path|https://host/path|0|-
http to a container name|http://t1-core-disclosure-proxy:7444|1|must be https
http to localhost|http://localhost:7660|1|must be https
userinfo|https://user:secret@t1-core-disclosure-proxy:7444|1|must not hold user information
query|https://t1-core-disclosure-proxy:7444/?a=b|1|must not hold a query
fragment|https://t1-core-disclosure-proxy:7444/#top|1|must not hold a fragment
ftp scheme|ftp://t1-core-disclosure-proxy:7444|1|must be https
no host|https:///v1|1|must be an absolute URL with a host
EOF_TABLE
check_case "check_core_disclosure_url: empty string" 1 "" "--core-disclosure-url is required" check_core_disclosure_url ""

# --- disclosure_service_arguments ---

readonly JSON_API_URL="https://t1-ledger-proxy:7443"
GG_PARTY_ID="gg::1220$(printf '%64s' '' | tr ' ' a)"
CUSTODY_PARTY_ID="nttCustody::1220$(printf '%64s' '' | tr ' ' b)"
readonly GG_PARTY_ID CUSTODY_PARTY_ID
readonly LISTEN_ADDRESS="0.0.0.0:7599"
EXPECTED_ARGUMENTS="$(printf '%s\n' --json-api "$JSON_API_URL" --guardian-governance-party "$GG_PARTY_ID" \
  --ntt-custody-party "$CUSTODY_PARTY_ID" --core-disclosure-url "$CORE_DISCLOSURE_URL" --listen "$LISTEN_ADDRESS")"
readonly EXPECTED_ARGUMENTS
check_case "disclosure_service_arguments: core URL and the base flags" 0 "$EXPECTED_ARGUMENTS" - \
  disclosure_service_arguments "$JSON_API_URL" "$GG_PARTY_ID" "$CUSTODY_PARTY_ID" "$CORE_DISCLOSURE_URL" "$LISTEN_ADDRESS"
check_case "disclosure_service_arguments: extra flags follow in order" 0 \
  "$EXPECTED_ARGUMENTS"$'\n'"--json-api-ca-file"$'\n'"/etc/disclosure/ca.crt"$'\n'"--behind-edge-proxy" - \
  disclosure_service_arguments "$JSON_API_URL" "$GG_PARTY_ID" "$CUSTODY_PARTY_ID" "$CORE_DISCLOSURE_URL" "$LISTEN_ADDRESS" \
  --json-api-ca-file /etc/disclosure/ca.crt --behind-edge-proxy
check_case "disclosure_service_arguments: empty core URL" 1 "" "--core-disclosure-url" \
  disclosure_service_arguments "$JSON_API_URL" "$GG_PARTY_ID" "$CUSTODY_PARTY_ID" "" "$LISTEN_ADDRESS"
check_case "disclosure_service_arguments: http core URL to a container name" 1 "" "must be https" \
  disclosure_service_arguments "$JSON_API_URL" "$GG_PARTY_ID" "$CUSTODY_PARTY_ID" "http://t1-core-disclosure-proxy:7444" "$LISTEN_ADDRESS"
check_case "disclosure_service_arguments: empty guardianGovernance party" 1 "" "--guardian-governance-party" \
  disclosure_service_arguments "$JSON_API_URL" "" "$CUSTODY_PARTY_ID" "$CORE_DISCLOSURE_URL" "$LISTEN_ADDRESS"
check_case "disclosure_service_arguments: empty nttCustody party" 1 "" "--ntt-custody-party" \
  disclosure_service_arguments "$JSON_API_URL" "$GG_PARTY_ID" "" "$CORE_DISCLOSURE_URL" "$LISTEN_ADDRESS"
check_case "disclosure_service_arguments: empty JSON API URL" 1 "" "--json-api" \
  disclosure_service_arguments "" "$GG_PARTY_ID" "$CUSTODY_PARTY_ID" "$CORE_DISCLOSURE_URL" "$LISTEN_ADDRESS"
check_case "disclosure_service_arguments: an argument with a newline" 1 "" "newline" \
  disclosure_service_arguments "$JSON_API_URL" "$GG_PARTY_ID" "$CUSTODY_PARTY_ID" "$CORE_DISCLOSURE_URL" "$LISTEN_ADDRESS" \
  --cache-ttl $'1s\n--listen'

# --- check_core_disclosure_readyz ---

# Columns: case | HTTP status | body | expected status | stderr fragment
while IFS='|' read -r case_name http_status response_body expected_status stderr_fragment; do
  check_case "check_core_disclosure_readyz: $case_name" "$expected_status" "" "$stderr_fragment" \
    check_core_disclosure_readyz "$http_status" "$response_body"
done <<'EOF_TABLE'
200 ready|200|{"status":"ready"}|0|-
200 ready_byte_cap_reached|200|{"status":"ready_byte_cap_reached"}|0|-
503 bootstrapping|503|{"status":"bootstrapping"}|1|bootstrapping
503 read_party_not_hosted|503|{"status":"read_party_not_hosted"}|1|read_party_not_hosted
no answer|000||1|HTTP 000
200 with a body that is not JSON|200|ready|1|not JSON
200 with another status|200|{"status":"stream_disconnected"}|1|stream_disconnected
EOF_TABLE

# --- await_command_succeeds ---

# succeed_at_probe <probe-number>: counts each call in PROBE_COUNT_FILE; succeeds from that probe on.
succeed_at_probe() {
  local probe_count
  probe_count=$(( $(cat "$PROBE_COUNT_FILE") + 1 ))
  echo "$probe_count" > "$PROBE_COUNT_FILE"
  (( probe_count >= $1 ))
}

# Columns: case | max polls | poll seconds | succeeds at probe | expected status | expected probes | stderr fragment
while IFS='|' read -r case_name max_polls poll_seconds success_probe expected_status expected_probes stderr_fragment; do
  echo 0 > "$PROBE_COUNT_FILE"
  check_case "await_command_succeeds: $case_name" "$expected_status" - "$stderr_fragment" \
    await_command_succeeds "$max_polls" "$poll_seconds" succeed_at_probe "$success_probe"
  check_equal "await_command_succeeds: $case_name: probe count" "$(cat "$PROBE_COUNT_FILE")" "$expected_probes"
done <<'EOF_TABLE'
success at poll 1|5|1|1|0|1|-
success at poll 3|5|1|3|0|3|-
never succeeds|4|1|99|1|4|after 4 polls
max polls 0|0|1|1|2|0|max polls
max polls not numeric|x|1|1|2|0|max polls
poll seconds not numeric|5|soon|1|2|0|poll seconds
EOF_TABLE

# --- gateway_container_names ---

EXPECTED_CONTAINER_NAMES="$(printf '%s\n' t1-gateway-edge t1-disclosure-gateway t1-ledger-proxy t1-core-disclosure-proxy \
  t1-core-auth-proxy)"
readonly EXPECTED_CONTAINER_NAMES
check_case "gateway_container_names: five names, the gateway before the proxies" 0 "$EXPECTED_CONTAINER_NAMES" - \
  gateway_container_names
check_equal "gateway_container_names: each name once" \
  "$(gateway_container_names | sort | uniq -d)" ""
check_equal "gateway_container_names: names the core proxy constant" \
  "$(gateway_container_names | grep -cxF "$CORE_DISCLOSURE_PROXY_CONTAINER")" 1

# --- remove_containers_if_present ---

# Columns: case | existing containers (comma-separated) | failing removals | expected status | expected rm calls |
#   stderr fragment
while IFS='|' read -r case_name existing_names failing_names expected_status expected_removals stderr_fragment; do
  : > "$DOCKER_CALLS_FILE"
  tr ',' '\n' <<<"$existing_names" > "$EXISTING_CONTAINERS_FILE"
  tr ',' '\n' <<<"$failing_names" > "$FAILING_REMOVALS_FILE"
  # shellcheck disable=SC2046 # one word per name
  check_case "remove_containers_if_present: $case_name" "$expected_status" - "$stderr_fragment" \
    remove_containers_if_present $(gateway_container_names)
  check_equal "remove_containers_if_present: $case_name: rm calls" "$(grep -c '^rm -f ' "$DOCKER_CALLS_FILE")" "$expected_removals"
done <<'EOF_TABLE'
five existing|t1-gateway-edge,t1-disclosure-gateway,t1-ledger-proxy,t1-core-disclosure-proxy,t1-core-auth-proxy||0|5|-
two existing|t1-gateway-edge,t1-core-auth-proxy||0|2|-
none existing|||0|0|-
failing removal|t1-gateway-edge,t1-core-disclosure-proxy|t1-core-disclosure-proxy|1|2|t1-core-disclosure-proxy
EOF_TABLE

if [[ "$failure_count" -ne 0 ]]; then
  echo "gateway_t1_offline_lib_test.sh: $failure_count failures" >&2
  exit 1
fi
echo "gateway_t1_offline_lib_test.sh: PASS"
