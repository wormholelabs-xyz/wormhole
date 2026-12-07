#!/usr/bin/env bash
# Start, stop or show three guardiand nodes on LocalNet. Guardian N reads guardianGovernance on its own participant
# (guardian_participant) through an Envoy proxy that adds the token of wormhole-watcher. LocalNet only.
# Usage: guardian_network.sh start <eth-core-contract> | stop [<guardian-index>] | start-one <guardian-index> | status
# Environment: GUARDIAND_IMAGE (required for start), GUARDIAN_ETH_RPC (default ws://host.docker.internal:8545).
set -euo pipefail
# shellcheck source=gg_lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/gg_lib.sh"
# shellcheck source=watcher_harness_lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/watcher_harness_lib.sh"
# shellcheck source=guardian_network_offline_lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/guardian_network_offline_lib.sh"
# shellcheck source=ntt_offline_lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/ntt_offline_lib.sh"

readonly ENVOY_IMAGE="envoyproxy/envoy:distroless-v1.33.0@sha256:69c16906fa649d83df125050b33109a6699c085be032fcd30f5f68b98cbe7670"
readonly LOCALNET_DOCKER_NETWORK="localnet"
readonly ENVOY_LISTEN_PORT=5011
readonly CORE_PACKAGE_ID="1c9e2ffadec1637c8f908688643948a71527a58c00a41964fb0ca650acfb0225"
readonly CORE_PACKAGE_VERSION="0.15.0"
readonly GUARDIAN_NETWORK_DIR="$LOCALNET_STATE_DIR/guardian-network"
readonly GUARDIAN_ETH_RPC="${GUARDIAN_ETH_RPC:-ws://host.docker.internal:8545}"
readonly GUARDIAN_REST_READY_SECONDS=180
readonly GUARDIAN_STOP_SECONDS=30

guardian_container() { echo "guardian-$1"; }
auth_proxy_container() { echo "guardian-$1-auth"; }
guardian_data_volume() { echo "guardian-$1-data"; }

start_auth_proxy() {
  local guardian_index="$1" participant upstream_port config_file
  participant="$(guardian_participant "$guardian_index")"
  upstream_port="$(participant_ledger_api_port "$participant")"
  ensure_watcher_user "$participant"
  config_file="$GUARDIAN_NETWORK_DIR/envoy-$guardian_index.yaml"
  envoy_auth_proxy_config "$ENVOY_LISTEN_PORT" canton "$upstream_port" "$("$LOCALNET_SCRIPT_DIR/token.sh" "$WATCHER_USER_ID")" \
    > "$config_file"
  docker rm -f "$(auth_proxy_container "$guardian_index")" >/dev/null 2>&1 || true
  docker run -d --name "$(auth_proxy_container "$guardian_index")" --network "$LOCALNET_DOCKER_NETWORK" \
    -v "$config_file:/etc/envoy/envoy.yaml:ro" "$ENVOY_IMAGE" -c /etc/envoy/envoy.yaml --log-level warn >/dev/null
  echo "auth proxy $(auth_proxy_container "$guardian_index") -> $participant canton:$upstream_port as $WATCHER_USER_ID"
}

start_guardian() {
  local guardian_index="$1" eth_contract="$2" arguments=()
  : "${GUARDIAND_IMAGE:?set GUARDIAND_IMAGE to the guardiand image}"
  mapfile -t arguments < <(guardiand_arguments "$guardian_index" "$GUARDIAN_ETH_RPC" "$eth_contract" \
    "$(auth_proxy_container "$guardian_index"):$ENVOY_LISTEN_PORT" "$GG_PARTY" "$CORE_PACKAGE_ID" "$CORE_PACKAGE_VERSION")
  ((${#arguments[@]} > 0)) || fail "no guardiand arguments for guardian $guardian_index"
  docker rm -f "$(guardian_container "$guardian_index")" >/dev/null 2>&1 || true
  docker run -d --name "$(guardian_container "$guardian_index")" --hostname "$(guardian_container "$guardian_index")" \
    --network "$LOCALNET_DOCKER_NETWORK" --network-alias "$(guardian_container "$guardian_index").guardian" \
    -p "127.0.0.1:$(guardian_rest_host_port "$guardian_index"):7071" \
    -v "$(guardian_data_volume "$guardian_index"):/tmp/data" \
    --entrypoint /guardiand "$GUARDIAND_IMAGE" "${arguments[@]}" >/dev/null
  echo "guardian $(guardian_container "$guardian_index") reads $(guardian_participant "$guardian_index"), REST 127.0.0.1:$(guardian_rest_host_port "$guardian_index")"
}

wait_for_guardian_rest() {
  local guardian_index="$1" deadline=$((SECONDS + GUARDIAN_REST_READY_SECONDS))
  until curl -sf -m 5 "http://127.0.0.1:$(guardian_rest_host_port "$guardian_index")/v1/heartbeats" >/dev/null; do
    if ((SECONDS >= deadline)); then
      docker logs --tail 40 "$(guardian_container "$guardian_index")" >&2 || true
      fail "guardian $guardian_index REST not ready after ${GUARDIAN_REST_READY_SECONDS}s"
    fi
    sleep 2
  done
  echo "guardian $guardian_index REST ready"
}

# Gossip sent before the mesh forms is lost until the 5-minute processor resubmission.
wait_for_guardian_mesh() {
  local guardian_index="$1" deadline=$((SECONDS + GUARDIAN_REST_READY_SECONDS)) heard_count=0
  while ((heard_count != GUARDIAN_NETWORK_SIZE)); do
    if ((SECONDS >= deadline)); then
      fail "guardian $guardian_index hears $heard_count of $GUARDIAN_NETWORK_SIZE guardians after ${GUARDIAN_REST_READY_SECONDS}s"
    fi
    sleep 2
    heard_count="$(curl -sf -m 5 "http://127.0.0.1:$(guardian_rest_host_port "$guardian_index")/v1/heartbeats" \
      | jq '[.entries[].rawHeartbeat.nodeName] | unique | length' 2>/dev/null || echo 0)"
  done
  echo "guardian $guardian_index hears all $GUARDIAN_NETWORK_SIZE guardians"
}

# A killed guardiand leaves a BadgerDB that fails to open ("mremap size mismatch"), so stop it with SIGTERM first.
stop_guardian() {
  docker stop -t "$GUARDIAN_STOP_SECONDS" "$(guardian_container "$1")" >/dev/null 2>&1 || true
  docker rm -f "$(guardian_container "$1")" "$(auth_proxy_container "$1")" >/dev/null 2>&1 || true
  echo "guardian $1 stopped (data volume $(guardian_data_volume "$1") kept)"
}

show_status() {
  local guardian_index
  for ((guardian_index = 0; guardian_index < GUARDIAN_NETWORK_SIZE; guardian_index++)); do
    echo "guardian $guardian_index: $(docker inspect -f '{{.State.Status}}' "$(guardian_container "$guardian_index")" 2>/dev/null || echo absent)," \
      "proxy $(docker inspect -f '{{.State.Status}}' "$(auth_proxy_container "$guardian_index")" 2>/dev/null || echo absent)"
    curl -sf -m 5 "http://127.0.0.1:$(guardian_rest_host_port "$guardian_index")/v1/heartbeats" \
      | jq -c '[.entries[] | {name: .rawHeartbeat.nodeName, guardian: .rawHeartbeat.guardianAddr, counter: .rawHeartbeat.counter}]' \
      2>/dev/null || true
  done
}

mkdir -p "$GUARDIAN_NETWORK_DIR"
case "${1:-}" in
  start)
    eth_contract="${2:?usage: guardian_network.sh start <eth-core-contract>}"
    for ((guardian_index = 0; guardian_index < GUARDIAN_NETWORK_SIZE; guardian_index++)); do
      start_auth_proxy "$guardian_index"
      start_guardian "$guardian_index" "$eth_contract"
    done
    for ((guardian_index = 0; guardian_index < GUARDIAN_NETWORK_SIZE; guardian_index++)); do
      wait_for_guardian_rest "$guardian_index"
    done
    echo "$eth_contract" > "$GUARDIAN_NETWORK_DIR/eth-core-contract"
    ;;
  start-one)
    guardian_index="${2:?usage: guardian_network.sh start-one <guardian-index>}"
    start_auth_proxy "$guardian_index"
    start_guardian "$guardian_index" "$(cat "$GUARDIAN_NETWORK_DIR/eth-core-contract")"
    wait_for_guardian_rest "$guardian_index"
    wait_for_guardian_mesh "$guardian_index"
    ;;
  stop)
    if [[ -n "${2:-}" ]]; then
      check_guardian_index "$2"
      stop_guardian "$2"
    else
      for ((guardian_index = 0; guardian_index < GUARDIAN_NETWORK_SIZE; guardian_index++)); do
        stop_guardian "$guardian_index"
      done
    fi
    ;;
  status) show_status ;;
  *)
    echo "usage: guardian_network.sh start <eth-core-contract> | start-one <guardian-index> | stop [<guardian-index>] | status" >&2
    exit 2
    ;;
esac
