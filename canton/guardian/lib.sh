# Shared functions of the guardian scripts. Source this file; do not run it.
# Needs bash 4, curl, jq, java 17 or later and the Canton console jar of your participant release.
# shellcheck shell=bash

GUARDIAN_SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly GUARDIAN_SCRIPT_DIR
readonly GUARDIAN_CONSOLE_DIR="$GUARDIAN_SCRIPT_DIR/console"
readonly CURL_CONNECT_TIMEOUT_SECONDS=10
# The signer time limit of prelude.canton (ownerSignerMaxSecondsLimit).
readonly OWNER_SIGNER_MAX_SECONDS_LIMIT=3600
# The longest console step is `party_setup.sh sign` with the slowest signer: six hashes, and 600 s for the console.
readonly CONSOLE_POD_START_MAX_SECONDS=300
readonly CONSOLE_MAX_TIMEOUT_SECONDS=$(( OWNER_SIGNER_MAX_SECONDS_LIMIT * 6 + 600 ))

# The variables that the console scripts read. A console in a container gets these and no others.
readonly CONSOLE_ENVIRONMENT=(SYNCHRONIZER_ALIAS GUARDIAN_RUN_MARKER GUARDIAN_NAME PARTY_SETUP_STEP PREPARED_STEP
  OWNER_PUBLIC_KEY_FILE OWNER_SIGNER_ARGV OWNER_SIGNATURES_FILE OWNER_SIGNATURES_OUTPUT_FILE OWNER_SIGNER_MAX_SECONDS
  GUARDIAN_INFO_FILE GUARDIAN_INFO_FILES REQUEST_FILE RESPONSE_FILE RESPONSE_FILES HASHES_FILE PARTIES_FILE DECODED_FILE
  EXPECTED_HASH NAMESPACE_THRESHOLD CONFIRMATION_THRESHOLD PARTY_SETUP_PARTY_NAMES
  SEQUENCER_PUBLIC_API_URL SEQUENCER_PUBLIC_API_TLS_NAME)

die() {
  echo "error: $*" >&2
  exit 1
}

log() {
  echo "==> $*" >&2
}

# absolute_path <path>: a relative path is taken from the current directory. The console runs in another directory,
# so each path that it gets must be absolute.
absolute_path() {
  if [[ "$1" == /* ]]; then
    printf '%s\n' "$1"
  else
    printf '%s\n' "$PWD/$1"
  fi
}

require_tools() {
  local tool
  for tool in "$@"; do
    command -v "$tool" > /dev/null || die "$tool is not installed"
  done
}

require_vars() {
  local name missing=()
  for name in "$@"; do
    [[ -n "${!name:-}" ]] || missing+=("$name")
  done
  [[ "${#missing[@]}" -eq 0 ]] || die "not set in $GUARDIAN_ENV_FILE: ${missing[*]}"
}

# load_config: reads GUARDIAN_ENV_FILE (default guardian.env beside the scripts) and checks the common settings.
load_config() {
  local path_variable
  GUARDIAN_ENV_FILE="${GUARDIAN_ENV_FILE:-$GUARDIAN_SCRIPT_DIR/guardian.env}"
  [[ -f "$GUARDIAN_ENV_FILE" ]] || die "$GUARDIAN_ENV_FILE is missing; copy guardian.env.example and fill it in"
  set -a
  # shellcheck disable=SC1090
  . "$GUARDIAN_ENV_FILE"
  set +a
  require_tools curl jq
  require_vars GUARDIAN_NAME WORK_DIR PARTICIPANT_JSON_API_URL
  SYNCHRONIZER_ALIAS="${SYNCHRONIZER_ALIAS:-global}"
  CURL_MAX_TIME_SECONDS="${CURL_MAX_TIME_SECONDS:-120}"
  [[ "$CURL_MAX_TIME_SECONDS" =~ ^[1-9][0-9]*$ ]] || die "CURL_MAX_TIME_SECONDS is not a positive integer"
  PARTICIPANT_JSON_API_URL="${PARTICIPANT_JSON_API_URL%/}"
  OWNER_SIGNER_MAX_SECONDS="${OWNER_SIGNER_MAX_SECONDS:-30}"
  [[ "$OWNER_SIGNER_MAX_SECONDS" =~ ^[1-9][0-9]{0,3}$ ]] && (( OWNER_SIGNER_MAX_SECONDS <= OWNER_SIGNER_MAX_SECONDS_LIMIT )) ||
    die "OWNER_SIGNER_MAX_SECONDS is not 1 to $OWNER_SIGNER_MAX_SECONDS_LIMIT"
  for path_variable in WORK_DIR CANTON_CONSOLE_JAR OWNER_PUBLIC_KEY_FILE OWNER_SIGNATURES_FILE; do
    [[ -z "${!path_variable:-}" ]] || printf -v "$path_variable" '%s' "$(absolute_path "${!path_variable}")"
  done
  mkdir -p "$WORK_DIR"
  chmod 700 "$WORK_DIR"
  SESSION_DIR="$(mktemp -d "$WORK_DIR/session-XXXXXX")"
  trap 'rm -rf "$SESSION_DIR"' EXIT
}

# oidc_token <client-id> <client-secret-file>: an access token of the client-credentials grant.
oidc_token() {
  local client_id="$1" client_secret_file="$2" audience_arguments=()
  require_vars OIDC_TOKEN_URL
  [[ "$OIDC_TOKEN_URL" == https://* ]] || die "OIDC_TOKEN_URL is not an https URL"
  [[ -r "$client_secret_file" ]] || die "cannot read the client secret file $client_secret_file"
  if [[ -n "${OIDC_AUDIENCE:-}" ]]; then
    audience_arguments=(--data-urlencode "audience=$OIDC_AUDIENCE")
  fi
  # curl reads the secret from stdin, so that it stays out of the process arguments. The line end of the file is not
  # part of the secret.
  tr -d '\r\n' < "$client_secret_file" |
    curl -fsS --connect-timeout "$CURL_CONNECT_TIMEOUT_SECONDS" --max-time "$CURL_MAX_TIME_SECONDS" "$OIDC_TOKEN_URL" \
      --data-urlencode "grant_type=client_credentials" \
      --data-urlencode "client_id=$client_id" \
      --data-urlencode "client_secret@-" \
      "${audience_arguments[@]}" |
    jq -er '.access_token' || die "the token request failed for the client $client_id"
}

# role_token <admin|watcher>: a Ledger API token of that role. A token file has priority over the OIDC client.
#   admin    A user with participant admin rights: users, DAR upload, vetting, console.
#   watcher  The watcher user: only CanReadAs(guardianGovernance). The read checks and the emitter scan use it.
role_token() {
  local role="$1" token_file_variable client_id_variable client_secret_file_variable
  case "$role" in
    admin) token_file_variable=ADMIN_TOKEN_FILE client_id_variable=ADMIN_CLIENT_ID client_secret_file_variable=ADMIN_CLIENT_SECRET_FILE ;;
    watcher) token_file_variable=WATCHER_TOKEN_FILE client_id_variable=WATCHER_CLIENT_ID client_secret_file_variable=WATCHER_CLIENT_SECRET_FILE ;;
    *) die "unknown token role $role" ;;
  esac
  if [[ -n "${!token_file_variable:-}" ]]; then
    [[ -r "${!token_file_variable}" ]] || die "cannot read ${!token_file_variable}"
    tr -d '[:space:]' < "${!token_file_variable}"
    return
  fi
  [[ -n "${!client_id_variable:-}" && -n "${!client_secret_file_variable:-}" ]] ||
    die "set $token_file_variable, or $client_id_variable and $client_secret_file_variable, in $GUARDIAN_ENV_FILE"
  oidc_token "${!client_id_variable}" "${!client_secret_file_variable}"
}

# auth_header_file <admin|watcher>: path of a 0600 file with the Authorization header of that role.
# curl reads it with -H "@<file>", so the token stays out of the process arguments.
auth_header_file() {
  local role="$1" header_file="$SESSION_DIR/$1.auth" token
  if [[ ! -f "$header_file" ]]; then
    token="$(role_token "$role")" || exit 1
    [[ -n "$token" ]] || die "the $role token is empty"
    (umask 077 && printf 'Authorization: Bearer %s\n' "$token" > "$header_file")
  fi
  printf '%s\n' "$header_file"
}

# token_file <admin|watcher>: path of a 0600 file with only the token of that role.
token_file() {
  local role="$1" file="$SESSION_DIR/$1.token" header_file
  header_file="$(auth_header_file "$role")" || exit 1
  if [[ ! -f "$file" ]]; then
    (umask 077 && sed -e 's/^Authorization: Bearer //' "$header_file" > "$file")
  fi
  printf '%s\n' "$file"
}

# forget_tokens: the next call of each role gets a new token. An OIDC token can expire in a long wait.
forget_tokens() {
  rm -f "$SESSION_DIR"/*.auth "$SESSION_DIR"/*.token
}

# token_subject <admin|watcher>: the sub claim of the token, which is the Ledger API user id.
token_subject() {
  local payload
  payload="$(cut -d. -f2 < "$(token_file "$1")" | tr '_-' '/+')"
  while (( ${#payload} % 4 != 0 )); do payload+="="; done
  base64 -d <<<"$payload" | jq -er '.sub' || die "the $1 token has no sub claim"
}

# api <admin|watcher> <GET|POST|PATCH> <path> [json-body]: one bounded JSON Ledger API call. Fails on an HTTP error
# and prints the response body of the error. The body goes through a file: a genesis execute body with ML-DSA-65
# signatures is larger than the 128 KiB that Linux allows for one argument.
api() {
  local role="$1" method="$2" path="$3" header_file response_headers_file body_file="" body_arguments=() curl_status=0
  header_file="$(auth_header_file "$role")" || exit 1
  if [[ $# -ge 4 ]]; then
    body_file="$(mktemp "$SESSION_DIR/api-body-XXXXXX")"
    printf '%s' "$4" > "$body_file"
    body_arguments=(-H 'Content-Type: application/json' --data-binary "@$body_file")
  fi
  response_headers_file="$(mktemp "$SESSION_DIR/api-headers-XXXXXX")"
  curl -sS --fail-with-body -D "$response_headers_file" --connect-timeout "$CURL_CONNECT_TIMEOUT_SECONDS" --max-time "$CURL_MAX_TIME_SECONDS" \
    -X "$method" "$PARTICIPANT_JSON_API_URL$path" -H "@$header_file" "${body_arguments[@]}" || curl_status=$?
  # A participant without free network traffic answers 503.
  if (( curl_status != 0 )) && grep -qE '^HTTP/[0-9.]+ 503' "$response_headers_file"; then
    log "The node cannot send to the network now. If ./guardian status shows no problem, wait 20 minutes for new free traffic. Then run the same command again."
  fi
  rm -f "$response_headers_file" "$body_file"
  return "$curl_status"
}

# participant_id: the id of your participant, from the Ledger API.
participant_id() {
  api admin GET /v2/parties/participant-id | jq -er .participantId
}

# check_party_id <label> <party-id>: <hint>::1220<64 lowercase hex>.
check_party_id() {
  [[ "$2" =~ ^[A-Za-z][A-Za-z0-9_-]*::1220[0-9a-f]{64}$ ]] || die "$1 is not <hint>::1220<64 hex>: '$2'"
}

# load_parties: reads the party record that `party_setup.sh verify` wrote.
load_parties() {
  PARTIES_FILE="${PARTIES_FILE:-$WORK_DIR/parties.json}"
  [[ -f "$PARTIES_FILE" ]] || die "$PARTIES_FILE is missing; run party_setup.sh verify first"
  GG_PARTY="$(jq -er '.parties.guardianGovernance' "$PARTIES_FILE")"
  FEE_CUSTODY_PARTY="$(jq -er '.parties.feeCustody' "$PARTIES_FILE")"
  NTT_CUSTODY_PARTY="$(jq -er '.parties.nttCustody' "$PARTIES_FILE")"
  ONBOARDING_FEE_ADMIN_PARTY="$(jq -er '.parties.onboardingFeeAdmin' "$PARTIES_FILE")" || die "$PARTIES_FILE has no onboardingFeeAdmin"
  check_party_id guardianGovernance "$GG_PARTY"
  check_party_id feeCustody "$FEE_CUSTODY_PARTY"
  check_party_id nttCustody "$NTT_CUSTODY_PARTY"
  check_party_id onboardingFeeAdmin "$ONBOARDING_FEE_ADMIN_PARTY"
  [[ "${FEE_CUSTODY_PARTY#*::}" == "${GG_PARTY#*::}" && "${NTT_CUSTODY_PARTY#*::}" == "${GG_PARTY#*::}" &&
    "${ONBOARDING_FEE_ADMIN_PARTY#*::}" == "${GG_PARTY#*::}" ]] ||
    die "the four parties of $PARTIES_FILE are not in one namespace"
  # The party record has the logical synchronizer id, which stays the same through a synchronizer upgrade. The JSON
  # Ledger API takes it.
  LOGICAL_SYNCHRONIZER_ID="$(jq -er '.synchronizerId' "$PARTIES_FILE")"
  [[ "$LOGICAL_SYNCHRONIZER_ID" =~ ^[^:]+::[^:]+$ ]] ||
    die "synchronizerId of $PARTIES_FILE is not a logical synchronizer id <name>::<fingerprint>"
}

# active_contracts <role> <party> <template-id>: the created events of the active contracts of that template that the
# party sees on your participant, as a JSON array.
active_contracts() {
  local role="$1" party="$2" template_id="$3" ledger_end
  ledger_end="$(api "$role" GET /v2/state/ledger-end | jq -er .offset)" || die "cannot read the ledger end"
  api "$role" POST /v2/state/active-contracts "$(jq -n --argjson end "$ledger_end" --arg party "$party" --arg templateId "$template_id" '{
    activeAtOffset: $end,
    eventFormat: {filtersByParty: {($party): {cumulative: [
      {identifierFilter: {TemplateFilter: {value: {templateId: $templateId, includeCreatedEventBlob: false}}}}]}}, verbose: false}}')" |
    jq -c '[.[] | .contractEntry.JsActiveContract?.createdEvent // empty]'
}

# vetted_packages: the packages that your participant vets, as [{packageId, name, version}].
readonly VETTING_PAGE_SIZE=100
readonly VETTING_MAX_PAGES=100
vetted_packages() {
  local own_participant_id page_token="" page all_packages="[]" page_number
  own_participant_id="$(participant_id)" || die "cannot read the participant id"
  for (( page_number = 1; page_number <= VETTING_MAX_PAGES; page_number++ )); do
    page="$(api admin POST /v2/package-vetting/list "$(jq -n --arg pid "$own_participant_id" --arg token "$page_token" \
      --argjson size "$VETTING_PAGE_SIZE" '{topologyStateFilter: {participantIds: [$pid]}, pageToken: $token, pageSize: $size}')")" ||
      die "cannot list the vetted packages"
    all_packages="$(jq -c --argjson page "$page" \
      '. + [$page.vettedPackages[]?.packages[] | {packageId, name: .packageName, version: .packageVersion}]' <<<"$all_packages")"
    page_token="$(jq -r '.nextPageToken // ""' <<<"$page")"
    if [[ -z "$page_token" ]]; then
      jq -c 'unique' <<<"$all_packages"
      return
    fi
  done
  die "the vetted package list has more than $VETTING_MAX_PAGES pages"
}

console_kubectl() { kubectl --context "$CANTON_CONSOLE_KUBE_CONTEXT" --namespace "$CANTON_CONSOLE_KUBE_NAMESPACE" "$@"; }

# run_console_in_pod <timeout-seconds> <java-arguments> <console-argument>...: the console reads the public API of the
# network operators, which accept only the outbound address of the cluster. The pod gets a copy of WORK_DIR at the same
# path. The new files of the console come back.
run_console_in_pod() (
  timeout_seconds="$1" java_arguments="$2"
  shift 2
  pod="guardian-console-$RANDOM$RANDOM"
  trap 'console_kubectl delete pod "$pod" --now --ignore-not-found --wait=false' EXIT
  console_environment=("HOME=$PWD")
  for name in "${CONSOLE_ENVIRONMENT[@]}"; do [[ -z "${!name:-}" ]] || console_environment+=("$name=${!name}"); done
  jq -n --arg pod "$pod" --arg image "$CANTON_CONSOLE_IMAGE" --arg directory "$WORK_DIR" --arg seconds "$((timeout_seconds + CONSOLE_POD_START_MAX_SECONDS))" '
    {apiVersion: "v1", kind: "Pod", metadata: {name: $pod}, spec: {restartPolicy: "Never", automountServiceAccountToken: false,
      securityContext: {runAsNonRoot: true, runAsUser: 1001, runAsGroup: 1001, fsGroup: 1001, seccompProfile: {type: "RuntimeDefault"}},
      containers: [{name: "console", image: $image, command: ["sleep", $seconds], volumeMounts: [{name: "work", mountPath: $directory}],
        securityContext: {allowPrivilegeEscalation: false, capabilities: {drop: ["ALL"]}},
        resources: {requests: {cpu: "100m", memory: "1Gi"}, limits: {memory: "2Gi"}}}],
      volumes: [{name: "work", emptyDir: {medium: "Memory"}}]}}' | console_kubectl create -f -
  console_kubectl wait --for=condition=Ready "pod/$pod" --timeout="$CONSOLE_POD_START_MAX_SECONDS"s
  # The image has BusyBox tar.
  work_files=("$WORK_DIR"/*)
  work_files=("${work_files[@]##*/}")
  COPYFILE_DISABLE=1 tar -C "$WORK_DIR" --no-xattrs --exclude logs -cf - "${work_files[@]}" | console_kubectl exec -i "$pod" -- tar -C "$WORK_DIR" -oxf -
  # shellcheck disable=SC2016 # the pod expands this
  console_kubectl exec "$pod" -- env "${console_environment[@]}" timeout -k 10 "$timeout_seconds" sh -c \
    'cd "$HOME" && exec java '"$java_arguments"' "-Duser.home=$HOME" -jar /app/lib/canton-open-source-*.jar "$@"' sh "$@" < /dev/null || true
  # The log goes to stdout, so the archive goes to a file.
  # shellcheck disable=SC2016
  console_kubectl exec "$pod" -- sh -c 'cd "$1" && tar --exclude "session-*/console" -cf - *' sh "$WORK_DIR" > "$PWD/console-files.tar"
  tar -C "$WORK_DIR" -xf "$PWD/console-files.tar"
)

# run_console <timeout-seconds> <name> <console-script>...: runs the scripts as one bootstrap script against your
# participant, after prelude.canton. Shows the GUARDIAN lines. The complete console output goes to
# $WORK_DIR/logs/<name>-<time>.log. Fails unless the script reached its last line.
# Each run gets a new admin token. Each path in the environment of a script must be absolute.
# With CANTON_CONSOLE_IMAGE the console runs in that image, in the Docker network CANTON_CONSOLE_NETWORK, or in a new pod
# of CANTON_CONSOLE_KUBE_NAMESPACE. Then each path must also be in WORK_DIR.
run_console() {
  local timeout_seconds="$1" name="$2" log_file bootstrap_script console_config admin_token run_marker timeout_command=()
  shift 2
  require_tools openssl
  require_vars PARTICIPANT_ADMIN_API PARTICIPANT_LEDGER_API
  if [[ -n "${CANTON_CONSOLE_IMAGE:-}" ]]; then
    if [[ -n "${CANTON_CONSOLE_KUBE_NAMESPACE:-}" ]]; then
      require_tools kubectl
      require_vars CANTON_CONSOLE_KUBE_CONTEXT
    else
      require_tools docker
      require_vars CANTON_CONSOLE_NETWORK
    fi
  else
    require_tools java
    require_vars CANTON_CONSOLE_JAR
    [[ -f "$CANTON_CONSOLE_JAR" ]] || die "CANTON_CONSOLE_JAR $CANTON_CONSOLE_JAR is missing; run fetch_console_jar.sh"
  fi
  [[ "$timeout_seconds" =~ ^[1-9][0-9]*$ ]] && (( timeout_seconds <= CONSOLE_MAX_TIMEOUT_SECONDS )) ||
    die "the console timeout is not 1 to $CONSOLE_MAX_TIMEOUT_SECONDS seconds"
  [[ "$PARTICIPANT_ADMIN_API" =~ ^[A-Za-z0-9.-]+:[0-9]+$ ]] || die "PARTICIPANT_ADMIN_API is not <host>:<port>"
  [[ "$PARTICIPANT_LEDGER_API" =~ ^[A-Za-z0-9.-]+:[0-9]+$ ]] || die "PARTICIPANT_LEDGER_API is not <host>:<port>"
  if [[ -z "${CANTON_CONSOLE_IMAGE:-}" && -n "${CANTON_CONSOLE_JAR_SHA256:-}" ]]; then
    [[ "$(openssl dgst -sha256 -r "$CANTON_CONSOLE_JAR" | cut -d' ' -f1)" == "$CANTON_CONSOLE_JAR_SHA256" ]] ||
      die "$CANTON_CONSOLE_JAR does not have the SHA-256 $CANTON_CONSOLE_JAR_SHA256"
  fi
  mkdir -p "$WORK_DIR/logs" "$SESSION_DIR/console"
  log_file="$WORK_DIR/logs/$name-$(date -u +%Y%m%dT%H%M%SZ).log"
  bootstrap_script="$SESSION_DIR/console/$name.canton"
  console_config="$SESSION_DIR/console/$name.conf"
  cat "$GUARDIAN_CONSOLE_DIR/prelude.canton" "$@" > "$bootstrap_script"
  admin_token="$(role_token admin)" || exit 1
  [[ "$admin_token" =~ ^[A-Za-z0-9._-]+$ ]] || die "the admin token has characters outside a JWT"
  # The token is in a 0600 file, not in the process arguments. Splice 0.11 and later need it for the Admin API too.
  (umask 077 && cat > "$console_config" <<EOF
canton {
  remote-participants {
    participant {
      admin-api { address = "${PARTICIPANT_ADMIN_API%:*}", port = ${PARTICIPANT_ADMIN_API##*:} }
      ledger-api { address = "${PARTICIPANT_LEDGER_API%:*}", port = ${PARTICIPANT_LEDGER_API##*:} }
      token = "$admin_token"
    }
  }
  features.enable-preview-commands = yes
}
EOF
  )
  if command -v timeout > /dev/null; then
    timeout_command=(timeout --kill-after=10 "$timeout_seconds")
  fi
  # SECURITY: the script prints this value in its last line. The value is new for each run, so no text of a request
  # or a response can stand in for that line.
  run_marker="$(openssl rand -hex 16)"
  log "console: $name (log $log_file)"
  # The console writes log/ and compiled script files to its working directory.
  (
    cd "$SESSION_DIR/console"
    # SECURITY: -XX:-UseBASE64Intrinsics is the CVE-2026-114938 stopgap of canton/localnet/canton_console.sh. The scripts
    # decode requests and signatures from base64. Remove it when every console JDK is 21.0.13.1 or later.
    export SYNCHRONIZER_ALIAS GUARDIAN_RUN_MARKER="$run_marker"
    java_arguments=(-XX:-UseBASE64Intrinsics "-Xmx${CANTON_CONSOLE_HEAP:-1g}")
    console_arguments=(--no-tty -c "$console_config" --bootstrap "$bootstrap_script")
    if [[ -n "${CANTON_CONSOLE_KUBE_NAMESPACE:-}" ]]; then
      run_console_in_pod "$timeout_seconds" "${java_arguments[*]}" "${console_arguments[@]}"
    elif [[ -n "${CANTON_CONSOLE_IMAGE:-}" ]]; then
      "${timeout_command[@]}" docker run --rm --init --network "$CANTON_CONSOLE_NETWORK" --user "$(id -u):$(id -g)" \
        "${CONSOLE_ENVIRONMENT[@]/#/--env=}" --env=HOME="$SESSION_DIR/console" --volume "$WORK_DIR:$WORK_DIR" --workdir "$SESSION_DIR/console" \
        --entrypoint sh "$CANTON_CONSOLE_IMAGE" -c 'exec java '"${java_arguments[*]}"' "-Duser.home=$HOME" -jar /app/lib/canton-open-source-*.jar "$@"' \
        sh "${console_arguments[@]}" < /dev/null
    else
      "${timeout_command[@]}" java "${java_arguments[@]}" -jar "$CANTON_CONSOLE_JAR" "${console_arguments[@]}" < /dev/null
    fi
  ) > "$log_file" 2>&1 || true
  rm -f "$console_config"
  grep -E '^GUARDIAN(-ERROR)?: ' "$log_file" | sed -e 's/^GUARDIAN: /    /' -e 's/^GUARDIAN-ERROR: /    ERROR: /' >&2 || true
  if ! grep -qxF "GUARDIAN-DONE: $run_marker" "$log_file"; then
    if ! grep -qE '^GUARDIAN-ERROR: ' "$log_file"; then
      grep -E 'Compilation Failed|error|Exception' "$log_file" | head -n 20 >&2 || true
    fi
    die "console step $name did not finish; see $log_file"
  fi
}
