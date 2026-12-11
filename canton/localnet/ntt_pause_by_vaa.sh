#!/usr/bin/env bash
# Pause and unpause the guardianGovernance lock/unlock deployment with SetPausedByVaa (ntt 0.11.0, NTT governance
# action 5). A relayer on sv submits each VAA.
# The "== N." lines of the output name the steps. README.md "Pause by VAA" describes them.
# Usage: ntt_pause_by_vaa.sh
# Precondition: ntt_lock_unlock_gg.sh ran, the deployment is not paused, and the message fee is 0.
set -euo pipefail
# shellcheck source=ntt_lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/ntt_lib.sh"

readonly PAUSED_SEND_RECIPIENT_ADDRESS="000000000000000000000000a8a8a8a8a8a8a8a8a8a8a8a8a8a8a8a8a8a8a8a8"
run_label="$(date +%s)"

check_message_fee_is_zero
gg_deployment="$(ntt_contract lockUnlockGg | jq -c .)"
manager_address="$(jq -er .managerAddress <<<"$gg_deployment")"
peer_chain_id="$(jq -er .peerChainId <<<"$gg_deployment")"
peer_manager_address="$(jq -er .peerManagerAddress <<<"$gg_deployment")"
emitter_id="$(jq -er .emitterId <<<"$gg_deployment")"
manager_event="$(current_ntt_manager "$manager_address")"
manager_json="$(jq -c .createArgument <<<"$manager_event")"
[[ "$(jq -r .admin <<<"$manager_json")" == "$GG_PARTY" ]] || fail "the deployment admin is not guardianGovernance"
check_manager_paused_is "$manager_json" false || fail "the deployment is already paused"
manager_namespace="$(jq -er .namespace <<<"$manager_json")"
core_state_cid="$(core_contract_id coreState)"
relayer_party="$(allocate_local_party sv "NttPauseRelayer-$run_label")"
relayer_only="$(jq -n --arg relayer "$relayer_party" '[$relayer]')"
echo "manager ${manager_address:0:16} configEpoch $(jq -r .configEpoch <<<"$manager_json"), relayer $relayer_party"

# set_paused_command <manager-cid> <vaa-json> <replay-node-cid>
set_paused_command() {
  exercise_command "$NTT_MANAGER_TEMPLATE" "$1" SetPausedByVaa "$(jq -n --arg relayer "$relayer_party" \
    --arg coreState "$core_state_cid" --arg replayNode "$3" --arg vaa "$(jq -r .vaaHex <<<"$2")" '{
      executor: $relayer, coreStateCid: $coreState, replayNodeCid: $replayNode, vaaBytes: {tag: "EncodedVaa", value: $vaa}}')"
}
# set_paused_disclosures <manager-cid> <replay-node-cid>
set_paused_disclosures() {
  json_array "$(gg_disclosure :Wormhole.Ntt.Manager:NttManager "$1")" \
    "$(gg_disclosure :Wormhole.Core.State:CoreState "$core_state_cid")" \
    "$(gg_disclosure "$GUARDIAN_GOVERNANCE_REPLAY_NODE_TEMPLATE_SUFFIX" "$2")"
}
# relay_set_paused <step-label> <new-paused> <sequence-offset>: relay a SetPausedByGovernance VAA for the current
# configEpoch. Sets manager_event, manager_json and set_paused_vaa.
relay_set_paused() {
  local previous_manager_json="$manager_json" replay_node_cid transaction
  set_paused_vaa="$(ntt_manager_governance_vaa ntt-set-paused "$((run_label + $3))" "$manager_address" \
    "$(jq -er .configEpoch <<<"$manager_json")" "-new-paused=$2")"
  replay_node_cid="$(covering_guardian_governance_replay_node "$manager_namespace" "$(jq -er .digestHex <<<"$set_paused_vaa")")"
  transaction="$(submit_local sv "ntt-set-paused-$1-$run_label" "$relayer_only" \
    "$(set_paused_command "$(jq -r .contractId <<<"$manager_event")" "$set_paused_vaa" "$replay_node_cid")" \
    "$(set_paused_disclosures "$(jq -r .contractId <<<"$manager_event")" "$replay_node_cid")")"
  manager_event="$(current_ntt_manager "$manager_address")"
  manager_json="$(created_contract_argument "$transaction" ":Wormhole.Ntt.Manager:NttManager")"
  [[ "$(jq -r .contractId <<<"$manager_event")" == "$(created_contract_id "$transaction" ":Wormhole.Ntt.Manager:NttManager")" ]] \
    || fail "the active manager is not the SetPausedByVaa successor"
  check_config_epoch_advanced_by_one "$previous_manager_json" "$manager_json" || fail "SetPausedByVaa did not bump configEpoch by 1"
  check_manager_paused_is "$manager_json" "$2" || fail "SetPausedByVaa did not set paused $2"
  echo "paused $2, configEpoch $(jq -r .configEpoch <<<"$manager_json")"
}

echo "== 1. SetPausedByVaa pause, relayed by the relayer on sv"
relay_set_paused pause true 0
pause_vaa="$set_paused_vaa"

echo "== 2. A Transfer on the paused deployment is rejected"
sender_party="$(allocate_local_party app-user "NttPausedSender-$run_label")"
emitter_cid="$(current_emitter "$emitter_id" | jq -er .contractId)"
ledger_cid="$(current_locked_ledger "$manager_address" | jq -er .contractId)"
submit_local_expect_rejection app-user "ntt-paused-transfer-$run_label" "$(jq -n --arg party "$sender_party" '[$party]')" \
  "$(exercise_command "$NTT_MANAGER_TEMPLATE" "$(jq -r .contractId <<<"$manager_event")" Transfer "$(jq -n \
    --arg user "$sender_party" --arg emitter "$emitter_cid" --arg coreState "$core_state_cid" --arg ledger "$ledger_cid" \
    --arg chain "$peer_chain_id" --argjson recipient "$(byte_variant_json UniversalAddress "$PAUSED_SEND_RECIPIENT_ADDRESS")" \
    --argjson extraArgs "$EMPTY_EXTRA_ARGS" --argjson expectedManager "$(byte_variant_json NttManagerAddress "$manager_address")" \
    --argjson expectedRecipientManager "$(byte_variant_json NttManagerAddress "$peer_manager_address")" '{
      user: $user, transceiverEmitterCid: $emitter, coreStateCid: $coreState, ledgerCid: $ledger,
      recipientChain: $chain, recipientAddress: $recipient, rawAmount: "10000000000", nonce: "1", consistencyLevel: "0",
      inputHoldingCids: [], feeAllocation: null, extraArgs: $extraArgs, expectedManagerAddress: $expectedManager,
      expectedRecipientManagerAddress: $expectedRecipientManager}')")" \
  "$(json_array "$(gg_disclosure :Wormhole.Ntt.Manager:NttManager "$(jq -r .contractId <<<"$manager_event")")")" \
  "ntt: deployment is paused"

echo "== 3. The same pause VAA again is rejected"
replay_node_cid="$(covering_guardian_governance_replay_node "$manager_namespace" "$(jq -er .digestHex <<<"$pause_vaa")")"
submit_local_expect_rejection sv "ntt-set-paused-replay-$run_label" "$relayer_only" \
  "$(set_paused_command "$(jq -r .contractId <<<"$manager_event")" "$pause_vaa" "$replay_node_cid")" \
  "$(set_paused_disclosures "$(jq -r .contractId <<<"$manager_event")" "$replay_node_cid")" "digest already consumed"

echo "== 4. A fresh unpause VAA for the configEpoch before the pause is rejected"
stale_config_epoch="$(( $(jq -er .configEpoch <<<"$manager_json") - 1 ))"
stale_epoch_vaa="$(ntt_manager_governance_vaa ntt-set-paused "$((run_label + 2))" "$manager_address" \
  "$stale_config_epoch" "-new-paused=false")"
replay_node_cid="$(covering_guardian_governance_replay_node "$manager_namespace" "$(jq -er .digestHex <<<"$stale_epoch_vaa")")"
submit_local_expect_rejection sv "ntt-set-paused-stale-epoch-$run_label" "$relayer_only" \
  "$(set_paused_command "$(jq -r .contractId <<<"$manager_event")" "$stale_epoch_vaa" "$replay_node_cid")" \
  "$(set_paused_disclosures "$(jq -r .contractId <<<"$manager_event")" "$replay_node_cid")" "ntt governance: wrong config epoch"

echo "== 5. SetPausedByVaa unpause, relayed by the relayer on sv"
relay_set_paused unpause false 1

echo "pause and unpause by VAA passed on manager ${manager_address:0:16}"
