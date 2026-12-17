#!/usr/bin/env bash
# Retire an Emitter with RetireEmitter (wormhole-core-bridge 0.14.0). A new local owner on sv registers an Emitter, publishes
# one message and retires the Emitter. A publish on the retired cid fails. A second registration of the same owner
# gets a new emitter id and a new address.
# The "== N." lines of the output name the steps. README.md "Emitter retirement" describes them.
# Usage: core_retire_emitter.sh
# Precondition: gg_genesis.sh ran. The owner pays the registration fee and, above fee 0, the message fee in Amulet.
set -euo pipefail
# shellcheck source=gg_lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/gg_lib.sh"
# shellcheck source=ntt_offline_lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/ntt_offline_lib.sh"

readonly RETIRE_VALIDATOR="sv"
readonly MESSAGE_PAYLOAD_HEX="72657469726520656d6974746572"
run_label="$(date +%s)"

owner_party="$(allocate_local_party "$RETIRE_VALIDATOR" "EmitterRetireOwner-$run_label")"
owner_only="$(json_array "\"$owner_party\"")"
echo "emitter owner $owner_party on $RETIRE_VALIDATOR"

# register_owner_emitter <command-id>: RegisterEmitter by the owner, who pays the registration fee. Prints the created
# Emitter event JSON.
register_owner_emitter() {
  local registration_fee registry_cid core_state_cid transaction
  registration_fee="$(amulet_fee_allocation "$RETIRE_VALIDATOR" "$owner_party" "" "$(registration_fee_units)" "$1-fee")" || return 1
  registry_cid="$(core_contract_id emitterRegistry)" || return 1
  core_state_cid="$(core_contract_id coreState)" || return 1
  transaction="$(submit_local "$RETIRE_VALIDATOR" "$1" "$owner_only" \
    "$(exercise_command "$EMITTER_REGISTRY_TEMPLATE" "$registry_cid" RegisterEmitter "$(jq -n --arg party "$owner_party" \
      --arg gg "$GG_PARTY" --arg coreState "$core_state_cid" --argjson feeAllocation "$(jq -c .feeAllocation <<<"$registration_fee")" \
      '{requester: $party, payer: $party, coreStateCid: $coreState, feeAllocation: $feeAllocation, expectedGuardianGovernance: $gg}')")" \
    "$(merged_disclosures "$(json_array "$(gg_disclosure :Wormhole.Core.State:EmitterRegistry "$registry_cid")" \
      "$(gg_disclosure :Wormhole.Core.State:CoreState "$core_state_cid")")" "$(jq -c .disclosures <<<"$registration_fee")")")" \
    || return 1
  jq -ec '[.events[] | .CreatedEvent? // empty | select(.templateId | endswith(":Wormhole.Core.State:Emitter"))]
    | if length == 1 then .[0] else error("expected one created Emitter, found \(length)") end' <<<"$transaction"
}

# publish_command_and_disclosures <emitter-cid> <command-id>: prints {command, disclosures} of one PublishMessage by the
# owner. Above fee 0 the owner allocates the message fee.
publish_command_and_disclosures() {
  local core_state_cid message_fee fee_allocation='null' fee_disclosures='[]' fee_allocation_output
  core_state_cid="$(core_contract_id coreState)" || return 1
  message_fee="$(active_contracts "$SUBMITTING_VALIDATOR" "$GG_PARTY" :Wormhole.Core.State:CoreState \
    | jq -er --arg cid "$core_state_cid" '.[] | select(.contractId == $cid) | .createArgument.messageFee')" || return 1
  if [[ "$message_fee" != "0" ]]; then
    fee_allocation_output="$(amulet_fee_allocation "$RETIRE_VALIDATOR" "$owner_party" "" "$message_fee" "$2-fee")" || return 1
    fee_allocation="$(jq -c .feeAllocation <<<"$fee_allocation_output")"
    fee_disclosures="$(jq -c .disclosures <<<"$fee_allocation_output")"
  fi
  jq -cn --argjson command "$(exercise_command "$EMITTER_TEMPLATE" "$1" PublishMessage "$(jq -n --arg party "$owner_party" \
      --arg coreState "$core_state_cid" --arg payload "$MESSAGE_PAYLOAD_HEX" --argjson feeAllocation "$fee_allocation" \
      '{nonce: "1", payload: {tag: "MessagePayload", value: $payload}, consistencyLevel: "0", coreStateCid: $coreState,
        payer: $party, feeAllocation: $feeAllocation}')")" \
    --argjson disclosures "$(merged_disclosures \
      "$(core_state_disclosures "$(gg_disclosure :Wormhole.Core.State:CoreState "$core_state_cid")" "$core_state_cid")" \
      "$fee_disclosures")" \
    '{command: $command, disclosures: $disclosures}'
}

# retire_command <emitter-cid> <emitter-address-hex>
retire_command() {
  exercise_command "$EMITTER_TEMPLATE" "$1" RetireEmitter \
    "$(jq -n --argjson address "$(byte_variant_json EmitterAddress "$2")" '{emitterAddressToRetire: $address}')"
}

echo "== 1. RegisterEmitter by the owner"
first_emitter="$(register_owner_emitter "retire-register-first-$run_label")"
first_emitter_id="$(jq -er .createArgument.emitterId <<<"$first_emitter")"
first_emitter_address="$(byte_variant_hex EmitterAddress "$(jq -c .createArgument.emitterAddress <<<"$first_emitter")")"
echo "Emitter $first_emitter_id address $first_emitter_address"

echo "== 2. PublishMessage on the Emitter"
publish_request="$(publish_command_and_disclosures "$(jq -r .contractId <<<"$first_emitter")" "retire-publish-$run_label")"
publish_transaction="$(submit_local "$RETIRE_VALIDATOR" "retire-publish-$run_label" "$owner_only" \
  "$(jq -c .command <<<"$publish_request")" "$(jq -c .disclosures <<<"$publish_request")")"
published_emitter_cid="$(created_contract_id "$publish_transaction" ":Wormhole.Core.State:Emitter")"
echo "published sequence $(exercise_result "$publish_transaction" :Wormhole.Core.State:Emitter PublishMessage | jq -r ._2.sequence)"

echo "== 3. RetireEmitter with another address is rejected"
submit_local_expect_rejection "$RETIRE_VALIDATOR" "retire-wrong-address-$run_label" "$owner_only" \
  "$(retire_command "$published_emitter_cid" "$(printf '0%.0s' {1..64})")" '[]' "RetireEmitter address mismatch"

echo "== 4. RetireEmitter by the owner"
retire_transaction="$(submit_local "$RETIRE_VALIDATOR" "retire-emitter-$run_label" "$owner_only" \
  "$(retire_command "$published_emitter_cid" "$first_emitter_address")")"
check_emitter_retired_in "$retire_transaction" "$published_emitter_cid" || fail "RetireEmitter did not retire $published_emitter_cid"
active_with_retired_address="$(active_contracts "$RETIRE_VALIDATOR" "$owner_party" :Wormhole.Core.State:Emitter \
  | jq -c --arg address "$first_emitter_address" '[.[] | select(.createArgument.emitterAddress.value == $address) | .contractId]')"
[[ "$active_with_retired_address" == "[]" ]] || fail "an active Emitter has the retired address: $active_with_retired_address"
echo "Emitter $first_emitter_id retired"

echo "== 5. PublishMessage on the retired cid is rejected"
publish_request="$(publish_command_and_disclosures "$published_emitter_cid" "retire-publish-retired-$run_label")"
submit_local_expect_rejection "$RETIRE_VALIDATOR" "retire-publish-retired-$run_label" "$owner_only" \
  "$(jq -c .command <<<"$publish_request")" "$(jq -c .disclosures <<<"$publish_request")" "CONTRACT_NOT_FOUND"

echo "== 6. A second RegisterEmitter of the same owner gets a new emitter id and address"
second_emitter="$(register_owner_emitter "retire-register-second-$run_label")"
second_emitter_id="$(jq -er .createArgument.emitterId <<<"$second_emitter")"
second_emitter_address="$(byte_variant_hex EmitterAddress "$(jq -c .createArgument.emitterAddress <<<"$second_emitter")")"
(( 10#$second_emitter_id > 10#$first_emitter_id )) || fail "emitter id $second_emitter_id is not above the retired id $first_emitter_id"
[[ "$second_emitter_address" != "$first_emitter_address" ]] || fail "the new Emitter has the retired address"
echo "Emitter $second_emitter_id address $second_emitter_address"
echo "emitter retirement passed"
