#!/usr/bin/env bash
# The party setup ceremony: the decentralized namespace of the guardian owner keys, and the parties
# guardianGovernance, feeCustody, nttCustody and onboardingFeeAdmin in it, each hosted on every guardian participant at Confirmation.
# Runbook: docs/canton_guardian_operations.md, Sections 2, 4.1, 4.2 and 5.1.
#
# Each guardian runs its own steps against its own participant, with its own signer. Only files move between the
# guardians and the coordinator. No file holds a private key.
#
# Usage: party_setup.sh <step> [arguments]
#
# Guardian steps:
#   info                      Write $WORK_DIR/guardian-info.json: your participant id and your owner public key.
#                             Send this file to the coordinator.
#   review <request.json>     Check the request of the coordinator against the rules of the runbook. Write the hashes
#                             that your owner key signs to $WORK_DIR/party-setup-hashes.json. Signs nothing.
#   sign <request.json>       Check the request again. Sign each hash with your owner key. Add the consent of your
#                             participant to host each party. Write $WORK_DIR/party-setup-response.json.
#                             Send this file to the coordinator.
#   verify <request.json>     After the coordinator loaded the transactions: compare the topology on your participant
#                             with the plan. Write $WORK_DIR/parties.json, which the later scripts read.
#
# Coordinator steps:
#   request <info.json>...    Build the plan from the info file of each guardian and write
#                             $WORK_DIR/party-setup-request.json. Needs NAMESPACE_THRESHOLD and CONFIRMATION_THRESHOLD.
#                             Send this file to each guardian.
#   load <request.json> <response.json>...
#                             Join the signatures and load the transactions. Needs the response of every guardian.
#                             A rerun loads only the transactions that are not effective.
#
# Owner signer (review needs none):
#   OWNER_SIGNER_ARGV in guardian.env runs your signer for each hash. For a signer that you cannot run from a script,
#   sign the hashes of party-setup-hashes.json out of band and set OWNER_SIGNATURES_FILE to a JSON object
#   {"<hash hex>": "<signature hex>"}.
set -euo pipefail
# shellcheck source=lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

readonly USAGE="usage: party_setup.sh <info|review|sign|verify|request|load> [arguments]"
step="${1:?$USAGE}"
shift
load_config

readonly PARTY_SETUP_SCRIPTS=("$GUARDIAN_CONSOLE_DIR/party_setup_lib.canton" "$GUARDIAN_CONSOLE_DIR/party_setup.canton")
# A signer with a person in the loop can need the whole signer time limit for each of the six hashes.
readonly SIGN_TIMEOUT_SECONDS=$(( OWNER_SIGNER_MAX_SECONDS * 6 + 600 ))

# comma_separated_files <file>...: the absolute paths, joined with commas.
comma_separated_files() {
  local file joined=""
  for file in "$@"; do
    [[ -f "$file" ]] || die "$file is not a file"
    [[ "$file" != *,* ]] || die "the file name $file holds a comma"
    joined+="${joined:+,}$(cd "$(dirname "$file")" && pwd)/$(basename "$file")"
  done
  printf '%s\n' "$joined"
}

# request_file <argument>: the absolute path of the request.
request_file() {
  [[ $# -eq 1 ]] || die "$USAGE"
  comma_separated_files "$1"
}

case "$step" in
  info)
    [[ $# -eq 0 ]] || die "$USAGE"
    require_vars OWNER_PUBLIC_KEY_FILE
    export PARTY_SETUP_STEP=info GUARDIAN_NAME OWNER_PUBLIC_KEY_FILE GUARDIAN_INFO_FILE="$WORK_DIR/guardian-info.json"
    run_console 600 party-setup-info "${PARTY_SETUP_SCRIPTS[@]}"
    log "send $GUARDIAN_INFO_FILE to the coordinator"
    ;;
  review)
    require_vars OWNER_PUBLIC_KEY_FILE
    REQUEST_FILE="$(request_file "$@")"
    export PARTY_SETUP_STEP=review GUARDIAN_NAME OWNER_PUBLIC_KEY_FILE REQUEST_FILE HASHES_FILE="$WORK_DIR/party-setup-hashes.json"
    run_console 600 party-setup-review "${PARTY_SETUP_SCRIPTS[@]}"
    log "compare the plan digest and each line above with the other guardians before you sign"
    ;;
  sign)
    require_vars OWNER_PUBLIC_KEY_FILE
    [[ -n "${OWNER_SIGNATURES_FILE:-}" || -n "${OWNER_SIGNER_ARGV:-}" ]] || die "set OWNER_SIGNER_ARGV or OWNER_SIGNATURES_FILE"
    REQUEST_FILE="$(request_file "$@")"
    RESPONSE_FILE="$WORK_DIR/party-setup-response.json"
    # Before the signer runs: a signature that the script cannot write is lost.
    [[ ! -e "$RESPONSE_FILE" ]] || die "$RESPONSE_FILE exists. Move it away to sign again."
    export GUARDIAN_NAME OWNER_PUBLIC_KEY_FILE REQUEST_FILE RESPONSE_FILE
    export OWNER_SIGNER_ARGV="${OWNER_SIGNER_ARGV:-}" OWNER_SIGNATURES_FILE="${OWNER_SIGNATURES_FILE:-}" OWNER_SIGNER_MAX_SECONDS
    if [[ -z "$OWNER_SIGNATURES_FILE" ]]; then
      # The signer can run for longer than the admin token of a console session lives, and the consent of your
      # participant comes after your owner signatures. Thus the signer has a session of its own. The next session
      # has a new token and reads the signatures from a file.
      export OWNER_SIGNATURES_OUTPUT_FILE="$SESSION_DIR/owner-signatures.json"
      PARTY_SETUP_STEP=owner-sign run_console "$SIGN_TIMEOUT_SECONDS" party-setup-owner-sign "${PARTY_SETUP_SCRIPTS[@]}"
      OWNER_SIGNATURES_FILE="$OWNER_SIGNATURES_OUTPUT_FILE"
    fi
    PARTY_SETUP_STEP=sign run_console 600 party-setup-sign "${PARTY_SETUP_SCRIPTS[@]}"
    log "send $RESPONSE_FILE to the coordinator"
    ;;
  verify)
    require_vars OWNER_PUBLIC_KEY_FILE
    REQUEST_FILE="$(request_file "$@")"
    export PARTY_SETUP_STEP=verify GUARDIAN_NAME OWNER_PUBLIC_KEY_FILE REQUEST_FILE PARTIES_FILE="$WORK_DIR/parties.json"
    run_console 600 party-setup-verify "${PARTY_SETUP_SCRIPTS[@]}"
    log "compare the four party ids of $PARTIES_FILE with the other guardians"
    jq -r '.parties[]' "$PARTIES_FILE"
    ;;
  request)
    [[ $# -ge 1 ]] || die "$USAGE"
    require_vars NAMESPACE_THRESHOLD CONFIRMATION_THRESHOLD
    GUARDIAN_INFO_FILES="$(comma_separated_files "$@")"
    export PARTY_SETUP_STEP=request GUARDIAN_INFO_FILES NAMESPACE_THRESHOLD CONFIRMATION_THRESHOLD REQUEST_FILE="$WORK_DIR/party-setup-request.json"
    run_console 600 party-setup-request "${PARTY_SETUP_SCRIPTS[@]}"
    log "send $REQUEST_FILE to each guardian"
    ;;
  load)
    [[ $# -ge 2 ]] || die "$USAGE"
    REQUEST_FILE="$(comma_separated_files "$1")"
    shift
    RESPONSE_FILES="$(comma_separated_files "$@")"
    export PARTY_SETUP_STEP=load REQUEST_FILE RESPONSE_FILES
    run_console 1800 party-setup-load "${PARTY_SETUP_SCRIPTS[@]}"
    log "ask each guardian to run: party_setup.sh verify <request.json>"
    ;;
  *) die "$USAGE" ;;
esac
