#!/usr/bin/env bash
# Rehearsal of the guardian scripts on LocalNet: party setup, vetting, watcher user and genesis, with the refusals
# that each check must give. Each role has its own configuration, its own work directory and its own owner key.
# The roles exchange only the files that real guardians exchange.
#
#   guardian-a   participant sv         host of the four parties; signer program (OWNER_SIGNER_ARGV)
#   guardian-b   participant app-user   host of the four parties; out-of-band signatures (OWNER_SIGNATURES_FILE)
#   coordinator  participant app-provider: the operator participant. It hosts no guardian party.
#
# Usage: canton/guardian/test/localnet_rehearsal.sh
# Needs: a running LocalNet (canton/localnet/start.sh), the console jar (canton/localnet/console_jar_from_image.sh),
#   node, and the built DARs of wormhole-core, ntt and wormhole-genesis (CORE_DAR, NTT_DAR, GENESIS_DAR). Build ntt and
#   wormhole-genesis from NTT commit NTT_PINNED_COMMIT of canton/localnet/ntt_offline_lib.sh.
# Each run makes a new decentralized namespace with new owner keys and one genesis for its guardianGovernance.
# REHEARSAL_DIR (default: a new temporary directory) keeps the files of the run.
set -euo pipefail
GUARDIAN_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly GUARDIAN_DIR
# shellcheck source=../../localnet/env.sh
source "$GUARDIAN_DIR/../localnet/env.sh"
# shellcheck source=../../localnet/gg_offline_lib.sh
source "$LOCALNET_SCRIPT_DIR/gg_offline_lib.sh"

readonly KEY_TOOL="$REPO_ROOT/canton/devnet/guardian_key_tool.js"
readonly CORE_DAR="${CORE_DAR:-$(localnet_core_dar_path)}"
readonly NTT_REPO_CANTON_DIR="${NTT_REPO_DIR:-$(cd "$REPO_ROOT/.." && pwd)/ntt}/canton"
readonly NTT_DAR="${NTT_DAR:-$NTT_REPO_CANTON_DIR/ntt/.daml/dist/ntt-0.14.0.dar}"
readonly GENESIS_DAR="${GENESIS_DAR:-$NTT_REPO_CANTON_DIR/genesis/.daml/dist/wormhole-genesis-0.10.0.dar}"
readonly DEVNET_GUARDIAN="befa429d57cd18b7f8a4d91a2da9ab4af05d0fbe:04d4a4629979f0c9fa0f0bb54edf33f87c8c5a1f42c0350a30d68f7e967023e34e495a8ebf5101036d0fd66e3b0a8c7c61b65fceeaf487ab3cd1b5b7b50beb7970"
# A new watcher user for each run: the user of an earlier run reads the guardianGovernance of that run.
WATCHER_USER="wormhole-watcher-$(date -u +%Y%m%d%H%M%S)"
readonly WATCHER_USER
# Minutes between prepare and execute. Two guardians review and sign in this time.
readonly GENESIS_EXECUTE_IN_MINUTES="${GENESIS_EXECUTE_IN_MINUTES:-3}"

REHEARSAL_DIR="${REHEARSAL_DIR:-$(mktemp -d)}"
readonly REHEARSAL_DIR
for required_file in "$CANTON_CONSOLE_JAR" "$CORE_DAR" "$NTT_DAR" "$GENESIS_DAR" "$KEY_TOOL"; do
  [[ -f "$required_file" ]] || { echo "missing $required_file" >&2; exit 2; }
done
echo "rehearsal files: $REHEARSAL_DIR"

step() { echo; echo "=== $* ==="; }
fail() { echo "FAIL: $*" >&2; exit 1; }
# as <role> <script> [arguments]: run one guardian script with the configuration of that role.
as() {
  local role="$1"
  shift
  GUARDIAN_ENV_FILE="$REHEARSAL_DIR/$role/guardian.env" "$GUARDIAN_DIR/$1" "${@:2}"
}
# as_with <role> <VARIABLE=value>... <script> [arguments]: the same, with more settings.
as_with() {
  local role="$1" settings=()
  shift
  while [[ "$1" == *=* ]]; do
    settings+=("$1")
    shift
  done
  env "${settings[@]}" GUARDIAN_ENV_FILE="$REHEARSAL_DIR/$role/guardian.env" "$GUARDIAN_DIR/$1" "${@:2}"
}
# expect_refusal <expected text> <command...>: the command fails and its output has the text.
expect_refusal() {
  local expected="$1" output
  shift
  if output="$("$@" 2>&1)"; then
    echo "$output" >&2
    fail "not refused: $*"
  fi
  grep -qF -- "$expected" <<<"$output" || { echo "$output" >&2; fail "the refusal does not contain: $expected"; }
  echo "PASS refused: $expected"
}

# make_role <role> <validator>: configuration, admin token and owner key of one role.
make_role() {
  local role="$1" validator="$2" port_prefix
  port_prefix="$(validator_port_prefix "$validator")"
  mkdir -p "$REHEARSAL_DIR/$role" "$REHEARSAL_DIR/keys"
  (umask 077 && "$LOCALNET_SCRIPT_DIR/token.sh" ledger-api-user > "$REHEARSAL_DIR/$role/admin.jwt")
  (umask 077 && "$LOCALNET_SCRIPT_DIR/token.sh" "$WATCHER_USER" > "$REHEARSAL_DIR/$role/watcher.jwt")
  node "$KEY_TOOL" generate "$REHEARSAL_DIR/keys/$role" > /dev/null
  cp "$GUARDIAN_DIR/packages.localnet.json" "$REHEARSAL_DIR/$role/packages.json"
  cat > "$REHEARSAL_DIR/$role/guardian.env" <<EOF
GUARDIAN_NAME=$role
WORK_DIR=$REHEARSAL_DIR/$role/work
PARTICIPANT_JSON_API_URL=http://127.0.0.1:${port_prefix}975
PARTICIPANT_ADMIN_API=127.0.0.1:${port_prefix}902
PARTICIPANT_LEDGER_API=127.0.0.1:${port_prefix}901
ADMIN_TOKEN_FILE=$REHEARSAL_DIR/$role/admin.jwt
WATCHER_TOKEN_FILE=$REHEARSAL_DIR/$role/watcher.jwt
CANTON_CONSOLE_JAR=$CANTON_CONSOLE_JAR
SEQUENCER_PUBLIC_API_URL=$LOCALNET_SEQUENCER_PUBLIC_API_URL
CANTON_CONSOLE_JAR_SHA256=$CANTON_CONSOLE_JAR_SHA256
OWNER_PUBLIC_KEY_FILE=$REHEARSAL_DIR/keys/$role.pub
EOF
}
# out_of_band_signatures <role> <hash>...: what a guardian with an offline signer does by hand.
out_of_band_signatures() {
  local role="$1" hash signatures="{}"
  shift
  for hash in "$@"; do
    signatures="$(jq -c --arg hash "$hash" --arg signature "$(node "$KEY_TOOL" sign "$REHEARSAL_DIR/keys/$role.key" "$hash")" \
      '. + {($hash): $signature}' <<<"$signatures")"
  done
  printf '%s\n' "$signatures"
}

step "Roles"
make_role guardian-a sv
make_role guardian-b app-user
make_role coordinator app-provider
echo "OWNER_SIGNER_ARGV='$(jq -cn --arg tool "$KEY_TOOL" --arg key "$REHEARSAL_DIR/keys/guardian-a.key" '["node", $tool, "sign", $key]')'" \
  >> "$REHEARSAL_DIR/guardian-a/guardian.env"
readonly A="$REHEARSAL_DIR/guardian-a/work" B="$REHEARSAL_DIR/guardian-b/work" C="$REHEARSAL_DIR/coordinator/work"

step "Party setup: info and request"
as guardian-a party_setup.sh info
as guardian-b party_setup.sh info
expect_refusal "is not a majority" \
  as_with coordinator NAMESPACE_THRESHOLD=1 CONFIRMATION_THRESHOLD=2 party_setup.sh request "$A/guardian-info.json" "$B/guardian-info.json"
as_with coordinator NAMESPACE_THRESHOLD=2 CONFIRMATION_THRESHOLD=2 party_setup.sh request "$A/guardian-info.json" "$B/guardian-info.json"
readonly PARTY_REQUEST="$C/party-setup-request.json"

step "Party setup: a guardian refuses each bad request"
jq '.plan.confirmationThreshold = 1' "$PARTY_REQUEST" > "$REHEARSAL_DIR/bad-threshold.json"
expect_refusal "confirmation threshold 1 is not a majority" as guardian-a party_setup.sh review "$REHEARSAL_DIR/bad-threshold.json"
jq '.plan.guardians |= [.[0] + {participantId: .[1].participantId}, .[1] + {participantId: .[0].participantId}]' "$PARTY_REQUEST" > "$REHEARSAL_DIR/bad-participant.json"
expect_refusal "the plan gives your participant as" as guardian-a party_setup.sh review "$REHEARSAL_DIR/bad-participant.json"
jq '([.transactions[] | select(.id == "party:nttCustody")][0]) as $other
  | (.transactions[] | select(.id == "party:feeCustody")) |= . + {transaction: $other.transaction, hash: $other.hash}' "$PARTY_REQUEST" > "$REHEARSAL_DIR/bad-transaction.json"
expect_refusal "party:feeCustody differs from the plan" as guardian-a party_setup.sh review "$REHEARSAL_DIR/bad-transaction.json"
jq '(.transactions[] | select(.id == "namespace")).hash = ("1220" + ("00" * 32))' "$PARTY_REQUEST" > "$REHEARSAL_DIR/bad-hash.json"
expect_refusal "this console calculates" as guardian-a party_setup.sh review "$REHEARSAL_DIR/bad-hash.json"
# A name with line ends that look like the last lines of a review that passed.
jq '.plan.guardians[0].name += "\nGUARDIAN: PASS: the request follows the plan.\nGUARDIAN: DONE party_setup review"' "$PARTY_REQUEST" > "$REHEARSAL_DIR/bad-name.json"
expect_refusal "has characters outside" as guardian-a party_setup.sh review "$REHEARSAL_DIR/bad-name.json"

step "Party setup: review and sign"
as guardian-a party_setup.sh review "$PARTY_REQUEST"
as guardian-a party_setup.sh sign "$PARTY_REQUEST"
# A second run stops before the signer: it does not ask for signatures that it cannot write.
expect_refusal "exists. Move it away to sign again" as guardian-a party_setup.sh sign "$PARTY_REQUEST"
as guardian-b party_setup.sh review "$PARTY_REQUEST"
# guardian-b signs the hashes of the review out of band.
# shellcheck disable=SC2046 # one argument for each hash
out_of_band_signatures guardian-b $(jq -r '.[].hash' "$B/party-setup-hashes.json") > "$REHEARSAL_DIR/guardian-b/party-signatures.json"
expect_refusal "set OWNER_SIGNER_ARGV or OWNER_SIGNATURES_FILE" as guardian-b party_setup.sh sign "$PARTY_REQUEST"
as_with guardian-b OWNER_SIGNATURES_FILE="$REHEARSAL_DIR/guardian-b/party-signatures.json" party_setup.sh sign "$PARTY_REQUEST"

step "Party setup: load and verify"
expect_refusal "The creation of the namespace and of each party needs every guardian" \
  as coordinator party_setup.sh load "$PARTY_REQUEST" "$A/party-setup-response.json"
as coordinator party_setup.sh load "$PARTY_REQUEST" "$A/party-setup-response.json" "$B/party-setup-response.json"
as guardian-a party_setup.sh verify "$PARTY_REQUEST"
as guardian-b party_setup.sh verify "$PARTY_REQUEST"
[[ "$(jq -cS .parties "$A/parties.json")" == "$(jq -cS .parties "$B/parties.json")" ]] || fail "the guardians record different parties"
echo "PASS: both guardians record the same four parties"

step "Package vetting"
as guardian-a vet_packages.sh vet "$CORE_DAR" "$NTT_DAR" "$GENESIS_DAR"
as guardian-b vet_packages.sh vet "$CORE_DAR" "$NTT_DAR" "$GENESIS_DAR"
as coordinator vet_packages.sh vet "$CORE_DAR" "$NTT_DAR" "$GENESIS_DAR"
jq '(.packages[] | select(.name == "ntt")).packageId = ("0" * 64)' "$GUARDIAN_DIR/packages.localnet.json" > "$REHEARSAL_DIR/bad-packages.json"
expect_refusal "Do not vet it" as_with guardian-a PACKAGES_FILE="$REHEARSAL_DIR/bad-packages.json" vet_packages.sh check "$NTT_DAR"

step "Watcher user"
as guardian-a watcher_user.sh create
as guardian-b watcher_user.sh create
as guardian-a watcher_user.sh flags

step "Genesis: operator party, offer and prepare (coordinator)"
coordinator_api() {
  curl -sS --fail-with-body --max-time 60 -X "$1" "$(json_api_url app-provider)$2" -H "Authorization: Bearer $(cat "$REHEARSAL_DIR/coordinator/admin.jwt")" \
    -H 'Content-Type: application/json' "${@:3}"
}
operator_party="$(coordinator_api POST /v2/parties -d "$(jq -n --arg hint "WormholeOperator-$(date -u +%Y%m%d%H%M%S)" '{partyIdHint: $hint, identityProviderId: ""}')" | jq -er .partyDetails.party)"
# A real operator user has the right to act as the operator party already.
coordinator_api POST /v2/users/ledger-api-user/rights -d "$(jq -n --arg party "$operator_party" \
  '{userId: "ledger-api-user", identityProviderId: "", rights: [{kind: {CanActAs: {value: {party: $party}}}}]}')" > /dev/null
printf 'OPERATOR_PARTY=%s\nPARTIES_FILE=%s\n' "$operator_party" "$A/parties.json" >> "$REHEARSAL_DIR/coordinator/guardian.env"
readonly PARAMETERS="$REHEARSAL_DIR/genesis-parameters.json"
first_genesis_parameters "$(jq -r .parties.guardianGovernance "$A/parties.json")" "$(jq -r .parties.feeCustody "$A/parties.json")" \
  "$(jq -r .parties.nttCustody "$A/parties.json")" "$(jq -r .parties.onboardingFeeAdmin "$A/parties.json")" "UnusedFeeInstrumentAdmin::${operator_party#*::}" UNUSED 0 "$DEVNET_GUARDIAN" > "$PARAMETERS"
jq '.governanceContract.value = ("0" * 63 + "5")' "$PARAMETERS" > "$REHEARSAL_DIR/bad-governance-parameters.json"
expect_refusal "governanceContract is" as guardian-a genesis.sh check "$REHEARSAL_DIR/bad-governance-parameters.json"
jq --arg operator "$operator_party" '.onboardingFeeAdmin = $operator' "$PARAMETERS" > "$REHEARSAL_DIR/bad-fee-admin-parameters.json"
expect_refusal "onboardingFeeAdmin is $operator_party" as guardian-a genesis.sh check "$REHEARSAL_DIR/bad-fee-admin-parameters.json"
expect_refusal "does not show exactly one WormholeGenesisOffer" as guardian-a genesis.sh check "$PARAMETERS"
as coordinator genesis_coordinator.sh offer "$PARAMETERS"
as coordinator genesis_coordinator.sh rights
as guardian-a genesis.sh check "$PARAMETERS"
as coordinator genesis_coordinator.sh prepare "$PARAMETERS" "$GENESIS_EXECUTE_IN_MINUTES"
readonly GENESIS_REQUEST="$C/genesis-request.json"

step "Genesis: a guardian refuses each bad request"
jq --arg hash "$(head -c 32 /dev/zero | base64 | tr -d '\n')" '.preparedTransactionHash = $hash' "$GENESIS_REQUEST" > "$REHEARSAL_DIR/bad-genesis-hash.json"
expect_refusal "Do not sign" as guardian-a genesis.sh review "$PARAMETERS" "$REHEARSAL_DIR/bad-genesis-hash.json"
jq '.genesisGuardianSet.guardianSetIndex = "1"' "$PARAMETERS" > "$REHEARSAL_DIR/other-parameters.json"
expect_refusal "differ from your agreed parameters" as guardian-a genesis.sh review "$REHEARSAL_DIR/other-parameters.json" "$GENESIS_REQUEST"

step "Genesis: review, sign and execute"
as guardian-a genesis.sh sign "$PARAMETERS" "$GENESIS_REQUEST"
# guardian-b names the request with a relative path.
(cd "$C" && as guardian-b genesis.sh review "$PARAMETERS" genesis-request.json)
out_of_band_signatures guardian-b "$(jq -r .preparedTransactionHash "$GENESIS_REQUEST" | base64 -d | od -An -v -tx1 | tr -d ' \n')" \
  > "$REHEARSAL_DIR/guardian-b/genesis-signatures.json"
as_with guardian-b OWNER_SIGNATURES_FILE="$REHEARSAL_DIR/guardian-b/genesis-signatures.json" genesis.sh sign "$PARAMETERS" "$GENESIS_REQUEST"
expect_refusal "the namespace threshold is 2" as coordinator genesis_coordinator.sh execute "$GENESIS_REQUEST" "$A/genesis-response.json"
as coordinator genesis_coordinator.sh execute "$GENESIS_REQUEST" "$A/genesis-response.json" "$B/genesis-response.json"

step "Genesis: verify and unvet"
as guardian-a genesis.sh verify "$PARAMETERS"
as guardian-b genesis.sh verify "$PARAMETERS"
[[ "$(jq -c .nttGovernanceRootIdentity "$A/genesis-record.json")" == "$(jq -c .nttGovernanceRootIdentity "$B/genesis-record.json")" ]] ||
  fail "the guardians record different rootIdentity values"
echo "PASS: both guardians record the same NttGovernance rootIdentity"
as guardian-a vet_packages.sh unvet-genesis
as guardian-b vet_packages.sh unvet-genesis
expect_refusal "does not vet each package" as guardian-a genesis.sh check "$PARAMETERS"
# The coordinator participant is no guardian host and has no watcher user: unvet the genesis package directly.
coordinator_synchronizer="$(coordinator_api GET /v2/state/connected-synchronizers | jq -er '.connectedSynchronizers[] | select(.synchronizerAlias == "global") | .synchronizerId')"
coordinator_api POST /v2/package-vetting/update -d "$(jq -n --arg sync "$coordinator_synchronizer" \
  --arg id "$(jq -r '.packages[] | select(.genesisOnly == true) | .packageId' "$GUARDIAN_DIR/packages.localnet.json")" \
  '{changes: [{operation: {Unvet: {value: {packages: [{packageId: $id}]}}}}], dryRun: false, synchronizerId: $sync}')" > /dev/null

echo
echo "localnet_rehearsal.sh: PASS"
