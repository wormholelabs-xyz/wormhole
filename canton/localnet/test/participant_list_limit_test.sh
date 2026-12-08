#!/usr/bin/env bash
# shellcheck disable=SC2016 # the patterns match a literal ${PARTICIPANT_LIST_LIMIT} and $LOCALNET_SCRIPT_DIR.
# Checks that LocalNet sets the participant list limit of the NTT flow service on each participant, from one value.
# Needs bash and grep.
# Usage: canton/localnet/test/participant_list_limit_test.sh
set -uo pipefail
LOCALNET_TEST_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly LOCALNET_TEST_DIR
readonly LOCALNET_DIR_UNDER_TEST="$LOCALNET_TEST_DIR/.."
readonly COMPOSE_FILE="$LOCALNET_DIR_UNDER_TEST/compose.participant-list-limit.yaml"
readonly ENV_FILE="$LOCALNET_DIR_UNDER_TEST/env.sh"
readonly LIMIT_KEY_SUFFIX='http-ledger-api.websocket-config.http-list-max-elements-limit = ${PARTICIPANT_LIST_LIMIT}'

failure_count=0
fail_case() {
  echo "FAIL: $*" >&2
  failure_count=$((failure_count + 1))
}
# check_holds <description> <command...>
check_holds() {
  local description="$1"
  shift
  if "$@"; then
    echo "ok: $description"
  else
    fail_case "$description"
  fi
}

[[ -f "$COMPOSE_FILE" ]] || { echo "FAIL: $COMPOSE_FILE does not exist" >&2; exit 1; }

for participant_name in sv app-provider app-user; do
  key_line="canton.participants.$participant_name.$LIMIT_KEY_SUFFIX"
  key_count="$(grep -cF -- "$key_line" "$COMPOSE_FILE")"
  if [[ "$key_count" == 1 ]]; then
    echo "ok: $participant_name list limit is set once from PARTICIPANT_LIST_LIMIT"
  else
    fail_case "$participant_name: found $key_count lines '$key_line', expected 1"
  fi
done

limit_line_count="$(grep -c '^ *canton\.participants\..*http-list-max-elements-limit' "$COMPOSE_FILE")"
check_holds "three list limit lines (found $limit_line_count)" test "$limit_line_count" == 3
check_holds "the compose file sets ADDITIONAL_CONFIG_PARTICIPANT_LIST_LIMIT" \
  grep -q 'ADDITIONAL_CONFIG_PARTICIPANT_LIST_LIMIT' "$COMPOSE_FILE"
check_holds "env.sh puts the compose file in LOCALNET_COMPOSE" \
  grep -qE '^ *-f "\$LOCALNET_SCRIPT_DIR/compose.participant-list-limit.yaml"$' "$ENV_FILE"

# shellcheck source=../env.sh
source "$ENV_FILE"
if [[ "${PARTICIPANT_LIST_LIMIT:-}" =~ ^[1-9][0-9]*$ ]] && ((PARTICIPANT_LIST_LIMIT >= 100000)) \
  && ((PARTICIPANT_LIST_LIMIT <= 2147483647)); then
  echo "ok: PARTICIPANT_LIST_LIMIT $PARTICIPANT_LIST_LIMIT is in the range of the NTT flow service"
else
  fail_case "PARTICIPANT_LIST_LIMIT '${PARTICIPANT_LIST_LIMIT:-}' is not in 100000..2147483647"
fi
check_holds "PARTICIPANT_LIST_LIMIT is exported for compose" grep -q -- '-x' <<<"$(declare -p PARTICIPANT_LIST_LIMIT 2>/dev/null)"

if ((failure_count > 0)); then
  echo "$failure_count case(s) failed" >&2
  exit 1
fi
echo "participant_list_limit_test: all cases passed"
