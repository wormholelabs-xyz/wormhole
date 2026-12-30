#!/usr/bin/env bash
# Table-driven test of canton/indexing/pqs_feed.sh with stub java, curl and psql. It runs no PQS and needs no network.
# Usage: canton/indexing/test/pqs_feed_test.sh
set -uo pipefail
INDEXING_TEST_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly INDEXING_TEST_DIR
readonly FEED_SCRIPT="$INDEXING_TEST_DIR/../pqs_feed.sh"
readonly GG="guardianGovernance::1220448935c1e47e47145174815233fc569089c8698886b8b0ec70a547420fc08ba4"
readonly OTHER_PARTY="other::1220448935c1e47e47145174815233fc569089c8698886b8b0ec70a547420fc08ba4"

WORK_DIR="$(mktemp -d)"
readonly WORK_DIR
trap 'rm -rf "$WORK_DIR"' EXIT
readonly STUB_DIR="$WORK_DIR/bin"
JQ_DIR="$(dirname "$(command -v jq)")"
readonly JQ_DIR
mkdir -p "$STUB_DIR"
failure_count=0

# The stubs record their arguments and environment in $STUB_LOG_DIR. curl answers from $STUB_ANSWER_DIR by URL path.
cat >"$STUB_DIR/java" <<'EOF'
#!/usr/bin/env bash
printf '%s\n' "$@" >"$STUB_LOG_DIR/java.args"
env >"$STUB_LOG_DIR/java.env"
EOF
cat >"$STUB_DIR/curl" <<'EOF'
#!/usr/bin/env bash
printf '%s\n' "$@" >>"$STUB_LOG_DIR/curl.args"
echo "--" >>"$STUB_LOG_DIR/curl.args"
url="${*: -1}"
path="/${url#*://*/}"
answer_name="$(printf '%s' "$path" | tr '/' '_')"
[[ -f "$STUB_ANSWER_DIR/$answer_name.status" ]] || exit 7
status="$(cat "$STUB_ANSWER_DIR/$answer_name.status")"
body="$(cat "$STUB_ANSWER_DIR/$answer_name.body" 2>/dev/null)"
if [[ " $* " == *" --write-out "* ]]; then printf '%s\n%s' "$body" "$status"; exit 0; fi
[[ "$status" == 2* ]] || exit 22
printf '%s' "$body"
EOF
# psql answers the feed schema queries of `start` from $STUB_ANSWER_DIR/psql.regclass and psql.watermark.
cat >"$STUB_DIR/psql" <<'EOF'
#!/usr/bin/env bash
stdin="$(cat)"
printf '%s\n' "$@" >"$STUB_LOG_DIR/psql.args"
printf '%s\n' "$stdin" >"$STUB_LOG_DIR/psql.stdin"
env >"$STUB_LOG_DIR/psql.env"
case "$stdin" in
  *__payload_type*) cat "$STUB_ANSWER_DIR/psql.otherfeeds" 2>/dev/null || true ;;
  *to_regclass*) cat "$STUB_ANSWER_DIR/psql.regclass" ;;
  *__watermark*) cat "$STUB_ANSWER_DIR/psql.watermark" ;;
esac
EOF
# timeout records its arguments, then runs the command after the duration.
cat >"$STUB_DIR/timeout" <<'EOF'
#!/usr/bin/env bash
printf '%s\n' "$@" >"$STUB_LOG_DIR/timeout.args"
while (($# > 0)) && [[ ! "$1" =~ ^[0-9]+s$ ]]; do shift; done
shift
exec "$@"
EOF
chmod +x "$STUB_DIR/java" "$STUB_DIR/curl" "$STUB_DIR/psql" "$STUB_DIR/timeout"

readonly JAR="$WORK_DIR/pqs.jar"
printf 'pqs jar bytes' >"$JAR"
JAR_SHA256="$(shasum -a 256 "$JAR" | cut -d' ' -f1)"
readonly JAR_SHA256
printf 'header.claims.signature\n' >"$WORK_DIR/token"
printf 'client-secret\n' >"$WORK_DIR/client_secret"
printf 'postgres-password\n' >"$WORK_DIR/pg_password"
printf 'ca\n' >"$WORK_DIR/ca.pem"

# answer <path> <status> [body]: the stub curl answers <path> with <status> and <body>.
answer() {
  local name
  name="$(printf '%s' "$1" | tr '/' '_')"
  printf '%s' "$2" >"$STUB_ANSWER_DIR/$name.status"
  printf '%s' "${3:-}" >"$STUB_ANSWER_DIR/$name.body"
}

rights_body() {
  local party kinds=()
  for party in "$@"; do
    if [[ "$party" == "act:"* ]]; then
      kinds+=("{\"kind\":{\"CanActAs\":{\"value\":{\"party\":\"${party#act:}\"}}}}")
    else
      kinds+=("{\"kind\":{\"CanReadAs\":{\"value\":{\"party\":\"$party\"}}}}")
    fi
  done
  local joined
  joined="$(IFS=,; echo "${kinds[*]}")"
  printf '{"rights":[%s]}' "$joined"
}

# prepare_case <name>: fresh log and answer directories with the answers of a healthy participant and feed.
prepare_case() {
  STUB_LOG_DIR="$WORK_DIR/case-$1/log"
  STUB_ANSWER_DIR="$WORK_DIR/case-$1/answers"
  mkdir -p "$STUB_LOG_DIR" "$STUB_ANSWER_DIR"
  export STUB_LOG_DIR STUB_ANSWER_DIR
  answer /v2/authenticated-user 200 '{"user":{"id":"wormholescan-feed"}}'
  answer /v2/users/wormholescan-feed/rights 200 "$(rights_body "$GG")"
  answer /v2/state/ledger-end 200 '{"offset":12590}'
  answer /readyz 200 'ok'
  answer /oauth/token 200 '{"access_token":"fetched.access.token","expires_in":300}'
  answer /v2/state/latest-pruned-offsets 200 '{"participantPrunedUpToInclusive":11000,"allDivulgedContractsPrunedUpToInclusive":11000}'
  feed_schema t 12000
}

# feed_schema <t|f> [watermark offset]: the stub psql answers that the feed schema exists, and its end offset.
feed_schema() {
  printf '%s\n' "$1" >"$STUB_ANSWER_DIR/psql.regclass"
  printf '%s\n' "${2:-}" >"$STUB_ANSWER_DIR/psql.watermark"
}

# invoke_feed <command> [VAR=value...]: runs the script in the current case with the base inputs, then the overrides.
invoke_feed() {
  local command_name="$1"
  shift
  env -i PATH="$STUB_DIR:$JQ_DIR:/usr/bin:/bin" HOME="$WORK_DIR" STUB_LOG_DIR="$STUB_LOG_DIR" STUB_ANSWER_DIR="$STUB_ANSWER_DIR" \
    PQS_JAR_PATH="$JAR" PQS_JAR_SHA256="$JAR_SHA256" GG_PARTY="$GG" \
    LEDGER_API_HOST=localhost LEDGER_API_PORT=3901 JSON_LEDGER_API_URL=http://localhost:3975 \
    LEDGER_ACCESS_TOKEN_FILE="$WORK_DIR/token" PQS_HEALTH_PORT=8099 FEED_ID=guardian-0 \
    WHSCAN_PGHOST=feed.wormholescan.example WHSCAN_PGPORT=5432 WHSCAN_PGDATABASE=canton_pqs \
    WHSCAN_PQS_PGUSER=pqs_writer_guardian_0 WHSCAN_PQS_PGPASSWORD_FILE="$WORK_DIR/pg_password" \
    WHSCAN_PQS_SCHEMA=feed_guardian_0 \
    WHSCAN_HEARTBEAT_PGUSER=pqs_heartbeat_guardian_0 WHSCAN_HEARTBEAT_PGPASSWORD_FILE="$WORK_DIR/pg_password" \
    WHSCAN_PGSSLROOTCERT="$WORK_DIR/ca.pem" \
    "$@" bash "$FEED_SCRIPT" "$command_name" >"$STUB_LOG_DIR/stdout" 2>"$STUB_LOG_DIR/stderr"
}

fail_case() {
  echo "FAIL: $1" >&2
  sed 's/^/    /' "$STUB_LOG_DIR/stderr" >&2
  failure_count=$((failure_count + 1))
}

# expect_exit <case> <expected exit> <stderr substring> <command> [VAR=value...]
expect_exit() {
  local case_name="$1" expected_status="$2" expected_message="$3" command_name="$4"
  shift 4
  prepare_case "$case_name"
  invoke_feed "$command_name" "$@"
  local status=$?
  [[ "$status" == "$expected_status" ]] || { fail_case "$case_name: exit $status, expected $expected_status"; return; }
  [[ -z "$expected_message" ]] || grep -qF -- "$expected_message" "$STUB_LOG_DIR/stderr" \
    || fail_case "$case_name: stderr has no '$expected_message'"
}

# expect_line <case> <file> <line>: the recorded file has the exact line.
expect_line() {
  grep -qxF -- "$3" "$STUB_LOG_DIR/$2" || fail_case "$1: $2 has no line '$3'"
}

expect_no_text() {
  if grep -qF -- "$3" "$STUB_LOG_DIR/$2" 2>/dev/null; then fail_case "$1: $2 has '$3'"; fi
}

# ------------------------------------------------------------------------------------------------------------ start
expect_exit start-token 0 "" start
for flag in pipeline ledger postgres-document --pipeline-datasource TransactionTreeStream --pipeline-ledger-start Oldest \
  --pipeline-filter-parties "$GG" \
  --pipeline-filter-contracts "Wormhole.Core.State.Emitter | Wormhole.Core.State.CoreState | Wormhole.Ntt.Manager.NttManager" \
  --pipeline-filter-metadata '!*' --source-ledger-auth OAuth --target-postgres-tls-mode VerifyFull \
  --target-postgres-host feed.wormholescan.example --target-postgres-database canton_pqs \
  --target-postgres-schema feed_guardian_0 \
  --target-postgres-username pqs_writer_guardian_0 --target-postgres-appname wormhole-guardian-pqs-feed-guardian-0 \
  --health-port 8099; do
  expect_line start-token java.args "$flag"
done
expect_line start-token java.env "PQS_PIPELINE_OAUTH_ACCESSTOKEN=header.claims.signature"
expect_line start-token java.env "PQS_TARGET_POSTGRES_PASSWORD=postgres-password"
# PQS gets no input of the script as a PQS_* setting: only the credentials.
pqs_setting_names="$(grep -E '^PQS_' "$WORK_DIR/case-start-token/log/java.env" | cut -d= -f1 \
  | grep -vxE 'PQS_(PIPELINE_OAUTH_ACCESSTOKEN|TARGET_POSTGRES_PASSWORD)' | tr '\n' ' ')"
[[ -z "$pqs_setting_names" ]] || fail_case "start-token: java.env has PQS_* inputs of the script: $pqs_setting_names"
expect_no_text start-token java.args "header.claims.signature"
expect_no_text start-token java.args "postgres-password"
expect_line start-token curl.args "http://localhost:3975/v2/users/wormholescan-feed/rights"
expect_line start-token curl.args "http://localhost:3975/v2/state/latest-pruned-offsets"
expect_line start-token psql.env "PGUSER=pqs_writer_guardian_0"
expect_line start-token psql.env "PGSSLMODE=verify-full"
expect_line start-token psql.args "schema=feed_guardian_0"

# ------------------------------------------------------------------------------------ start: history of the feed schema
# A new schema, an empty schema, and a schema that ends at the pruned offset start PQS.
for schema_case in "new f" "empty t" "at-pruned t 11000"; do
  read -r schema_case_name schema_exists schema_end <<<"$schema_case"
  prepare_case "start-schema-$schema_case_name"
  feed_schema "$schema_exists" "${schema_end:-}"
  invoke_feed start || fail_case "start-schema-$schema_case_name: exit not 0"
  [[ -f "$STUB_LOG_DIR/java.args" ]] || fail_case "start-schema-$schema_case_name: PQS did not start"
done
# A schema that ends before the pruned offset is a history gap: exit 3, and PQS does not start.
prepare_case start-schema-gap
feed_schema t 10999
invoke_feed start
status=$?
[[ "$status" == 3 ]] || fail_case "start-schema-gap: exit $status, expected 3"
grep -qF "history gap" "$STUB_LOG_DIR/stderr" || fail_case "start-schema-gap: stderr has no 'history gap'"
[[ ! -f "$STUB_LOG_DIR/java.args" ]] || fail_case "start-schema-gap: PQS started"
for bad_answer in pruned-offset watermark; do
  prepare_case "start-schema-bad-$bad_answer"
  case "$bad_answer" in
    pruned-offset) answer /v2/state/latest-pruned-offsets 200 '{"participantPrunedUpToInclusive":"1; drop"}' ;;
    watermark) feed_schema t "12000; drop" ;;
  esac
  invoke_feed start
  status=$?
  [[ "$status" == 1 ]] || fail_case "start-schema-bad-$bad_answer: exit $status, expected 1"
  [[ ! -f "$STUB_LOG_DIR/java.args" ]] || fail_case "start-schema-bad-$bad_answer: PQS started"
done
# ------------------------------------------------------------------------------------- start: expiry of a token file
# jwt_with_exp <seconds from now>: a JWT with that exp claim (the signature is not checked here).
jwt_with_exp() {
  local claims
  claims="$(printf '{"sub":"wormholescan-feed","exp":%d}' "$(($(date +%s) + $1))" | base64 | tr -d '=\n' | tr '/+' '_-')"
  printf 'eyJhbGciOiJIUzI1NiJ9.%s.c2lnbmF0dXJl\n' "$claims"
}
# A token without an exp claim (start-token) runs PQS without a time limit.
[[ ! -f "$WORK_DIR/case-start-token/log/timeout.args" ]] || fail_case "start-token: PQS runs under a time limit"
jwt_with_exp 7200 >"$WORK_DIR/token-2h"
prepare_case start-token-expiry
invoke_feed start LEDGER_ACCESS_TOKEN_FILE="$WORK_DIR/token-2h" || fail_case "start-token-expiry: exit not 0"
grep -qxE '(68[0-9]{2}|6900)s' "$STUB_LOG_DIR/timeout.args" 2>/dev/null \
  || fail_case "start-token-expiry: no time limit of about 6900s: $(tr '\n' ' ' <"$STUB_LOG_DIR/timeout.args" 2>/dev/null)"
expect_line start-token-expiry timeout.args "--signal=TERM"
expect_line start-token-expiry java.args "postgres-document"
for short_token in "soon 300" "expired -60"; do
  read -r short_name short_seconds <<<"$short_token"
  jwt_with_exp "$short_seconds" >"$WORK_DIR/token-$short_name"
  expect_exit "start-token-$short_name" 1 "renew it" start LEDGER_ACCESS_TOKEN_FILE="$WORK_DIR/token-$short_name"
  [[ ! -f "$STUB_LOG_DIR/java.args" ]] || fail_case "start-token-$short_name: PQS started"
done
# Client credentials: PQS renews its tokens, so no time limit.
[[ ! -f "$WORK_DIR/case-start-client/log/timeout.args" ]] || fail_case "start-client: PQS runs under a time limit"

# ------------------------------------------------------------------------------------------ start: TLS to the participant
expect_no_text start-token java.args "--source-ledger-tls-cafile"
expect_exit start-remote-ledger-no-ca 2 "LEDGER_API_CAFILE is required" start LEDGER_API_HOST=participant.example
prepare_case start-remote-ledger-ca
invoke_feed start LEDGER_API_HOST=participant.example LEDGER_API_CAFILE="$WORK_DIR/ca.pem" \
  || fail_case "start-remote-ledger-ca: exit not 0"
expect_line start-remote-ledger-ca java.args "--source-ledger-tls-cafile"
expect_line start-remote-ledger-ca java.args "$WORK_DIR/ca.pem"
expect_no_text start-remote-ledger-ca java.args "--source-ledger-tls-cert"
prepare_case start-remote-ledger-mtls
invoke_feed start LEDGER_API_HOST=participant.example LEDGER_API_CAFILE="$WORK_DIR/ca.pem" \
  LEDGER_API_CLIENT_CERT_FILE="$WORK_DIR/ca.pem" LEDGER_API_CLIENT_KEY_FILE="$WORK_DIR/token" \
  || fail_case "start-remote-ledger-mtls: exit not 0"
for flag in --source-ledger-tls-cafile --source-ledger-tls-cert --source-ledger-tls-key "$WORK_DIR/token"; do
  expect_line start-remote-ledger-mtls java.args "$flag"
done
expect_exit start-cert-without-key 2 "together" start LEDGER_API_CAFILE="$WORK_DIR/ca.pem" \
  LEDGER_API_CLIENT_CERT_FILE="$WORK_DIR/ca.pem"
expect_exit start-cert-without-ca 2 "needs LEDGER_API_CAFILE" start \
  LEDGER_API_CLIENT_CERT_FILE="$WORK_DIR/ca.pem" LEDGER_API_CLIENT_KEY_FILE="$WORK_DIR/token"
expect_exit start-ca-missing 2 "LEDGER_API_CAFILE is not a file" start LEDGER_API_HOST=participant.example \
  LEDGER_API_CAFILE="$WORK_DIR/missing.pem"
expect_exit start-json-ca-plain-url 2 "needs an https" start JSON_LEDGER_API_CAFILE="$WORK_DIR/ca.pem"
prepare_case start-json-ca
invoke_feed start JSON_LEDGER_API_URL=https://participant.example:3975 JSON_LEDGER_API_CAFILE="$WORK_DIR/ca.pem" \
  || fail_case "start-json-ca: exit not 0"
expect_line start-json-ca curl.args "--cacert"
expect_line start-json-ca curl.args "https://participant.example:3975/v2/users/wormholescan-feed/rights"

# A database that already holds another PQS feed schema: exit 1 before PQS starts.
prepare_case start-second-feed-schema
printf 'feed_guardian_1\n' >"$STUB_ANSWER_DIR/psql.otherfeeds"
invoke_feed start
status=$?
[[ "$status" == 1 ]] || fail_case "start-second-feed-schema: exit $status, expected 1"
grep -qF "each feed schema needs its own database" "$STUB_LOG_DIR/stderr" \
  || fail_case "start-second-feed-schema: stderr has no 'each feed schema needs its own database'"
[[ ! -f "$STUB_LOG_DIR/java.args" ]] || fail_case "start-second-feed-schema: PQS started"

expect_exit start-no-schema 2 "missing required variables: WHSCAN_PQS_SCHEMA" start WHSCAN_PQS_SCHEMA=
expect_exit start-public-schema 2 "not public" start WHSCAN_PQS_SCHEMA=public
expect_exit start-bad-schema 2 "WHSCAN_PQS_SCHEMA" start "WHSCAN_PQS_SCHEMA=feed; drop"

prepare_case start-client
invoke_feed start LEDGER_ACCESS_TOKEN_FILE= PQS_OAUTH_TOKEN_ENDPOINT=https://auth.example/oauth/token \
  PQS_OAUTH_CLIENT_ID=feed-client PQS_OAUTH_CLIENT_SECRET_FILE="$WORK_DIR/client_secret" \
  || fail_case "start-client: exit not 0"
expect_line start-client java.args "--pipeline-oauth-clientid"
expect_line start-client java.args "feed-client"
expect_line start-client java.args "https://auth.example/oauth/token"
expect_line start-client java.env "PQS_PIPELINE_OAUTH_CLIENTSECRET=client-secret"
expect_no_text start-client java.args "client-secret"
expect_no_text start-client java.env "PQS_PIPELINE_OAUTH_ACCESSTOKEN"
expect_no_text start-client java.args "--pipeline-oauth-cafile"
expect_no_text start-client java.args "--pipeline-oauth-scope"
expect_no_text start-client curl.args "--cacert"

prepare_case start-client-own-ca
invoke_feed start LEDGER_ACCESS_TOKEN_FILE= PQS_OAUTH_TOKEN_ENDPOINT=https://auth.example/oauth/token \
  PQS_OAUTH_CLIENT_ID=feed-client PQS_OAUTH_CLIENT_SECRET_FILE="$WORK_DIR/client_secret" \
  PQS_OAUTH_CAFILE="$WORK_DIR/ca.pem" PQS_OAUTH_SCOPE=None \
  || fail_case "start-client-own-ca: exit not 0"
expect_line start-client-own-ca curl.args "--cacert"
expect_line start-client-own-ca java.args "--pipeline-oauth-cafile"
expect_line start-client-own-ca java.args "$WORK_DIR/ca.pem"
expect_line start-client-own-ca java.args "--pipeline-oauth-scope"
expect_line start-client-own-ca java.args "None"

expect_exit start-missing 2 "missing required variables: GG_PARTY" start GG_PARTY=
expect_exit start-two-credentials 2 "not both" start PQS_OAUTH_TOKEN_ENDPOINT=https://auth.example/oauth/token \
  PQS_OAUTH_CLIENT_ID=feed-client PQS_OAUTH_CLIENT_SECRET_FILE="$WORK_DIR/client_secret"
expect_exit start-plain-token-endpoint 2 "https" start LEDGER_ACCESS_TOKEN_FILE= \
  PQS_OAUTH_TOKEN_ENDPOINT=http://auth.example/oauth/token PQS_OAUTH_CLIENT_ID=feed-client \
  PQS_OAUTH_CLIENT_SECRET_FILE="$WORK_DIR/client_secret"
expect_exit start-missing-token-ca 2 "PQS_OAUTH_CAFILE" start LEDGER_ACCESS_TOKEN_FILE= \
  PQS_OAUTH_TOKEN_ENDPOINT=https://auth.example/oauth/token PQS_OAUTH_CLIENT_ID=feed-client \
  PQS_OAUTH_CLIENT_SECRET_FILE="$WORK_DIR/client_secret" PQS_OAUTH_CAFILE="$WORK_DIR/none"
expect_exit start-bad-scope 2 "PQS_OAUTH_SCOPE" start LEDGER_ACCESS_TOKEN_FILE= \
  PQS_OAUTH_TOKEN_ENDPOINT=https://auth.example/oauth/token PQS_OAUTH_CLIENT_ID=feed-client \
  PQS_OAUTH_CLIENT_SECRET_FILE="$WORK_DIR/client_secret" PQS_OAUTH_SCOPE="two scopes"
for override in PQS_PIPELINE_FILTER_CONTRACTS='*' PQS_PIPELINE_FILTER_METADATA='*' PQS_PIPELINE_DATASOURCE=TransactionStream \
  PQS_TARGET_POSTGRES_TLS_MODE=Disable PQS_CONFIG=/tmp/pqs.conf JAVA_TOOL_OPTIONS=-Dx=y; do
  expect_exit "start-override-${override%%=*}" 2 "${override%%=*} is set" start "$override"
done
expect_exit start-jar-digest 1 "SHA-256" start PQS_JAR_SHA256="$(printf '0%.0s' {1..64})"
expect_exit start-remote-plain-ledger 2 "JSON_LEDGER_API_URL" start JSON_LEDGER_API_URL=http://participant.example:3975
expect_exit start-bad-feed-id 2 "FEED_ID" start "FEED_ID=guardian 0; drop"
expect_exit start-bad-pghost 2 "WHSCAN_PGHOST" start "WHSCAN_PGHOST=feed host"

for rights in act other two none; do
  run_case="start-rights-$rights"
  prepare_case "$run_case"
  case "$rights" in
    act) answer /v2/users/wormholescan-feed/rights 200 "$(rights_body "$GG" "act:$GG")" ;;
    other) answer /v2/users/wormholescan-feed/rights 200 "$(rights_body "$OTHER_PARTY")" ;;
    two) answer /v2/users/wormholescan-feed/rights 200 "$(rights_body "$GG" "$OTHER_PARTY")" ;;
    none) answer /v2/users/wormholescan-feed/rights 200 '{"rights":[]}' ;;
  esac
  invoke_feed start
  status=$?
  [[ "$status" == 1 ]] || fail_case "$run_case: exit $status, expected 1"
  grep -qF "exactly CanReadAs" "$STUB_LOG_DIR/stderr" || fail_case "$run_case: stderr has no 'exactly CanReadAs'"
  [[ ! -f "$STUB_LOG_DIR/java.args" ]] || fail_case "$run_case: PQS started"
done

# -------------------------------------------------------------------------------------------------------- heartbeat
expect_exit heartbeat-ok 0 "" heartbeat
expect_line heartbeat-ok psql.env "PGSSLMODE=verify-full"
expect_line heartbeat-ok psql.env "PGUSER=pqs_heartbeat_guardian_0"
expect_line heartbeat-ok psql.args "feed_id=guardian-0"
expect_line heartbeat-ok psql.args "readyz_ok=true"
expect_line heartbeat-ok psql.args "participant_ledger_end_offset=12590"
grep -qF "ON CONFLICT (feed_id) DO UPDATE" "$STUB_LOG_DIR/psql.stdin" || fail_case "heartbeat-ok: no upsert"
grep -qF "written_at = now()" "$STUB_LOG_DIR/psql.stdin" || fail_case "heartbeat-ok: written_at is not the database clock"

prepare_case heartbeat-not-ready
answer /readyz 503 'not ready'
invoke_feed heartbeat
status=$?
[[ "$status" == 1 ]] || fail_case "heartbeat-not-ready: exit $status, expected 1"
expect_line heartbeat-not-ready psql.args "readyz_ok=false"

prepare_case heartbeat-no-ledger-end
answer /v2/state/ledger-end 500 'down'
invoke_feed heartbeat
status=$?
[[ "$status" == 1 ]] || fail_case "heartbeat-no-ledger-end: exit $status, expected 1"
expect_line heartbeat-no-ledger-end psql.args "participant_ledger_end_offset="

prepare_case heartbeat-bad-offset
answer /v2/state/ledger-end 200 '{"offset":"12590; drop table x"}'
invoke_feed heartbeat
status=$?
[[ "$status" == 1 ]] || fail_case "heartbeat-bad-offset: exit $status, expected 1"
expect_line heartbeat-bad-offset psql.args "participant_ledger_end_offset="

expect_exit heartbeat-bad-feed-id 2 "FEED_ID" heartbeat "FEED_ID=Guardian_0"

# ------------------------------------------------------------------------------------------------- bounded network calls
while IFS= read -r curl_line; do
  [[ "$curl_line" == *"--max-time"* ]] || { echo "FAIL: curl call without --max-time: $curl_line" >&2; failure_count=$((failure_count + 1)); }
done < <(grep -nE '(^|[^A-Za-z0-9_-])curl[[:space:]]' "$FEED_SCRIPT" | grep -vE '^[0-9]+:[[:space:]]*#')
grep -qE 'connect_timeout|PGCONNECT_TIMEOUT' "$FEED_SCRIPT" || { echo "FAIL: psql has no connect timeout" >&2; failure_count=$((failure_count + 1)); }

if ((failure_count > 0)); then
  echo "pqs_feed_test: $failure_count failure(s)" >&2
  exit 1
fi
echo "pqs_feed_test: all cases pass"
