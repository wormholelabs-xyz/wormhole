# Helpers that start and stop `guardiand canton-disclosure-service` (the core disclosure service) on LocalNet.
# disclosure_service_check.sh and gateway_t1.sh source this file after ntt_lib.sh. Source this file; do not run it.
# shellcheck shell=bash

readonly CORE_DISCLOSURE_GO_TOOLCHAIN="go1.26.10"
readonly CORE_DISCLOSURE_READER_LEDGER_USER="core-disclosure-reader"
readonly CORE_DISCLOSURE_LOCALNET_NETWORK="localnet"
readonly CORE_DISCLOSURE_SERVICE_READY_SECONDS=180
readonly CORE_DISCLOSURE_SERVICE_STOP_SECONDS=20
readonly CORE_DISCLOSURE_AUTH_PROXY_READY_SECONDS=30
# The digest-pinned LocalNet nginx image of images.lock.
NGINX_IMAGE="$(awk '$1 == "nginx/nginx-unprivileged" {print $1 ":" $2 "@" $3}' "$LOCALNET_SCRIPT_DIR/images.lock")"
readonly NGINX_IMAGE
[[ "$NGINX_IMAGE" =~ @sha256:[0-9a-f]{64}$ ]] || fail "no digest-pinned nginx image in images.lock"

# build_guardiand_binary <output-path>: guardiand of this checkout, from the Go module cache only.
build_guardiand_binary() {
  local output_path="$1"
  [[ -n "$output_path" ]] || fail "build_guardiand_binary: no output path"
  (cd "$REPO_ROOT/node" && GOTOOLCHAIN="$CORE_DISCLOSURE_GO_TOOLCHAIN" GOFLAGS=-mod=readonly GOPROXY=off \
    go build -o "$output_path" .)
  [[ -x "$output_path" ]] || fail "go build made no executable $output_path"
  echo "built $output_path at commit $(git -C "$REPO_ROOT" describe --always --dirty)"
}

# ensure_reader_ledger_user <validator>: CORE_DISCLOSURE_READER_LEDGER_USER exists there with exactly
# CanReadAs(guardianGovernance).
ensure_reader_ledger_user() {
  local validator_name="$1" http_status actual_rights expected_rights
  # shellcheck disable=SC2154 # gg_lib.sh sets gg_work_dir
  http_status="$(curl_bounded -sS -o "$gg_work_dir/reader-user.out" -w '%{http_code}' -X POST \
    "$(json_api_url "$validator_name")/v2/users" -H "@$ADMIN_AUTH_HEADER" -H 'Content-Type: application/json' \
    -d "$(jq -n --arg id "$CORE_DISCLOSURE_READER_LEDGER_USER" --arg gg "$GG_PARTY" '{
      user: {id: $id, primaryParty: "", isDeactivated: false, identityProviderId: ""},
      rights: [{kind: {CanReadAs: {value: {party: $gg}}}}]}')")"
  case "$http_status" in
    200 | 409) ;;
    *) fail "create user $CORE_DISCLOSURE_READER_LEDGER_USER on $validator_name: HTTP $http_status $(cat "$gg_work_dir/reader-user.out")" ;;
  esac
  expected_rights="$(jq -cn --arg gg "$GG_PARTY" '[{right: "CanReadAs", party: $gg}]')"
  actual_rights="$(curl_bounded -sSf "$(json_api_url "$validator_name")/v2/users/$CORE_DISCLOSURE_READER_LEDGER_USER/rights" -H "@$ADMIN_AUTH_HEADER" \
    | jq -c '[.rights[].kind | to_entries[0] | {right: .key, party: (.value.value.party // null)}] | sort_by(.right, .party)')"
  [[ "$actual_rights" == "$expected_rights" ]] \
    || fail "user $CORE_DISCLOSURE_READER_LEDGER_USER on $validator_name has rights $actual_rights, expected $expected_rights"
}

# participant_grpc_target_of <validator>: host:port of the Ledger API on the localnet network.
participant_grpc_target_of() {
  case "$1" in
    guardian4) echo "guardian4:$(grpc_ledger_api_port guardian4)" ;;
    *) echo "canton:$(grpc_ledger_api_port "$1")" ;;
  esac
}

container_exists() { docker container inspect "$1" > /dev/null 2>&1; }

# remove_container_if_present <container>
remove_container_if_present() {
  if container_exists "$1"; then
    docker rm -f "$1" > /dev/null
    echo "removed $1"
  fi
}

# start_auth_proxy_container <validator> <container> <host-port> <config-file>: nginx on the localnet network that
# forwards gRPC to the participant with the JWT of CORE_DISCLOSURE_READER_LEDGER_USER, published on 127.0.0.1.
# The configuration holds the LocalNet JWT of the `unsafe` development secret (token.sh).
start_auth_proxy_container() {
  local validator_name="$1" container_name="$2" proxy_port="$3" config_file="$4" reader_token waited_seconds
  [[ "$proxy_port" =~ ^[0-9]+$ ]] || fail "auth proxy port is not a number: '$proxy_port'"
  ! container_exists "$container_name" || fail "$container_name exists; remove it first"
  ensure_reader_ledger_user "$validator_name"
  reader_token="$("$LOCALNET_SCRIPT_DIR/token.sh" "$CORE_DISCLOSURE_READER_LEDGER_USER")"
  cat > "$config_file" <<EOF
server {
  listen $proxy_port;
  http2 on;
  client_body_timeout 3600s;
  location / {
    grpc_pass grpc://$(participant_grpc_target_of "$validator_name");
    grpc_set_header Authorization "Bearer $reader_token";
    grpc_connect_timeout 5s;
    grpc_read_timeout 3600s;
    grpc_send_timeout 3600s;
  }
}
EOF
  # Readable by the nginx container user 101.
  chmod 644 "$config_file"
  docker run -d --name "$container_name" --network "$CORE_DISCLOSURE_LOCALNET_NETWORK" \
    -p "$HOST_BIND_IP:$proxy_port:$proxy_port" -v "$config_file:/etc/nginx/conf.d/default.conf:ro" "$NGINX_IMAGE" > /dev/null
  for ((waited_seconds = 0; waited_seconds < CORE_DISCLOSURE_AUTH_PROXY_READY_SECONDS; waited_seconds++)); do
    if nc -z -w 2 127.0.0.1 "$proxy_port" 2> /dev/null; then
      echo "auth proxy $container_name: 127.0.0.1:$proxy_port -> $(participant_grpc_target_of "$validator_name") as $CORE_DISCLOSURE_READER_LEDGER_USER"
      return 0
    fi
    sleep 1
  done
  docker logs --tail 20 "$container_name" >&2 || true
  fail "auth proxy $container_name does not listen after ${CORE_DISCLOSURE_AUTH_PROXY_READY_SECONDS}s"
}

# core_disclosure_pid_is_service <pid> <binary>
core_disclosure_pid_is_service() {
  [[ "$(ps -p "$1" -o command= 2> /dev/null)" == "$2 canton-disclosure-service"* ]]
}

# start_core_disclosure_process <binary> <pid-file> <log-file> <auth-proxy-port> <listen-address> <status-address>
#   [extra service flags...]: starts the service as guardianGovernance and waits until /v1/healthz answers.
start_core_disclosure_process() {
  local binary_path="$1" pid_file="$2" log_file="$3" auth_proxy_port="$4" listen_address="$5" status_address="$6"
  local service_pid waited_seconds
  shift 6
  [[ -x "$binary_path" ]] || fail "$binary_path is not an executable"
  [[ "$listen_address" =~ ^127\.0\.0\.1:[0-9]+$ ]] || fail "core disclosure listen address is not 127.0.0.1:<port>: $listen_address"
  [[ "$status_address" =~ ^127\.0\.0\.1:[0-9]+$ ]] || fail "core disclosure status address is not 127.0.0.1:<port>: $status_address"
  nohup "$binary_path" canton-disclosure-service \
    --cantonRPC "127.0.0.1:$auth_proxy_port" \
    --cantonReadAsParty "$GG_PARTY" \
    --unsafePlaintext \
    --listenAddress "$listen_address" \
    --statusAddr "$status_address" \
    "$@" < /dev/null >> "$log_file" 2>&1 &
  service_pid=$!
  echo "$service_pid" > "$pid_file"
  for ((waited_seconds = 0; waited_seconds < CORE_DISCLOSURE_SERVICE_READY_SECONDS; waited_seconds++)); do
    if curl_bounded -sSf -o /dev/null "http://$listen_address/v1/healthz" 2> /dev/null; then
      echo "core disclosure service (pid $service_pid) on http://$listen_address"
      return 0
    fi
    core_disclosure_pid_is_service "$service_pid" "$binary_path" \
      || { tail -n 20 "$log_file" >&2; fail "core disclosure service pid $service_pid exited"; }
    sleep 1
  done
  fail "core disclosure service pid $service_pid has no /v1/healthz after ${CORE_DISCLOSURE_SERVICE_READY_SECONDS}s"
}

# stop_core_disclosure_process <binary> <pid-file>: SIGTERM, then SIGKILL after CORE_DISCLOSURE_SERVICE_STOP_SECONDS.
# Removes the pid file.
stop_core_disclosure_process() {
  local binary_path="$1" pid_file="$2" service_pid waited_seconds
  [[ -f "$pid_file" ]] || return 0
  service_pid="$(cat "$pid_file")"
  [[ "$service_pid" =~ ^[0-9]+$ ]] || fail "$pid_file does not hold a pid: '$service_pid'"
  if core_disclosure_pid_is_service "$service_pid" "$binary_path"; then
    kill -TERM "$service_pid"
    for ((waited_seconds = 0; waited_seconds < CORE_DISCLOSURE_SERVICE_STOP_SECONDS; waited_seconds++)); do
      core_disclosure_pid_is_service "$service_pid" "$binary_path" || break
      sleep 1
    done
    if core_disclosure_pid_is_service "$service_pid" "$binary_path"; then
      kill -KILL "$service_pid"
      echo "core disclosure service pid $service_pid did not stop on SIGTERM; sent SIGKILL" >&2
    fi
    echo "stopped core disclosure service pid $service_pid ($(basename "$pid_file" .pid))"
  fi
  rm -f "$pid_file"
}

# core_disclosure_readyz <service-url> [<curl option>...]: {httpStatus, status} of GET /v1/readyz.
core_disclosure_readyz() {
  local service_url="$1" response
  shift
  response="$(curl_bounded -sS -w '\n%{http_code}' "$@" "$service_url/v1/readyz")" \
    || { jq -cn '{httpStatus: 0, status: "unreachable"}'; return 0; }
  jq -cn --argjson httpStatus "$(tail -n 1 <<<"$response")" --arg body "$(sed '$d' <<<"$response")" \
    '{httpStatus: $httpStatus, status: ($body | fromjson? | .status // $body)}'
}

# check_core_disclosure_ready_at <service-url> [<curl option>...]: check_core_disclosure_readyz of GET /v1/readyz.
# Needs gateway_t1_offline_lib.sh.
check_core_disclosure_ready_at() {
  local service_url="$1" response
  shift
  response="$(curl_bounded -sS -w '\n%{http_code}' "$@" "$service_url/v1/readyz")" || return 1
  check_core_disclosure_readyz "$(tail -n 1 <<<"$response")" "$(sed '$d' <<<"$response")"
}
