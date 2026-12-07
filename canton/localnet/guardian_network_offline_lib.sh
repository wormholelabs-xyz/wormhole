#!/usr/bin/env bash
# Functions of guardian_network.sh and guardian_network_e2e.sh that test/guardian_network_offline_lib_test.sh tests
# without LocalNet. Each function fails with a message on stderr.

readonly GUARDIAN_NETWORK_SIZE=3
readonly GUARDIAN_REST_FIRST_HOST_PORT=7071
readonly VAA_VERSION_HEX="01"
# One signature: 1-byte guardian index plus a 65-byte secp256k1 signature, in hex characters.
readonly VAA_SIGNATURE_HEX_LENGTH=132
# Version (1 byte), guardian set index (4 bytes), signature count (1 byte), in hex characters.
readonly VAA_HEADER_HEX_LENGTH=12

# check_guardian_index <guardian-index>
check_guardian_index() {
  if [[ ! "$1" =~ ^[0-9]+$ ]] || (($1 >= GUARDIAN_NETWORK_SIZE)); then
    echo "guardian index $1 is not in 0..$((GUARDIAN_NETWORK_SIZE - 1))" >&2
    return 1
  fi
}

# check_tcp_port <description> <port>
check_tcp_port() {
  if [[ ! "$2" =~ ^[0-9]+$ ]] || (($2 < 1 || $2 > 65535)); then
    echo "$1 $2 is not in 1..65535" >&2
    return 1
  fi
}

# guardian_participant <guardian-index>: the participant whose Ledger API the guardian reads.
guardian_participant() {
  check_guardian_index "$1" || return 1
  case "$1" in
    0) echo sv ;;
    1) echo app-provider ;;
    2) echo app-user ;;
  esac
}

# participant_ledger_api_port <participant>: the gRPC Ledger API port in the canton container.
participant_ledger_api_port() {
  case "$1" in
    sv) echo 4901 ;;
    app-provider) echo 3901 ;;
    app-user) echo 2901 ;;
    *)
      echo "unknown participant $1" >&2
      return 1
      ;;
  esac
}

# guardian_rest_host_port <guardian-index>: the host port of the guardian's public REST API.
guardian_rest_host_port() {
  check_guardian_index "$1" || return 1
  echo $((GUARDIAN_REST_FIRST_HOST_PORT + $1))
}

# guardian_quorum_size <guardian-set-size>: floor(2n/3) + 1, as in node/pkg/common/guardianset.go.
guardian_quorum_size() {
  if [[ ! "$1" =~ ^[0-9]+$ ]] || (($1 < 1)); then
    echo "guardian set size $1 is not a positive integer" >&2
    return 1
  fi
  echo $(((2 * $1) / 3 + 1))
}

# envoy_auth_proxy_config <listen-port> <upstream-host> <upstream-port> <bearer-token>: an Envoy config that accepts
# plaintext gRPC (h2c), adds the bearer token and forwards to one Ledger API. LocalNet only: the token is in the file.
envoy_auth_proxy_config() {
  local listen_port="$1" upstream_host="$2" upstream_port="$3" bearer_token="$4"
  check_tcp_port "listen port" "$listen_port" || return 1
  check_tcp_port "upstream port" "$upstream_port" || return 1
  if [[ ! "$upstream_host" =~ ^[A-Za-z0-9.-]+$ ]]; then
    echo "upstream host '$upstream_host' is not a host name" >&2
    return 1
  fi
  if [[ -z "$bearer_token" ]]; then
    echo "bearer token is empty" >&2
    return 1
  fi
  if [[ ! "$bearer_token" =~ ^[A-Za-z0-9._-]+$ ]]; then
    echo "bearer token has characters outside [A-Za-z0-9._-]" >&2
    return 1
  fi
  cat <<EOF
static_resources:
  listeners:
    - name: ledger_api
      address:
        socket_address:
          address: 0.0.0.0
          port_value: $listen_port
      filter_chains:
        - filters:
            - name: envoy.filters.network.http_connection_manager
              typed_config:
                "@type": type.googleapis.com/envoy.extensions.filters.network.http_connection_manager.v3.HttpConnectionManager
                stat_prefix: ledger_api
                codec_type: HTTP2
                stream_idle_timeout: 0s
                route_config:
                  virtual_hosts:
                    - name: ledger_api
                      domains: ["*"]
                      routes:
                        - match: {prefix: "/"}
                          route:
                            cluster: participant
                            timeout: 0s
                      request_headers_to_add:
                        - header:
                            key: authorization
                            value: "Bearer $bearer_token"
                          append_action: OVERWRITE_IF_EXISTS_OR_ADD
                http_filters:
                  - name: envoy.filters.http.router
                    typed_config:
                      "@type": type.googleapis.com/envoy.extensions.filters.http.router.v3.Router
  clusters:
    - name: participant
      type: STRICT_DNS
      connect_timeout: 5s
      typed_extension_protocol_options:
        envoy.extensions.upstreams.http.v3.HttpProtocolOptions:
          "@type": type.googleapis.com/envoy.extensions.upstreams.http.v3.HttpProtocolOptions
          explicit_http_config:
            http2_protocol_options: {}
      load_assignment:
        cluster_name: participant
        endpoints:
          - lb_endpoints:
              - endpoint:
                  address:
                    socket_address:
                      address: $upstream_host
                      port_value: $upstream_port
EOF
}

# guardiand_arguments <guardian-index> <eth-ws-rpc> <eth-core-contract> <canton-rpc> <read-as-party> <core-package-id>
# <core-package-version>: the guardiand node arguments, one per line.
guardiand_arguments() {
  local guardian_index="$1" eth_rpc="$2" eth_contract="$3" canton_rpc="$4" read_as_party="$5" package_id="$6"
  local package_version="$7"
  check_guardian_index "$guardian_index" || return 1
  if [[ ! "$eth_rpc" =~ ^wss?:// ]]; then
    echo "EVM RPC $eth_rpc is not a ws:// or wss:// URL" >&2
    return 1
  fi
  if [[ ! "$eth_contract" =~ ^0x[0-9A-Fa-f]{40}$ ]]; then
    echo "EVM core contract $eth_contract is not a 20-byte hex address" >&2
    return 1
  fi
  if [[ ! "$canton_rpc" =~ ^[A-Za-z0-9.-]+:[0-9]+$ ]]; then
    echo "Canton RPC $canton_rpc is not host:port" >&2
    return 1
  fi
  if [[ ! "$read_as_party" =~ ^[A-Za-z0-9_-]+::1220[0-9a-f]{64}$ ]]; then
    echo "read-as party $read_as_party is not <hint>::1220<64 hex>" >&2
    return 1
  fi
  if [[ ! "$package_id" =~ ^[0-9a-f]{64}$ ]]; then
    echo "core package id $package_id is not 64 lowercase hex characters" >&2
    return 1
  fi
  if [[ ! "$package_version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo "core package version $package_version is not MAJOR.MINOR.PATCH" >&2
    return 1
  fi
  printf '%s\n' \
    node \
    --unsafeDevMode \
    --guardianKey /tmp/bridge.key \
    --dataDir /tmp/data \
    --adminSocket /tmp/admin.sock \
    --publicRPC '[::]:7070' \
    --publicWeb '[::]:7071' \
    --publicGRPCSocket /tmp/publicrpc.sock \
    --publicRpcLogDetail full \
    --ethRPC "$eth_rpc" \
    --ethContract "$eth_contract" \
    --cantonRPC "$canton_rpc" \
    --cantonReadAsParty "$read_as_party" \
    --cantonPackageID "$package_id" \
    --cantonPackageVersion "$package_version"
}

# check_vaa_hex <vaa-hex>
check_vaa_hex() {
  if [[ ! "$1" =~ ^[0-9a-f]*$ ]] || ((${#1} % 2 != 0)); then
    echo "VAA is not an even-length lowercase hex string" >&2
    return 1
  fi
  if [[ "${1:0:2}" != "$VAA_VERSION_HEX" ]]; then
    echo "VAA version ${1:0:2} is not $VAA_VERSION_HEX" >&2
    return 1
  fi
  if ((${#1} < VAA_HEADER_HEX_LENGTH)); then
    echo "VAA is shorter than its header" >&2
    return 1
  fi
  local signature_count=$((16#${1:10:2}))
  local body_offset=$((VAA_HEADER_HEX_LENGTH + signature_count * VAA_SIGNATURE_HEX_LENGTH))
  if ((${#1} < body_offset)); then
    echo "VAA is shorter than its signatures" >&2
    return 1
  fi
  if ((${#1} == body_offset)); then
    echo "VAA has no body" >&2
    return 1
  fi
}

# vaa_signer_indices <vaa-hex> <expected-guardian-set-index>: the guardian indices of the signatures, comma-separated.
vaa_signer_indices() {
  local vaa_hex="$1" expected_set_index="$2"
  check_vaa_hex "$vaa_hex" || return 1
  local guardian_set_index=$((16#${vaa_hex:2:8}))
  if ((guardian_set_index != expected_set_index)); then
    echo "VAA has guardian set index $guardian_set_index, expected $expected_set_index" >&2
    return 1
  fi
  local signature_count=$((16#${vaa_hex:10:2})) position signer_index previous_index=-1 indices=()
  for ((position = 0; position < signature_count; position++)); do
    signer_index=$((16#${vaa_hex:VAA_HEADER_HEX_LENGTH + position * VAA_SIGNATURE_HEX_LENGTH:2}))
    if ((signer_index <= previous_index)); then
      echo "VAA signer indices are not strictly ascending at position $position" >&2
      return 1
    fi
    indices+=("$signer_index")
    previous_index="$signer_index"
  done
  (IFS=,; echo "${indices[*]}")
}

# check_vaa_has_quorum_of_set <vaa-hex> <guardian-set-index> <guardian-set-size>: each signer is in the set and the
# signature count reaches the quorum.
check_vaa_has_quorum_of_set() {
  local vaa_hex="$1" guardian_set_index="$2" guardian_set_size="$3" signer_indices quorum signer_index
  quorum="$(guardian_quorum_size "$guardian_set_size")" || return 1
  signer_indices="$(vaa_signer_indices "$vaa_hex" "$guardian_set_index")" || return 1
  local signers=()
  IFS=, read -r -a signers <<<"$signer_indices"
  for signer_index in "${signers[@]}"; do
    if ((signer_index >= guardian_set_size)); then
      echo "VAA signer index $signer_index is outside a set of $guardian_set_size" >&2
      return 1
    fi
  done
  if ((${#signers[@]} < quorum)); then
    echo "VAA has ${#signers[@]} signatures, quorum of $guardian_set_size guardians is $quorum" >&2
    return 1
  fi
}

# vaa_body_hex <vaa-hex>: the signed body. Equal bodies from two guardians mean the same message digest.
vaa_body_hex() {
  check_vaa_hex "$1" || return 1
  local signature_count=$((16#${1:10:2}))
  echo "${1:VAA_HEADER_HEX_LENGTH + signature_count * VAA_SIGNATURE_HEX_LENGTH}"
}

# vaa_hex_from_signed_vaa_response <json>: the vaaBytes of a guardian /v1/signed_vaa response, as lowercase hex.
vaa_hex_from_signed_vaa_response() {
  local vaa_base64
  if ! vaa_base64="$(jq -er '.vaaBytes // empty' <<<"$1")"; then
    echo "signed VAA response has no vaaBytes" >&2
    return 1
  fi
  base64 -d <<<"$vaa_base64" | od -An -v -tx1 | tr -d ' \n'
}

# ntt_recipient_address_for_party <party-id>: keccak256("wormhole:v1" || uint32be(length) || party), the 32-byte NTT
# recipient address of a Canton party (nttRecipientAddressForPartyText). Needs cast.
ntt_recipient_address_for_party() {
  if [[ ! "$1" =~ ^[^:]+::[0-9a-f]+$ ]]; then
    echo "party id $1 is not <hint>::<namespace>" >&2
    return 1
  fi
  local tag_hex party_hex address
  tag_hex="$(printf '%s' "wormhole:v1" | od -An -v -tx1 | tr -d ' \n')"
  party_hex="$(printf '%s' "$1" | od -An -v -tx1 | tr -d ' \n')"
  address="$(cast keccak "0x${tag_hex}$(printf '%08x' $((${#party_hex} / 2)))${party_hex}")"
  echo "${address#0x}"
}
