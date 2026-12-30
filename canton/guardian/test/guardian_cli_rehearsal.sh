#!/usr/bin/env bash
# Rehearsal of ./guardian: a local Canton network, three guardians that use only the runbook commands, and a
# coordinator on the participant of the super validator. Then a backup and a restore of one guardian.
#
# Usage: guardian_cli_rehearsal.sh <step>...   Steps: network up ceremony refusals fee-change gateway restore upgrade clean.
# Default: all but upgrade and clean. Step upgrade needs UPGRADE_TO, a newer Splice version.
# Needs: docker with 20 GB of memory, node 24.7 and openssl 3.5 or later (test keys), and
#   REHEARSAL_SPLICE_VERSION  the Splice version of the network and the nodes. Default: 0.10.6
#   LOCALNET_BUNDLE  docker-compose/localnet of the release bundle of that version
#   DAR_DIR          the DARs of wormhole-core, ntt and wormhole-genesis
#   REHEARSAL_DIR    an empty directory that keeps the state between steps
set -euo pipefail
GUARDIAN_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CANTON_DIR="$(cd "$GUARDIAN_DIR/.." && pwd)"
readonly GUARDIAN_DIR CANTON_DIR
readonly KEY_TOOL="$CANTON_DIR/devnet/guardian_key_tool.js"
readonly NETWORK_PROJECT=guardian-rehearsal
readonly GUARDIANS=(guardian-1 guardian-2 guardian-3)
readonly GUARDIAN_THAT_SIGNS_BY_HAND=guardian-2
readonly REHEARSAL_SPLICE_VERSION="${REHEARSAL_SPLICE_VERSION:-0.10.6}"
: "${LOCALNET_BUNDLE:?}" "${DAR_DIR:?}" "${REHEARSAL_DIR:?}"
mkdir -p "$REHEARSAL_DIR" && chmod 700 "$REHEARSAL_DIR"

step() { echo; echo "=== $* ($(date +%H:%M:%S)) ==="; }
fail() { echo "FAIL: $*" >&2; exit 1; }
guardian() { GUARDIAN_CONF="$REHEARSAL_DIR/$1.conf" "$GUARDIAN_DIR/guardian" "${@:2}"; }
work() { echo "$REHEARSAL_DIR/$1/work"; }
# for_each_guardian <function>: at the same time, as separate guardians work.
for_each_guardian() {
  local name pids=() pid status=0
  for name in "${GUARDIANS[@]}"; do "$1" "$name" > "$REHEARSAL_DIR/$name.$1.log" 2>&1 & pids+=("$!"); done
  for pid in "${pids[@]}"; do wait "$pid" || status=1; done
  for name in "${GUARDIANS[@]}"; do sed "s/^/[$name] /" "$REHEARSAL_DIR/$name.$1.log"; done
  [[ "$status" -eq 0 ]] || fail "$1"
}
# expect_refusal <expected text> <command...>
expect_refusal() {
  local expected="$1" output
  shift
  if output="$("$@" 2>&1)"; then echo "$output" >&2; fail "not refused: $*"; fi
  grep -qF -- "$expected" <<<"$output" || { echo "$output" >&2; fail "the refusal does not contain: $expected"; }
  echo "PASS refused: $expected"
}

localnet() {
  LOCALNET_DIR="$REHEARSAL_DIR/localnet" LOCALNET_ENV_DIR="$REHEARSAL_DIR/localnet/env" IMAGE_TAG="$REHEARSAL_SPLICE_VERSION" DOCKER_NETWORK="$NETWORK_PROJECT" \
    APP_PROVIDER_PROFILE=off APP_USER_PROFILE=off PARTY_HINT=rehearsal-localparty-1 DB_PORT=15432 \
    docker compose --project-name "$NETWORK_PROJECT" --env-file "$REHEARSAL_DIR/localnet/compose.env" --env-file "$REHEARSAL_DIR/localnet/env/common.env" \
    -f "$REHEARSAL_DIR/localnet/compose.yaml" -f "$REHEARSAL_DIR/localnet/rehearsal.yaml" --profile sv "$@"
}

run_network() {
  step "Local network with one super validator"
  if [[ ! -d "$REHEARSAL_DIR/localnet" ]]; then
    cp -R "$LOCALNET_BUNDLE" "$REHEARSAL_DIR/localnet"
    # The containers read these files as other users.
    chmod -R go+rX "$REHEARSAL_DIR/localnet"
    # The guardians reach the scan app by its container name.
    sed -i.bak 's#public-url="http://localhost:5012"#public-url="http://splice:5012"#' "$REHEARSAL_DIR/localnet/conf/splice/sv/app.conf"
    printf 'services:\n  splice:\n    ports: ["127.0.0.1:15012:5012", "127.0.0.1:15014:5014"]\n    networks: { default: { aliases: [splice] } }\n' \
      > "$REHEARSAL_DIR/localnet/rehearsal.yaml"
  fi
  localnet up -d --wait --wait-timeout 600 postgres canton splice
}

# make_guardian_key: prints <address>:<public key> of a new secp256k1 key. Needs OpenSSL 3.2 or later for Keccak.
make_guardian_key() {
  local public_key address
  public_key="$(openssl ecparam -name secp256k1 -genkey -noout | openssl ec -pubout -outform DER -conv_form uncompressed 2> /dev/null | od -An -v -tx1 | tr -d ' \n' | tail -c 130)"
  address="$(printf '%s' "${public_key:2}" | xxd -r -p | openssl dgst -keccak-256 -r | cut -c25-64)"
  [[ "$public_key" =~ ^04[0-9a-f]{128}$ && "$address" =~ ^[0-9a-f]{40}$ ]] || fail "cannot make a guardian key"
  echo "$address:$public_key"
}

write_guardian_settings() {
  local name="$1" index="$2" address
  if [[ "$name" == "$GUARDIAN_THAT_SIGNS_BY_HAND" ]]; then
    [[ -f "$REHEARSAL_DIR/$name.owner.pem" ]] || openssl genpkey -algorithm ML-DSA-65 -out "$REHEARSAL_DIR/$name.owner.pem"
    openssl pkey -in "$REHEARSAL_DIR/$name.owner.pem" -pubout -outform DER -out "$REHEARSAL_DIR/$name.owner.pub"
  else
    [[ -f "$REHEARSAL_DIR/$name.owner.key" ]] || node "$KEY_TOOL" generate "$REHEARSAL_DIR/$name.owner" > /dev/null
  fi
  address="$(cut -d: -f1 "$REHEARSAL_DIR/$name.guardian-key")"
  cat > "$REHEARSAL_DIR/$name.conf" <<CONF
NAME=$name
NETWORK=local
SPLICE_VERSION=$REHEARSAL_SPLICE_VERSION
ONBOARDING_SECRET_FILE=$REHEARSAL_DIR/$name.secret
OWNER_PUBLIC_KEY_FILE=$REHEARSAL_DIR/$name.owner.pub
GUARDIAN_ADDRESS=$address
$([[ "$name" == "$GUARDIAN_THAT_SIGNS_BY_HAND" ]] || echo "OWNER_SIGN_COMMAND=(node '$KEY_TOOL' sign '$REHEARSAL_DIR/$name.owner.key')")
STATE_DIR=$REHEARSAL_DIR/$name
BACKUP_DIR=$REHEARSAL_DIR/$name.backups
DAR_DIR=$DAR_DIR
PORT_OFFSET=$((index * 10000))
PARTICIPANT_MEMORY=3g
VALIDATOR_MEMORY=2g
CONF
}

# connect_to_network <name>: puts the network's containers in the Docker network of the guardian.
connect_to_network() {
  local network="canton-$1_default" container
  until docker network inspect "$network" > /dev/null 2>&1; do sleep 1; done
  for container in canton splice; do docker network connect --alias "$container" "$network" "$container" 2> /dev/null || true; done
}

deploy() {
  local name="$1" connector other_version
  umask 077
  echo expired-secret > "$REHEARSAL_DIR/$name.secret"
  guardian "$name" check
  if [[ "$name" == guardian-1 ]]; then
    other_version="$([[ "$REHEARSAL_SPLICE_VERSION" == 0.10.* ]] && echo 0.11.0 || echo 0.10.6)"
    sed "s/^SPLICE_VERSION=.*/SPLICE_VERSION=$other_version/" "$REHEARSAL_DIR/$name.conf" > "$REHEARSAL_DIR/other-version.conf"
    expect_refusal "but the network runs $REHEARSAL_SPLICE_VERSION" guardian other-version check
  fi
  connect_to_network "$name" & connector=$!
  if [[ "$name" == guardian-1 && ! -d "$REHEARSAL_DIR/$name" ]]; then
    expect_refusal "the sponsor rejected the onboarding secret" guardian "$name" up
  fi
  curl -fsS -X POST http://127.0.0.1:15014/api/sv/v0/devnet/onboard/validator/prepare > "$REHEARSAL_DIR/$name.secret"
  guardian "$name" up
  wait "$connector"
  check_node_signing_keys "$name"
}

# check_node_signing_keys <name>: the node made its own keys as ML-DSA-65 at the first start.
check_node_signing_keys() (
  GUARDIAN_ENV_FILE="$REHEARSAL_DIR/$1/ceremony.conf"
  # shellcheck source=../lib.sh
  source "$GUARDIAN_DIR/lib.sh"
  load_config
  run_console 600 node-signing-keys "$GUARDIAN_DIR/test/node_signing_keys.canton" || fail "the signing keys of $1"
  echo "PASS: the signing keys of the node are ML-DSA-65"
)

run_guardians_up() {
  local index
  step "Guardians: check and up"
  # Test guardian keys: <address>:<public key>.
  for index in "${!GUARDIANS[@]}"; do
    [[ -f "$REHEARSAL_DIR/${GUARDIANS[index]}.guardian-key" ]] || make_guardian_key > "$REHEARSAL_DIR/${GUARDIANS[index]}.guardian-key"
    write_guardian_settings "${GUARDIANS[index]}" "$((index + 1))"
  done
  for_each_guardian deploy
}

coordinator() { GUARDIAN_ENV_FILE="$REHEARSAL_DIR/coordinator.conf" "$GUARDIAN_DIR/$1" "${@:2}"; }
coordinator_api() {
  curl -sS --fail-with-body -m 60 -X "$1" "http://127.0.0.1:4975$2" -H "Authorization: Bearer $(cat "$REHEARSAL_DIR/coordinator.token")" -H 'Content-Type: application/json' "${@:3}"
}
write_coordinator_settings() {
  "$CANTON_DIR/localnet/token.sh" > "$REHEARSAL_DIR/coordinator.token"
  # shellcheck source=/dev/null
  source "$GUARDIAN_DIR/node/releases/$REHEARSAL_SPLICE_VERSION.conf"
  cat > "$REHEARSAL_DIR/coordinator.conf" <<CONF
GUARDIAN_NAME=coordinator
WORK_DIR=$REHEARSAL_DIR/coordinator
PARTICIPANT_JSON_API_URL=http://127.0.0.1:4975
PARTICIPANT_LEDGER_API=127.0.0.1:4901
PARTICIPANT_ADMIN_API=127.0.0.1:4902
CANTON_CONSOLE_IMAGE=$PARTICIPANT_IMAGE
CANTON_CONSOLE_NETWORK=container:canton
ADMIN_TOKEN_FILE=$REHEARSAL_DIR/coordinator.token
PACKAGES_FILE=$GUARDIAN_DIR/packages.localnet.json
PARTIES_FILE=$REHEARSAL_DIR/coordinator/parties.json
OPERATOR_PARTY=$(cat "$REHEARSAL_DIR/operator-party" 2> /dev/null || true)
CONF
}

# digest_of <file>: the digest that another guardian reads out.
plan_digest() { sed -nE 's/.*(plan|parameter) digest ([0-9a-f]{64}).*/\2/p' <<<"$1" | head -n 1; }
# sign_request <guardian> <request file> <digest file>
sign_request() {
  local name="$1" request="$REHEARSAL_DIR/coordinator/$2" digest to_sign
  digest="$(cat "$REHEARSAL_DIR/$3")"
  if [[ "$name" != "$GUARDIAN_THAT_SIGNS_BY_HAND" ]]; then guardian "$name" sign "$request" --digest "$digest"; return; fi
  to_sign="$(work "$name")/to-sign.json"
  expect_refusal "Sign each hash" guardian "$name" sign "$request" --digest "$digest"
  "$GUARDIAN_DIR/signers/sign_file.sh" "$to_sign" "$GUARDIAN_DIR/signers/openssl.sh" "$REHEARSAL_DIR/$name.owner.pem"
  guardian "$name" sign "$request" --digest "$digest" --signatures "$to_sign"
}
sign_party_setup() { sign_request "$1" party-setup-request.json plan-digest; }
sign_genesis() { sign_request "$1" genesis-request.json parameter-digest; }
verify() { guardian "$1" verify; }

refuse_wrong_digests() {
  local digest request="$REHEARSAL_DIR/coordinator/party-setup-request.json"
  digest="$(cat "$REHEARSAL_DIR/plan-digest")"
  expect_refusal "exactly 64 characters" guardian guardian-1 sign "$request" --digest "${digest:0:8}"
  expect_refusal "the digests differ" guardian guardian-1 sign "$request" --digest "${digest:0:63}$([[ "$digest" == *0 ]] && echo 1 || echo 0)"
  expect_refusal "sign the party setup request first" guardian guardian-1 verify
}

run_ceremony() {
  local name files=() user guardian_set output coordinator_dir="$REHEARSAL_DIR/coordinator" dso_party
  step "Coordinator: party setup request"
  mkdir -p "$coordinator_dir"
  write_coordinator_settings
  if [[ ! -f "$coordinator_dir/party-setup-request.json" ]]; then
    for name in "${GUARDIANS[@]}"; do cp "$(work "$name")/guardian-info.json" "$coordinator_dir/$name.info.json"; files+=("$coordinator_dir/$name.info.json"); done
    output="$(NAMESPACE_THRESHOLD=2 CONFIRMATION_THRESHOLD=2 coordinator party_setup.sh request "${files[@]}" 2>&1)" || fail "$output"
    plan_digest "$output" > "$REHEARSAL_DIR/plan-digest"
  fi
  step "Guardians: refuse a wrong digest, then sign"
  [[ -f "$(work guardian-1)/party-setup-response.json" ]] ||
    refuse_wrong_digests
  for_each_guardian sign_party_setup
  step "Coordinator: load the parties"
  files=()
  for name in "${GUARDIANS[@]}"; do cp "$(work "$name")/party-setup-response.json" "$coordinator_dir/$name.response.json"; files+=("$coordinator_dir/$name.response.json"); done
  coordinator party_setup.sh load "$coordinator_dir/party-setup-request.json" "${files[@]}"
  step "Guardians: verify the party setup"
  for_each_guardian verify
  # The restore step uses this backup, so that the node must catch up with genesis.
  guardian guardian-3 backup
  cp "$(work guardian-1)/parties.json" "$coordinator_dir/parties.json"

  step "Coordinator: genesis request"
  coordinator vet_packages.sh vet "$DAR_DIR"/*.dar
  if [[ ! -f "$REHEARSAL_DIR/operator-party" ]]; then
    coordinator_api POST /v2/parties -d '{"partyIdHint": "WormholeOperator", "identityProviderId": ""}' | jq -er .partyDetails.party > "$REHEARSAL_DIR/operator-party"
    user=ledger-api-user
    coordinator_api POST "/v2/users/$user/rights" -d "$(jq -n --arg user "$user" --arg party "$(cat "$REHEARSAL_DIR/operator-party")" \
      '{userId: $user, identityProviderId: "", rights: [{kind: {CanActAs: {value: {party: $party}}}}]}')" > /dev/null
    write_coordinator_settings
  fi
  dso_party="$(curl -fsS http://127.0.0.1:15012/api/scan/v0/dso-party-id | jq -er .dso_party_id)"
  guardian_set="$(for name in "${GUARDIANS[@]}"; do cat "$REHEARSAL_DIR/$name.guardian-key"; done | paste -sd, -)"
  (
    # shellcheck source=/dev/null
    source "$CANTON_DIR/localnet/gg_offline_lib.sh"
    first_genesis_parameters "$(jq -r .parties.guardianGovernance "$coordinator_dir/parties.json")" "$(jq -r .parties.feeCustody "$coordinator_dir/parties.json")" \
      "$(jq -r .parties.nttCustody "$coordinator_dir/parties.json")" "$(jq -r .parties.onboardingFeeAdmin "$coordinator_dir/parties.json")" "$dso_party" Amulet 0 "$guardian_set"
  ) > "$coordinator_dir/genesis-parameters.json"
  jq -cS . "$coordinator_dir/genesis-parameters.json" | tr -d '\n' | openssl dgst -sha256 -r | cut -d' ' -f1 > "$REHEARSAL_DIR/parameter-digest"
  coordinator genesis_coordinator.sh offer "$coordinator_dir/genesis-parameters.json"
  coordinator genesis_coordinator.sh rights
  rm -f "$coordinator_dir/genesis-request.json"
  coordinator genesis_coordinator.sh prepare "$coordinator_dir/genesis-parameters.json" 4
  step "Guardians: sign genesis"
  for_each_guardian sign_genesis
  step "Coordinator: execute genesis"
  files=()
  for name in "${GUARDIANS[@]}"; do cp "$(work "$name")/genesis-response.json" "$coordinator_dir/$name.genesis.json"; files+=("$coordinator_dir/$name.genesis.json"); done
  coordinator genesis_coordinator.sh execute "$coordinator_dir/genesis-request.json" "${files[@]}"
  step "Guardians: verify genesis"
  for_each_guardian verify
  [[ "$(for name in "${GUARDIANS[@]}"; do jq -c .nttGovernanceRootIdentity "$(work "$name")/genesis-record.json"; done | sort -u | wc -l)" -eq 1 ]] ||
    fail "the guardians record different root identities"
  echo "PASS: every guardian records the same root identity"
}

run_refusals() {
  step "Refusals after the ceremony"
  jq '.commandId += "x"' "$REHEARSAL_DIR/coordinator/genesis-request.json" > "$REHEARSAL_DIR/second-genesis.json"
  expect_refusal "this ceremony is complete" guardian guardian-1 sign "$REHEARSAL_DIR/second-genesis.json"
  echo '{}' > "$REHEARSAL_DIR/not-a-request.json"
  expect_refusal "is not a ceremony request" guardian guardian-1 sign "$REHEARSAL_DIR/not-a-request.json"
  expect_refusal "exists. Restore only to a new server" guardian guardian-1 restore "$REHEARSAL_DIR/not-a-request.json"
  guardian guardian-1 up
  echo "PASS: a second up changes nothing"
}

guardian_1_api() {
  curl -sS --fail-with-body -m 60 -X "$1" "http://127.0.0.1:17575$2" -H "Authorization: Bearer $(cat "$REHEARSAL_DIR/guardian-1/tokens/admin")" -H 'Content-Type: application/json' "${@:3}"
}
# registry_contract <template>: the active registry, as {contractId, createArgument}.
registry_contract() {
  local ledger_end
  ledger_end="$(guardian_1_api GET /v2/state/ledger-end | jq -er .offset)"
  guardian_1_api POST /v2/state/active-contracts -d "$(jq -n --argjson end "$ledger_end" --arg gg "$(guardian_party guardianGovernance)" --arg template "$1" '{activeAtOffset: $end,
    eventFormat: {verbose: false, filtersByParty: {($gg): {cumulative: [{identifierFilter: {TemplateFilter: {value: {templateId: $template, includeCreatedEventBlob: false}}}}]}}}}')" |
    jq -ec '[.[].contractEntry.JsActiveContract.createdEvent | {contractId, createArgument}] | if length == 1 then .[0] else error("\(length) registries") end'
}
guardian_party() { jq -er --arg name "$1" '.parties[$name]' "$(work guardian-1)/parties.json"; }
# execute_fee_change <prepared file> <guardian that signs>...
execute_fee_change() {
  local prepared="$1" hash name signatures=()
  shift
  hash="$(jq -r .preparedTransactionHash "$prepared" | base64 -d | xxd -p -c 64)"
  for name in "$@"; do
    signatures+=("$(jq -n --arg signature "$(node "$KEY_TOOL" sign "$REHEARSAL_DIR/$name.owner.key" "$hash" | xxd -r -p | base64 | tr -d '\n')" \
      --arg owner "$(jq -r .ownerFingerprint "$(work "$name")/genesis-response.json")" \
      '{format: "SIGNATURE_FORMAT_CONCAT", signature: $signature, signedBy: $owner, signingAlgorithmSpec: "SIGNING_ALGORITHM_SPEC_ML_DSA_65"}')")
  done
  guardian_1_api POST /v2/interactive-submission/executeAndWait -d "$(jq -n --slurpfile prepared "$prepared" --arg user "$(cat "$REHEARSAL_DIR/guardian-1/secrets/validator-user")" \
    --arg admin "$(guardian_party onboardingFeeAdmin)" --argjson signatures "$(printf '%s\n' "${signatures[@]}" | jq -s .)" --arg id "fee-change-$(date +%s)-$#" '{
      preparedTransaction: $prepared[0].preparedTransaction, hashingSchemeVersion: $prepared[0].hashingSchemeVersion, submissionId: $id, userId: $user,
      deduplicationPeriod: {Empty: {}}, partySignatures: {signatures: [{party: $admin, signatures: $signatures}]}}')"
}
# change_onboarding_fee <template> <choice> <argument field> <registry field> <new fee>
change_onboarding_fee() {
  local template="$1" choice="$2" argument="$3" field="$4" new_fee="$5" registry prepared="$REHEARSAL_DIR/$2.json" user
  user="$(cat "$REHEARSAL_DIR/guardian-1/secrets/validator-user")"
  registry="$(registry_contract "$template")"
  guardian_1_api POST /v2/interactive-submission/prepare -d "$(jq -n --arg user "$user" --arg admin "$(guardian_party onboardingFeeAdmin)" --arg gg "$(guardian_party guardianGovernance)" \
    --arg synchronizer "$(jq -r .synchronizerId "$(work guardian-1)/parties.json")" --arg template "$template" --arg contract "$(jq -r .contractId <<<"$registry")" \
    --arg choice "$choice" --arg argument "$argument" --arg fee "$new_fee" '{commandId: "\($choice)-\(now | floor)", userId: $user, actAs: [$admin], readAs: [$gg], synchronizerId: $synchronizer,
      packageIdSelectionPreference: [], verboseHashing: false, prefetchContractKeys: [], disclosedContracts: [],
      commands: [{ExerciseCommand: {templateId: $template, contractId: $contract, choice: $choice, choiceArgument: {($argument): $fee}}}]}')" > "$prepared" || fail "prepare $choice: $(cat "$prepared")"
  expect_refusal "expected at least 2 valid for onboardingFeeAdmin" execute_fee_change "$prepared" guardian-1
  [[ "$(registry_contract "$template")" == "$registry" ]] || fail "$choice changed the registry with one signature"
  echo "PASS: one signature does not change $field"
  execute_fee_change "$prepared" guardian-1 guardian-3 > /dev/null || fail "$choice with two signatures"
  [[ "$(registry_contract "$template" | jq -S .createArgument)" == "$(jq -S --arg field "$field" --arg fee "$new_fee" '.createArgument | .[$field] = $fee' <<<"$registry")" ]] ||
    fail "$choice did not change only $field"
  echo "PASS: two signatures change only $field, to $new_fee"
}
run_fee_change() {
  local user
  step "Fee change by the onboardingFeeAdmin party"
  guardian guardian-1 backup
  guardian guardian-1 status > /dev/null
  user="$(cat "$REHEARSAL_DIR/guardian-1/secrets/validator-user")"
  guardian_1_api POST "/v2/users/$user/rights" -d "$(jq -n --arg user "$user" --arg admin "$(guardian_party onboardingFeeAdmin)" --arg gg "$(guardian_party guardianGovernance)" '{userId: $user, identityProviderId: "",
    rights: [{kind: {CanReadAs: {value: {party: $gg}}}}, {kind: {CanReadAs: {value: {party: $admin}}}}, {kind: {CanExecuteAs: {value: {party: $admin}}}}]}')" > /dev/null
  change_onboarding_fee "#wormhole-core:Wormhole.Core.State:EmitterRegistry" SetRegistrationFee newRegistrationFee registrationFee 100000000000
  change_onboarding_fee "#wormhole-core:Wormhole.Core.State:ReplayRootRegistry" SetClaimFee newClaimFee claimFee 100000000000
}

# run_gateway: what guardiand does. A token over TLS, then a TLS connection with h2, both with only the given files.
run_gateway() {
  local guardiand_files="$REHEARSAL_DIR/guardian-1/guardiand" token
  step "The connection of guardiand"
  cat "$guardiand_files/flags.txt"
  token="$(curl -fsS --cacert "$guardiand_files/canton.crt" "$(awk '$1 == "--cantonAuthTokenURL" {print $2}' "$guardiand_files/flags.txt")" -d grant_type=client_credentials \
    -d client_id=guardiand -d "client_secret=$(sed -n 's/^GUARDIAND_CANTONAUTHCLIENTSECRET=//p' "$guardiand_files/environment")" | jq -er .access_token)" || fail "no token"
  [[ -n "$token" ]] && echo "PASS: guardiand gets a token over TLS"
  grep -q 'ALPN protocol: h2' <<<"$(openssl s_client -connect "$(awk '$1 == "--cantonRPC" {print $2}' "$guardiand_files/flags.txt")" -alpn h2 -CAfile "$guardiand_files/canton.crt" \
    -verify_return_error < /dev/null 2> /dev/null)" || fail "no TLS connection to the Ledger API"
  echo "PASS: guardiand reaches the Ledger API over TLS"
  [[ "$(curl -sS -o /dev/null -w '%{http_code}' -H "Authorization: Bearer $token" http://127.0.0.1:17575/v2/users)" == 403 ]] || fail "the guardiand client can list users"
  echo "PASS: the guardiand client has no admin rights"
}

# make_damaged_backup <backup> <output>: the second database is cut off, as after a full disk.
make_damaged_backup() {
  local directory="$REHEARSAL_DIR/damaged"
  mkdir -p "$directory"
  tar xf "$1" -C "$directory"
  head -c 200000 "$directory/participant.dump" > "$directory/participant.cut" && mv "$directory/participant.cut" "$directory/participant.dump"
  tar cf "$2" -C "$directory" created-at validator.dump participant.dump state.tar
}

run_restore() {
  local name=guardian-3 archive party connector
  step "Loss of the server, restore of the backup from before genesis"
  archive="$(find "$REHEARSAL_DIR/$name.backups" -name '*.tar' | sort | head -n 1)"
  party="$(guardian "$name" status | sed -n 's/^party: //p')"
  docker ps -aq --filter "label=com.docker.compose.project=canton-$name" | xargs docker rm -f > /dev/null
  docker volume ls -q --filter "label=com.docker.compose.project=canton-$name" | xargs docker volume rm > /dev/null
  docker network disconnect "canton-${name}_default" canton && docker network disconnect "canton-${name}_default" splice
  docker network rm "canton-${name}_default" > /dev/null
  mv "$REHEARSAL_DIR/$name" "$REHEARSAL_DIR/$name.lost-$(date +%s)"
  # The secret works once, so a guardian can delete it.
  rm "$REHEARSAL_DIR/$name.secret"
  connect_to_network "$name" & connector=$!
  make_damaged_backup "$archive" "$REHEARSAL_DIR/damaged.tar"
  if guardian "$name" restore "$REHEARSAL_DIR/damaged.tar" --old-node-is-stopped > "$REHEARSAL_DIR/damaged.log" 2>&1; then fail "a damaged backup was restored"; fi
  expect_refusal "the restore did not finish" guardian "$name" up
  guardian "$name" restore "$archive" --old-node-is-stopped
  wait "$connector"
  [[ "$(guardian "$name" status | sed -n 's/^party: //p')" == "$party" ]] || fail "the restored node has another party"
  expect_refusal "sign the genesis request first" guardian "$name" verify
  guardian "$name" verify "$REHEARSAL_DIR/coordinator/genesis-request.json" --digest "$(cat "$REHEARSAL_DIR/parameter-digest")"
  cmp <(jq -S .nttGovernanceRootIdentity "$(work "$name")/genesis-record.json") <(jq -S .nttGovernanceRootIdentity "$(work guardian-1)/genesis-record.json") ||
    fail "the restored node records another root identity"
  echo "PASS: the restored node has the same party and received the genesis that its backup did not contain"
}

upgrade() {
  local name="$1"
  sed "s/^SPLICE_VERSION=.*/SPLICE_VERSION=${UPGRADE_TO:?}/" "$REHEARSAL_DIR/$name.conf" > "$REHEARSAL_DIR/$name.conf.new"
  mv "$REHEARSAL_DIR/$name.conf.new" "$REHEARSAL_DIR/$name.conf"
  guardian "$name" up
  guardian "$name" verify
}
run_upgrade() { step "Upgrade to Splice ${UPGRADE_TO:?}"; for_each_guardian upgrade; }

run_clean() {
  local name
  for name in "${GUARDIANS[@]}"; do
    docker ps -aq --filter "label=com.docker.compose.project=canton-$name" | xargs -r docker rm -f > /dev/null
    docker volume ls -q --filter "label=com.docker.compose.project=canton-$name" | xargs -r docker volume rm > /dev/null
  done
  localnet down -v
  for name in "${GUARDIANS[@]}"; do docker network rm "canton-${name}_default" > /dev/null 2>&1 || true; done
}

[[ $# -gt 0 ]] || set -- network up ceremony refusals fee-change gateway restore
for selected in "$@"; do
  case "$selected" in
    network) run_network ;;
    up) run_guardians_up ;;
    ceremony) run_ceremony ;;
    refusals) run_refusals ;;
    fee-change) run_fee_change ;;
    gateway) run_gateway ;;
    restore) run_restore ;;
    upgrade) run_upgrade ;;
    clean) run_clean ;;
    *) fail "unknown step $selected" ;;
  esac
done
step "PASS: $*"
