# NTT functions that read only their arguments and local files. ntt_lib.sh and test/ntt_lib_test.sh source this file; do not run it.
# shellcheck shell=bash

ntt_contract() {
  jq -er --arg name "$1" '.[$name]' "$NTT_CONTRACTS"
}

# write_ntt_contracts_atomically <json>: write to a temporary file in the same directory, then rename.
write_ntt_contracts_atomically() {
  local temporary_file
  jq -e . <<<"$1" > /dev/null || { echo "not JSON; $NTT_CONTRACTS stays unchanged" >&2; return 1; }
  temporary_file="$(mktemp "$NTT_CONTRACTS.XXXXXX")" || return 1
  if ! printf '%s\n' "$1" > "$temporary_file"; then
    rm -f "$temporary_file"
    return 1
  fi
  mv -f "$temporary_file" "$NTT_CONTRACTS"
}

record_ntt_contract() {
  local name="$1" contract_value="$2" updated
  if [[ -f "$NTT_CONTRACTS" ]]; then
    updated="$(jq --arg name "$name" --arg value "$contract_value" '.[$name] = $value' "$NTT_CONTRACTS")" || return 1
  else
    updated="$(jq -n --arg name "$name" --arg value "$contract_value" '{($name): $value}')" || return 1
  fi
  write_ntt_contracts_atomically "$updated"
}

record_ntt_json() {
  local name="$1" json_value="$2" updated
  if [[ ! -f "$NTT_CONTRACTS" ]]; then
    echo "$NTT_CONTRACTS does not exist; run ntt_governance.sh first" >&2
    return 1
  fi
  updated="$(jq --arg name "$name" --argjson value "$json_value" '.[$name] = $value' "$NTT_CONTRACTS")" || return 1
  write_ntt_contracts_atomically "$updated"
}

# created_contract_argument <transaction-json> <qualified-template-suffix>: create arguments of the one such created event.
created_contract_argument() {
  jq -ec --arg suffix "$2" \
    '[.events[] | .CreatedEvent? // empty | select(.templateId | endswith($suffix)) | .createArgument]
     | if length == 1 then .[0] else error("expected exactly one created \($suffix), found \(length)") end' <<<"$1"
}

# surviving_created_contract_argument <transaction-json> <qualified-template-suffix>: create arguments of the one such
# created event that no consuming exercise in the same transaction archives.
surviving_created_contract_argument() {
  jq -ec --arg suffix "$2" \
    '[.events[] | .ExercisedEvent? // empty | select(.consuming == true) | .contractId] as $archived
     | [.events[] | .CreatedEvent? // empty | select(.templateId | endswith($suffix))
        | select(.contractId as $cid | $archived | index($cid) | not) | .createArgument]
     | if length == 1 then .[0] else error("expected exactly one surviving created \($suffix), found \(length)") end' \
    <<<"$1" || return 1
}

# external_party_signers_json <party> <key-file> <fingerprint>
external_party_signers_json() {
  jq -n --arg party "$1" --arg keyFile "$2" --arg fingerprint "$3" '{($party): [{keyFile: $keyFile, fingerprint: $fingerprint}]}'
}

# exercise_result <transaction-json> <qualified-template-suffix> <choice>: the result of the one exercise of
# that choice on that template.
exercise_result() {
  jq -ec --arg suffix "$2" --arg choice "$3" '[.events[] | .ExercisedEvent? // empty
      | select(.choice == $choice and (.templateId | endswith($suffix))) | .exerciseResult]
    | if length == 1 then .[0] else error("expected exactly one \($suffix) \($choice) exercise, found \(length)") end' <<<"$1"
}

# message_summary <wormhole-message-json>: the WormholeMessage fields the watcher reads.
message_summary() {
  jq -ec '(.payload | if type == "object" and .tag == "MessagePayload" then .value
           else error("payload is not the variant {tag: MessagePayload, value: <hex>}") end) as $payload
    | {registrar: .registrar[0:24], owner: .owner[0:24], emitterId, sequence, nonce, consistencyLevel,
       payloadPrefix: $payload[0:8], payloadBytes: (($payload | length) / 2)}' <<<"$1"
}

# byte_variant_json <daml-type-name> <hex>: the Ledger API form of a Daml byte value, {tag: <type>, value: <hex>}.
byte_variant_json() {
  if [[ ! "$1" =~ ^[A-Z][A-Za-z0-9]*$ ]]; then
    echo "byte_variant_json: type name is not a Daml type name: '$1'" >&2
    return 1
  fi
  if [[ ! "$2" =~ ^([0-9a-f]{2})+$ ]]; then
    echo "byte_variant_json: $1 value is not lowercase hex of whole bytes: '$2'" >&2
    return 1
  fi
  jq -cn --arg tag "$1" --arg value "$2" '{tag: $tag, value: $value}'
}

# byte_variant_hex <daml-type-name> <variant-json>: the hex of a Ledger API byte value of that type.
byte_variant_hex() {
  if ! jq -e --arg tag "$1" 'type == "object" and keys == ["tag", "value"] and .tag == $tag
      and (.value | type == "string" and test("^([0-9a-f]{2})+$"))' <<<"$2" > /dev/null 2>&1; then
    echo "byte_variant_hex: '$2' is not the variant {tag: $1, value: <lowercase hex of whole bytes>}" >&2
    return 1
  fi
  jq -r .value <<<"$2"
}

# json_array <json>...: one JSON array of the arguments.
json_array() {
  jq -sc '.' <<<"$(printf '%s\n' "$@")"
}

# dar_entries <dar>: the file names in the DAR archive.
dar_entries() {
  local entries
  entries="$(unzip -Z1 "$1" 2>/dev/null)" || { echo "cannot list $1 as a DAR" >&2; return 1; }
  printf '%s\n' "$entries"
}

# dar_main_package_directory <dar>: <name>-<version>-<package-id> of the main DALF, which is the only
# DALF named after its directory.
dar_main_package_directory() {
  local entries
  entries="$(dar_entries "$1")" || return 1
  jq -Rsr --arg dar "$1" '[split("\n")[] | select(test("^[^/]+/[^/]+\\.dalf$")) | split("/")
      | select(.[1] == .[0] + ".dalf") | .[0] | select(test("-[0-9a-f]{64}$"))]
    | if length == 1 then .[0] else error("\($dar): expected one main DALF, found \(length)") end' <<<"$entries"
}

# dar_main_package_id <dar>
dar_main_package_id() {
  local main_directory
  main_directory="$(dar_main_package_directory "$1")" || return 1
  printf '%s\n' "${main_directory: -64}"
}

# dar_main_package_name_and_version <dar>: "<name> <version>" of the main package.
dar_main_package_name_and_version() {
  local main_directory
  main_directory="$(dar_main_package_directory "$1")" || return 1
  jq -Rr 'capture("^(?<name>.+)-(?<version>[0-9]+(\\.[0-9]+)*)-[0-9a-f]{64}$") | "\(.name) \(.version)"' <<<"$main_directory"
}

# dar_package_ids <dar>: the package id of each DALF in the DAR, one per line.
dar_package_ids() {
  local entries
  entries="$(dar_entries "$1")" || return 1
  jq -Rr 'select(test("^[^/]+/[^/]+-[0-9a-f]{64}\\.dalf$")) | capture("-(?<id>[0-9a-f]{64})\\.dalf$").id' <<<"$entries" | sort -u
}

# dar_dependency_package_ids <dar> <package-name>: ids of the DALFs <package-name>-<version>-<id>.dalf in the DAR.
dar_dependency_package_ids() {
  local entries
  entries="$(dar_entries "$1")" || return 1
  jq -Rr --arg name "$2" 'select(test("^[^/]+/[^/]+\\.dalf$")) | split("/")[1]
      | select(startswith($name + "-")) | ltrimstr($name + "-")
      | select(test("^[0-9]+(\\.[0-9]+)*-[0-9a-f]{64}\\.dalf$")) | capture("-(?<id>[0-9a-f]{64})\\.dalf$").id' <<<"$entries"
}

# check_core_package_id_of_dar <dar> <expected-package-id>: the DAR carries exactly one wormhole-core DALF,
# with the expected id.
check_core_package_id_of_dar() {
  local dar="$1" expected_package_id="$2" core_package_ids core_package_count
  core_package_ids="$(dar_dependency_package_ids "$dar" wormhole-core)" || return 1
  core_package_count="$(grep -c . <<<"$core_package_ids")"
  if [[ "$core_package_count" -ne 1 ]]; then
    echo "$dar: expected one wormhole-core DALF, found $core_package_count" >&2
    return 1
  fi
  if [[ "$core_package_ids" != "$expected_package_id" ]]; then
    echo "$dar: wormhole-core $core_package_ids, expected $expected_package_id" >&2
    return 1
  fi
}

# Amounts in units stay below 10^18, so a sum of two fits in a signed 64-bit bash integer.
readonly MAX_UNITS_DIGITS=18

# The disclosure service form of a Daml Int. Valid in bash ERE and jq; jq's $ also matches before a newline.
# shellcheck disable=SC2034 # used by gateway_t1.sh and the test
readonly CANONICAL_DECIMAL_PATTERN='^(0|[1-9][0-9]*)$'
# jq filters of the C3 responses; $expected_manager_id and $canonical_decimal_pattern come from --arg.
# shellcheck disable=SC2016,SC2034
readonly REGISTER_RESPONSE_MANAGER_ID_JQ='((.managerId | type) == "string") and (.managerId == $expected_manager_id)'
# shellcheck disable=SC2016,SC2034
readonly MANAGERS_RESPONSE_MANAGER_IDS_JQ='((.managers | length) >= 1)
  and all(.managers[]; (.managerId | type) == "string")
  and all(.managers[]; .managerId | contains("\n") | not)
  and all(.managers[]; .managerId | test($canonical_decimal_pattern))'

# decimal_to_units <decimal-text> <decimals>: the amount in the smallest unit, as an integer string.
decimal_to_units() {
  local decimal_text="$1" decimals="$2" integer_digits fraction_digits units_text
  if [[ ! "$decimals" =~ ^[0-9]{1,2}$ ]]; then
    echo "decimals must be 0 to 99, got '$decimals'" >&2
    return 1
  fi
  if [[ ! "$decimal_text" =~ ^([0-9]+)(\.([0-9]+))?$ ]]; then
    echo "'$decimal_text' is not a non-negative decimal number" >&2
    return 1
  fi
  integer_digits="${BASH_REMATCH[1]}"
  fraction_digits="${BASH_REMATCH[3]}"
  if (( ${#fraction_digits} > 10#$decimals )); then
    echo "'$decimal_text' has more than $((10#$decimals)) fraction digits" >&2
    return 1
  fi
  while (( ${#fraction_digits} < 10#$decimals )); do
    fraction_digits="${fraction_digits}0"
  done
  units_text="$integer_digits$fraction_digits"
  while [[ "${#units_text}" -gt 1 && "${units_text:0:1}" == "0" ]]; do
    units_text="${units_text:1}"
  done
  if (( ${#units_text} > MAX_UNITS_DIGITS )); then
    echo "'$decimal_text' has more than $MAX_UNITS_DIGITS digits in units" >&2
    return 1
  fi
  echo "$units_text"
}

# decimal_texts_total_units <decimals> [<decimal-text>...]: the sum in the smallest unit.
decimal_texts_total_units() {
  local decimals="$1" decimal_text amount_units total_units=0
  shift
  for decimal_text in "$@"; do
    amount_units="$(decimal_to_units "$decimal_text" "$decimals")" || return 1
    total_units=$((total_units + amount_units))
    if (( ${#total_units} > MAX_UNITS_DIGITS )); then
      echo "the sum has more than $MAX_UNITS_DIGITS digits in units" >&2
      return 1
    fi
  done
  echo "$total_units"
}

# json_decimal_array_total_units <decimals> <json-array-of-decimal-texts>: the sum in the smallest unit.
# The array must be non-empty.
json_decimal_array_total_units() {
  local decimals="$1" decimal_texts
  decimal_texts="$(jq -er 'if type == "array" and length > 0 and all(.[]; type == "string" and test("^[0-9]+(\\.[0-9]+)?$"))
      then join(" ") else error("expected a non-empty array of decimal strings") end' <<<"$2")" || return 1
  # shellcheck disable=SC2086 # jq checked each word against [0-9.]
  decimal_texts_total_units "$decimals" $decimal_texts
}

# check_tracked_holdings_total_equals_balance <holdings-json> <tracked-cids-json> <balance-decimal> <decimals>
# holdings-json: [{contractId, amount}] of the party (amulet_holdings). Each tracked cid is a holding of the party, and
# the tracked amounts add up to the LockedLedger balance exactly.
check_tracked_holdings_total_equals_balance() {
  local holdings="$1" tracked_cids="$2" balance_units tracked_units tracked_amounts missing_cids
  jq -e 'type == "array" and length > 0 and (unique | length) == length and all(.[]; type == "string")' \
    <<<"$tracked_cids" > /dev/null || { echo "tracked cids: expected a non-empty array of distinct contract ids" >&2; return 1; }
  missing_cids="$(jq -c --argjson tracked "$tracked_cids" '[.[].contractId] as $held | [$tracked[] | select(. as $cid | $held | index($cid) | not)]' \
    <<<"$holdings")" || return 1
  if [[ "$missing_cids" != "[]" ]]; then
    echo "tracked holdings that the party does not hold: $missing_cids" >&2
    return 1
  fi
  tracked_amounts="$(jq -c --argjson tracked "$tracked_cids" '[.[] | select(.contractId as $cid | $tracked | index($cid)) | .amount]' \
    <<<"$holdings")" || return 1
  tracked_units="$(json_decimal_array_total_units "$4" "$tracked_amounts")" || return 1
  balance_units="$(decimal_to_units "$3" "$4")" || return 1
  if [[ "$tracked_units" != "$balance_units" ]]; then
    echo "tracked holdings total $tracked_units units, LockedLedger balance $balance_units units" >&2
    return 1
  fi
}

# subject_auth_header_file <subject>: path of a 0600 header file in $gg_work_dir with a token for that subject.
subject_auth_header_file() {
  local subject="$1" header_file
  if [[ ! "$subject" =~ ^[A-Za-z0-9._-]+$ || "$subject" == .* ]]; then
    echo "subject has characters outside [A-Za-z0-9._-] or starts with a dot: $subject" >&2
    return 1
  fi
  # shellcheck disable=SC2154 # gg_lib.sh or the test sets gg_work_dir
  header_file="$gg_work_dir/subject-$subject.auth"
  if [[ ! -f "$header_file" ]]; then
    write_auth_header_file "$header_file" "$subject" || return 1
  fi
  echo "$header_file"
}

readonly MAX_RELEASE_AFTER_ROUNDS=24

# check_release_after_rounds <text>: a decimal integer from 0 to MAX_RELEASE_AFTER_ROUNDS.
check_release_after_rounds() {
  [[ "$1" =~ ^[0-9]{1,3}$ ]] && (( 10#$1 <= MAX_RELEASE_AFTER_ROUNDS ))
}

# NTT commit of the pinned ntt and wormhole-genesis DARs. Build both DARs from it in NTT_REPO_DIR.
# Head of wormholelabs-xyz/native-token-transfers PR #149 (branch canton/align-token-030-sdk).
# TODO(NTT #149): replace with the #149 squash-merge commit on canton/migrate-ntt-layer; the DAR bytes do not change.
# shellcheck disable=SC2034 # used by the scripts that source this file
readonly NTT_PINNED_COMMIT="ff08eeec5173aac01192317abb6c6913f9f157f4"

# ntt_pinned_package_id <ntt-version>: the package id that ntt_upload_dars.sh requires for that version.
# 0.14.0 on wormhole-core 0.15.0 and token-cip0056 0.3.0: NTT commit NTT_PINNED_COMMIT.
ntt_pinned_package_id() {
  case "$1" in
    0.14.0) echo "f9b0beef9e5ecf9c3e637eac1d6788c9fa201a0c94a22d1f3d9da38533d56a93" ;;
    *)
      echo "no ntt package pin for version '$1'; pinned versions: 0.14.0" >&2
      return 1
      ;;
  esac
}

# ntt_requires_custody_party <ntt-version>: NttGovernance and NttManager have the signatory nttCustody.
ntt_requires_custody_party() {
  [[ "$1" == "0.14.0" ]]
}

# check_config_epoch_advanced_by_one <manager-before-json> <manager-after-json>: NttManager create arguments.
check_config_epoch_advanced_by_one() {
  local epoch_before epoch_after
  epoch_before="$(jq -er '.configEpoch | tonumber' <<<"$1")" || { echo "configEpoch absent before" >&2; return 1; }
  epoch_after="$(jq -er '.configEpoch | tonumber' <<<"$2")" || { echo "configEpoch absent after" >&2; return 1; }
  if (( epoch_after != epoch_before + 1 )); then
    echo "configEpoch $epoch_before -> $epoch_after, expected $((epoch_before + 1))" >&2
    return 1
  fi
}

# check_manager_paused_is <manager-json> <true|false>
check_manager_paused_is() {
  local actual_paused
  [[ "$2" == true || "$2" == false ]] || { echo "expected paused true or false, got '$2'" >&2; return 1; }
  actual_paused="$(jq -er '.paused | if type == "boolean" then tostring else error("paused is not a boolean") end' <<<"$1")" \
    || return 1
  [[ "$actual_paused" == "$2" ]] || { echo "paused is $actual_paused, expected $2" >&2; return 1; }
}

# check_manager_pending_admin_is <manager-json> <party>
check_manager_pending_admin_is() {
  local pending_admin
  pending_admin="$(jq -r '.pendingAdmin' <<<"$1")"
  [[ "$pending_admin" == "$2" ]] || { echo "pendingAdmin is $pending_admin, expected $2" >&2; return 1; }
}

# check_admin_handoff_completed <manager-json> <new-admin>: on lock/unlock the new admin also holds the reserve.
check_admin_handoff_completed() {
  local admin reserve_custodian
  admin="$(jq -r .admin <<<"$1")"
  reserve_custodian="$(jq -r .reserveCustodian <<<"$1")"
  [[ "$admin" == "$2" ]] || { echo "admin is $admin, expected $2" >&2; return 1; }
  [[ "$reserve_custodian" == "$2" ]] || { echo "reserveCustodian is $reserve_custodian, expected $2" >&2; return 1; }
  jq -e '.pendingAdmin == null' <<<"$1" > /dev/null || { echo "pendingAdmin is not null after the handoff" >&2; return 1; }
}

# Amulet TransferPreapproval through a provider-accepted proposal (request_amulet_transfer_preapproval in ntt_lib.sh).
# A custodian that is a wallet user loses its custody pot: the validator wallet automation merges its Amulets.
# shellcheck disable=SC2034 # used by the scripts that source this file
readonly TRANSFER_PREAPPROVAL_PROPOSAL_TEMPLATE="#splice-wallet:Splice.Wallet.TransferPreapproval:TransferPreapprovalProposal"
# shellcheck disable=SC2034 # used by the scripts that source this file
readonly PREAPPROVAL_WAIT_MAX_POLLS=60
# shellcheck disable=SC2034 # used by the scripts that source this file
readonly PREAPPROVAL_WAIT_POLL_SECONDS=2

# transfer_preapproval_proposal_arguments <receiver> <provider> <dso>: the TransferPreapprovalProposal create arguments.
transfer_preapproval_proposal_arguments() {
  check_party_id receiver "$1" || return 1
  check_party_id provider "$2" || return 1
  check_party_id dso "$3" || return 1
  check_parties_differ receiver "$1" provider "$2" || return 1
  jq -cn --arg receiver "$1" --arg provider "$2" --arg dso "$3" '{receiver: $receiver, provider: $provider, expectedDso: $dso}'
}

# amulet_preapprovals_of_receiver <receiver>: of the active contracts on stdin, the TransferPreapprovals of that receiver.
amulet_preapprovals_of_receiver() {
  jq -c --arg receiver "$1" '[.[] | select(.createArgument.receiver == $receiver)]'
}

# wallet_installs_of_party <party>: of the active WalletAppInstall contracts on stdin, those of that end user.
wallet_installs_of_party() {
  jq -c --arg party "$1" '[.[] | select(.createArgument.endUserParty == $party)]'
}

# only_custody_holding_cid <locked-ledger-create-argument-json>: the one holding of LockedLedger.custodyHoldingCids
# (ntt 0.8.0 and later).
only_custody_holding_cid() {
  jq -er '.custodyHoldingCids
    | if type == "array" and length == 1 and (.[0] | type == "string" and test("^00[0-9a-f]+$")) then .[0]
      else error("expected one custody holding, found \(tojson)") end' <<<"$1" 2> /dev/null \
    || { echo "LockedLedger custodyHoldingCids is not one contract id: $(jq -c .custodyHoldingCids <<<"$1" 2> /dev/null)" >&2; return 1; }
}
