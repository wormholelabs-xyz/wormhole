#!/usr/bin/env bash
# Register an NTT lock/unlock deployment of Canton Coin (Amulet) and make guardianGovernance its admin.
# guardianGovernance cannot pay the onboarding fees (Wormhole.Core.Fees.chargeFee), so an external registering admin
# registers and pays, then moves the admin role to guardianGovernance. The reserve custodian is then
# nttCustody. nttCustody gets an Amulet TransferPreapproval first.
# NTT_GG_ADMIN_HANDOFF selects the move:
#   transfer-admin (default): TransferAdmin, signed by the admin and a guardianGovernance ceremony.
#   vaa: ProposeAdminTransfer by the admin, then AcceptAdminTransferByVaa by a relayer on sv with a governance VAA.
#     No guardianGovernance signature.
# Usage: ntt_lock_unlock_gg.sh
# Precondition: ntt_governance.sh ran, custody-artifacts.json names nttCustody.
# Output: the "lockUnlockGg" entry of $LOCALNET_STATE_DIR/ntt-contracts.json.
set -euo pipefail
# shellcheck source=ntt_lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/ntt_lib.sh"

readonly PEER_CHAIN_ID=2
readonly PEER_MANAGER_ADDRESS="000000000000000000000000e8e8e8e8e8e8e8e8e8e8e8e8e8e8e8e8e8e8e8e8"
readonly PEER_TRANSCEIVER_ADDRESS="000000000000000000000000d9d9d9d9d9d9d9d9d9d9d9d9d9d9d9d9d9d9d9d9"
readonly AMULET_DECIMALS=10
readonly PROVIDER_VALIDATOR="app-provider"
readonly GG_ADMIN_HANDOFF="${NTT_GG_ADMIN_HANDOFF:-transfer-admin}"
case "$GG_ADMIN_HANDOFF" in
  transfer-admin | vaa) ;;
  *) fail "NTT_GG_ADMIN_HANDOFF is '$GG_ADMIN_HANDOFF', expected transfer-admin or vaa" ;;
esac

[[ -n "$NTT_CUSTODY_PARTY" ]] || fail "ntt $NTT_VERSION has no nttCustody"
run_label="$(date +%s)"
gg_only="$(jq -n --arg gg "$GG_PARTY" '[$gg]')"
dso="$(dso_party)"

echo "== 1. Amulet TransferPreapproval of nttCustody"
custody_preapproval_cid="$(request_amulet_transfer_preapproval "$PROVIDER_VALIDATOR" "$NTT_CUSTODY_PARTY" ntt-custody \
  "ntt-custody-preapproval-proposal-$run_label")"
echo "nttCustody TransferPreapproval ${custody_preapproval_cid:0:16}"

echo "== 2. RegisterManager (LockUnlock) by an external registering admin; the admin pays both onboarding fees"
admin_json="$(allocate_external_party app-provider "NttLockUnlockGgRegistrar-$run_label" "$NTT_KEY_DIR/lock-unlock-gg-registrar-$run_label")"
admin_party="$(jq -r .partyId <<<"$admin_json")"
admin_signers="$(external_party_signers_json "$admin_party" "$(jq -r .keyFile <<<"$admin_json")" "$(jq -r .fingerprint <<<"$admin_json")")"
admin_only="$(jq -n --arg admin "$admin_party" '[$admin]')"
emitter_fee="$(amulet_fee_allocation app-provider "$admin_party" "$admin_signers" "$(registration_fee_units)" \
  "ntt-lock-unlock-gg-emitter-fee-$run_label")"
claim_fee="$(amulet_fee_allocation app-provider "$admin_party" "$admin_signers" "$(claim_fee_units)" \
  "ntt-lock-unlock-gg-claim-fee-$run_label")"
transfer_factory_cid="$(amulet_transfer_factory "$NTT_CUSTODY_PARTY" "$NTT_CUSTODY_PARTY" "1.0" '[]' | jq -er .factoryId)"
governance_cid="$(current_ntt_governance)"
emitter_registry_cid="$(current_emitter_registry)"
replay_root_registry_cid="$(core_contract_id replayRootRegistry)"
core_state_cid="$(core_contract_id coreState)"
amulet_instrument="$(jq -n --arg dso "$dso" '{admin: $dso, id: "Amulet"}')"
claimed_roots_node_cid="$(registration_claimed_roots_node LockUnlock "$amulet_instrument" "$admin_party")"
register_transaction="$(submit_interactive "ntt-register-lock-unlock-gg-$run_label" "$admin_only" \
  "$(exercise_command "$NTT_GOVERNANCE_TEMPLATE" "$governance_cid" RegisterManager "$(jq -n \
    --arg admin "$admin_party" --arg emitterRegistry "$emitter_registry_cid" --arg replayRootRegistry "$replay_root_registry_cid" \
    --arg claimedRootsNode "$claimed_roots_node_cid" \
    --argjson instrument "$amulet_instrument" --arg factory "$transfer_factory_cid" --arg coreState "$core_state_cid" \
    --arg decimals "$AMULET_DECIMALS" --argjson emitterFee "$(jq -c .feeAllocation <<<"$emitter_fee")" \
    --argjson claimFee "$(jq -c .feeAllocation <<<"$claim_fee")" '{
      admin: $admin, chainId: "75", emitterRegistryCid: $emitterRegistry, replayRootRegistryCid: $replayRootRegistry,
      claimedRootsNodeCid: $claimedRootsNode,
      instrumentId: $instrument, instrumentNonce: "0", tokenConfig: "LockUnlock", tokenDecimals: $decimals,
      factory: {tag: "TransferFactoryCid", value: $factory}, coreStateCid: $coreState, consistencyLevel: "0",
      emitterFeeAllocation: $emitterFee, claimFeeAllocation: $claimFee, feeAllocation: null}')")" \
  "$admin_signers" \
  "$(merged_disclosures "$(json_array \
    "$(gg_disclosure :Wormhole.Ntt.Governance:NttGovernance "$governance_cid")" \
    "$(gg_disclosure :Wormhole.Core.State:EmitterRegistry "$emitter_registry_cid")" \
    "$(gg_disclosure :Wormhole.Core.State:ReplayRootRegistry "$replay_root_registry_cid")" \
    "$(gg_disclosure "$GUARDIAN_GOVERNANCE_REPLAY_NODE_TEMPLATE_SUFFIX" "$claimed_roots_node_cid")" \
    "$(gg_disclosure :Wormhole.Core.State:CoreState "$core_state_cid")")" \
    "$(jq -c .disclosures <<<"$emitter_fee")" "$(jq -c .disclosures <<<"$claim_fee")")")"
register_result="$(exercise_result "$register_transaction" :Wormhole.Ntt.Governance:NttGovernance RegisterManager)"
registered_manager_cid="$(jq -er ._2 <<<"$register_result")"
registered_ledger_cid="$(jq -er ._4 <<<"$register_result")"
registered_manager_json="$(created_contract_argument "$register_transaction" ":Wormhole.Ntt.Manager:NttManager")"
[[ "$(jq -r .admin <<<"$registered_manager_json")" == "$admin_party" ]] \
  || fail "the registered manager admin is not the registering admin"
registered_config_epoch="$(jq -er .configEpoch <<<"$registered_manager_json")"

if [[ "$GG_ADMIN_HANDOFF" == transfer-admin ]]; then
  echo "== 2a. TransferAdmin to guardianGovernance: registering admin + guardianGovernance ${NTT_GG_SIGNING_OWNERS[*]}"
  transfer_admin_transaction="$(submit_guardian_ceremony "ntt-lock-unlock-gg-transfer-admin-$run_label" \
    "$(jq -n --arg admin "$admin_party" --arg gg "$GG_PARTY" '[$admin, $gg]')" \
    "$(exercise_command "$NTT_MANAGER_TEMPLATE" "$registered_manager_cid" TransferAdmin "$(jq -n --arg gg "$GG_PARTY" \
      --arg ledger "$registered_ledger_cid" --arg factory "$transfer_factory_cid" --argjson extraArgs "$EMPTY_EXTRA_ARGS" '{
        newAdmin: $gg, ledgerCid: $ledger, vettedFactory: {tag: "TransferFactoryCid", value: $factory}, extraArgs: $extraArgs}')")" \
    "$(jq -s 'add' <(echo "$admin_signers") <(gg_ceremony_signers_json))" \
    "$(json_array "$(gg_disclosure :Wormhole.Ntt.Manager:NttManager "$registered_manager_cid")" \
      "$(gg_disclosure :Wormhole.Ntt.Ledger:LockedLedger "$registered_ledger_cid")")")"
  handoff_choice=TransferAdmin
else
  echo "== 2a. ProposeAdminTransfer to guardianGovernance by the registering admin"
  propose_transaction="$(submit_interactive "ntt-lock-unlock-gg-propose-admin-$run_label" "$admin_only" \
    "$(exercise_command "$NTT_MANAGER_TEMPLATE" "$registered_manager_cid" ProposeAdminTransfer \
      "$(jq -n --arg gg "$GG_PARTY" '{newAdmin: $gg}')")" \
    "$admin_signers" "$(json_array "$(gg_disclosure :Wormhole.Ntt.Manager:NttManager "$registered_manager_cid")")")"
  proposed_manager_cid="$(exercise_result "$propose_transaction" :Wormhole.Ntt.Manager:NttManager ProposeAdminTransfer | jq -er .)"
  proposed_manager_json="$(created_contract_argument "$propose_transaction" ":Wormhole.Ntt.Manager:NttManager")"
  [[ "$(jq -r .pendingAdmin <<<"$proposed_manager_json")" == "$GG_PARTY" ]] \
    || fail "the proposed manager pendingAdmin is not guardianGovernance"
  [[ "$(jq -r .configEpoch <<<"$proposed_manager_json")" == "$registered_config_epoch" ]] \
    || fail "the proposed manager configEpoch is not the registered configEpoch $registered_config_epoch"
  echo "pendingAdmin guardianGovernance on manager ${proposed_manager_cid:0:16} configEpoch $registered_config_epoch"

  echo "== 2b. AcceptAdminTransferByVaa by a relayer on sv: a VAA of a different configEpoch is rejected"
  relayer_party="$(allocate_local_party sv "NttAdminRelayer-$run_label")"
  relayer_only="$(jq -n --arg relayer "$relayer_party" '[$relayer]')"
  registered_manager_address="$(byte_variant_hex NttManagerAddress "$(jq -c .managerAddress <<<"$registered_manager_json")")"
  registered_namespace="$(jq -er .namespace <<<"$registered_manager_json")"
  # accept_admin_vaa <sequence> <config-epoch>
  accept_admin_vaa() {
    generate_vaa -kind ntt-accept-admin -signing-set-index "$NTT_GUARDIAN_SET_INDEX" \
      -signing-key-indices "$NTT_GUARDIAN_KEY_INDICES" -sequence "$1" \
      -manager-address "$registered_manager_address" -config-epoch "$2"
  }
  # accept_admin_command <vaa-json> <replay-node-cid>
  accept_admin_command() {
    exercise_command "$NTT_MANAGER_TEMPLATE" "$proposed_manager_cid" AcceptAdminTransferByVaa "$(jq -n \
      --arg relayer "$relayer_party" --arg coreState "$core_state_cid" --arg replayNode "$2" \
      --arg vaa "$(jq -r .vaaHex <<<"$1")" --arg ledger "$registered_ledger_cid" --argjson extraArgs "$EMPTY_EXTRA_ARGS" '{
        executor: $relayer, coreStateCid: $coreState, replayNodeCid: $replayNode,
        vaaBytes: {tag: "EncodedVaa", value: $vaa}, ledgerCid: $ledger, extraArgs: $extraArgs}')"
  }
  # accept_admin_disclosures <replay-node-cid>
  accept_admin_disclosures() {
    json_array "$(gg_disclosure :Wormhole.Ntt.Manager:NttManager "$proposed_manager_cid")" \
      "$(gg_disclosure :Wormhole.Core.State:CoreState "$core_state_cid")" \
      "$(gg_disclosure "$GUARDIAN_GOVERNANCE_REPLAY_NODE_TEMPLATE_SUFFIX" "$1")" \
      "$(gg_disclosure :Wormhole.Ntt.Ledger:LockedLedger "$registered_ledger_cid")"
  }
  stale_epoch_vaa="$(accept_admin_vaa "$((run_label + 1))" "$((registered_config_epoch + 1))")"
  replay_node_cid="$(covering_guardian_governance_replay_node "$registered_namespace" "$(jq -r .digestHex <<<"$stale_epoch_vaa")")"
  submit_local_expect_rejection sv "ntt-lock-unlock-gg-accept-admin-stale-epoch-$run_label" "$relayer_only" \
    "$(accept_admin_command "$stale_epoch_vaa" "$replay_node_cid")" "$(accept_admin_disclosures "$replay_node_cid")" \
    "ntt governance: wrong config epoch"

  echo "== 2c. AcceptAdminTransferByVaa by a relayer on sv with a VAA of configEpoch $registered_config_epoch"
  accept_admin_vaa_json="$(accept_admin_vaa "$run_label" "$registered_config_epoch")"
  replay_node_cid="$(covering_guardian_governance_replay_node "$registered_namespace" "$(jq -r .digestHex <<<"$accept_admin_vaa_json")")"
  transfer_admin_transaction="$(submit_local sv "ntt-lock-unlock-gg-accept-admin-$run_label" "$relayer_only" \
    "$(accept_admin_command "$accept_admin_vaa_json" "$replay_node_cid")" "$(accept_admin_disclosures "$replay_node_cid")")"
  jq -e --argjson relayers "$relayer_only" '[.events[] | .ExercisedEvent? // empty
      | select(.choice == "AcceptAdminTransferByVaa") | .actingParties] == [$relayers]' <<<"$transfer_admin_transaction" > /dev/null \
    || fail "AcceptAdminTransferByVaa acting parties are not exactly the relayer"
  handoff_choice=AcceptAdminTransferByVaa
fi
manager_cid="$(exercise_result "$transfer_admin_transaction" :Wormhole.Ntt.Manager:NttManager "$handoff_choice" | jq -er ._1)"
manager_json="$(created_contract_argument "$transfer_admin_transaction" ":Wormhole.Ntt.Manager:NttManager")"
[[ "$(jq -r .configEpoch <<<"$manager_json")" == "$((registered_config_epoch + 1))" ]] \
  || fail "the manager configEpoch after $handoff_choice is not $((registered_config_epoch + 1))"
manager_address="$(byte_variant_hex NttManagerAddress "$(jq -c .managerAddress <<<"$manager_json")")"
emitter_id="$(jq -er .transceiverEmitterId <<<"$manager_json")"
[[ "$(jq -r .admin <<<"$manager_json")" == "$GG_PARTY" ]] || fail "manager admin is not guardianGovernance"
[[ "$(jq -r .reserveCustodian <<<"$manager_json")" == "$NTT_CUSTODY_PARTY" ]] || fail "manager reserveCustodian is not nttCustody"
echo "manager ${manager_cid:0:16} address $manager_address emitterId $emitter_id reserveCustodian nttCustody"

echo "== 3. SetPeer chain $PEER_CHAIN_ID (guardianGovernance)"
emitter_cid="$(current_emitter "$emitter_id" | jq -er .contractId)"
set_peer_transaction="$(submit_guardian_ceremony "ntt-lock-unlock-gg-set-peer-$run_label" "$gg_only" \
  "$(exercise_command "$NTT_MANAGER_TEMPLATE" "$manager_cid" SetPeer "$(jq -n --arg chain "$PEER_CHAIN_ID" \
    --argjson manager "$(byte_variant_json NttManagerAddress "$PEER_MANAGER_ADDRESS")" \
    --argjson transceiver "$(byte_variant_json EmitterAddress "$PEER_TRANSCEIVER_ADDRESS")" --arg emitter "$emitter_cid" \
    --arg coreState "$core_state_cid" --arg gg "$GG_PARTY" '{
      chainId: $chain, peer: {managerAddress: $manager, transceiverAddress: $transceiver, decimals: "8"},
      transceiverEmitterCid: $emitter, coreStateCid: $coreState, consistencyLevel: "0", payer: $gg, feeAllocation: null}')")" \
  "$(gg_ceremony_signers_json)" \
  "$(json_array "$(gg_disclosure :Wormhole.Core.State:Emitter "$emitter_cid")" \
    "$(gg_disclosure :Wormhole.Core.State:CoreState "$core_state_cid")")")"
manager_cid="$(exercise_result "$set_peer_transaction" :Wormhole.Ntt.Manager:NttManager SetPeer | jq -er ._1)"

record_ntt_json lockUnlockGg "$(jq -nc --arg manager "$manager_cid" --arg managerAddress "$manager_address" \
  --arg emitterId "$emitter_id" --arg custody "$NTT_CUSTODY_PARTY" --argjson peerChainId "$PEER_CHAIN_ID" \
  --arg peerManager "$PEER_MANAGER_ADDRESS" --arg peerTransceiver "$PEER_TRANSCEIVER_ADDRESS" '{
    managerCid: $manager, managerAddress: $managerAddress, emitterId: $emitterId, reserveCustodian: $custody,
    peerChainId: $peerChainId, peerManagerAddress: $peerManager, peerTransceiverAddress: $peerTransceiver}')"
echo "lock/unlock deployment with admin guardianGovernance recorded in $NTT_CONTRACTS"
