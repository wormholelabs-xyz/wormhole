#!/usr/bin/env bash
# Guardian side of the genesis ceremony: the checks of runbook Section 7.2 and the owner signature of AcceptGenesis.
# Runbook: docs/canton_guardian_operations.md, Sections 5.3, 7.1 and 7.2.
#
# Usage: genesis.sh <step> [arguments]
#   check <parameters.json>
#       Before the ceremony. Check the agreed parameter file against the rules of the runbook and against your party
#       record. Check your participant: no bridge root contract of guardianGovernance exists, exactly one genesis offer
#       exists and carries the agreed parameters, and the vetted packages are the allowlist.
#   review <parameters.json> <request.json>
#       Run check. Decode the prepared transaction of the coordinator in your own console, calculate its hash there,
#       and check that it is exactly AcceptGenesis on the offer with your agreed parameters. Signs nothing.
#   sign <parameters.json> <request.json>
#       Run review. Then sign the hash with your owner key and write $WORK_DIR/genesis-response.json.
#       Send this file to the coordinator before the execution time of the request.
#   verify <parameters.json>
#       After genesis. Check the bridge root contracts on your participant, record the rootIdentity of NttGovernance
#       in $WORK_DIR/genesis-record.json, and run the emitter id scan. Then run: vet_packages.sh unvet-genesis
#
# <parameters.json> is your own copy of the agreed GenesisParameters. Compare each value with your own record first:
# the script cannot know your guardian set or your fee decisions.
#
# Preconditions: party_setup.sh verify, vet_packages.sh vet and watcher_user.sh create ran.
set -euo pipefail
# shellcheck source=lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
# shellcheck source=genesis_lib.sh
source "$GUARDIAN_SCRIPT_DIR/genesis_lib.sh"

readonly USAGE="usage: genesis.sh <check|review|sign|verify> <parameters.json> [request.json]"
step="${1:?$USAGE}"
shift
load_config
load_parties
PACKAGES_FILE="${PACKAGES_FILE:-$(dirname "$GUARDIAN_ENV_FILE")/packages.json}"
[[ -f "$PACKAGES_FILE" ]] || die "$PACKAGES_FILE is missing"
ALLOWLIST="$(jq -ce '.packages' "$PACKAGES_FILE")" || die "$PACKAGES_FILE has no packages"
readonly ALLOWLIST
readonly EMITTER_ID_SCAN="$GUARDIAN_SCRIPT_DIR/../tools/emitter_id_scan.sh"
# A signature that arrives later than this before the execution time is likely to miss it.
readonly SIGN_LATEST_SECONDS_BEFORE_EXECUTION=60

# allowlist_package_id <name>
allowlist_package_id() {
  jq -er --arg name "$1" '[.[] | select(.name == $name) | .packageId] | if length == 1 then .[0] else error("no single \($name)") end' <<<"$ALLOWLIST" ||
    die "$PACKAGES_FILE has no single package $1"
}

# gg_contracts <template-id>: the active contracts of that template that guardianGovernance sees on your participant.
gg_contracts() {
  active_contracts watcher "$GG_PARTY" "$1" || die "cannot read the active contracts of $1 as the watcher user"
}

# check_vetting: your participant vets each allowlist package (genesis included), and no other build of one.
check_vetting() {
  local vetted
  vetted="$(vetted_packages)" || exit 1
  jq -e --argjson vetted "$vetted" 'all(.[]; . as $package | any($vetted[]; .packageId == $package.packageId))' <<<"$ALLOWLIST" > /dev/null ||
    die "your participant does not vet each package of $PACKAGES_FILE; run vet_packages.sh vet"
  jq -e --argjson allowlist "$ALLOWLIST" 'all(.[]; . as $package
    | (any($allowlist[]; .name == $package.name) | not) or any($allowlist[]; .packageId == $package.packageId))' <<<"$vetted" > /dev/null ||
    die "your participant vets a Wormhole package that is not on the allowlist; run vet_packages.sh status"
  echo "PASS: your participant vets the allowlist and no other Wormhole package"
}

# check_no_roots: the ledger cannot detect a second first genesis. One guardianGovernance has one.
check_no_roots() {
  local template count
  for template in "$CORE_STATE_TEMPLATE" "$EMITTER_REGISTRY_TEMPLATE" "$REPLAY_ROOT_REGISTRY_TEMPLATE" "$NTT_GOVERNANCE_TEMPLATE"; do
    count="$(gg_contracts "$template" | jq length)"
    [[ "$count" -eq 0 ]] || die "your participant shows $count active ${template##*:} of guardianGovernance: a genesis ran before. Do not sign."
  done
  count="$(gg_contracts "$GUARDIAN_GOVERNANCE_REPLAY_NODE_TEMPLATE" | jq --arg gg "$GG_PARTY" \
    '[.[] | select(.createArgument.guardianGovernance == $gg)] | length')"
  [[ "$count" -eq 0 ]] || die "your participant shows $count GuardianGovernanceReplayNode of guardianGovernance: a genesis ran before. Do not sign."
  echo "PASS: no bridge root contract of guardianGovernance exists"
}

# the_offer <parameters-json>: the one active genesis offer that guardianGovernance sees. Prints its created event.
the_offer() {
  local offers offer
  offers="$(gg_contracts "$GENESIS_OFFER_TEMPLATE")"
  offer="$(jq -ec 'if length == 1 then .[0] else error("found \(length)") end' <<<"$offers")" ||
    die "your participant does not show exactly one WormholeGenesisOffer for guardianGovernance"
  [[ "$(jq -r '.templateId | split(":")[0]' <<<"$offer")" == "$(allowlist_package_id wormhole-genesis)" ]] ||
    die "the offer is of the package $(jq -r .templateId <<<"$offer"), not of the allowlist wormhole-genesis"
  check_offer_carries_parameters "$offer" "$1"
  printf '%s\n' "$offer"
}

# run_check <parameters-json>: every check before the ceremony. Sets OFFER.
run_check() {
  local parameters="$1"
  check_first_genesis_parameters "$parameters"
  echo "PASS: the agreed parameters follow the rules of runbook 7.2. Compare these values with your own record:"
  describe_genesis_parameters "$parameters"
  if [[ -n "${GUARDIAN_ADDRESS:-}" ]]; then
    jq -e --arg address "${GUARDIAN_ADDRESS#0x}" 'any(.genesisGuardianSet.guardians[]; .address.value == ($address | ascii_downcase))' <<<"$parameters" > /dev/null ||
      die "your guardian address $GUARDIAN_ADDRESS is not in the genesis guardian set"
    echo "PASS: your guardian address is in the genesis guardian set"
  fi
  check_vetting
  check_no_roots
  OFFER="$(the_offer "$parameters")"
  echo "PASS: one WormholeGenesisOffer $(jq -r .contractId <<<"$OFFER" | cut -c1-16)... of the operator $(jq -r .createArgument.operator <<<"$OFFER") carries the agreed parameters"
}

# run_review <parameters-json> <request-file>: decode the request and check it. Sets REQUEST_HASH and OFFER.
run_review() {
  local parameters="$1" request_file="$2" decoded_file failures execute_at seconds_left
  check_genesis_request_shape "$request_file"
  [[ "$(jq -cS .parameters "$request_file")" == "$(jq -cS . <<<"$parameters")" ]] ||
    die "the parameters of the request differ from your agreed parameters. Do not sign."
  run_check "$parameters"
  [[ "$(jq -r .offerContractId "$request_file")" == "$(jq -r .contractId <<<"$OFFER")" ]] ||
    die "the request names the offer $(jq -r .offerContractId "$request_file"); your participant shows $(jq -r .contractId <<<"$OFFER")"
  decoded_file="$SESSION_DIR/genesis-decoded.json"
  PREPARED_STEP=decode REQUEST_FILE="$request_file" DECODED_FILE="$decoded_file" \
    run_console 600 genesis-decode "$GUARDIAN_CONSOLE_DIR/prepared_transaction.canton"
  REQUEST_HASH="$(base64_to_hex "$(jq -r .preparedTransactionHash "$request_file")")"
  [[ "$(jq -r .calculatedHash "$decoded_file")" == "$REQUEST_HASH" ]] ||
    die "the request states the hash $REQUEST_HASH; your console calculates $(jq -r .calculatedHash "$decoded_file"). Do not sign."
  echo "PASS: your console calculates the hash of the request: $REQUEST_HASH"
  # SECURITY: these are the checks of runbook 7.2, "Check the prepared transaction". Each failure is one line.
  failures="$(jq -r --argjson parameters "$parameters" --argjson allowlist "$ALLOWLIST" --arg offer "$(jq -r .contractId <<<"$OFFER")" \
    --arg operator "$(jq -r .createArgument.operator <<<"$OFFER")" --arg gg "$GG_PARTY" --arg fee "$FEE_CUSTODY_PARTY" --arg ntt "$NTT_CUSTODY_PARTY" \
    --arg synchronizer "$LOGICAL_SYNCHRONIZER_ID" --arg executeAt "$(jq -r .executeAt "$request_file")" '
    def expect(condition; text): if condition then empty else text end;
    # ledger_value: a Ledger API value of the prepared transaction in the form of the JSON Ledger API.
    def ledger_value:
      # The JSON Ledger API omits only the trailing None fields of a record; a None before another field is null.
      if has("record") then (.record.fields // [])
          | until(length == 0 or (.[-1].value | has("optional") and (.optional | has("value") | not) | not); .[:-1])
          | map({key: .label, value: (.value | ledger_value)}) | from_entries
      elif has("variant") then {tag: .variant.constructor, value: (.variant.value | ledger_value)}
      elif has("list") then [(.list.elements // [])[] | ledger_value]
      elif has("optional") then (if .optional | has("value") then .optional.value | ledger_value else null end)
      elif has("textMap") then [(.textMap.entries // [])[] | {key: .key, value: (.value | ledger_value)}] | from_entries
      elif has("genMap") then [(.genMap.entries // [])[] | [(.key | ledger_value), (.value | ledger_value)]]
      elif has("enum") then .enum.constructor
      elif has("unit") then {}
      elif has("party") then .party elif has("text") then .text elif has("int64") then .int64 elif has("numeric") then .numeric
      elif has("bool") then .bool elif has("contractId") then .contractId elif has("timestamp") then .timestamp elif has("date") then .date
      else error("unknown value kind \(keys)") end;
    def template: "\(.templateId.moduleName):\(.templateId.entityName)";
    def rfc3339_micros: (. | tonumber / 1000000 | floor | todate);
    # The transaction names the physical synchronizer, <logical id>::<protocolVersion>-<serial>. The party record has
    # the logical id, which stays the same through a synchronizer upgrade.
    def logical_synchronizer: split("::")[0:2] | join("::");
    ([$gg, $fee, $ntt] | sort) as $parties
    | .preparedTransaction as $prepared
    | ($prepared.transaction.nodes | map({key: .nodeId, value: (.v1 | to_entries[0])}) | from_entries) as $nodes
    | ($prepared.transaction.roots // []) as $roots
    | ($nodes[$roots[0] // ""] // {key: "none", value: {}}) as $root
    | [$nodes[] | select(.key == "create") | .value] as $creates
    | expect(($prepared.metadata.submitterInfo.actAs | sort) == $parties; "the transaction acts as \($prepared.metadata.submitterInfo.actAs | join(",")), expected exactly guardianGovernance, feeCustody and nttCustody"),
      expect(($prepared.metadata.synchronizerId | logical_synchronizer) == $synchronizer; "the transaction is for the synchronizer \($prepared.metadata.synchronizerId)"),
      expect(($roots | length) == 1; "the transaction has \($roots | length) root actions, expected 1"),
      expect($root.key == "exercise"; "the root action is \($root.key), expected an exercise"),
      expect($root.value.contractId == $offer; "the root action is on the contract \($root.value.contractId), expected the offer \($offer)"),
      expect(($root.value | template) == "Wormhole.Genesis:WormholeGenesisOffer" and $root.value.choiceId == "AcceptGenesis" and $root.value.consuming == true
          and ($root.value | has("interfaceId") | not);
        "the root action is \($root.value.choiceId) on \($root.value | template), expected the consuming choice AcceptGenesis on Wormhole.Genesis:WormholeGenesisOffer"),
      expect(($root.value.actingParties | sort) == $parties; "the acting parties are \($root.value.actingParties | join(","))"),
      expect(($root.value.chosenValue | ledger_value) == {agreedParameters: $parameters}; "the argument of AcceptGenesis is not your agreed parameters"),
      # Each template of the transaction and of its input contracts is of an allowlist package.
      ([$nodes[] | .value | select(has("templateId")) | .templateId.packageId] + [($prepared.metadata.inputContracts // [])[] | .v1.templateId.packageId] | unique
        | map(select(. as $id | any($allowlist[]; .packageId == $id) | not))
        | expect(length == 0; "the transaction uses packages that are not on the allowlist: \(join(","))")),
      expect(all($nodes[]; .key == "create" or .key == "fetch" or .key == "exercise"); "the transaction has a node that is not a create, a fetch or an exercise"),
      expect(([$nodes[] | select(.key == "exercise")] | length) == 1; "the transaction has more than one exercise"),
      expect(([($prepared.metadata.inputContracts // [])[] | .v1.contractId]) == [$offer]; "the input contracts are not exactly the offer"),
      expect(($creates | map(template) | sort) == ["Token.CIP0056.CoinFactory:CoinFactory", "Wormhole.Core.Replay:GuardianGovernanceReplayNode",
          "Wormhole.Core.Replay:GuardianGovernanceReplayNode", "Wormhole.Core.Replay:GuardianGovernanceReplayNode", "Wormhole.Core.State:CoreState",
          "Wormhole.Core.State:EmitterRegistry", "Wormhole.Core.State:ReplayRootRegistry", "Wormhole.Ntt.Governance:NttGovernance"];
        "the transaction creates \($creates | map(template) | sort | join(", ")), expected the eight bridge root contracts"),
      expect(all($creates[]; ((.signatories + .stakeholders) | index($operator)) == null); "the operator is a stakeholder of a created contract"),
      expect(all($creates[]; (.signatories | index($gg)) != null); "guardianGovernance does not sign each created contract"),
      expect($prepared.metadata.minLedgerEffectiveTime == $prepared.metadata.maxLedgerEffectiveTime
          and ($prepared.metadata.minLedgerEffectiveTime | rfc3339_micros) == $executeAt;
        "the ledger time of the transaction is not the execution time \($executeAt) of the request")
    ' "$decoded_file")" || die "the decoded transaction does not have the expected form. Do not sign."
  if [[ -n "$failures" ]]; then
    printf 'FAIL: %s\n' "$failures" >&2
    die "the prepared transaction is not the agreed AcceptGenesis. Do not sign."
  fi
  echo "PASS: the prepared transaction is exactly AcceptGenesis on the offer, with your agreed parameters and allowlist packages"
  jq -r '.preparedTransaction.transaction.nodes[] | .v1 | select(has("create")) | .create
    | "  creates \(.templateId.entityName) signed by \(.signatories | map(split("::")[0]) | join(", "))"' "$decoded_file"
  execute_at="$(jq -r .executeAt "$request_file")"
  seconds_left=$(( $(jq -rn --arg at "$execute_at" '$at | fromdateiso8601') - $(date -u +%s) ))
  echo "  execution time $execute_at ($seconds_left s from now)"
  (( seconds_left > SIGN_LATEST_SECONDS_BEFORE_EXECUTION )) || die "the execution time of the request has passed or is too near. Ask the coordinator to prepare again."
}

case "$step" in
  check)
    [[ $# -eq 1 ]] || die "$USAGE"
    # An assignment stops the script when the file cannot be read. A command substitution in an argument does not.
    parameters="$(read_genesis_parameters "$1")"
    run_check "$parameters"
    ;;
  review)
    [[ $# -eq 2 ]] || die "$USAGE"
    parameters="$(read_genesis_parameters "$1")"
    run_review "$parameters" "$(absolute_path "$2")"
    echo "Nothing is signed. To sign: genesis.sh sign <parameters.json> <request.json>"
    ;;
  sign)
    [[ $# -eq 2 ]] || die "$USAGE"
    require_vars OWNER_PUBLIC_KEY_FILE
    [[ -n "${OWNER_SIGNATURES_FILE:-}" || -n "${OWNER_SIGNER_ARGV:-}" ]] || die "set OWNER_SIGNER_ARGV or OWNER_SIGNATURES_FILE"
    parameters="$(read_genesis_parameters "$1")"
    request_file="$(absolute_path "$2")"
    response_file="$WORK_DIR/genesis-response.json"
    # Before the review and the signer run: a signature that the script cannot write is lost.
    [[ ! -e "$response_file" ]] || die "$response_file exists. Move it away to sign again."
    run_review "$parameters" "$request_file"
    # One owner signature covers guardianGovernance, feeCustody and nttCustody: they have the same owner keys.
    PREPARED_STEP=sign REQUEST_FILE="$request_file" EXPECTED_HASH="$REQUEST_HASH" RESPONSE_FILE="$response_file" \
      GUARDIAN_NAME="$GUARDIAN_NAME" OWNER_PUBLIC_KEY_FILE="$OWNER_PUBLIC_KEY_FILE" OWNER_SIGNER_ARGV="${OWNER_SIGNER_ARGV:-}" \
      OWNER_SIGNATURES_FILE="${OWNER_SIGNATURES_FILE:-}" OWNER_SIGNER_MAX_SECONDS="$OWNER_SIGNER_MAX_SECONDS" \
      run_console $(( OWNER_SIGNER_MAX_SECONDS + 600 )) genesis-sign "$GUARDIAN_CONSOLE_DIR/prepared_transaction.canton"
    (umask 077 && jq -n --arg operator "$(jq -r .createArgument.operator <<<"$OFFER")" --arg offer "$(jq -r .contractId <<<"$OFFER")" \
      --arg hash "$REQUEST_HASH" --arg signedAt "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
      '{operator: $operator, offerContractId: $offer, hash: $hash, signedAt: $signedAt}' > "$WORK_DIR/genesis-signed.json")
    log "send $response_file to the coordinator before $(jq -r .executeAt "$request_file")"
    ;;
  verify)
    [[ $# -eq 1 ]] || die "$USAGE"
    parameters="$(read_genesis_parameters "$1")"
    check_first_genesis_parameters "$parameters"
    # one_contract <template-id> <jq-filter of the created events> <expected sorted signatories as a JSON array>
    one_contract() {
      local contracts contract
      contracts="$(gg_contracts "$1" | jq -c --arg gg "$GG_PARTY" --arg namespace "$CLAIMED_ROOTS_NAMESPACE" \
        --arg coreGovernanceNamespace "$CORE_GOVERNANCE_REPLAY_NAMESPACE" \
        --arg nttGovernanceNamespace "${NTT_GOVERNANCE_REPLAY_NAMESPACE_PREFIX}${NTT_ROOT_IDENTITY_HEX:-}" "[.[] | select($2)]")"
      contract="$(jq -ec 'if length == 1 then .[0] else error("found \(length)") end' <<<"$contracts")" ||
        die "your participant does not show exactly one ${1##*:} of guardianGovernance"
      [[ "$(jq -c '.signatories | sort' <<<"$contract")" == "$3" ]] ||
        die "${1##*:} has the signatories $(jq -c .signatories <<<"$contract"), expected $3"
      printf '%s\n' "$contract"
    }
    gg_only="$(jq -nc --arg gg "$GG_PARTY" '[$gg]')"
    core_state="$(one_contract "$CORE_STATE_TEMPLATE" '.createArgument.guardianGovernance == $gg' "$(jq -nc --arg gg "$GG_PARTY" --arg fee "$FEE_CUSTODY_PARTY" '[$gg, $fee] | sort')")"
    emitter_registry="$(one_contract "$EMITTER_REGISTRY_TEMPLATE" 'true' "$gg_only")"
    replay_root_registry="$(one_contract "$REPLAY_ROOT_REGISTRY_TEMPLATE" 'true' "$gg_only")"
    ntt_governance="$(one_contract "$NTT_GOVERNANCE_TEMPLATE" 'true' "$(jq -nc --arg gg "$GG_PARTY" --arg ntt "$NTT_CUSTODY_PARTY" '[$gg, $ntt] | sort')")"
    coin_factory="$(one_contract "$COIN_FACTORY_TEMPLATE" '.createArgument.admin == $gg' "$gg_only")"
    claimed_roots_node="$(one_contract "$GUARDIAN_GOVERNANCE_REPLAY_NODE_TEMPLATE" '.createArgument.guardianGovernance == $gg and .createArgument.namespace == $namespace' "$gg_only")"
    core_governance_replay_node="$(one_contract "$GUARDIAN_GOVERNANCE_REPLAY_NODE_TEMPLATE" \
      '.createArgument.guardianGovernance == $gg and .createArgument.namespace == $coreGovernanceNamespace and .createArgument.prefix.value == ""' "$gg_only")"
    NTT_ROOT_IDENTITY_HEX="$(jq -er '.createArgument.rootIdentity | if type == "object" then .value else . end' <<<"$ntt_governance")" ||
      die "NttGovernance has no rootIdentity"
    ntt_governance_replay_node="$(one_contract "$GUARDIAN_GOVERNANCE_REPLAY_NODE_TEMPLATE" \
      '.createArgument.guardianGovernance == $gg and .createArgument.namespace == $nttGovernanceNamespace and .createArgument.prefix.value == ""' "$gg_only")"
    [[ "$(jq -r .createArgument.nextId <<<"$emitter_registry")" == "0" ]] || die "EmitterRegistry has nextId $(jq -r .createArgument.nextId <<<"$emitter_registry"), expected 0"
    [[ "$(jq -r .createArgument.feeRecipient <<<"$core_state")" == "$FEE_CUSTODY_PARTY" ]] || die "the CoreState fee recipient is not feeCustody"
    echo "PASS: one CoreState, EmitterRegistry (nextId 0), ReplayRootRegistry, NttGovernance, CoinFactory, claimed-roots GuardianGovernanceReplayNode and two governance trie roots, with the expected signatories"
    if [[ -f "$WORK_DIR/genesis-signed.json" ]]; then
      operator="$(jq -r .operator "$WORK_DIR/genesis-signed.json")"
      jq -e --arg operator "$operator" 'all(.[]; ((.signatories + (.observers // [])) | index($operator)) == null)' \
        <<<"$(jq -sc . <<<"$core_state$emitter_registry$replay_root_registry$ntt_governance$coin_factory$claimed_roots_node$core_governance_replay_node$ntt_governance_replay_node")" > /dev/null ||
        die "the operator $operator is a signatory or an observer of a bridge root contract"
      echo "PASS: the operator is a signatory or an observer of none of them"
    else
      echo "NOTE: $WORK_DIR/genesis-signed.json is missing (you did not sign); the operator check is skipped"
    fi
    root_identity="$(jq -c .createArgument.rootIdentity <<<"$ntt_governance")"
    record_file="$WORK_DIR/genesis-record.json"
    (umask 077 && jq -n --arg gg "$GG_PARTY" --argjson rootIdentity "$root_identity" --arg parameterDigest "$(genesis_parameters_digest "$parameters")" \
      --arg coreState "$(jq -r .contractId <<<"$core_state")" --arg emitterRegistry "$(jq -r .contractId <<<"$emitter_registry")" \
      --arg replayRootRegistry "$(jq -r .contractId <<<"$replay_root_registry")" --arg nttGovernance "$(jq -r .contractId <<<"$ntt_governance")" \
      --arg coinFactory "$(jq -r .contractId <<<"$coin_factory")" --arg claimedRootsNode "$(jq -r .contractId <<<"$claimed_roots_node")" \
      --arg coreGovernanceReplayNode "$(jq -r .contractId <<<"$core_governance_replay_node")" \
      --arg nttGovernanceReplayNode "$(jq -r .contractId <<<"$ntt_governance_replay_node")" \
      --arg verifiedAt "$(date -u +%Y-%m-%dT%H:%M:%SZ)" '{guardianGovernance: $gg, nttGovernanceRootIdentity: $rootIdentity, parameterDigest: $parameterDigest,
        coreState: $coreState, emitterRegistry: $emitterRegistry, replayRootRegistry: $replayRootRegistry, nttGovernance: $nttGovernance,
        coinFactory: $coinFactory, claimedRootsNode: $claimedRootsNode, coreGovernanceReplayNode: $coreGovernanceReplayNode,
        nttGovernanceReplayNode: $nttGovernanceReplayNode, verifiedAt: $verifiedAt}' > "$record_file")
    echo "NttGovernance rootIdentity: $root_identity"
    echo "  Compare it with the other guardians. You need it for each later NTT registration request."
    [[ -x "$EMITTER_ID_SCAN" ]] || die "$EMITTER_ID_SCAN is missing"
    scan_summary="$(EXPECT_ACTIVE_REGISTRIES=1 EXPECTED_CORE_PACKAGE_ID="$(allowlist_package_id wormhole-core)" \
      "$EMITTER_ID_SCAN" "$PARTICIPANT_JSON_API_URL" "$(token_file watcher)" "$GG_PARTY" 0)" || die "the emitter id scan failed"
    [[ "$(jq -r .firstId <<<"$scan_summary")" == "0" ]] || die "the emitter id scan gives firstId $(jq -r .firstId <<<"$scan_summary"), expected 0"
    echo "PASS: the emitter id scan from offset 0 passes with firstId 0"
    log "wrote $record_file. Now run: vet_packages.sh unvet-genesis"
    ;;
  *) die "$USAGE" ;;
esac
