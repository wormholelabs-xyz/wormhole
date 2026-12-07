#!/usr/bin/env bash
# Hand the admin role of the guardianGovernance lock/unlock deployment to a new local party with
# ProposeAdminTransferByVaa (ntt 0.11.0, NTT governance action 6) and AcceptAdminTransfer. A user first locks Canton
# Coin, so the reserve that moves from nttCustody to the new admin is not empty.
# The "== N." lines of the output name the steps. README.md "Admin handoff from guardianGovernance by VAA" describes them.
# Usage: ntt_admin_handoff_by_vaa.sh
# Precondition: ntt_lock_unlock_gg.sh ran, the deployment is not paused, and the message fee is 0.
# Output: the "lockUnlockHandedOff" entry of $LOCALNET_STATE_DIR/ntt-contracts.json. After this script the
# "lockUnlockGg" deployment is not adminned by guardianGovernance; run ntt_lock_unlock_gg.sh again for a new one.
set -euo pipefail
# shellcheck source=ntt_lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/ntt_lib.sh"

readonly AMULET_DECIMALS=10
readonly LOCK_AMOUNT="2.0"
readonly LOCK_RAW_AMOUNT=20000000000
readonly TAP_AMOUNT_USD="10.0"
readonly OUTBOUND_NONCE=9
readonly LOCK_RECIPIENT_ADDRESS="000000000000000000000000b8b8b8b8b8b8b8b8b8b8b8b8b8b8b8b8b8b8b8b8"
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
[[ "$(jq -r .reserveCustodian <<<"$manager_json")" == "$NTT_CUSTODY_PARTY" ]] || fail "the reserve custodian is not nttCustody"
check_manager_paused_is "$manager_json" false || fail "the deployment is paused"
jq -e '.pendingAdmin == null' <<<"$manager_json" > /dev/null || fail "the deployment has a pending admin transfer"
manager_namespace="$(jq -er .namespace <<<"$manager_json")"
core_state_cid="$(core_contract_id coreState)"
relayer_party="$(allocate_local_party sv "NttHandoffRelayer-$run_label")"
relayer_only="$(jq -n --arg relayer "$relayer_party" '[$relayer]')"

# ledger_balance_units <locked-ledger-create-argument-json>
ledger_balance_units() {
  decimal_to_units "$(jq -er .balance <<<"$1")" "$AMULET_DECIMALS"
}

echo "== 1. A locker on app-user locks $LOCK_AMOUNT CC into the reserve of nttCustody"
locker_user="ntt-handoff-locker-$run_label"
locker_party="$(wallet_onboard app-user "$locker_user")"
wallet_tap app-user "$locker_user" "$TAP_AMOUNT_USD"
locker_inputs="$(amulet_holdings app-user "$locker_party" | jq -c '[.[].contractId]')"
lock_registry="$(amulet_transfer_factory "$locker_party" "$NTT_CUSTODY_PARTY" "$LOCK_AMOUNT" "$locker_inputs")"
ledger_before_lock="$(current_locked_ledger "$manager_address")"
emitter_cid="$(current_emitter "$emitter_id" | jq -er .contractId)"
manager_cid="$(jq -r .contractId <<<"$manager_event")"
lock_transaction="$(submit_local app-user "ntt-handoff-lock-$run_label" "$(jq -n --arg party "$locker_party" '[$party]')" \
  "$(exercise_command "$NTT_MANAGER_TEMPLATE" "$manager_cid" Transfer "$(jq -n --arg user "$locker_party" \
    --arg emitter "$emitter_cid" --arg coreState "$core_state_cid" --arg ledger "$(jq -r .contractId <<<"$ledger_before_lock")" \
    --arg chain "$peer_chain_id" --argjson recipient "$(byte_variant_json UniversalAddress "$LOCK_RECIPIENT_ADDRESS")" \
    --arg rawAmount "$LOCK_RAW_AMOUNT" --arg nonce "$OUTBOUND_NONCE" --argjson inputs "$locker_inputs" \
    --argjson extraArgs "$(registry_extra_args "$lock_registry")" \
    --argjson expectedManager "$(byte_variant_json NttManagerAddress "$manager_address")" \
    --argjson expectedRecipientManager "$(byte_variant_json NttManagerAddress "$peer_manager_address")" '{
      user: $user, transceiverEmitterCid: $emitter, coreStateCid: $coreState, ledgerCid: $ledger,
      recipientChain: $chain, recipientAddress: $recipient, rawAmount: $rawAmount, nonce: $nonce, consistencyLevel: "0",
      inputHoldingCids: $inputs, feeAllocation: null, extraArgs: $extraArgs, expectedManagerAddress: $expectedManager,
      expectedRecipientManagerAddress: $expectedRecipientManager}')")" \
  "$(jq -c '. + $registry' --argjson registry "$(registry_disclosures "$lock_registry")" <<<"$(json_array \
    "$(gg_disclosure :Wormhole.Ntt.Manager:NttManager "$manager_cid")" \
    "$(gg_disclosure :Wormhole.Core.State:Emitter "$emitter_cid")" \
    "$(gg_disclosure :Wormhole.Core.State:CoreState "$core_state_cid")" \
    "$(gg_disclosure :Wormhole.Ntt.Ledger:LockedLedger "$(jq -r .contractId <<<"$ledger_before_lock")")")")")"
ledger_after_lock="$(created_contract_argument "$lock_transaction" ":Wormhole.Ntt.Ledger:LockedLedger")"
locked_balance_units="$(ledger_balance_units "$ledger_after_lock")"
if (( locked_balance_units - $(ledger_balance_units "$(jq -c .createArgument <<<"$ledger_before_lock")") \
    != $(decimal_to_units "$LOCK_AMOUNT" "$AMULET_DECIMALS") )); then
  fail "the LockedLedger balance did not grow by $LOCK_AMOUNT"
fi
echo "LockedLedger balance $(jq -r .balance <<<"$ledger_after_lock"), custody holdings $(jq -c '[.custodyHoldingCids[] | .[0:16]]' <<<"$ledger_after_lock")"

echo "== 2. New admin party on app-provider with an Amulet TransferPreapproval"
new_admin_party="$(allocate_local_party app-provider "NttHandoffAdmin-$run_label")"
new_admin_preapproval_cid="$(request_amulet_transfer_preapproval app-provider "$new_admin_party" local \
  "ntt-handoff-admin-preapproval-proposal-$run_label")"
check_party_is_not_a_wallet_user app-provider "$new_admin_party"
echo "new admin $new_admin_party (TransferPreapproval ${new_admin_preapproval_cid:0:16})"

# propose_admin_command <manager-cid> <vaa-json> <replay-node-cid>
propose_admin_command() {
  exercise_command "$NTT_MANAGER_TEMPLATE" "$1" ProposeAdminTransferByVaa "$(jq -n --arg relayer "$relayer_party" \
    --arg coreState "$core_state_cid" --arg replayNode "$3" --arg vaa "$(jq -r .vaaHex <<<"$2")" '{
      executor: $relayer, coreStateCid: $coreState, replayNodeCid: $replayNode, vaaBytes: {tag: "EncodedVaa", value: $vaa}}')"
}
# propose_admin_disclosures <manager-cid> <replay-node-cid>
propose_admin_disclosures() {
  json_array "$(gg_disclosure :Wormhole.Ntt.Manager:NttManager "$1")" \
    "$(gg_disclosure :Wormhole.Core.State:CoreState "$core_state_cid")" \
    "$(gg_disclosure "$GUARDIAN_GOVERNANCE_REPLAY_NODE_TEMPLATE_SUFFIX" "$2")"
}

echo "== 3. ProposeAdminTransferByVaa to guardianGovernance is rejected"
manager_event="$(current_ntt_manager "$manager_address")"
manager_json="$(jq -c .createArgument <<<"$manager_event")"
manager_cid="$(jq -r .contractId <<<"$manager_event")"
config_epoch="$(jq -er .configEpoch <<<"$manager_json")"
gg_admin_vaa="$(ntt_manager_governance_vaa ntt-propose-admin "$((run_label + 1))" "$manager_address" "$config_epoch" \
  -new-admin-party "$GG_PARTY")"
replay_node_cid="$(covering_guardian_governance_replay_node "$manager_namespace" "$(jq -er .digestHex <<<"$gg_admin_vaa")")"
submit_local_expect_rejection sv "ntt-propose-admin-gg-$run_label" "$relayer_only" \
  "$(propose_admin_command "$manager_cid" "$gg_admin_vaa" "$replay_node_cid")" \
  "$(propose_admin_disclosures "$manager_cid" "$replay_node_cid")" "ntt governance: the new admin is guardianGovernance"

echo "== 4. ProposeAdminTransferByVaa to the new admin, relayed by the relayer on sv"
propose_admin_vaa="$(ntt_manager_governance_vaa ntt-propose-admin "$((run_label + 2))" "$manager_address" "$config_epoch" \
  -new-admin-party "$new_admin_party")"
replay_node_cid="$(covering_guardian_governance_replay_node "$manager_namespace" "$(jq -er .digestHex <<<"$propose_admin_vaa")")"
propose_transaction="$(submit_local sv "ntt-propose-admin-$run_label" "$relayer_only" \
  "$(propose_admin_command "$manager_cid" "$propose_admin_vaa" "$replay_node_cid")" \
  "$(propose_admin_disclosures "$manager_cid" "$replay_node_cid")")"
proposed_manager_json="$(created_contract_argument "$propose_transaction" ":Wormhole.Ntt.Manager:NttManager")"
proposed_manager_cid="$(created_contract_id "$propose_transaction" ":Wormhole.Ntt.Manager:NttManager")"
check_config_epoch_advanced_by_one "$manager_json" "$proposed_manager_json" || fail "ProposeAdminTransferByVaa did not bump configEpoch by 1"
check_manager_pending_admin_is "$proposed_manager_json" "$new_admin_party" || fail "pendingAdmin is not the new admin"
[[ "$(jq -r .admin <<<"$proposed_manager_json")" == "$GG_PARTY" ]] || fail "ProposeAdminTransferByVaa changed the admin"
echo "pendingAdmin $new_admin_party, configEpoch $(jq -r .configEpoch <<<"$proposed_manager_json")"

echo "== 5. AcceptAdminTransfer by the new admin on app-provider; the reserve moves from nttCustody"
ledger_event="$(current_locked_ledger "$manager_address")"
ledger_cid="$(jq -r .contractId <<<"$ledger_event")"
ledger_json="$(jq -c .createArgument <<<"$ledger_event")"
custody_holding_cids="$(jq -c .custodyHoldingCids <<<"$ledger_json")"
handoff_registry="$(amulet_transfer_factory "$NTT_CUSTODY_PARTY" "$new_admin_party" "$(jq -er .balance <<<"$ledger_json")" \
  "$custody_holding_cids")"
custody_holding_disclosures="[]"
while read -r custody_holding_cid; do
  custody_holding_disclosures="$(jq -c --argjson disclosure \
    "$(disclosed_contract app-provider "$NTT_CUSTODY_PARTY" :Splice.Amulet:Amulet "$custody_holding_cid")" '. + [$disclosure]' \
    <<<"$custody_holding_disclosures")"
done < <(jq -r '.[]' <<<"$custody_holding_cids")
new_admin_amulets_before="$(amulet_holdings app-provider "$new_admin_party" | jq -c '[.[].contractId]')"
accept_transaction="$(submit_local app-provider "ntt-accept-admin-$run_label" "$(jq -n --arg party "$new_admin_party" '[$party]')" \
  "$(exercise_command "$NTT_MANAGER_TEMPLATE" "$proposed_manager_cid" AcceptAdminTransfer "$(jq -n \
    --arg newAdmin "$new_admin_party" --arg ledger "$ledger_cid" --argjson factory "$(jq -c .factory <<<"$proposed_manager_json")" \
    --argjson extraArgs "$(registry_extra_args "$handoff_registry")" '{
      newAdmin: $newAdmin, ledgerCid: $ledger, vettedFactory: $factory, extraArgs: $extraArgs}')")" \
  "$(merged_disclosures "$(json_array "$(gg_disclosure :Wormhole.Ntt.Manager:NttManager "$proposed_manager_cid")" \
    "$(gg_disclosure :Wormhole.Ntt.Ledger:LockedLedger "$ledger_cid")")" \
    "$(registry_disclosures "$handoff_registry")" "$custody_holding_disclosures")")"
handed_off_manager_json="$(created_contract_argument "$accept_transaction" ":Wormhole.Ntt.Manager:NttManager")"
ledger_after_handoff="$(surviving_created_contract_argument "$accept_transaction" ":Wormhole.Ntt.Ledger:LockedLedger")"
check_admin_handoff_completed "$handed_off_manager_json" "$new_admin_party" || fail "AcceptAdminTransfer did not complete the handoff"
check_config_epoch_advanced_by_one "$proposed_manager_json" "$handed_off_manager_json" \
  || fail "AcceptAdminTransfer did not bump configEpoch by 1"
[[ "$(ledger_balance_units "$ledger_after_handoff")" == "$locked_balance_units" ]] \
  || fail "the LockedLedger balance changed in the handoff"
[[ "$(jq -r .admin <<<"$ledger_after_handoff")" == "$new_admin_party" ]] || fail "the LockedLedger admin is not the new admin"
new_admin_holdings_after="$(amulet_holdings app-provider "$new_admin_party")"
tracked_holding_cids_after="$(jq -c .custodyHoldingCids <<<"$ledger_after_handoff")"
check_tracked_holdings_total_equals_balance "$new_admin_holdings_after" "$tracked_holding_cids_after" \
  "$(jq -er .balance <<<"$ledger_after_handoff")" "$AMULET_DECIMALS" \
  || fail "the tracked custody holdings of the new admin do not add up to the LockedLedger balance"
jq -e --argjson before "$new_admin_amulets_before" '(. - $before) == .' <<<"$tracked_holding_cids_after" > /dev/null \
  || fail "a tracked custody holding is an Amulet that the new admin held before the handoff"
custody_holdings_still_active="$(amulet_holdings app-provider "$NTT_CUSTODY_PARTY" \
  | jq -c --argjson moved "$custody_holding_cids" '[.[].contractId] as $active | [$moved[] | select(. as $cid | $active | index($cid))]')"
[[ "$custody_holdings_still_active" == "[]" ]] || fail "nttCustody still holds the earlier custody holdings $custody_holdings_still_active"
echo "admin and reserveCustodian $new_admin_party, configEpoch $(jq -r .configEpoch <<<"$handed_off_manager_json")"
echo "LockedLedger balance $(jq -r .balance <<<"$ledger_after_handoff"), custody holdings $(jq -c '[.custodyHoldingCids[] | .[0:16]]' <<<"$ledger_after_handoff")"

record_ntt_json lockUnlockHandedOff "$(jq -nc --arg manager "$(created_contract_id "$accept_transaction" ":Wormhole.Ntt.Manager:NttManager")" \
  --arg managerAddress "$manager_address" --arg admin "$new_admin_party" '{managerCid: $manager, managerAddress: $managerAddress,
    admin: $admin, reserveCustodian: $admin}')"
echo "admin handoff from guardianGovernance by VAA passed; recorded in $NTT_CONTRACTS"
