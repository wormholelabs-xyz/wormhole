# Functions of gateway_t1.sh and registry_api_check.sh that read only their arguments, and the T1 container names.
# test/gateway_t1_offline_lib_test.sh tests them offline. Source this file; do not run it. Needs bash and jq.
# shellcheck shell=bash disable=SC2034

readonly GATEWAY_T1_EDGE_CONTAINER="t1-gateway-edge"
readonly GATEWAY_T1_SERVICE_CONTAINER="t1-disclosure-gateway"
readonly GATEWAY_T1_LEDGER_PROXY_CONTAINER="t1-ledger-proxy"
readonly CORE_DISCLOSURE_PROXY_CONTAINER="t1-core-disclosure-proxy"
readonly CORE_DISCLOSURE_PROXY_PORT=7444
readonly CORE_DISCLOSURE_AUTH_PROXY_CONTAINER="t1-core-auth-proxy"
readonly CORE_DISCLOSURE_AUTH_PROXY_PORT=7662
readonly CORE_DISCLOSURE_LISTEN_ADDRESS="127.0.0.1:7660"
readonly CORE_DISCLOSURE_STATUS_ADDRESS="127.0.0.1:7661"
readonly CORE_DISCLOSURE_URL="https://$CORE_DISCLOSURE_PROXY_CONTAINER:$CORE_DISCLOSURE_PROXY_PORT"
# Wormhole.Ntt.Ledger.maxTrackedCustodyHoldings of ntt 0.9.0.
readonly MAX_TRACKED_CUSTODY_HOLDINGS=8
# Role prefix of the NTT disclosure service (f0caeaf4 or later) for each holding a LockedLedger tracks.
readonly TRACKED_CUSTODY_HOLDING_ROLE_PREFIX="tracked custody Holding "

# check_core_disclosure_url <url>: the rules of checkCoreDisclosureURL of the NTT disclosure service. An absolute URL
# with a host and no userinfo, query or fragment; https, or http to a loopback IP address.
check_core_disclosure_url() {
  local core_url="$1" url_scheme url_authority url_host
  if [[ -z "$core_url" ]]; then
    echo "--core-disclosure-url is required" >&2
    return 1
  fi
  if [[ ! "$core_url" =~ ^([A-Za-z][A-Za-z0-9+.-]*)://([^/?#]*)([^?#]*)(.*)$ ]]; then
    echo "--core-disclosure-url '$core_url' must be an absolute URL with a host" >&2
    return 1
  fi
  url_scheme="${BASH_REMATCH[1]}"
  url_authority="${BASH_REMATCH[2]}"
  if [[ "$url_authority" == *@* ]]; then
    echo "--core-disclosure-url must not hold user information" >&2
    return 1
  fi
  if [[ "$core_url" == *\?* ]]; then
    echo "--core-disclosure-url '$core_url' must not hold a query" >&2
    return 1
  fi
  if [[ "$core_url" == *#* ]]; then
    echo "--core-disclosure-url '$core_url' must not hold a fragment" >&2
    return 1
  fi
  if [[ "$url_authority" =~ ^\[([^]]*)\](:[0-9]*)?$ ]]; then
    url_host="${BASH_REMATCH[1]}"
  else
    url_host="${url_authority%%:*}"
  fi
  if [[ -z "$url_host" ]]; then
    echo "--core-disclosure-url '$core_url' must be an absolute URL with a host" >&2
    return 1
  fi
  case "$url_scheme" in
    https) return 0 ;;
    http)
      if [[ "$url_host" =~ ^127\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}$ || "$url_host" == "::1" ]]; then
        return 0
      fi
      echo "--core-disclosure-url '$core_url': must be https (http only to a loopback IP address)" >&2
      return 1
      ;;
    *)
      echo "--core-disclosure-url '$core_url': must be https" >&2
      return 1
      ;;
  esac
}

# The NTT disclosure service refuses a --participant-list-limit outside this range.
readonly MIN_PARTICIPANT_LIST_LIMIT=100000
readonly MAX_PARTICIPANT_LIST_LIMIT=2147483647

# disclosure_service_arguments <json-api-url> <gg-party> <ntt-custody-party> <core-disclosure-url> <listen-address>
#   <participant-list-limit> [extra flag...]: the NTT disclosure service arguments, one per line.
disclosure_service_arguments() {
  local json_api_url="$1" gg_party="$2" ntt_custody_party="$3" core_disclosure_url="$4" listen_address="$5"
  local participant_list_limit="${6:-}" service_argument
  if [[ ! "$participant_list_limit" =~ ^[1-9][0-9]{5,9}$ ]] || ((participant_list_limit < MIN_PARTICIPANT_LIST_LIMIT)) \
    || ((participant_list_limit > MAX_PARTICIPANT_LIST_LIMIT)); then
    echo "--participant-list-limit $participant_list_limit is not in $MIN_PARTICIPANT_LIST_LIMIT..$MAX_PARTICIPANT_LIST_LIMIT" >&2
    return 1
  fi
  [[ -n "$json_api_url" ]] || { echo "--json-api is empty" >&2; return 1; }
  [[ -n "$gg_party" ]] || { echo "--guardian-governance-party is empty" >&2; return 1; }
  [[ -n "$ntt_custody_party" ]] || { echo "--ntt-custody-party is empty" >&2; return 1; }
  [[ -n "$listen_address" ]] || { echo "--listen is empty" >&2; return 1; }
  check_core_disclosure_url "$core_disclosure_url" || return 1
  for service_argument in "$@"; do
    if [[ "$service_argument" == *$'\n'* ]]; then
      echo "disclosure service argument holds a newline: '$service_argument'" >&2
      return 1
    fi
  done
  printf '%s\n' --json-api "$json_api_url" --guardian-governance-party "$gg_party" \
    --ntt-custody-party "$ntt_custody_party" --core-disclosure-url "$core_disclosure_url" --listen "$listen_address" \
    --participant-list-limit "$participant_list_limit" "${@:7}"
}

# check_core_disclosure_readyz <http-status> <body>: HTTP 200 with status ready, ready_byte_cap_reached or ready_full_read_ended_early.
check_core_disclosure_readyz() {
  local http_status="$1" response_body="$2" readiness_status
  if ! readiness_status="$(jq -er '.status | strings' <<<"$response_body" 2> /dev/null)"; then
    echo "core disclosure /v1/readyz: HTTP $http_status, body is not JSON with a status: '${response_body:0:200}'" >&2
    return 1
  fi
  if [[ "$http_status" != 200 ]]; then
    echo "core disclosure /v1/readyz: HTTP $http_status $readiness_status" >&2
    return 1
  fi
  case "$readiness_status" in
    ready | ready_byte_cap_reached | ready_full_read_ended_early) return 0 ;;
    *)
      echo "core disclosure /v1/readyz: HTTP 200 with status $readiness_status" >&2
      return 1
      ;;
  esac
}

# await_command_succeeds <max-polls> <poll-seconds> <command...>: runs the command until it succeeds, at most max-polls
# times, with poll-seconds between runs. Status 1 after max-polls failures, 2 on bad bounds.
await_command_succeeds() {
  local max_polls="$1" poll_seconds="$2" poll
  shift 2
  if [[ ! "$max_polls" =~ ^[1-9][0-9]*$ ]]; then
    echo "await_command_succeeds: max polls must be a positive integer: '$max_polls'" >&2
    return 2
  fi
  if [[ ! "$poll_seconds" =~ ^[0-9]+(\.[0-9]+)?$ ]]; then
    echo "await_command_succeeds: poll seconds must be a non-negative number: '$poll_seconds'" >&2
    return 2
  fi
  for ((poll = 1; poll <= max_polls; poll++)); do
    "$@" && return 0
    (( poll < max_polls )) && sleep "$poll_seconds"
  done
  echo "await_command_succeeds: '$*' fails after $max_polls polls" >&2
  return 1
}

# tracked_custody_holding_cids <release-flow-json>: JSON array of the contract ids of the roles
# "tracked custody Holding 0" to "tracked custody Holding <n-1>", in index order. Release spends all of them.
tracked_custody_holding_cids() {
  local release_flow="$1" unreadable_roles tracked_count holding_cids
  if ! jq -e 'type == "object" and (.disclosures | type == "array")' <<<"$release_flow" > /dev/null 2>&1; then
    echo "release set is not a flow set with a disclosures array: '${release_flow:0:200}'" >&2
    return 1
  fi
  unreadable_roles="$(jq -r --arg prefix "$TRACKED_CUSTODY_HOLDING_ROLE_PREFIX" \
    '[(.missing // [])[] | .role | select(startswith($prefix))] | join(", ")' <<<"$release_flow")"
  if [[ -n "$unreadable_roles" ]]; then
    echo "release set has unreadable tracked custody holdings: $unreadable_roles" >&2
    return 1
  fi
  tracked_count="$(jq -r --arg prefix "$TRACKED_CUSTODY_HOLDING_ROLE_PREFIX" \
    '[.disclosures[] | select(.role | startswith($prefix))] | length' <<<"$release_flow")"
  if (( tracked_count == 0 )); then
    if jq -e '[.disclosures[] | select(.role == "custody pot Holding")] | length > 0' <<<"$release_flow" > /dev/null; then
      echo "release set has the role 'custody pot Holding' of an older disclosure service; use an image from NTT f0caeaf4 or later" >&2
    else
      echo "release set has no tracked custody Holding role: $(jq -c '[.disclosures[].role]' <<<"$release_flow")" >&2
    fi
    return 1
  fi
  if (( tracked_count > MAX_TRACKED_CUSTODY_HOLDINGS )); then
    echo "release set has $tracked_count tracked custody holdings, at most $MAX_TRACKED_CUSTODY_HOLDINGS" >&2
    return 1
  fi
  if ! jq -e --arg prefix "$TRACKED_CUSTODY_HOLDING_ROLE_PREFIX" '[.disclosures[] | .role | select(startswith($prefix))
      | ltrimstr($prefix)] as $indices
      | ($indices | all(test("^(0|[1-9][0-9]*)$"))) and (($indices | map(tonumber) | sort) == [range(0; $indices | length)])' \
      <<<"$release_flow" > /dev/null; then
    echo "release set tracked custody Holding indices are not exactly 0 to $((tracked_count - 1)):" \
      "$(jq -c '[.disclosures[].role]' <<<"$release_flow")" >&2
    return 1
  fi
  holding_cids="$(jq -c --arg prefix "$TRACKED_CUSTODY_HOLDING_ROLE_PREFIX" '[.disclosures[]
      | select(.role | startswith($prefix)) | {index: (.role | ltrimstr($prefix) | tonumber), contractId}]
    | sort_by(.index) | map(.contractId)' <<<"$release_flow")"
  if ! jq -e 'all(type == "string" and test("^00[0-9a-f]+$"))' <<<"$holding_cids" > /dev/null; then
    echo "release set tracked custody Holding is not a contract id: $holding_cids" >&2
    return 1
  fi
  if [[ "$(jq length <<<"$holding_cids")" != "$tracked_count" ]]; then
    echo "tracked_custody_holding_cids: $(jq length <<<"$holding_cids") contract ids for $tracked_count roles" >&2
    return 1
  fi
  echo "$holding_cids"
}

# gateway_container_names: the T1 containers, the gateway before the proxies that it reaches.
gateway_container_names() {
  printf '%s\n' "$GATEWAY_T1_EDGE_CONTAINER" "$GATEWAY_T1_SERVICE_CONTAINER" "$GATEWAY_T1_LEDGER_PROXY_CONTAINER" \
    "$CORE_DISCLOSURE_PROXY_CONTAINER" "$CORE_DISCLOSURE_AUTH_PROXY_CONTAINER"
}

# remove_containers_if_present <container...>: docker rm -f of each existing container. Status 1 if one removal fails.
remove_containers_if_present() {
  local container_name removal_failures=0
  for container_name in "$@"; do
    docker container inspect "$container_name" > /dev/null 2>&1 || continue
    if docker rm -f "$container_name" > /dev/null; then
      echo "removed container $container_name"
    else
      echo "cannot remove container $container_name" >&2
      removal_failures=$((removal_failures + 1))
    fi
  done
  (( removal_failures == 0 ))
}
