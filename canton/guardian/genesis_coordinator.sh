#!/usr/bin/env bash
# Coordinator side of the genesis ceremony. The operator participant runs these steps; guardians run genesis.sh.
# Runbook: docs/canton_guardian_operations.md, Section 7.2.
#
# Usage: genesis_coordinator.sh <step> [arguments]
#   offer <parameters.json>      The operator party creates one WormholeGenesisOffer with the agreed parameters.
#                                A rerun finds the active offer and creates no second one.
#   rights                       Give the Ledger API user of the admin token the rights that prepare and execute need:
#                                CanReadAs and CanExecuteAs for the three genesis parties. These rights do not let the user
#                                act for a party: each party is external and needs its owner signatures.
#   prepare <parameters.json> <minutes>
#                                Prepare AcceptGenesis on the offer for guardianGovernance, feeCustody and nttCustody,
#                                for execution <minutes> from now (1 to 1380). Writes $WORK_DIR/genesis-request.json.
#                                Send this file to each guardian.
#   execute <request.json> <response.json>...
#                                Wait for the execution time of the request. Then execute the prepared transaction
#                                with the owner signatures of the responses.
#                                Needs at least the namespace threshold of responses. Writes
#                                $WORK_DIR/genesis-result.json.
#
# Settings in guardian.env: OPERATOR_PARTY, and PARTIES_FILE (the party record of a guardian).
#
# Timing: AcceptGenesis reads the ledger time, so the prepared transaction has one fixed ledger time: the execution
# time. The synchronizer accepts it only near that time (ledgerTimeRecordTimeTolerance, 1 minute on the Global
# Synchronizer), and at most preparationTimeRecordTimeTolerance (24 hours) after `prepare`. Thus the guardians sign
# before the execution time, and `execute` runs at that time. After a missed time, prepare and sign again.
set -euo pipefail
# shellcheck source=lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
# shellcheck source=genesis_lib.sh
source "$GUARDIAN_SCRIPT_DIR/genesis_lib.sh"

readonly USAGE="usage: genesis_coordinator.sh <rights|offer|prepare|execute> [arguments]"
# The record time must be within the ledger time tolerance of the execution time. Start a little after it.
readonly EXECUTE_AFTER_SECONDS=5
readonly EXECUTE_LATEST_SECONDS=45
# `execute` gets a new admin token this long before it submits. The wait before it can be longer than a token lives.
readonly NEW_TOKEN_SECONDS_BEFORE_EXECUTE=30
readonly MAX_PREPARE_AHEAD_MINUTES=1380
step="${1:?$USAGE}"
shift
load_config
load_parties
require_vars OPERATOR_PARTY
check_party_id OPERATOR_PARTY "$OPERATOR_PARTY"
user_id="$(token_subject admin)"

# operator_offers: the active offers of the operator for this guardianGovernance, as the operator sees them.
operator_offers() {
  active_contracts admin "$OPERATOR_PARTY" "$GENESIS_OFFER_TEMPLATE" |
    jq -c --arg operator "$OPERATOR_PARTY" --arg gg "$GG_PARTY" \
      '[.[] | select(.createArgument.operator == $operator and .createArgument.parameters.guardianGovernance == $gg)]'
}

# the_offer <parameters-json>: the one active offer. Its parameters are the agreed parameters.
the_offer() {
  local offers offer
  offers="$(operator_offers)" || die "cannot read the active offers"
  offer="$(jq -ec 'if length == 1 then .[0] else error("expected one active offer, found \(length)") end' <<<"$offers")" ||
    die "the operator does not have exactly one active offer for $GG_PARTY"
  check_offer_carries_parameters "$offer" "$1"
  printf '%s\n' "$offer"
}

case "$step" in
  rights)
    [[ $# -eq 0 ]] || die "$USAGE"
    api admin POST "/v2/users/$(jq -rn --arg id "$user_id" '$id | @uri')/rights" "$(jq -n --arg user "$user_id" \
      --arg gg "$GG_PARTY" --arg fee "$FEE_CUSTODY_PARTY" --arg ntt "$NTT_CUSTODY_PARTY" '{userId: $user, identityProviderId: "",
        rights: [$gg, $fee, $ntt | {kind: {CanReadAs: {value: {party: .}}}}, {kind: {CanExecuteAs: {value: {party: .}}}}]}')" > /dev/null ||
      die "cannot grant the rights to $user_id"
    log "the user $user_id has CanReadAs and CanExecuteAs for guardianGovernance, feeCustody and nttCustody"
    ;;
  offer)
    [[ $# -eq 1 ]] || die "$USAGE"
    parameters="$(read_genesis_parameters "$1")"
    check_first_genesis_parameters "$parameters"
    offers="$(operator_offers)" || die "cannot read the active offers"
    if [[ "$(jq length <<<"$offers")" -eq 0 ]]; then
      api admin POST /v2/commands/submit-and-wait "$(jq -n --arg commandId "genesis-offer-$(date -u +%Y%m%dT%H%M%SZ)" \
        --arg operator "$OPERATOR_PARTY" --arg user "$user_id" --arg synchronizerId "$LOGICAL_SYNCHRONIZER_ID" \
        --arg templateId "$GENESIS_OFFER_TEMPLATE" --argjson parameters "$parameters" '{
          commands: [{CreateCommand: {templateId: $templateId, createArguments: {operator: $operator, parameters: $parameters}}}],
          commandId: $commandId, actAs: [$operator], readAs: [], userId: $user, synchronizerId: $synchronizerId}')" > /dev/null ||
        die "the offer was not created"
      log "created the WormholeGenesisOffer"
    fi
    offer="$(the_offer "$parameters")"
    echo "WormholeGenesisOffer $(jq -r .contractId <<<"$offer")"
    echo "parameter digest $(genesis_parameters_digest "$parameters")"
    ;;
  prepare)
    [[ $# -eq 2 ]] || die "$USAGE"
    [[ "$2" =~ ^[1-9][0-9]*$ ]] && (( $2 <= MAX_PREPARE_AHEAD_MINUTES )) || die "<minutes> is not 1 to $MAX_PREPARE_AHEAD_MINUTES"
    execute_at_epoch=$(( $(date -u +%s) + $2 * 60 ))
    execute_at="$(jq -rn --argjson epoch "$execute_at_epoch" '$epoch | todate')"
    parameters="$(read_genesis_parameters "$1")"
    check_first_genesis_parameters "$parameters"
    offer="$(the_offer "$parameters")"
    offer_contract_id="$(jq -r .contractId <<<"$offer")"
    request_file="$WORK_DIR/genesis-request.json"
    [[ ! -e "$request_file" ]] || die "$request_file exists. Move it away to prepare again."
    command_id="genesis-accept-$(date -u +%Y%m%dT%H%M%SZ)"
    prepared="$(api admin POST /v2/interactive-submission/prepare "$(jq -n --arg commandId "$command_id" --arg user "$user_id" \
      --arg gg "$GG_PARTY" --arg fee "$FEE_CUSTODY_PARTY" --arg ntt "$NTT_CUSTODY_PARTY" --arg synchronizerId "$LOGICAL_SYNCHRONIZER_ID" \
      --arg templateId "$GENESIS_OFFER_TEMPLATE" --arg contractId "$offer_contract_id" --argjson parameters "$parameters" \
      --arg executeAt "$execute_at" '{
        commandId: $commandId, userId: $user, actAs: [$gg, $fee, $ntt], readAs: [], synchronizerId: $synchronizerId,
        minLedgerTime: {time: {MinLedgerTimeAbs: {value: $executeAt}}},
        packageIdSelectionPreference: [], verboseHashing: false, prefetchContractKeys: [], disclosedContracts: [],
        commands: [{ExerciseCommand: {templateId: $templateId, contractId: $contractId, choice: "AcceptGenesis",
          choiceArgument: {agreedParameters: $parameters}}}]}')")" ||
      die "prepare of AcceptGenesis failed. On HTTP 403, run: genesis_coordinator.sh rights"
    (umask 077 && jq -n --arg commandId "$command_id" --arg offerContractId "$offer_contract_id" --argjson parameters "$parameters" \
      --argjson prepared "$prepared" --arg preparedAt "$(date -u +%Y-%m-%dT%H:%M:%SZ)" --arg executeAt "$execute_at" '{
        version: 1, commandId: $commandId, preparedAt: $preparedAt, executeAt: $executeAt, offerContractId: $offerContractId, parameters: $parameters,
        preparedTransaction: $prepared.preparedTransaction,
        preparedTransactionHash: $prepared.preparedTransactionHash,
        hashingSchemeVersion: $prepared.hashingSchemeVersion}' > "$request_file")
    echo "parameter digest $(genesis_parameters_digest "$parameters")"
    log "send $request_file to each guardian. Each guardian signs before $execute_at. Then run execute at that time."
    ;;
  execute)
    [[ $# -ge 2 ]] || die "$USAGE"
    request_file="$1"
    shift
    check_genesis_request_shape "$request_file"
    result_file="$WORK_DIR/genesis-result.json"
    [[ ! -e "$result_file" ]] || die "$result_file exists: this genesis was executed"
    request_hash_hex="$(base64_to_hex "$(jq -r .preparedTransactionHash "$request_file")")"
    namespace_threshold="$(jq -er '.namespaceThreshold' "$PARTIES_FILE")"
    # The signature list is about 60 KB at 13 signatures. It goes through files: Linux limits one argument to 128 KiB.
    signatures_file="$SESSION_DIR/genesis-signatures.json"
    printf '[]\n' > "$signatures_file"
    for response_file in "$@"; do
      check_genesis_response_shape "$response_file" "$request_hash_hex" "$PARTIES_FILE"
      jq -c --slurpfile response "$response_file" --rawfile signature <(hex_to_base64 "$(jq -r .signature "$response_file")") \
        '. + [{format: "SIGNATURE_FORMAT_CONCAT", signature: $signature, signedBy: $response[0].ownerFingerprint,
          signingAlgorithmSpec: "SIGNING_ALGORITHM_SPEC_ML_DSA_65"}]' "$signatures_file" > "$signatures_file.next"
      mv -f "$signatures_file.next" "$signatures_file"
    done
    signatures="$(jq -c '{count: length, signers: [.[].signedBy]}' "$signatures_file")"
    jq -e '.signers | length == (unique | length)' <<<"$signatures" > /dev/null || die "two responses are of the same owner key"
    [[ "$(jq .count <<<"$signatures")" -ge "$namespace_threshold" ]] ||
      die "$(jq .count <<<"$signatures") responses, the namespace threshold is $namespace_threshold"
    execute_at_epoch="$(jq -er '.executeAt | fromdateiso8601' "$request_file")" || die "the request has no valid executeAt"
    wait_seconds=$(( execute_at_epoch + EXECUTE_AFTER_SECONDS - $(date -u +%s) ))
    (( wait_seconds <= MAX_PREPARE_AHEAD_MINUTES * 60 )) || die "the execution time is more than $MAX_PREPARE_AHEAD_MINUTES minutes away"
    (( wait_seconds > EXECUTE_AFTER_SECONDS - EXECUTE_LATEST_SECONDS )) ||
      die "the execution time $(jq -r .executeAt "$request_file") has passed. Prepare and sign again."
    if (( wait_seconds > NEW_TOKEN_SECONDS_BEFORE_EXECUTE )); then
      log "wait $wait_seconds s for the execution time $(jq -r .executeAt "$request_file")"
      sleep $(( wait_seconds - NEW_TOKEN_SECONDS_BEFORE_EXECUTE ))
    fi
    # A token request that fails stops the script here, before the execution time. Then run execute again.
    forget_tokens
    auth_header_file admin > /dev/null
    wait_seconds=$(( execute_at_epoch + EXECUTE_AFTER_SECONDS - $(date -u +%s) ))
    if (( wait_seconds > 0 )); then
      sleep "$wait_seconds"
    fi
    # The three genesis parties have the same owner keys, so each owner signature counts for each party.
    executed="$(api admin POST /v2/interactive-submission/executeAndWaitForTransaction "$(jq -n \
      --slurpfile request "$request_file" --arg hashingSchemeVersion "$(jq -r .hashingSchemeVersion "$request_file")" \
      --arg submissionId "$(jq -r .commandId "$request_file")-execute" --arg user "$user_id" --slurpfile signatures "$signatures_file" \
      --arg gg "$GG_PARTY" --arg fee "$FEE_CUSTODY_PARTY" --arg ntt "$NTT_CUSTODY_PARTY" '{
        preparedTransaction: $request[0].preparedTransaction, hashingSchemeVersion: $hashingSchemeVersion, submissionId: $submissionId, userId: $user,
        deduplicationPeriod: {Empty: {}},
        partySignatures: {signatures: [$gg, $fee, $ntt | {party: ., signatures: $signatures[0]}]},
        transactionFormat: {transactionShape: "TRANSACTION_SHAPE_LEDGER_EFFECTS", eventFormat: {verbose: false, filtersByParty:
          {($gg): {cumulative: [{identifierFilter: {WildcardFilter: {value: {includeCreatedEventBlob: false}}}}]}}}}}')")" ||
      die "AcceptGenesis was rejected. The offer stays active: prepare and sign again."
    (umask 077 && jq '{updateId: .transaction.updateId, offset: .transaction.offset, recordTime: .transaction.recordTime,
      created: [.transaction.events[] | .CreatedEvent? // empty | {templateId, contractId}]}' <<<"$executed" > "$result_file")
    jq . "$result_file"
    log "genesis is committed. Ask each guardian to run: genesis.sh verify <parameters.json>"
    ;;
  *) die "$USAGE" ;;
esac
