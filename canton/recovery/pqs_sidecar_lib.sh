# Pure checks of pqs_sidecar.sh. Source this file; do not run it.
# shellcheck shell=bash
# shellcheck disable=SC2034 # The constants are read by pqs_sidecar.sh.

# Dotted names: the PQS filter grammar rejects the colon form.
readonly RECOVERY_TEMPLATE_FILTER='Wormhole.Core.State.CoreState | Wormhole.Core.State.EmitterRegistry | Wormhole.Core.State.ReplayRootRegistry | Wormhole.Core.Replay.GuardianGovernanceReplayNode'
# __contract_tpe.template_fqn values, comma-joined in "C" collation order.
readonly RECOVERY_EXPECTED_CONTRACT_TYPES='wormhole-core-bridge:Wormhole.Core.Replay:GuardianGovernanceReplayNode,wormhole-core-bridge:Wormhole.Core.State:CoreState,wormhole-core-bridge:Wormhole.Core.State:EmitterRegistry,wormhole-core-bridge:Wormhole.Core.State:ReplayRootRegistry'
readonly RECOVERY_PQS_APPLICATION_NAME='wormhole-disclosure-recovery-pqs'
readonly RECOVERY_PQS_HEALTH_ADDRESS='127.0.0.1'
readonly RECOVERY_MAX_READYZ_TIMEOUT_SECONDS=600
readonly RECOVERY_MAX_GUARD_TIMEOUT_SECONDS=600
readonly RECOVERY_MAX_PRUNE_RETENTION_HOURS=8760

# check_party_or_synchronizer_id <label> <id>: <hint>::1220<64 lowercase hex>. Rejects the PQS filter operators.
check_party_or_synchronizer_id() {
  if [[ ! "$2" =~ ^[A-Za-z][A-Za-z0-9_-]*::1220[0-9a-f]{64}$ ]]; then
    echo "$1 is not <hint>::1220<64 lowercase hex>: '$2'" >&2
    return 1
  fi
}

# check_sha256_hex <label> <value>: exactly 64 lowercase hex characters.
check_sha256_hex() {
  if [[ ! "$2" =~ ^[0-9a-f]{64}$ ]]; then
    echo "$1 is not 64 lowercase hex characters: '$2'" >&2
    return 1
  fi
}

# check_tcp_port <label> <value>: 1 to 65535.
check_tcp_port() {
  if [[ ! "$2" =~ ^[1-9][0-9]{0,4}$ ]] || (($2 > 65535)); then
    echo "$1 is not a port from 1 to 65535: '$2'" >&2
    return 1
  fi
}

# check_bounded_integer <label> <value> <minimum> <maximum>
check_bounded_integer() {
  if [[ ! "$2" =~ ^[1-9][0-9]{0,5}$ ]] || (($2 < $3)) || (($2 > $4)); then
    echo "$1 is not an integer from $3 to $4: '$2'" >&2
    return 1
  fi
}

# check_hostname <label> <value>: a bare DNS name or IPv4 address.
check_hostname() {
  if [[ ! "$2" =~ ^[A-Za-z0-9]([A-Za-z0-9.-]{0,251}[A-Za-z0-9])?$ ]]; then
    echo "$1 is not a host name: '$2'" >&2
    return 1
  fi
}

# check_json_ledger_api_url <url>: https://<host>[:port], or http to the loopback address.
check_json_ledger_api_url() {
  if [[ "$1" =~ ^https://[A-Za-z0-9]([A-Za-z0-9.-]{0,251}[A-Za-z0-9])?(:[0-9]{1,5})?$ ]]; then
    return 0
  fi
  if [[ "$1" =~ ^http://(localhost|127\.0\.0\.1)(:[0-9]{1,5})?$ ]]; then
    return 0
  fi
  echo "JSON_LEDGER_API_URL is not https://<host>[:port] or http://localhost[:port]: '$1'" >&2
  return 1
}

# check_java_max_heap <value>: <1..65535>m or <1..64>g.
check_java_max_heap() {
  if [[ "$1" =~ ^[1-9][0-9]{0,4}m$ ]] && ((${1%m} <= 65535)); then
    return 0
  fi
  if [[ "$1" =~ ^[1-9][0-9]?g$ ]] && ((${1%g} <= 64)); then
    return 0
  fi
  echo "PQS_JAVA_MAX_HEAP is not <1..65535>m or <1..64>g: '$1'" >&2
  return 1
}

# check_connected_synchronizers_response <response json> <expected synchronizer id>:
# exactly one connected synchronizer, and it equals the expected id.
check_connected_synchronizers_response() {
  local response_json="$1" expected_synchronizer_id="$2" synchronizer_count actual_synchronizer_id
  if ! synchronizer_count="$(jq -er '.connectedSynchronizers | if type == "array" then length else error("not an array") end' \
    <<<"$response_json" 2>/dev/null)"; then
    echo "connected-synchronizers response has no connectedSynchronizers array" >&2
    return 1
  fi
  if [[ "$synchronizer_count" != 1 ]]; then
    echo "participant hosts the read party on $synchronizer_count synchronizers, expected exactly 1" >&2
    return 1
  fi
  actual_synchronizer_id="$(jq -er '.connectedSynchronizers[0].synchronizerId | strings' <<<"$response_json" 2>/dev/null)" || {
    echo "connected synchronizer has no synchronizerId string" >&2
    return 1
  }
  if [[ "$actual_synchronizer_id" != "$expected_synchronizer_id" ]]; then
    echo "connected synchronizer '$actual_synchronizer_id' is not the configured '$expected_synchronizer_id'" >&2
    return 1
  fi
}

# check_pqs_readyz_response <http status> <response json>: 200 and all three components up.
check_pqs_readyz_response() {
  local http_status="$1" response_json="$2"
  if [[ "$http_status" != 200 ]]; then
    echo "PQS /readyz gave HTTP $http_status" >&2
    return 1
  fi
  if ! jq -e '.grpc_up == true and .jdbc_connection_pool_up == true and .stream_up == true' \
    <<<"$response_json" >/dev/null 2>&1; then
    echo "PQS /readyz reports a component down: $response_json" >&2
    return 1
  fi
}

# classify_contract_types <comma-joined template_fqn list>: prints "match", "empty" or "mismatch".
# Strict equality: a subset (a filter typo) and a superset (a wildcard) are both a mismatch.
classify_contract_types() {
  if [[ "$1" == "$RECOVERY_EXPECTED_CONTRACT_TYPES" ]]; then
    echo match
  elif [[ -z "$1" ]]; then
    echo empty
  else
    echo mismatch
  fi
}

# select_prune_offset <target offset or ""> <latest offset> <pruned offset or "">:
# prints the offset to prune to, or "skip: <reason>".
# prune_archived_to_offset raises an error at the latest offset and above.
select_prune_offset() {
  local target_offset="$1" latest_offset="$2" pruned_offset="$3"
  if [[ ! "$latest_offset" =~ ^[0-9]+$ ]]; then
    echo "latest offset is not a number: '$latest_offset'" >&2
    return 1
  fi
  if [[ -n "$target_offset" && ! "$target_offset" =~ ^[0-9]+$ ]]; then
    echo "target offset is not a number: '$target_offset'" >&2
    return 1
  fi
  if [[ -n "$pruned_offset" && ! "$pruned_offset" =~ ^[0-9]+$ ]]; then
    echo "pruned offset is not a number: '$pruned_offset'" >&2
    return 1
  fi
  if [[ -z "$target_offset" ]]; then
    echo "skip: no transaction is older than the retention"
  elif ((target_offset >= latest_offset)); then
    echo "skip: target offset $target_offset is not below the latest offset $latest_offset"
  elif [[ -n "$pruned_offset" ]] && ((target_offset <= pruned_offset)); then
    echo "skip: already pruned to offset $pruned_offset"
  else
    echo "$target_offset"
  fi
}
