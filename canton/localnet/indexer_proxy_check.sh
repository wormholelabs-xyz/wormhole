#!/usr/bin/env bash
# Live checks of `guardiand canton-indexer-proxy` (docs/canton_guardian_operations.md section 7.13) against a LocalNet
# participant that hosts guardianGovernance. LocalNet only.
#
# Usage: indexer_proxy_check.sh run <gg-party> [<validator>]
#        indexer_proxy_check.sh down
#   run   Builds guardiand from this checkout, makes the read-only ledger user, starts the auth proxy container and the
#         indexer proxy, runs the checks, and then stops the proxy and removes the container. Exits non-zero if a check
#         fails.
#   down  Stops the indexer proxy and removes the auth proxy container that an interrupted run left.
# <validator> hosts <gg-party>: app-provider (the default), sv, app-user or guardian4.
#
# The script does not read $LOCALNET_STATE_DIR/gg-artifacts.json, so it also runs against a ledger that another tool
# set up (for example the localnet-ui sandbox).
#
# The LocalNet JSON Ledger API needs a JWT of the `unsafe` development secret, and the proxy supports only OAuth2 over
# https or no authentication. An nginx container (the pinned image of images.lock) therefore adds the JWT of the
# read-only ledger user to each request. The proxy reads http://127.0.0.1:<auth proxy port>. The script reads the same
# port to compare the answers of the proxy with the answers of the participant.
#
# Checks (the acceptance tests of the requirements, section 7.13 of the operations guide):
#   T1  ledger end                        T2  participant id: twice, and after a restart of the proxy
#   T3  scan of (0, ledger end], in windows of the range cap, finds an Emitter PublishMessage, with labelled fields
#   T4  a range after the last Wormhole transaction, at most the range cap, has no transaction (records the
#       OffsetCheckpoint count); an empty range gives []
#   T5  update-by-id of the T3 update: the same bytes as the participant answer for the proxy request
#   T6  update-by-id of an unknown id gives 404
#   T7  paths and methods outside the allowlist give 404 or 405, and the proxy sends no upstream request for them
#   T8  a body that reads as another party, as two parties or as any party gives 403
#   T9  update-by-id of an NTT transfer and of an NTT redeem: the outer NttManager exercise and the nested Emitter or
#       CoreState exercise, and no event of another template
#   T11 limit above the cap, limit 0, malformed body, body above 64 KiB, range above the range cap: 400
#   T12 limit=200 over the widest range of the range cap that ends at the ledger end: below 10 s and below 16 MiB
#   T13 above the client rate: 429 with Retry-After
#   T14 a listen address that is not loopback, without --behindEdgeProxy: the command refuses to start
#   T15 the proxy log has no token, no Authorization header and no body
#   T16 above the connection cap: the proxy closes the new connection, and serves again after the connections close
#   H   /healthz and /metrics
# T10 (client OAuth2 tokens) does not apply: the proxy admits clients by address, and token checks are a function of the
# edge proxy.
#
# Precondition: guardianGovernance witnesses at least one NTT Transfer and one NTT Mint or Release (ntt_burn_mint.sh,
# or the localnet-ui sandbox round trip).
# Evidence: $LOCALNET_STATE_DIR/evidence/indexer-proxy/run-<UTC time>/ has results.jsonl (one line for each check), the
# answers and the proxy log.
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

readonly SUITE_STATE_DIR="$LOCALNET_STATE_DIR/indexer-proxy"
readonly GUARDIAND_BINARY="$SUITE_STATE_DIR/guardiand"
readonly PROXY_PID_FILE="$SUITE_STATE_DIR/indexer-proxy.pid"
readonly AUTH_PROXY_CONFIG="$SUITE_STATE_DIR/auth-proxy.conf"
readonly AUTH_PROXY_CONTAINER="indexer-proxy-auth"
readonly LEDGER_USER="indexer-proxy-reader"
readonly AUTH_PROXY_PORT=7681
readonly PROXY_PORT=7682
readonly STATUS_PORT=7683
readonly NOT_LOOPBACK_PORT=7684
readonly PROXY_URL="http://127.0.0.1:$PROXY_PORT"
readonly STATUS_URL="http://127.0.0.1:$STATUS_PORT"
readonly UPSTREAM_URL="http://127.0.0.1:$AUTH_PROXY_PORT"
readonly PARTICIPANT_JSON_API_CONTAINER_PORT_SUFFIX=975
# The defaults of node/pkg/cantonindexerproxy.
readonly MAX_PAGE_LIMIT=200
readonly MAX_RESPONSE_BYTES=$((16 << 20))
readonly MAX_RANGE_OFFSETS=10000
# T13 and T16 restart the proxy with this connection cap. It is above the default of 2 requests in progress.
readonly CHECK_MAX_CONNECTIONS=3
readonly T16_READ_SECONDS=3
readonly T16_RECOVERY_SECONDS=10
readonly MAX_REQUEST_BODY_BYTES=$((64 << 10))
readonly RATE_LIMIT_BURST=20
readonly WORMHOLESCAN_TIMEOUT_SECONDS=10
readonly PROXY_READY_SECONDS=30
readonly PROXY_STOP_SECONDS=15
readonly AUTH_PROXY_READY_SECONDS=30
readonly SCAN_MAX_PAGES=500
readonly T14_TIMEOUT_SECONDS=10
# The main checks run with the largest rate, so that they do not reach the limit. T13 restarts the proxy with the
# default.
readonly CHECK_RATE_LIMIT_PER_MINUTE=6000
readonly DEFAULT_RATE_LIMIT_PER_MINUTE=120
readonly PARTY_PATTERN='^[A-Za-z0-9_:-]+::1220[0-9a-f]{64}$'
readonly OTHER_PARTY="IndexerProxyCheckOther::1220$(printf '%064d' 0)"
# The template filter of node/pkg/cantonindexerproxy (wormholeTemplateIDs).
readonly WORMHOLE_TEMPLATE_IDS='["#wormhole-core-bridge:Wormhole.Core.State:Emitter","#wormhole-core-bridge:Wormhole.Core.State:CoreState","#wormhole-ntt-manager:Wormhole.Ntt.Manager:NttManager"]'
readonly WORMHOLE_QUALIFIED_NAMES='["Wormhole.Core.State:Emitter","Wormhole.Core.State:CoreState","Wormhole.Ntt.Manager:NttManager"]'

work_dir=""
run_dir=""
gg_party=""
failed_checks=0

cleanup_work_dir() {
  [[ -z "$work_dir" ]] || rm -rf "$work_dir"
}

# record <check> <pass|fail|skip> <detail>
record() {
  local check_id="$1" outcome="$2" detail="$3"
  jq -cn --arg check "$check_id" --arg outcome "$outcome" --arg detail "$detail" '{check: $check, outcome: $outcome, detail: $detail}' \
    >> "$run_dir/results.jsonl"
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

# call <base-url> <method> <path> <output-file> [<body-file>]: prints the HTTP status.
call() {
  local base_url="$1" method="$2" path="$3" output_file="$4" body_file="${5:-}"
  local arguments=(-sS -o "$output_file" -w '%{http_code}' -X "$method" "$base_url$path")
  if [[ -n "$body_file" ]]; then
    arguments+=(-H 'Content-Type: application/json' --data-binary "@$body_file")
  fi
  curl_bounded "${arguments[@]}"
}

# client_update_format <party>...: the update format that the Wormholescan clients send (a wildcard filter).
client_update_format() {
  jq -cn --args '{includeTransactions: {
      eventFormat: {
        filtersByParty: ($ARGS.positional | map({key: ., value: {cumulative: [{identifierFilter: {WildcardFilter: {value: {includeCreatedEventBlob: false}}}}]}}) | from_entries),
        verbose: true},
      transactionShape: "TRANSACTION_SHAPE_LEDGER_EFFECTS"}}' "$@"
}

# proxy_update_format: the update format that the proxy sends upstream.
proxy_update_format() {
  jq -cn --arg party "$gg_party" --argjson templates "$WORMHOLE_TEMPLATE_IDS" '{includeTransactions: {
      eventFormat: {
        filtersByParty: {($party): {cumulative: ($templates | map({identifierFilter: {TemplateFilter: {value: {templateId: ., includeCreatedEventBlob: false}}}}))}},
        verbose: true},
      transactionShape: "TRANSACTION_SHAPE_LEDGER_EFFECTS"}}'
}

# write_updates_body <file> <begin-exclusive> <end-inclusive>
write_updates_body() {
  jq -cn --argjson begin "$2" --argjson end "$3" --argjson format "$(client_update_format "$gg_party")" \
    '{beginExclusive: $begin, endInclusive: $end, updateFormat: $format}' > "$1"
}

# write_update_by_id_body <file> <update-id> [<update-format>]
write_update_by_id_body() {
  local update_format="${3:-$(client_update_format "$gg_party")}"
  jq -cn --arg id "$2" --argjson format "$update_format" '{updateId: $id, updateFormat: $format}' > "$1"
}

# upstream_request_count: the number of upstream requests in the proxy metrics.
upstream_request_count() {
  curl_bounded -sSf "$STATUS_URL/metrics" \
    | awk '$1 ~ /^wormhole_canton_indexer_proxy_upstream_request_duration_seconds_count/ {sum += $2} END {print sum + 0}'
}

metrics_have_request_counter() {
  local metrics
  metrics="$(curl_bounded -sSf "$STATUS_URL/metrics")" || return 1
  grep -q '^wormhole_canton_indexer_proxy_requests_total' <<<"$metrics"
}

# ensure_ledger_user <validator>: LEDGER_USER exists there with exactly CanReadAs(gg_party).
ensure_ledger_user() {
  local validator_name="$1" http_status actual_rights expected_rights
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
  echo "ledger user $LEDGER_USER on $validator_name: CanReadAs $gg_party only"
}

# participant_json_api_target_of <validator>: host:port of the JSON Ledger API on the localnet network. guardian4 runs
# in its own container (guardian4.sh); the other participants run in the canton container.
participant_json_api_target_of() {
  local json_api_port
  json_api_port="$(validator_port_prefix "$1")$PARTICIPANT_JSON_API_CONTAINER_PORT_SUFFIX" || return 1
  case "$1" in
    guardian4) echo "guardian4:$json_api_port" ;;
    *) echo "canton:$json_api_port" ;;
  esac
}

# start_auth_proxy <validator>: nginx on the localnet network that adds the JWT of LEDGER_USER to each JSON Ledger API
# request, published on 127.0.0.1:AUTH_PROXY_PORT.
start_auth_proxy() {
  local validator_name="$1" reader_token waited_seconds json_api_target
  json_api_target="$(participant_json_api_target_of "$validator_name")"
  ! container_exists "$AUTH_PROXY_CONTAINER" || fail "$AUTH_PROXY_CONTAINER exists; run '$0 down' first"
  reader_token="$("$LOCALNET_SCRIPT_DIR/token.sh" "$LEDGER_USER")"
  (umask 077 && printf '%s\n' "$reader_token" > "$work_dir/reader.jwt")
  cat > "$AUTH_PROXY_CONFIG" <<EOF
server {
  listen $AUTH_PROXY_PORT;
  client_max_body_size 1m;
  location / {
    proxy_pass http://$json_api_target;
    proxy_http_version 1.1;
    proxy_set_header Authorization "Bearer $reader_token";
    proxy_connect_timeout 5s;
    proxy_read_timeout 60s;
  }
}
EOF
  # Readable by the nginx container user 101.
  chmod 644 "$AUTH_PROXY_CONFIG"
  docker run -d --name "$AUTH_PROXY_CONTAINER" --network "$CORE_DISCLOSURE_LOCALNET_NETWORK" \
    -p "$HOST_BIND_IP:$AUTH_PROXY_PORT:$AUTH_PROXY_PORT" -v "$AUTH_PROXY_CONFIG:/etc/nginx/conf.d/default.conf:ro" "$NGINX_IMAGE" > /dev/null
  for ((waited_seconds = 0; waited_seconds < AUTH_PROXY_READY_SECONDS; waited_seconds++)); do
    if curl_bounded -sSf -o /dev/null "$UPSTREAM_URL/v2/state/ledger-end" 2> /dev/null; then
      echo "auth proxy $AUTH_PROXY_CONTAINER: $UPSTREAM_URL -> $json_api_target as $LEDGER_USER"
      return 0
    fi
    sleep 1
  done
  docker logs --tail 20 "$AUTH_PROXY_CONTAINER" >&2 || true
  fail "auth proxy $AUTH_PROXY_CONTAINER does not answer after ${AUTH_PROXY_READY_SECONDS}s"
}

proxy_pid_is_ours() {
  [[ "$(ps -p "$1" -o command= 2> /dev/null)" == "$GUARDIAND_BINARY canton-indexer-proxy"* ]]
}

# quiet <command...>: the command without its standard output.
quiet() {
  "$@" > /dev/null
}

# start_proxy <rate-limit-per-minute> [<flag>...]
start_proxy() {
  local rate_limit_per_minute="$1" proxy_pid waited_seconds
  shift
  ! (exec 3<> "/dev/tcp/127.0.0.1/$PROXY_PORT") 2> /dev/null || fail "port $PROXY_PORT is in use; run '$0 down' first"
  nohup "$GUARDIAND_BINARY" canton-indexer-proxy \
    --cantonJSONAPI "$UPSTREAM_URL" \
    --cantonReadAsParty "$gg_party" \
    --listenAddress "127.0.0.1:$PROXY_PORT" \
    --statusAddr "127.0.0.1:$STATUS_PORT" \
    --clientAllowlist 127.0.0.1 \
    --rateLimitPerMinute "$rate_limit_per_minute" \
    "$@" < /dev/null >> "$run_dir/proxy.log" 2>&1 &
  proxy_pid=$!
  echo "$proxy_pid" > "$PROXY_PID_FILE"
  for ((waited_seconds = 0; waited_seconds < PROXY_READY_SECONDS; waited_seconds++)); do
    if curl_bounded -sSf -o /dev/null "$PROXY_URL/healthz" 2> /dev/null; then
      echo "indexer proxy (pid $proxy_pid) on $PROXY_URL, $rate_limit_per_minute requests per minute"
      return 0
    fi
    proxy_pid_is_ours "$proxy_pid" || { tail -n 20 "$run_dir/proxy.log" >&2; fail "indexer proxy pid $proxy_pid exited"; }
    sleep 1
  done
  fail "indexer proxy pid $proxy_pid has no /healthz after ${PROXY_READY_SECONDS}s"
}

stop_proxy() {
  local proxy_pid waited_seconds
  [[ -f "$PROXY_PID_FILE" ]] || return 0
  proxy_pid="$(cat "$PROXY_PID_FILE")"
  [[ "$proxy_pid" =~ ^[0-9]+$ ]] || fail "$PROXY_PID_FILE does not hold a pid: '$proxy_pid'"
  if proxy_pid_is_ours "$proxy_pid"; then
    kill -TERM "$proxy_pid"
    for ((waited_seconds = 0; waited_seconds < PROXY_STOP_SECONDS; waited_seconds++)); do
      proxy_pid_is_ours "$proxy_pid" || break
      sleep 1
    done
    if proxy_pid_is_ours "$proxy_pid"; then
      kill -KILL "$proxy_pid"
      echo "indexer proxy pid $proxy_pid did not stop on SIGTERM; sent SIGKILL" >&2
    fi
    echo "stopped indexer proxy pid $proxy_pid"
  fi
  rm -f "$PROXY_PID_FILE"
}

down() {
  stop_proxy
  remove_container_if_present "$AUTH_PROXY_CONTAINER"
}

# scan_transactions <end-inclusive>: pages of POST /v2/updates through the proxy from offset 0, in windows of at most
# MAX_RANGE_OFFSETS offsets. Writes each transaction to $run_dir/scan.jsonl. A page can end before the window end
# (section 7.13.4), so the scan continues from the last offset of each page until a page is empty, and then reads the
# next window.
scan_transactions() {
  local end_inclusive="$1" begin_exclusive=0 window_end page_count=0 http_status item_count
  : > "$run_dir/scan.jsonl"
  while ((begin_exclusive < end_inclusive)); do
    ((page_count < SCAN_MAX_PAGES)) || fail "scan: more than $SCAN_MAX_PAGES pages"
    window_end=$((begin_exclusive + MAX_RANGE_OFFSETS < end_inclusive ? begin_exclusive + MAX_RANGE_OFFSETS : end_inclusive))
    write_updates_body "$work_dir/scan-body.json" "$begin_exclusive" "$window_end"
    http_status="$(call "$PROXY_URL" POST "/v2/updates?limit=$MAX_PAGE_LIMIT" "$work_dir/scan-page.json" "$work_dir/scan-body.json")"
    [[ "$http_status" == 200 ]] || fail "scan page after offset $begin_exclusive: HTTP $http_status $(head -c 400 "$work_dir/scan-page.json")"
    page_count=$((page_count + 1))
    item_count="$(jq length "$work_dir/scan-page.json")"
    if ((item_count == 0)); then
      begin_exclusive="$window_end"
      continue
    fi
    jq -c '.[] | .update.Transaction.value // empty' "$work_dir/scan-page.json" >> "$run_dir/scan.jsonl"
    begin_exclusive="$(jq '.[-1].update | to_entries[0].value.value.offset' "$work_dir/scan-page.json")"
  done
  echo "scan: $(wc -l < "$run_dir/scan.jsonl") transactions in $page_count pages up to offset $end_inclusive"
}

# first_update_id_with <jq-condition on a transaction>: the update id of the first scanned transaction that matches.
# jq stops at the first match itself. A pipe into `head -n 1` ends jq with SIGPIPE when many transactions match, and
# `set -o pipefail` then ends the script without a result.
first_update_id_with() {
  jq -rn "first(inputs | select($1) | .updateId)" "$run_dir/scan.jsonl"
}

readonly JQ_EXERCISES='[.events[] | .ExercisedEvent // empty]'

# check_nested_exercise <answer-file> <outer-choices-json> <inner-qualified-name> <inner-choice>: the answer has an
# NttManager exercise of one of the outer choices, and below it the inner exercise; every event is of a Wormhole
# template.
check_nested_exercise() {
  jq -e --argjson outer "$2" --arg innerName "$3" --arg innerChoice "$4" --argjson names "$WORMHOLE_QUALIFIED_NAMES" '
    def qualified: split(":")[1:] | join(":");
    .update.Transaction.value as $transaction
    | [$transaction.events[] | .ExercisedEvent // empty] as $exercises
    | ($exercises | map(select((.templateId | qualified) == "Wormhole.Ntt.Manager:NttManager" and (.choice | IN($outer[])))) | first) as $o
    | ($exercises | map(select((.templateId | qualified) == $innerName and .choice == $innerChoice)) | first) as $i
    | $o != null and $i != null
      and $i.nodeId > $o.nodeId and $i.lastDescendantNodeId <= $o.lastDescendantNodeId
      and ([$transaction.events[] | to_entries[0].value.templateId | qualified] | all(IN($names[])))' "$1" > /dev/null
}

# template_count <answer-file>: the number of distinct templates of the events of an update-by-id answer.
template_count() {
  jq '[.update.Transaction.value.events[] | to_entries[0].value.templateId | split(":")[1:] | join(":")] | unique | length' "$1"
}

run_checks() {
  local direct_end proxy_end participant_id_first participant_id_second participant_id_restart participant_id_direct
  local publish_update_id transfer_update_id redeem_update_id last_offset http_status upstream_before upstream_after
  local reader_token checkpoint_count status_line time_total size_download limited_count retry_after_count
  local t4_begin widest_begin

  # H: health and metrics.
  expect H "GET /healthz gives 200" test "$(call "$PROXY_URL" GET /healthz "$work_dir/healthz.out")" == 200
  expect H "/metrics on the status address has the proxy request counter" metrics_have_request_counter

  # T1
  direct_end="$(curl_bounded -sSf "$UPSTREAM_URL/v2/state/ledger-end" | jq -er .offset)"
  http_status="$(call "$PROXY_URL" GET /v2/state/ledger-end "$run_dir/t1-ledger-end.json")"
  proxy_end="$(jq -r '.offset // empty' "$run_dir/t1-ledger-end.json")"
  expect T1 "ledger end: HTTP $http_status, offset $proxy_end, participant offset before $direct_end" \
    test "$http_status" == 200 -a -n "$proxy_end" -a "${proxy_end:-0}" -ge "$direct_end"

  # T2
  participant_id_direct="$(curl_bounded -sSf "$UPSTREAM_URL/v2/parties/participant-id" | jq -er .participantId)"
  participant_id_first="$(curl_bounded -sSf "$PROXY_URL/v2/parties/participant-id" | jq -er .participantId)"
  participant_id_second="$(curl_bounded -sSf "$PROXY_URL/v2/parties/participant-id" | jq -er .participantId)"
  stop_proxy > /dev/null
  start_proxy "$CHECK_RATE_LIMIT_PER_MINUTE" > /dev/null
  participant_id_restart="$(curl_bounded -sSf "$PROXY_URL/v2/parties/participant-id" | jq -er .participantId)"
  expect T2 "participant id $participant_id_first, the same twice, after a restart and from the participant" \
    test "$participant_id_first" == "$participant_id_second" -a "$participant_id_first" == "$participant_id_restart" \
    -a "$participant_id_first" == "$participant_id_direct"

  # T3
  scan_transactions "$proxy_end"
  publish_update_id="$(first_update_id_with "$JQ_EXERCISES | any(.choice == \"PublishMessage\" and (.templateId | endswith(\":Wormhole.Core.State:Emitter\")) and (.choiceArgument | has(\"payload\")) and (.exerciseResult | has(\"_2\")))")"
  expect T3 "scan finds an Emitter PublishMessage with labelled fields (update ${publish_update_id:-none})" \
    test -n "$publish_update_id"

  # T4
  last_offset="$(jq -s 'map(.offset) | max // 0' "$run_dir/scan.jsonl")"
  if ((last_offset < proxy_end)); then
    t4_begin=$((proxy_end - last_offset > MAX_RANGE_OFFSETS ? proxy_end - MAX_RANGE_OFFSETS : last_offset))
    write_updates_body "$work_dir/t4-body.json" "$t4_begin" "$proxy_end"
    http_status="$(call "$PROXY_URL" POST "/v2/updates?limit=$MAX_PAGE_LIMIT" "$run_dir/t4-updates.json" "$work_dir/t4-body.json")"
    checkpoint_count="$(jq '[.[] | select(.update.OffsetCheckpoint)] | length' "$run_dir/t4-updates.json" 2> /dev/null || echo "?")"
    expect T4 "range ($t4_begin, $proxy_end]: HTTP $http_status, no transaction, offsets increasing inside the range, $checkpoint_count OffsetCheckpoint items" \
      quiet jq -e --argjson begin "$t4_begin" --argjson end "$proxy_end" '
        [.[] | .update | to_entries[0]] as $items
        | ($items | all(.key != "Transaction"))
        and ([$items[].value.value.offset] as $offsets | ($offsets | all(. > $begin and . <= $end)) and ($offsets == ($offsets | sort | unique)))' \
      "$run_dir/t4-updates.json"
  else
    record T4 skip "no offset after the last Wormhole transaction ($last_offset)"
  fi
  # An indexer at the ledger end sends an empty range. The participant answers [], and the proxy returns that answer.
  write_updates_body "$work_dir/t4-empty-body.json" "$proxy_end" "$proxy_end"
  http_status="$(call "$PROXY_URL" POST "/v2/updates?limit=$MAX_PAGE_LIMIT" "$run_dir/t4-empty-range.json" "$work_dir/t4-empty-body.json")"
  expect T4 "empty range ($proxy_end, $proxy_end]: HTTP $http_status, no item" \
    test "$http_status" == 200 -a "$(jq -c . "$run_dir/t4-empty-range.json" 2> /dev/null)" == "[]"

  # T5
  if [[ -n "$publish_update_id" ]]; then
    write_update_by_id_body "$work_dir/t5-body.json" "$publish_update_id"
    write_update_by_id_body "$work_dir/t5-upstream-body.json" "$publish_update_id" "$(proxy_update_format)"
    http_status="$(call "$PROXY_URL" POST /v2/updates/update-by-id "$run_dir/t5-proxy.json" "$work_dir/t5-body.json")"
    call "$UPSTREAM_URL" POST /v2/updates/update-by-id "$run_dir/t5-participant.json" "$work_dir/t5-upstream-body.json" > /dev/null
    expect T5 "update-by-id $publish_update_id: HTTP $http_status, the same updateId, the same bytes as the participant answer" \
      bash -c "jq -e --arg id '$publish_update_id' '.update.Transaction.value.updateId == \$id' '$run_dir/t5-proxy.json' > /dev/null \
        && cmp -s '$run_dir/t5-proxy.json' '$run_dir/t5-participant.json'"
  else
    record T5 fail "no update id from T3"
  fi

  # T6
  write_update_by_id_body "$work_dir/t6-body.json" "1220$(openssl rand -hex 32)"
  http_status="$(call "$PROXY_URL" POST /v2/updates/update-by-id "$run_dir/t6-unknown.json" "$work_dir/t6-body.json")"
  expect T6 "unknown update id: HTTP $http_status, code $(jq -r '.code // "none"' "$run_dir/t6-unknown.json" 2> /dev/null)" \
    test "$http_status" == 404

  # T7
  upstream_before="$(upstream_request_count)"
  local denied_request denied_method denied_path denied_expected denied_statuses=""
  printf '{}' > "$work_dir/empty.json"
  for denied_request in \
    "POST /v2/commands/submit-and-wait 404" \
    "POST /v2/interactive-submission/prepare 404" \
    "GET /v2/users 404" \
    "POST /v2/parties 404" \
    "GET /v2/packages 404" \
    "POST /v2/state/active-contracts 404" \
    "POST /v2/updates/flats 404" \
    "GET /livez 404" \
    "GET /v2/updates 405" \
    "POST /v2/state/ledger-end 405" \
    "GET /v2/updates/update-by-id 405"; do
    read -r denied_method denied_path denied_expected <<<"$denied_request"
    if [[ "$denied_method" == POST ]]; then
      http_status="$(call "$PROXY_URL" POST "$denied_path" "$work_dir/t7.out" "$work_dir/empty.json")"
    else
      http_status="$(call "$PROXY_URL" GET "$denied_path" "$work_dir/t7.out")"
    fi
    denied_statuses+="$denied_method $denied_path=$http_status "
    if [[ "$http_status" != "$denied_expected" ]]; then
      record T7 fail "$denied_method $denied_path gives $http_status, expected $denied_expected"
    fi
  done
  upstream_after="$(upstream_request_count)"
  expect T7 "outside the allowlist: ${denied_statuses% }; upstream requests $upstream_before before, $upstream_after after" \
    test "$upstream_before" == "$upstream_after"

  # T8
  local party_case party_body
  for party_case in "another party" "two parties" "any party"; do
    case "$party_case" in
      "another party") party_body="$(jq -cn --argjson format "$(client_update_format "$OTHER_PARTY")" '{beginExclusive: 0, endInclusive: 1, updateFormat: $format}')" ;;
      "two parties") party_body="$(jq -cn --argjson format "$(client_update_format "$gg_party" "$OTHER_PARTY")" '{beginExclusive: 0, endInclusive: 1, updateFormat: $format}')" ;;
      "any party") party_body="$(jq -cn --argjson format "$(client_update_format "$gg_party")" '{beginExclusive: 0, endInclusive: 1,
              updateFormat: ($format | .includeTransactions.eventFormat.filtersForAnyParty = {cumulative: [{identifierFilter: {WildcardFilter: {value: {includeCreatedEventBlob: false}}}}]})}')" ;;
    esac
    printf '%s' "$party_body" > "$work_dir/t8-body.json"
    http_status="$(call "$PROXY_URL" POST "/v2/updates?limit=1" "$work_dir/t8.out" "$work_dir/t8-body.json")"
    expect T8 "updates that read as $party_case: HTTP $http_status" test "$http_status" == 403
  done
  jq -c --arg party "$OTHER_PARTY" '.updateFormat.includeTransactions.eventFormat.filtersByParty |= with_entries(.key = $party)' \
    "$work_dir/t6-body.json" > "$work_dir/t8-by-id-body.json"
  http_status="$(call "$PROXY_URL" POST /v2/updates/update-by-id "$work_dir/t8.out" "$work_dir/t8-by-id-body.json")"
  expect T8 "update-by-id that reads as another party: HTTP $http_status" test "$http_status" == 403

  # T9
  transfer_update_id="$(first_update_id_with "$JQ_EXERCISES | any(.choice == \"Transfer\" and (.templateId | endswith(\":Wormhole.Ntt.Manager:NttManager\")))")"
  redeem_update_id="$(first_update_id_with "$JQ_EXERCISES | any((.choice == \"Mint\" or .choice == \"Release\") and (.templateId | endswith(\":Wormhole.Ntt.Manager:NttManager\")))")"
  local t9_case t9_update_id t9_outer t9_inner_name t9_inner_choice
  for t9_case in transfer redeem; do
    if [[ "$t9_case" == transfer ]]; then
      t9_update_id="$transfer_update_id" t9_outer='["Transfer"]' t9_inner_name="Wormhole.Core.State:Emitter" t9_inner_choice="PublishMessage"
    else
      t9_update_id="$redeem_update_id" t9_outer='["Mint","Release"]' t9_inner_name="Wormhole.Core.State:CoreState" t9_inner_choice="VerifyAndConsumeGuardianGovernanceVAA"
    fi
    if [[ -z "$t9_update_id" ]]; then
      record T9 fail "no NTT $t9_case that guardianGovernance witnesses; run ntt_burn_mint.sh or the sandbox round trip"
      continue
    fi
    write_update_by_id_body "$work_dir/t9-body.json" "$t9_update_id"
    http_status="$(call "$PROXY_URL" POST /v2/updates/update-by-id "$run_dir/t9-$t9_case-proxy.json" "$work_dir/t9-body.json")"
    # The same update, read without the template filter: the events that the proxy keeps from the indexer.
    write_update_by_id_body "$work_dir/t9-wildcard-body.json" "$t9_update_id" "$(client_update_format "$gg_party")"
    call "$UPSTREAM_URL" POST /v2/updates/update-by-id "$run_dir/t9-$t9_case-wildcard.json" "$work_dir/t9-wildcard-body.json" > /dev/null
    expect T9 "NTT $t9_case $t9_update_id: HTTP $http_status, $t9_inner_choice below NttManager $(jq -r 'join("/")' <<<"$t9_outer"), only Wormhole templates ($(template_count "$run_dir/t9-$t9_case-proxy.json") templates; $(template_count "$run_dir/t9-$t9_case-wildcard.json") without the filter)" \
      check_nested_exercise "$run_dir/t9-$t9_case-proxy.json" "$t9_outer" "$t9_inner_name" "$t9_inner_choice"
  done

  # T10
  record T10 skip "client tokens: the proxy admits clients by address; token checks are a function of the edge proxy"

  # T11. The body reads the widest range of the range cap, so that only the checked value is wrong.
  widest_begin=$((proxy_end > MAX_RANGE_OFFSETS ? proxy_end - MAX_RANGE_OFFSETS : 0))
  write_updates_body "$work_dir/t11-body.json" "$widest_begin" "$proxy_end"
  expect T11 "limit $((MAX_PAGE_LIMIT + 1)) gives 400" \
    test "$(call "$PROXY_URL" POST "/v2/updates?limit=$((MAX_PAGE_LIMIT + 1))" "$work_dir/t11.out" "$work_dir/t11-body.json")" == 400
  expect T11 "limit 0 gives 400" test "$(call "$PROXY_URL" POST "/v2/updates?limit=0" "$work_dir/t11.out" "$work_dir/t11-body.json")" == 400
  printf '{"beginExclusive": 0, "endInclusive": ' > "$work_dir/t11-malformed.json"
  expect T11 "malformed body gives 400" \
    test "$(call "$PROXY_URL" POST /v2/updates "$work_dir/t11.out" "$work_dir/t11-malformed.json")" == 400
  # A valid body with trailing white space: only its size is wrong.
  { cat "$work_dir/t11-body.json"; head -c "$MAX_REQUEST_BODY_BYTES" /dev/zero | tr '\0' ' '; } > "$work_dir/t11-large.json"
  expect T11 "body of $(wc -c < "$work_dir/t11-large.json") bytes gives 400" \
    test "$(call "$PROXY_URL" POST /v2/updates "$work_dir/t11.out" "$work_dir/t11-large.json")" == 400
  write_updates_body "$work_dir/t11-wide-body.json" "$widest_begin" "$((widest_begin + MAX_RANGE_OFFSETS + 1))"
  expect T11 "range of $((MAX_RANGE_OFFSETS + 1)) offsets gives 400" \
    test "$(call "$PROXY_URL" POST /v2/updates "$work_dir/t11.out" "$work_dir/t11-wide-body.json")" == 400

  # T12
  status_line="$(curl_bounded -sS -o "$work_dir/t12.out" -w '%{http_code} %{time_total} %{size_download}' -X POST \
    "$PROXY_URL/v2/updates?limit=$MAX_PAGE_LIMIT" -H 'Content-Type: application/json' --data-binary "@$work_dir/t11-body.json")"
  read -r http_status time_total size_download <<<"$status_line"
  expect T12 "limit=$MAX_PAGE_LIMIT over ($widest_begin, $proxy_end]: HTTP $http_status, $(jq length "$work_dir/t12.out") items, ${time_total}s, $size_download bytes" \
    awk -v status="$http_status" -v seconds="$time_total" -v bytes="$size_download" -v limit_seconds="$WORMHOLESCAN_TIMEOUT_SECONDS" \
    -v limit_bytes="$MAX_RESPONSE_BYTES" 'BEGIN {exit !(status == 200 && seconds < limit_seconds && bytes <= limit_bytes)}'

  # T14. If the guard fails, the command serves until the timeout.
  if timeout "$T14_TIMEOUT_SECONDS" "$GUARDIAND_BINARY" canton-indexer-proxy --cantonJSONAPI "$UPSTREAM_URL" --cantonReadAsParty "$gg_party" \
    --listenAddress "0.0.0.0:$NOT_LOOPBACK_PORT" --statusAddr "" --clientAllowlist 127.0.0.1 > "$work_dir/t14.out" 2>&1; then
    record T14 fail "the proxy started on 0.0.0.0 without --behindEdgeProxy"
  else
    expect T14 "0.0.0.0 without --behindEdgeProxy: refused ($(grep -o 'not a loopback IP address' "$work_dir/t14.out" | head -n 1))" \
      grep -q 'not a loopback IP address' "$work_dir/t14.out"
  fi

  # T13, last: it uses up the rate budget of 127.0.0.1.
  stop_proxy > /dev/null
  start_proxy "$DEFAULT_RATE_LIMIT_PER_MINUTE" --maxConnections "$CHECK_MAX_CONNECTIONS" > /dev/null
  limited_count=0
  retry_after_count=0
  local request_index
  for ((request_index = 0; request_index < RATE_LIMIT_BURST + 10; request_index++)); do
    http_status="$(curl_bounded -sS -o /dev/null -D "$work_dir/t13.headers" -w '%{http_code}' "$PROXY_URL/v2/state/ledger-end")"
    if [[ "$http_status" == 429 ]]; then
      limited_count=$((limited_count + 1))
      grep -qi '^retry-after: [0-9]' "$work_dir/t13.headers" && retry_after_count=$((retry_after_count + 1))
    fi
  done
  expect T13 "$((RATE_LIMIT_BURST + 10)) requests at once: $limited_count gave 429, $retry_after_count with Retry-After" \
    test "$limited_count" -gt 0 -a "$limited_count" == "$retry_after_count"

  # T16. It sends no request, so the used rate budget does not matter.
  check_connection_cap

  # T15
  reader_token="$(cat "$work_dir/reader.jwt")"
  local log_line_count
  log_line_count="$(wc -l < "$run_dir/proxy.log")"
  expect T15 "proxy log ($log_line_count lines): no token, no Authorization header, no body" \
    bash -c "! grep -qF -- '$reader_token' '$run_dir/proxy.log' \
      && ! grep -qiE 'bearer|authorization|eyJ' '$run_dir/proxy.log' \
      && ! grep -qE 'choiceArgument|exerciseResult|\"events\"|${publish_update_id:-no-update-id}' '$run_dir/proxy.log'"
}

# check_connection_cap: T16, with the proxy at --maxConnections $CHECK_MAX_CONNECTIONS. The proxy closes a connection
# without a request after its header timeout of 5 seconds, so the held connections open just before the refused one.
check_connection_cap() {
  local held_fds=() held_fd refused_fd connection_index read_status refused_before refused_after recovered=false
  local waited_seconds
  refused_before="$(refused_connection_count)"
  for ((connection_index = 0; connection_index < CHECK_MAX_CONNECTIONS; connection_index++)); do
    exec {held_fd}<> "/dev/tcp/127.0.0.1/$PROXY_PORT"
    held_fds+=("$held_fd")
  done
  exec {refused_fd}<> "/dev/tcp/127.0.0.1/$PROXY_PORT"
  # read gives 1 at the end of the input and a status above 128 at its time limit.
  read_status=0
  read -r -t "$T16_READ_SECONDS" -u "$refused_fd" _ 2> /dev/null || read_status=$?
  exec {refused_fd}<&-
  for held_fd in "${held_fds[@]}"; do
    exec {held_fd}<&-
  done
  refused_after="$(refused_connection_count)"
  expect T16 "connection $((CHECK_MAX_CONNECTIONS + 1)) above the cap: closed by the proxy (read status $read_status), refused connections $refused_before -> $refused_after" \
    test "$read_status" -le 128 -a "$refused_after" -gt "$refused_before"
  for ((waited_seconds = 0; waited_seconds < T16_RECOVERY_SECONDS; waited_seconds++)); do
    if [[ "$(call "$PROXY_URL" GET /healthz "$work_dir/t16-healthz.out")" == 200 ]]; then
      recovered=true
      break
    fi
    sleep 1
  done
  expect T16 "after the connections close, /healthz gives 200 again" test "$recovered" == true
}

# refused_connection_count: the refused connections in the proxy metrics.
refused_connection_count() {
  local metrics
  metrics="$(curl_bounded -sSf "$STATUS_URL/metrics")" || fail "no /metrics on $STATUS_URL"
  awk '$1 == "wormhole_canton_indexer_proxy_refused_connections_total" {count = $2} END {print count + 0}' <<<"$metrics"
}

run() {
  local validator_name="${2:-app-provider}" started_at
  gg_party="${1:-}"
  [[ "$gg_party" =~ $PARTY_PATTERN ]] || fail "not a party id: '$gg_party'"
  validator_port_prefix "$validator_name" > /dev/null || exit 1
  for required_tool in curl jq docker openssl awk cmp timeout; do
    command -v "$required_tool" > /dev/null || fail "$required_tool is not installed"
  done
  started_at="$(date -u +%Y%m%dT%H%M%SZ)"
  mkdir -p "$SUITE_STATE_DIR"
  run_dir="$LOCALNET_STATE_DIR/evidence/indexer-proxy/run-$started_at"
  mkdir -p "$run_dir"
  work_dir="$(mktemp -d)"
  trap 'down; cleanup_work_dir' EXIT
  write_auth_header_file "$work_dir/admin.auth"

  build_guardiand_binary "$GUARDIAND_BINARY"
  ensure_ledger_user "$validator_name"
  start_auth_proxy "$validator_name"
  start_proxy "$CHECK_RATE_LIMIT_PER_MINUTE"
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
