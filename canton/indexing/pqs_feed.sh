#!/usr/bin/env bash
# PQS feed of the guardianGovernance view for Wormholescan. Runbook: docs/canton_wormholescan_feed.md.
#
# Usage:
#   pqs_feed.sh start      Check the inputs, the PQS jar, the ledger user and the history of the feed schema, then run
#                          PQS in the foreground. Exits 3 when the feed schema ends before the pruned offset of the
#                          participant (a history gap): Wormholescan then gives the feed a new database. With a token
#                          file, PQS stops 5 minutes before the token expires (exit 124); run start under a restart
#                          policy that also restarts on success, and renew the file before then.
#   pqs_feed.sh heartbeat  One /readyz probe and one ledger-end read, then one row in the Wormholescan heartbeat table.
#                          Run it every 30 seconds. Exits 1 when PQS is not ready or the ledger end is not readable.
#
# Ledger credential (exactly one), used by PQS and by this script, so the checked user is the PQS user:
#   LEDGER_ACCESS_TOKEN_FILE, or PQS_OAUTH_TOKEN_ENDPOINT (https) + PQS_OAUTH_CLIENT_ID + PQS_OAUTH_CLIENT_SECRET_FILE.
#   Optional with the client credentials: PQS_OAUTH_CAFILE, the CA bundle of the token endpoint, and PQS_OAUTH_SCOPE,
#   the scope that PQS requests (PQS default: daml_ledger_api; None requests no scope).
# Both commands: JSON_LEDGER_API_URL, PQS_HEALTH_PORT, FEED_ID, WHSCAN_PGHOST, WHSCAN_PGPORT, WHSCAN_PGDATABASE,
#   WHSCAN_PGSSLROOTCERT.
# start: PQS_JAR_PATH, PQS_JAR_SHA256, GG_PARTY, LEDGER_API_HOST, LEDGER_API_PORT, WHSCAN_PQS_PGUSER,
#   WHSCAN_PQS_PGPASSWORD_FILE, WHSCAN_PQS_SCHEMA. LEDGER_API_CAFILE unless LEDGER_API_HOST is localhost or
#   127.0.0.1; optional LEDGER_API_CLIENT_CERT_FILE and LEDGER_API_CLIENT_KEY_FILE for mutual TLS.
# heartbeat: WHSCAN_HEARTBEAT_PGUSER, WHSCAN_HEARTBEAT_PGPASSWORD_FILE.
# Optional for both: JSON_LEDGER_API_CAFILE, the CA bundle of an https JSON_LEDGER_API_URL.
#
# SECURITY: the guardian prunes its participant on its own schedule (docs/canton_guardian_operations.md section 8.1).
# The feed never delays pruning, so a stopped or compromised Wormholescan cannot make the guardian keep history.
set -euo pipefail

readonly CURL_CONNECT_SECONDS=5
readonly CURL_MAX_SECONDS=10
readonly PSQL_CONNECT_TIMEOUT_SECONDS=10
readonly PSQL_STATEMENT_TIMEOUT=10s
readonly EXIT_HISTORY_GAP=3
# A token file credential: PQS stops this long before the token expires, and start refuses a token with less left.
readonly TOKEN_EXPIRY_MARGIN_SECONDS=300
readonly TOKEN_MIN_REMAINING_SECONDS=600
readonly PQS_STOP_GRACE=30s
readonly MAX_SECRET_BYTES=16384
readonly PQS_JAVA_MAX_HEAP=1g
# The templates Wormholescan reads. Their exercises need the tree data source.
readonly PQS_TEMPLATE_FILTER="Wormhole.Core.State.Emitter | Wormhole.Core.State.CoreState | Wormhole.Ntt.Manager.NttManager"
# Inputs of this script that start with PQS_. Every other PQS_* variable can override a fixed PQS flag.
readonly SCRIPT_PQS_VARIABLES=" PQS_JAR_PATH PQS_JAR_SHA256 PQS_HEALTH_PORT PQS_OAUTH_TOKEN_ENDPOINT PQS_OAUTH_CLIENT_ID PQS_OAUTH_CLIENT_SECRET_FILE PQS_OAUTH_CAFILE PQS_OAUTH_SCOPE "
readonly JAVA_OVERRIDE_VARIABLES=(JAVA_TOOL_OPTIONS _JAVA_OPTIONS JDK_JAVA_OPTIONS)

fail() {
  echo "pqs_feed: $*" >&2
  exit 1
}

usage_error() {
  echo "pqs_feed: $*" >&2
  echo "usage: pqs_feed.sh start|heartbeat" >&2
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

# check_pattern <name> <regex> <description>
check_pattern() {
  [[ "${!1}" =~ $2 ]] || usage_error "$1 is not $3: '${!1}'"
}

# read_secret_file <name of the variable that holds the path>: the file content without the final newline.
read_secret_file() {
  local path="${!1}" content
  [[ -f "$path" && -r "$path" ]] || usage_error "$1 is not a readable file: '$path'"
  (($(wc -c <"$path") <= MAX_SECRET_BYTES)) || usage_error "$1 is larger than $MAX_SECRET_BYTES bytes"
  content="$(<"$path")"
  [[ -n "$content" ]] || usage_error "$1 is empty"
  printf '%s' "$content"
}

check_common_inputs() {
  require_variables JSON_LEDGER_API_URL PQS_HEALTH_PORT FEED_ID WHSCAN_PGHOST WHSCAN_PGPORT WHSCAN_PGDATABASE \
    WHSCAN_PGSSLROOTCERT
  check_pattern JSON_LEDGER_API_URL '^(https://[A-Za-z0-9.-]+|http://(localhost|127\.0\.0\.1))(:[0-9]{1,5})?$' \
    "an https URL, or http on localhost, without a path"
  check_pattern PQS_HEALTH_PORT '^[1-9][0-9]{0,4}$' "a TCP port"
  check_pattern FEED_ID '^[a-z0-9][a-z0-9-]{0,47}$' "a feed id of lowercase letters, digits and hyphens"
  check_pattern WHSCAN_PGHOST '^[A-Za-z0-9]([A-Za-z0-9.-]{0,252})$' "a host name"
  check_pattern WHSCAN_PGPORT '^[1-9][0-9]{0,4}$' "a TCP port"
  check_pattern WHSCAN_PGDATABASE '^[a-z_][a-z0-9_]{0,62}$' "a lowercase Postgres identifier"
  [[ -f "$WHSCAN_PGSSLROOTCERT" ]] || usage_error "WHSCAN_PGSSLROOTCERT is not a file: '$WHSCAN_PGSSLROOTCERT'"
  if [[ -n "${JSON_LEDGER_API_CAFILE:-}" ]]; then
    [[ -f "$JSON_LEDGER_API_CAFILE" ]] || usage_error "JSON_LEDGER_API_CAFILE is not a file: '$JSON_LEDGER_API_CAFILE'"
    [[ "$JSON_LEDGER_API_URL" == https://* ]] || usage_error "JSON_LEDGER_API_CAFILE needs an https JSON_LEDGER_API_URL"
  fi
  if [[ -n "${LEDGER_ACCESS_TOKEN_FILE:-}" ]]; then
    if [[ -n "${PQS_OAUTH_TOKEN_ENDPOINT:-}${PQS_OAUTH_CLIENT_ID:-}${PQS_OAUTH_CLIENT_SECRET_FILE:-}" ]]; then
      usage_error "set LEDGER_ACCESS_TOKEN_FILE or the PQS_OAUTH_* client credentials, not both"
    fi
    return 0
  fi
  require_variables PQS_OAUTH_TOKEN_ENDPOINT PQS_OAUTH_CLIENT_ID PQS_OAUTH_CLIENT_SECRET_FILE
  check_pattern PQS_OAUTH_TOKEN_ENDPOINT '^https://[^[:space:]]+$' "an https URL"
  [[ -z "${PQS_OAUTH_CAFILE:-}" || -f "$PQS_OAUTH_CAFILE" ]] || usage_error "PQS_OAUTH_CAFILE is not a file: '$PQS_OAUTH_CAFILE'"
  [[ -z "${PQS_OAUTH_SCOPE:-}" ]] || check_pattern PQS_OAUTH_SCOPE '^[A-Za-z0-9._:/-]+$' "one scope name, or None"
}

PRIVATE_DIR="$(umask 077 && mktemp -d)"
readonly PRIVATE_DIR
trap 'rm -rf "$PRIVATE_DIR"' EXIT

# private_file <content>: a file in PRIVATE_DIR (mode 700, removed on exit) that holds the content.
private_file() {
  local path
  path="$(umask 077 && mktemp "$PRIVATE_DIR/secret.XXXXXX")"
  printf '%s' "$1" >"$path"
  printf '%s' "$path"
}

# ledger_access_token: the token of the ledger credential.
ledger_access_token() {
  if [[ -n "${LEDGER_ACCESS_TOKEN_FILE:-}" ]]; then
    read_secret_file LEDGER_ACCESS_TOKEN_FILE
    return
  fi
  local request_file response token ca_flags=()
  [[ -z "${PQS_OAUTH_CAFILE:-}" ]] || ca_flags=(--cacert "$PQS_OAUTH_CAFILE")
  request_file="$(private_file "grant_type=client_credentials&client_id=$(jq -rn --arg value "$PQS_OAUTH_CLIENT_ID" '$value|@uri')&client_secret=$(jq -rn --arg value "$(read_secret_file PQS_OAUTH_CLIENT_SECRET_FILE)" '$value|@uri')")"
  response="$(curl -sS --fail --connect-timeout "$CURL_CONNECT_SECONDS" --max-time "$CURL_MAX_SECONDS" ${ca_flags[@]+"${ca_flags[@]}"} --data "@$request_file" "$PQS_OAUTH_TOKEN_ENDPOINT")" \
    || fail "cannot get a token from $PQS_OAUTH_TOKEN_ENDPOINT"
  token="$(jq -er '.access_token | select(type == "string" and length > 0)' <<<"$response")" \
    || fail "the token response has no access_token"
  printf '%s' "$token"
}

# token_expiry <token>: the exp claim of a JWT, in Unix seconds, or nothing for a token without one (an opaque token).
token_expiry() {
  local claims_segment padding
  [[ "$1" =~ ^[A-Za-z0-9_-]+\.([A-Za-z0-9_-]+)\.[A-Za-z0-9_-]*$ ]] || return 0
  claims_segment="$(printf '%s' "${BASH_REMATCH[1]}" | tr '_-' '/+')"
  padding=$(((4 - ${#claims_segment} % 4) % 4))
  claims_segment+="$(printf '%*s' "$padding" '' | tr ' ' '=')"
  printf '%s' "$claims_segment" | base64 -d 2>/dev/null \
    | jq -r 'if type == "object" and (.exp | type) == "number" then .exp | floor else empty end' 2>/dev/null || true
}

# token_run_seconds <token>: how long PQS may run with a token from LEDGER_ACCESS_TOKEN_FILE, or nothing when the token
# has no expiry. PQS cannot renew such a token: after the expiry its ledger calls fail, and the feed stops while PQS
# still runs. Thus PQS stops TOKEN_EXPIRY_MARGIN_SECONDS before the expiry, and the restart policy of the service runs
# start again, which reads the file again.
token_run_seconds() {
  local expiry remaining
  expiry="$(token_expiry "$1")"
  [[ -n "$expiry" ]] || return 0
  remaining=$((expiry - $(date +%s)))
  ((remaining >= TOKEN_MIN_REMAINING_SECONDS)) \
    || fail "the token of LEDGER_ACCESS_TOKEN_FILE expires in ${remaining}s; renew it (at least ${TOKEN_MIN_REMAINING_SECONDS}s)"
  echo $((remaining - TOKEN_EXPIRY_MARGIN_SECONDS))
}

# ledger_get <path> <token>: the JSON body of a JSON Ledger API GET.
ledger_get() {
  local header_file ca_flags=()
  header_file="$(private_file "Authorization: Bearer $2")"
  [[ -z "${JSON_LEDGER_API_CAFILE:-}" ]] || ca_flags=(--cacert "$JSON_LEDGER_API_CAFILE")
  curl -sS --fail --connect-timeout "$CURL_CONNECT_SECONDS" --max-time "$CURL_MAX_SECONDS" \
    ${ca_flags[@]+"${ca_flags[@]}"} -H "@$header_file" "$JSON_LEDGER_API_URL$1"
}

# ledger_tls_flags: the PQS flags of TLS to the gRPC Ledger API, one per line.
# SECURITY: PQS sends the ledger token with each gRPC call. Without TLS, the token and the gg view cross the network in
# plain text, so only a Ledger API on the same host may go without it.
ledger_tls_flags() {
  local has_cert=false has_key=false
  [[ -n "${LEDGER_API_CLIENT_CERT_FILE:-}" ]] && has_cert=true
  [[ -n "${LEDGER_API_CLIENT_KEY_FILE:-}" ]] && has_key=true
  [[ "$has_cert" == "$has_key" ]] || usage_error "set LEDGER_API_CLIENT_CERT_FILE and LEDGER_API_CLIENT_KEY_FILE together"
  if [[ -z "${LEDGER_API_CAFILE:-}" ]]; then
    case "$LEDGER_API_HOST" in
      localhost | 127.0.0.1) ;;
      *) usage_error "LEDGER_API_CAFILE is required for a Ledger API that is not on localhost or 127.0.0.1" ;;
    esac
    [[ "$has_cert" == false ]] || usage_error "LEDGER_API_CLIENT_CERT_FILE needs LEDGER_API_CAFILE"
    return 0
  fi
  [[ -f "$LEDGER_API_CAFILE" ]] || usage_error "LEDGER_API_CAFILE is not a file: '$LEDGER_API_CAFILE'"
  printf '%s\n' --source-ledger-tls-cafile "$LEDGER_API_CAFILE"
  if [[ "$has_cert" == true ]]; then
    [[ -f "$LEDGER_API_CLIENT_CERT_FILE" ]] || usage_error "LEDGER_API_CLIENT_CERT_FILE is not a file: '$LEDGER_API_CLIENT_CERT_FILE'"
    [[ -f "$LEDGER_API_CLIENT_KEY_FILE" ]] || usage_error "LEDGER_API_CLIENT_KEY_FILE is not a file: '$LEDGER_API_CLIENT_KEY_FILE'"
    printf '%s\n' --source-ledger-tls-cert "$LEDGER_API_CLIENT_CERT_FILE" --source-ledger-tls-key "$LEDGER_API_CLIENT_KEY_FILE"
  fi
}

# check_ledger_user_reads_only <token>
# SECURITY: fails unless the rights of the PQS user are exactly [CanReadAs(GG_PARTY)].
check_ledger_user_reads_only() {
  local user_id rights expected_rights
  user_id="$(ledger_get /v2/authenticated-user "$1" | jq -er '.user.id | select(test("^[A-Za-z0-9._:@-]{1,128}$"))')" \
    || fail "cannot read the ledger user of the credential"
  rights="$(ledger_get "/v2/users/$user_id/rights" "$1" | jq -ec '[.rights[].kind]')" \
    || fail "cannot read the rights of ledger user $user_id"
  expected_rights="$(jq -nc --arg party "$GG_PARTY" '[{CanReadAs: {value: {party: $party}}}]')"
  [[ "$rights" == "$expected_rights" ]] \
    || fail "ledger user $user_id must have exactly CanReadAs $GG_PARTY; it has $rights"
}

# feed_psql <user> <password file variable> <application name> <sql> [psql option...]: runs the SQL in the Wormholescan
# database with TLS verify-full, and prints the unaligned result rows.
feed_psql() {
  local user="$1" password_variable="$2" application_name="$3" sql="$4"
  shift 4
  PGHOST="$WHSCAN_PGHOST" PGPORT="$WHSCAN_PGPORT" PGDATABASE="$WHSCAN_PGDATABASE" PGUSER="$user" \
    PGPASSWORD="$(read_secret_file "$password_variable")" PGSSLMODE=verify-full \
    PGSSLROOTCERT="$WHSCAN_PGSSLROOTCERT" PGCONNECT_TIMEOUT="$PSQL_CONNECT_TIMEOUT_SECONDS" \
    PGOPTIONS="-c statement_timeout=$PSQL_STATEMENT_TIMEOUT" PGAPPNAME="$application_name" \
    psql -X -q -A -t -v ON_ERROR_STOP=1 "$@" <<<"$sql"
}

# check_one_feed_per_database: PQS 3.7.2 creates its types only when no type of the same name exists in any schema of
# the database. A second feed schema in one database finds the types of the first, does not create its own, and its
# migration fails ("type __payload_type does not exist", LocalNet). Thus each feed schema needs its own database.
check_one_feed_per_database() {
  local other_feed_schemas
  other_feed_schemas="$(feed_psql "$WHSCAN_PQS_PGUSER" WHSCAN_PQS_PGPASSWORD_FILE "wormhole-guardian-pqs-check-$FEED_ID" \
    "SELECT coalesce(string_agg(DISTINCT n.nspname, ', '), '') FROM pg_type t JOIN pg_namespace n ON n.oid = t.typnamespace
     WHERE t.typname = '__payload_type' AND n.nspname <> :'schema';" -v "schema=$WHSCAN_PQS_SCHEMA")" \
    || fail "cannot read the schemas of database $WHSCAN_PGDATABASE"
  [[ -z "$other_feed_schemas" ]] \
    || fail "database $WHSCAN_PGDATABASE already holds the PQS schema $other_feed_schemas; each feed schema needs its own database"
}

# check_no_history_gap <token>
# PQS continues from the end of the feed schema, and it refuses to start when the participant pruned past that end.
# The watermark of PQS moves only on transactions of gg, so a gap can also follow a quiet period: the script cannot tell
# whether the pruned range had Wormhole transactions. Either way the feed stops with EXIT_HISTORY_GAP, and Wormholescan
# gives it a new schema; PQS then starts there from the oldest offset of the participant.
check_no_history_gap() {
  local pruned_offset schema_exists datastore_end
  pruned_offset="$(ledger_get /v2/state/latest-pruned-offsets "$1" | jq -er '.participantPrunedUpToInclusive')" \
    || fail "cannot read the pruned offset of the participant"
  [[ "$pruned_offset" =~ ^(0|[1-9][0-9]{0,18})$ ]] || fail "the pruned offset is not an offset: '$pruned_offset'"
  schema_exists="$(feed_psql "$WHSCAN_PQS_PGUSER" WHSCAN_PQS_PGPASSWORD_FILE "wormhole-guardian-pqs-check-$FEED_ID" \
    "SELECT to_regclass(format('%I.__watermark', :'schema')) IS NOT NULL;" -v "schema=$WHSCAN_PQS_SCHEMA")" \
    || fail "cannot read the feed schema $WHSCAN_PQS_SCHEMA"
  [[ "$schema_exists" == t ]] || return 0
  datastore_end="$(feed_psql "$WHSCAN_PQS_PGUSER" WHSCAN_PQS_PGPASSWORD_FILE "wormhole-guardian-pqs-check-$FEED_ID" \
    'SELECT "offset" FROM :"schema".__watermark;' -v "schema=$WHSCAN_PQS_SCHEMA")" \
    || fail "cannot read the end of the feed schema $WHSCAN_PQS_SCHEMA"
  [[ -n "$datastore_end" ]] || return 0
  [[ "$datastore_end" =~ ^(0|[1-9][0-9]{0,18})$ ]] || fail "the end of the feed schema is not an offset: '$datastore_end'"
  if ((datastore_end < pruned_offset)); then
    echo "pqs_feed: history gap: the feed schema $WHSCAN_PQS_SCHEMA ends at offset $datastore_end, and the participant" \
      "pruned up to offset $pruned_offset. Ask Wormholescan for a new feed database (WHSCAN_PGDATABASE)." >&2
    exit "$EXIT_HISTORY_GAP"
  fi
}

sha256_of() {
  if command -v sha256sum >/dev/null; then sha256sum "$1" | cut -d' ' -f1; else shasum -a 256 "$1" | cut -d' ' -f1; fi
}

start_feed() {
  local variable_name
  while IFS='=' read -r variable_name _; do
    if [[ "$variable_name" == PQS_* && "$SCRIPT_PQS_VARIABLES" != *" $variable_name "* ]]; then
      usage_error "$variable_name is set; it can override a fixed PQS flag"
    fi
  done < <(env)
  for variable_name in "${JAVA_OVERRIDE_VARIABLES[@]}"; do
    [[ -z "${!variable_name:-}" ]] || usage_error "$variable_name is set; it can override a fixed PQS flag"
  done
  check_common_inputs
  require_variables PQS_JAR_PATH PQS_JAR_SHA256 GG_PARTY LEDGER_API_HOST LEDGER_API_PORT WHSCAN_PQS_PGUSER \
    WHSCAN_PQS_PGPASSWORD_FILE WHSCAN_PQS_SCHEMA
  check_pattern PQS_JAR_SHA256 '^[0-9a-f]{64}$' "a lowercase SHA-256 hex digest"
  check_pattern WHSCAN_PQS_SCHEMA '^[a-z_][a-z0-9_]{0,62}$' "a lowercase Postgres identifier"
  [[ "$WHSCAN_PQS_SCHEMA" != public ]] || usage_error "WHSCAN_PQS_SCHEMA must be the schema of the feed, not public"
  check_pattern GG_PARTY '^[A-Za-z0-9_-]{1,185}::1220[0-9a-f]{64}$' "a party id"
  check_pattern LEDGER_API_HOST '^[A-Za-z0-9]([A-Za-z0-9.-]{0,252})$' "a host name"
  check_pattern LEDGER_API_PORT '^[1-9][0-9]{0,4}$' "a TCP port"
  check_pattern WHSCAN_PQS_PGUSER '^[a-z_][a-z0-9_]{0,62}$' "a lowercase Postgres identifier"
  [[ -f "$PQS_JAR_PATH" ]] || usage_error "PQS_JAR_PATH is not a file: '$PQS_JAR_PATH'"
  [[ "$(sha256_of "$PQS_JAR_PATH")" == "$PQS_JAR_SHA256" ]] || fail "the SHA-256 of $PQS_JAR_PATH is not PQS_JAR_SHA256"
  local tls_flags_text tls_flags=()
  tls_flags_text="$(ledger_tls_flags)" || exit $?
  [[ -z "$tls_flags_text" ]] || mapfile -t tls_flags <<<"$tls_flags_text"

  local token target_password credential_flags=() credential_environment=() run_seconds="" time_limit=()
  token="$(ledger_access_token)"
  check_ledger_user_reads_only "$token"
  check_one_feed_per_database
  check_no_history_gap "$token"
  target_password="$(read_secret_file WHSCAN_PQS_PGPASSWORD_FILE)"
  if [[ -n "${LEDGER_ACCESS_TOKEN_FILE:-}" ]]; then
    run_seconds="$(token_run_seconds "$token")" || exit $?
    credential_environment=("PQS_PIPELINE_OAUTH_ACCESSTOKEN=$token")
    if [[ -n "$run_seconds" ]]; then
      time_limit=(timeout --signal=TERM "--kill-after=$PQS_STOP_GRACE" "${run_seconds}s")
      echo "pqs_feed: the token expires in $((run_seconds + TOKEN_EXPIRY_MARGIN_SECONDS))s; PQS stops after ${run_seconds}s" >&2
    fi
  else
    credential_flags=(--pipeline-oauth-clientid "$PQS_OAUTH_CLIENT_ID" --pipeline-oauth-endpoint "$PQS_OAUTH_TOKEN_ENDPOINT")
    [[ -z "${PQS_OAUTH_CAFILE:-}" ]] || credential_flags+=(--pipeline-oauth-cafile "$PQS_OAUTH_CAFILE")
    [[ -z "${PQS_OAUTH_SCOPE:-}" ]] || credential_flags+=(--pipeline-oauth-scope "$PQS_OAUTH_SCOPE")
    credential_environment=("PQS_PIPELINE_OAUTH_CLIENTSECRET=$(read_secret_file PQS_OAUTH_CLIENT_SECRET_FILE)")
  fi

  # PQS reads each PQS_* environment variable as a setting. The inputs of this script that start with PQS_ are not PQS
  # settings, so PQS does not get them: its only PQS_* variables are the credentials below.
  local script_variable script_variable_unsets=()
  for script_variable in $SCRIPT_PQS_VARIABLES; do
    script_variable_unsets+=(-u "$script_variable")
  done

  echo "pqs_feed: ledger user checked; starting PQS for feed $FEED_ID" >&2
  # exec replaces the shell before the EXIT trap runs.
  rm -rf "$PRIVATE_DIR"
  exec ${time_limit[@]+"${time_limit[@]}"} env "${script_variable_unsets[@]}" "${credential_environment[@]}" \
    "PQS_TARGET_POSTGRES_PASSWORD=$target_password" \
    java "-Xmx$PQS_JAVA_MAX_HEAP" -jar "$PQS_JAR_PATH" pipeline ledger postgres-document \
    --source-ledger-host "$LEDGER_API_HOST" --source-ledger-port "$LEDGER_API_PORT" --source-ledger-auth OAuth \
    ${tls_flags[@]+"${tls_flags[@]}"} \
    ${credential_flags[@]+"${credential_flags[@]}"} \
    --pipeline-datasource TransactionTreeStream \
    --pipeline-ledger-start Oldest \
    --pipeline-filter-parties "$GG_PARTY" \
    --pipeline-filter-contracts "$PQS_TEMPLATE_FILTER" \
    --pipeline-filter-metadata '!*' \
    --target-postgres-host "$WHSCAN_PGHOST" --target-postgres-port "$WHSCAN_PGPORT" \
    --target-postgres-database "$WHSCAN_PGDATABASE" --target-postgres-schema "$WHSCAN_PQS_SCHEMA" \
    --target-postgres-username "$WHSCAN_PQS_PGUSER" \
    --target-postgres-tls-mode VerifyFull --target-postgres-tls-cafile "$WHSCAN_PGSSLROOTCERT" \
    --target-postgres-appname "wormhole-guardian-pqs-feed-$FEED_ID" \
    --health-port "$PQS_HEALTH_PORT"
}

# The table is Wormholescan's (docs/canton_wormholescan_feed.md). written_at is the database clock.
readonly HEARTBEAT_SQL="INSERT INTO canton_pqs_heartbeat (feed_id, readyz_ok, participant_ledger_end_offset, written_at)
VALUES (:'feed_id', :'readyz_ok'::boolean, NULLIF(:'participant_ledger_end_offset', '')::bigint, now())
ON CONFLICT (feed_id) DO UPDATE
SET readyz_ok = EXCLUDED.readyz_ok, participant_ledger_end_offset = EXCLUDED.participant_ledger_end_offset, written_at = now();"

write_heartbeat() {
  check_common_inputs
  require_variables WHSCAN_HEARTBEAT_PGUSER WHSCAN_HEARTBEAT_PGPASSWORD_FILE
  check_pattern WHSCAN_HEARTBEAT_PGUSER '^[a-z_][a-z0-9_]{0,62}$' "a lowercase Postgres identifier"

  local readyz_ok=false ledger_end_offset="" readyz_status ledger_end_text token
  readyz_status="$(curl -sS -o /dev/null --connect-timeout "$CURL_CONNECT_SECONDS" --max-time "$CURL_MAX_SECONDS" --write-out '%{http_code}' "http://127.0.0.1:$PQS_HEALTH_PORT/readyz" 2>/dev/null | tail -n 1)" || true
  [[ "$readyz_status" == 200 ]] && readyz_ok=true
  if token="$(ledger_access_token)" && ledger_end_text="$(ledger_get /v2/state/ledger-end "$token" | jq -er '.offset')" \
    && [[ "$ledger_end_text" =~ ^(0|[1-9][0-9]{0,18})$ ]]; then
    ledger_end_offset="$ledger_end_text"
  fi

  feed_psql "$WHSCAN_HEARTBEAT_PGUSER" WHSCAN_HEARTBEAT_PGPASSWORD_FILE "wormhole-guardian-pqs-heartbeat-$FEED_ID" \
    "$HEARTBEAT_SQL" -v "feed_id=$FEED_ID" -v "readyz_ok=$readyz_ok" \
    -v "participant_ledger_end_offset=$ledger_end_offset" \
    || fail "cannot write the heartbeat of feed $FEED_ID"

  [[ "$readyz_ok" == true ]] || fail "PQS is not ready (readyz status '$readyz_status'); heartbeat written"
  [[ -n "$ledger_end_offset" ]] || fail "cannot read the participant ledger end; heartbeat written"
}

case "${1:-}" in
  start) start_feed ;;
  heartbeat) write_heartbeat ;;
  *) usage_error "unknown command '${1:-}'" ;;
esac
