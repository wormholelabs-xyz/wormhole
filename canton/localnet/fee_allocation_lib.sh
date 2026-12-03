# Core fee allocations in Canton Coin (Amulet) for the LocalNet scripts. gg_lib.sh sources this file; do not run it.
# A payer allocates the fee to the CoreState feeRecipient through the Scan token-standard registry. The core charge
# executes the allocation (Wormhole.Core.Fees.chargeFee). Needs gg_lib.sh and gg_offline_lib.sh.
# shellcheck shell=bash

SCAN_URL="${SCAN_URL:-http://localhost:4000}"
SCAN_HOST_HEADER="Host: scan.localhost"
readonly ALLOCATION_FACTORY_INTERFACE="#splice-api-token-allocation-instruction-v1:Splice.Api.Token.AllocationInstructionV1:AllocationFactory"
readonly AMULET_RULES_TEMPLATE="#splice-amulet:Splice.AmuletRules:AmuletRules"
# A fee payer whose Amulets sum below the fee taps this amount (AmuletRules_DevNet_Tap; LocalNet is a DevNet).
readonly FEE_PAYER_TAP_AMOUNT="1.0"
readonly FEE_PAYER_HOLDINGS_MAX_POLLS=30
readonly FEE_PAYER_HOLDINGS_POLL_SECONDS=2
# A wallet user's Amulets can merge between the read and the AllocationFactory_Allocate submission.
readonly FEE_ALLOCATION_MAX_ATTEMPTS=3
# Scan serves the execute-transfer context of an allocation after it ingests the allocation.
readonly EXECUTE_TRANSFER_CONTEXT_MAX_POLLS=30
readonly EXECUTE_TRANSFER_CONTEXT_POLL_SECONDS=2

dso_party() {
  curl_bounded -sSf -H "$SCAN_HOST_HEADER" "$SCAN_URL/api/scan/v0/dso-party-id" | jq -er .dso_party_id
}

# scan_post <path> <body-json>: POST to the Scan API of LocalNet.
scan_post() {
  curl_bounded -sSf -X POST -H "$SCAN_HOST_HEADER" -H 'Content-Type: application/json' "$SCAN_URL$1" -d "$2"
}

# amulet_holdings <validator> <party>: [{contractId, amount}] of the party's unlocked Amulets.
amulet_holdings() {
  active_contracts "$1" "$2" ":Splice.Amulet:Amulet" \
    | jq -c --arg owner "$2" '[.[] | select(.createArgument.owner == $owner)
        | {contractId, amount: .createArgument.amount.initialAmount}]'
}

# submit_as_fee_payer <validator> <payer> <payer-signers-json or ""> <command-id> <command-json> <disclosures-json>
# With no signers, the payer is a local party of <validator>. With signers, it is an external party.
submit_as_fee_payer() {
  local payer_only
  payer_only="$(jq -cn --arg payer "$2" '[$payer]')"
  if [[ -z "$3" ]]; then
    submit_local "$1" "$4" "$payer_only" "$5" "$6"
  else
    submit_interactive "$4" "$payer_only" "$5" "$3" "$6"
  fi
}

# scan_contract_disclosure <contract-with-state-json>: a Scan ContractWithState as a DisclosedContract.
scan_contract_disclosure() {
  jq -ec '{templateId: .contract.template_id, contractId: .contract.contract_id,
    createdEventBlob: .contract.created_event_blob, synchronizerId: .domain_id}
    | if all(.[]; type == "string" and length > 0) then . else error("incomplete Scan contract \(.contractId)") end' <<<"$1"
}

# fee_payer_needs_tap_on <validator> <payer> <fee-units>: true when the payer's Amulets on <validator> sum below the fee.
fee_payer_needs_tap_on() {
  local holdings
  holdings="$(amulet_holdings "$1" "$2")" || return 1
  fee_payer_needs_tap "$holdings" "$3"
}

# fund_fee_payer <validator> <payer> <payer-signers-json or ""> <fee-units> <command-id>: AmuletRules_DevNet_Tap of
# FEE_PAYER_TAP_AMOUNT when the payer's Amulets on <validator> sum below the fee, then waits until they cover it.
fund_fee_payer() {
  local validator_name="$1" payer="$2" payer_signers="$3" fee_units="$4" command_id="$5"
  local amulet_rules open_round now_text poll needs_tap
  needs_tap="$(fee_payer_needs_tap_on "$validator_name" "$payer" "$fee_units")" || return 1
  [[ "$needs_tap" == true ]] || return 0
  check_scan_url_is_localnet "$SCAN_URL" || return 1
  amulet_rules="$(scan_post /api/scan/v0/amulet-rules '{}' | jq -ec .amulet_rules_update)" || return 1
  now_text="$(date -u +%Y-%m-%dT%H:%M:%S)"
  open_round="$(scan_post /api/scan/v0/open-and-issuing-mining-rounds \
    '{"cached_open_mining_round_contract_ids": [], "cached_issuing_round_contract_ids": []}' \
    | jq -ec --arg now "$now_text" '[.open_mining_rounds[] | select(.contract.payload.opensAt[0:19] <= $now)]
        | if length > 0 then max_by(.contract.payload.round.number | tonumber) else error("no open mining round is open") end')" \
    || return 1
  submit_as_fee_payer "$validator_name" "$payer" "$payer_signers" "$command_id-tap" \
    "$(exercise_command "$AMULET_RULES_TEMPLATE" "$(jq -er .contract.contract_id <<<"$amulet_rules")" AmuletRules_DevNet_Tap \
      "$(jq -cn --arg payer "$payer" --arg amount "$FEE_PAYER_TAP_AMOUNT" --arg round "$(jq -er .contract.contract_id <<<"$open_round")" \
        '{receiver: $payer, amount: $amount, openRound: $round}')")" \
    "$(printf '%s\n' "$(scan_contract_disclosure "$amulet_rules")" "$(scan_contract_disclosure "$open_round")" | jq -sc .)" \
    > /dev/null || return 1
  for ((poll = 1; poll <= FEE_PAYER_HOLDINGS_MAX_POLLS; poll++)); do
    needs_tap="$(fee_payer_needs_tap_on "$validator_name" "$payer" "$fee_units")" || return 1
    [[ "$needs_tap" == true ]] || return 0
    sleep "$FEE_PAYER_HOLDINGS_POLL_SECONDS"
  done
  echo "fund_fee_payer: the Amulets of $payer on $validator_name do not cover $fee_units fee units after the tap" >&2
  return 1
}

# allocate_fee <validator> <payer> <payer-signers-json or ""> <fee-instrument-json> <fee-recipient> <fee-units>
# <command-id>: AllocationFactory_Allocate of the payer's Amulets on <validator>. Prints the allocation contract id.
allocate_fee() {
  local validator_name="$1" payer="$2" payer_signers="$3" fee_instrument="$4" fee_recipient="$5" fee_units="$6"
  local command_id="$7" attempt input_holding_cids choice_arguments factory_context holding_disclosures input_cid
  local allocate_transaction=""
  for ((attempt = 1; attempt <= FEE_ALLOCATION_MAX_ATTEMPTS; attempt++)); do
    input_holding_cids="$(amulet_holdings "$validator_name" "$payer" | jq -c '[.[].contractId]')" || return 1
    choice_arguments="$(fee_allocation_factory_choice_arguments "$fee_instrument" "$payer" "$fee_recipient" "$fee_units" \
      "$input_holding_cids" "$(date +%s)" "$command_id")" || return 1
    factory_context="$(scan_post /registry/allocation-instruction/v1/allocation-factory \
      "$(jq -cn --argjson arguments "$choice_arguments" '{choiceArguments: $arguments, excludeDebugFields: true}')")" || return 1
    holding_disclosures="[]"
    while read -r input_cid; do
      holding_disclosures="$(jq -c --argjson disclosure \
        "$(disclosed_contract "$validator_name" "$payer" :Splice.Amulet:Amulet "$input_cid")" '. + [$disclosure]' <<<"$holding_disclosures")" \
        || continue 2
    done < <(jq -r '.[]' <<<"$input_holding_cids")
    if allocate_transaction="$(submit_as_fee_payer "$validator_name" "$payer" "$payer_signers" "$command_id-allocate-$attempt" \
        "$(exercise_command "$ALLOCATION_FACTORY_INTERFACE" "$(jq -er .factoryId <<<"$factory_context")" AllocationFactory_Allocate \
          "$(jq -c --argjson extraArgs "$(registry_extra_args "$factory_context")" '.extraArgs = $extraArgs' <<<"$choice_arguments")")" \
        "$(merged_disclosures "$(registry_disclosures "$factory_context")" "$holding_disclosures")")"; then
      break
    fi
    allocate_transaction=""
    echo "AllocationFactory_Allocate attempt $attempt of $FEE_ALLOCATION_MAX_ATTEMPTS for $payer failed" >&2
  done
  [[ -n "$allocate_transaction" ]] || return 1
  completed_allocation_cid "$(jq -ec '[.events[] | .ExercisedEvent? // empty | select(.choice == "AllocationFactory_Allocate")
      | .exerciseResult] | if length == 1 then .[0] else error("expected one AllocationFactory_Allocate exercise, found \(length)") end' \
    <<<"$allocate_transaction")"
}

# amulet_fee_allocation <validator> <payer> <payer-signers-json or ""> <fee-units> <command-id>: a fee allocation of
# the payer to the current CoreState feeRecipient. Prints {feeAllocation, disclosures}: the core feeAllocation argument
# and the disclosures that its charge needs. The payer must not be guardianGovernance (chargeFee).
amulet_fee_allocation() {
  local validator_name="$1" payer="$2" payer_signers="$3" fee_units="$4" command_id="$5"
  local core_state fee_instrument fee_recipient allocation_cid execute_transfer_context="" poll
  check_parties_differ "fee payer" "$payer" guardianGovernance "$GG_PARTY" || return 1
  core_state="$(active_contracts "$SUBMITTING_VALIDATOR" "$GG_PARTY" :Wormhole.Core.State:CoreState \
    | jq -ec --arg gg "$GG_PARTY" '[.[] | select(.createArgument.guardianGovernance == $gg)]
        | if length == 1 then .[0].createArgument else error("expected one CoreState of guardianGovernance, found \(length)") end')" \
    || return 1
  fee_instrument="$(jq -c .feeInstrument <<<"$core_state")"
  fee_recipient="$(jq -er .feeRecipient <<<"$core_state")"
  if [[ "$fee_instrument" != "$(jq -cn --arg dso "$(dso_party)" '{admin: $dso, id: "Amulet"}')" ]]; then
    echo "amulet_fee_allocation: the CoreState fee instrument is $fee_instrument, not the DSO Amulet" >&2
    return 1
  fi
  fund_fee_payer "$validator_name" "$payer" "$payer_signers" "$fee_units" "$command_id" || return 1
  allocation_cid="$(allocate_fee "$validator_name" "$payer" "$payer_signers" "$fee_instrument" "$fee_recipient" \
    "$fee_units" "$command_id")" || return 1
  for ((poll = 1; poll <= EXECUTE_TRANSFER_CONTEXT_MAX_POLLS; poll++)); do
    execute_transfer_context="$(scan_post "/registry/allocations/v1/$allocation_cid/choice-contexts/execute-transfer" \
      '{"excludeDebugFields": true}' 2> /dev/null)" && break
    execute_transfer_context=""
    sleep "$EXECUTE_TRANSFER_CONTEXT_POLL_SECONDS"
  done
  if [[ -z "$execute_transfer_context" ]]; then
    echo "amulet_fee_allocation: Scan serves no execute-transfer context of $allocation_cid" >&2
    return 1
  fi
  jq -cn --argjson feeAllocation "$(fee_allocation_argument "$allocation_cid" "$execute_transfer_context")" \
    --argjson disclosures "$(registry_disclosures "$execute_transfer_context")" \
    '{feeAllocation: $feeAllocation, disclosures: $disclosures}'
}

# registration_fee_units / claim_fee_units: the current fees of the guardianGovernance registries.
registration_fee_units() {
  active_contracts "$SUBMITTING_VALIDATOR" "$GG_PARTY" :Wormhole.Core.State:EmitterRegistry \
    | jq -er --arg gg "$GG_PARTY" '[.[] | select(.createArgument.guardianGovernance == $gg)]
        | if length == 1 then .[0].createArgument.registrationFee else error("expected one EmitterRegistry, found \(length)") end'
}

claim_fee_units() {
  active_contracts "$SUBMITTING_VALIDATOR" "$GG_PARTY" :Wormhole.Core.State:ReplayRootRegistry \
    | jq -er --arg gg "$GG_PARTY" '[.[] | select(.createArgument.guardianGovernance == $gg)]
        | if length == 1 then .[0].createArgument.claimFee else error("expected one ReplayRootRegistry, found \(length)") end'
}
