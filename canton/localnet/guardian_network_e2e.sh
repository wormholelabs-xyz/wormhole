#!/usr/bin/env bash
# Flows of the LocalNet run with three guardians. README.md "LocalNet run with three guardians" describes them.
# Usage: guardian_network_e2e.sh f0 | f1 | ntt | f4 | f5
# ntt needs NTT_EVM_DIR: the evm directory of an NTT checkout with its submodules.
# Precondition: guardian_network.sh start ran. f0 needs guardian set 0 (key 0) on both chains; the other flows need set 1.
set -euo pipefail
# shellcheck source=ntt_lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/ntt_lib.sh"
# shellcheck source=guardian_network_offline_lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/guardian_network_offline_lib.sh"

readonly GUARDIAN_NETWORK_DIR="$LOCALNET_STATE_DIR/guardian-network"
readonly EVM_RPC="${EVM_RPC:-http://127.0.0.1:8545}"
EVM_CORE_CONTRACT="$(cat "$GUARDIAN_NETWORK_DIR/eth-core-contract")"
readonly EVM_CORE_CONTRACT
readonly CANTON_CHAIN_ID=75
readonly NETWORK_GUARDIAN_SET_INDEX=1
readonly VAA_TIMEOUT_SECONDS="${VAA_TIMEOUT_SECONDS:-120}"
# F4: how long a VAA must stay absent while one guardian is down.
readonly NO_QUORUM_WAIT_SECONDS=45
readonly F1_PAYLOAD_HEX="746872656520677561726469616e73"
readonly EVM_CHAIN_ID=2
# Anvil account 15 of the devnet mnemonic: NTT deployer, owner and sender.
readonly EVM_PRIVATE_KEY="0x47b65307d0d654fd4f786b908c04af8fface7710fc998b37d219de19c39ee58c"
readonly EVM_TOKEN_DECIMALS=18
readonly CANTON_TOKEN_DECIMALS=8
# 200: the EVM watcher treats the message as final at once.
readonly EVM_CONSISTENCY_LEVEL=200
readonly EVM_INBOUND_LIMIT=1000000000000000000000000
# EVM to Canton: 2.5 tokens. Canton to EVM: 1.0 token.
readonly TO_CANTON_AMOUNT_WEI=2500000000000000000
readonly TO_CANTON_AMOUNT="2.5"
readonly TO_EVM_RAW_AMOUNT=100000000
readonly TO_EVM_AMOUNT_WEI=1000000000000000000
readonly CANTON_CHANGE_AMOUNT="1.5"
readonly DAML_DECIMAL_FRACTION_DIGITS=10
readonly OUTBOUND_NONCE=7

# signed_vaa_url <guardian-index> <chain> <emitter-hex-32> <sequence>
signed_vaa_url() {
  echo "http://127.0.0.1:$(guardian_rest_host_port "$1")/v1/signed_vaa/$2/$3/$4"
}

# fetch_vaa_from_guardian <guardian-index> <chain> <emitter-hex-32> <sequence> <timeout-seconds>: the VAA hex, or
# status 1 after the timeout.
fetch_vaa_from_guardian() {
  local deadline=$((SECONDS + $5)) response
  until response="$(curl -sf -m 5 "$(signed_vaa_url "$1" "$2" "$3" "$4")")"; do
    ((SECONDS < deadline)) || return 1
    sleep 2
  done
  vaa_hex_from_signed_vaa_response "$response"
}

# fetch_quorum_vaa <chain> <emitter-hex-32> <sequence>: wait for the VAA on each guardian, check that each copy has
# the quorum of set 1 and the same body. Prints the VAA of guardian 0.
fetch_quorum_vaa() {
  local guardian_index vaa_hex first_body="" first_vaa=""
  for ((guardian_index = 0; guardian_index < GUARDIAN_NETWORK_SIZE; guardian_index++)); do
    vaa_hex="$(fetch_vaa_from_guardian "$guardian_index" "$1" "$2" "$3" "$VAA_TIMEOUT_SECONDS")" \
      || fail "guardian $guardian_index has no VAA $1/$2/$3 after ${VAA_TIMEOUT_SECONDS}s"
    check_vaa_has_quorum_of_set "$vaa_hex" "$NETWORK_GUARDIAN_SET_INDEX" "$GUARDIAN_NETWORK_SIZE" \
      || fail "guardian $guardian_index VAA $1/$2/$3 has no quorum"
    echo "guardian $guardian_index VAA $1/${2:0:12}../$3 signers $(vaa_signer_indices "$vaa_hex" "$NETWORK_GUARDIAN_SET_INDEX")" >&2
    if [[ -z "$first_body" ]]; then
      first_body="$(vaa_body_hex "$vaa_hex")"
      first_vaa="$vaa_hex"
    elif [[ "$(vaa_body_hex "$vaa_hex")" != "$first_body" ]]; then
      fail "guardian $guardian_index VAA body differs from guardian 0"
    fi
  done
  echo "$first_vaa"
}

# vaa_digest_hex <vaa-hex>: keccak256(keccak256(body)), lowercase hex without 0x.
vaa_digest_hex() {
  local digest
  digest="$(cast keccak "$(cast keccak "0x$(vaa_body_hex "$1")")")"
  echo "${digest#0x}"
}

# check_evm_core_verifies <vaa-hex>: parseAndVerifyVM on the EVM core returns valid.
check_evm_core_verifies() {
  local verification
  verification="$(cast call --rpc-url "$EVM_RPC" "$EVM_CORE_CONTRACT" \
    'parseAndVerifyVM(bytes)((uint8,uint32,uint32,uint16,bytes32,uint64,uint8,bytes,uint32,(bytes32,bytes32,uint8,uint8)[],bytes32),bool,string)' \
    "0x$1")"
  [[ "$(sed -n 2p <<<"$verification")" == "true" ]] || fail "EVM core rejects the VAA: $(sed -n 3p <<<"$verification")"
  echo "EVM core parseAndVerifyVM: valid"
}

# check_each_guardian_observed <update-id>: each guardian logged the observation of that update from its own
# participant. The update id is the same on each participant.
check_each_guardian_observed() {
  local guardian_index observation_count
  for ((guardian_index = 0; guardian_index < GUARDIAN_NETWORK_SIZE; guardian_index++)); do
    observation_count="$(docker logs "guardian-$guardian_index" 2>&1 \
      | grep 'canton_watch' | grep '"message observed"\|message observed' | grep -c "$1" || true)"
    ((observation_count >= 1)) || fail "guardian $guardian_index did not log the observation of update $1"
    echo "guardian $guardian_index observed update ${1:0:20}.. on $(guardian_participant "$guardian_index")"
  done
}

# register_core_publisher_emitter: RegisterEmitter for CorePublisher, unless it has one. Prints the Emitter argument.
register_core_publisher_emitter() {
  local emitters register_label registration_fee publisher_only
  emitters="$(active_contracts "$CORE_ROLE_VALIDATOR" "$GG_PARTY" :Wormhole.Core.State:Emitter \
    | jq -c --arg owner "$CORE_PUBLISHER_PARTY" '[.[] | select(.createArgument.owner == $owner)]')"
  if [[ "$(jq length <<<"$emitters")" == 1 ]]; then
    jq -c '.[0].createArgument' <<<"$emitters"
    return
  fi
  publisher_only="$(jq -cn --arg party "$CORE_PUBLISHER_PARTY" '[$party]')"
  register_label="f1-register-emitter-$(date +%s)"
  registration_fee="$(amulet_fee_allocation "$CORE_ROLE_VALIDATOR" "$CORE_PUBLISHER_PARTY" "" "$(registration_fee_units)" \
    "$register_label")"
  local emitter_registry_cid core_state_cid register_transaction
  emitter_registry_cid="$(core_contract_id emitterRegistry "$CORE_ROLE_VALIDATOR")"
  core_state_cid="$(core_contract_id coreState "$CORE_ROLE_VALIDATOR")"
  register_transaction="$(submit_local "$CORE_ROLE_VALIDATOR" "$register_label" "$publisher_only" \
    "$(exercise_command "$EMITTER_REGISTRY_TEMPLATE" "$emitter_registry_cid" RegisterEmitter \
      "$(jq -n --arg party "$CORE_PUBLISHER_PARTY" --arg gg "$GG_PARTY" --arg coreState "$core_state_cid" \
        --argjson feeAllocation "$(jq -c .feeAllocation <<<"$registration_fee")" \
        '{requester: $party, payer: $party, coreStateCid: $coreState, feeAllocation: $feeAllocation, expectedGuardianGovernance: $gg}')")" \
    "$(merged_disclosures \
      "$(jq -cn --argjson disclosure "$(disclosed_contract "$CORE_ROLE_VALIDATOR" "$GG_PARTY" :Wormhole.Core.State:EmitterRegistry "$emitter_registry_cid")" '[$disclosure]')" \
      "$(core_state_disclosures "$(disclosed_contract "$CORE_ROLE_VALIDATOR" "$GG_PARTY" :Wormhole.Core.State:CoreState "$core_state_cid")" "$core_state_cid")" \
      "$(jq -c .disclosures <<<"$registration_fee")")")"
  created_contract_argument "$register_transaction" ":Wormhole.Core.State:Emitter"
}

# publish_core_message <label>: PublishMessage on the CorePublisher Emitter. Prints {updateId, emitterAddress, sequence}.
publish_core_message() {
  local emitter_argument publish_transaction message
  emitter_argument="$(register_core_publisher_emitter)"
  publish_transaction="$(publish_message "$1-$(date +%s)" "$F1_PAYLOAD_HEX")"
  message="$(jq -c '[.events[] | .ExercisedEvent? // empty | select(.choice == "PublishMessage") | .exerciseResult._2][0]' \
    <<<"$publish_transaction")"
  jq -cn --arg update "$(jq -r .updateId <<<"$publish_transaction")" \
    --arg emitter "$(byte_variant_hex EmitterAddress "$(jq -c .emitterAddress <<<"$emitter_argument")")" \
    --arg sequence "$(jq -r .sequence <<<"$message")" '{updateId: $update, emitterAddress: $emitter, sequence: $sequence}'
}

run_f1() {
  echo "== F1. Canton PublishMessage, VAA from the three guardians, verified on Canton and on EVM"
  local published vaa_hex verify_transaction
  published="$(publish_core_message f1-publish)"
  echo "published $published"
  vaa_hex="$(fetch_quorum_vaa "$CANTON_CHAIN_ID" "$(jq -r .emitterAddress <<<"$published")" "$(jq -r .sequence <<<"$published")")"
  echo "$vaa_hex" > "$GUARDIAN_NETWORK_DIR/f1.vaa.hex"
  echo "digest $(vaa_digest_hex "$vaa_hex")"
  verify_transaction="$(verify_vaa "f1-verify-$(date +%s)" "$vaa_hex")"
  echo "Canton ParseAndVerifyVAA: update $(jq -r .updateId <<<"$verify_transaction")"
  check_evm_core_verifies "$vaa_hex"
  echo "== F6. Each guardian observed the message from its own participant"
  check_each_guardian_observed "$(jq -r .updateId <<<"$published")"
  echo "F1 and F6 passed"
}

run_f4() {
  echo "== F4. One guardian down: no quorum. Back up with a reobservation: VAA"
  local published emitter sequence update_id
  "$LOCALNET_SCRIPT_DIR/guardian_network.sh" stop 2
  published="$(publish_core_message f4-publish)"
  echo "published with guardian 2 down $published"
  emitter="$(jq -r .emitterAddress <<<"$published")"
  sequence="$(jq -r .sequence <<<"$published")"
  update_id="$(jq -r .updateId <<<"$published")"
  if fetch_vaa_from_guardian 0 "$CANTON_CHAIN_ID" "$emitter" "$sequence" "$NO_QUORUM_WAIT_SECONDS" >/dev/null; then
    fail "guardian 0 has a VAA with guardian 2 down; 2 of 3 is not quorum"
  fi
  echo "no VAA after ${NO_QUORUM_WAIT_SECONDS}s with guardian 2 down: expected (2 of 3 < quorum 3)"
  "$LOCALNET_SCRIPT_DIR/guardian_network.sh" start-one 2
  docker exec guardian-2 /guardiand admin send-observation-request --socket /tmp/admin.sock \
    "$CANTON_CHAIN_ID" "$update_id" 2>&1 | tail -1
  fetch_quorum_vaa "$CANTON_CHAIN_ID" "$emitter" "$sequence" > "$GUARDIAN_NETWORK_DIR/f4.vaa.hex"
  echo "F4 passed"
}

run_f5() {
  echo "== F5. app-user disconnected: guardian 2 catches up after the reconnect"
  local published
  set_participant_connection disconnect app-user
  published="$(publish_core_message f5-publish)"
  echo "published with app-user disconnected $published"
  if fetch_vaa_from_guardian 0 "$CANTON_CHAIN_ID" "$(jq -r .emitterAddress <<<"$published")" \
    "$(jq -r .sequence <<<"$published")" "$NO_QUORUM_WAIT_SECONDS" >/dev/null; then
    fail "guardian 0 has a VAA while app-user is disconnected"
  fi
  echo "no VAA after ${NO_QUORUM_WAIT_SECONDS}s with app-user disconnected: expected"
  set_participant_connection reconnect app-user
  fetch_quorum_vaa "$CANTON_CHAIN_ID" "$(jq -r .emitterAddress <<<"$published")" "$(jq -r .sequence <<<"$published")" \
    > "$GUARDIAN_NETWORK_DIR/f5.vaa.hex"
  check_each_guardian_observed "$(jq -r .updateId <<<"$published")"
  echo "F5 passed"
}

# pad32 <hex address>: 32 bytes, lowercase, without 0x.
pad32() {
  local hex="${1#0x}"
  printf '%064s' "${hex,,}" | tr ' ' 0
}
# cast_uint <cast output>: the number alone (cast prints "1000 [1e3]").
cast_uint() { echo "${1%% *}"; }
evm_call() { cast call --rpc-url "$EVM_RPC" "$@"; }
# evm_send <to> <signature> [args...]: fails unless the transaction succeeds. Prints the receipt JSON.
evm_send() {
  local receipt
  receipt="$(cast send --rpc-url "$EVM_RPC" --private-key "$EVM_PRIVATE_KEY" --json --value "${EVM_VALUE:-0}" "$@" \
    | sed -n '/^{/,$p' | jq -nc input)"
  [[ "$(jq -r .status <<<"$receipt")" == "0x1" ]] || fail "EVM transaction $2 to $1 reverted: $receipt"
  echo "evm tx $(jq -r .transactionHash <<<"$receipt") $2" >&2
  echo "$receipt"
}
# evm_published_sequence <receipt-json> <emitter>: the sequence of the LogMessagePublished of that emitter.
evm_published_sequence() {
  local topic sequence_hex
  topic="$(cast keccak "LogMessagePublished(address,uint64,uint32,bytes,uint8)")"
  sequence_hex="$(jq -er --arg core "$(pad32 "$EVM_CORE_CONTRACT" | cut -c25-)" --arg topic "$topic" \
    --arg emitter "0x$(pad32 "$2")" '
      [.logs[] | select((.address | ascii_downcase | ltrimstr("0x")) == $core and .topics[0] == $topic and .topics[1] == $emitter)]
      | if length == 1 then .[0].data[2:66] else error("expected one message, got \(length)") end' <<<"$1")" \
    || fail "no LogMessagePublished from $2"
  echo $((16#$sequence_hex))
}

readonly GOVERNANCE_CHAIN_ID=1
readonly GOVERNANCE_EMITTER="0000000000000000000000000000000000000000000000000000000000000004"
# The public keys of devnet keys 0, 1 and 2 (node/pkg/devnet), for AttachGuardianPublicKeys.
readonly NETWORK_GUARDIAN_PUBLIC_KEYS='["04d4a4629979f0c9fa0f0bb54edf33f87c8c5a1f42c0350a30d68f7e967023e34e495a8ebf5101036d0fd66e3b0a8c7c61b65fceeaf487ab3cd1b5b7b50beb7970","04de9544a079988df10b0c847a401862b62d8074b02b994ed5a4f96e6078ee048bd5fd0b55e75345d60511e8d822f8b618c5e8e1fa7a9db841014a8a091f7c4119","04d0ddfb81eed4d5ccbb879285c9e52641ca72cc9e89e09b4236a1530abce2d73cfcc72a3d05efaec400e7eca3dcb2bb6ddf5e1f798f8c3fa3de97fd71d4e33aa0"]'
# Anvil account 0 of the devnet mnemonic: the EVM core deployer.
readonly EVM_GOVERNANCE_RELAYER_KEY="0x4f3edf983ac636a65a842ce7c78d9aa706d3b113bce9c46f30d7d21715b23b1d"

run_f0() {
  echo "== F0. Guardian set 0 (key 0) to set 1 (keys 0, 1, 2) with one VAA that the guardian network signs"
  local template sequence vaa_hex digest upgrade_transaction core_state missing_keys guardian_index
  [[ "$(cast_uint "$(evm_call "$EVM_CORE_CONTRACT" "getCurrentGuardianSetIndex()(uint32)")")" == 0 ]] \
    || fail "the EVM core is not at guardian set 0"
  template="$(docker exec guardian-0 /guardiand template guardian-set-update --num="$GUARDIAN_NETWORK_SIZE" --idx=0)"
  sequence="$(sed -n 's/^ *sequence: \([0-9]*\)$/\1/p' <<<"$template")"
  [[ "$sequence" =~ ^[0-9]+$ ]] || fail "no sequence in the guardian set template"
  docker exec -i guardian-0 sh -c 'cat > /tmp/f0-guardian-set-update.prototxt' <<<"$template"
  docker exec guardian-0 /guardiand admin governance-vaa-inject --socket /tmp/admin.sock \
    /tmp/f0-guardian-set-update.prototxt 2>&1 | tail -1
  vaa_hex="$(fetch_vaa_from_guardian 0 "$GOVERNANCE_CHAIN_ID" "$GOVERNANCE_EMITTER" "$sequence" "$VAA_TIMEOUT_SECONDS")" \
    || fail "guardian 0 has no guardian set upgrade VAA"
  check_vaa_has_quorum_of_set "$vaa_hex" 0 1
  echo "$vaa_hex" > "$GUARDIAN_NETWORK_DIR/f0.vaa.hex"
  digest="$(vaa_digest_hex "$vaa_hex")"
  echo "guardian set upgrade VAA signers $(vaa_signer_indices "$vaa_hex" 0) digest $digest"
  EVM_PRIVATE_KEY="$EVM_GOVERNANCE_RELAYER_KEY" evm_send "$EVM_CORE_CONTRACT" "submitNewGuardianSet(bytes)" "0x$vaa_hex" >/dev/null
  [[ "$(cast_uint "$(evm_call "$EVM_CORE_CONTRACT" "getCurrentGuardianSetIndex()(uint32)")")" == 1 ]] \
    || fail "the EVM core is not at guardian set 1"
  echo "EVM core: guardian set 1"
  upgrade_transaction="$(relay_governance_vaa "f0-guardian-set-upgrade-$(date +%s)" \
    "$(jq -cn --arg vaa "$vaa_hex" --arg digest "$digest" '{vaaHex: $vaa, digestHex: $digest}')")"
  echo "Canton SubmitGovernanceVAA update $(jq -r .updateId <<<"$upgrade_transaction")"
  core_state="$(active_contracts "$CORE_ROLE_VALIDATOR" "$GG_PARTY" :Wormhole.Core.State:CoreState | jq -ec '.[0].createArgument')"
  [[ "$(jq -r .guardianSetIndex <<<"$core_state")" == 1 ]] || fail "Canton CoreState is not at guardian set 1"
  missing_keys="$(jq -c --argjson keys "$NETWORK_GUARDIAN_PUBLIC_KEYS" \
    '[(.guardianSets[] | select(.[0] == "1") | .[1].members) as $members
      | range(0; $members | length) | select($members[.].publicKey == null) | $keys[.]]' <<<"$core_state")"
  attach_guardian_public_keys "f0-attach-$(date +%s)" 1 "$missing_keys" >/dev/null
  echo "Canton CoreState: guardian set 1, $(jq length <<<"$missing_keys") public keys attached"
  for ((guardian_index = 0; guardian_index < GUARDIAN_NETWORK_SIZE; guardian_index++)); do
    local deadline=$((SECONDS + VAA_TIMEOUT_SECONDS))
    until docker logs "guardian-$guardian_index" 2>&1 | grep 'guardian set size changed' | grep -q '"index": 1'; do
      ((SECONDS < deadline)) || fail "guardian $guardian_index did not take guardian set 1"
      sleep 2
    done
    echo "guardian $guardian_index: guardian set 1, quorum $(guardian_quorum_size "$GUARDIAN_NETWORK_SIZE")"
  done
  echo "F0 passed"
}

run_ntt_round_trip() {
  : "${NTT_EVM_DIR:?set NTT_EVM_DIR to the evm directory of an NTT checkout}"
  local run_label evm_address token evm_manager evm_transceiver
  run_label="$(date +%s)"
  evm_address="$(cast wallet address --private-key "$EVM_PRIVATE_KEY")"

  echo "== N1. EVM: DummyToken, locking NttManager and WormholeTransceiver on core $EVM_CORE_CONTRACT"
  token="$(cd "$NTT_EVM_DIR" && FOUNDRY_PROFILE=prod forge create --rpc-url "$EVM_RPC" --private-key "$EVM_PRIVATE_KEY" \
    --broadcast --json src/mocks/DummyToken.sol:DummyToken 2>/dev/null | sed -n '/^{/,$p' | jq -nc input | jq -er .deployedTo)" \
    || fail "forge create DummyToken failed"
  (cd "$NTT_EVM_DIR" && RELEASE_CORE_BRIDGE_ADDRESS="$EVM_CORE_CONTRACT" RELEASE_TOKEN_ADDRESS="$token" \
    RELEASE_DECIMALS="$EVM_TOKEN_DECIMALS" RELEASE_MODE=0 RELEASE_CONSISTENCY_LEVEL="$EVM_CONSISTENCY_LEVEL" \
    FOUNDRY_PROFILE=prod forge script script/DeployWormholeNtt.s.sol --rpc-url "$EVM_RPC" \
    --private-key "$EVM_PRIVATE_KEY" --broadcast --slow > "$GUARDIAN_NETWORK_DIR/ntt-evm-deploy-$run_label.log" 2>&1) \
    || fail "DeployWormholeNtt failed: $GUARDIAN_NETWORK_DIR/ntt-evm-deploy-$run_label.log"
  evm_manager="$(jq -er '[.transactions[] | select(.transactionType == "CREATE" and .contractName == "ERC1967Proxy")]
    | if length == 2 then .[0].contractAddress else error("expected two proxies, got \(length)") end' \
    "$NTT_EVM_DIR/broadcast/DeployWormholeNtt.s.sol/$(cast chain-id --rpc-url "$EVM_RPC")/run-latest.json")"
  evm_transceiver="$(evm_call "$evm_manager" "getTransceivers()(address[])" | tr -d '[]' | cut -d, -f1)"
  echo "token $token manager $evm_manager transceiver $evm_transceiver"

  echo "== N2. Canton: burn/mint manager of a guardianGovernance token, peer = the EVM manager"
  local admin_json admin_party admin_key_file admin_fingerprint instrument_id instrument_json
  admin_json="$(allocate_external_party app-provider "Ntt3gAdmin-$run_label" "$NTT_KEY_DIR/3g-admin-$run_label")"
  admin_party="$(jq -r .partyId <<<"$admin_json")"
  admin_key_file="$(jq -r .keyFile <<<"$admin_json")"
  admin_fingerprint="$(jq -r .fingerprint <<<"$admin_json")"
  admin_only_signers() { external_party_signers_json "$admin_party" "$admin_key_file" "$admin_fingerprint"; }
  instrument_id="$(generate_vaa -kind ntt-instrument-id -admin-party "$admin_party" -instrument-nonce 0 | jq -er .instrumentId)"
  instrument_json="$(jq -n --arg gg "$GG_PARTY" --arg id "$instrument_id" '{admin: $gg, id: $id}')"
  local emitter_fee claim_fee governance_cid emitter_registry_cid replay_root_registry_cid core_state_cid coin_factory_cid
  local claimed_roots_node_cid register_transaction register_result manager_cid manager_json manager_address
  local manager_namespace emitter_id emitter_address emitter_cid
  emitter_fee="$(amulet_fee_allocation app-provider "$admin_party" "$(admin_only_signers)" "$(registration_fee_units)" \
    "ntt-3g-emitter-fee-$run_label")"
  claim_fee="$(amulet_fee_allocation app-provider "$admin_party" "$(admin_only_signers)" "$(claim_fee_units)" \
    "ntt-3g-claim-fee-$run_label")"
  governance_cid="$(current_ntt_governance)"
  emitter_registry_cid="$(current_emitter_registry)"
  replay_root_registry_cid="$(core_contract_id replayRootRegistry)"
  core_state_cid="$(core_contract_id coreState)"
  coin_factory_cid="$(ntt_contract coinFactory)"
  claimed_roots_node_cid="$(registration_claimed_roots_node "$instrument_json" "$admin_party")"
  register_transaction="$(submit_guardian_ceremony "ntt-3g-register-$run_label" \
    "$(jq -n --arg admin "$admin_party" --arg gg "$GG_PARTY" '[$admin, $gg]')" \
    "$(exercise_command "$NTT_GOVERNANCE_TEMPLATE" "$governance_cid" RegisterManager "$(jq -n \
      --arg admin "$admin_party" --arg emitterRegistry "$emitter_registry_cid" --arg replayRootRegistry "$replay_root_registry_cid" \
      --arg claimedRootsNode "$claimed_roots_node_cid" \
      --argjson instrument "$instrument_json" --arg factory "$coin_factory_cid" --arg coreState "$core_state_cid" \
      --arg decimals "$CANTON_TOKEN_DECIMALS" --argjson emitterFee "$(jq -c .feeAllocation <<<"$emitter_fee")" \
      --argjson claimFee "$(jq -c .feeAllocation <<<"$claim_fee")" '{
        admin: $admin, chainId: "75", emitterRegistryCid: $emitterRegistry, replayRootRegistryCid: $replayRootRegistry,
        claimedRootsNodeCid: $claimedRootsNode,
        instrumentId: $instrument, instrumentNonce: "0", tokenConfig: "BurnMint", tokenDecimals: $decimals,
        factory: {tag: "BurnMintFactoryCid", value: $factory}, coreStateCid: $coreState, consistencyLevel: "0",
        emitterFeeAllocation: $emitterFee, claimFeeAllocation: $claimFee, feeAllocation: null}')")" \
    "$(jq -s 'add' <(admin_only_signers) <(gg_ceremony_signers_json))" \
    "$(merged_disclosures "$(json_array \
      "$(gg_disclosure :Wormhole.Core.State:EmitterRegistry "$emitter_registry_cid")" \
      "$(gg_disclosure :Wormhole.Core.State:ReplayRootRegistry "$replay_root_registry_cid")" \
      "$(gg_disclosure "$GUARDIAN_GOVERNANCE_REPLAY_NODE_TEMPLATE_SUFFIX" "$claimed_roots_node_cid")" \
      "$(gg_disclosure :Wormhole.Core.State:CoreState "$core_state_cid")")" \
      "$(jq -c .disclosures <<<"$emitter_fee")" "$(jq -c .disclosures <<<"$claim_fee")")")"
  register_result="$(exercise_result "$register_transaction" :Wormhole.Ntt.Governance:NttGovernance RegisterManager)"
  manager_cid="$(jq -r ._2 <<<"$register_result")"
  manager_json="$(created_contract_argument "$register_transaction" ":Wormhole.Ntt.Manager:NttManager")"
  manager_address="$(byte_variant_hex NttManagerAddress "$(jq -c .managerAddress <<<"$manager_json")")"
  manager_namespace="$(jq -r .namespace <<<"$manager_json")"
  emitter_id="$(jq -r .transceiverEmitterId <<<"$manager_json")"
  emitter_address="$(byte_variant_hex EmitterAddress "$(current_emitter "$emitter_id" | jq -c .createArgument.emitterAddress)")"
  echo "Canton manager $manager_address transceiver emitter $emitter_address"
  emitter_cid="$(current_emitter "$emitter_id" | jq -r .contractId)"
  local set_peer_transaction
  set_peer_transaction="$(submit_interactive "ntt-3g-set-peer-$run_label" "$(jq -n --arg admin "$admin_party" '[$admin]')" \
    "$(exercise_command "$NTT_MANAGER_TEMPLATE" "$manager_cid" SetPeer "$(jq -n --arg chain "$EVM_CHAIN_ID" \
      --argjson manager "$(byte_variant_json NttManagerAddress "$(pad32 "$evm_manager")")" \
      --argjson transceiver "$(byte_variant_json EmitterAddress "$(pad32 "$evm_transceiver")")" --arg emitter "$emitter_cid" \
      --arg coreState "$core_state_cid" --arg admin "$admin_party" --arg decimals "$EVM_TOKEN_DECIMALS" '{
        chainId: $chain, peer: {managerAddress: $manager, transceiverAddress: $transceiver, decimals: $decimals},
        transceiverEmitterCid: $emitter, coreStateCid: $coreState, consistencyLevel: "0", payer: $admin, feeAllocation: null}')")" \
    "$(admin_only_signers)" \
    "$(json_array "$(gg_disclosure :Wormhole.Core.State:Emitter "$emitter_cid")" \
      "$(gg_disclosure :Wormhole.Core.State:CoreState "$core_state_cid")")")"
  manager_cid="$(exercise_result "$set_peer_transaction" :Wormhole.Ntt.Manager:NttManager SetPeer | jq -r ._1)"

  echo "== N3. EVM: register the Canton peer"
  evm_send "$evm_manager" "setPeer(uint16,bytes32,uint8,uint256)" "$CANTON_CHAIN_ID" "0x$manager_address" \
    "$CANTON_TOKEN_DECIMALS" "$EVM_INBOUND_LIMIT" >/dev/null
  EVM_VALUE="$(cast_uint "$(evm_call "$EVM_CORE_CONTRACT" "messageFee()(uint256)")")" \
    evm_send "$evm_transceiver" "setWormholePeer(uint16,bytes32)" "$CANTON_CHAIN_ID" "0x$emitter_address" >/dev/null

  echo "== N4. Canton: user on app-user with a DepositPreapproval"
  local user_party user_only preapproval_cid
  user_party="$(allocate_local_party app-user "Ntt3gUser-$run_label")"
  user_only="$(jq -n --arg user "$user_party" '[$user]')"
  preapproval_cid="$(created_contract_id "$(submit_local app-user "ntt-3g-preapproval-$run_label" "$user_only" \
    "$(create_command "$DEPOSIT_PREAPPROVAL_TEMPLATE" "$(jq -n --arg user "$user_party" --argjson instrument "$instrument_json" \
      '{owner: $user, instrumentId: $instrument}')")")" ":Wormhole.Ntt.Deposit:DepositPreapproval")"
  echo "user $user_party recipient address $(ntt_recipient_address_for_party "$user_party")"

  echo "== F2. EVM to Canton: lock $TO_CANTON_AMOUNT on EVM; the three guardians sign; a relayer on sv mints"
  local receipt sequence locked inbound_vaa relayer_party relayer_only replay_node_cid mint_transaction delivery_price
  evm_send "$token" "mintDummy(address,uint256)" "$evm_address" "$TO_CANTON_AMOUNT_WEI" >/dev/null
  evm_send "$token" "approve(address,uint256)" "$evm_manager" "$TO_CANTON_AMOUNT_WEI" >/dev/null
  delivery_price="$(evm_call "$evm_manager" "quoteDeliveryPrice(uint16,bytes)(uint256[],uint256)" "$CANTON_CHAIN_ID" 0x00 | tail -n 1)"
  receipt="$(EVM_VALUE="$(cast_uint "$delivery_price")" evm_send "$evm_manager" "transfer(uint256,uint16,bytes32)" \
    "$TO_CANTON_AMOUNT_WEI" "$CANTON_CHAIN_ID" "0x$(ntt_recipient_address_for_party "$user_party")")"
  sequence="$(evm_published_sequence "$receipt" "$evm_transceiver")"
  locked="$(cast_uint "$(evm_call "$token" "balanceOf(address)(uint256)" "$evm_manager")")"
  [[ "$locked" == "$TO_CANTON_AMOUNT_WEI" ]] || fail "EVM NttManager holds $locked, expected $TO_CANTON_AMOUNT_WEI"
  inbound_vaa="$(fetch_quorum_vaa "$EVM_CHAIN_ID" "$(pad32 "$evm_transceiver")" "$sequence")"
  echo "$inbound_vaa" > "$GUARDIAN_NETWORK_DIR/f2.vaa.hex"
  relayer_party="$(allocate_local_party sv "Ntt3gRelayer-$run_label")"
  relayer_only="$(jq -n --arg relayer "$relayer_party" '[$relayer]')"
  mint_disclosures() {
    json_array \
      "$(gg_disclosure :Wormhole.Ntt.Manager:NttManager "$manager_cid")" \
      "$(gg_disclosure :Wormhole.Core.State:CoreState "$core_state_cid")" \
      "$(gg_disclosure "$GUARDIAN_GOVERNANCE_REPLAY_NODE_TEMPLATE_SUFFIX" "$1")" \
      "$(disclosed_contract "$SUBMITTING_VALIDATOR" "$GG_PARTY" :Wormhole.Ntt.Deposit:DepositPreapproval "$preapproval_cid")" \
      "$(disclosed_contract "$SUBMITTING_VALIDATOR" "$GG_PARTY" :Token.CIP0056.CoinFactory:CoinFactory "$coin_factory_cid")"
  }
  mint_command() {
    exercise_command "$NTT_MANAGER_TEMPLATE" "$manager_cid" Mint "$(jq -n --arg relayer "$relayer_party" \
      --arg coreState "$core_state_cid" --arg replayNode "$1" --arg vaa "$inbound_vaa" \
      --arg user "$user_party" --arg preapproval "$preapproval_cid" --argjson extraArgs "$EMPTY_EXTRA_ARGS" '{
        executor: $relayer, coreStateCid: $coreState, replayNodeCid: $replayNode, vaaBytes: {tag: "EncodedVaa", value: $vaa},
        recipient: $user, depositPreapprovalCid: $preapproval, extraArgs: $extraArgs}')"
  }
  replay_node_cid="$(covering_guardian_governance_replay_node "$manager_namespace" "$(vaa_digest_hex "$inbound_vaa")")"
  mint_transaction="$(submit_local sv "ntt-3g-mint-$run_label" "$relayer_only" "$(mint_command "$replay_node_cid")" \
    "$(mint_disclosures "$replay_node_cid")")"
  echo "Mint update $(jq -r .updateId <<<"$mint_transaction")"
  local user_coins
  user_coins="$(active_contracts app-user "$user_party" ":Token.CIP0056.Coin:Coin" | jq -c '[.[] | {contractId, amount: .createArgument.amount}]')"
  [[ "$(json_decimal_array_total_units "$DAML_DECIMAL_FRACTION_DIGITS" "$(jq -c 'map(.amount)' <<<"$user_coins")")" \
    == "$(decimal_to_units "$TO_CANTON_AMOUNT" "$DAML_DECIMAL_FRACTION_DIGITS")" ]] \
    || fail "Canton user holds $(jq -c 'map(.amount)' <<<"$user_coins"), expected $TO_CANTON_AMOUNT"
  echo "Canton user holds $TO_CANTON_AMOUNT"
  replay_node_cid="$(covering_guardian_governance_replay_node "$manager_namespace" "$(vaa_digest_hex "$inbound_vaa")")"
  submit_local_expect_rejection sv "ntt-3g-mint-replay-$run_label" "$relayer_only" "$(mint_command "$replay_node_cid")" \
    "$(mint_disclosures "$replay_node_cid")" "digest already consumed"
  echo "F2 passed"

  echo "== F3. Canton to EVM: burn 1.0 on Canton; the three guardians sign; receiveMessage on EVM"
  local evm_recipient burn_transaction burn_message outbound_vaa received
  evm_recipient="$(cast wallet new --json | jq -er '.[0].address')"
  emitter_cid="$(current_emitter "$emitter_id" | jq -r .contractId)"
  burn_transaction="$(submit_local app-user "ntt-3g-burn-$run_label" "$user_only" \
    "$(exercise_command "$NTT_MANAGER_TEMPLATE" "$manager_cid" Transfer "$(jq -n --arg user "$user_party" \
      --arg emitter "$emitter_cid" --arg coreState "$core_state_cid" --arg chain "$EVM_CHAIN_ID" \
      --argjson recipient "$(byte_variant_json UniversalAddress "$(pad32 "$evm_recipient")")" --arg rawAmount "$TO_EVM_RAW_AMOUNT" \
      --arg nonce "$OUTBOUND_NONCE" --argjson inputs "$(jq -c '[.[].contractId]' <<<"$user_coins")" \
      --argjson extraArgs "$EMPTY_EXTRA_ARGS" \
      --argjson expectedManager "$(byte_variant_json NttManagerAddress "$manager_address")" \
      --argjson expectedRecipientManager "$(byte_variant_json NttManagerAddress "$(pad32 "$evm_manager")")" '{
        user: $user, transceiverEmitterCid: $emitter, coreStateCid: $coreState, ledgerCid: null,
        recipientChain: $chain, recipientAddress: $recipient, rawAmount: $rawAmount, nonce: $nonce, consistencyLevel: "0",
        inputHoldingCids: $inputs, feeAllocation: null, extraArgs: $extraArgs, expectedManagerAddress: $expectedManager,
        expectedRecipientManagerAddress: $expectedRecipientManager}')")" \
    "$(json_array \
      "$(gg_disclosure :Wormhole.Ntt.Manager:NttManager "$manager_cid")" \
      "$(gg_disclosure :Wormhole.Core.State:Emitter "$emitter_cid")" \
      "$(gg_disclosure :Wormhole.Core.State:CoreState "$core_state_cid")" \
      "$(disclosed_contract "$SUBMITTING_VALIDATOR" "$GG_PARTY" :Token.CIP0056.CoinFactory:CoinFactory "$coin_factory_cid")")")"
  burn_message="$(exercise_result "$burn_transaction" :Wormhole.Ntt.Manager:NttManager Transfer)"
  echo "burn update $(jq -r .updateId <<<"$burn_transaction") sequence $(jq -r .sequence <<<"$burn_message")"
  outbound_vaa="$(fetch_quorum_vaa "$CANTON_CHAIN_ID" "$emitter_address" "$(jq -r .sequence <<<"$burn_message")")"
  echo "$outbound_vaa" > "$GUARDIAN_NETWORK_DIR/f3.vaa.hex"
  evm_send "$evm_transceiver" "receiveMessage(bytes)" "0x$outbound_vaa" >/dev/null
  received="$(cast_uint "$(evm_call "$token" "balanceOf(address)(uint256)" "$evm_recipient")")"
  [[ "$received" == "$TO_EVM_AMOUNT_WEI" ]] || fail "EVM recipient received $received, expected $TO_EVM_AMOUNT_WEI"
  locked="$(cast_uint "$(evm_call "$token" "balanceOf(address)(uint256)" "$evm_manager")")"
  [[ "$locked" == "$((TO_CANTON_AMOUNT_WEI - TO_EVM_AMOUNT_WEI))" ]] || fail "EVM NttManager holds $locked after the release"
  if cast send --rpc-url "$EVM_RPC" --private-key "$EVM_PRIVATE_KEY" "$evm_transceiver" "receiveMessage(bytes)" \
    "0x$outbound_vaa" >/dev/null 2>&1; then
    fail "EVM accepted the same VAA twice"
  fi
  echo "EVM recipient $evm_recipient received $received; the replay reverted"
  user_coins="$(active_contracts app-user "$user_party" ":Token.CIP0056.Coin:Coin" | jq -c '[.[].createArgument.amount]')"
  [[ "$(json_decimal_array_total_units "$DAML_DECIMAL_FRACTION_DIGITS" "$user_coins")" \
    == "$(decimal_to_units "$CANTON_CHANGE_AMOUNT" "$DAML_DECIMAL_FRACTION_DIGITS")" ]] \
    || fail "Canton user holds $user_coins after the burn, expected $CANTON_CHANGE_AMOUNT"
  echo "F3 passed"
}

case "${1:-}" in
  f0) run_f0 ;;
  f1) run_f1 ;;
  ntt) run_ntt_round_trip ;;
  f4) run_f4 ;;
  f5) run_f5 ;;
  *)
    echo "usage: guardian_network_e2e.sh f0 | f1 | ntt | f4 | f5" >&2
    exit 2
    ;;
esac
