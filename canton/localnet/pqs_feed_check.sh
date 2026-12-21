#!/usr/bin/env bash
# Live checks of the PQS feed for Wormholescan (canton/indexing/pqs_feed.sh, docs/canton_wormholescan_feed.md) against
# a LocalNet participant that hosts guardianGovernance. LocalNet only.
#
# Usage: pqs_feed_check.sh run <gg-party> [<validator>]
#        pqs_feed_check.sh down
#   run   Starts a Postgres with TLS as the Wormholescan feed database and sets it up as section 2 of the runbook says,
#         makes the read-only ledger user, runs `pqs_feed.sh start` and `heartbeat`, runs the checks, then stops PQS and
#         removes the containers. Exits non-zero if a check fails.
#   down  Stops PQS and removes the containers that an interrupted run left.
# <validator> hosts <gg-party>: app-provider (the default), sv, app-user or guardian4.
#
# Inputs: PQS_JAR (default: the PQS 3.7.2 jar of the dpm cache). Needs java 21 or later, curl, jq, openssl, docker.
# psql runs from the pinned Postgres image of images.lock.
#
# Checks:
#   F1  the feed reaches a stable end, and holds the same transactions as a JSON Ledger API scan of (0, end] with the
#       Emitter/CoreState/NttManager filter
#   F2  the feed holds only those templates, and an Emitter PublishMessage with labelled fields
#   F3  the exercises of the latest PublishMessage transaction equal the JSON Ledger API answer (node ids, choices,
#       acting parties, arguments and results; None record fields aside)
#   F4  PQS has no PQS_* input of the script in its environment, only the credentials
#   F5  with the token file of token.sh, PQS runs under a time limit before the token expires
#   F6  heartbeat writes the feed row; the heartbeat role cannot write the row of another feed
#   F7  the Wormholescan reader role reads the feed and cannot write it
#   F8  start refuses a second feed schema in the feed database (exit 1), before PQS starts
#   F9  start stops on a history gap (exit 3), before PQS starts: a JSON Ledger API stub answers a pruned offset after
#       the end of the feed. The participant itself is not pruned.
#   F10 PQS stops on SIGTERM
# Evidence: $LOCALNET_STATE_DIR/evidence/pqs-feed/run-<UTC time>/ has results.jsonl and the logs.
set -euo pipefail
# shellcheck source=env.sh
source "$(dirname "${BASH_SOURCE[0]}")/env.sh"

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

readonly CURL_CONNECT_SECONDS=10
readonly CURL_MAX_SECONDS=30
curl_bounded() {
  curl --connect-timeout "$CURL_CONNECT_SECONDS" --max-time "$CURL_MAX_SECONDS" "$@"
}

# shellcheck source=core_disclosure_service_lib.sh
source "$LOCALNET_SCRIPT_DIR/core_disclosure_service_lib.sh"

readonly SUITE_STATE_DIR="$LOCALNET_STATE_DIR/pqs-feed"
readonly FEED_PID_FILE="$SUITE_STATE_DIR/feed.pid"
readonly DB_CONTAINER="pqs-feed-check-db"
readonly STUB_CONTAINER="pqs-feed-check-stub"
readonly DB_PORT=7695
readonly HEALTH_PORT=7696
readonly STUB_PORT=7697
readonly FEED_DATABASE="canton_feed_check"
readonly FEED_SCHEMA="feed_check"
readonly SECOND_SCHEMA="feed_check_second"
readonly WRITER_ROLE="pqs_writer_check"
readonly HEARTBEAT_ROLE="pqs_heartbeat_check"
readonly READER_ROLE="whscan_feed_reader_check"
readonly FEED_ID="check-0"
readonly OTHER_FEED_ID="check-1"
readonly LEDGER_USER="pqs-feed-check"
readonly FEED_SCRIPT="$REPO_ROOT/canton/indexing/pqs_feed.sh"
PQS_JAR="${PQS_JAR:-$HOME/.dpm/cache/components/scribe/3.7.2/pqs.jar}"
readonly PQS_JAR
POSTGRES_IMAGE="$(awk '$1 == "postgres" {print $1 ":" $2 "@" $3}' "$LOCALNET_SCRIPT_DIR/images.lock")"
readonly POSTGRES_IMAGE
[[ "$POSTGRES_IMAGE" =~ @sha256:[0-9a-f]{64}$ ]] || fail "no digest-pinned postgres image in images.lock"
readonly DB_READY_SECONDS=60
readonly FEED_READY_SECONDS=180
readonly FEED_POLL_SECONDS=5
readonly FEED_STABLE_POLLS=3
readonly REFUSAL_TIMEOUT_SECONDS=60
readonly PQS_STOP_SECONDS=30
readonly JSON_PAGE_LIMIT=200
readonly PARTY_PATTERN='^[A-Za-z0-9_:-]+::1220[0-9a-f]{64}$'
# The template filter of pqs_feed.sh, as PQS names the templates and as the JSON Ledger API filters them.
readonly WORMHOLE_TEMPLATE_FQNS='["wormhole-core-bridge:Wormhole.Core.State:Emitter","wormhole-core-bridge:Wormhole.Core.State:CoreState","wormhole-ntt-manager:Wormhole.Ntt.Manager:NttManager"]'
# jq: drops null record fields, which PQS keeps for None and the JSON Ledger API leaves out.
readonly JQ_WITHOUT_NULL_FIELDS='walk(if type == "object" then with_entries(select(.value != null)) else . end)'

work_dir=""
run_dir=""
gg_party=""
validator_name=""
failed_checks=0
feed_environment=()

cleanup_work_dir() {
  [[ -z "$work_dir" ]] || rm -rf "$work_dir"
}

# record <check> <pass|fail|skip> <detail>
record() {
  local check_id="$1" outcome="$2" detail="$3"
  jq -cn --arg check "$check_id" --arg outcome "$outcome" --arg detail "$detail" \
    '{check: $check, outcome: $outcome, detail: $detail}' >> "$run_dir/results.jsonl"
  printf '%-4s %-4s %s\n' "$check_id" "$outcome" "$detail"
  [[ "$outcome" != "fail" ]] || failed_checks=$((failed_checks + 1))
}

# expect <check> <description> <condition command...>: records pass if the command succeeds.
expect() {
  local check_id="$1" description="$2"
  shift 2
  if "$@"; then
    record "$check_id" pass "$description"
  else
    record "$check_id" fail "$description"
  fi
}

quiet() {
  "$@" > /dev/null
}

# admin_sql <database> <sql>: the SQL as the database superuser, inside the container.
admin_sql() {
  docker exec -i "$DB_CONTAINER" psql -X -q -At -v ON_ERROR_STOP=1 -U postgres -d "$1" <<<"$2"
}

# role_sql <role> <password-file> <sql>: the SQL as a feed role, over TLS verify-full, as Wormholescan connects.
role_sql() {
  PGHOST=localhost PGPORT="$DB_PORT" PGDATABASE="$FEED_DATABASE" PGUSER="$1" PGPASSWORD="$(cat "$2")" \
    PGSSLMODE=verify-full PGSSLROOTCERT="$SUITE_STATE_DIR/certs/ca.pem" PGCONNECT_TIMEOUT=10 \
    "$SUITE_STATE_DIR/bin/psql" -X -q -At -v ON_ERROR_STOP=1 -c "$3"
}

# feed_sql <sql>: the SQL in the feed schema, as the superuser.
feed_sql() {
  admin_sql "$FEED_DATABASE" "SET search_path = $FEED_SCHEMA; $1"
}

write_certificates() {
  local certs_dir="$SUITE_STATE_DIR/certs"
  mkdir -p "$certs_dir"
  openssl req -x509 -newkey rsa:2048 -nodes -keyout "$certs_dir/ca.key" -out "$certs_dir/ca.pem" -days 2 \
    -subj "/CN=pqs-feed-check-ca" 2> /dev/null
  openssl req -newkey rsa:2048 -nodes -keyout "$certs_dir/server.key" -out "$certs_dir/server.csr" \
    -subj "/CN=localhost" 2> /dev/null
  printf 'subjectAltName=DNS:localhost,IP:127.0.0.1\n' > "$certs_dir/san.ext"
  openssl x509 -req -in "$certs_dir/server.csr" -CA "$certs_dir/ca.pem" -CAkey "$certs_dir/ca.key" -CAcreateserial \
    -out "$certs_dir/server.crt" -days 2 -extfile "$certs_dir/san.ext" 2> /dev/null
  # The Postgres container copies the key and limits it to its own user.
  chmod 644 "$certs_dir/server.crt" "$certs_dir/server.key" "$certs_dir/ca.pem"
}

# write_secret <name>: a random password in $SUITE_STATE_DIR/secrets/<name>.
write_secret() {
  (umask 077 && mkdir -p "$SUITE_STATE_DIR/secrets" && openssl rand -hex 16 > "$SUITE_STATE_DIR/secrets/$1")
}

# write_psql_shim: psql of the pinned Postgres image on the host network, with the CA certificate mounted.
write_psql_shim() {
  mkdir -p "$SUITE_STATE_DIR/bin"
  cat > "$SUITE_STATE_DIR/bin/psql" <<EOF
#!/usr/bin/env bash
exec docker run --rm -i --network host -v "\$PGSSLROOTCERT:/ca.pem:ro" -e PGSSLROOTCERT=/ca.pem \\
  -e PGHOST -e PGPORT -e PGDATABASE -e PGUSER -e PGPASSWORD -e PGSSLMODE -e PGCONNECT_TIMEOUT -e PGAPPNAME -e PGOPTIONS \\
  --entrypoint psql "$POSTGRES_IMAGE" "\$@"
EOF
  chmod 755 "$SUITE_STATE_DIR/bin/psql"
}

start_database() {
  local waited_seconds
  ! container_exists "$DB_CONTAINER" || fail "$DB_CONTAINER exists; run '$0 down' first"
  write_secret admin
  docker run -d --name "$DB_CONTAINER" -p "$HOST_BIND_IP:$DB_PORT:5432" \
    -e POSTGRES_PASSWORD="$(cat "$SUITE_STATE_DIR/secrets/admin")" -v "$SUITE_STATE_DIR/certs:/certs-src:ro" \
    --entrypoint bash "$POSTGRES_IMAGE" -c 'mkdir -p /certs && cp /certs-src/server.crt /certs-src/server.key /certs/ \
      && chown postgres /certs/server.crt /certs/server.key && chmod 600 /certs/server.key \
      && exec docker-entrypoint.sh postgres -c ssl=on -c ssl_cert_file=/certs/server.crt -c ssl_key_file=/certs/server.key' \
    > /dev/null
  # The entrypoint first runs a server on the Unix socket only; TCP answers once the final server runs.
  for ((waited_seconds = 0; waited_seconds < DB_READY_SECONDS; waited_seconds++)); do
    if docker exec "$DB_CONTAINER" psql -h 127.0.0.1 -U postgres -At -c 'SELECT 1' > /dev/null 2>&1; then
      echo "feed database container $DB_CONTAINER on $HOST_BIND_IP:$DB_PORT (TLS)"
      return 0
    fi
    sleep 1
  done
  docker logs --tail 20 "$DB_CONTAINER" >&2 || true
  fail "$DB_CONTAINER does not answer after ${DB_READY_SECONDS}s"
}

# provision_database: section 2 of the runbook, and a second schema in the same database for F8.
provision_database() {
  write_secret writer
  write_secret heartbeat
  write_secret reader
  admin_sql postgres "CREATE DATABASE $FEED_DATABASE;" > /dev/null
  admin_sql "$FEED_DATABASE" "
    CREATE ROLE $WRITER_ROLE LOGIN PASSWORD '$(cat "$SUITE_STATE_DIR/secrets/writer")';
    CREATE ROLE $HEARTBEAT_ROLE LOGIN PASSWORD '$(cat "$SUITE_STATE_DIR/secrets/heartbeat")';
    CREATE ROLE $READER_ROLE LOGIN PASSWORD '$(cat "$SUITE_STATE_DIR/secrets/reader")';
    CREATE SCHEMA $FEED_SCHEMA AUTHORIZATION $WRITER_ROLE;
    CREATE SCHEMA $SECOND_SCHEMA AUTHORIZATION $WRITER_ROLE;
    GRANT USAGE ON SCHEMA $FEED_SCHEMA TO $READER_ROLE;
    ALTER DEFAULT PRIVILEGES FOR ROLE $WRITER_ROLE IN SCHEMA $FEED_SCHEMA GRANT SELECT ON TABLES TO $READER_ROLE;
    CREATE TABLE canton_pqs_heartbeat (
      feed_id text PRIMARY KEY,
      readyz_ok boolean NOT NULL,
      participant_ledger_end_offset bigint,
      written_at timestamptz NOT NULL
    );
    ALTER TABLE canton_pqs_heartbeat ENABLE ROW LEVEL SECURITY;
    GRANT SELECT, INSERT, UPDATE ON canton_pqs_heartbeat TO $HEARTBEAT_ROLE;
    CREATE POLICY own_feed_check ON canton_pqs_heartbeat TO $HEARTBEAT_ROLE
      USING (feed_id = '$FEED_ID') WITH CHECK (feed_id = '$FEED_ID');" > /dev/null
  echo "feed database $FEED_DATABASE: schema $FEED_SCHEMA of $WRITER_ROLE, heartbeat table, reader $READER_ROLE"
}

# ensure_ledger_user: LEDGER_USER exists on the validator with exactly CanReadAs(gg).
ensure_ledger_user() {
  local http_status actual_rights expected_rights
  http_status="$(curl_bounded -sS -o "$work_dir/user.out" -w '%{http_code}' -X POST "$(json_api_url "$validator_name")/v2/users" \
    -H "@$work_dir/admin.auth" -H 'Content-Type: application/json' \
    -d "$(jq -cn --arg id "$LEDGER_USER" --arg gg "$gg_party" '{
      user: {id: $id, primaryParty: "", isDeactivated: false, identityProviderId: ""},
      rights: [{kind: {CanReadAs: {value: {party: $gg}}}}]}')")"
  case "$http_status" in
    200 | 409) ;;
    *) fail "create user $LEDGER_USER on $validator_name: HTTP $http_status $(cat "$work_dir/user.out")" ;;
  esac
  expected_rights="$(jq -cn --arg gg "$gg_party" '[{right: "CanReadAs", party: $gg}]')"
  actual_rights="$(curl_bounded -sSf "$(json_api_url "$validator_name")/v2/users/$LEDGER_USER/rights" -H "@$work_dir/admin.auth" \
    | jq -c '[.rights[].kind | to_entries[0] | {right: .key, party: (.value.value.party // null)}] | sort_by(.right, .party)')"
  [[ "$actual_rights" == "$expected_rights" ]] \
    || fail "user $LEDGER_USER on $validator_name has rights $actual_rights, expected $expected_rights"
  (umask 077 && "$LOCALNET_SCRIPT_DIR/token.sh" "$LEDGER_USER" > "$SUITE_STATE_DIR/secrets/ledger.jwt")
  write_auth_header_file "$work_dir/reader.auth" "$LEDGER_USER"
  echo "ledger user $LEDGER_USER on $validator_name: CanReadAs $gg_party only"
}

set_feed_environment() {
  local jar_sha256
  jar_sha256="$(sha256sum "$PQS_JAR" | cut -d' ' -f1)"
  feed_environment=(
    "PATH=$SUITE_STATE_DIR/bin:/usr/bin:/bin" "HOME=$HOME"
    "PQS_JAR_PATH=$PQS_JAR" "PQS_JAR_SHA256=$jar_sha256" "GG_PARTY=$gg_party"
    "LEDGER_API_HOST=localhost" "LEDGER_API_PORT=$(grpc_ledger_api_port "$validator_name")"
    "JSON_LEDGER_API_URL=$(json_api_url "$validator_name")"
    "LEDGER_ACCESS_TOKEN_FILE=$SUITE_STATE_DIR/secrets/ledger.jwt" "PQS_HEALTH_PORT=$HEALTH_PORT" "FEED_ID=$FEED_ID"
    "WHSCAN_PGHOST=localhost" "WHSCAN_PGPORT=$DB_PORT" "WHSCAN_PGDATABASE=$FEED_DATABASE"
    "WHSCAN_PGSSLROOTCERT=$SUITE_STATE_DIR/certs/ca.pem"
    "WHSCAN_PQS_PGUSER=$WRITER_ROLE" "WHSCAN_PQS_PGPASSWORD_FILE=$SUITE_STATE_DIR/secrets/writer"
    "WHSCAN_PQS_SCHEMA=$FEED_SCHEMA"
    "WHSCAN_HEARTBEAT_PGUSER=$HEARTBEAT_ROLE" "WHSCAN_HEARTBEAT_PGPASSWORD_FILE=$SUITE_STATE_DIR/secrets/heartbeat"
  )
}

# feed_command <command> [VAR=value...]: pqs_feed.sh with only the feed inputs, then the overrides.
feed_command() {
  local command_name="$1"
  shift
  env -i "${feed_environment[@]}" "$@" bash "$FEED_SCRIPT" "$command_name"
}

feed_pid_is_ours() {
  [[ "$(ps -p "$1" -o args= 2> /dev/null)" == *"pqs.jar pipeline ledger postgres-document"* \
    || "$(ps -p "$1" -o args= 2> /dev/null)" == *"$FEED_SCRIPT start"* ]]
}

start_feed() {
  # exec: the pid is that of pqs_feed.sh, and then of the timeout process that runs PQS (F5).
  (exec env -i "${feed_environment[@]}" bash "$FEED_SCRIPT" start >> "$run_dir/feed.log" 2>&1 < /dev/null) &
  echo $! > "$FEED_PID_FILE"
  echo "pqs_feed.sh start (pid $(cat "$FEED_PID_FILE")); log $run_dir/feed.log"
}

stop_feed() {
  local feed_pid waited_seconds
  [[ -f "$FEED_PID_FILE" ]] || return 0
  feed_pid="$(cat "$FEED_PID_FILE")"
  [[ "$feed_pid" =~ ^[0-9]+$ ]] || fail "$FEED_PID_FILE does not hold a pid: '$feed_pid'"
  if feed_pid_is_ours "$feed_pid"; then
    kill -TERM "$feed_pid"
    for ((waited_seconds = 0; waited_seconds < PQS_STOP_SECONDS; waited_seconds++)); do
      feed_pid_is_ours "$feed_pid" || break
      sleep 1
    done
    if feed_pid_is_ours "$feed_pid"; then
      kill -KILL "$feed_pid"
      echo "feed pid $feed_pid did not stop on SIGTERM; sent SIGKILL" >&2
    fi
  fi
  rm -f "$FEED_PID_FILE"
}

# pqs_java_pid: the PQS process of this check (its health port), a child of `timeout` with a token file.
pqs_java_pid() {
  pgrep -n -f "^java .*$PQS_JAR pipeline ledger postgres-document .*--health-port $HEALTH_PORT\$" || true
}

feed_end() {
  feed_sql 'SELECT coalesce((SELECT "offset"::text FROM __watermark), $$$$);' 2> /dev/null || true
}

# wait_for_stable_feed: PQS answers /readyz, and the end of the feed holds for FEED_STABLE_POLLS polls.
wait_for_stable_feed() {
  local waited_seconds=0 stable_polls=0 previous_end="" current_end
  while ((waited_seconds < FEED_READY_SECONDS)); do
    current_end="$(feed_end)"
    if [[ -n "$current_end" && "$current_end" == "$previous_end" ]] \
      && [[ "$(curl_bounded -sS -o /dev/null -w '%{http_code}' "http://127.0.0.1:$HEALTH_PORT/readyz" 2> /dev/null)" == 200 ]]; then
      stable_polls=$((stable_polls + 1))
      if ((stable_polls >= FEED_STABLE_POLLS)); then
        echo "feed end $current_end, stable for $((stable_polls * FEED_POLL_SECONDS))s"
        return 0
      fi
    else
      stable_polls=0
    fi
    previous_end="$current_end"
    sleep "$FEED_POLL_SECONDS"
    waited_seconds=$((waited_seconds + FEED_POLL_SECONDS))
  done
  tail -n 30 "$run_dir/feed.log" >&2
  fail "the feed did not reach a stable end in ${FEED_READY_SECONDS}s (end '$current_end')"
}

# json_event_format: the event format of the feed's filter, read as gg.
json_event_format() {
  jq -cn --arg party "$gg_party" --argjson fqns "$WORMHOLE_TEMPLATE_FQNS" '{
    filtersByParty: {($party): {cumulative: ($fqns | map({identifierFilter: {TemplateFilter: {value: {
      templateId: ("#" + .), includeCreatedEventBlob: false}}}}))}},
    verbose: true}'
}

# json_update_ids <end>: the update ids of the gg transactions with a Wormhole event in (0, end], by the JSON Ledger API.
json_update_ids() {
  local end_inclusive="$1" begin_exclusive=0 http_status
  : > "$work_dir/json-update-ids"
  while ((begin_exclusive < end_inclusive)); do
    jq -cn --argjson begin "$begin_exclusive" --argjson end "$end_inclusive" --argjson format "$(json_event_format)" \
      '{beginExclusive: $begin, endInclusive: $end,
        updateFormat: {includeTransactions: {eventFormat: $format, transactionShape: "TRANSACTION_SHAPE_LEDGER_EFFECTS"}}}' \
      > "$work_dir/updates-body.json"
    http_status="$(curl_bounded -sS -o "$work_dir/updates.json" -w '%{http_code}' -X POST \
      "$(json_api_url "$validator_name")/v2/updates?limit=$JSON_PAGE_LIMIT" -H "@$work_dir/reader.auth" \
      -H 'Content-Type: application/json' --data-binary "@$work_dir/updates-body.json")"
    [[ "$http_status" == 200 ]] || fail "JSON Ledger API updates after $begin_exclusive: HTTP $http_status"
    [[ "$(jq length "$work_dir/updates.json")" -gt 0 ]] || break
    jq -r '.[] | .update.Transaction.value.updateId // empty' "$work_dir/updates.json" >> "$work_dir/json-update-ids"
    begin_exclusive="$(jq '.[-1].update | to_entries[0].value.value.offset' "$work_dir/updates.json")"
  done
  sort -u "$work_dir/json-update-ids"
}

# feed_exercises_of <update id>: the exercises of a transaction in the feed, in a form both sources share.
feed_exercises_of() {
  feed_sql "SELECT coalesce(json_agg(json_build_object(
      'nodeId', (x.exercise_event_id).node_id, 'lastDescendantNodeId', x.last_descendant_node_id,
      'templateId', x.package_id || ':' || split_part(x.template_fqn, ':', 2) || ':' || split_part(x.template_fqn, ':', 3),
      'choice', x.choice, 'consuming', x.consuming, 'actingParties', x.controllers,
      'choiceArgument', x.argument, 'exerciseResult', x.result) ORDER BY (x.exercise_event_id).node_id), '[]')
    FROM __transactions t JOIN LATERAL exercises(NULL, t.\"offset\", t.\"offset\") x ON x.exercised_at_ix = t.ix
    WHERE t.transaction_id = '$1';" | jq -S "$JQ_WITHOUT_NULL_FIELDS"
}

# json_exercises_of <update id>: the same, from update-by-id of the JSON Ledger API with the feed's filter.
json_exercises_of() {
  jq -cn --arg id "$1" --argjson format "$(json_event_format)" \
    '{updateId: $id, updateFormat: {includeTransactions: {eventFormat: $format, transactionShape: "TRANSACTION_SHAPE_LEDGER_EFFECTS"}}}' \
    > "$work_dir/update-by-id-body.json"
  curl_bounded -sSf -X POST "$(json_api_url "$validator_name")/v2/updates/update-by-id" -H "@$work_dir/reader.auth" \
    -H 'Content-Type: application/json' --data-binary "@$work_dir/update-by-id-body.json" \
    | jq -S "[.update.Transaction.value.events[] | .ExercisedEvent // empty
        | {nodeId, lastDescendantNodeId, templateId, choice, consuming, actingParties, choiceArgument, exerciseResult}]
        | sort_by(.nodeId) | $JQ_WITHOUT_NULL_FIELDS"
}

# start_pruned_offset_stub <pruned offset>: nginx on the localnet network in front of the JSON Ledger API of the
# validator, which answers latest-pruned-offsets with the given offset.
start_pruned_offset_stub() {
  local pruned_offset="$1" waited_seconds json_api_target
  json_api_target="$(participant_grpc_target_of "$validator_name" | sed 's/901$/975/')"
  cat > "$SUITE_STATE_DIR/stub.conf" <<EOF
server {
  listen $STUB_PORT;
  location = /v2/state/latest-pruned-offsets {
    default_type application/json;
    return 200 '{"participantPrunedUpToInclusive":$pruned_offset,"allDivulgedContractsPrunedUpToInclusive":$pruned_offset}';
  }
  location / {
    proxy_pass http://$json_api_target;
  }
}
EOF
  chmod 644 "$SUITE_STATE_DIR/stub.conf"
  docker run -d --name "$STUB_CONTAINER" --network "$CORE_DISCLOSURE_LOCALNET_NETWORK" \
    -p "$HOST_BIND_IP:$STUB_PORT:$STUB_PORT" -v "$SUITE_STATE_DIR/stub.conf:/etc/nginx/conf.d/default.conf:ro" \
    "$NGINX_IMAGE" > /dev/null
  for ((waited_seconds = 0; waited_seconds < DB_READY_SECONDS; waited_seconds++)); do
    if curl_bounded -sSf -o /dev/null "http://127.0.0.1:$STUB_PORT/v2/state/latest-pruned-offsets" 2> /dev/null; then
      return 0
    fi
    sleep 1
  done
  fail "the pruned offset stub does not answer after ${DB_READY_SECONDS}s"
}

# refused_start <log file> [VAR=value...]: runs start with the overrides and prints its exit status.
refused_start() {
  local log_file="$1" exit_status=0
  shift
  timeout "$REFUSAL_TIMEOUT_SECONDS" env -i "${feed_environment[@]}" "$@" bash "$FEED_SCRIPT" start > "$log_file" 2>&1 \
    || exit_status=$?
  echo "$exit_status"
}

# sql_is_refused <error text> <role> <password-file> <sql>: the SQL fails as the role, with the error text.
sql_is_refused() {
  local output
  if output="$(role_sql "$2" "$3" "$4" 2>&1)"; then
    return 1
  fi
  [[ "$output" == *"$1"* ]]
}

# start_was_refused <exit status> <expected status> <message> <log file>: start exited with the status and message, and
# did not start PQS.
start_was_refused() {
  [[ "$1" == "$2" ]] && grep -qF -- "$3" "$4" && ! grep -q 'starting PQS' "$4"
}

run_checks() {
  local end json_ids feed_ids publish_update_id template_fqns java_pid pqs_names exit_status heartbeat_row
  local heartbeat_status=0 transaction_count

  # F1
  wait_for_stable_feed
  end="$(feed_end)"
  json_ids="$(json_update_ids "$end")"
  feed_ids="$(feed_sql 'SELECT transaction_id FROM __transactions ORDER BY transaction_id;' | sort -u)"
  printf '%s\n' "$json_ids" > "$run_dir/f1-json-update-ids"
  printf '%s\n' "$feed_ids" > "$run_dir/f1-feed-update-ids"
  expect F1 "feed end $end: $(grep -c . <<<"$feed_ids") transactions in the feed, $(grep -c . <<<"$json_ids") from the JSON Ledger API, the same update ids" \
    test -n "$feed_ids" -a "$feed_ids" == "$json_ids"

  # F2
  template_fqns="$(feed_sql 'SELECT coalesce(json_agg(DISTINCT template_fqn), $$[]$$) FROM exercises();')"
  publish_update_id="$(feed_sql "SELECT t.transaction_id FROM __transactions t
    JOIN LATERAL exercises(NULL, t.\"offset\", t.\"offset\") x ON x.exercised_at_ix = t.ix
    WHERE x.choice = 'PublishMessage' AND x.result -> '_2' ? 'sequence' ORDER BY t.ix DESC LIMIT 1;")"
  # shellcheck disable=SC2016 # jq variables
  expect F2 "templates $template_fqns, all of the filter; PublishMessage with labelled fields in ${publish_update_id:-none}" \
    quiet jq -en --argjson seen "$template_fqns" --argjson allowed "$WORMHOLE_TEMPLATE_FQNS" --arg publish "$publish_update_id" \
    '($seen | length) > 0 and ($seen - $allowed | length) == 0 and ($publish | length) > 0'

  # F3
  if [[ -n "$publish_update_id" ]]; then
    feed_exercises_of "$publish_update_id" > "$run_dir/f3-feed.json"
    json_exercises_of "$publish_update_id" > "$run_dir/f3-json.json"
    # shellcheck disable=SC2016 # jq variables
    expect F3 "update $publish_update_id: $(jq length "$run_dir/f3-feed.json") exercises in the feed, $(jq length "$run_dir/f3-json.json") from update-by-id, equal" \
      quiet jq -en --slurpfile feed "$run_dir/f3-feed.json" --slurpfile json "$run_dir/f3-json.json" \
      '($feed[0] | length) > 0 and $feed[0] == $json[0]'
  else
    record F3 fail "no PublishMessage transaction in the feed"
  fi

  # F4
  java_pid="$(pqs_java_pid)"
  if [[ -n "$java_pid" ]]; then
    pqs_names="$(tr '\0' '\n' < "/proc/$java_pid/environ" | cut -d= -f1 | grep '^PQS_' | sort | paste -sd, -)"
    expect F4 "PQS (pid $java_pid) environment has $pqs_names" \
      test "$pqs_names" == "PQS_PIPELINE_OAUTH_ACCESSTOKEN,PQS_TARGET_POSTGRES_PASSWORD"
  else
    record F4 fail "no PQS process"
  fi

  # F5
  expect F5 "$(grep -o 'the token expires in [0-9]*s; PQS stops after [0-9]*s' "$run_dir/feed.log" | head -n 1)" \
    grep -q 'PQS stops after' "$run_dir/feed.log"

  # F6
  feed_command heartbeat > "$run_dir/heartbeat.log" 2>&1 || heartbeat_status=$?
  heartbeat_row="$(admin_sql "$FEED_DATABASE" "SELECT readyz_ok, participant_ledger_end_offset > 0, now() - written_at < interval '1 minute'
    FROM canton_pqs_heartbeat WHERE feed_id = '$FEED_ID';")"
  expect F6 "heartbeat exit $heartbeat_status, row (ready, ledger end, fresh) $heartbeat_row" \
    test "$heartbeat_status" == 0 -a "$heartbeat_row" == "t|t|t"
  expect F6 "the heartbeat role cannot write the row of feed $OTHER_FEED_ID" \
    sql_is_refused "row-level security" "$HEARTBEAT_ROLE" "$SUITE_STATE_DIR/secrets/heartbeat" \
    "INSERT INTO canton_pqs_heartbeat VALUES ('$OTHER_FEED_ID', true, 1, now())"

  # F7
  transaction_count="$(role_sql "$READER_ROLE" "$SUITE_STATE_DIR/secrets/reader" "SELECT count(*) FROM $FEED_SCHEMA.__transactions")"
  expect F7 "the reader role reads $transaction_count transactions, over TLS verify-full" test "${transaction_count:-0}" -gt 0
  expect F7 "the reader role cannot write the feed" \
    sql_is_refused "permission denied" "$READER_ROLE" "$SUITE_STATE_DIR/secrets/reader" \
    "DELETE FROM $FEED_SCHEMA.__transactions WHERE false"

  # F8
  exit_status="$(refused_start "$run_dir/f8-start.log" "WHSCAN_PQS_SCHEMA=$SECOND_SCHEMA")"
  expect F8 "start with a second feed schema in $FEED_DATABASE: exit $exit_status, $(grep -o 'already holds the PQS schema [a-z_]*' "$run_dir/f8-start.log" | head -n 1)" \
    start_was_refused "$exit_status" 1 "each feed schema needs its own database" "$run_dir/f8-start.log"

  # F9
  start_pruned_offset_stub "$((end + 1))"
  exit_status="$(refused_start "$run_dir/f9-start.log" "JSON_LEDGER_API_URL=http://127.0.0.1:$STUB_PORT")"
  expect F9 "start with the participant pruned up to $((end + 1)) and the feed at $end: exit $exit_status" \
    start_was_refused "$exit_status" 3 "history gap" "$run_dir/f9-start.log"
  remove_container_if_present "$STUB_CONTAINER" > /dev/null

  # F10
  stop_feed
  java_pid="$(pqs_java_pid)"
  expect F10 "PQS stopped on SIGTERM" test -z "$java_pid"
}

down() {
  stop_feed
  remove_container_if_present "$STUB_CONTAINER"
  remove_container_if_present "$DB_CONTAINER"
}

run() {
  local started_at required_tool
  gg_party="${1:-}"
  validator_name="${2:-app-provider}"
  [[ "$gg_party" =~ $PARTY_PATTERN ]] || fail "not a party id: '$gg_party'"
  validator_port_prefix "$validator_name" > /dev/null || exit 1
  for required_tool in curl jq docker openssl java sha256sum timeout pgrep; do
    command -v "$required_tool" > /dev/null || fail "$required_tool is not installed"
  done
  [[ -f "$PQS_JAR" ]] || fail "no PQS jar at $PQS_JAR; set PQS_JAR"
  started_at="$(date -u +%Y%m%dT%H%M%SZ)"
  mkdir -p "$SUITE_STATE_DIR"
  run_dir="$LOCALNET_STATE_DIR/evidence/pqs-feed/run-$started_at"
  mkdir -p "$run_dir"
  work_dir="$(mktemp -d)"
  trap 'down; cleanup_work_dir' EXIT
  write_auth_header_file "$work_dir/admin.auth"

  write_certificates
  write_psql_shim
  start_database
  provision_database
  ensure_ledger_user
  set_feed_environment
  start_feed
  run_checks
  echo "evidence: $run_dir"
  ((failed_checks == 0)) || fail "$failed_checks checks failed"
  echo "all checks passed"
}

case "${1:-}" in
  run)
    shift
    run "$@"
    ;;
  down) down ;;
  *)
    echo "usage: $0 run <gg-party> [<validator>] | down" >&2
    exit 2
    ;;
esac
