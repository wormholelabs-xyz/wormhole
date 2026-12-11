#!/usr/bin/env bash
# PQS recovery-source sidecar for the core disclosure templates. Runbook: docs/canton_disclosure_recovery_source.md.
#
# Usage:
#   pqs_sidecar.sh start   Check the inputs and the synchronizer, start PQS, wait for /readyz, run the filter guard,
#                          then wait for PQS. Exits non-zero when PQS stops or a check fails.
#   pqs_sidecar.sh check   One /readyz probe and one filter guard. For a liveness probe.
#   pqs_sidecar.sh prune   Prune archived rows older than PRUNE_RETENTION_HOURS.
#
# Postgres connection (all subcommands): PGHOST, PGPORT, PGDATABASE, PGUSER, PGPASSWORD of the PQS database role.
# start: PQS_JAR_PATH, PQS_JAR_SHA256, GG_PARTY, SYNCHRONIZER_ID, LEDGER_API_HOST, LEDGER_API_PORT,
#        JSON_LEDGER_API_URL, JSON_LEDGER_API_TOKEN_FILE, PQS_HEALTH_PORT, and the Ledger API credential of PQS:
#        PQS_PIPELINE_OAUTH_ACCESSTOKEN, or PQS_PIPELINE_OAUTH_CLIENTID + PQS_PIPELINE_OAUTH_CLIENTSECRET +
#        PQS_PIPELINE_OAUTH_ENDPOINT. Optional: JAVA_BIN (java), PQS_JAVA_MAX_HEAP (1g),
#        READYZ_TIMEOUT_SECONDS (120), GUARD_TIMEOUT_SECONDS (120).
# check: PQS_HEALTH_PORT.
# prune: PRUNE_RETENTION_HOURS.
set -euo pipefail

RECOVERY_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly RECOVERY_DIR
# shellcheck source=SCRIPTDIR/pqs_sidecar_lib.sh
source "$RECOVERY_DIR/pqs_sidecar_lib.sh"

readonly POLL_INTERVAL_SECONDS=2
readonly CURL_MAX_SECONDS=5
readonly PSQL_CONNECT_TIMEOUT_SECONDS=10
readonly GUARD_STATEMENT_TIMEOUT_MS=10000
readonly PRUNE_STATEMENT_TIMEOUT_MS=600000
readonly PQS_STOP_GRACE_SECONDS=30
readonly MAX_TOKEN_BYTES=16384
# Inputs that can override the fixed PQS flags. The script refuses to start when one is set.
readonly PQS_OVERRIDE_VARIABLES=(
  PQS_CONFIG PQS_PIPELINE_FILTER_PARTIES PQS_PIPELINE_FILTER_CONTRACTS PQS_PIPELINE_FILTER_METADATA
  PQS_PIPELINE_LEDGER_START PQS_PIPELINE_LEDGER_STOP PQS_TARGET_POSTGRES_APPNAME PQS_TARGET_POSTGRES_SCHEMA
  PQS_HEALTH_ADDRESS JAVA_TOOL_OPTIONS _JAVA_OPTIONS JDK_JAVA_OPTIONS
)

fail() {
  echo "pqs_sidecar: $*" >&2
  exit 1
}

usage_error() {
  echo "pqs_sidecar: $*" >&2
  echo "usage: pqs_sidecar.sh start|check|prune" >&2
  exit 2
}

# require_variables <name...>: each variable is set and not empty.
require_variables() {
  local variable_name missing_names=()
  for variable_name in "$@"; do
    [[ -n "${!variable_name:-}" ]] || missing_names+=("$variable_name")
  done
  ((${#missing_names[@]} == 0)) || usage_error "missing required variables: ${missing_names[*]}"
}

check_postgres_inputs() {
  require_variables PGHOST PGPORT PGDATABASE PGUSER PGPASSWORD
  check_hostname PGHOST "$PGHOST" || exit 2
  check_tcp_port PGPORT "$PGPORT" || exit 2
  if [[ ! "$PGDATABASE" =~ ^[a-z_][a-z0-9_]{0,62}$ ]]; then
    usage_error "PGDATABASE is not a lowercase Postgres identifier: '$PGDATABASE'"
  fi
  if [[ ! "$PGUSER" =~ ^[a-z_][a-z0-9_]{0,62}$ ]]; then
    usage_error "PGUSER is not a lowercase Postgres identifier: '$PGUSER'"
  fi
}

check_pqs_ledger_credential() {
  if [[ -n "${PQS_PIPELINE_OAUTH_ACCESSTOKEN:-}" ]]; then
    if [[ -n "${PQS_PIPELINE_OAUTH_CLIENTID:-}${PQS_PIPELINE_OAUTH_CLIENTSECRET:-}" ]]; then
      usage_error "set PQS_PIPELINE_OAUTH_ACCESSTOKEN or the client credentials, not both"
    fi
    return 0
  fi
  require_variables PQS_PIPELINE_OAUTH_CLIENTID PQS_PIPELINE_OAUTH_CLIENTSECRET PQS_PIPELINE_OAUTH_ENDPOINT
  if [[ ! "$PQS_PIPELINE_OAUTH_ENDPOINT" =~ ^https:// ]]; then
    usage_error "PQS_PIPELINE_OAUTH_ENDPOINT is not an https URL"
  fi
}

check_start_inputs() {
  local variable_name
  for variable_name in "${PQS_OVERRIDE_VARIABLES[@]}"; do
    [[ -z "${!variable_name:-}" ]] || usage_error "$variable_name is set; it can override a fixed PQS flag"
  done
  require_variables PQS_JAR_PATH PQS_JAR_SHA256 GG_PARTY SYNCHRONIZER_ID LEDGER_API_HOST LEDGER_API_PORT \
    JSON_LEDGER_API_URL JSON_LEDGER_API_TOKEN_FILE PQS_HEALTH_PORT
  check_postgres_inputs
  check_sha256_hex PQS_JAR_SHA256 "$PQS_JAR_SHA256" || exit 2
  check_party_or_synchronizer_id GG_PARTY "$GG_PARTY" || exit 2
  check_party_or_synchronizer_id SYNCHRONIZER_ID "$SYNCHRONIZER_ID" || exit 2
  check_hostname LEDGER_API_HOST "$LEDGER_API_HOST" || exit 2
  check_tcp_port LEDGER_API_PORT "$LEDGER_API_PORT" || exit 2
  check_json_ledger_api_url "$JSON_LEDGER_API_URL" || exit 2
  check_tcp_port PQS_HEALTH_PORT "$PQS_HEALTH_PORT" || exit 2
  check_java_max_heap "${PQS_JAVA_MAX_HEAP:-1g}" || exit 2
  check_bounded_integer READYZ_TIMEOUT_SECONDS "${READYZ_TIMEOUT_SECONDS:-120}" 10 "$RECOVERY_MAX_READYZ_TIMEOUT_SECONDS" || exit 2
  check_bounded_integer GUARD_TIMEOUT_SECONDS "${GUARD_TIMEOUT_SECONDS:-120}" 10 "$RECOVERY_MAX_GUARD_TIMEOUT_SECONDS" || exit 2
  check_pqs_ledger_credential
  [[ -f "$PQS_JAR_PATH" ]] || usage_error "PQS_JAR_PATH is not a file: '$PQS_JAR_PATH'"
  [[ -f "$JSON_LEDGER_API_TOKEN_FILE" ]] || usage_error "JSON_LEDGER_API_TOKEN_FILE is not a file: '$JSON_LEDGER_API_TOKEN_FILE'"
}

# compute_file_sha256 <path>: lowercase hex digest.
compute_file_sha256() {
  if command -v sha256sum >/dev/null; then
    sha256sum -- "$1" | cut -d' ' -f1
  else
    shasum -a 256 -- "$1" | cut -d' ' -f1
  fi
}

check_pqs_jar_digest() {
  local actual_sha256
  actual_sha256="$(compute_file_sha256 "$PQS_JAR_PATH")"
  [[ "$actual_sha256" == "$PQS_JAR_SHA256" ]] || fail "PQS jar SHA-256 is $actual_sha256, expected $PQS_JAR_SHA256"
}

# run_psql_query <statement timeout ms> <sql>: one unaligned value per row.
run_psql_query() {
  PGCONNECT_TIMEOUT="$PSQL_CONNECT_TIMEOUT_SECONDS" PGOPTIONS="-c statement_timeout=$1" \
    psql --no-psqlrc --quiet --tuples-only --no-align -v ON_ERROR_STOP=1 --command "$2"
}

read_contract_types() {
  run_psql_query "$GUARD_STATEMENT_TIMEOUT_MS" \
    "select coalesce(string_agg(template_fqn, ',' order by template_fqn collate \"C\"), '') from public.__contract_tpe"
}

# read_contract_types_or_empty: the contract types, or "" before PQS creates its schema.
read_contract_types_or_empty() {
  local table_exists
  table_exists="$(run_psql_query "$GUARD_STATEMENT_TIMEOUT_MS" "select to_regclass('public.__contract_tpe') is not null")" ||
    return 1
  case "$table_exists" in
    t) read_contract_types ;;
    f) echo "" ;;
    *) echo "unexpected table check result '$table_exists'" >&2; return 1 ;;
  esac
}

# check_existing_store_filter: an existing store must hold exactly the four templates before PQS writes to it.
check_existing_store_filter() {
  local contract_types
  contract_types="$(read_contract_types_or_empty)" || fail "filter guard query failed"
  case "$(classify_contract_types "$contract_types")" in
    match | empty) return 0 ;;
    *) fail "database holds other contract types: '$contract_types'; use a new database" ;;
  esac
}

check_single_synchronizer() {
  local token response_json header_file
  if (($(wc -c <"$JSON_LEDGER_API_TOKEN_FILE") > MAX_TOKEN_BYTES)); then
    fail "JSON_LEDGER_API_TOKEN_FILE is larger than $MAX_TOKEN_BYTES bytes"
  fi
  token="$(tr -d '\r\n' <"$JSON_LEDGER_API_TOKEN_FILE")"
  [[ "$token" =~ ^[A-Za-z0-9._~+/=-]+$ ]] || fail "JSON_LEDGER_API_TOKEN_FILE does not hold one bearer token"
  # A header file keeps the token out of the process list.
  header_file="$(mktemp)"
  chmod 600 "$header_file"
  printf 'Authorization: Bearer %s\n' "$token" >"$header_file"
  response_json="$(curl -sSf --connect-timeout "$CURL_MAX_SECONDS" --max-time "$CURL_MAX_SECONDS" \
    -H "@$header_file" "$JSON_LEDGER_API_URL/v2/state/connected-synchronizers?party=$GG_PARTY")" || {
    rm -f "$header_file"
    fail "connected-synchronizers request failed"
  }
  rm -f "$header_file"
  check_connected_synchronizers_response "$response_json" "$SYNCHRONIZER_ID" || fail "synchronizer check failed"
}

# probe_pqs_readyz: one /readyz request. Returns 0 when ready.
probe_pqs_readyz() {
  local response_file http_status
  response_file="$(mktemp)"
  http_status="$(curl -sS --connect-timeout "$CURL_MAX_SECONDS" --max-time "$CURL_MAX_SECONDS" -o "$response_file" -w '%{http_code}' \
    "http://$RECOVERY_PQS_HEALTH_ADDRESS:$PQS_HEALTH_PORT/readyz" 2>/dev/null)" || http_status="${http_status:-000}"
  if check_pqs_readyz_response "$http_status" "$(cat "$response_file")" 2>/dev/null; then
    rm -f "$response_file"
    return 0
  fi
  rm -f "$response_file"
  return 1
}

pqs_pid=""

stop_pqs() {
  local waited_seconds
  [[ -n "$pqs_pid" ]] && kill -0 "$pqs_pid" 2>/dev/null || return 0
  kill -TERM "$pqs_pid" 2>/dev/null || true
  for ((waited_seconds = 0; waited_seconds < PQS_STOP_GRACE_SECONDS; waited_seconds++)); do
    kill -0 "$pqs_pid" 2>/dev/null || return 0
    sleep 1
  done
  kill -KILL "$pqs_pid" 2>/dev/null || true
}

check_pqs_running() {
  kill -0 "$pqs_pid" 2>/dev/null || fail "PQS stopped during startup"
}

wait_for_pqs_readyz() {
  local attempt max_attempts=$((${READYZ_TIMEOUT_SECONDS:-120} / POLL_INTERVAL_SECONDS))
  for ((attempt = 1; attempt <= max_attempts; attempt++)); do
    check_pqs_running
    probe_pqs_readyz && return 0
    sleep "$POLL_INTERVAL_SECONDS"
  done
  fail "PQS /readyz not ready after ${READYZ_TIMEOUT_SECONDS:-120}s"
}

# wait_for_filter_guard: retries only while the type table is empty or absent; a mismatch fails at once.
wait_for_filter_guard() {
  local attempt contract_types max_attempts=$((${GUARD_TIMEOUT_SECONDS:-120} / POLL_INTERVAL_SECONDS))
  for ((attempt = 1; attempt <= max_attempts; attempt++)); do
    check_pqs_running
    contract_types="$(read_contract_types_or_empty)" || fail "filter guard query failed"
    case "$(classify_contract_types "$contract_types")" in
      match) return 0 ;;
      mismatch) fail "SECURITY: PQS stores other contract types: '$contract_types'" ;;
    esac
    sleep "$POLL_INTERVAL_SECONDS"
  done
  fail "PQS wrote no contract types after ${GUARD_TIMEOUT_SECONDS:-120}s"
}

start_pqs_sidecar() {
  local pqs_status=0
  check_start_inputs
  check_pqs_jar_digest
  check_single_synchronizer
  check_existing_store_filter
  trap 'stop_pqs' EXIT
  trap 'stop_pqs; exit 143' TERM INT
  # Secrets reach PQS through its environment: PQS_TARGET_POSTGRES_PASSWORD and PQS_PIPELINE_OAUTH_*.
  # Latest seeds an empty store from the active contracts at the ledger end; a store with data resumes at its watermark.
  PQS_TARGET_POSTGRES_PASSWORD="$PGPASSWORD" "${JAVA_BIN:-java}" "-Xmx${PQS_JAVA_MAX_HEAP:-1g}" -jar "$PQS_JAR_PATH" \
    pipeline ledger postgres-document \
    --source-ledger-host "$LEDGER_API_HOST" \
    --source-ledger-port "$LEDGER_API_PORT" \
    --source-ledger-auth OAuth \
    --target-postgres-host "$PGHOST" \
    --target-postgres-port "$PGPORT" \
    --target-postgres-database "$PGDATABASE" \
    --target-postgres-username "$PGUSER" \
    --target-postgres-schema public \
    --target-postgres-appname "$RECOVERY_PQS_APPLICATION_NAME" \
    --pipeline-filter-parties "$GG_PARTY" \
    --pipeline-filter-contracts "$RECOVERY_TEMPLATE_FILTER" \
    --pipeline-filter-metadata "$RECOVERY_TEMPLATE_FILTER" \
    --pipeline-ledger-start Latest \
    --health-address "$RECOVERY_PQS_HEALTH_ADDRESS" \
    --health-port "$PQS_HEALTH_PORT" &
  pqs_pid=$!
  wait_for_pqs_readyz
  wait_for_filter_guard
  echo "pqs_sidecar: PQS ready, filter guard passed (pid $pqs_pid)" >&2
  wait "$pqs_pid" || pqs_status=$?
  pqs_pid=""
  fail "PQS stopped with status $pqs_status"
}

check_pqs_sidecar() {
  local contract_types
  require_variables PQS_HEALTH_PORT
  check_postgres_inputs
  check_tcp_port PQS_HEALTH_PORT "$PQS_HEALTH_PORT" || exit 2
  probe_pqs_readyz || fail "PQS /readyz is not ready"
  contract_types="$(read_contract_types)" || fail "filter guard query failed"
  [[ "$(classify_contract_types "$contract_types")" == match ]] ||
    fail "SECURITY: filter guard failed: '$contract_types'"
  echo "pqs_sidecar: ready, filter guard passed" >&2
}

prune_archived_rows() {
  local contract_types offset_row target_offset latest_offset pruned_offset prune_decision
  require_variables PRUNE_RETENTION_HOURS
  check_postgres_inputs
  check_bounded_integer PRUNE_RETENTION_HOURS "$PRUNE_RETENTION_HOURS" 1 "$RECOVERY_MAX_PRUNE_RETENTION_HOURS" || exit 2
  contract_types="$(read_contract_types)" || fail "filter guard query failed"
  [[ "$(classify_contract_types "$contract_types")" == match ]] ||
    fail "SECURITY: filter guard failed, no prune: '$contract_types'"
  offset_row="$(run_psql_query "$GUARD_STATEMENT_TIMEOUT_MS" \
    "select coalesce(nearest_offset(make_interval(hours => $PRUNE_RETENTION_HOURS))::text, '') || '|' || latest_offset() || '|' || coalesce(pruned_offset()::text, '')")" ||
    fail "offset query failed"
  IFS='|' read -r target_offset latest_offset pruned_offset <<<"$offset_row"
  prune_decision="$(select_prune_offset "$target_offset" "$latest_offset" "$pruned_offset")" || fail "offset query gave '$offset_row'"
  if [[ "$prune_decision" == skip:* ]]; then
    echo "pqs_sidecar: prune $prune_decision" >&2
    return 0
  fi
  run_psql_query "$PRUNE_STATEMENT_TIMEOUT_MS" "select * from prune_archived_to_offset($prune_decision)" >&2 ||
    fail "prune_archived_to_offset($prune_decision) failed"
  echo "pqs_sidecar: pruned archived rows to offset $prune_decision" >&2
}

(($# == 1)) || usage_error "expected one subcommand"
case "$1" in
  start) start_pqs_sidecar ;;
  check) check_pqs_sidecar ;;
  prune) prune_archived_rows ;;
  *) usage_error "unknown subcommand '$1'" ;;
esac
