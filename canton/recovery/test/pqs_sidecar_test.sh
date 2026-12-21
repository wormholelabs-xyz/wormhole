#!/usr/bin/env bash
# Table-driven test of pqs_sidecar_lib.sh and pqs_sidecar.sh with stub psql, curl and java. Needs bash and jq.
# Usage: canton/recovery/test/pqs_sidecar_test.sh
set -uo pipefail
RECOVERY_TEST_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly RECOVERY_TEST_DIR
readonly SIDECAR_SCRIPT="$RECOVERY_TEST_DIR/../pqs_sidecar.sh"
# shellcheck source=SCRIPTDIR/../pqs_sidecar_lib.sh
source "$RECOVERY_TEST_DIR/../pqs_sidecar_lib.sh"

failure_count=0
work_dir="$(mktemp -d)"
trap 'rm -rf "$work_dir"' EXIT

# check_case <case-name> <expected-status> <expected-stdout or "-"> <stderr-fragment or "-"> <command...>
check_case() {
  local case_name="$1" expected_status="$2" expected_stdout="$3" stderr_fragment="$4" actual_status=0 actual_stdout
  shift 4
  actual_stdout="$("$@" 2>"$work_dir/stderr")" || actual_status=$?
  if [[ "$actual_status" != "$expected_status" ]]; then
    echo "FAIL: $case_name: status $actual_status, expected $expected_status ($(head -c 400 "$work_dir/stderr"))" >&2
    failure_count=$((failure_count + 1))
    return
  fi
  if [[ "$expected_stdout" != "-" && "$actual_stdout" != "$expected_stdout" ]]; then
    echo "FAIL: $case_name: output '$actual_stdout', expected '$expected_stdout'" >&2
    failure_count=$((failure_count + 1))
    return
  fi
  if [[ "$stderr_fragment" != "-" ]] && ! grep -qF -- "$stderr_fragment" "$work_dir/stderr"; then
    echo "FAIL: $case_name: stderr '$(head -c 400 "$work_dir/stderr")' lacks '$stderr_fragment'" >&2
    failure_count=$((failure_count + 1))
    return
  fi
  echo "ok: $case_name"
}

# repeat_character <character> <count>
repeat_character() { printf "%${2}s" "" | tr ' ' "$1"; }
GG_PARTY_SAMPLE="guardianGovernance::1220$(repeat_character a 64)"
SYNCHRONIZER_SAMPLE="global-domain::1220$(repeat_character c 64)"
OTHER_SYNCHRONIZER_SAMPLE="other-domain::1220$(repeat_character d 64)"
readonly GG_PARTY_SAMPLE SYNCHRONIZER_SAMPLE OTHER_SYNCHRONIZER_SAMPLE

# ---- Library: filter guard comparison ----
readonly TYPE_REPLAY_NODE='wormhole-core-bridge:Wormhole.Core.Replay:GuardianGovernanceReplayNode'
readonly TYPE_CORE_STATE='wormhole-core-bridge:Wormhole.Core.State:CoreState'
readonly TYPE_EMITTER_REGISTRY='wormhole-core-bridge:Wormhole.Core.State:EmitterRegistry'
readonly TYPE_ROOT_REGISTRY='wormhole-core-bridge:Wormhole.Core.State:ReplayRootRegistry'
readonly TYPE_EMITTER='wormhole-core-bridge:Wormhole.Core.State:Emitter'
readonly FOUR_TYPES="$TYPE_REPLAY_NODE,$TYPE_CORE_STATE,$TYPE_EMITTER_REGISTRY,$TYPE_ROOT_REGISTRY"

# Columns: case | comma-joined template_fqn list | expected classification
readonly CONTRACT_TYPE_CASES=(
  "exactly the four types|$FOUR_TYPES|match"
  "no types yet||empty"
  "filter typo drops CoreState|$TYPE_REPLAY_NODE,$TYPE_EMITTER_REGISTRY,$TYPE_ROOT_REGISTRY|mismatch"
  "one type only|$TYPE_REPLAY_NODE|mismatch"
  "wildcard adds Emitter|$TYPE_REPLAY_NODE,$TYPE_CORE_STATE,$TYPE_EMITTER,$TYPE_EMITTER_REGISTRY,$TYPE_ROOT_REGISTRY|mismatch"
  "same four in another order|$TYPE_CORE_STATE,$TYPE_REPLAY_NODE,$TYPE_EMITTER_REGISTRY,$TYPE_ROOT_REGISTRY|mismatch"
  "four types twice|$FOUR_TYPES,$FOUR_TYPES|mismatch"
  "other package name|${FOUR_TYPES//wormhole-core-bridge:/lookalike-core:}|mismatch"
  "trailing comma|$FOUR_TYPES,|mismatch"
  "trailing space|$FOUR_TYPES |mismatch"
)
for contract_type_case in "${CONTRACT_TYPE_CASES[@]}"; do
  IFS='|' read -r case_name contract_types expected_classification <<<"$contract_type_case"
  check_case "classify_contract_types: $case_name" 0 "$expected_classification" - classify_contract_types "$contract_types"
done

# ---- Library: prune offset selection ----
# Columns: case | target | latest | pruned | expected status | expected stdout
readonly PRUNE_OFFSET_CASES=(
  "target below latest, never pruned|100|200||0|100"
  "target below latest, above pruned|150|200|100|0|150"
  "no transaction older than retention||200||0|skip: no transaction is older than the retention"
  "target equals latest|200|200||0|skip: target offset 200 is not below the latest offset 200"
  "target above latest|201|200||0|skip: target offset 201 is not below the latest offset 200"
  "target equals pruned|100|200|100|0|skip: already pruned to offset 100"
  "target below pruned|99|200|100|0|skip: already pruned to offset 100"
  "latest empty|100|||1|"
  "latest not a number|100|abc||1|"
  "target not a number|1e3|200||1|"
  "pruned not a number|100|200|-1|1|"
)
for prune_offset_case in "${PRUNE_OFFSET_CASES[@]}"; do
  IFS='|' read -r case_name target_offset latest_offset pruned_offset expected_status expected_stdout <<<"$prune_offset_case"
  [[ "$expected_status" == 0 ]] || expected_stdout="-"
  check_case "select_prune_offset: $case_name" "$expected_status" "$expected_stdout" - \
    select_prune_offset "$target_offset" "$latest_offset" "$pruned_offset"
done

# ---- Library: synchronizer and readyz responses ----
synchronizer_entry() { printf '{"synchronizerAlias":"global","synchronizerId":"%s","permission":"PARTICIPANT_PERMISSION_CONFIRMATION"}' "$1"; }
ONE_SYNCHRONIZER_JSON="{\"connectedSynchronizers\":[$(synchronizer_entry "$SYNCHRONIZER_SAMPLE")]}"
TWO_SYNCHRONIZERS_JSON="{\"connectedSynchronizers\":[$(synchronizer_entry "$SYNCHRONIZER_SAMPLE"),$(synchronizer_entry "$OTHER_SYNCHRONIZER_SAMPLE")]}"
readonly ONE_SYNCHRONIZER_JSON TWO_SYNCHRONIZERS_JSON

# Columns: case | response | expected status | stderr fragment
readonly SYNCHRONIZER_CASES=(
  "one expected synchronizer|$ONE_SYNCHRONIZER_JSON|0|-"
  "two synchronizers|$TWO_SYNCHRONIZERS_JSON|1|on 2 synchronizers, expected exactly 1"
  "no synchronizer|{\"connectedSynchronizers\":[]}|1|on 0 synchronizers, expected exactly 1"
  "other synchronizer|{\"connectedSynchronizers\":[$(synchronizer_entry "$OTHER_SYNCHRONIZER_SAMPLE")]}|1|is not the configured"
  "no array|{\"connectedSynchronizers\":{}}|1|no connectedSynchronizers array"
  "not json|<html>|1|no connectedSynchronizers array"
  "id not a string|{\"connectedSynchronizers\":[{\"synchronizerId\":7}]}|1|no synchronizerId string"
)
for synchronizer_case in "${SYNCHRONIZER_CASES[@]}"; do
  IFS='|' read -r case_name response_json expected_status stderr_fragment <<<"$synchronizer_case"
  check_case "check_connected_synchronizers_response: $case_name" "$expected_status" - "$stderr_fragment" \
    check_connected_synchronizers_response "$response_json" "$SYNCHRONIZER_SAMPLE"
done

readonly READYZ_UP_JSON='{"grpc_up":true,"jdbc_connection_pool_up":true,"stream_up":true}'
# Columns: case | http status | response | expected status
readonly READYZ_CASES=(
  "all up|200|$READYZ_UP_JSON|0"
  "stream down|200|{\"grpc_up\":true,\"jdbc_connection_pool_up\":true,\"stream_up\":false}|1"
  "stream missing|200|{\"grpc_up\":true,\"jdbc_connection_pool_up\":true}|1"
  "stream up as text|200|{\"grpc_up\":true,\"jdbc_connection_pool_up\":true,\"stream_up\":\"true\"}|1"
  "http 503|503|$READYZ_UP_JSON|1"
  "no connection|000||1"
)
for readyz_case in "${READYZ_CASES[@]}"; do
  IFS='|' read -r case_name http_status response_json expected_status <<<"$readyz_case"
  check_case "check_pqs_readyz_response: $case_name" "$expected_status" - - \
    check_pqs_readyz_response "$http_status" "$response_json"
done

# ---- Library: input checks ----
# Columns: case | function | argument | expected status
readonly INPUT_CASES=(
  "party ok|check_party_or_synchronizer_id GG_PARTY|$GG_PARTY_SAMPLE|0"
  "party wildcard|check_party_or_synchronizer_id GG_PARTY|*|1"
  "party with filter operator|check_party_or_synchronizer_id GG_PARTY|$GG_PARTY_SAMPLE & *|1"
  "party short fingerprint|check_party_or_synchronizer_id GG_PARTY|guardianGovernance::1220aa|1"
  "party uppercase hex|check_party_or_synchronizer_id GG_PARTY|guardianGovernance::1220$(repeat_character A 64)|1"
  "sha256 ok|check_sha256_hex PQS_JAR_SHA256|$(repeat_character f 64)|0"
  "sha256 63 characters|check_sha256_hex PQS_JAR_SHA256|$(repeat_character f 63)|1"
  "sha256 65 characters|check_sha256_hex PQS_JAR_SHA256|$(repeat_character f 65)|1"
  "port 1|check_tcp_port PORT|1|0"
  "port 65535|check_tcp_port PORT|65535|0"
  "port 0|check_tcp_port PORT|0|1"
  "port 65536|check_tcp_port PORT|65536|1"
  "url https|check_json_ledger_api_url|https://participant.example.com:7575|0"
  "url loopback http|check_json_ledger_api_url|http://localhost:3975|0"
  "url remote http|check_json_ledger_api_url|http://participant.example.com|1"
  "url with path|check_json_ledger_api_url|https://participant.example.com/v2|1"
  "url with credentials|check_json_ledger_api_url|https://user:secret@participant.example.com|1"
  "heap 512m|check_java_max_heap|512m|0"
  "heap 2g|check_java_max_heap|2g|0"
  "heap 65g|check_java_max_heap|65g|1"
  "heap without unit|check_java_max_heap|512|1"
  "host name|check_hostname HOST|db.internal|0"
  "host with scheme|check_hostname HOST|tcp://db.internal|1"
)
for input_case in "${INPUT_CASES[@]}"; do
  IFS='|' read -r case_name check_command check_argument expected_status <<<"$input_case"
  # shellcheck disable=SC2086 # The command column holds the function and its label.
  check_case "input: $case_name" "$expected_status" - - $check_command "$check_argument"
done

# ---- Script: stub psql, curl and java ----
stub_dir="$work_dir/stubs"
mkdir -p "$stub_dir"
cat >"$stub_dir/psql" <<'STUB'
#!/usr/bin/env bash
sql=""
while (($# > 0)); do
  [[ "$1" == --command ]] && { sql="$2"; shift; }
  shift
done
echo "$sql" >>"$STUB_PSQL_LOG"
case "$sql" in
  *to_regclass*)
    # STUB_TABLE_ABSENT_CALLS: the number of first table checks that report no table.
    table_check_count=$(($(wc -l <"$STUB_PSQL_LOG" | tr -d ' ')))
    if ((table_check_count <= ${STUB_TABLE_ABSENT_CALLS:-0})); then echo f; else echo t; fi ;;
  *string_agg*) echo "$STUB_CONTRACT_TYPES" ;;
  *nearest_offset*) echo "$STUB_OFFSET_ROW" ;;
  *prune_archived_to_offset*) echo "pruned" ;;
  *) echo "unexpected sql: $sql" >&2; exit 3 ;;
esac
STUB
cat >"$stub_dir/curl" <<'STUB'
#!/usr/bin/env bash
output_file="" url=""
while (($# > 0)); do
  case "$1" in
    -o) output_file="$2"; shift ;;
    -H) [[ "$2" == @* ]] && cp "${2#@}" "$STUB_HEADER_COPY"; shift ;;
    --max-time | --connect-timeout | -w) shift ;;
    http*) url="$1" ;;
  esac
  shift
done
echo "$url" >>"$STUB_CURL_LOG"
case "$url" in
  */v2/state/connected-synchronizers\?party=*) echo "$STUB_SYNCHRONIZERS_JSON" ;;
  */readyz) echo "$STUB_READYZ_JSON" >"$output_file"; printf '%s' "${STUB_READYZ_STATUS:-200}" ;;
  *) exit 7 ;;
esac
STUB
cat >"$stub_dir/java" <<'STUB'
#!/usr/bin/env bash
echo "$$" >"$STUB_JAVA_PID_FILE"
printf '%s\n' "$@" >"$STUB_JAVA_ARGS_FILE"
echo "password=${PQS_TARGET_POSTGRES_PASSWORD:-}" >>"$STUB_JAVA_ARGS_FILE"
exec sleep "${STUB_JAVA_SECONDS:-300}"
STUB
chmod +x "$stub_dir/psql" "$stub_dir/curl" "$stub_dir/java"

stub_jar="$work_dir/pqs.jar"
echo "stub jar" >"$stub_jar"
stub_jar_sha256="$(if command -v sha256sum >/dev/null; then sha256sum "$stub_jar"; else shasum -a 256 "$stub_jar"; fi | cut -d' ' -f1)"
token_file="$work_dir/token"
echo "header.claims.signature" >"$token_file"

# run_sidecar <subcommand or ""> [NAME=value...]: runs the script in a clean environment with the stubs first in PATH.
run_sidecar() {
  local subcommand="$1"
  shift
  rm -f "$work_dir/java.pid" "$work_dir/java.args" "$work_dir/header"
  : >"$work_dir/psql.log"
  : >"$work_dir/curl.log"
  env -i PATH="$stub_dir:/usr/bin:/bin:/usr/local/bin:/opt/homebrew/bin" HOME="$work_dir" \
    STUB_PSQL_LOG="$work_dir/psql.log" STUB_CURL_LOG="$work_dir/curl.log" STUB_HEADER_COPY="$work_dir/header" \
    STUB_JAVA_PID_FILE="$work_dir/java.pid" STUB_JAVA_ARGS_FILE="$work_dir/java.args" \
    STUB_CONTRACT_TYPES="$FOUR_TYPES" STUB_SYNCHRONIZERS_JSON="$ONE_SYNCHRONIZER_JSON" STUB_READYZ_JSON="$READYZ_UP_JSON" \
    PGHOST=db.internal PGPORT=5432 PGDATABASE=pqs_recovery_a PGUSER=pqs_recovery_a PGPASSWORD=postgres-secret \
    PQS_JAR_PATH="$stub_jar" PQS_JAR_SHA256="$stub_jar_sha256" GG_PARTY="$GG_PARTY_SAMPLE" \
    SYNCHRONIZER_ID="$SYNCHRONIZER_SAMPLE" LEDGER_API_HOST=participant.internal LEDGER_API_PORT=5001 \
    JSON_LEDGER_API_URL=https://participant.internal:7575 JSON_LEDGER_API_TOKEN_FILE="$token_file" PQS_HEALTH_PORT=8080 \
    PQS_PIPELINE_OAUTH_ACCESSTOKEN=pqs-token JAVA_BIN="$stub_dir/java" READYZ_TIMEOUT_SECONDS=10 GUARD_TIMEOUT_SECONDS=10 \
    "$@" bash "$SIDECAR_SCRIPT" ${subcommand:+"$subcommand"}
}

# check_java_stopped <case-name>: fails the case when the java stub of the last run is alive.
check_java_stopped() {
  local java_pid
  [[ -s "$work_dir/java.pid" ]] || return 0
  java_pid="$(cat "$work_dir/java.pid")"
  if kill -0 "$java_pid" 2>/dev/null; then
    echo "FAIL: $1: PQS stub still runs" >&2
    kill -KILL "$java_pid" 2>/dev/null || true
    failure_count=$((failure_count + 1))
  fi
}

# check_java_not_started <case-name>
check_java_not_started() {
  if [[ -e "$work_dir/java.pid" ]]; then
    echo "FAIL: $1: PQS started" >&2
    check_java_stopped "$1"
    failure_count=$((failure_count + 1))
  fi
}

# Columns: case | subcommand | expected status | stderr fragment | NAME=value overrides (space separated, "-" for none)
readonly START_REFUSAL_CASES=(
  "no subcommand||2|expected one subcommand|-"
  "unknown subcommand|serve|2|unknown subcommand 'serve'|-"
  "missing jar path|start|2|missing required variables: PQS_JAR_PATH|PQS_JAR_PATH="
  "missing party and synchronizer|start|2|missing required variables: GG_PARTY SYNCHRONIZER_ID|GG_PARTY= SYNCHRONIZER_ID="
  "wildcard party|start|2|GG_PARTY is not|GG_PARTY=*"
  "filter override in environment|start|2|PQS_PIPELINE_FILTER_CONTRACTS is set|PQS_PIPELINE_FILTER_CONTRACTS=*"
  "metadata override in environment|start|2|PQS_PIPELINE_FILTER_METADATA is set|PQS_PIPELINE_FILTER_METADATA=*"
  "config file override|start|2|PQS_CONFIG is set|PQS_CONFIG=/tmp/pqs.conf"
  "system property override|start|2|JAVA_TOOL_OPTIONS is set|JAVA_TOOL_OPTIONS=-Dpipeline.filter.contracts=*"
  "token and client credentials|start|2|not both|PQS_PIPELINE_OAUTH_CLIENTID=client"
  "no Ledger API credential|start|2|missing required variables: PQS_PIPELINE_OAUTH_CLIENTID|PQS_PIPELINE_OAUTH_ACCESSTOKEN="
  "plain http token endpoint|start|2|not an https URL|PQS_PIPELINE_OAUTH_ACCESSTOKEN= PQS_PIPELINE_OAUTH_CLIENTID=c PQS_PIPELINE_OAUTH_CLIENTSECRET=s PQS_PIPELINE_OAUTH_ENDPOINT=http://idp"
  "readyz timeout above maximum|start|2|READYZ_TIMEOUT_SECONDS is not an integer from 10 to 600|READYZ_TIMEOUT_SECONDS=601"
  "database name with quote|start|2|PGDATABASE is not|PGDATABASE=pqs'x"
  "remote plain http JSON API|start|2|JSON_LEDGER_API_URL is not|JSON_LEDGER_API_URL=http://participant.internal:7575"
  "jar digest mismatch|start|1|PQS jar SHA-256 is|PQS_JAR_SHA256=$(repeat_character 0 64)"
  "two synchronizers|start|1|on 2 synchronizers, expected exactly 1|STUB_SYNCHRONIZERS_JSON=$TWO_SYNCHRONIZERS_JSON"
  "other synchronizer|start|1|is not the configured|SYNCHRONIZER_ID=$OTHER_SYNCHRONIZER_SAMPLE"
  "existing store with other types|start|1|use a new database|STUB_CONTRACT_TYPES=$TYPE_REPLAY_NODE"
)
for start_refusal_case in "${START_REFUSAL_CASES[@]}"; do
  IFS='|' read -r case_name subcommand expected_status stderr_fragment overrides <<<"$start_refusal_case"
  override_arguments=()
  [[ "$overrides" == "-" ]] || read -r -a override_arguments <<<"$overrides"
  check_case "start refuses: $case_name" "$expected_status" - "$stderr_fragment" \
    run_sidecar "$subcommand" "${override_arguments[@]}"
  check_java_not_started "start refuses: $case_name"
done

check_case "start: filter guard mismatch after start stops PQS" 1 - "SECURITY: PQS stores other contract types" \
  run_sidecar start STUB_TABLE_ABSENT_CALLS=1 STUB_CONTRACT_TYPES="$FOUR_TYPES,$TYPE_EMITTER"
check_java_stopped "start: filter guard mismatch after start stops PQS"

check_case "start: guard passes, then PQS exits" 1 - "PQS stopped with status 0" \
  run_sidecar start STUB_JAVA_SECONDS=3
if ! grep -qF "filter guard passed" "$work_dir/stderr"; then
  echo "FAIL: start: guard passes: stderr lacks the pass line" >&2
  failure_count=$((failure_count + 1))
fi
check_java_stopped "start: guard passes, then PQS exits"
for expected_pqs_argument in \
  "--pipeline-filter-parties" "$GG_PARTY_SAMPLE" \
  "--pipeline-filter-contracts" "--pipeline-filter-metadata" "$RECOVERY_TEMPLATE_FILTER" \
  "--pipeline-ledger-start" "Latest" "--target-postgres-appname" "$RECOVERY_PQS_APPLICATION_NAME" \
  "--health-address" "127.0.0.1" "password=postgres-secret"; do
  if ! grep -qxF -- "$expected_pqs_argument" "$work_dir/java.args"; then
    echo "FAIL: start: PQS argument '$expected_pqs_argument' missing" >&2
    failure_count=$((failure_count + 1))
  fi
done
if grep -qF -- "postgres-secret" <(grep -v '^password=' "$work_dir/java.args"); then
  echo "FAIL: start: Postgres password is on the PQS command line" >&2
  failure_count=$((failure_count + 1))
fi
if ! grep -qxF "Authorization: Bearer header.claims.signature" "$work_dir/header"; then
  echo "FAIL: start: synchronizer request did not send the token header file" >&2
  failure_count=$((failure_count + 1))
fi

check_case "start: readyz never ready stops PQS" 1 - "PQS /readyz not ready after 10s" \
  run_sidecar start STUB_READYZ_STATUS=503
check_java_stopped "start: readyz never ready stops PQS"

# ---- Script: check ----
check_case "check: ready and guard passes" 0 - "ready, filter guard passed" run_sidecar check
check_case "check: readyz down" 1 - "PQS /readyz is not ready" run_sidecar check STUB_READYZ_STATUS=503
check_case "check: guard fails" 1 - "SECURITY: filter guard failed" run_sidecar check STUB_CONTRACT_TYPES="$TYPE_REPLAY_NODE"
check_case "check: missing health port" 2 - "missing required variables: PQS_HEALTH_PORT" run_sidecar check PQS_HEALTH_PORT=

# ---- Script: prune ----
# Columns: case | retention hours | offset row | expected status | stderr fragment | prune call expected (yes/no)
readonly PRUNE_CASES=(
  "prunes to the retention offset|168|100|200||0|pruned archived rows to offset 100|yes"
  "skips without old transactions|168||200||0|prune skip: no transaction is older than the retention|no"
  "skips when already pruned|168|100|200|100|0|prune skip: already pruned to offset 100|no"
  "skips at the latest offset|168|200|200||0|is not below the latest offset|no"
  "retention zero|0|100|200||2|PRUNE_RETENTION_HOURS is not an integer from 1 to 8760|no"
  "retention above maximum|8761|100|200||2|PRUNE_RETENTION_HOURS is not an integer from 1 to 8760|no"
  "retention not a number|1h|100|200||2|PRUNE_RETENTION_HOURS is not an integer|no"
  "malformed offset row|168|x|200||1|offset query gave|no"
)
for prune_case in "${PRUNE_CASES[@]}"; do
  IFS='|' read -r case_name retention_hours target_offset latest_offset pruned_offset expected_status stderr_fragment prune_call_expected \
    <<<"$prune_case"
  check_case "prune: $case_name" "$expected_status" - "$stderr_fragment" \
    run_sidecar prune PRUNE_RETENTION_HOURS="$retention_hours" STUB_OFFSET_ROW="$target_offset|$latest_offset|$pruned_offset"
  prune_call_found=no
  grep -qF "prune_archived_to_offset(" "$work_dir/psql.log" && prune_call_found=yes
  if [[ "$prune_call_found" != "$prune_call_expected" ]]; then
    echo "FAIL: prune: $case_name: prune call $prune_call_found, expected $prune_call_expected" >&2
    failure_count=$((failure_count + 1))
  fi
done
check_case "prune: guard fails, no prune" 1 - "SECURITY: filter guard failed, no prune" \
  run_sidecar prune PRUNE_RETENTION_HOURS=168 STUB_OFFSET_ROW="100|200|" STUB_CONTRACT_TYPES="$TYPE_REPLAY_NODE"
if grep -qF "prune_archived_to_offset(" "$work_dir/psql.log"; then
  echo "FAIL: prune: guard fails, no prune: prune ran" >&2
  failure_count=$((failure_count + 1))
fi

if ((failure_count > 0)); then
  echo "$failure_count failure(s)" >&2
  exit 1
fi
echo "all pqs_sidecar cases passed"
