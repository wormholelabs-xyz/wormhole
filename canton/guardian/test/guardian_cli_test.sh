#!/usr/bin/env bash
# Offline test of the settings and refusals of ./guardian. Needs no network and starts no container.
# Usage: canton/guardian/test/guardian_cli_test.sh
set -uo pipefail
GUARDIAN_COMMAND="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/guardian"
readonly GUARDIAN_COMMAND
TEST_DIR="$(mktemp -d)"
readonly TEST_DIR
trap 'rm -rf "$TEST_DIR"' EXIT
failures=0

# No test may reach the containers of this computer.
mkdir "$TEST_DIR/bin" && printf '#!/bin/sh\necho "docker called: $*" >&2\nexit 1\n' > "$TEST_DIR/bin/docker" && chmod +x "$TEST_DIR/bin/docker"
export PATH="$TEST_DIR/bin:$PATH"

# Public key files with the right header and length. OpenSSL before 3.5 cannot make ML-DSA keys.
{ printf '\x30\x82\x07\xb2\x30\x0b\x06\x09\x60\x86\x48\x01\x65\x03\x04\x03\x12\x03\x82\x07\xa1\x00'; head -c 1952 /dev/zero; } > "$TEST_DIR/owner.der"
{ printf '\x30\x82\x05\x32\x30\x0b\x06\x09\x60\x86\x48\x01\x65\x03\x04\x03\x11\x03\x82\x05\x21\x00'; head -c 1312 /dev/zero; } > "$TEST_DIR/ML-DSA-44.der"
head -c 1973 "$TEST_DIR/owner.der" > "$TEST_DIR/short.der"
openssl genpkey -algorithm ed25519 -out "$TEST_DIR/owner.pem" 2> /dev/null
openssl pkey -in "$TEST_DIR/owner.pem" -pubout -outform DER -out "$TEST_DIR/ed25519.der"
openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:2048 2> /dev/null | openssl pkey -pubout -outform DER -out "$TEST_DIR/rsa.der"
(umask 077 && printf 'secret' > "$TEST_DIR/secret")
printf 'secret' > "$TEST_DIR/open-secret" && chmod 644 "$TEST_DIR/open-secret"

write_valid_settings() {
  cat > "$TEST_DIR/guardian.conf" <<CONF
NAME=guardian-1
NETWORK=testnet
SPONSOR_URL=https://sponsor.invalid
ONBOARDING_SECRET_FILE=$TEST_DIR/secret
OWNER_PUBLIC_KEY_FILE=$TEST_DIR/owner.der
GUARDIAN_ADDRESS=befa429d57cd18b7f8a4d91a2da9ab4af05d0fbe
STATE_DIR=$TEST_DIR/state
BACKUP_DIR=$TEST_DIR/backups
CONF
}

# expect <passes|refuses> <description> <expected text> <extra setting> <command...>
expect() {
  local expected_result="$1" description="$2" expected_text="$3" setting="$4" output result=passes
  shift 4
  write_valid_settings
  printf '%s\n' "$setting" >> "$TEST_DIR/guardian.conf"
  output="$(GUARDIAN_CONF="$TEST_DIR/guardian.conf" "$GUARDIAN_COMMAND" "$@" 2>&1)" || result=refuses
  if [[ "$result" == "$expected_result" ]] && grep -qF -- "$expected_text" <<<"$output"; then
    echo "PASS $description"
  else
    echo "FAIL $description: $result, output: $output"
    failures=$((failures + 1))
  fi
}

expect passes  "valid settings" "settings are valid" "" settings
expect refuses "an unknown command" "usage:" "" launch
expect refuses "no name" "NAME" "NAME=" settings
expect refuses "a name with capitals" "NAME" "NAME=Guardian_1" settings
expect refuses "an unknown network" "NETWORK" "NETWORK=moonnet" settings
expect refuses "a network without a sponsor" "not published" "SPONSOR_URL=" settings
expect refuses "a plain http sponsor" "https" "SPONSOR_URL=http://sponsor.invalid" settings
expect refuses "an Ed25519 owner key" "ML-DSA-65" "OWNER_PUBLIC_KEY_FILE=$TEST_DIR/ed25519.der" settings
expect refuses "an ML-DSA-44 owner key" "ML-DSA-65" "OWNER_PUBLIC_KEY_FILE=$TEST_DIR/ML-DSA-44.der" settings
expect refuses "a cut owner key" "ML-DSA-65" "OWNER_PUBLIC_KEY_FILE=$TEST_DIR/short.der" settings
expect refuses "an RSA owner key" "ML-DSA-65" "OWNER_PUBLIC_KEY_FILE=$TEST_DIR/rsa.der" settings
expect refuses "a private key as the owner key" "ML-DSA-65" "OWNER_PUBLIC_KEY_FILE=$TEST_DIR/owner.pem" settings
expect refuses "a missing owner key" "OWNER_PUBLIC_KEY_FILE" "OWNER_PUBLIC_KEY_FILE=$TEST_DIR/none" settings
expect refuses "a secret file that others can read" "chmod 600" "ONBOARDING_SECRET_FILE=$TEST_DIR/open-secret" settings
# MainNet runs on Kubernetes only.
expect refuses "MainNet with Docker" "PLATFORM=kubernetes" $'NETWORK=mainnet\nSPLICE_VERSION=0.11.0' settings
expect refuses "an unknown platform" "PLATFORM" "PLATFORM=nomad" settings
for tool in kubectl helm; do printf '#!/bin/sh\necho "%s called: $*" >&2\nexit 1\n' "$tool" > "$TEST_DIR/bin/$tool" && chmod +x "$TEST_DIR/bin/$tool"; done
kubernetes_settings=$'PLATFORM=kubernetes\nSPLICE_VERSION=0.11.0\nKUBE_CONTEXT=test\nDATABASE_HOST=db.invalid\nKMS_REGION=us-east-2\nSTORAGE_CLASS=gp3\n'"DATABASE_PASSWORD_FILE=$TEST_DIR/secret"
expect passes  "Kubernetes settings" "settings are valid" "$kubernetes_settings" settings
expect passes  "MainNet on Kubernetes" "settings are valid" "$kubernetes_settings"$'\nNETWORK=mainnet' settings
for setting in KUBE_CONTEXT DATABASE_HOST DATABASE_PASSWORD_FILE KMS_REGION STORAGE_CLASS; do
  expect refuses "Kubernetes without $setting" "$setting is" "$kubernetes_settings"$'\n'"$setting=" settings
done
expect refuses "a KMS region that is not a region" "KMS_REGION" "$kubernetes_settings"$'\nKMS_REGION=ohio' settings
expect refuses "a namespace with capitals" "KUBE_NAMESPACE" "$kubernetes_settings"$'\nKUBE_NAMESPACE=Canton' settings
expect refuses "a release without charts" "no Kubernetes charts" "$kubernetes_settings"$'\nSPLICE_VERSION=0.10.6' settings
mkdir -p "$TEST_DIR/state" && echo "test other-namespace db.invalid" > "$TEST_DIR/state/restore-incomplete"
expect refuses "a second restore to a different namespace" "Set the same cluster, namespace" "$kubernetes_settings" restore "$TEST_DIR/secret"
rm -r "$TEST_DIR/state"
expect refuses "a sign step on Kubernetes before up" "./guardian up" "$kubernetes_settings" sign "$TEST_DIR/secret"
# The stub docker stops these checks after the first lines.
expect refuses "a check before the secret arrives" "onboarding secret: not here yet" "ONBOARDING_SECRET_FILE=$TEST_DIR/none" check
expect refuses "a check on DevNet without a secret" "the sponsor gives one" $'NETWORK=devnet\nONBOARDING_SECRET_FILE=' check
expect refuses "a check with a secret file that others can read" "chmod 600" "ONBOARDING_SECRET_FILE=$TEST_DIR/open-secret" check
expect refuses "a short guardian address" "GUARDIAN_ADDRESS" "GUARDIAN_ADDRESS=befa" settings
expect refuses "a listen address on every interface" "GUARDIAND_LISTEN_IP" "GUARDIAND_LISTEN_IP=0.0.0.0" settings
expect refuses "a public listen address" "private" "GUARDIAND_LISTEN_IP=8.8.8.8" settings
expect refuses "a sign step before up" "./guardian up" "" sign "$TEST_DIR/secret"
expect refuses "a verify step before up" "./guardian up" "" verify
expect refuses "a restore of a missing file" "is not a file" "" restore "$TEST_DIR/none"
expect refuses "a verify step without the used secret file" "./guardian up" "ONBOARDING_SECRET_FILE=$TEST_DIR/none" verify

# A node that ran a newer Splice version. Its databases are changed already.
mkdir -p "$TEST_DIR/state" && echo '{}' > "$TEST_DIR/state/identities.json" && echo 9.0.0 > "$TEST_DIR/state/splice-version"
expect refuses "an older Splice version" "older than" "" up
rm "$TEST_DIR/state/splice-version"
touch "$TEST_DIR/state/restore-incomplete"
for command_name in up sign verify backup status; do
  expect refuses "$command_name after an interrupted restore" "restore did not finish" "" "$command_name"
done
rm -r "$TEST_DIR/state"

# expect_setup <description> <expected text> <expected exit status> <answers>: runs setup for a new settings file.
expect_setup() {
  local description="$1" expected_text="$2" expected_status="$3" answers="$4" output status=0
  output="$(printf "$answers" | GUARDIAN_CONF="$TEST_DIR/new settings/guardian.conf" "$GUARDIAN_COMMAND" setup 2>&1)" || status=$?
  if [[ "$status" == "$expected_status" ]] && grep -qF -- "$expected_text" <<<"$output" && ! grep -qF one-time-secret <<<"$output"; then
    echo "PASS $description"
  else
    echo "FAIL $description: status $status, output: $output"; failures=$((failures + 1))
  fi
}
mkdir "$TEST_DIR/new settings"
cp "$TEST_DIR/owner.der" "$TEST_DIR/new settings/owner key.der"
good_key="$TEST_DIR/new settings/owner key.der"
expect_setup "setup without answers" "no valid answer" 1 ""
[[ ! -e "$TEST_DIR/new settings/guardian.conf" ]] || { echo "FAIL a stopped setup leaves a settings file"; failures=$((failures + 1)); }
expect_setup "setup on DevNet asks for no secret" "DevNet needs no onboarding secret" 0 \
  "guardian-1\ndevnet\ncompose\n$good_key\n0xbefa429d57cd18b7f8a4d91a2da9ab4af05d0fbe\n"
grep -qx "ONBOARDING_SECRET_FILE=''" "$TEST_DIR/new settings/guardian.conf" || { echo "FAIL setup on DevNet names a secret file"; failures=$((failures + 1)); }
rm "$TEST_DIR/new settings/guardian.conf"
expect_setup "setup that asks again after wrong answers" "Wrote" 0 \
  "Guardian 1\nguardian-1\nmoonnet\ntestnet\nnomad\ncompose\n$TEST_DIR/none\n$good_key\nbefa\n0xbefa429d57cd18b7f8a4d91a2da9ab4af05d0fbe\none-time-secret\n"
sed -i.bak 's/^CONTACT=.*/CONTACT=kept/' "$TEST_DIR/new settings/guardian.conf"
expect_setup "a second setup without a new secret" "Nothing changed" 0 "\n"
printf old > "$TEST_DIR/new settings/onboarding-secret"
expect_setup "a second setup replaces only the secret" "Saved the new onboarding secret" 0 "one-time-secret\n"
grep -qx CONTACT=kept "$TEST_DIR/new settings/guardian.conf" || { echo "FAIL a second setup changed the settings"; failures=$((failures + 1)); }
secret_file="$TEST_DIR/new settings/onboarding-secret"
if [[ "$(cat "$secret_file")" == one-time-secret && "$(ls -l "$secret_file" | cut -c1-10)" == -rw------- ]]; then
  echo "PASS setup stores the secret for its owner only"
else
  echo "FAIL setup stores the secret for its owner only"; failures=$((failures + 1))
fi
echo 'SPONSOR_URL=https://sponsor.invalid' >> "$TEST_DIR/new settings/guardian.conf"
if grep -qF "settings are valid" <<<"$(GUARDIAN_CONF="$TEST_DIR/new settings/guardian.conf" "$GUARDIAN_COMMAND" settings 2>&1)"; then
  echo "PASS setup writes valid settings"
else
  echo "FAIL setup writes valid settings"; failures=$((failures + 1))
fi

if grep -qF guardian.conf.example <<<"$(GUARDIAN_CONF="$TEST_DIR/none" "$GUARDIAN_COMMAND" settings 2>&1)"; then
  echo "PASS missing settings file"
else
  echo "FAIL missing settings file"; failures=$((failures + 1))
fi
# --- A node and a network of stub programs. STUB_* set what they answer.
mkdir "$TEST_DIR/node-bin"
cat > "$TEST_DIR/node-bin/docker" <<'STUB'
#!/bin/bash
case "$*" in
  *DockerRootDir*) echo /docker-data ;;
  *NCPU*) echo 8 ;;
  *MemTotal*) echo 34000000000 ;;
  *"volume ls"*) ;;
  *pg_dump*) echo dump ;;
esac
STUB
cat > "$TEST_DIR/node-bin/df" <<'STUB'
#!/bin/bash
kilobytes=500000000
[[ "$*" != */docker-data* ]] || kilobytes="${STUB_DOCKER_DISK:-500000000}"
[[ "$*" != */backups* ]] || kilobytes="${STUB_BACKUP_DISK:-500000000}"
printf 'Filesystem\nstub 1 1 %s 1%% /\n' "$kilobytes"
STUB
cat > "$TEST_DIR/node-bin/curl" <<'STUB'
#!/bin/bash
# Network operators sv0 to sv13. The first STUB_SCANS and STUB_SEQUENCERS answer. The others refuse as Envoy does: a gRPC
# refusal has the HTTP status 200 and no body.
echo "$*" >> "$STUB_CALLS"
number() { [[ "$*" =~ (scan|sequencer)-([0-9]+)\.invalid ]] && echo "${BASH_REMATCH[2]}"; }
case "$*" in
  *grant_type*) cat > /dev/null; echo '{"access_token":"stub.access.token"}' ;;
  */api/scan/v0/scans*) jq -n '{scans: [{scans: [range(14) | {publicUrl: "https://scan-\(.).invalid"}]}]}' ;;
  */api/scan/v0/dso-sequencers*) jq -n '{domainSequencers: [{sequencers: [range(14) | {url: "https://sequencer-\(.).invalid"}, {url: ""}]}]}' ;;
  *Health/Check*) cat > /dev/null; if (($(number "$*") < ${STUB_SEQUENCERS:-14})); then echo 7; else echo 0; fi ;;
  *scan-*.invalid*) (($(number "$*") < ${STUB_SCANS:-14})) || exit 22 ;;
  */api/scan/version*) printf '{"version": "%s"}\n' "${STUB_VERSION:-0.10.6}" ;;
  *traffic-status*) echo '{"traffic_status": {"actual": {"total_consumed": 400, "total_limit": 1000}, "target": {"total_purchased": 1000}}}' ;;
  */participant-id*) cat > /dev/null; echo '{"participantId": "guardian-1::1220ab"}' ;;
  */connected-synchronizers*) cat > /dev/null; echo "$STUB_SYNCHRONIZERS" ;;
  */validator-user*) cat > /dev/null; echo '{"party_id": "guardian-1::1220ab"}' ;;
  */wallet/balance*) cat > /dev/null; [[ "$STUB_BALANCE" != refused ]] || exit 22; echo "$STUB_BALANCE" ;;
esac
STUB
chmod +x "$TEST_DIR/node-bin/"*
export STUB_CALLS="$TEST_DIR/calls"
export STUB_SYNCHRONIZERS='{"connectedSynchronizers": [{"synchronizerAlias": "global", "synchronizerId": "global-domain::1220cd"}]}'
export STUB_BALANCE='{"effective_unlocked_qty": "12.5"}'
: > "$STUB_CALLS"
export PATH="$TEST_DIR/node-bin:$PATH"

expect passes  "a check of a good server" "Next: ./guardian up" "" check
STUB_SCANS=5 STUB_SEQUENCERS=5 expect passes "five of 14 operators" "sequencers that answer: 5 of 14" "" check
STUB_SCANS=4 expect refuses "four of 14 scans" "PROBLEM  network operators that answer: 4 of 14" "" check
STUB_SEQUENCERS=4 expect refuses "four of 14 sequencers" "PROBLEM  sequencers that answer: 4 of 14" "" check
STUB_VERSION=0.10.1 expect refuses "a check of a network without ML-DSA-65" "need 0.10.6 or later" "" check
STUB_VERSION=0.10.10 expect passes "a later patch version of the network" "the network runs 0.10.10" "" check
STUB_VERSION=0.11.0 expect refuses "a check of a network with another minor version" "but the network runs 0.11.0" "" check
STUB_DOCKER_DISK=20000000 expect refuses "a small disk for the databases" "databases in GB: 20" "" check
STUB_VERSION=0.10.1 expect refuses "an installation on a network without ML-DSA-65" "need 0.10.6 or later" "" up
[[ ! -e "$TEST_DIR/state" ]] || { echo "FAIL a refused installation makes files"; failures=$((failures + 1)); }
expect refuses "a traffic setting that is not a number" "TRAFFIC_TOPUP" "TRAFFIC_TOPUP_BYTES_PER_SECOND=1.5" settings
expect refuses "new packages before the installation" "./guardian up" "" vet

# The functions below run in the command itself, after its settings. The last part of the script starts the command.
sed '/^# -* main$/,$d' "$GUARDIAN_COMMAND" > "$TEST_DIR/functions.sh"
# in_guardian <code>: runs the code with the functions and the settings of the command.
in_guardian() {
  write_valid_settings
  GUARDIAN_CONF="$TEST_DIR/guardian.conf" bash -c 'source "$1"; GUARDIAN_DIR="$2"; NODE_DIR="$2/node"; load_settings; check_settings; eval "$3"' \
    test "$TEST_DIR/functions.sh" "$(dirname "$GUARDIAN_COMMAND")" "$1" 2>&1
}
sed -i.bak -e '/^GUARDIAN_DIR=/d' -e '/^readonly GUARDIAN_DIR$/d' -e '/^readonly NODE_DIR=/d' "$TEST_DIR/functions.sh"
# passes <description> <command...>
passes() { if "${@:2}"; then echo "PASS $1"; else echo "FAIL $1"; failures=$((failures + 1)); fi; }

passes "the node keeps its full history" test -z "$(grep -i pruning "$(dirname "$GUARDIAN_COMMAND")/node/compose.yaml")"

in_guardian make_state
realm="$TEST_DIR/state/keycloak/canton-realm.json"
if [[ "$(jq -c '[.clients[].clientId]' "$realm")" == '["validator","guardiand","wormholescan-feed"]' ]] &&
  jq -e '([.clients[].secret] | unique | length == 3) and ([.users[].id] | unique | length == 3)' "$realm" > /dev/null &&
  [[ "$(jq -r '.users[] | select(.serviceAccountClientId == "wormholescan-feed").id' "$realm")" == "$(cat "$TEST_DIR/state/secrets/wormholescan-feed-user")" ]]; then
  echo "PASS each login has its own secret and user"
else
  echo "FAIL each login has its own secret and user"; failures=$((failures + 1))
fi
echo '{"id":"PAR::guardian-1::1220ab","keys":[1]}' > "$TEST_DIR/state/identities.json"
mode_of() { stat -c %a "$1" 2> /dev/null || stat -f %Lp "$1"; }
passes "the containers can read the database script" test "$(mode_of "$TEST_DIR/state/node/create-databases.sh")" = 755
passes "the containers can read the gateway settings" test "$(mode_of "$TEST_DIR/state/node/gateway.conf")" = 644
passes "other users cannot read the private files" test "$(mode_of "$TEST_DIR/state")" = 700

expect refuses "status without a backup" "there is no backup" "" status
mkdir -p "$TEST_DIR/backups" && touch "$TEST_DIR/backups/canton-guardian-1-$(date -u +%Y%m%dT%H%M%SZ).tar"
touch "$TEST_DIR/before-status"
sleep 1
expect passes "status" "purchased traffic: 600 bytes left" "" status
expect passes "status shows that the node buys no traffic" "traffic purchases: off" "" status
expect passes "status of a connected node" "network: connected" "" status
expect passes "status shows the balance" "Canton Coin balance: 12.5" "" status
no_synchronizer='{"connectedSynchronizers": []}'
STUB_SYNCHRONIZERS="$no_synchronizer" expect refuses "status without a network connection" "no connection to the Canton network" "" status
STUB_SYNCHRONIZERS='{"connectedSynchronizers": [{"synchronizerAlias": "other"}]}' expect refuses "status with only another network" "no connection to the Canton network" "" status
STUB_BALANCE=refused expect refuses "status with a refused validator login" "cannot read the wallet" "" status
STUB_BALANCE='{}' expect refuses "status with an answer that has no balance" "cannot read the wallet" "" status
STUB_SYNCHRONIZERS="$no_synchronizer" STUB_BALANCE=refused expect refuses "status shows the next step of a node with a problem" "Next: " "" status
passes "status writes no file" test -z "$(find "$TEST_DIR/state" -newer "$TEST_DIR/before-status")"
passes "no secret and no token in the arguments of curl" test -z "$(grep -F -e stub.access.token -f "$TEST_DIR/state/secrets/validator-client-secret" "$STUB_CALLS")"

# status beside backup: each backup must pass.
write_valid_settings
export GUARDIAN_CONF="$TEST_DIR/guardian.conf"
(while [[ ! -e "$TEST_DIR/backups-done" ]]; do "$GUARDIAN_COMMAND" status > /dev/null 2>&1; done) &
failed_backups=0
for _ in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15; do "$GUARDIAN_COMMAND" backup > /dev/null 2>&1 || failed_backups=$((failed_backups + 1)); done
touch "$TEST_DIR/backups-done"
wait
unset GUARDIAN_CONF
passes "15 backups while status runs" test "$failed_backups" = 0

# A node that an earlier release installed has no node directory until `up` runs.
mv "$TEST_DIR/state/node" "$TEST_DIR/node-directory"
expect passes "status before up of a new release" "node: ready" "" status
expect passes "backup before up of a new release" "Wrote " "" backup
passes "sign and verify before up of a new release" in_guardian load_state
mv "$TEST_DIR/node-directory" "$TEST_DIR/state/node"

# A node can run a newer version than the network, but not join one.
STUB_VERSION=0.10.6 expect passes "a check of a node that upgrades before the network" "the network runs 0.10.6" "SPLICE_VERSION=0.11.0" check
STUB_VERSION=0.11.0 expect refuses "a check of a node that is behind the network" "but the network runs 0.11.0" "SPLICE_VERSION=0.10.6" check

# The commands that do not use the owner public key.
no_owner_key="OWNER_PUBLIC_KEY_FILE=$TEST_DIR/none"
expect passes "status without the owner key file" "node: ready" "$no_owner_key" status
expect passes "backup without the owner key file" "Wrote " "$no_owner_key" backup
expect passes "logs without the owner key file" "" "$no_owner_key" logs
expect passes "stop without the owner key file" "Stopped" "$no_owner_key" stop
for command in check up "sign $TEST_DIR/secret" verify vet; do
  # shellcheck disable=SC2086 # a command and its argument
  expect refuses "${command%% *} without the owner key file" "OWNER_PUBLIC_KEY_FILE is not a file" "$no_owner_key" $command
done

# The disk of the backups.
STUB_BACKUP_DISK=1 expect refuses "a backup without free disk space" "free space" "" backup
passes "a refused backup leaves no partial files" test -z "$(find "$TEST_DIR/backups" -name 'partial.*')"
expect passes "status shows the disk of the backups" "disk of BACKUP_DIR: " "" status

# Backups of a node whose name starts with the name of this node.
other_backup="$TEST_DIR/backups/canton-guardian-1-b-20990101T000000Z.tar"
old_other_backup="$TEST_DIR/backups/canton-guardian-1-b-20000101T000000Z.tar"
touch "$other_backup" "$old_other_backup"
for minute in {10..29}; do touch "$TEST_DIR/backups/canton-guardian-1-20000101T00${minute}00Z.tar"; done
expect passes "a backup beside the backups of another node" "Wrote " "" backup
passes "it keeps the backups of the other node" test -f "$old_other_backup" -a -f "$other_backup"
passes "it keeps 12 backups of this node" test "$(find "$TEST_DIR/backups" -name 'canton-guardian-1-2*.tar' | wc -l)" -eq 12
newest="$(in_guardian newest_backup)"
passes "the newest backup is of this node" test "${newest##*/canton-guardian-1-}" != "$newest" -a "${newest##*-b-}" = "$newest"

# guardiand trusts the certificate for each host, so it must not be able to sign other certificates.
certificate="$TEST_DIR/state/tls/tls.crt"
is_ca_certificate() { openssl x509 -in "$certificate" -noout -text | grep -q CA:TRUE; }
is_no_ca_certificate() { openssl x509 -in "$certificate" -noout -text | grep -q CA:FALSE && ! is_ca_certificate; }
passes "the certificate is not a CA" is_no_ca_certificate
passes "the certificate has the addresses of the gateway" grep -q "IP Address:127.0.0.1, IP Address:127.0.0.1, DNS:localhost" <<<"$(openssl x509 -in "$certificate" -noout -text)"
passes "the certificate verifies with itself" openssl verify -CAfile "$certificate" "$certificate"
serial="$(openssl x509 -in "$certificate" -noout -serial)"
in_guardian make_state
passes "a valid certificate stays" test "$(openssl x509 -in "$certificate" -noout -serial)" = "$serial"
openssl req -x509 -newkey rsa:2048 -nodes -days 1825 -subj /CN=old -addext "subjectAltName=IP:127.0.0.1" \
  -keyout "$TEST_DIR/state/tls/tls.key" -out "$certificate" 2> /dev/null
passes "the certificate of an earlier release is a CA" is_ca_certificate
expect passes "status reports a certificate of an earlier release" "TLS certificate needs a renewal" "" status
in_guardian make_state
passes "make_state replaces the certificate of an earlier release" is_no_ca_certificate

# A new certificate gives the gateway a new container.
passes "a new certificate changes the gateway" test "$(in_guardian 'load_state; echo "$GATEWAY_SHA256"')" != \
  "$(in_guardian 'rm "$STATE_DIR/tls/tls.crt"; make_state; echo "$GATEWAY_SHA256"')"

# guardian-info.json follows the owner key.
stub_info='run_quietly() { echo "{\"ownerPublicKey\": \"new\"}" > "$WORK_DIR/guardian-info.json"; }; '
info="$TEST_DIR/state/work/guardian-info.json"
echo '{"ownerPublicKey": "old"}' > "$info"
touch "$TEST_DIR/state/party-setup.done"
passes "another owner key after the party setup gives a warning" grep -q WARNING <<<"$(in_guardian "$stub_info update_guardian_info")"
passes "and keeps guardian-info.json" grep -q old "$info"
rm "$TEST_DIR/state/party-setup.done"
passes "another owner key before the party setup" grep -q "Send the new guardian-info.json" <<<"$(in_guardian "$stub_info update_guardian_info")"
passes "and writes guardian-info.json again" grep -q new "$info"
printf '{"ownerPublicKey": "%s"}\n' "$(od -An -v -tx1 < "$TEST_DIR/owner.der" | tr -d ' \n')" > "$info"
passes "the same owner key changes nothing" test -z "$(in_guardian "$stub_info update_guardian_info")"

# A read-only owner key file. The second run copies onto the first copy.
printf '#!/bin/sh\ntrue\n' > "$TEST_DIR/true.sh" && chmod +x "$TEST_DIR/true.sh"
chmod 400 "$TEST_DIR/owner.der"
passes "a read-only owner key file" in_guardian 'GUARDIAN_DIR="$(dirname "$GUARDIAN_CONF")"; run_ceremony_script true.sh && run_ceremony_script true.sh'
chmod 600 "$TEST_DIR/owner.der"

# A new party setup request makes the parties of the earlier one invalid.
echo '{"plan": 1}' > "$TEST_DIR/state/work/party-setup-request.json"
echo '{}' > "$TEST_DIR/state/work/parties.json"
echo '{"plan": 2}' > "$TEST_DIR/new-request.json"
digest="$(printf 'a%.0s' {1..64})"
stub_review='run_ceremony_script() { echo "[]" > "$WORK_DIR/party-setup-hashes.json"; echo "plan digest '"$digest"'"; }; run_quietly() { :; }; collect_signatures() { echo signatures; }; '
in_guardian "$stub_review run_sign '$TEST_DIR/new-request.json' --digest $digest" > "$TEST_DIR/sign.log" || cat "$TEST_DIR/sign.log"
passes "a new party setup request removes the old parties" test ! -e "$TEST_DIR/state/work/parties.json"
passes "and becomes the request" grep -q 2 "$TEST_DIR/state/work/party-setup-request.json"
expect refuses "new packages before genesis" "genesis is not complete" "" vet

# The packages of an upgrade, against a stub ledger.
bash "$(dirname "$GUARDIAN_COMMAND")/test/vet_upgrade_test.sh" || failures=$((failures + 1))

[[ "$failures" -eq 0 ]] || { echo "$failures failed"; exit 1; }
echo "all passed"
