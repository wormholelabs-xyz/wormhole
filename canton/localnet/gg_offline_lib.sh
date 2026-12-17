# Argument builders of the gg_*.sh scripts that read only their arguments. gg_lib.sh and test/gg_offline_lib_test.sh
# source this file; do not run it. Needs bash and jq.
# shellcheck shell=bash

readonly CORE_STATE_TEMPLATE="#wormhole-core-bridge:Wormhole.Core.State:CoreState"
# shellcheck disable=SC2034 # used by the scripts that source this file
readonly EMITTER_REGISTRY_TEMPLATE="#wormhole-core-bridge:Wormhole.Core.State:EmitterRegistry"
# shellcheck disable=SC2034
readonly REPLAY_ROOT_REGISTRY_TEMPLATE="#wormhole-core-bridge:Wormhole.Core.State:ReplayRootRegistry"
# shellcheck disable=SC2034
readonly EMITTER_TEMPLATE="#wormhole-core-bridge:Wormhole.Core.State:Emitter"
# shellcheck disable=SC2034
readonly GENESIS_OFFER_TEMPLATE="#wormhole-core-genesis:Wormhole.Genesis:WormholeGenesisOffer"
# Governance emitter of the devnet guardian set (sdk/vaa GovernanceChain and GovernanceEmitter).
readonly GOVERNANCE_CHAIN_ID="1"
readonly GOVERNANCE_CONTRACT="0000000000000000000000000000000000000000000000000000000000000004"
readonly MAX_GUARDIAN_SET_INDEX=4294967295
# Registration and replay root claim fee of a LocalNet genesis, in 10^-10 fee instrument units: the core floor
# (minimumRegistrationFee, minimumClaimFee).
readonly LOCALNET_ONBOARDING_FEE_UNITS="1"
# Core maxOnboardingFee, in 10^-10 fee instrument units.
readonly MAX_ONBOARDING_FEE_UNITS=10000000000000000
# Daml Decimal has 10 fraction digits; a fee unit is the last one.
readonly FEE_DECIMAL_FRACTION_DIGITS=10
# Fee allocations must settle within these windows after their requestedAt.
readonly FEE_ALLOCATION_ALLOCATE_WINDOW_SECONDS=3600
readonly FEE_ALLOCATION_SETTLE_WINDOW_SECONDS=7200
# Integrator replay tries (consumer /= guardianGovernance).
# shellcheck disable=SC2034
readonly REPLAY_NODE_TEMPLATE_SUFFIX=":Wormhole.Core.Replay:ReplayNode"
# The claimed-roots tree, the core and NTT governance tries and the NTT manager tries (wormhole-core-bridge 0.15.0).
# shellcheck disable=SC2034
readonly GUARDIAN_GOVERNANCE_REPLAY_NODE_TEMPLATE_SUFFIX=":Wormhole.Core.Replay:GuardianGovernanceReplayNode"
# Wormhole.Core.Replay.claimedRootsNamespace: the namespace of the gg claimed-roots tree.
# shellcheck disable=SC2034 # used by the scripts that source this file
readonly CLAIMED_ROOTS_NAMESPACE="wormhole-core:replay-roots"
# Wormhole.Core.Replay.coreGovernanceReplayNamespace: the trie that SubmitGovernanceVAA consumes in.
readonly CORE_GOVERNANCE_REPLAY_NAMESPACE="wormhole-core:governance"

# check_party_id <label> <party-id>: <hint>::1220<64 lowercase hex>.
check_party_id() {
  if [[ ! "$2" =~ ^[A-Za-z][A-Za-z0-9_-]*::1220[0-9a-f]{64}$ ]]; then
    echo "$1 is not <hint>::1220<64 hex>: '$2'" >&2
    return 1
  fi
}

# check_parties_differ <label> <party-id> <label> <party-id>
check_parties_differ() {
  if [[ "$2" == "$4" ]]; then
    echo "$1 is $3: $2" >&2
    return 1
  fi
}

# create_command <template-id> <create-arguments-json>
create_command() {
  jq -cn --arg templateId "$1" --argjson createArguments "$2" \
    '{CreateCommand: {templateId: $templateId, createArguments: $createArguments}}'
}

exercise_command() {
  jq -cn --arg templateId "$1" --arg contractId "$2" --arg choice "$3" --argjson choiceArgument "$4" \
    '{ExerciseCommand: {templateId: $templateId, contractId: $contractId, choice: $choice, choiceArgument: $choiceArgument}}'
}

# first_genesis_parameters <guardian-governance> <fee-custody> <ntt-custody> <onboarding-fee-admin>
# <fee-instrument-admin> <fee-instrument-id> <guardian-set-index> <guardians: address:public-key, comma-separated>
# Genesis requires each guardian public key. The core checks that each key derives its address.
# The GenesisParameters JSON (wormhole-core-genesis 0.6.0 and later) of a first genesis: message fee 0, onboarding fees at the core
# floor of 1, id floors 0. The JSON API returns a None field as null when a later field follows it:
# messageFeeGovernanceTimestampSeconds is null.
first_genesis_parameters() {
  if [[ $# -ne 8 ]]; then
    echo "usage: first_genesis_parameters <gg> <fee-custody> <ntt-custody> <onboarding-fee-admin> <fee-instrument-admin> <fee-instrument-id> <guardian-set-index> <guardians>" >&2
    return 2
  fi
  local gg="$1" fee_custody="$2" ntt_custody="$3" fee_admin="$4" instrument_admin="$5" instrument_id="$6"
  local guardian_set_index="$7" guardians_text="$8" guardian guardian_address guardian_public_key
  local -a guardians guardian_addresses guardian_public_keys
  check_party_id guardianGovernance "$gg" || return 1
  check_party_id feeCustody "$fee_custody" || return 1
  check_party_id nttCustody "$ntt_custody" || return 1
  check_party_id onboardingFeeAdmin "$fee_admin" || return 1
  check_party_id "fee instrument admin" "$instrument_admin" || return 1
  check_parties_differ feeCustody "$fee_custody" guardianGovernance "$gg" || return 1
  check_parties_differ nttCustody "$ntt_custody" guardianGovernance "$gg" || return 1
  check_parties_differ feeCustody "$fee_custody" nttCustody "$ntt_custody" || return 1
  check_parties_differ "fee instrument admin" "$instrument_admin" guardianGovernance "$gg" || return 1
  check_parties_differ "fee instrument admin" "$instrument_admin" feeCustody "$fee_custody" || return 1
  if [[ ! "$instrument_id" =~ ^[A-Za-z0-9_-]+$ ]]; then
    echo "fee instrument id has characters outside [A-Za-z0-9_-]: '$instrument_id'" >&2
    return 1
  fi
  if [[ ! "$guardian_set_index" =~ ^(0|[1-9][0-9]{0,9})$ ]] || (( guardian_set_index > MAX_GUARDIAN_SET_INDEX )); then
    echo "guardian set index is not 0 to $MAX_GUARDIAN_SET_INDEX: '$guardian_set_index'" >&2
    return 1
  fi
  IFS=, read -r -a guardians <<<"$guardians_text"
  if [[ ${#guardians[@]} -eq 0 ]]; then
    echo "no guardian" >&2
    return 1
  fi
  for guardian in "${guardians[@]}"; do
    if [[ "$guardian" != *:* ]]; then
      echo "guardian $guardian has no public key" >&2
      return 1
    fi
    guardian_addresses+=("${guardian%%:*}")
    guardian_public_keys+=("${guardian#*:}")
  done
  for guardian_public_key in "${guardian_public_keys[@]}"; do
    if [[ ! "$guardian_public_key" =~ ^04[0-9a-f]{128}$ ]]; then
      echo "guardian public key is not 04 and 64 bytes of lowercase hex: '$guardian_public_key'" >&2
      return 1
    fi
  done
  if [[ "$(printf '%s\n' "${guardian_public_keys[@]}" | sort -u | wc -l | tr -d ' ')" != "${#guardian_public_keys[@]}" ]]; then
    echo "duplicate guardian public key" >&2
    return 1
  fi
  for guardian_address in "${guardian_addresses[@]}"; do
    if [[ ! "$guardian_address" =~ ^[0-9a-f]{40}$ ]]; then
      echo "guardian address is not 40 lowercase hex: '$guardian_address'" >&2
      return 1
    fi
    if [[ "$guardian_address" == "0000000000000000000000000000000000000000" ]]; then
      echo "guardian address is the zero address" >&2
      return 1
    fi
  done
  if [[ "$(printf '%s\n' "${guardian_addresses[@]}" | sort -u | wc -l | tr -d ' ')" != "${#guardian_addresses[@]}" ]]; then
    echo "duplicate guardian address" >&2
    return 1
  fi
  jq -cn --arg gg "$gg" --arg feeCustody "$fee_custody" --arg nttCustody "$ntt_custody" --arg feeAdmin "$fee_admin" \
    --arg instrumentAdmin "$instrument_admin" --arg instrumentId "$instrument_id" --arg index "$guardian_set_index" \
    --arg chain "$GOVERNANCE_CHAIN_ID" --arg contract "$GOVERNANCE_CONTRACT" --arg onboardingFee "$LOCALNET_ONBOARDING_FEE_UNITS" \
    --argjson guardians "$(paste -d: <(printf '%s\n' "${guardian_addresses[@]}") <(printf '%s\n' "${guardian_public_keys[@]}") \
      | jq -Rsc 'split("\n") | map(select(length > 0) | split(":")
          | {address: {tag: "GuardianAddress", value: .[0]}, publicKey: {tag: "GuardianPublicKey", value: .[1]}})')" '{
      guardianGovernance: $gg, feeCustody: $feeCustody, nttCustody: $nttCustody, onboardingFeeAdmin: $feeAdmin,
      genesisGuardianSet: {guardianSetIndex: $index, guardians: $guardians},
      governanceChainId: $chain, governanceContract: {tag: "EmitterAddress", value: $contract}, initialMessageFee: "0",
      feeInstrument: {admin: $instrumentAdmin, id: $instrumentId}, registrationFee: $onboardingFee, replayRootClaimFee: $onboardingFee,
      firstEmitterId: "0", firstNttManagerId: "0",
      messageFeeGovernanceTimestampSeconds: null,
      genesisKind: {tag: "FirstGenesis", value: {}}}'
}

# genesis_offer_arguments <operator> <genesis-parameters-json>: create arguments of the WormholeGenesisOffer.
genesis_offer_arguments() {
  local operator="$1" parameters="$2" party_name
  check_party_id operator "$operator" || return 1
  for party_name in guardianGovernance feeCustody nttCustody; do
    if ! jq -e --arg name "$party_name" 'type == "object" and (.[$name] | type == "string")' <<<"$parameters" > /dev/null 2>&1; then
      echo "genesis parameters have no $party_name" >&2
      return 1
    fi
    check_parties_differ operator "$operator" "$party_name" "$(jq -r --arg name "$party_name" '.[$name]' <<<"$parameters")" || return 1
  done
  jq -cn --arg operator "$operator" --argjson parameters "$parameters" '{operator: $operator, parameters: $parameters}'
}

# accept_genesis_arguments <offer-create-argument-json> <agreed-parameters-json>: the AcceptGenesis argument.
# The agreed parameters are the guardians' own copy. The offer must carry exactly the operator and those parameters.
accept_genesis_arguments() {
  local offer="$1" agreed_parameters="$2"
  if ! jq -e 'type == "object" and (keys == ["operator", "parameters"])' <<<"$offer" > /dev/null 2>&1; then
    echo "genesis offer keys are not exactly operator and parameters: $(jq -c 'keys? // .' <<<"$offer" 2>/dev/null || echo "$offer")" >&2
    return 1
  fi
  if ! jq -e 'type == "object" and length > 0' <<<"$agreed_parameters" > /dev/null 2>&1; then
    echo "agreed genesis parameters are not a JSON object" >&2
    return 1
  fi
  if [[ "$(jq -cS .parameters <<<"$offer")" != "$(jq -cS . <<<"$agreed_parameters")" ]]; then
    echo "genesis offer parameters differ from the agreed parameters" >&2
    diff <(jq -S .parameters <<<"$offer") <(jq -S . <<<"$agreed_parameters") >&2 || true
    return 1
  fi
  jq -cn --argjson agreed "$agreed_parameters" '{agreedParameters: $agreed}'
}

# covering_guardian_governance_replay_node_id <node-events-json> <guardian-governance> <namespace> <digest-hex>: the
# contract id of the one GuardianGovernanceReplayNode of that namespace whose prefix starts the digest. The prefix is
# text or {value: text}, as in covering_replay_node_in_acs.
covering_guardian_governance_replay_node_id() {
  local node_events="$1" guardian_governance="$2" namespace="$3" digest_hex="$4"
  if [[ -z "$namespace" ]]; then
    echo "replay namespace is empty" >&2
    return 1
  fi
  if [[ ! "$digest_hex" =~ ^[0-9a-f]{64}$ ]]; then
    echo "replay digest is not 64 lowercase hex characters: '$digest_hex'" >&2
    return 1
  fi
  jq -er --arg gg "$guardian_governance" --arg namespace "$namespace" --arg digest "$digest_hex" '
    [.[] | select((.createArgument | has("consumer") | not) and .createArgument.guardianGovernance == $gg
                  and .createArgument.namespace == $namespace)
         | . as $node
         | select(($node.createArgument.prefix
                   | if type == "string" then .
                     elif type == "object" and (.value | type) == "string" then .value
                     else error("prefix of \($node.contractId) is neither text nor {value: text}") end) as $prefix
                  | $digest | startswith($prefix))
         | .contractId]
    | if length == 1 then .[0]
      else error("expected one covering GuardianGovernanceReplayNode in \($namespace), found \(length)") end' \
    <<<"$node_events"
}

# covering_core_governance_node_id <node-events-json> <guardian-governance> <digest-hex>: the contract id of the one
# node of the core governance trie of guardianGovernance whose prefix starts the digest.
covering_core_governance_node_id() {
  covering_guardian_governance_replay_node_id "$1" "$2" "$CORE_GOVERNANCE_REPLAY_NAMESPACE" "$3"
}

# relay_governance_vaa_command <core-state-cid> <submitter> <vaa-hex> <governance-replay-node-cid>: the
# SubmitGovernanceVAA command.
relay_governance_vaa_command() {
  local core_state_cid="$1" submitter="$2" vaa_hex="$3" governance_replay_node_cid="$4"
  if [[ ! "$core_state_cid" =~ ^00[0-9a-f]+$ ]]; then
    echo "CoreState contract id is not 00<hex>: '$core_state_cid'" >&2
    return 1
  fi
  if [[ ! "$governance_replay_node_cid" =~ ^00[0-9a-f]+$ ]]; then
    echo "governance GuardianGovernanceReplayNode contract id is not 00<hex>: '$governance_replay_node_cid'" >&2
    return 1
  fi
  check_party_id submitter "$submitter" || return 1
  if [[ -z "$vaa_hex" ]]; then
    echo "governance VAA is empty" >&2
    return 1
  fi
  if [[ ! "$vaa_hex" =~ ^([0-9a-f]{2})+$ ]]; then
    echo "governance VAA is not lowercase hex of whole bytes" >&2
    return 1
  fi
  exercise_command "$CORE_STATE_TEMPLATE" "$core_state_cid" SubmitGovernanceVAA \
    "$(jq -cn --arg submitter "$submitter" --arg vaa "$vaa_hex" --arg node "$governance_replay_node_cid" \
      '{submitter: $submitter, encodedVAA: {tag: "EncodedVaa", value: $vaa}, governanceReplayNodeCid: $node}')"
}

# attach_guardian_public_keys_command <core-state-cid> <submitter> <guardian-set-index> <public-keys-hex-json-array>:
# the AttachGuardianPublicKeys command. The core checks that each key derives an address of the set.
attach_guardian_public_keys_command() {
  local core_state_cid="$1" submitter="$2" guardian_set_index="$3" public_keys="$4"
  if [[ ! "$core_state_cid" =~ ^00[0-9a-f]+$ ]]; then
    echo "CoreState contract id is not 00<hex>: '$core_state_cid'" >&2
    return 1
  fi
  check_party_id submitter "$submitter" || return 1
  if [[ ! "$guardian_set_index" =~ ^(0|[1-9][0-9]{0,9})$ ]] || (( guardian_set_index > MAX_GUARDIAN_SET_INDEX )); then
    echo "guardian set index is not 0 to $MAX_GUARDIAN_SET_INDEX: '$guardian_set_index'" >&2
    return 1
  fi
  if ! jq -e 'type == "array" and length > 0 and length <= 255
      and all(.[]; type == "string" and test("^04[0-9a-f]{128}$"))' <<<"$public_keys" > /dev/null 2>&1; then
    echo "public keys are not an array of 1 to 255 keys of 04 and 64 bytes of lowercase hex: $public_keys" >&2
    return 1
  fi
  if ! jq -e 'length == (unique | length)' <<<"$public_keys" > /dev/null; then
    echo "duplicate public key: $public_keys" >&2
    return 1
  fi
  exercise_command "$CORE_STATE_TEMPLATE" "$core_state_cid" AttachGuardianPublicKeys \
    "$(jq -c --arg submitter "$submitter" --arg index "$guardian_set_index" \
      '{submitter: $submitter, targetGuardianSetIndex: $index, guardianPublicKeys: [.[] | {tag: "GuardianPublicKey", value: .}]}' \
      <<<"$public_keys")"
}

# core_state_disclosures <disclosure-json> <core-state-cid>: a one-element disclosed contracts array for that CoreState.
core_state_disclosures() {
  local disclosure="$1" core_state_cid="$2"
  if ! jq -e 'type == "object" and keys == ["contractId", "createdEventBlob", "synchronizerId", "templateId"]' \
      <<<"$disclosure" > /dev/null 2>&1; then
    echo "CoreState disclosure is not {templateId, contractId, createdEventBlob, synchronizerId}: '$disclosure'" >&2
    return 1
  fi
  if [[ "$(jq -r .contractId <<<"$disclosure")" != "$core_state_cid" ]]; then
    echo "CoreState disclosure is for $(jq -r .contractId <<<"$disclosure"), expected $core_state_cid" >&2
    return 1
  fi
  if ! jq -e '.templateId | endswith(":Wormhole.Core.State:CoreState")' <<<"$disclosure" > /dev/null; then
    echo "disclosure template is $(jq -r .templateId <<<"$disclosure"), expected Wormhole.Core.State:CoreState" >&2
    return 1
  fi
  if ! jq -e '(.createdEventBlob | type == "string" and length > 0) and (.synchronizerId | type == "string" and length > 0)' \
      <<<"$disclosure" > /dev/null; then
    echo "CoreState disclosure has an empty created event blob or synchronizer id" >&2
    return 1
  fi
  jq -c '[.]' <<<"$disclosure"
}

# fee_units_as_decimal_amount <fee-units>: the Daml Decimal text of a fee of 1 to MAX_ONBOARDING_FEE_UNITS units.
fee_units_as_decimal_amount() {
  local fee_units="$1" padded_units
  if [[ ! "$fee_units" =~ ^[1-9][0-9]{0,16}$ ]] || (( fee_units > MAX_ONBOARDING_FEE_UNITS )); then
    echo "fee units are not a decimal integer from 1 to $MAX_ONBOARDING_FEE_UNITS: '$fee_units'" >&2
    return 1
  fi
  padded_units="$(printf "%0$((FEE_DECIMAL_FRACTION_DIGITS + 1))d" "$fee_units")"
  echo "${padded_units:0:${#padded_units}-FEE_DECIMAL_FRACTION_DIGITS}.${padded_units: -FEE_DECIMAL_FRACTION_DIGITS}"
}

# check_scan_url_is_localnet <scan-url>: AmuletRules_DevNet_Tap mints Canton Coin. Only a LocalNet Scan may get it.
check_scan_url_is_localnet() {
  if [[ ! "$1" =~ ^http://(localhost|127\.0\.0\.1)(:[0-9]{1,5})?$ ]]; then
    echo "AmuletRules_DevNet_Tap runs on LocalNet only: SCAN_URL '$1' is not http://localhost or http://127.0.0.1" >&2
    return 1
  fi
}

# amulet_amount_as_fee_units <decimal>: an Amulet amount below 10^8 CC in 10^-10 CC units.
amulet_amount_as_fee_units() {
  local amount="$1" integer_part fraction_part
  if [[ ! "$amount" =~ ^(0|[1-9][0-9]{0,7})(\.[0-9]{1,10})?$ ]]; then
    echo "Amulet amount is not a Decimal below 10^8 with at most 10 fraction digits: '$amount'" >&2
    return 1
  fi
  integer_part="${amount%%.*}"
  fraction_part=""
  [[ "$amount" != *.* ]] || fraction_part="${amount#*.}"
  while ((${#fraction_part} < FEE_DECIMAL_FRACTION_DIGITS)); do
    fraction_part+="0"
  done
  echo "$((10#$integer_part * 10 ** FEE_DECIMAL_FRACTION_DIGITS + 10#$fraction_part))"
}

# fee_payer_needs_tap <holdings-json> <fee-units>: true when the unlocked Amulets of the payer sum to less than the fee.
fee_payer_needs_tap() {
  local holdings="$1" fee_units="$2" amount amount_units held_units=0
  fee_units_as_decimal_amount "$fee_units" > /dev/null || return 1
  if ! jq -e 'type == "array"' <<<"$holdings" > /dev/null 2>&1; then
    echo "fee payer holdings are not an array: '$holdings'" >&2
    return 1
  fi
  # Stops at the fee: each amount is below 10^18 units, so the sum stays below 2^63.
  while read -r amount; do
    amount_units="$(amulet_amount_as_fee_units "$amount")" || return 1
    held_units=$((held_units + amount_units))
    if ((held_units >= fee_units)); then
      echo false
      return 0
    fi
  done < <(jq -r '.[].amount' <<<"$holdings")
  echo true
}

# fee_allocation_factory_choice_arguments <fee-instrument-json> <payer> <fee-recipient> <fee-units>
# <input-holding-cids-json> <requested-at-epoch-seconds> <settlement-ref-id>: AllocationFactory_Allocate arguments of a
# core fee allocation. The core charge (Wormhole.Core.Fees.chargeFee) requires executor = sender = payer and
# receiver = the CoreState feeRecipient.
fee_allocation_factory_choice_arguments() {
  local instrument="$1" payer="$2" fee_recipient="$3" fee_units="$4" input_holding_cids="$5"
  local requested_at_seconds="$6" settlement_ref_id="$7" amount instrument_admin
  if ! jq -e 'type == "object" and keys == ["admin", "id"] and (.id | type == "string" and length > 0)' \
      <<<"$instrument" > /dev/null 2>&1; then
    echo "fee instrument is not {admin, id}: '$instrument'" >&2
    return 1
  fi
  instrument_admin="$(jq -r .admin <<<"$instrument")"
  check_party_id "fee instrument admin" "$instrument_admin" 2> /dev/null \
    || { echo "fee instrument is not {admin, id} with a party admin: '$instrument'" >&2; return 1; }
  check_party_id "fee payer" "$payer" || return 1
  check_party_id "fee recipient" "$fee_recipient" || return 1
  check_parties_differ "fee payer" "$payer" "fee recipient" "$fee_recipient" || return 1
  check_parties_differ "fee recipient" "$fee_recipient" "fee instrument admin" "$instrument_admin" || return 1
  amount="$(fee_units_as_decimal_amount "$fee_units")" || return 1
  if ! jq -e 'type == "array" and length > 0 and length == (unique | length)
      and all(.[]; type == "string" and test("^00[0-9a-f]+$"))' <<<"$input_holding_cids" > /dev/null 2>&1; then
    echo "input holdings are not a non-empty array of distinct contract ids: '$input_holding_cids'" >&2
    return 1
  fi
  if [[ ! "$requested_at_seconds" =~ ^[1-9][0-9]{0,10}$ ]]; then
    echo "requested-at is not epoch seconds: '$requested_at_seconds'" >&2
    return 1
  fi
  if [[ -z "$settlement_ref_id" ]]; then
    echo "settlement reference id is empty" >&2
    return 1
  fi
  jq -cn --argjson instrument "$instrument" --arg payer "$payer" --arg recipient "$fee_recipient" --arg amount "$amount" \
    --argjson inputs "$input_holding_cids" --argjson requestedAt "$requested_at_seconds" --arg ref "$settlement_ref_id" \
    --argjson allocateWindow "$FEE_ALLOCATION_ALLOCATE_WINDOW_SECONDS" --argjson settleWindow "$FEE_ALLOCATION_SETTLE_WINDOW_SECONDS" '{
      expectedAdmin: $instrument.admin,
      allocation: {
        settlement: {executor: $payer, settlementRef: {id: $ref, cid: null}, requestedAt: ($requestedAt | todate),
          allocateBefore: ($requestedAt + $allocateWindow | todate), settleBefore: ($requestedAt + $settleWindow | todate),
          meta: {values: {}}},
        transferLegId: "fee",
        transferLeg: {sender: $payer, receiver: $recipient, amount: $amount, instrumentId: $instrument, meta: {values: {}}}},
      requestedAt: ($requestedAt | todate), inputHoldingCids: $inputs,
      extraArgs: {context: {values: {}}, meta: {values: {}}}}'
}

# completed_allocation_cid <allocate-result-json>: the allocation of an AllocationFactory_Allocate result. A pending or
# failed allocation instruction is an error.
completed_allocation_cid() {
  local result_tag allocation_cid
  result_tag="$(jq -er '.output.tag | strings' <<<"$1" 2> /dev/null)" \
    || { echo "AllocationFactory_Allocate result is not {output: {tag, value}}: '$1'" >&2; return 1; }
  if [[ "$result_tag" != "AllocationInstructionResult_Completed" ]]; then
    echo "AllocationFactory_Allocate result is $result_tag, expected AllocationInstructionResult_Completed" >&2
    return 1
  fi
  allocation_cid="$(jq -r '.output.value.allocationCid // empty' <<<"$1")"
  if [[ ! "$allocation_cid" =~ ^00[0-9a-f]+$ ]]; then
    echo "allocation contract id is not 00<hex>: '$allocation_cid'" >&2
    return 1
  fi
  echo "$allocation_cid"
}

# registry_disclosures <choice-context-json>: the registry disclosures in DisclosedContract form.
registry_disclosures() {
  jq -c '[.choiceContext.disclosedContracts // .disclosedContracts | .[] | {templateId, contractId, createdEventBlob, synchronizerId}]' <<<"$1"
}

# registry_extra_args <choice-context-json>: ExtraArgs with the registry choice context.
registry_extra_args() {
  jq -c '{context: (.choiceContext.choiceContextData // .choiceContextData), meta: {values: {}}}' <<<"$1"
}

# fee_allocation_argument <allocation-cid> <execute-transfer-context-json>: the core feeAllocation tuple
# (ContractId Allocation, ExtraArgs).
fee_allocation_argument() {
  if [[ ! "$1" =~ ^00[0-9a-f]+$ ]]; then
    echo "allocation contract id is not 00<hex>: '$1'" >&2
    return 1
  fi
  if ! jq -e '(.choiceContextData.values | type == "object") and (.disclosedContracts | type == "array")' \
      <<<"$2" > /dev/null 2>&1; then
    echo "execute-transfer context is not {choiceContextData: {values}, disclosedContracts}: '$2'" >&2
    return 1
  fi
  jq -cn --arg cid "$1" --argjson extraArgs "$(registry_extra_args "$2")" '{_1: $cid, _2: $extraArgs}'
}

# check_emitter_retired_in <transaction-json> <emitter-cid>: exactly one consuming RetireEmitter on that cid, none on
# another contract, and no Emitter created.
check_emitter_retired_in() {
  local retire_count other_retire_count created_emitter_count
  retire_count="$(jq -er --arg cid "$2" '[.events[] | .ExercisedEvent? // empty
      | select(.choice == "RetireEmitter" and .contractId == $cid and .consuming == true)] | length' <<<"$1")" || return 1
  other_retire_count="$(jq -er --arg cid "$2" '[.events[] | .ExercisedEvent? // empty
      | select(.choice == "RetireEmitter" and .contractId != $cid and .consuming == true)] | length' <<<"$1")" || return 1
  created_emitter_count="$(jq -er '[.events[] | .CreatedEvent? // empty
      | select(.templateId | endswith(":Wormhole.Core.State:Emitter"))] | length' <<<"$1")" || return 1
  if [[ "$other_retire_count" != 0 ]]; then
    echo "$other_retire_count consuming RetireEmitter exercises of other contracts" >&2
    return 1
  fi
  if [[ "$retire_count" != 1 ]]; then
    echo "$retire_count consuming RetireEmitter exercises on $2, expected 1" >&2
    return 1
  fi
  if [[ "$created_emitter_count" != 0 ]]; then
    echo "the retirement created $created_emitter_count Emitter contracts, expected 0" >&2
    return 1
  fi
}

# merged_disclosures [<disclosures-json-array>...]: one DisclosedContract for each contract id, first occurrence order.
merged_disclosures() {
  local disclosures all_disclosures conflicting_cids
  for disclosures in "$@"; do
    jq -e 'type == "array"' <<<"$disclosures" > /dev/null 2>&1 \
      || { echo "disclosures are not a JSON array: '$disclosures'" >&2; return 1; }
  done
  all_disclosures="$(printf '%s\n' "$@" | jq -sc 'add // []')"
  conflicting_cids="$(jq -r 'group_by(.contractId) | map(select((unique | length) > 1) | .[0].contractId) | join(",")' \
    <<<"$all_disclosures")"
  if [[ -n "$conflicting_cids" ]]; then
    echo "two different disclosures of $conflicting_cids" >&2
    return 1
  fi
  jq -c 'reduce .[] as $entry ([]; if any(.[]; .contractId == $entry.contractId) then . else . + [$entry] end)' \
    <<<"$all_disclosures"
}

# classify_submit_response <response-body-and-status> <expected-error-text>: succeeds only for a non-200
# response whose body has the expected text. The last line of the response is the HTTP status.
classify_submit_response() {
  local response="$1" expected_error_text="$2" http_status response_body
  if [[ -z "$expected_error_text" ]]; then
    echo "classify_submit_response: the expected text is empty" >&2
    return 1
  fi
  http_status="$(tail -n 1 <<<"$response")"
  if [[ ! "$http_status" =~ ^[0-9]{3}$ ]]; then
    echo "the last line of the response is not an HTTP status: $http_status" >&2
    return 1
  fi
  response_body="$(sed '$d' <<<"$response")"
  if [[ "$http_status" == "200" ]]; then
    echo "the command was accepted; expected a rejection with '$expected_error_text'" >&2
    return 1
  fi
  if ! grep -qF -- "$expected_error_text" <<<"$response_body"; then
    echo "HTTP $http_status rejection lacks '$expected_error_text': $response_body" >&2
    return 1
  fi
}
