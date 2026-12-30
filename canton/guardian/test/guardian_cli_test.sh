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

# The stub docker stops `up` after it writes the login realm.
expect refuses "up without docker" "docker" "" up
realm="$TEST_DIR/state/keycloak/canton-realm.json"
if [[ "$(jq -c '[.clients[].clientId]' "$realm")" == '["validator","guardiand","wormholescan-feed"]' ]] &&
  jq -e '([.clients[].secret] | unique | length == 3) and ([.users[].id] | unique | length == 3)' "$realm" > /dev/null &&
  [[ "$(jq -r '.users[] | select(.serviceAccountClientId == "wormholescan-feed").id' "$realm")" == "$(cat "$TEST_DIR/state/secrets/wormholescan-feed-user")" ]]; then
  echo "PASS each login has its own secret and user"
else
  echo "FAIL each login has its own secret and user"; failures=$((failures + 1))
fi
rm -rf "$TEST_DIR/state"

# An installed node behind stubs. curl answers from $NODE_ANSWERS by the last part of the URL. A missing answer is an HTTP error.
NODE_ANSWERS="$TEST_DIR/answers"
mkdir -p "$TEST_DIR/node-bin" "$NODE_ANSWERS" "$TEST_DIR/state"
printf '#!/bin/sh\nexit 0\n' > "$TEST_DIR/node-bin/docker"
cat > "$TEST_DIR/node-bin/curl" <<'STUB'
#!/usr/bin/env bash
for argument in "$@"; do case "$argument" in http://*) answer="$NODE_ANSWERS/${argument##*/}" ;; esac; done
[[ -f "$answer" ]] || { echo "curl: (22) The requested URL returned error: 403" >&2; exit 22; }
cat "$answer"
STUB
chmod +x "$TEST_DIR"/node-bin/*
export NODE_ANSWERS
echo '{}' > "$TEST_DIR/state/identities.json"

# expect_status <passes|refuses> <description> <expected text> <connected-synchronizers answer> <balance answer, or empty for HTTP 403>
expect_status() {
  local expected_result="$1" description="$2" expected_text="$3" synchronizers="$4" balance="$5"
  echo ok > "$NODE_ANSWERS/readyz"
  echo '{"access_token":"token"}' > "$NODE_ANSWERS/token"
  echo '{"party_id":"guardian-1::1220"}' > "$NODE_ANSWERS/validator-user"
  echo "$synchronizers" > "$NODE_ANSWERS/connected-synchronizers"
  rm -f "$NODE_ANSWERS/balance"
  [[ -z "$balance" ]] || echo "$balance" > "$NODE_ANSWERS/balance"
  PATH="$TEST_DIR/node-bin:$PATH" expect "$expected_result" "$description" "$expected_text" "" status
}
connected='{"connectedSynchronizers":[{"synchronizerAlias":"global","synchronizerId":"global-domain::1220"}]}'
balance='{"effective_unlocked_qty":"5.0"}'
expect_status passes  "status of a healthy node" "network: connected" "$connected" "$balance"
expect_status passes  "status shows the balance" "Canton Coin balance: 5.0" "$connected" "$balance"
expect_status refuses "status without a network connection" "no connection to the Canton network" '{"connectedSynchronizers":[]}' "$balance"
expect_status refuses "status with only another network" "no connection to the Canton network" '{"connectedSynchronizers":[{"synchronizerAlias":"other"}]}' "$balance"
expect_status refuses "status with a refused validator login" "cannot read the wallet" "$connected" ""
expect_status refuses "status with an answer that has no balance" "cannot read the wallet" "$connected" '{}'
expect_status refuses "status shows the next step of a node with a problem" "Next: " '{"connectedSynchronizers":[]}' ""
rm -rf "$TEST_DIR/state"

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
[[ "$failures" -eq 0 ]] || { echo "$failures failed"; exit 1; }
echo "all passed"
