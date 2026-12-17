#!/usr/bin/env bash
# Table test of gg_offline_lib.sh: the genesis offer and accept arguments, and the governance relay command.
# Needs bash and jq.
# Usage: canton/localnet/test/gg_offline_lib_test.sh
set -uo pipefail
LOCALNET_TEST_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly LOCALNET_TEST_DIR
# shellcheck source=SCRIPTDIR/../gg_offline_lib.sh
source "$LOCALNET_TEST_DIR/../gg_offline_lib.sh"

failure_count=0
case_count=0
work_dir="$(mktemp -d)"
trap 'rm -rf "$work_dir"' EXIT

# check_case <case-name> <expected-status> <expected-stdout or "-"> <stderr-fragment or "-"> <command...>
check_case() {
  local case_name="$1" expected_status="$2" expected_stdout="$3" stderr_fragment="$4" actual_status=0 actual_stdout
  shift 4
  case_count=$((case_count + 1))
  actual_stdout="$("$@" 2> "$work_dir/stderr")" || actual_status=$?
  if [[ "$actual_status" != "$expected_status" ]]; then
    echo "FAIL: $case_name: status $actual_status, expected $expected_status ($(head -c 300 "$work_dir/stderr"))" >&2
    failure_count=$((failure_count + 1))
    return
  fi
  if [[ "$expected_stdout" != "-" && "$actual_stdout" != "$expected_stdout" ]]; then
    echo "FAIL: $case_name: output '$actual_stdout', expected '$expected_stdout'" >&2
    failure_count=$((failure_count + 1))
    return
  fi
  if [[ "$stderr_fragment" != "-" ]] && ! grep -qF -- "$stderr_fragment" "$work_dir/stderr"; then
    echo "FAIL: $case_name: stderr '$(head -c 300 "$work_dir/stderr")' lacks '$stderr_fragment'" >&2
    failure_count=$((failure_count + 1))
    return
  fi
  echo "ok: $case_name"
}

# party_id <hint> <two hex characters>: <hint>::1220<the two characters 32 times>.
party_id() {
  echo "$1::1220$(printf "$2%.0s" $(seq 1 32))"
}
GG="$(party_id guardianGovernance aa)"
FEE_CUSTODY="$(party_id feeCustody aa)"
NTT_CUSTODY="$(party_id nttCustody aa)"
OPERATOR="$(party_id LabsOperator bb)"
DSO="$(party_id DSO cc)"
RELAYER="$(party_id GovernanceRelayer dd)"
readonly GG FEE_CUSTODY NTT_CUSTODY OPERATOR DSO RELAYER
readonly GUARDIAN_ADDRESS="befa429d57cd18b7f8a4d91a2da9ab4af05d0fbe"
readonly SECOND_GUARDIAN_ADDRESS="88d7d8b32a9105d228100e72dffe2fae0705d31c"
readonly GUARDIAN_PUBLIC_KEY="04d4a4629979f0c9fa0f0bb54edf33f87c8c5a1f42c0350a30d68f7e967023e34e495a8ebf5101036d0fd66e3b0a8c7c61b65fceeaf487ab3cd1b5b7b50beb7970"
readonly SECOND_GUARDIAN_PUBLIC_KEY="04de9544a079988df10b0c847a401862b62d8074b02b994ed5a4f96e6078ee048bd5fd0b55e75345d60511e8d822f8b618c5e8e1fa7a9db841014a8a091f7c4119"
readonly GUARDIAN="$GUARDIAN_ADDRESS:$GUARDIAN_PUBLIC_KEY"
readonly SECOND_GUARDIAN="$SECOND_GUARDIAN_ADDRESS:$SECOND_GUARDIAN_PUBLIC_KEY"

# Columns: case | gg | feeCustody | nttCustody | onboarding fee admin | instrument admin | instrument id | index |
# guardians (address:publicKey, comma-separated) | expected status | stderr fragment ("-" for none)
readonly FIRST_GENESIS_PARAMETER_CASES=(
  "valid parameters|$GG|$FEE_CUSTODY|$NTT_CUSTODY|$OPERATOR|$DSO|Amulet|0|$GUARDIAN|0|-"
  "two guardians at index 4294967295|$GG|$FEE_CUSTODY|$NTT_CUSTODY|$OPERATOR|$DSO|Amulet|4294967295|$GUARDIAN,$SECOND_GUARDIAN|0|-"
  "empty gg|||$NTT_CUSTODY|$OPERATOR|$DSO|Amulet|0|$GUARDIAN|1|guardianGovernance is not"
  "gg without namespace|guardianGovernance|$FEE_CUSTODY|$NTT_CUSTODY|$OPERATOR|$DSO|Amulet|0|$GUARDIAN|1|guardianGovernance is not"
  "uppercase namespace|$(party_id guardianGovernance AA)|$FEE_CUSTODY|$NTT_CUSTODY|$OPERATOR|$DSO|Amulet|0|$GUARDIAN|1|guardianGovernance is not"
  "feeCustody is gg|$GG|$GG|$NTT_CUSTODY|$OPERATOR|$DSO|Amulet|0|$GUARDIAN|1|feeCustody is guardianGovernance"
  "nttCustody is gg|$GG|$FEE_CUSTODY|$GG|$OPERATOR|$DSO|Amulet|0|$GUARDIAN|1|nttCustody is guardianGovernance"
  "feeCustody is nttCustody|$GG|$FEE_CUSTODY|$FEE_CUSTODY|$OPERATOR|$DSO|Amulet|0|$GUARDIAN|1|feeCustody is nttCustody"
  "instrument admin is gg|$GG|$FEE_CUSTODY|$NTT_CUSTODY|$OPERATOR|$GG|Amulet|0|$GUARDIAN|1|fee instrument admin is guardianGovernance"
  "instrument admin is feeCustody|$GG|$FEE_CUSTODY|$NTT_CUSTODY|$OPERATOR|$FEE_CUSTODY|Amulet|0|$GUARDIAN|1|fee instrument admin is feeCustody"
  "empty instrument id|$GG|$FEE_CUSTODY|$NTT_CUSTODY|$OPERATOR|$DSO||0|$GUARDIAN|1|fee instrument id"
  "index above uint32|$GG|$FEE_CUSTODY|$NTT_CUSTODY|$OPERATOR|$DSO|Amulet|4294967296|$GUARDIAN|1|guardian set index is not"
  "negative index|$GG|$FEE_CUSTODY|$NTT_CUSTODY|$OPERATOR|$DSO|Amulet|-1|$GUARDIAN|1|guardian set index is not"
  "index with leading zero|$GG|$FEE_CUSTODY|$NTT_CUSTODY|$OPERATOR|$DSO|Amulet|01|$GUARDIAN|1|guardian set index is not"
  "no guardian|$GG|$FEE_CUSTODY|$NTT_CUSTODY|$OPERATOR|$DSO|Amulet|0||1|no guardian"
  "guardian address of 19 bytes|$GG|$FEE_CUSTODY|$NTT_CUSTODY|$OPERATOR|$DSO|Amulet|0|${GUARDIAN_ADDRESS:2}:$GUARDIAN_PUBLIC_KEY|1|not 40 lowercase hex"
  "uppercase guardian address|$GG|$FEE_CUSTODY|$NTT_CUSTODY|$OPERATOR|$DSO|Amulet|0|BEFA429D57CD18B7F8A4D91A2DA9AB4AF05D0FBE:$GUARDIAN_PUBLIC_KEY|1|not 40 lowercase hex"
  "zero guardian address|$GG|$FEE_CUSTODY|$NTT_CUSTODY|$OPERATOR|$DSO|Amulet|0|0000000000000000000000000000000000000000:$GUARDIAN_PUBLIC_KEY|1|zero address"
  "duplicate guardian address|$GG|$FEE_CUSTODY|$NTT_CUSTODY|$OPERATOR|$DSO|Amulet|0|$GUARDIAN,$GUARDIAN_ADDRESS:$SECOND_GUARDIAN_PUBLIC_KEY|1|duplicate guardian address"
  "guardian without a public key|$GG|$FEE_CUSTODY|$NTT_CUSTODY|$OPERATOR|$DSO|Amulet|0|$GUARDIAN_ADDRESS|1|has no public key"
  "second guardian without a public key|$GG|$FEE_CUSTODY|$NTT_CUSTODY|$OPERATOR|$DSO|Amulet|0|$GUARDIAN,$SECOND_GUARDIAN_ADDRESS|1|has no public key"
  "guardian with an empty public key|$GG|$FEE_CUSTODY|$NTT_CUSTODY|$OPERATOR|$DSO|Amulet|0|$GUARDIAN_ADDRESS:|1|public key is not"
  "public key of 64 bytes|$GG|$FEE_CUSTODY|$NTT_CUSTODY|$OPERATOR|$DSO|Amulet|0|$GUARDIAN_ADDRESS:${GUARDIAN_PUBLIC_KEY:2}|1|public key is not"
  "compressed public key tag 02|$GG|$FEE_CUSTODY|$NTT_CUSTODY|$OPERATOR|$DSO|Amulet|0|$GUARDIAN_ADDRESS:02${GUARDIAN_PUBLIC_KEY:2}|1|public key is not"
  "uppercase public key|$GG|$FEE_CUSTODY|$NTT_CUSTODY|$OPERATOR|$DSO|Amulet|0|$GUARDIAN_ADDRESS:${GUARDIAN_PUBLIC_KEY^^}|1|public key is not"
  "duplicate public key|$GG|$FEE_CUSTODY|$NTT_CUSTODY|$OPERATOR|$DSO|Amulet|0|$GUARDIAN,$SECOND_GUARDIAN_ADDRESS:$GUARDIAN_PUBLIC_KEY|1|duplicate guardian public key"
)
for parameter_case in "${FIRST_GENESIS_PARAMETER_CASES[@]}"; do
  IFS='|' read -r case_name gg fee_custody ntt_custody fee_admin instrument_admin instrument_id guardian_set_index \
    guardians expected_status stderr_fragment <<<"$parameter_case"
  check_case "first_genesis_parameters: $case_name" "$expected_status" - "$stderr_fragment" \
    first_genesis_parameters "$gg" "$fee_custody" "$ntt_custody" "$fee_admin" "$instrument_admin" "$instrument_id" \
    "$guardian_set_index" "$guardians"
done
check_case "first_genesis_parameters: seven arguments" 2 - "usage: first_genesis_parameters" \
  first_genesis_parameters "$GG" "$FEE_CUSTODY" "$NTT_CUSTODY" "$OPERATOR" "$DSO" Amulet 0

PARAMETERS="$(first_genesis_parameters "$GG" "$FEE_CUSTODY" "$NTT_CUSTODY" "$OPERATOR" "$DSO" Amulet 0 "$GUARDIAN")"
readonly PARAMETERS
check_case "first genesis: exact parameters JSON" 0 "$(jq -cn --arg gg "$GG" --arg fee "$FEE_CUSTODY" --arg ntt "$NTT_CUSTODY" \
  --arg admin "$OPERATOR" --arg dso "$DSO" --arg address "$GUARDIAN_ADDRESS" --arg publicKey "$GUARDIAN_PUBLIC_KEY" '{
    guardianGovernance: $gg, feeCustody: $fee, nttCustody: $ntt, onboardingFeeAdmin: $admin,
    genesisGuardianSet: {guardianSetIndex: "0", guardians: [{address: {tag: "GuardianAddress", value: $address},
      publicKey: {tag: "GuardianPublicKey", value: $publicKey}}]}, governanceChainId: "1",
    governanceContract: {tag: "EmitterAddress", value: "0000000000000000000000000000000000000000000000000000000000000004"},
    initialMessageFee: "0", feeInstrument: {admin: $dso, id: "Amulet"}, registrationFee: "1", replayRootClaimFee: "1",
    firstEmitterId: "0", firstNttManagerId: "0",
    messageFeeGovernanceTimestampSeconds: null,
    genesisKind: {tag: "FirstGenesis", value: {}}}')" - echo "$PARAMETERS"
check_case "first genesis: no governance replay record" 0 false - \
  jq -c 'has("coreGovernanceReplayRecord") or has("nttGovernanceReplayRecord")' <<<"$PARAMETERS"
check_case "first genesis: message fee governance timestamp null (None)" 0 true - \
  jq -c 'has("messageFeeGovernanceTimestampSeconds") and .messageFeeGovernanceTimestampSeconds == null' <<<"$PARAMETERS"

OFFER="$(genesis_offer_arguments "$OPERATOR" "$PARAMETERS")"
readonly OFFER
check_case "genesis_offer_arguments: operator and parameters" 0 \
  "$(jq -cn --arg operator "$OPERATOR" --argjson parameters "$PARAMETERS" '{operator: $operator, parameters: $parameters}')" - \
  genesis_offer_arguments "$OPERATOR" "$PARAMETERS"
check_case "genesis_offer_arguments: empty operator" 1 - "operator is not" genesis_offer_arguments "" "$PARAMETERS"
check_case "genesis_offer_arguments: operator is gg" 1 - "operator is guardianGovernance" genesis_offer_arguments "$GG" "$PARAMETERS"
check_case "genesis_offer_arguments: operator is feeCustody" 1 - "operator is feeCustody" \
  genesis_offer_arguments "$FEE_CUSTODY" "$PARAMETERS"
check_case "genesis_offer_arguments: operator is nttCustody" 1 - "operator is nttCustody" \
  genesis_offer_arguments "$NTT_CUSTODY" "$PARAMETERS"
check_case "genesis_offer_arguments: parameters without nttCustody" 1 - "genesis parameters have no nttCustody" \
  genesis_offer_arguments "$OPERATOR" "$(jq -c 'del(.nttCustody)' <<<"$PARAMETERS")"
check_case "genesis_offer_arguments: parameters not JSON" 1 - "genesis parameters have no guardianGovernance" \
  genesis_offer_arguments "$OPERATOR" "not json"

# Columns: case | offer create argument JSON | agreed parameters JSON | expected status | stderr fragment
readonly ACCEPT_GENESIS_CASES=(
  "offer equals the agreed parameters|$OFFER|$PARAMETERS|0|-"
  "offer keys in another order|$(jq -c '{parameters, operator}' <<<"$OFFER")|$(jq -cS . <<<"$PARAMETERS")|0|-"
  "mismatched guardian address|$OFFER|$(jq -c --arg address "$SECOND_GUARDIAN_ADDRESS" '.genesisGuardianSet.guardians[0].address.value = $address' <<<"$PARAMETERS")|1|genesis offer parameters differ from the agreed parameters"
  "guardian address as plain text|$OFFER|$(jq -c '.genesisGuardianSet.guardians[0].address |= .value' <<<"$PARAMETERS")|1|genesis offer parameters differ from the agreed parameters"
  "mismatched guardian set index|$OFFER|$(jq -c '.genesisGuardianSet.guardianSetIndex = "1"' <<<"$PARAMETERS")|1|genesis offer parameters differ from the agreed parameters"
  "mismatched onboarding fee admin|$OFFER|$(jq -c --arg admin "$RELAYER" '.onboardingFeeAdmin = $admin' <<<"$PARAMETERS")|1|genesis offer parameters differ from the agreed parameters"
  "mismatched first emitter id|$OFFER|$(jq -c '.firstEmitterId = "7"' <<<"$PARAMETERS")|1|genesis offer parameters differ from the agreed parameters"
  "agreed parameters without the message fee governance timestamp|$OFFER|$(jq -c 'del(.messageFeeGovernanceTimestampSeconds)' <<<"$PARAMETERS")|1|genesis offer parameters differ from the agreed parameters"
  "mismatched genesis kind|$OFFER|$(jq -c '.genesisKind.tag = "ReGenesisReplacing"' <<<"$PARAMETERS")|1|genesis offer parameters differ from the agreed parameters"
  "agreed parameters with an extra key|$OFFER|$(jq -c '. + {operator: "x"}' <<<"$PARAMETERS")|1|genesis offer parameters differ from the agreed parameters"
  "offer with an extra key|$(jq -c '. + {observers: []}' <<<"$OFFER")|$PARAMETERS|1|genesis offer keys are not exactly operator and parameters"
  "offer without parameters|$(jq -c 'del(.parameters)' <<<"$OFFER")|$PARAMETERS|1|genesis offer keys are not exactly operator and parameters"
  "offer not JSON|not json|$PARAMETERS|1|genesis offer keys are not exactly operator and parameters"
  "agreed parameters empty|$OFFER|{}|1|agreed genesis parameters are not a JSON object"
  "agreed parameters not JSON|$OFFER|not json|1|agreed genesis parameters are not a JSON object"
)
for accept_case in "${ACCEPT_GENESIS_CASES[@]}"; do
  IFS='|' read -r case_name offer agreed_parameters expected_status stderr_fragment <<<"$accept_case"
  expected_stdout="-"
  if [[ "$expected_status" == 0 ]]; then
    expected_stdout="$(jq -cn --argjson agreed "$agreed_parameters" '{agreedParameters: $agreed}')"
  fi
  check_case "accept_genesis_arguments: $case_name" "$expected_status" "$expected_stdout" "$stderr_fragment" \
    accept_genesis_arguments "$offer" "$agreed_parameters"
done

readonly CORE_STATE_CID="00c0ffee"
readonly GOVERNANCE_NODE_CID="00beef01"
readonly VAA_HEX="010000000001"
readonly PUBLIC_KEY_HEX="04d4a4629979f0c9fa0f0bb54edf33f87c8c5a1f42c0350a30d68f7e967023e34e495a8ebf5101036d0fd66e3b0a8c7c61b65fceeaf487ab3cd1b5b7b50beb7970"
# Columns: case | CoreState cid | submitter | VAA hex | governance node cid | expected status | stderr fragment
readonly RELAY_GOVERNANCE_CASES=(
  "valid relay|$CORE_STATE_CID|$RELAYER|$VAA_HEX|$GOVERNANCE_NODE_CID|0|-"
  "empty VAA|$CORE_STATE_CID|$RELAYER||$GOVERNANCE_NODE_CID|1|governance VAA is empty"
  "VAA with an odd hex length|$CORE_STATE_CID|$RELAYER|01000|$GOVERNANCE_NODE_CID|1|governance VAA is not lowercase hex"
  "uppercase VAA|$CORE_STATE_CID|$RELAYER|01AB|$GOVERNANCE_NODE_CID|1|governance VAA is not lowercase hex"
  "VAA with a 0x prefix|$CORE_STATE_CID|$RELAYER|0x0100|$GOVERNANCE_NODE_CID|1|governance VAA is not lowercase hex"
  "empty CoreState cid||$RELAYER|$VAA_HEX|$GOVERNANCE_NODE_CID|1|CoreState contract id is not"
  "empty submitter|$CORE_STATE_CID||$VAA_HEX|$GOVERNANCE_NODE_CID|1|submitter is not"
  "empty governance node cid|$CORE_STATE_CID|$RELAYER|$VAA_HEX||1|governance GuardianGovernanceReplayNode contract id is not"
  "governance node cid without 00|$CORE_STATE_CID|$RELAYER|$VAA_HEX|beef01|1|governance GuardianGovernanceReplayNode contract id is not"
)
for relay_case in "${RELAY_GOVERNANCE_CASES[@]}"; do
  IFS='|' read -r case_name core_state_cid submitter vaa_hex governance_node_cid expected_status stderr_fragment <<<"$relay_case"
  expected_stdout="-"
  if [[ "$expected_status" == 0 ]]; then
    expected_stdout="$(jq -cn --arg cid "$core_state_cid" --arg submitter "$submitter" --arg vaa "$vaa_hex" --arg node "$governance_node_cid" \
      '{ExerciseCommand: {templateId: "#wormhole-core-bridge:Wormhole.Core.State:CoreState", contractId: $cid, choice: "SubmitGovernanceVAA",
        choiceArgument: {submitter: $submitter, encodedVAA: {tag: "EncodedVaa", value: $vaa}, governanceReplayNodeCid: $node}}}')"
  fi
  check_case "relay_governance_vaa_command: $case_name" "$expected_status" "$expected_stdout" "$stderr_fragment" \
    relay_governance_vaa_command "$core_state_cid" "$submitter" "$vaa_hex" "$governance_node_cid"
done

DIGEST_STARTING_A="a$(printf '%63s' '' | tr ' ' 0)"
readonly DIGEST_STARTING_A
# guardian_governance_replay_node_event <contract-id> <guardian-governance> <namespace> <prefix>: GuardianGovernanceReplayNode shape.
guardian_governance_replay_node_event() {
  jq -cn --arg cid "$1" --arg gg "$2" --arg namespace "$3" --arg prefix "$4" \
    '{contractId: $cid, createArgument: {guardianGovernance: $gg, namespace: $namespace, prefix: {value: $prefix}}}'
}
# guardian_governance_replay_node_event_with_text_prefix <contract-id> <guardian-governance> <namespace> <prefix>: the
# prefix as plain text, the shape of a DigestNibblePrefix in some Ledger API JSON encodings.
guardian_governance_replay_node_event_with_text_prefix() {
  guardian_governance_replay_node_event "$1" "$2" "$3" "$4" | jq -c '.createArgument.prefix |= .value'
}
# guardian_governance_replay_node_event_with_numeric_prefix <contract-id> <guardian-governance> <namespace>: a prefix
# in neither shape.
guardian_governance_replay_node_event_with_numeric_prefix() {
  guardian_governance_replay_node_event "$1" "$2" "$3" "" | jq -c '.createArgument.prefix = 7'
}
# guardian_governance_replay_node_event_with_prefix_json <contract-id> <guardian-governance> <namespace> <prefix-json>:
# the prefix replaced by any JSON value.
guardian_governance_replay_node_event_with_prefix_json() {
  guardian_governance_replay_node_event "$1" "$2" "$3" "" | jq -c --argjson prefix "$4" '.createArgument.prefix = $prefix'
}
# integrator_replay_node_event <contract-id> <consumer> <guardian-governance> <namespace> <prefix>: ReplayNode shape.
integrator_replay_node_event() {
  guardian_governance_replay_node_event "$1" "$3" "$4" "$5" | jq -c --arg consumer "$2" '.createArgument.consumer = $consumer'
}
# Columns: case | node events JSON | digest | expected status | expected stdout | stderr fragment
readonly COVERING_GOVERNANCE_NODE_CASES=(
  "root|[$(guardian_governance_replay_node_event 00aa "$GG" wormhole-core:governance "")]|$DIGEST_STARTING_A|0|00aa|-"
  "covering child after a split|[$(guardian_governance_replay_node_event 00a0 "$GG" wormhole-core:governance a),$(guardian_governance_replay_node_event 00b0 "$GG" wormhole-core:governance b)]|$DIGEST_STARTING_A|0|00a0|-"
  "only another namespace|[$(guardian_governance_replay_node_event 00aa "$GG" wormhole-core:replay-roots "")]|$DIGEST_STARTING_A|5|-|expected one covering GuardianGovernanceReplayNode in wormhole-core:governance, found 0"
  "integrator ReplayNode with a consumer field|[$(integrator_replay_node_event 00aa "$GG" "$GG" wormhole-core:governance "")]|$DIGEST_STARTING_A|5|-|expected one covering GuardianGovernanceReplayNode in wormhole-core:governance, found 0"
  "another guardianGovernance|[$(guardian_governance_replay_node_event 00aa "$RELAYER" wormhole-core:governance "")]|$DIGEST_STARTING_A|5|-|expected one covering GuardianGovernanceReplayNode in wormhole-core:governance, found 0"
  "two covering nodes|[$(guardian_governance_replay_node_event 00aa "$GG" wormhole-core:governance ""),$(guardian_governance_replay_node_event 00a0 "$GG" wormhole-core:governance a)]|$DIGEST_STARTING_A|5|-|expected one covering GuardianGovernanceReplayNode in wormhole-core:governance, found 2"
  "short digest|[$(guardian_governance_replay_node_event 00aa "$GG" wormhole-core:governance "")]|abc|1|-|replay digest is not 64 lowercase hex"
)
for covering_case in "${COVERING_GOVERNANCE_NODE_CASES[@]}"; do
  IFS='|' read -r case_name node_events digest_hex expected_status expected_stdout stderr_fragment <<<"$covering_case"
  check_case "covering_core_governance_node_id: $case_name" "$expected_status" "$expected_stdout" "$stderr_fragment" \
    covering_core_governance_node_id "$node_events" "$GG" "$digest_hex"
done

NTT_MANAGER_NAMESPACE="ntt:$(printf '%64s' '' | tr ' ' c)"
readonly NTT_MANAGER_NAMESPACE
# Columns: case | node events JSON | namespace | digest | expected status | expected stdout | stderr fragment
readonly COVERING_GUARDIAN_GOVERNANCE_NODE_CASES=(
  "NTT manager trie root|[$(guardian_governance_replay_node_event 00cc "$GG" "$NTT_MANAGER_NAMESPACE" "")]|$NTT_MANAGER_NAMESPACE|$DIGEST_STARTING_A|0|00cc|-"
  "claimed-roots child after a split|[$(guardian_governance_replay_node_event 00a0 "$GG" wormhole-core:replay-roots a),$(guardian_governance_replay_node_event 00b0 "$GG" wormhole-core:replay-roots b)]|wormhole-core:replay-roots|$DIGEST_STARTING_A|0|00a0|-"
  "NTT manager trie of another guardianGovernance|[$(guardian_governance_replay_node_event 00cc "$RELAYER" "$NTT_MANAGER_NAMESPACE" "")]|$NTT_MANAGER_NAMESPACE|$DIGEST_STARTING_A|5|-|expected one covering GuardianGovernanceReplayNode in $NTT_MANAGER_NAMESPACE, found 0"
  "integrator ReplayNode of guardianGovernance in the manager namespace|[$(integrator_replay_node_event 00cc "$GG" "$GG" "$NTT_MANAGER_NAMESPACE" "")]|$NTT_MANAGER_NAMESPACE|$DIGEST_STARTING_A|5|-|expected one covering GuardianGovernanceReplayNode in $NTT_MANAGER_NAMESPACE, found 0"
  "no node covers the digest|[$(guardian_governance_replay_node_event 00b0 "$GG" wormhole-core:replay-roots b)]|wormhole-core:replay-roots|$DIGEST_STARTING_A|5|-|expected one covering GuardianGovernanceReplayNode in wormhole-core:replay-roots, found 0"
  "no node events|[]|wormhole-core:replay-roots|$DIGEST_STARTING_A|5|-|found 0"
  "uppercase digest|[$(guardian_governance_replay_node_event 00cc "$GG" "$NTT_MANAGER_NAMESPACE" "")]|$NTT_MANAGER_NAMESPACE|${DIGEST_STARTING_A^^}|1|-|replay digest is not 64 lowercase hex"
  "empty namespace|[$(guardian_governance_replay_node_event 00cc "$GG" "" "")]||$DIGEST_STARTING_A|1|-|replay namespace is empty"
  "claimed-roots root with a text prefix|[$(guardian_governance_replay_node_event_with_text_prefix 00a1 "$GG" wormhole-core:replay-roots "")]|wormhole-core:replay-roots|$DIGEST_STARTING_A|0|00a1|-"
  "NTT manager child with a text prefix after a split|[$(guardian_governance_replay_node_event_with_text_prefix 00a0 "$GG" "$NTT_MANAGER_NAMESPACE" a),$(guardian_governance_replay_node_event_with_text_prefix 00b0 "$GG" "$NTT_MANAGER_NAMESPACE" b)]|$NTT_MANAGER_NAMESPACE|$DIGEST_STARTING_A|0|00a0|-"
  "text prefix that does not cover the digest|[$(guardian_governance_replay_node_event_with_text_prefix 00b0 "$GG" wormhole-core:replay-roots b)]|wormhole-core:replay-roots|$DIGEST_STARTING_A|5|-|expected one covering GuardianGovernanceReplayNode in wormhole-core:replay-roots, found 0"
  "both prefix shapes cover the digest|[$(guardian_governance_replay_node_event 00aa "$GG" wormhole-core:replay-roots ""),$(guardian_governance_replay_node_event_with_text_prefix 00a0 "$GG" wormhole-core:replay-roots a)]|wormhole-core:replay-roots|$DIGEST_STARTING_A|5|-|expected one covering GuardianGovernanceReplayNode in wormhole-core:replay-roots, found 2"
  "numeric prefix|[$(guardian_governance_replay_node_event_with_numeric_prefix 00cc "$GG" "$NTT_MANAGER_NAMESPACE")]|$NTT_MANAGER_NAMESPACE|$DIGEST_STARTING_A|5|-|prefix of 00cc is neither text nor {value: text}"
  "null prefix|[$(guardian_governance_replay_node_event_with_prefix_json 00cc "$GG" "$NTT_MANAGER_NAMESPACE" null)]|$NTT_MANAGER_NAMESPACE|$DIGEST_STARTING_A|5|-|prefix of 00cc is neither text nor {value: text}"
  "missing prefix|[$(guardian_governance_replay_node_event 00cc "$GG" "$NTT_MANAGER_NAMESPACE" "" | jq -c 'del(.createArgument.prefix)')]|$NTT_MANAGER_NAMESPACE|$DIGEST_STARTING_A|5|-|prefix of 00cc is neither text nor {value: text}"
  "numeric prefix value|[$(guardian_governance_replay_node_event_with_prefix_json 00cc "$GG" "$NTT_MANAGER_NAMESPACE" '{"value":7}')]|$NTT_MANAGER_NAMESPACE|$DIGEST_STARTING_A|5|-|prefix of 00cc is neither text nor {value: text}"
  "empty prefix object|[$(guardian_governance_replay_node_event_with_prefix_json 00cc "$GG" "$NTT_MANAGER_NAMESPACE" '{}')]|$NTT_MANAGER_NAMESPACE|$DIGEST_STARTING_A|5|-|prefix of 00cc is neither text nor {value: text}"
)
for covering_case in "${COVERING_GUARDIAN_GOVERNANCE_NODE_CASES[@]}"; do
  IFS='|' read -r case_name node_events namespace digest_hex expected_status expected_stdout stderr_fragment <<<"$covering_case"
  check_case "covering_guardian_governance_replay_node_id: $case_name" "$expected_status" "$expected_stdout" "$stderr_fragment" \
    covering_guardian_governance_replay_node_id "$node_events" "$GG" "$namespace" "$digest_hex"
done

# Columns: case | CoreState cid | submitter | guardian set index | public keys JSON array | expected status | stderr fragment
readonly ATTACH_GUARDIAN_PUBLIC_KEYS_CASES=(
  "one key|$CORE_STATE_CID|$RELAYER|1|[\"$PUBLIC_KEY_HEX\"]|0|-"
  "two keys at index 4294967295|$CORE_STATE_CID|$RELAYER|4294967295|[\"$PUBLIC_KEY_HEX\",\"$SECOND_GUARDIAN_PUBLIC_KEY\"]|0|-"
  "no key|$CORE_STATE_CID|$RELAYER|1|[]|1|public keys are not"
  "keys not JSON|$CORE_STATE_CID|$RELAYER|1|not json|1|public keys are not"
  "key of 64 bytes|$CORE_STATE_CID|$RELAYER|1|[\"${PUBLIC_KEY_HEX:2}\"]|1|public keys are not"
  "uppercase key|$CORE_STATE_CID|$RELAYER|1|[\"${PUBLIC_KEY_HEX^^}\"]|1|public keys are not"
  "key in the GuardianPublicKey variant shape|$CORE_STATE_CID|$RELAYER|1|[{\"tag\":\"GuardianPublicKey\",\"value\":\"$PUBLIC_KEY_HEX\"}]|1|public keys are not"
  "duplicate key|$CORE_STATE_CID|$RELAYER|1|[\"$PUBLIC_KEY_HEX\",\"$PUBLIC_KEY_HEX\"]|1|duplicate public key"
  "index above uint32|$CORE_STATE_CID|$RELAYER|4294967296|[\"$PUBLIC_KEY_HEX\"]|1|guardian set index is not"
  "index with leading zero|$CORE_STATE_CID|$RELAYER|01|[\"$PUBLIC_KEY_HEX\"]|1|guardian set index is not"
  "empty CoreState cid||$RELAYER|1|[\"$PUBLIC_KEY_HEX\"]|1|CoreState contract id is not"
  "empty submitter|$CORE_STATE_CID||1|[\"$PUBLIC_KEY_HEX\"]|1|submitter is not"
)
for attach_case in "${ATTACH_GUARDIAN_PUBLIC_KEYS_CASES[@]}"; do
  IFS='|' read -r case_name core_state_cid submitter guardian_set_index public_keys expected_status stderr_fragment <<<"$attach_case"
  expected_stdout="-"
  if [[ "$expected_status" == 0 ]]; then
    expected_stdout="$(jq -cn --arg cid "$core_state_cid" --arg submitter "$submitter" --arg index "$guardian_set_index" \
      --argjson keys "$public_keys" \
      '{ExerciseCommand: {templateId: "#wormhole-core-bridge:Wormhole.Core.State:CoreState", contractId: $cid, choice: "AttachGuardianPublicKeys",
        choiceArgument: {submitter: $submitter, targetGuardianSetIndex: $index,
          guardianPublicKeys: [$keys[] | {tag: "GuardianPublicKey", value: .}]}}}')"
  fi
  check_case "attach_guardian_public_keys_command: $case_name" "$expected_status" "$expected_stdout" "$stderr_fragment" \
    attach_guardian_public_keys_command "$core_state_cid" "$submitter" "$guardian_set_index" "$public_keys"
done

DISCLOSURE="$(jq -cn --arg cid "$CORE_STATE_CID" '{templateId: "aa11:Wormhole.Core.State:CoreState", contractId: $cid,
  createdEventBlob: "CgMyLjES", synchronizerId: "global-domain::1220aa"}')"
readonly DISCLOSURE
# Columns: case | disclosure JSON | expected status | stderr fragment
readonly CORE_STATE_DISCLOSURE_CASES=(
  "disclosure of the CoreState|$DISCLOSURE|0|-"
  "missing disclosure||1|CoreState disclosure is not"
  "disclosure null|null|1|CoreState disclosure is not"
  "disclosure of another contract|$(jq -c '.contractId = "00beef"' <<<"$DISCLOSURE")|1|CoreState disclosure is for 00beef"
  "disclosure of another template|$(jq -c '.templateId = "aa11:Wormhole.Core.State:EmitterRegistry"' <<<"$DISCLOSURE")|1|expected Wormhole.Core.State:CoreState"
  "disclosure with an extra key|$(jq -c '. + {witnessParties: []}' <<<"$DISCLOSURE")|1|CoreState disclosure is not"
  "disclosure without a blob|$(jq -c 'del(.createdEventBlob)' <<<"$DISCLOSURE")|1|CoreState disclosure is not"
  "disclosure with an empty blob|$(jq -c '.createdEventBlob = ""' <<<"$DISCLOSURE")|1|empty created event blob"
)
for disclosure_case in "${CORE_STATE_DISCLOSURE_CASES[@]}"; do
  IFS='|' read -r case_name disclosure expected_status stderr_fragment <<<"$disclosure_case"
  expected_stdout="-"
  if [[ "$expected_status" == 0 ]]; then
    expected_stdout="[$disclosure]"
  fi
  check_case "core_state_disclosures: $case_name" "$expected_status" "$expected_stdout" "$stderr_fragment" \
    core_state_disclosures "$disclosure" "$CORE_STATE_CID"
done

# Columns: case | fee units | expected status | expected amount or stderr fragment
readonly FEE_UNITS_AMOUNT_CASES=(
  "fee floor 1|1|0|0.0000000001"
  "ten units|10|0|0.0000000010"
  "one token|10000000000|0|1.0000000000"
  "maxOnboardingFee 10^16|10000000000000000|0|1000000.0000000000"
  "zero|0|1|fee units are not"
  "above maxOnboardingFee|10000000000000001|1|fee units are not"
  "leading zero|01|1|fee units are not"
  "negative|-1|1|fee units are not"
  "decimal|1.0|1|fee units are not"
  "empty||1|fee units are not"
)
for fee_units_case in "${FEE_UNITS_AMOUNT_CASES[@]}"; do
  IFS='|' read -r case_name fee_units expected_status expected_text <<<"$fee_units_case"
  if [[ "$expected_status" == 0 ]]; then
    check_case "fee_units_as_decimal_amount: $case_name" 0 "$expected_text" - fee_units_as_decimal_amount "$fee_units"
  else
    check_case "fee_units_as_decimal_amount: $case_name" 1 - "$expected_text" fee_units_as_decimal_amount "$fee_units"
  fi
done

# Columns: case | Scan URL | expected status | stderr fragment
readonly SCAN_URL_LOCALNET_CASES=(
  "localhost with port|http://localhost:4000|0|-"
  "loopback address with port|http://127.0.0.1:4000|0|-"
  "localhost without port|http://localhost|0|-"
  "DevNet Scan|https://scan.sv-1.dev.global.canton.network.sync.global|1|AmuletRules_DevNet_Tap runs on LocalNet only"
  "https localhost|https://localhost:4000|1|AmuletRules_DevNet_Tap runs on LocalNet only"
  "localhost prefix of another host|http://localhost.example.com:4000|1|AmuletRules_DevNet_Tap runs on LocalNet only"
  "path after the port|http://localhost:4000/api|1|AmuletRules_DevNet_Tap runs on LocalNet only"
  "empty||1|AmuletRules_DevNet_Tap runs on LocalNet only"
)
for scan_url_case in "${SCAN_URL_LOCALNET_CASES[@]}"; do
  IFS='|' read -r case_name scan_url expected_status stderr_fragment <<<"$scan_url_case"
  check_case "check_scan_url_is_localnet: $case_name" "$expected_status" - "$stderr_fragment" \
    check_scan_url_is_localnet "$scan_url"
done

# Columns: case | Amulet amount | expected status | fee units or stderr fragment
readonly AMULET_AMOUNT_UNITS_CASES=(
  "one unit|0.0000000001|0|1"
  "1 CC|1.0000000000|0|10000000000"
  "integer|5|0|50000000000"
  "short fraction|2.5|0|25000000000"
  "zero|0.0000000000|0|0"
  "largest integer part|99999999.9999999999|0|999999999999999999"
  "integer part too long|100000000.0|1|is not a Decimal"
  "eleven fraction digits|0.00000000001|1|is not a Decimal"
  "negative|-1.0|1|is not a Decimal"
  "leading zero|01.0|1|is not a Decimal"
  "empty||1|is not a Decimal"
)
for amount_case in "${AMULET_AMOUNT_UNITS_CASES[@]}"; do
  IFS='|' read -r case_name amulet_amount expected_status expected_text <<<"$amount_case"
  if [[ "$expected_status" == 0 ]]; then
    check_case "amulet_amount_as_fee_units: $case_name" 0 "$expected_text" - amulet_amount_as_fee_units "$amulet_amount"
  else
    check_case "amulet_amount_as_fee_units: $case_name" 1 - "$expected_text" amulet_amount_as_fee_units "$amulet_amount"
  fi
done

# Columns: case | holdings JSON | fee units | expected status | expected output or stderr fragment
readonly FEE_PAYER_TAP_CASES=(
  "no holding|[]|1|0|true"
  "dust below the fee|[{\"contractId\":\"00a1\",\"amount\":\"0.0000000004\"}]|5|0|true"
  "dust sums to the fee|[{\"contractId\":\"00a1\",\"amount\":\"0.0000000002\"},{\"contractId\":\"00a2\",\"amount\":\"0.0000000003\"}]|5|0|false"
  "one unit above the fee|[{\"contractId\":\"00a1\",\"amount\":\"0.0000000006\"}]|5|0|false"
  "1 CC for fee 1|[{\"contractId\":\"00a1\",\"amount\":\"1.0000000000\"}]|1|0|false"
  "malformed amount|[{\"contractId\":\"00a1\",\"amount\":\"1e3\"}]|1|1|is not a Decimal"
  "not an array|{}|1|1|holdings are not an array"
  "fee units 0|[]|0|1|fee units are not"
)
for tap_case in "${FEE_PAYER_TAP_CASES[@]}"; do
  IFS='|' read -r case_name holdings fee_units expected_status expected_text <<<"$tap_case"
  if [[ "$expected_status" == 0 ]]; then
    check_case "fee_payer_needs_tap: $case_name" 0 "$expected_text" - fee_payer_needs_tap "$holdings" "$fee_units"
  else
    check_case "fee_payer_needs_tap: $case_name" 1 - "$expected_text" fee_payer_needs_tap "$holdings" "$fee_units"
  fi
done

FEE_PAYER="$(party_id CorePublisher ee)"
readonly FEE_PAYER
readonly FEE_INSTRUMENT="{\"admin\":\"$DSO\",\"id\":\"Amulet\"}"
readonly FEE_INPUTS='["00a1","00b2"]'
# 2026-12-03T00:00:00Z
readonly FEE_REQUESTED_AT_SECONDS=1796256000
check_case "fee_allocation_factory_choice_arguments: exact AllocationFactory_Allocate arguments" 0 \
  "$(jq -cn --arg dso "$DSO" --arg payer "$FEE_PAYER" --arg recipient "$FEE_CUSTODY" '{
    expectedAdmin: $dso,
    allocation: {
      settlement: {executor: $payer, settlementRef: {id: "fee-ref-1", cid: null}, requestedAt: "2026-12-03T00:00:00Z",
        allocateBefore: "2026-12-03T01:00:00Z", settleBefore: "2026-12-03T02:00:00Z", meta: {values: {}}},
      transferLegId: "fee",
      transferLeg: {sender: $payer, receiver: $recipient, amount: "0.0000000001", instrumentId: {admin: $dso, id: "Amulet"},
        meta: {values: {}}}},
    requestedAt: "2026-12-03T00:00:00Z", inputHoldingCids: ["00a1", "00b2"],
    extraArgs: {context: {values: {}}, meta: {values: {}}}}')" - \
  fee_allocation_factory_choice_arguments "$FEE_INSTRUMENT" "$FEE_PAYER" "$FEE_CUSTODY" 1 "$FEE_INPUTS" \
    "$FEE_REQUESTED_AT_SECONDS" fee-ref-1
# Columns: case | instrument | payer | fee recipient | fee units | inputs | requested-at seconds | settlement ref | stderr fragment
readonly FEE_ALLOCATION_ARGUMENT_REJECTION_CASES=(
  "instrument without id|{\"admin\":\"$DSO\"}|$FEE_PAYER|$FEE_CUSTODY|1|$FEE_INPUTS|$FEE_REQUESTED_AT_SECONDS|ref|fee instrument is not"
  "instrument admin not a party|{\"admin\":\"DSO\",\"id\":\"Amulet\"}|$FEE_PAYER|$FEE_CUSTODY|1|$FEE_INPUTS|$FEE_REQUESTED_AT_SECONDS|ref|fee instrument is not"
  "instrument not JSON|Amulet|$FEE_PAYER|$FEE_CUSTODY|1|$FEE_INPUTS|$FEE_REQUESTED_AT_SECONDS|ref|fee instrument is not"
  "empty payer|$FEE_INSTRUMENT||$FEE_CUSTODY|1|$FEE_INPUTS|$FEE_REQUESTED_AT_SECONDS|ref|fee payer is not"
  "empty fee recipient|$FEE_INSTRUMENT|$FEE_PAYER||1|$FEE_INPUTS|$FEE_REQUESTED_AT_SECONDS|ref|fee recipient is not"
  "payer is the fee recipient|$FEE_INSTRUMENT|$FEE_CUSTODY|$FEE_CUSTODY|1|$FEE_INPUTS|$FEE_REQUESTED_AT_SECONDS|ref|fee payer is fee recipient"
  "fee recipient is the instrument admin|$FEE_INSTRUMENT|$FEE_PAYER|$DSO|1|$FEE_INPUTS|$FEE_REQUESTED_AT_SECONDS|ref|fee recipient is fee instrument admin"
  "fee 0|$FEE_INSTRUMENT|$FEE_PAYER|$FEE_CUSTODY|0|$FEE_INPUTS|$FEE_REQUESTED_AT_SECONDS|ref|fee units are not"
  "no input holding|$FEE_INSTRUMENT|$FEE_PAYER|$FEE_CUSTODY|1|[]|$FEE_REQUESTED_AT_SECONDS|ref|input holdings are not"
  "duplicate input holding|$FEE_INSTRUMENT|$FEE_PAYER|$FEE_CUSTODY|1|[\"00a1\",\"00a1\"]|$FEE_REQUESTED_AT_SECONDS|ref|input holdings are not"
  "input holding not a contract id|$FEE_INSTRUMENT|$FEE_PAYER|$FEE_CUSTODY|1|[\"a1\"]|$FEE_REQUESTED_AT_SECONDS|ref|input holdings are not"
  "requested-at not seconds|$FEE_INSTRUMENT|$FEE_PAYER|$FEE_CUSTODY|1|$FEE_INPUTS|2026-12-03|ref|requested-at is not"
  "requested-at 0|$FEE_INSTRUMENT|$FEE_PAYER|$FEE_CUSTODY|1|$FEE_INPUTS|0|ref|requested-at is not"
  "empty settlement ref|$FEE_INSTRUMENT|$FEE_PAYER|$FEE_CUSTODY|1|$FEE_INPUTS|$FEE_REQUESTED_AT_SECONDS||settlement reference id is empty"
)
for rejection_case in "${FEE_ALLOCATION_ARGUMENT_REJECTION_CASES[@]}"; do
  IFS='|' read -r case_name instrument payer recipient fee_units inputs requested_at settlement_ref stderr_fragment <<<"$rejection_case"
  check_case "fee_allocation_factory_choice_arguments: $case_name" 1 - "$stderr_fragment" \
    fee_allocation_factory_choice_arguments "$instrument" "$payer" "$recipient" "$fee_units" "$inputs" "$requested_at" "$settlement_ref"
done

# Columns: case | AllocationFactory_Allocate result JSON | expected status | expected cid or stderr fragment
readonly ALLOCATE_RESULT_CASES=(
  "completed|{\"output\":{\"tag\":\"AllocationInstructionResult_Completed\",\"value\":{\"allocationCid\":\"00c3\"}},\"senderChangeCids\":[],\"meta\":{\"values\":{}}}|0|00c3"
  "pending|{\"output\":{\"tag\":\"AllocationInstructionResult_Pending\",\"value\":{\"allocationInstructionCid\":\"00c4\"}}}|1|AllocationInstructionResult_Pending"
  "failed|{\"output\":{\"tag\":\"AllocationInstructionResult_Failed\",\"value\":{}}}|1|AllocationInstructionResult_Failed"
  "completed without a contract id|{\"output\":{\"tag\":\"AllocationInstructionResult_Completed\",\"value\":{\"allocationCid\":\"c3\"}}}|1|allocation contract id is not"
  "not JSON|not json|1|AllocationFactory_Allocate result is not"
)
for allocate_case in "${ALLOCATE_RESULT_CASES[@]}"; do
  IFS='|' read -r case_name allocate_result expected_status expected_text <<<"$allocate_case"
  if [[ "$expected_status" == 0 ]]; then
    check_case "completed_allocation_cid: $case_name" 0 "$expected_text" - completed_allocation_cid "$allocate_result"
  else
    check_case "completed_allocation_cid: $case_name" 1 - "$expected_text" completed_allocation_cid "$allocate_result"
  fi
done

readonly AMULET_RULES_DISCLOSURE='{"templateId":"aa:Splice.AmuletRules:AmuletRules","contractId":"00d1","createdEventBlob":"Q0E=","synchronizerId":"global::1220aa"}'
readonly OPEN_ROUND_DISCLOSURE='{"templateId":"aa:Splice.Round:OpenMiningRound","contractId":"00d2","createdEventBlob":"Q0I=","synchronizerId":"global::1220aa"}'
EXECUTE_TRANSFER_CONTEXT="$(jq -cn --argjson rules "$AMULET_RULES_DISCLOSURE" --argjson round "$OPEN_ROUND_DISCLOSURE" '{
  choiceContextData: {values: {"amulet-rules": {tag: "AV_ContractId", value: "00d1"}, "open-round": {tag: "AV_ContractId", value: "00d2"}}},
  disclosedContracts: [($rules + {debugPackageName: "splice-amulet"}), $round]}')"
readonly EXECUTE_TRANSFER_CONTEXT
check_case "fee_allocation_argument: allocation and execute-transfer context" 0 \
  "$(jq -cn --argjson context "$EXECUTE_TRANSFER_CONTEXT" '{_1: "00c3", _2: {context: $context.choiceContextData, meta: {values: {}}}}')" - \
  fee_allocation_argument 00c3 "$EXECUTE_TRANSFER_CONTEXT"
check_case "fee_allocation_argument: allocation cid not a contract id" 1 - "allocation contract id is not" \
  fee_allocation_argument c3 "$EXECUTE_TRANSFER_CONTEXT"
check_case "fee_allocation_argument: context without choiceContextData" 1 - "execute-transfer context is not" \
  fee_allocation_argument 00c3 "$(jq -c 'del(.choiceContextData)' <<<"$EXECUTE_TRANSFER_CONTEXT")"
check_case "fee_allocation_argument: context not JSON" 1 - "execute-transfer context is not" fee_allocation_argument 00c3 "not json"
check_case "registry_disclosures: DisclosedContract fields only" 0 "[$AMULET_RULES_DISCLOSURE,$OPEN_ROUND_DISCLOSURE]" - \
  registry_disclosures "$EXECUTE_TRANSFER_CONTEXT"
check_case "registry_extra_args: context data and empty meta" 0 \
  "$(jq -c '{context: .choiceContextData, meta: {values: {}}}' <<<"$EXECUTE_TRANSFER_CONTEXT")" - registry_extra_args "$EXECUTE_TRANSFER_CONTEXT"

check_case "merged_disclosures: one entry for each contract id" 0 "[$AMULET_RULES_DISCLOSURE,$OPEN_ROUND_DISCLOSURE]" - \
  merged_disclosures "[$AMULET_RULES_DISCLOSURE]" "[$OPEN_ROUND_DISCLOSURE,$AMULET_RULES_DISCLOSURE]"
check_case "merged_disclosures: no array" 0 "[]" - merged_disclosures
check_case "merged_disclosures: one contract id with two blobs" 1 - "two different disclosures of 00d1" \
  merged_disclosures "[$AMULET_RULES_DISCLOSURE]" "[$(jq -c '.createdEventBlob = "Q0M="' <<<"$AMULET_RULES_DISCLOSURE")]"
check_case "merged_disclosures: argument not an array" 1 - "disclosures are not a JSON array" merged_disclosures "{}"

# check_emitter_retired_in: core_retire_emitter.sh.
readonly RETIRED_EMITTER_CID="00e1"
retire_exercise_event() {
  jq -cn --arg cid "$1" --argjson consuming "$2" '{ExercisedEvent: {contractId: $cid, consuming: $consuming,
    templateId: "pkg:Wormhole.Core.State:Emitter", choice: "RetireEmitter", exerciseResult: {}}}'
}
readonly EMITTER_CREATED_EVENT='{"CreatedEvent": {"contractId": "00e2", "templateId": "pkg:Wormhole.Core.State:Emitter", "createArgument": {}}}'
check_case "retire: one consuming RetireEmitter and no new Emitter" 0 - - \
  check_emitter_retired_in "{\"events\": [$(retire_exercise_event "$RETIRED_EMITTER_CID" true)]}" "$RETIRED_EMITTER_CID"
check_case "retire: RetireEmitter on another cid" 1 - "1 consuming RetireEmitter exercises of other contracts" \
  check_emitter_retired_in "{\"events\": [$(retire_exercise_event 00e9 true)]}" "$RETIRED_EMITTER_CID"
check_case "retire: nonconsuming RetireEmitter" 1 - "0 consuming RetireEmitter exercises on $RETIRED_EMITTER_CID" \
  check_emitter_retired_in "{\"events\": [$(retire_exercise_event "$RETIRED_EMITTER_CID" false)]}" "$RETIRED_EMITTER_CID"
check_case "retire: a new Emitter is created" 1 - "the retirement created 1 Emitter" \
  check_emitter_retired_in "{\"events\": [$(retire_exercise_event "$RETIRED_EMITTER_CID" true), $EMITTER_CREATED_EVENT]}" "$RETIRED_EMITTER_CID"
check_case "retire: no events" 1 - "0 consuming RetireEmitter exercises on $RETIRED_EMITTER_CID" \
  check_emitter_retired_in '{"events": []}' "$RETIRED_EMITTER_CID"

# Rejection helpers that core_retire_emitter.sh loads through gg_lib.sh.
readonly RETIRED_CID_RESPONSE=$'{"code": "CONTRACT_NOT_FOUND", "cause": "Contract could not be found with id 00e1"}\n404'
readonly ADDRESS_MISMATCH_RESPONSE=$'{"code": "DAML_FAILURE", "cause": "RetireEmitter address mismatch"}\n400'
check_case "classify_submit_response: publish on the retired cid" 0 - - \
  classify_submit_response "$RETIRED_CID_RESPONSE" "CONTRACT_NOT_FOUND"
check_case "classify_submit_response: retire with another address" 0 - - \
  classify_submit_response "$ADDRESS_MISMATCH_RESPONSE" "RetireEmitter address mismatch"
check_case "classify_submit_response: another rejection" 1 - "lacks 'CONTRACT_NOT_FOUND'" \
  classify_submit_response "$ADDRESS_MISMATCH_RESPONSE" "CONTRACT_NOT_FOUND"
check_case "classify_submit_response: accepted command" 1 - "was accepted" \
  classify_submit_response $'{"transaction": {}}\n200' "CONTRACT_NOT_FOUND"
check_case "gg_lib.sh defines submit_local_expect_rejection" 0 - - \
  grep -q '^submit_local_expect_rejection() {$' "$LOCALNET_TEST_DIR/../gg_lib.sh"
check_case "ntt_lib.sh does not redefine submit_local_expect_rejection" 1 - - \
  grep -q '^submit_local_expect_rejection() {$' "$LOCALNET_TEST_DIR/../ntt_lib.sh"

if [[ "$failure_count" -ne 0 ]]; then
  echo "gg_offline_lib_test: $failure_count of $case_count cases failed" >&2
  exit 1
fi
echo "gg_offline_lib_test: $case_count cases passed"
