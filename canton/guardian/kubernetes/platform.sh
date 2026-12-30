# The Kubernetes parts of ./guardian. The command sources this file when PLATFORM=kubernetes.
# These functions replace the Docker functions of the same name.
# shellcheck shell=bash disable=SC2034

readonly KUBERNETES_DIR="$GUARDIAN_DIR/kubernetes"
readonly CHART_REPOSITORY=oci://ghcr.io/digital-asset/decentralized-canton-sync/helm
readonly PARTICIPANT_TIMEOUT=10m DATABASE_COPY_SECONDS=86400
TASK_POD_SECONDS=7200
readonly LOGIN_SECRET=canton-login
readonly LOGIN_FILES=(validator-client-secret guardiand-client-secret wormholescan-feed-client-secret validator-user guardiand-user
  wormholescan-feed-user signing.key signing.crt tls.key tls.crt installation-id)
# Two commands can run at the same time, for example a backup and a status check. Each has its own login files.
LOGIN_DIR="$STATE_DIR/run-$$"
readonly TOOLS_IMAGE=docker.io/nginxinc/nginx-unprivileged:1.30.6-alpine@sha256:f5116ed4606f3eb015dd4a8e28cb9b351476dc0ad4bc6e9f93b19cec130cdf03
readonly POSTGRES_IMAGE=docker.io/library/postgres:18.7-trixie@sha256:2ea8630df176ad090ec92136dee850397c5af8781e4bcf2e4162593691c61bbc
GUARDIAND_HOST="${GUARDIAND_HOST:-canton-gateway.$KUBE_NAMESPACE.svc.cluster.local}"

port_is_used() { (exec 3<> "/dev/tcp/127.0.0.1/$1") 2> /dev/null; }

# choose_local_ports: sets five free ports. With a fixed port, the command can reach another node on this computer.
choose_local_ports() {
  local attempt offset port
  for ((attempt = 0; attempt < 50; attempt++)); do
    offset=$((10000 + RANDOM % 30000))
    for port in 5001 5002 5003 5004 7575; do ! port_is_used $((port + offset)) || continue 2; done
    LEDGER_PORT=$((5001 + offset)) ADMIN_PORT=$((5002 + offset)) VALIDATOR_API_PORT=$((5003 + offset))
    LOGIN_PORT=$((5004 + offset)) JSON_API_PORT=$((7575 + offset))
    return 0
  done
  die "this computer has no free ports"
}
choose_local_ports
FORWARD_PIDS=()

kube() { kubectl --context "$KUBE_CONTEXT" --namespace "$KUBE_NAMESPACE" "$@"; }
helm_command() { helm --kube-context "$KUBE_CONTEXT" --namespace "$KUBE_NAMESPACE" "$@"; }

require_platform_tools() { require_tools kubectl helm shasum; }

check_platform_settings() {
  check_kube_context
  check_storage_class
  check_database_host
  check_database_password_file
  check_kms_region
  [[ "$KUBE_NAMESPACE" =~ ^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$ ]] || die "KUBE_NAMESPACE is not a Kubernetes name: '$KUBE_NAMESPACE'"
  [[ -f "$KUBERNETES_DIR/charts/$SPLICE_VERSION.sha256" ]] || die "this version of ./guardian has no Kubernetes charts for Splice $SPLICE_VERSION"
}

# ---------------------------------------------------------------- credentials

# The cluster keeps the login secrets. The files on this computer exist only while a command runs.
leave_platform() {
  stop_forwards
  rm -rf "$LOGIN_DIR"
  # A command that was refused leaves no empty directories.
  rmdir "$STATE_DIR/work" "$STATE_DIR" 2> /dev/null || true
}

load_login_files() {
  local login file
  login="$(kube get secret "$LOGIN_SECRET" --ignore-not-found -o json)" || die "cannot read the secrets of $KUBE_NAMESPACE"
  [[ -n "$login" ]] || return 1
  for file in "${LOGIN_FILES[@]}"; do
    jq -er --arg file "$file" '.data[$file]' <<<"$login" | base64 -d > "$LOGIN_DIR/secrets/$file" || die "the secret $LOGIN_SECRET has no $file"
  done
}

make_login_files() {
  local secrets="$LOGIN_DIR/secrets" file arguments=()
  for file in validator guardiand wormholescan-feed; do
    openssl rand -hex 32 > "$secrets/$file-client-secret"
    random_uuid > "$secrets/$file-user"
  done
  openssl genpkey -quiet -algorithm RSA -pkeyopt rsa_keygen_bits:2048 > "$secrets/signing.key"
  openssl req -x509 -new -key "$secrets/signing.key" -sha256 -days 3650 -subj /CN=canton > "$secrets/signing.crt"
  write_certificate
  make_installation_id
  for file in "${LOGIN_FILES[@]}"; do arguments+=("--from-file=$file=$secrets/$file"); done
  kube create secret generic "$LOGIN_SECRET" "${arguments[@]}" > /dev/null
}

write_certificate() {
  openssl req -x509 -newkey rsa:2048 -nodes -days "$CERTIFICATE_DAYS" \
    -config <(certificate_config canton-gateway "DNS:$GUARDIAND_HOST,DNS:canton-gateway,DNS:localhost,IP:127.0.0.1") \
    -keyout "$LOGIN_DIR/secrets/tls.key" -out "$LOGIN_DIR/secrets/tls.crt" 2> /dev/null
}

certificate_has_gateway_address() { openssl x509 -in "$1" -noout -checkhost "$GUARDIAND_HOST" | grep -q 'does match'; }

# renew_certificate: makes a new certificate when the one in the cluster is not current.
renew_certificate() {
  local file arguments=()
  ! certificate_is_current "$LOGIN_DIR/secrets/tls.crt" || return 0
  write_certificate
  for file in "${LOGIN_FILES[@]}"; do arguments+=("--from-file=$file=$LOGIN_DIR/secrets/$file"); done
  kube create secret generic "$LOGIN_SECRET" "${arguments[@]}" --dry-run=client -o yaml | kube replace -f - > /dev/null
  log "Made a new TLS certificate for $GUARDIAND_HOST"
}

report_new_certificate() {
  [[ -f "$STATE_DIR/genesis.done" ]] && ! cmp -s "$LOGIN_DIR/tls/tls.crt" "$STATE_DIR/guardiand/canton.crt" || return 0
  log "guardiand does not have the TLS certificate of the node. Run ./guardian verify, copy the files in $STATE_DIR/guardiand, then restart guardiand."
}

# The installation id is in the cluster and in STATE_DIR. It shows that STATE_DIR belongs to the node of the cluster.
make_installation_id() {
  random_uuid > "$LOGIN_DIR/secrets/installation-id"
  cp "$LOGIN_DIR/secrets/installation-id" "$STATE_DIR/installation-id"
}
check_state_belongs_to_node() {
  cmp -s "$LOGIN_DIR/secrets/installation-id" "$STATE_DIR/installation-id" || refuse_node_of_other_state
}
refuse_node_of_other_state() {
  die "the namespace $KUBE_NAMESPACE has a node, but $STATE_DIR does not belong to it. Use the computer that installed the node. If its files are lost, run ./guardian recover-state <backup.tar>"
}

require_onboarded() {
  ! is_onboarded || return 0
  [[ -s "$STATE_DIR/installation-id" || -z "$(kube get secret "$LOGIN_SECRET" --ignore-not-found -o name 2> /dev/null)" ]] || refuse_node_of_other_state
  die "the node is not installed yet. Run ./guardian up"
}

make_login_directory() {
  mkdir -p "$LOGIN_DIR"/{secrets,keycloak,tls,tokens} "$STATE_DIR/work"
  chmod 700 "$STATE_DIR"
  trap leave_platform EXIT
}

# make_state: makes the namespace and the login secrets when they are missing. Only `up` and `restore` call it.
make_state() {
  make_login_directory
  kube get namespace "$KUBE_NAMESPACE" > /dev/null 2>&1 || kube create namespace "$KUBE_NAMESPACE" > /dev/null
  if load_login_files; then
    check_state_belongs_to_node
    renew_certificate
  else
    ! is_onboarded || die "the namespace $KUBE_NAMESPACE has no node, but $STATE_DIR has the files of one. Are KUBE_CONTEXT and KUBE_NAMESPACE correct?"
    make_login_files
  fi
  use_login_files
}

# load_state: reads the login secrets of an installed node, and changes nothing in the cluster.
load_state() {
  make_login_directory
  load_login_files || die "the namespace $KUBE_NAMESPACE has no node. Are KUBE_CONTEXT and KUBE_NAMESPACE correct?"
  check_state_belongs_to_node
  use_login_files
}

use_login_files() {
  local secrets="$LOGIN_DIR/secrets"
  VALIDATOR_CLIENT_SECRET="$(cat "$secrets/validator-client-secret")"
  ADMIN_USER="$(cat "$secrets/validator-user")" WATCHER_USER="$(cat "$secrets/guardiand-user")"
  write_realm
  cp "$secrets/tls.key" "$secrets/tls.crt" "$LOGIN_DIR/tls/"
  if is_onboarded && kube get service keycloak > /dev/null 2>&1; then start_forwards; fi
}

# apply_secret <name> <key> <value> [<key> <value>]...: the values go through files, not through process arguments.
apply_secret() {
  local name="$1" directory
  shift
  directory="$(mktemp -d "$LOGIN_DIR/secrets/apply.XXXXXX")"
  while [[ $# -gt 0 ]]; do printf '%s' "$2" > "$directory/$1"; shift 2; done
  kube create secret generic "$name" --from-file="$directory" --dry-run=client -o yaml | kube apply -f - > /dev/null
  rm -rf "$directory"
}

apply_node_secrets() {
  local login_url=http://keycloak:8080/realms/canton/.well-known/openid-configuration
  apply_secret postgres-secrets postgresPassword "$(tr -d '\r\n' < "$DATABASE_PASSWORD_FILE")"
  apply_secret splice-app-validator-ledger-api-auth ledger-api-user "$ADMIN_USER" url "$login_url" client-id validator \
    client-secret "$VALIDATOR_CLIENT_SECRET" audience "$AUDIENCE"
  apply_secret splice-app-validator-participant-admin-api-auth ledger-api-user "$ADMIN_USER" url "$login_url" client-id validator \
    client-secret "$VALIDATOR_CLIENT_SECRET" audience "$AUDIENCE"
  apply_secret canton-login-realm canton-realm.json "$(cat "$LOGIN_DIR/keycloak/canton-realm.json")"
  apply_secret canton-gateway-tls tls.crt "$(cat "$LOGIN_DIR/tls/tls.crt")" tls.key "$(cat "$LOGIN_DIR/tls/tls.key")"
}

# ---------------------------------------------------------------- private access

# forward <service> <local:remote>...: kubectl stops when the pod restarts, so the loop starts it again.
forward() {
  local child=""
  trap 'kill "$child" 2> /dev/null; exit' TERM INT
  while kill -0 "$$" 2> /dev/null; do
    # Without the kube function, $! is the process id of kubectl.
    kubectl --context "$KUBE_CONTEXT" --namespace "$KUBE_NAMESPACE" port-forward --address 127.0.0.1 "$@" > /dev/null 2>&1 &
    child=$!
    wait "$child" || true
    sleep 1
  done
}

stop_forwards() {
  local pid
  for pid in "${FORWARD_PIDS[@]}"; do kill "$pid" 2> /dev/null || true; done
  FORWARD_PIDS=()
}

restart_forwards() {
  stop_forwards
  start_forwards
}

start_forwards() {
  [[ "${#FORWARD_PIDS[@]}" -eq 0 ]] || return 0
  forward svc/participant "$LEDGER_PORT:5001" "$ADMIN_PORT:5002" "$JSON_API_PORT:7575" & FORWARD_PIDS+=("$!")
  forward svc/validator-app "$VALIDATOR_API_PORT:5003" & FORWARD_PIDS+=("$!")
  forward svc/keycloak "$LOGIN_PORT:8080" & FORWARD_PIDS+=("$!")
  local attempt
  for ((attempt = 0; attempt < 30; attempt++)); do
    curl -fsS -m 3 -o /dev/null "http://127.0.0.1:$LOGIN_PORT/$REALM_URL_PATH/certs" 2> /dev/null && return 0
    sleep 1
  done
  die "cannot reach the login provider in the cluster"
}

platform_ceremony_settings() {
  printf '%s=%q\n' PARTICIPANT_LEDGER_API participant:5001 PARTICIPANT_ADMIN_API participant:5002 \
    CANTON_CONSOLE_IMAGE "$PARTICIPANT_IMAGE" CANTON_CONSOLE_KUBE_CONTEXT "$KUBE_CONTEXT" CANTON_CONSOLE_KUBE_NAMESPACE "$KUBE_NAMESPACE" \
    WATCHER_CANTON_RPC "$GUARDIAND_HOST:5001" OIDC_TOKEN_URL "https://$GUARDIAND_HOST:8443/$REALM_URL_PATH/token"
}

# ---------------------------------------------------------------- node

pull_charts() {
  local chart directory="$STATE_DIR/charts"
  mkdir -p "$directory"
  for chart in splice-participant splice-validator; do
    [[ -f "$directory/$chart-$SPLICE_VERSION.tgz" ]] ||
      helm pull "$CHART_REPOSITORY/$chart" --version "$SPLICE_VERSION" --destination "$directory" > /dev/null 2>&1 || die "cannot download $chart"
  done
  # SECURITY: a chart decides what runs in the cluster, and a release tag can move.
  (cd "$directory" && shasum -a 256 -c "$KUBERNETES_DIR/charts/$SPLICE_VERSION.sha256" > /dev/null 2>&1) ||
    { rm -rf "$directory"; die "the downloaded charts do not have the pinned checksums. Nothing is installed."; }
}

# write_guardian_values: the settings of this guardian for the two charts.
write_guardian_values() {
  local certs="http://keycloak:8080/$REALM_URL_PATH/certs"
  jq -n --arg name "$NAME" --arg region "$KMS_REGION" --arg host "$DATABASE_HOST" --arg certs "$certs" --arg audience "$AUDIENCE" --arg user "$ADMIN_USER" \
    '{nodeIdentifier: $name, kms: {region: $region}, persistence: {host: $host}, auth: {jwksUrl: $certs, targetAudience: $audience},
      adminApi: {auth: {jwksUrl: $certs, targetAudience: $audience, user: $user}}}' > "$STATE_DIR/participant.values.json"
  jq -n --arg name "$NAME" --arg host "$DATABASE_HOST" --arg certs "$certs" --arg audience "$AUDIENCE" --arg user "$ADMIN_USER" \
    --arg sponsor "$SPONSOR_URL" --arg scan "$SCAN_URL" --arg class "$STORAGE_CLASS" --arg contact "$CONTACT" --argjson topup "$TRAFFIC_TOPUP_BYTES_PER_SECOND" \
    '{nodeIdentifier: $name, validatorPartyHint: $name, svSponsorAddress: $sponsor, scanClient: {seedUrls: [$scan]}, persistence: {host: $host},
      pvc: {volumeStorageClass: $class}, validatorWalletUsers: [$user], contactPoint: $contact, auth: {audience: $audience, jwksUrl: $certs}}
      + (if $topup > 0 then {topup: {enabled: true, targetThroughput: $topup}} else {} end)' > "$STATE_DIR/validator.values.json"
}

# install_chart <participant|validator> [helm arguments]
install_chart() {
  local chart="$1"
  shift
  helm_command upgrade --install "$chart" "$STATE_DIR/charts/splice-$chart-$SPLICE_VERSION.tgz" \
    -f "$KUBERNETES_DIR/$chart.yaml" -f "$STATE_DIR/$chart.values.json" "$@" > /dev/null
}

create_service_account() { kube create serviceaccount "$1" --dry-run=client -o yaml | kube apply -f - > /dev/null; }

install_support() {
  local realm_sha256
  realm_sha256="$(openssl dgst -sha256 -r "$LOGIN_DIR/keycloak/canton-realm.json" | cut -d' ' -f1)"
  create_service_account canton-participant
  create_service_account canton-validator
  apply_node_secrets
  sed "s/REALM_SHA256/$realm_sha256/" "$KUBERNETES_DIR/support.yaml" | kube apply -f - > /dev/null
  kube rollout status deployment/keycloak --timeout=5m > /dev/null || die "the login provider does not start. See ./guardian logs keycloak"
}

# gateway_manifest: nginx reads its certificate only at its start, so a new certificate needs a new pod.
gateway_manifest() { sed "s/TLS_SHA256/$(sha256_of "$LOGIN_DIR/tls/tls.crt")/" "$KUBERNETES_DIR/gateway.yaml"; }

# check_node_keys: writes the ids of the KMS keys to a file, for aws_kms_access.sh.
check_node_keys() {
  local output
  output="$(run_ceremony_script kubernetes/check_node_keys.sh 2>&1)" || { echo "$output" >&2; die "the keys of the node are not correct, or the KMS does not sign"; }
  sed -n 's/^ *KMS key //p' <<<"$output" > "$WORK_DIR/kms-keys"
}

# check_keys_are_in_the_kms: runs before the onboarding secret is used. A node with other keys can never move to the KMS.
check_keys_are_in_the_kms() {
  refresh_tokens
  if [[ ! -s "$WORK_DIR/kms-keys" ]] && ! is_onboarded; then
    # The first start of the validator app makes the keys. With this sponsor, it cannot use the onboarding secret.
    apply_secret splice-app-validator-onboarding-validator secret unused
    install_chart validator --set svSponsorAddress=http://sponsor.invalid
  fi
  check_node_keys
  log "The signing keys of the node are ML-DSA-65 keys in the KMS"
}

start_node() {
  pull_charts
  write_guardian_values
  install_support
  install_chart participant --wait --timeout "$PARTICIPANT_TIMEOUT" || die "the participant does not start. See ./guardian logs participant"
  gateway_manifest | kube apply -f - > /dev/null
  start_forwards
  check_keys_are_in_the_kms
  if ! is_onboarded; then
    ONBOARDING_SECRET="$(read_onboarding_secret)" || exit 1
  fi
  # The chart needs this secret at each start. The validator app uses it only at the first start.
  if [[ -n "${ONBOARDING_SECRET:-}" ]]; then
    apply_secret splice-app-validator-onboarding-validator secret "$ONBOARDING_SECRET"
  elif ! kube get secret splice-app-validator-onboarding-validator > /dev/null 2>&1; then
    apply_secret splice-app-validator-onboarding-validator secret used
  fi
  install_chart validator
  wait_until_ready
  # kubectl keeps a connection to a pod that Kubernetes replaced.
  restart_forwards
}

validator_start_failure() {
  kube logs deployment/validator-app --tail 3000 2> /dev/null | jq -rRn '
    [inputs | fromjson? | select((.message | type) == "string" and (.message | test("app initialization: .* ?failed$")))] as $failures
    | if any($failures[]; .message | endswith("Initialization failed"))
      then $failures[0] | "\(.message): \(.stack_trace // "" | split("\n")[0])" else halt_error(1) end' 2> /dev/null
}
# node_is_ready: each deployment runs only its newest pod, and Kubernetes finds that pod ready.
node_is_ready() {
  kube get deployment participant validator-app -o json 2> /dev/null | jq -e '[.items[] | .metadata.generation == .status.observedGeneration
    and .status.replicas == 1 and .status.updatedReplicas == 1 and .status.readyReplicas == 1] | length == 2 and all' > /dev/null
}
restart_validator() {
  kube rollout restart deployment/validator-app > /dev/null
  kube rollout status deployment/validator-app --timeout=3m > /dev/null 2>&1 || true
}

# start_task_pod <name> <image> <overrides>: starts a pod that waits. On EKS, a network rule for one pod can also apply to the
# other pods of the cluster node that have the same name before the last hyphen. So each name needs a unique part before it.
start_task_pod() {
  local attempt
  kube run "$1" --image="$2" --restart=Never --overrides="$3" --command -- sleep "$TASK_POD_SECONDS" > /dev/null
  kube wait --for=condition=Ready "pod/$1" --timeout=3m > /dev/null
  # A new cluster node can refuse `exec` for a short time after its first pod is ready.
  for ((attempt = 0; attempt < 12; attempt++)); do
    ! kube exec "$1" -- true > /dev/null 2>&1 || break
    sleep 5
  done
}

# run_in_pod <image> <script> [overrides]: runs a script in a new pod, with the outbound address of the node. It uses
# `exec` in a ready pod: `kubectl run -i` can lose or repeat output.
run_in_pod() (
  name="guardian-$RANDOM$RANDOM-task"
  trap 'kube delete pod "$name" --now --ignore-not-found > /dev/null 2>&1' EXIT
  overrides='{"spec": {"automountServiceAccountToken": false}}'
  start_task_pod "$name" "$1" "${3:-$overrides}"
  kube exec -i "$name" -- sh -c "$2"
)

# The network accepts the address of the cluster, not the address of this computer.
read_network_version() {
  run_in_pod "$TOOLS_IMAGE" "curl -fsS -m 10 $SCAN_URL/api/scan/version" < /dev/null 2> /dev/null | jq -er .version
}

read_onboarding_secret() {
  check_onboarding_secret_file
  if [[ -n "$ONBOARDING_SECRET_FILE" ]]; then
    tr -d '[:space:]' < "$ONBOARDING_SECRET_FILE"
  elif [[ "$NETWORK" == devnet ]]; then
    run_in_pod "$TOOLS_IMAGE" "curl -fsS -m 20 -X POST $SPONSOR_URL/api/sv/v0/devnet/onboard/validator/prepare" < /dev/null ||
      die "the sponsor gave no onboarding secret. Is the outbound IP address of the cluster on the allowlist?"
  else
    die "there is no onboarding secret. Wormhole Labs sends it to you. Run ./guardian setup to save it."
  fi
}

# save_identities: with a KMS the file holds the public identity and the names of the KMS keys.
save_identities() {
  local attempt file="$STATE_DIR/identities.json"
  for ((attempt = 0; attempt < 24; attempt++)); do
    refresh_tokens
    if validator_api /v0/admin/participant/identities > "$file.new" 2> /dev/null && jq -e '.id and (.keys | length > 0)' "$file.new" > /dev/null; then
      mv "$file.new" "$file"
      return 0
    fi
    sleep 5
  done
  die "cannot save the node identity. Run ./guardian up again."
}

run_up() {
  local network_version problem
  check_version_is_not_older
  make_state
  if ! is_onboarded; then
    network_version="$(read_network_version)" || die "cannot read the version of the network. Run ./guardian check"
    problem="$(network_version_problem "$network_version")"
    [[ -z "$problem" ]] || die "$problem"
  fi
  if is_onboarded && [[ "$(installed_version)" != "$SPLICE_VERSION" ]]; then
    log "Installing Splice $SPLICE_VERSION. First, a backup."
    run_backup
  fi
  echo "$SPLICE_VERSION" > "$STATE_DIR/splice-version"
  is_onboarded || log "Installing $NAME on $NETWORK (Splice $SPLICE_VERSION)"
  start_node
  if ! is_onboarded; then
    save_identities
    log "Saved the node identity"
  fi
  log "The node is ready"
  update_guardian_info
  report_new_certificate
  print_next_step
}

# ---------------------------------------------------------------- operations

show_processes() { kube get pods | awk '{print $1, $2, $3, $4}' | column -t; }
show_storage() { :; }
# A node without access to its KMS keys passes each other check.
check_platform_status() {
  [[ -f "$OWNER_PUBLIC_KEY_FILE" ]] || { echo "OWNER_PUBLIC_KEY_FILE is not a file, so the test of the KMS keys did not run"; return; }
  (check_node_keys) > /dev/null 2>&1 && return 0
  echo "the node cannot sign with its KMS keys. Check the access of the service account canton-participant to the KMS"
}

# database_pod <script>: runs it with the Postgres tools. The password comes from the secret of the node.
database_pod() {
  run_in_pod "$POSTGRES_IMAGE" "$1" "$(jq -nc --arg image "$POSTGRES_IMAGE" --arg host "$DATABASE_HOST" --arg seconds "$TASK_POD_SECONDS" \
    '{spec: {automountServiceAccountToken: false, containers: [{name: "postgres", image: $image, command: ["sleep", $seconds], env: [
      {name: "PGHOST", value: $host}, {name: "PGUSER", value: "cnadmin"},
      {name: "PGPASSWORD", valueFrom: {secretKeyRef: {name: "postgres-secrets", key: "postgresPassword"}}}]}]}}')"
}

# expected_backup_kb: the size of the last backup. Before the first one, half of the databases. In our test it was a quarter.
expected_backup_kb() {
  local previous
  if previous="$(newest_backup)"; then
    echo "$(($(wc -c < "$previous") / 1024 + 1))"
  else
    database_pod "psql -d postgres -Atc \"select (pg_database_size('validator') + pg_database_size('participant')) / 2048\"" < /dev/null
  fi
}

run_backup() {
  local name partial database expected_kb
  require_onboarded
  load_state
  name="$PROJECT-$(date -u +%Y%m%dT%H%M%SZ)"
  TASK_POD_SECONDS="$DATABASE_COPY_SECONDS"
  mkdir -p "$BACKUP_DIR"
  make_partial_directory
  partial="$PARTIAL_DIR"
  trap 'rm -rf "$PARTIAL_DIR"; leave_platform' EXIT
  expected_kb="$(expected_backup_kb)" && [[ "$expected_kb" =~ ^[0-9]+$ ]] || die "cannot read the size of the databases"
  check_backup_disk_space "$expected_kb"
  date -u +%s > "$partial/created-at"
  # The backup of the validator app must be older than the backup of the participant.
  for database in validator participant; do
    database_pod "pg_dump -Fc $database" < /dev/null > "$partial/$database.dump"
    [[ "$(head -c 5 "$partial/$database.dump")" == PGDMP ]] || die "the backup of the database $database failed"
  done
  with_node_lock tar cf "$partial/state.tar" -C "$STATE_DIR" --exclude './run-*' --exclude ./charts . -C "$LOGIN_DIR" secrets
  tar cf "$partial/backup.tar" -C "$partial" created-at validator.dump participant.dump state.tar
  mv "$partial/backup.tar" "$BACKUP_DIR/$name.tar"
  rm -rf "$partial"
  list_backups | sort -r | tail -n "+$((BACKUPS_TO_KEEP + 1))" | while read -r old; do rm -f "$old"; done
  log "Wrote $BACKUP_DIR/$name.tar. It holds login secrets. Copy it to encrypted storage. A restore also needs your KMS keys."
}

show_logs() {
  local workload="$1"
  [[ "$workload" != validator ]] || workload=validator-app
  kube logs "deployment/$workload" --tail 80 | cut -c1-400
}
stop_node() { kube scale deployment participant validator-app --replicas=0 > /dev/null; }

restore_target() { echo "$KUBE_CONTEXT $KUBE_NAMESPACE $DATABASE_HOST"; }

# remove_incomplete_restore: `restore-incomplete` holds the target of the restore, then each database that it made.
remove_incomplete_restore() {
  local database marker="$STATE_DIR/restore-incomplete"
  [[ "$(head -n 1 "$marker")" == "$(restore_target)" ]] ||
    die "a restore to '$(head -n 1 "$marker")' did not finish. Set the same cluster, namespace and database server in guardian.conf."
  log "Removing the restore that did not finish"
  while read -r database; do
    database_pod "dropdb --if-exists $database" < /dev/null || die "cannot remove the database $database of the restore that did not finish"
  done < <(tail -n +2 "$marker")
  kube delete secret "$LOGIN_SECRET" --ignore-not-found > /dev/null
  rm -rf "$STATE_DIR"
}

run_restore() {
  local archive="${1:-}" unpacked age_days answer file arguments=() database databases
  [[ -f "$archive" ]] || die "'$archive' is not a file"
  [[ ! -f "$STATE_DIR/restore-incomplete" ]] || remove_incomplete_restore
  [[ ! -e "$STATE_DIR" ]] || die "$STATE_DIR exists. Restore only on a computer without the files of this node."
  ! kube get secret "$LOGIN_SECRET" > /dev/null 2>&1 || die "the namespace $KUBE_NAMESPACE has a node already. Restore into a new namespace or cluster."
  if [[ "${2:-}" != --old-node-is-stopped ]]; then
    read -r -p "Two running copies of one node can lose data. Type STOPPED when the old node is off: " answer
    [[ "$answer" == STOPPED ]] || die "stop the old node first"
  fi
  TASK_POD_SECONDS="$DATABASE_COPY_SECONDS"
  unpacked="$STATE_DIR/restore"
  mkdir -p "$unpacked"
  restore_target > "$STATE_DIR/restore-incomplete"
  tar xf "$archive" -C "$unpacked" created-at validator.dump participant.dump state.tar
  age_days=$((($(date -u +%s) - $(cat "$unpacked/created-at")) / 86400))
  ((age_days < RESTORE_MAX_AGE_DAYS)) || die "the backup is $age_days days old. The network accepts less than $RESTORE_MAX_AGE_DAYS days."
  tar xf "$unpacked/state.tar" -C "$STATE_DIR"
  trap leave_platform EXIT
  mkdir -p "$LOGIN_DIR"
  mv "$STATE_DIR/secrets" "$LOGIN_DIR/secrets"
  make_installation_id
  check_version_is_not_older
  kube get namespace "$KUBE_NAMESPACE" > /dev/null 2>&1 || kube create namespace "$KUBE_NAMESPACE" > /dev/null
  for file in "${LOGIN_FILES[@]}"; do arguments+=("--from-file=$file=$LOGIN_DIR/secrets/$file"); done
  kube create secret generic "$LOGIN_SECRET" "${arguments[@]}" > /dev/null
  make_state
  apply_node_secrets
  databases="$(database_pod "psql -d postgres -Atc 'select datname from pg_database'" < /dev/null)" || die "cannot read the databases of $DATABASE_HOST"
  for database in validator participant; do
    ! grep -qx "$database" <<<"$databases" || die "the database server has a database $database already. Restore needs an empty server."
  done
  for database in validator participant; do
    echo "$database" >> "$STATE_DIR/restore-incomplete"
    database_pod "createdb $database" < /dev/null || die "cannot create the database $database"
    database_pod "pg_restore -d $database --no-owner --single-transaction" < "$unpacked/$database.dump" || die "cannot restore the database $database"
  done
  rm -rf "$unpacked" "$STATE_DIR/restore-incomplete"
  echo "$SPLICE_VERSION" > "$STATE_DIR/splice-version"
  start_node
  log "Restored $NAME from a backup of $age_days days ago"
  print_next_step
}

# run_recover_state <backup.tar>: for a node that still runs, when the computer with STATE_DIR is lost.
run_recover_state() {
  local archive="${1:-}" target="$STATE_DIR" expected actual version
  [[ -f "$archive" ]] || die "'$archive' is not a file"
  [[ ! -e "$target" ]] || die "$target exists. Recover only on a computer without the files of this node."
  STATE_DIR="$(mktemp -d "$target.recover.XXXXXX")"
  WORK_DIR="$STATE_DIR/work" LOGIN_DIR="$STATE_DIR/run-$$"
  make_login_directory
  trap 'leave_platform; rm -rf "$STATE_DIR"' EXIT
  tar xOf "$archive" state.tar | tar xf - --exclude 'secrets*' -C "$STATE_DIR"
  load_login_files || die "the namespace $KUBE_NAMESPACE has no node. To build the node again, run ./guardian restore."
  use_login_files
  ADMIN_TOKEN="$(fetch_token validator)" || exit 1
  expected="$(jq -er .id "$STATE_DIR/identities.json")" || die "'$archive' has no node identity"
  actual="$(participant_api /v2/parties/participant-id | jq -er .participantId)" || die "the participant does not answer. Run ./guardian logs participant"
  [[ "${expected#PAR::}" == "${actual#PAR::}" ]] || die "'$archive' is the backup of another node. It has ${expected#PAR::}, and the cluster has ${actual#PAR::}."
  # The node can have a newer version than the backup.
  version="$(helm_command list --filter '^validator$' -o json | jq -er '.[0].chart | ltrimstr("splice-validator-")')" || die "cannot read the version of the node"
  echo "$version" > "$STATE_DIR/splice-version"
  cp "$LOGIN_DIR/secrets/installation-id" "$STATE_DIR/installation-id"
  leave_platform
  mv "$STATE_DIR" "$target"
  log "Recovered $target from $archive"
  log "If you signed a request or ran verify after this backup, do that step again."
}

# test_aws_login: asks for the AWS login of the participant pod.
test_aws_login() {
  # shellcheck disable=SC2016 # the variables are those of the pod
  run_in_pod "$TOOLS_IMAGE" '[ -n "$AWS_CONTAINER_CREDENTIALS_FULL_URI" ] || { echo "aws login not configured"; exit; }
    for attempt in 1 2 3 4 5; do
      ! curl -fsS -m 5 -o /dev/null -H "Authorization: $(cat "$AWS_CONTAINER_AUTHORIZATION_TOKEN_FILE")" "$AWS_CONTAINER_CREDENTIALS_FULL_URI" || { echo "aws login yes"; exit; }
      sleep 3
    done
    echo "aws login no answer"' \
    '{"spec": {"serviceAccountName": "canton-participant", "automountServiceAccountToken": false}}'
}

# last_event <kind> <name>: what Kubernetes reported last about an object.
last_event() {
  kube get events --field-selector "involvedObject.name=$2,involvedObject.kind=$1" --sort-by=.lastTimestamp \
    -o jsonpath='{range .items[*]}{.message}{"\n"}{end}' | tail -n 1 | cut -c1-300
}

# test_storage_class: makes a disk of 1 GB, and removes it.
test_storage_class() (
  name="guardian-$RANDOM$RANDOM-disk"
  trap 'kube delete pod "$name" --now --ignore-not-found > /dev/null 2>&1
    kube delete persistentvolumeclaim "$name" --wait=false --ignore-not-found > /dev/null 2>&1' EXIT
  jq -nc --arg name "$name" --arg class "$STORAGE_CLASS" --arg image "$TOOLS_IMAGE" '{apiVersion: "v1", kind: "List", items: [
    {apiVersion: "v1", kind: "PersistentVolumeClaim", metadata: {name: $name},
      spec: {accessModes: ["ReadWriteOnce"], storageClassName: $class, resources: {requests: {storage: "1Gi"}}}},
    {apiVersion: "v1", kind: "Pod", metadata: {name: $name}, spec: {automountServiceAccountToken: false,
      containers: [{name: "disk", image: $image, command: ["sleep", "600"], volumeMounts: [{name: "disk", mountPath: "/disk"}]}],
      volumes: [{name: "disk", persistentVolumeClaim: {claimName: $name}}]}}]}' | kube apply -f - > /dev/null
  kube wait --for=condition=Ready "pod/$name" --timeout=3m > /dev/null || {
    if [[ "$(kube get persistentvolumeclaim "$name" -o jsonpath='{.status.phase}')" == Bound ]]; then last_event Pod "$name" >&2; exit 1; fi
    echo "no disk: $(last_event PersistentVolumeClaim "$name")"
    exit
  }
  echo "disk ready"
  if [[ "$(kube get storageclass "$STORAGE_CLASS" -o jsonpath='{.reclaimPolicy}')" == Retain ]]; then
    volume="$(kube get persistentvolumeclaim "$name" -o jsonpath='{.spec.volumeName}')"
    kube patch persistentvolume "$volume" -p '{"spec": {"persistentVolumeReclaimPolicy": "Delete"}}' > /dev/null || echo "kept $volume"
  fi
)

# test_network_policies: a pod connects to the cluster API. Then a rule blocks all connections of this pod.
test_network_policies() (
  name="guardian-$RANDOM$RANDOM-blocked"
  trap 'kube delete networkpolicy "$name" --ignore-not-found > /dev/null 2>&1
    kube delete pod "$name" --now --ignore-not-found > /dev/null 2>&1' EXIT
  start_task_pod "$name" "$TOOLS_IMAGE" "$(jq -nc --arg name "$name" '{metadata: {labels: {"guardian-check": $name}}, spec: {automountServiceAccountToken: false}}')"
  # shellcheck disable=SC2016 # the variables are those of the pod
  kube exec "$name" -- sh -c 'for attempt in 1 2 3 4 5; do
      ! curl -ksS -m 3 -o /dev/null "https://$KUBERNETES_SERVICE_HOST:$KUBERNETES_SERVICE_PORT" || { echo "connection before the rule"; exit; }
      sleep 2
    done' | grep -q "connection before the rule" || { echo "a pod without a network rule cannot connect to the cluster API" >&2; exit 1; }
  jq -nc --arg name "$name" '{apiVersion: "networking.k8s.io/v1", kind: "NetworkPolicy", metadata: {name: $name},
    spec: {podSelector: {matchLabels: {"guardian-check": $name}}, policyTypes: ["Egress"], egress: []}}' | kube apply -f - > /dev/null
  # The network add-on can need some seconds to apply the rule. One failure alone can have a different cause.
  # shellcheck disable=SC2016
  kube exec "$name" -- sh -c 'failures=0
    for attempt in $(seq 25); do
      if curl -ksS -m 3 -o /dev/null "https://$KUBERNETES_SERVICE_HOST:$KUBERNETES_SERVICE_PORT" 2> /dev/null; then failures=0; else failures=$((failures + 1)); fi
      [ "$failures" -lt 3 ] || { echo "connection blocked"; exit; }
      sleep 2
    done
    echo "connection open"'
)

# check_cluster_features: tests what an EKS cluster gets from its add-ons or from EKS Auto Mode. Uses `report` of run_check.
check_cluster_features() {
  local results="$LOGIN_DIR/cluster-features" result feature processes=()
  mkdir -p "$results"
  create_service_account canton-participant
  for feature in aws_login storage_class network_policies; do
    "test_$feature" < /dev/null > "$results/$feature" 2> "$results/$feature.errors" &
    processes+=("$!")
  done
  # The results show a failed test.
  wait "${processes[@]}" || true
  # did_not_finish <feature>
  did_not_finish() { echo "did not finish: $(tail -n 1 "$results/$1.errors" | cut -c1-300 | grep . || echo "no answer from the test pod")"; }

  result="$(cat "$results/aws_login")"
  case "$result" in
    "aws login yes") report ok "the pods of canton-participant get an AWS login" ;;
    "aws login not configured") report problem "the pods of canton-participant have no AWS role. Run ./kubernetes/aws_kms_access.sh create. If you ran it in the last minute, run ./guardian check again" ;;
    "aws login no answer") report problem "the EKS Pod Identity Agent gives no AWS login. Install the add-on eks-pod-identity-agent. EKS Auto Mode includes it" ;;
    *) report problem "the test of the AWS login $(did_not_finish aws_login)" ;;
  esac
  result="$(cat "$results/storage_class")"
  case "$result" in
    "disk ready"*)
      report ok "the storage class $STORAGE_CLASS makes disks"
      [[ "$result" != *"kept "* ]] || echo "         the storage class keeps deleted disks: delete the volume ${result##*kept } of this test yourself"
      ;;
    "no disk: "*) report problem "the storage class $STORAGE_CLASS made no disk in 3 minutes. Kubernetes reports: ${result#no disk: }" ;;
    *) report problem "the test of the storage class $(did_not_finish storage_class)" ;;
  esac
  result="$(cat "$results/network_policies")"
  case "$result" in
    "connection blocked") report ok "the cluster enforces network policies" ;;
    "connection open") report problem "the cluster does not enforce network policies. Turn them on in the settings of the cluster network" ;;
    *) report problem "the test of the network policies $(did_not_finish network_policies)" ;;
  esac
}

run_check() {
  local problems=0 problem permission network_answer database_version total reachable network_version outbound_ip node_memory
  report() { if [[ "$1" == ok ]]; then echo "ok       $2"; else echo "PROBLEM  $2"; problems=$((problems + 1)); fi; }
  is_onboarded || show_onboarding_secret
  report ok "settings of $NAME on $NETWORK"
  kubectl --context "$KUBE_CONTEXT" version > /dev/null 2>&1 || die "cannot reach the cluster $KUBE_CONTEXT"
  for permission in "create deployments" "create secrets" "create networkpolicies.networking.k8s.io" "create persistentvolumeclaims" "create serviceaccounts" "create pods/portforward"; do
    # shellcheck disable=SC2086 # two words
    if [[ "$(kube auth can-i $permission 2> /dev/null)" == yes ]]; then report ok "right to $permission"; else report problem "no right to $permission in $KUBE_NAMESPACE"; fi
  done
  if kube get storageclass "$STORAGE_CLASS" > /dev/null 2>&1; then report ok "storage class $STORAGE_CLASS"; else report problem "the cluster has no storage class $STORAGE_CLASS"; fi
  node_memory="$(kube get nodes -o json | jq '[.items[].status.allocatable.memory | rtrimstr("Ki") | tonumber / 1000000 | floor] | max')"
  if ((node_memory >= MIN_MEMORY_GB)); then report ok "memory of the largest cluster node in GB: $node_memory"; else report problem "memory of the largest cluster node in GB: $node_memory, needs $MIN_MEMORY_GB"; fi
  kube get namespace "$KUBE_NAMESPACE" > /dev/null 2>&1 || kube create namespace "$KUBE_NAMESPACE" > /dev/null
  make_login_directory
  if load_login_files; then check_state_belongs_to_node; fi
  apply_secret postgres-secrets postgresPassword "$(tr -d '\r\n' < "$DATABASE_PASSWORD_FILE")"
  if database_version="$(database_pod 'psql -d postgres -Atc "show server_version_num"' < /dev/null 2> /dev/null)" && ((database_version >= 150000)); then
    report ok "Postgres $((database_version / 10000)) answers"
  else
    report problem "Postgres on $DATABASE_HOST does not answer the user cnadmin, or is older than 15"
  fi
  check_cluster_features
  # The network accepts the address of the cluster, not the address of this computer.
  network_answer="$(run_in_pod "$TOOLS_IMAGE" "echo ip \$(curl -fsS -m 10 https://checkip.amazonaws.com)
    echo version \$(curl -fsS -m 10 $SCAN_URL/api/scan/version)
    for url in \$(curl -fsS -m 10 $SCAN_URL/api/scan/v0/scans | grep -o '\"publicUrl\":\"[^\"]*\"' | cut -d'\"' -f4); do
      if curl -fsS -m 5 -o /dev/null \$url/api/scan/version; then echo scan yes; else echo scan no; fi; done" < /dev/null 2> /dev/null)" || true
  outbound_ip="$(sed -n 's/^ip //p' <<<"$network_answer")"
  echo "         outbound IP address of the cluster: ${outbound_ip:-unknown}. Wormhole Labs must have it."
  total="$(grep -c '^scan ' <<<"$network_answer" || true)" reachable="$(grep -c '^scan yes' <<<"$network_answer" || true)"
  # The network tolerates a third of its operators being wrong, so the node needs answers from more than a third.
  if ((total > 0 && reachable * 3 > total)); then
    report ok "network operators that answer: $reachable of $total"
  else
    report problem "network operators that answer: $reachable of $total, needs more than a third. The allowlist can take 2 to 7 days."
  fi
  network_version="$(sed -n 's/^version //p' <<<"$network_answer" | jq -r .version 2> /dev/null || true)"
  if [[ -z "$network_version" ]]; then
    echo "         network version: unknown until the network operators answer"
  elif problem="$(network_version_problem "$network_version")" && [[ -z "$problem" ]]; then
    report ok "Splice $SPLICE_VERSION, and the network runs $network_version"
  else
    report problem "$problem"
  fi
  ((problems == 0)) || die "$problems problem(s). Fix them before ./guardian up"
  echo "Next: ./guardian up"
}
