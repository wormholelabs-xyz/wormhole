#!/usr/bin/env bash
# ./guardian on Kubernetes against a stub cluster: whose node it is, long backups and the certificate. Needs no cluster.
set -uo pipefail
GUARDIAN_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEST_DIR="$(mktemp -d)"
trap 'rm -rf "$TEST_DIR"' EXIT
failures=0
export STUB_DIR="$TEST_DIR/cluster" STUB_CALLS="$TEST_DIR/calls"
mkdir -p "$TEST_DIR/bin" "$STUB_DIR"

# The cluster keeps the login secret in a file. Each call that changes the cluster goes to STUB_CALLS.
cat > "$TEST_DIR/bin/kubectl" <<'STUB'
#!/usr/bin/env bash
arguments=()
while [[ $# -gt 0 ]]; do case "$1" in --context | --namespace) shift 2 ;; *) arguments+=("$1"); shift ;; esac; done
set -- "${arguments[@]}"
secret_json() {
  local name="$1" argument file files=() data='{}'
  for argument in "${@:2}"; do
    case "$argument" in
      --from-file=*=*) file="${argument#--from-file=}"; files+=("$file") ;;
      --from-file=*) for file in "${argument#--from-file=}"/*; do files+=("$(basename "$file")=$file"); done ;;
    esac
  done
  for file in "${files[@]}"; do
    data="$(jq -c --arg key "${file%%=*}" --arg value "$(base64 < "${file#*=}" | tr -d '\n')" '. + {($key): $value}' <<<"$data")"
  done
  jq -nc --arg name "$name" --argjson data "$data" '{kind: "Secret", metadata: {name: $name}, data: $data}'
}
save_object() {
  local object name
  object="$(cat)"
  name="$(jq -r .metadata.name 2> /dev/null <<<"$object")"
  [[ -z "$name" ]] || printf '%s' "$object" > "$STUB_DIR/$name.json"
}
case "$*" in
  *--dry-run=client*) secret_json "$4" "$@"; exit ;;
  "get secret "*)
    if [[ ! -f "$STUB_DIR/$3.json" ]]; then [[ "$*" == *--ignore-not-found* ]]; exit; fi
    if [[ "$*" == *"-o name"* ]]; then echo "secret/$3"; else cat "$STUB_DIR/$3.json"; fi
    exit ;;
  "get deployment "*) jq -nc '{metadata: {generation: 1}, status: {observedGeneration: 1, replicas: 1, updatedReplicas: 1, readyReplicas: 1}} | {items: [., .]}'; exit ;;
  "get persistentvolumeclaim "*volumeName*) echo pvc-stub; exit ;;
  "get storageclass "*reclaimPolicy*) echo "${STUB_RECLAIM_POLICY:-Delete}"; exit ;;
  "get persistentvolumeclaim "*) [[ -n "${STUB_NO_DISK:-}" ]] && echo Pending || echo Bound; exit ;;
  "get events "*) echo "stub event"; exit ;;
  "get nodes "*) echo '{"items":[{"status":{"allocatable":{"memory":"32000000Ki"}}}]}'; exit ;;
  "port-forward "*) exec sleep 60 ;;
  "get "*) exit ;;
  "run "*) echo "$2" >> "$STUB_DIR/created"; [[ -z "${STUB_NO_POD:-}" ]] || { echo "exceeded quota: stub" >&2; exit 1; }; echo "$*" >> "$STUB_DIR/pods"; exit ;;
  "wait "*-disk*) [[ -z "${STUB_NO_DISK:-}${STUB_NO_ATTACH:-}" ]]; exit ;;
  "delete pod "*) echo "$*" >> "$STUB_DIR/removed"; exit ;;
  "patch persistentvolume "*) echo "Forbidden: stub" >&2; exit 1 ;;
  "delete persistentvolumeclaim "* | "delete networkpolicy "*) echo "$*" >> "$STUB_DIR/removed"; exit ;;
  "auth can-i "*) echo yes; exit ;;
  "wait "* | version) exit ;;
  "exec "*pg_dump*) [[ -z "${STUB_DUMP_SECONDS:-}" ]] || sleep "$STUB_DUMP_SECONDS"; echo PGDMP; exit ;;
  "exec "*server_version_num*) echo 180000; exit ;;
  "exec "*checkip*) printf 'ip 192.0.2.1\nversion {"version":"0.11.0"}\nscan yes\n'; exit ;;
  "exec "*AWS_CONTAINER_CREDENTIALS_FULL_URI*) echo "${STUB_AWS_LOGIN:-aws login yes}"; exit ;;
  "exec "*"connection before"*) echo "${STUB_BEFORE_RULE:-connection before the rule}"; exit ;;
  "exec "*"connection blocked"*) echo "${STUB_BLOCKED_POD:-connection blocked}"; exit ;;
  "exec "*pg_database_size*) echo "${STUB_DATABASE_KB:-1000}"; exit ;;
  "exec "*) exit ;;
esac
echo "$*" >> "$STUB_CALLS"
case "$*" in
  "create secret "*) secret_json "$4" "$@" | save_object ;;
  "apply "* | "replace "*) save_object ;;
esac
STUB
cat > "$TEST_DIR/bin/helm" <<'STUB'
#!/usr/bin/env bash
[[ "$*" != *" list "* ]] || { echo '[{"name":"validator","chart":"splice-validator-0.11.0"}]'; exit; }
echo "helm $*" >> "$STUB_CALLS"
STUB
cat > "$TEST_DIR/bin/curl" <<'STUB'
#!/usr/bin/env bash
case "$*" in
  *grant_type*) cat > /dev/null; echo '{"access_token":"stub"}' ;;
  *participant-id*) cat > /dev/null; echo "{\"participantId\": \"$(cat "$STUB_DIR/participant")\"}" ;;
  *connected-synchronizers*) cat > /dev/null; echo '{"connectedSynchronizers":[{"synchronizerAlias":"global","synchronizerId":"global-domain::1220cd"}]}' ;;
  *validator-user*) cat > /dev/null; echo '{"party_id":"guardian-1::1220ab"}' ;;
  *wallet/balance*) cat > /dev/null; echo '{"effective_unlocked_qty":"5.0"}' ;;
esac
STUB
cat > "$TEST_DIR/bin/df" <<'STUB'
#!/usr/bin/env bash
printf 'Filesystem\nstub 1 1 %s 1%% /\n' "${STUB_FREE_KB:-100000000}"
STUB
# macOS has no flock. This one takes the same kind of lock.
command -v flock > /dev/null || cat > "$TEST_DIR/bin/flock" <<'STUB'
#!/usr/bin/perl
use Fcntl ':flock';
my (undef, $seconds, $descriptor) = @ARGV;
open(my $file, ">&=", $descriptor) or exit 1;
for (0 .. $seconds * 10) { exit 0 if flock($file, LOCK_EX | LOCK_NB); select(undef, undef, undef, 0.1); }
exit 1;
STUB
chmod +x "$TEST_DIR"/bin/*
export PATH="$TEST_DIR/bin:$PATH"
printf 'guardian-1::1220ab' > "$STUB_DIR/participant"
echo password > "$TEST_DIR/database-password"
openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:2048 -out "$TEST_DIR/owner.pem" 2> /dev/null
# An ML-DSA-65 public key: the prefix that ./guardian checks, then 1952 bytes.
{ printf '308207b2300b0609608648016503040312038207a100' | xxd -r -p; head -c 1952 /dev/zero; } > "$TEST_DIR/owner.der"

# use_computer <name> [setting]: each computer has its own state directory. All use the same cluster.
use_computer() {
  STATE_DIR="$TEST_DIR/$1"
  export GUARDIAN_CONF="$TEST_DIR/$1.conf"
  cat > "$GUARDIAN_CONF" <<CONF
NAME=guardian-1
NETWORK=testnet
SPONSOR_URL=https://sponsor.invalid
OWNER_PUBLIC_KEY_FILE=$TEST_DIR/owner.der
GUARDIAN_ADDRESS=befa429d57cd18b7f8a4d91a2da9ab4af05d0fbe
STATE_DIR=$STATE_DIR
BACKUP_DIR=$TEST_DIR/$1-backups
PLATFORM=kubernetes
SPLICE_VERSION=0.11.0
KUBE_CONTEXT=test
DATABASE_HOST=db.invalid
DATABASE_PASSWORD_FILE=$TEST_DIR/database-password
KMS_REGION=us-east-2
STORAGE_CLASS=gp3
${2:-}
CONF
}
passes() { if "${@:2}"; then echo "PASS $1"; else echo "FAIL $1"; failures=$((failures + 1)); fi; }
# expect <passes|refuses> <description> <expected text> <command...>
expect() {
  local output result=passes
  output="$("$GUARDIAN_DIR/guardian" "${@:4}" 2>&1 < /dev/null)" || result=refuses
  if [[ "$result" == "$1" ]] && grep -qF -- "$3" <<<"$output"; then echo "PASS $2"; else
    echo "FAIL $2: $result, output: $output"; failures=$((failures + 1)); fi
}
sed -e '/^# -* main$/,$d' -e '/^GUARDIAN_DIR=/d' -e '/^readonly GUARDIAN_DIR$/d' -e '/^readonly NODE_DIR=/d' "$GUARDIAN_DIR/guardian" > "$TEST_DIR/functions.sh"
# in_guardian <code>: runs the code with the functions and the settings of the command.
in_guardian() {
  bash -c 'source "$1"; GUARDIAN_DIR="$2"; NODE_DIR="$2/node"; command_name=test; load_settings; check_settings; eval "$3"' \
    test "$TEST_DIR/functions.sh" "$GUARDIAN_DIR" "$1" 2>&1
}
cluster_is_unchanged() { [[ ! -s "$STUB_CALLS" ]]; }
login_field() { jq -r --arg name "$1" '.data[$name]' "$STUB_DIR/canton-login.json" | base64 -d; }
# install_node: the state after the first `up`.
install_node() {
  in_guardian make_state
  echo '{"id":"PAR::guardian-1::1220ab","keys":[1]}' > "$STATE_DIR/identities.json"
  echo 0.11.0 > "$STATE_DIR/splice-version"
}

# --- What the cluster must have
use_computer first
expect passes "check of a good cluster" "Next: ./guardian up" check
removes_its_objects() { [[ "$(grep -c "delete pod" "$STUB_DIR/removed")" == "$(($(wc -l < "$STUB_DIR/created") + 1))" && "$(grep -c "persistentvolumeclaim guardian-.*-disk" "$STUB_DIR/removed"):$(grep -c "networkpolicy guardian-.*-blocked" "$STUB_DIR/removed")" == 1:1 ]]; }
passes "check removes its disk and its network rule" removes_its_objects
# On EKS, a network rule can apply to each pod with the same name before the last hyphen.
passes "no two pods have the same name before the last hyphen" [ -z "$(awk '{print $2}' "$STUB_DIR/pods" | sed 's/-[^-]*$//' | sort | uniq -d)" ]
STUB_AWS_LOGIN="aws login not configured" expect refuses "a cluster without a KMS role for the participant" "PROBLEM  the pods of canton-participant have no AWS role. Run ./kubernetes/aws_kms_access.sh create" check
STUB_AWS_LOGIN="aws login no answer" expect refuses "a cluster without the Pod Identity Agent" "PROBLEM  the EKS Pod Identity Agent gives no AWS login" check
rm "$STUB_DIR/removed" "$STUB_DIR/created"
STUB_NO_DISK=1 expect refuses "a storage class that makes no disk" "PROBLEM  the storage class gp3 made no disk in 3 minutes. Kubernetes reports: stub event" check
passes "check removes its objects after a failure" removes_its_objects
STUB_NO_ATTACH=1 expect refuses "a disk that the pod does not get" "PROBLEM  the test of the storage class did not finish: stub event" check
STUB_RECLAIM_POLICY=Retain expect passes "a storage class that keeps deleted disks" "delete the volume pvc-stub of this test yourself" check
STUB_BLOCKED_POD="connection open" expect refuses "a cluster that ignores network rules" "PROBLEM  the cluster does not enforce network policies" check
STUB_BLOCKED_POD=" " expect refuses "a network rule test without an answer" "PROBLEM  the test of the network policies did not finish" check
STUB_BEFORE_RULE="no connection" expect refuses "a cluster that blocks each pod" "PROBLEM  the test of the network policies did not finish" check
STUB_NO_POD=1 expect refuses "a cluster that refuses the test pods" "PROBLEM  the test of the AWS login did not finish: exceeded quota: stub" check

# --- Whose node it is
rm -rf "$STUB_DIR"/*.json "$STUB_CALLS"
use_computer first
in_guardian make_state
installation="$(login_field installation-id)"
passes "the first installation gets an id" test "${#installation}" = 36
in_guardian make_state
passes "an installation that stopped can continue" test "$(login_field installation-id)" = "$installation"
install_node
: > "$STUB_CALLS"
use_computer second
expect refuses "up on a second computer" "does not belong to it" up
expect refuses "check on a second computer" "does not belong to it" check
expect refuses "sign on a second computer" "does not belong to it" sign "$TEST_DIR/owner.der"
expect refuses "backup on a second computer" "does not belong to it" backup
expect refuses "status on a second computer" "does not belong to it" status
passes "a refused command changes nothing in the cluster" cluster_is_unchanged
passes "a refused command leaves no state directory" test ! -e "$STATE_DIR"

use_computer first
mv "$STUB_DIR/canton-login.json" "$TEST_DIR/login"
expect refuses "up with an installed node and an empty cluster" "has no node" up
passes "and it installs nothing" cluster_is_unchanged
mv "$TEST_DIR/login" "$STUB_DIR/canton-login.json"

STUB_DATABASE_KB=4000000 STUB_FREE_KB=3000000 expect refuses "a first backup that does not fit on the disk" "BACKUP_DIR has" backup
expect passes "backup" "Wrote " backup
archive="$(find "$TEST_DIR/first-backups" -name '*.tar')"
use_computer second
expect passes "recover-state" "Recovered" recover-state "$archive"
passes "the recovered directory belongs to the node" test "$(cat "$STATE_DIR/installation-id")" = "$installation"
passes "the recovered directory has the version of the cluster" test "$(cat "$STATE_DIR/splice-version")" = 0.11.0
passes "the recovered directory has no login secrets" test -z "$(find "$STATE_DIR" -name '*secret*')"
passes "recover-state changes nothing in the cluster" cluster_is_unchanged
expect passes "backup on the recovered computer" "Wrote " backup
expect refuses "recover-state over an existing directory" "exists" recover-state "$archive"
use_computer third
printf 'guardian-2::1220ef' > "$STUB_DIR/participant"
expect refuses "recover-state with the backup of another node" "another node" recover-state "$archive"
passes "and it leaves no files" test -z "$(find "$TEST_DIR" -maxdepth 1 -name 'third*' ! -name third.conf ! -name '*.lock')"
printf 'guardian-1::1220ab' > "$STUB_DIR/participant"

# --- Backups
use_computer first
STUB_FREE_KB=5 expect refuses "a backup that does not fit on the disk" "BACKUP_DIR has" backup
passes "the pod of a backup can run for 24 hours" grep -q 'sleep.*86400' "$STUB_DIR/pods"
STUB_DUMP_SECONDS=8 "$GUARDIAN_DIR/guardian" backup > "$TEST_DIR/long-backup" 2>&1 &
long_backup=$!
for _ in {1..50}; do [[ -z "$(find "$TEST_DIR/first-backups" -name '*.dump')" ]] || break; sleep 0.2; done
expect refuses "a second backup at the same time" "a backup, ./guardian up or ./guardian restore is running" backup
expect refuses "up during a backup" "a backup, ./guardian up or ./guardian restore is running" up
expect refuses "sign during a backup reaches its own checks" "is not a ceremony request" sign "$TEST_DIR/owner.der"
passes "the first backup completes" wait "$long_backup"
mkdir "$TEST_DIR/first-backups/partial.99999999"
expect passes "a backup after one that was killed" "Wrote " backup
passes "and it removes the incomplete files" test -z "$(find "$TEST_DIR/first-backups" -name 'partial*')"

# --- Status and the certificate. The keys of the stub node are not in a KMS.
status_stubs='check_platform_status() { :; }; purchased_traffic() { echo 0; }; '
status_problem() { grep -q "PROBLEM: $1" <<<"$(in_guardian "$status_stubs run_status")"; }
status_has_no_problem() { local output; output="$(in_guardian "$status_stubs run_status")" && grep -q "^Next: " <<<"$output" && ! grep -q PROBLEM <<<"$output"; }
passes "status with a new backup" status_has_no_problem
mkdir "$TEST_DIR/new-backups" && mv "$TEST_DIR/first-backups"/*.tar "$TEST_DIR/new-backups/"
passes "status without a backup" status_problem "there is no backup"
touch "$TEST_DIR/first-backups/canton-guardian-1-b-$(date -u +%Y%m%dT%H%M%SZ).tar"
passes "the backup of a node with a similar name does not count" status_problem "there is no backup"
touch "$TEST_DIR/first-backups/canton-guardian-1-$(jq -nr 'now - 90000 | strftime("%Y%m%dT%H%M%SZ")').tar"
passes "status with a backup of 25 hours ago" status_problem "the last backup is older than 24 hours"
touch "$TEST_DIR/first-backups/canton-guardian-1-$(jq -nr 'now - 82800 | strftime("%Y%m%dT%H%M%SZ")').tar"
passes "status with a backup of 23 hours ago" status_has_no_problem

certificate_text() { openssl x509 -noout -text <<<"$(login_field tls.crt)"; }
passes "the certificate cannot sign other certificates" grep -q 'CA:FALSE' <<<"$(certificate_text)"
openssl req -x509 -newkey rsa:2048 -nodes -days 1825 -subj /CN=canton-gateway -addext "subjectAltName=DNS:canton-gateway.canton.svc.cluster.local" \
  -addext basicConstraints=critical,CA:TRUE -keyout "$TEST_DIR/ca.key" -out "$TEST_DIR/ca.crt" 2> /dev/null
jq -c --arg certificate "$(base64 < "$TEST_DIR/ca.crt" | tr -d '\n')" '.data["tls.crt"] = $certificate' "$STUB_DIR/canton-login.json" > "$TEST_DIR/login"
mv "$TEST_DIR/login" "$STUB_DIR/canton-login.json"
passes "status with a CA certificate" grep -q "certificate needs a renewal" <<<"$(in_guardian "$status_stubs run_status")"
in_guardian make_state
passes "a CA certificate is replaced" grep -q 'CA:FALSE' <<<"$(certificate_text)"
certificate="$(login_field tls.crt)"
in_guardian make_state
passes "the same name keeps the certificate" test "$(login_field tls.crt)" = "$certificate"
use_computer first GUARDIAND_HOST=canton.example.com
in_guardian load_state
passes "a command that only reads keeps the certificate" test "$(login_field tls.crt)" = "$certificate"
in_guardian make_state
passes "a new name gives a new certificate" grep -q "does match" <<<"$(login_field tls.crt | openssl x509 -noout -checkhost canton.example.com)"
passes "the other login files stay" test "$(login_field installation-id)" = "$installation"
certificate="$(login_field tls.crt)"
in_guardian make_state
passes "the next up keeps the new certificate" test "$(login_field tls.crt)" = "$certificate"
sed -i.bak 's/^readonly CERTIFICATE_DAYS=1825 /readonly CERTIFICATE_DAYS=30 /' "$TEST_DIR/functions.sh"
use_computer first GUARDIAND_HOST=canton.example.net
in_guardian make_state
sed -i.bak 's/^readonly CERTIFICATE_DAYS=30 /readonly CERTIFICATE_DAYS=1825 /' "$TEST_DIR/functions.sh"
passes "status with a certificate that expires soon" grep -q "certificate needs a renewal" <<<"$(in_guardian "$status_stubs run_status")"
certificate="$(login_field tls.crt)"
in_guardian make_state
passes "a certificate that expires soon is renewed" test "$(login_field tls.crt)" != "$certificate"
first_gateway="$(in_guardian 'make_state; gateway_manifest')"
use_computer first GUARDIAND_HOST=canton.example.org
passes "a new certificate gives the gateway a new pod" test "$(in_guardian 'make_state; gateway_manifest')" != "$first_gateway"
touch "$STATE_DIR/genesis.done"
passes "after genesis, up tells to update guardiand" grep -q "restart guardiand" <<<"$(in_guardian 'make_state; report_new_certificate')"

use_computer first OWNER_PUBLIC_KEY_FILE=/none
expect passes "backup without the owner public key" "Wrote " backup
passes "status names the missing owner public key" grep -q "PROBLEM: OWNER_PUBLIC_KEY_FILE" <<<"$("$GUARDIAN_DIR/guardian" status 2>&1)"

((failures == 0)) && echo "all passed" || { echo "$failures failed"; exit 1; }
