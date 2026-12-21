#!/usr/bin/env bash
# Create the Ledger API user of the Canton watcher on your participant, with exactly one right:
# CanReadAs(guardianGovernance). Runbook: docs/canton_guardian_operations.md, Sections 4.1 (steps 5 and 6) and 8.
# The genesis checks and the emitter id scan read the ledger as this user too.
#
# Usage: watcher_user.sh <step>
#   create   Create the user, or check it when it exists. The user id is the `sub` claim of the watcher token.
#            Fails when the user has any other right.
#   flags    Print the guardiand flags of the Canton watcher for your participant.
#
# Precondition: party_setup.sh verify wrote $WORK_DIR/parties.json.
set -euo pipefail
# shellcheck source=lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

readonly USAGE="usage: watcher_user.sh <create|flags>"
step="${1:?$USAGE}"
[[ $# -eq 1 ]] || die "$USAGE"
load_config
load_parties

# watcher_user_id: WATCHER_USER_ID, or the sub claim of the watcher token.
watcher_user_id() {
  if [[ -n "${WATCHER_USER_ID:-}" ]]; then
    printf '%s\n' "$WATCHER_USER_ID"
  else
    token_subject watcher
  fi
}

# user_rights <user-id>: the rights of the user as a sorted JSON array of {right, party}.
user_rights() {
  api admin GET "/v2/users/$(jq -rn --arg id "$1" '$id | @uri')/rights" |
    jq -c '[.rights[]?.kind | to_entries[] | {right: .key, party: (.value.value.party // "")}] | sort'
}

case "$step" in
  create)
    user_id="$(watcher_user_id)" || exit 1
    # Ledger API user id characters (without the quote characters, which no OIDC subject needs).
    user_id_pattern='^[A-Za-z0-9@^$.!#+~_|:-]{1,128}$'
    [[ "$user_id" =~ $user_id_pattern ]] || die "the watcher user id '$user_id' is not a valid Ledger API user id"
    [[ "$user_id" != "$(token_subject admin)" ]] || die "the watcher client is the admin client; create a separate client for the watcher"
    http_status="$(curl -sS -o "$SESSION_DIR/watcher-user.out" -w '%{http_code}' --connect-timeout "$CURL_CONNECT_TIMEOUT_SECONDS" \
      --max-time "$CURL_MAX_TIME_SECONDS" -X POST "$PARTICIPANT_JSON_API_URL/v2/users" -H "@$(auth_header_file admin)" \
      -H 'Content-Type: application/json' -d "$(jq -n --arg id "$user_id" --arg gg "$GG_PARTY" '{
        user: {id: $id, primaryParty: "", isDeactivated: false, identityProviderId: ""},
        rights: [{kind: {CanReadAs: {value: {party: $gg}}}}]}')")"
    case "$http_status" in
      200) log "created the user $user_id" ;;
      409) log "the user $user_id exists" ;;
      *) die "create user $user_id: HTTP $http_status $(cat "$SESSION_DIR/watcher-user.out")" ;;
    esac
    # SECURITY: the watcher user must not act for a party and must not read feeCustody or nttCustody.
    expected_rights="$(jq -nc --arg gg "$GG_PARTY" '[{right: "CanReadAs", party: $gg}]')"
    actual_rights="$(user_rights "$user_id")" || die "cannot read the rights of $user_id"
    [[ "$actual_rights" == "$expected_rights" ]] ||
      die "the user $user_id has the rights $actual_rights, expected exactly $expected_rights. Remove the other rights."
    echo "PASS: the user $user_id has exactly CanReadAs($GG_PARTY)"
    # The watcher token must work for a read as guardianGovernance.
    api watcher GET /v2/state/ledger-end > /dev/null || die "the watcher token does not work on $PARTICIPANT_JSON_API_URL"
    echo "PASS: the watcher token reads the ledger end"
    ;;
  flags)
    PACKAGES_FILE="${PACKAGES_FILE:-$(dirname "$GUARDIAN_ENV_FILE")/packages.json}"
    [[ -f "$PACKAGES_FILE" ]] || die "$PACKAGES_FILE is missing"
    core_package="$(jq -ec '[.packages[] | select(.name == "wormhole-core-bridge")] | if length == 1 then .[0] else error("expected one wormhole-core-bridge") end' "$PACKAGES_FILE")" ||
      die "$PACKAGES_FILE has no single wormhole-core-bridge package"
    cat <<EOF
Canton watcher flags of guardiand (runbook Section 8). The connection uses TLS with the trust store of the host.
  --cantonRPC ${WATCHER_CANTON_RPC:-<host:port of the TLS endpoint of your Ledger API>}
  --cantonPackageID $(jq -r .packageId <<<"$core_package")
  --cantonPackageVersion $(jq -r .version <<<"$core_package")
  --cantonReadAsParty $GG_PARTY
  --cantonAuthTokenURL ${OIDC_TOKEN_URL:-<token endpoint of your OIDC provider>}
  --cantonAuthClientID ${WATCHER_CLIENT_ID:-<watcher client id>}
  --cantonAuthAudience ${OIDC_AUDIENCE:-<Ledger API audience of your participant; omit when your provider adds aud itself>}
Set the client secret in the environment variable GUARDIAND_CANTONAUTHCLIENTSECRET, not in a flag.
Leave the --cantonRetiringPackage* flags unset.
EOF
    ;;
  *) die "$USAGE" ;;
esac
