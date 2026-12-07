#!/usr/bin/env bash
# shellcheck disable=SC2016 # bash -c bodies read their own positional arguments.
# Table-driven test of guardian_network_offline_lib.sh. Needs bash and jq.
# Usage: canton/localnet/test/guardian_network_offline_lib_test.sh
set -uo pipefail
LOCALNET_TEST_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly LOCALNET_TEST_DIR
readonly GUARDIAN_NETWORK_OFFLINE_LIB="$LOCALNET_TEST_DIR/../guardian_network_offline_lib.sh"
if [[ ! -f "$GUARDIAN_NETWORK_OFFLINE_LIB" ]]; then
  echo "FAIL: $GUARDIAN_NETWORK_OFFLINE_LIB does not exist" >&2
  exit 1
fi
# shellcheck source=SCRIPTDIR/../guardian_network_offline_lib.sh
source "$GUARDIAN_NETWORK_OFFLINE_LIB"

failure_count=0
work_dir="$(mktemp -d)"
trap 'rm -rf "$work_dir"' EXIT

# check_case <case-name> <expected-status> <expected-stdout or "-"> <stderr-fragment or "-"> <command...>
check_case() {
  local case_name="$1" expected_status="$2" expected_stdout="$3" stderr_fragment="$4" actual_status=0 actual_stdout
  shift 4
  actual_stdout="$("$@" 2> "$work_dir/stderr")" || actual_status=$?
  if [[ "$actual_status" != "$expected_status" ]]; then
    echo "FAIL: $case_name: status $actual_status, expected $expected_status ($(head -c 300 "$work_dir/stderr"))" >&2
    failure_count=$((failure_count + 1))
    return
  fi
  if [[ "$expected_stdout" != "-" && "$actual_stdout" != "$expected_stdout" ]]; then
    echo "FAIL: $case_name: output '$actual_stdout', expected '$expected_stdout'" >&2
    failure_count=$((failure_count + 1))
    return
  fi
  if [[ "$stderr_fragment" != "-" ]] && ! grep -qF -- "$stderr_fragment" "$work_dir/stderr"; then
    echo "FAIL: $case_name: stderr '$(head -c 300 "$work_dir/stderr")' lacks '$stderr_fragment'" >&2
    failure_count=$((failure_count + 1))
    return
  fi
  echo "ok: $case_name"
}

readonly GG="guardianGovernance::1220aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
readonly PACKAGE_ID="1c9e2ffa00000000000000000000000000000000000000000000000000000225"
readonly ETH_CONTRACT="0xCfEB869F69431e42cdB54A4F4f105C19C080A601"

# --- guardian_participant ---
check_case "guardian 0 reads sv" 0 "sv" - guardian_participant 0
check_case "guardian 1 reads app-provider" 0 "app-provider" - guardian_participant 1
check_case "guardian 2 reads app-user" 0 "app-user" - guardian_participant 2
check_case "guardian 3 has no participant" 1 "" "guardian index 3" guardian_participant 3
check_case "negative guardian index" 1 "" "guardian index -1" guardian_participant -1
check_case "non-numeric guardian index" 1 "" "guardian index x" guardian_participant x

# --- participant_ledger_api_port ---
check_case "sv ledger port" 0 "4901" - participant_ledger_api_port sv
check_case "app-provider ledger port" 0 "3901" - participant_ledger_api_port app-provider
check_case "app-user ledger port" 0 "2901" - participant_ledger_api_port app-user
check_case "unknown participant port" 1 "" "unknown participant guardian4" participant_ledger_api_port guardian4

# --- guardian_rest_host_port ---
check_case "guardian 0 REST host port" 0 "7071" - guardian_rest_host_port 0
check_case "guardian 2 REST host port" 0 "7073" - guardian_rest_host_port 2
check_case "guardian 3 REST host port" 1 "" "guardian index 3" guardian_rest_host_port 3

# --- envoy_auth_proxy_config ---
envoy_config="$(envoy_auth_proxy_config 5011 canton 4901 "header.claims.signature")"
check_case "envoy config listens on the given port" 0 "1" - \
  bash -c 'grep -c "port_value: 5011$" <<<"$1"' _ "$envoy_config"
check_case "envoy config has one upstream endpoint" 0 "1" - \
  bash -c 'grep -c "port_value: 4901$" <<<"$1"' _ "$envoy_config"
check_case "envoy config forwards to the canton host" 0 "1" - \
  bash -c 'grep -c "address: canton$" <<<"$1"' _ "$envoy_config"
check_case "envoy config adds the bearer header" 0 "1" - \
  bash -c 'grep -c "value: \"Bearer header.claims.signature\"$" <<<"$1"' _ "$envoy_config"
check_case "envoy config disables the stream timeouts" 0 "2" - \
  bash -c 'grep -c -E "^ *(stream_idle_timeout|timeout): 0s$" <<<"$1"' _ "$envoy_config"
check_case "envoy config upstream speaks HTTP/2" 0 "1" - \
  bash -c 'grep -c "http2_protocol_options: {}" <<<"$1"' _ "$envoy_config"
check_case "envoy rejects an empty token" 1 "" "token is empty" envoy_auth_proxy_config 5011 canton 4901 ""
check_case "envoy rejects a token with a quote" 1 "" "token has characters outside" \
  envoy_auth_proxy_config 5011 canton 4901 'a"b'
check_case "envoy rejects a non-numeric listen port" 1 "" "listen port" envoy_auth_proxy_config abc canton 4901 tok
check_case "envoy rejects listen port 0" 1 "" "listen port" envoy_auth_proxy_config 0 canton 4901 tok
check_case "envoy rejects listen port 65536" 1 "" "listen port" envoy_auth_proxy_config 65536 canton 4901 tok
check_case "envoy rejects a non-numeric upstream port" 1 "" "upstream port" envoy_auth_proxy_config 5011 canton x tok
check_case "envoy rejects an empty upstream host" 1 "" "upstream host" envoy_auth_proxy_config 5011 "" 4901 tok

# --- guardiand_arguments ---
arguments="$(guardiand_arguments 1 ws://host.docker.internal:8545 "$ETH_CONTRACT" guardian-1-auth:5011 "$GG" \
  "$PACKAGE_ID" 0.15.0)"
check_case "guardiand runs in unsafe dev mode" 0 "1" - bash -c 'grep -cx -- "--unsafeDevMode" <<<"$1"' _ "$arguments"
check_case "guardiand pins the core package id" 0 "1" - \
  bash -c 'grep -A1 -x -- "--cantonPackageID" <<<"$1" | grep -cx "$2"' _ "$arguments" "$PACKAGE_ID"
check_case "guardiand pins the core package version" 0 "1" - \
  bash -c 'grep -A1 -x -- "--cantonPackageVersion" <<<"$1" | grep -cx 0.15.0' _ "$arguments"
check_case "guardiand reads as guardianGovernance" 0 "1" - \
  bash -c 'grep -A1 -x -- "--cantonReadAsParty" <<<"$1" | grep -cxF "$2"' _ "$arguments" "$GG"
check_case "guardiand dials its own auth proxy" 0 "1" - \
  bash -c 'grep -A1 -x -- "--cantonRPC" <<<"$1" | grep -cx guardian-1-auth:5011' _ "$arguments"
check_case "guardiand watches the EVM core" 0 "1" - \
  bash -c 'grep -A1 -x -- "--ethContract" <<<"$1" | grep -cx "$2"' _ "$arguments" "$ETH_CONTRACT"
check_case "guardiand has one value per flag" 0 "0" - \
  bash -c 'sort <<<"$1" | grep -- "^--" | uniq -d | wc -l | tr -d " "' _ "$arguments"
check_case "guardiand rejects a short package id" 1 "" "package id" \
  guardiand_arguments 1 ws://h:8545 "$ETH_CONTRACT" p:5011 "$GG" 1c9e 0.15.0
check_case "guardiand rejects an uppercase package id" 1 "" "package id" \
  guardiand_arguments 1 ws://h:8545 "$ETH_CONTRACT" p:5011 "$GG" "${PACKAGE_ID^^}" 0.15.0
check_case "guardiand rejects a version that is not MAJOR.MINOR.PATCH" 1 "" "package version" \
  guardiand_arguments 1 ws://h:8545 "$ETH_CONTRACT" p:5011 "$GG" "$PACKAGE_ID" 0.15
check_case "guardiand rejects a party without a namespace" 1 "" "read-as party" \
  guardiand_arguments 1 ws://h:8545 "$ETH_CONTRACT" p:5011 guardianGovernance "$PACKAGE_ID" 0.15.0
check_case "guardiand rejects an http EVM RPC" 1 "" "EVM RPC" \
  guardiand_arguments 1 http://h:8545 "$ETH_CONTRACT" p:5011 "$GG" "$PACKAGE_ID" 0.15.0
check_case "guardiand rejects a short EVM contract" 1 "" "EVM core contract" \
  guardiand_arguments 1 ws://h:8545 0xCfEB p:5011 "$GG" "$PACKAGE_ID" 0.15.0
check_case "guardiand rejects guardian index 3" 1 "" "guardian index 3" \
  guardiand_arguments 3 ws://h:8545 "$ETH_CONTRACT" p:5011 "$GG" "$PACKAGE_ID" 0.15.0

# --- vaa_signer_indices ---
# signed_vaa_hex <guardian-set-index> <signer-index...>: a VAA header with zeroed signatures and a 2-byte body.
signed_vaa_hex() {
  local guardian_set_index="$1" signer_index
  shift
  printf '01%08x%02x' "$guardian_set_index" "$#"
  for signer_index in "$@"; do
    printf '%02x%0130d' "$signer_index" 0
  done
  printf 'beef'
}
check_case "three signers of set 1" 0 "0,1,2" - vaa_signer_indices "$(signed_vaa_hex 1 0 1 2)" 1
check_case "one signer of set 0" 0 "0" - vaa_signer_indices "$(signed_vaa_hex 0 0)" 0
check_case "wrong guardian set index" 1 "" "guardian set index 0, expected 1" \
  vaa_signer_indices "$(signed_vaa_hex 0 0 1 2)" 1
check_case "signer indices not ascending" 1 "" "not strictly ascending" vaa_signer_indices "$(signed_vaa_hex 1 1 0 2)" 1
check_case "duplicate signer index" 1 "" "not strictly ascending" vaa_signer_indices "$(signed_vaa_hex 1 0 0 2)" 1
check_case "version 2 rejected" 1 "" "version 02" vaa_signer_indices "02${PACKAGE_ID:0:10}" 1
check_case "truncated signature block" 1 "" "shorter than its signatures" \
  vaa_signer_indices "$(signed_vaa_hex 1 0 1 2 | cut -c1-300)" 1
check_case "uppercase hex rejected" 1 "" "lowercase hex" vaa_signer_indices "$(signed_vaa_hex 1 0 | tr a-f A-F)" 1
check_case "no body rejected" 1 "" "has no body" vaa_signer_indices "$(signed_vaa_hex 1 0 | sed 's/beef$//')" 1

# --- check_vaa_has_quorum_of_set ---
check_case "3 of 3 is quorum" 0 - - check_vaa_has_quorum_of_set "$(signed_vaa_hex 1 0 1 2)" 1 3
check_case "2 of 3 is not quorum" 1 "" "2 signatures, quorum of 3 guardians is 3" \
  check_vaa_has_quorum_of_set "$(signed_vaa_hex 1 0 1)" 1 3
check_case "1 of 1 is quorum" 0 - - check_vaa_has_quorum_of_set "$(signed_vaa_hex 0 0)" 0 1
check_case "signer outside the set" 1 "" "signer index 3 is outside a set of 3" \
  check_vaa_has_quorum_of_set "$(signed_vaa_hex 1 0 1 3)" 1 3
check_case "set size 0 rejected" 1 "" "guardian set size" check_vaa_has_quorum_of_set "$(signed_vaa_hex 1 0)" 1 0

# --- vaa_body_hex ---
check_case "body after three signatures" 0 "beef" - vaa_body_hex "$(signed_vaa_hex 1 0 1 2)"
check_case "body after one signature" 0 "beef" - vaa_body_hex "$(signed_vaa_hex 0 0)"

# --- vaa_hex_from_signed_vaa_response ---
response="$(jq -n --arg bytes "$(printf '\x01\x02\xff' | base64)" '{vaaBytes: $bytes}')"
check_case "REST response to hex" 0 "0102ff" - vaa_hex_from_signed_vaa_response "$response"
check_case "REST response without vaaBytes" 1 "" "no vaaBytes" vaa_hex_from_signed_vaa_response '{"code":5}'

# --- ntt_recipient_address_for_party (vectors from nttRecipientAddressForPartyText in node/hack/canton_localnet_vaa) ---
check_case "recipient address golden vector" 0 "4c3feac3d35c3b4bcd02a9b3faa309c8ed0b33163e2161908f691980319f7947" - \
  ntt_recipient_address_for_party "vector-recipient::1220deadbeef"
check_case "recipient address short party" 0 "17055b95863955d2daec6bcb0c75c12be4c9d8c3f9482b166c9bce2eb0c1a019" - \
  ntt_recipient_address_for_party "recipient::1220deadbeef"
check_case "recipient address full party" 0 "8c4791049a41f45df662e8cd5d125b67c548c55ac056a964bff967661339069a" - \
  ntt_recipient_address_for_party "NttUser-1::1220698dc9b462ca873beed750dc58e273ffb41eecdc57581f36ab4c8b07d17f059b"
check_case "recipient address rejects a party without a namespace" 1 "" "party id" \
  ntt_recipient_address_for_party "recipient"

# --- guardian_quorum_size ---
check_case "quorum of 1" 0 "1" - guardian_quorum_size 1
check_case "quorum of 3" 0 "3" - guardian_quorum_size 3
check_case "quorum of 4" 0 "3" - guardian_quorum_size 4
check_case "quorum of 19" 0 "13" - guardian_quorum_size 19
check_case "quorum of 0" 1 "" "guardian set size" guardian_quorum_size 0

if ((failure_count > 0)); then
  echo "$failure_count case(s) failed" >&2
  exit 1
fi
echo "guardian_network_offline_lib_test: all cases passed"
