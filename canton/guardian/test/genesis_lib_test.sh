#!/usr/bin/env bash
# Table test of genesis_lib.sh: check_first_genesis_parameters (the onboarding fee bounds and form, the onboarding fee
# admin, and the message fee governance timestamp of a first genesis) and check_genesis_response_shape (the owner
# signature of a response). Also load_parties of lib.sh.
# Needs bash and jq.
# Usage: canton/guardian/test/genesis_lib_test.sh
set -uo pipefail
GUARDIAN_TEST_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly GUARDIAN_TEST_DIR
# shellcheck source=SCRIPTDIR/../lib.sh
source "$GUARDIAN_TEST_DIR/../lib.sh"
# shellcheck source=SCRIPTDIR/../genesis_lib.sh
source "$GUARDIAN_TEST_DIR/../genesis_lib.sh"

GG_PARTY="guardianGovernance::1220$(printf 'aa%.0s' $(seq 1 32))"
FEE_CUSTODY_PARTY="feeCustody::1220$(printf 'aa%.0s' $(seq 1 32))"
NTT_CUSTODY_PARTY="nttCustody::1220$(printf 'aa%.0s' $(seq 1 32))"
ONBOARDING_FEE_ADMIN_PARTY="onboardingFeeAdmin::1220$(printf 'aa%.0s' $(seq 1 32))"
INSTRUMENT_ADMIN="DSO::1220$(printf 'cc%.0s' $(seq 1 32))"
readonly GG_PARTY FEE_CUSTODY_PARTY NTT_CUSTODY_PARTY ONBOARDING_FEE_ADMIN_PARTY INSTRUMENT_ADMIN
readonly GUARDIAN_ADDRESS="befa429d57cd18b7f8a4d91a2da9ab4af05d0fbe"
readonly GUARDIAN_PUBLIC_KEY="04d4a4629979f0c9fa0f0bb54edf33f87c8c5a1f42c0350a30d68f7e967023e34e495a8ebf5101036d0fd66e3b0a8c7c61b65fceeaf487ab3cd1b5b7b50beb7970"

# first_genesis_parameters_with_fees <message fee> <registration fee> <replay root claim fee>: valid first genesis
# parameters, apart from the fees.
first_genesis_parameters_with_fees() {
  jq -cnS --arg gg "$GG_PARTY" --arg fee "$FEE_CUSTODY_PARTY" --arg ntt "$NTT_CUSTODY_PARTY" \
    --arg admin "$ONBOARDING_FEE_ADMIN_PARTY" --arg instrumentAdmin "$INSTRUMENT_ADMIN" --arg contract "$GOVERNANCE_CONTRACT" \
    --arg address "$GUARDIAN_ADDRESS" --arg publicKey "$GUARDIAN_PUBLIC_KEY" \
    --arg messageFee "$1" --arg registrationFee "$2" --arg claimFee "$3" '{
      feeCustody: $fee,
      feeInstrument: {admin: $instrumentAdmin, id: "Amulet"}, firstEmitterId: "0", firstNttManagerId: "0",
      genesisGuardianSet: {guardianSetIndex: "0", guardians: [{address: {tag: "GuardianAddress", value: $address},
        publicKey: {tag: "GuardianPublicKey", value: $publicKey}}]},
      genesisKind: {tag: "FirstGenesis", value: {}}, governanceChainId: "1",
      governanceContract: {tag: "EmitterAddress", value: $contract}, guardianGovernance: $gg,
      initialMessageFee: $messageFee, messageFeeGovernanceTimestampSeconds: null, nttCustody: $ntt,
      onboardingFeeAdmin: $admin, registrationFee: $registrationFee, replayRootClaimFee: $claimFee}'
}

# Columns: case | message fee | registration fee | replay root claim fee | expected status
readonly FEE_CASES=(
  "onboarding fees 1|0|1|1|0"
  "onboarding fees 10^16|0|10000000000000000|10000000000000000|0"
  "registration fee 0|0|0|1|1"
  "claim fee 0|0|1|0|1"
  "registration fee 10^16 + 1|0|10000000000000001|1|1"
  "claim fee 10^16 + 1|0|1|10000000000000001|1"
  "registration fee 01|0|01|1|1"
  "claim fee 01|0|1|01|1"
  "message fee 1|1|1|1|1"
)

GENESIS_TEST_STDERR="$(mktemp)"
readonly GENESIS_TEST_STDERR
trap 'rm -f "$GENESIS_TEST_STDERR"' EXIT
failure_count=0
for fee_case in "${FEE_CASES[@]}"; do
  IFS='|' read -r case_name message_fee registration_fee claim_fee expected_status <<<"$fee_case"
  parameters="$(first_genesis_parameters_with_fees "$message_fee" "$registration_fee" "$claim_fee")"
  actual_status=0
  ( check_first_genesis_parameters "$parameters" ) > /dev/null 2>&1 || actual_status=$?
  if [[ "$actual_status" == "$expected_status" ]]; then
    echo "ok: $case_name"
  else
    echo "FAIL: $case_name: status $actual_status, expected $expected_status" >&2
    failure_count=$((failure_count + 1))
  fi
done
# Each fee JSON value goes into registrationFee, then into replayRootClaimFee. The other fee stays "1".
# Columns: case | onboarding fee as JSON | expected status
readonly ONBOARDING_FEE_FORM_CASES=(
  'empty string|""|1'
  'non-digit string|"abc"|1'
  'zero|"0"|1'
  'leading zero|"01"|1'
  'JSON number 1|1|1'
  'exponent form|"1e16"|1'
  'sign|"+1"|1'
  'one|"1"|0'
  '16 digits|"9999999999999999"|0'
  '10^16|"10000000000000000"|0'
  '10^16 + 1|"10000000000000001"|1'
  '17 digits above 10^16|"99999999999999999"|1'
  '10^17|"100000000000000000"|1'
)
for form_case in "${ONBOARDING_FEE_FORM_CASES[@]}"; do
  IFS='|' read -r case_name fee_json expected_status <<<"$form_case"
  for fee_field in registrationFee replayRootClaimFee; do
    parameters="$(first_genesis_parameters_with_fees 0 1 1 | jq -cS --arg field "$fee_field" --argjson fee "$fee_json" \
      '.[$field] = $fee')"
    actual_status=0
    ( check_first_genesis_parameters "$parameters" ) > /dev/null 2>&1 || actual_status=$?
    if [[ "$actual_status" == "$expected_status" ]]; then
      echo "ok: $fee_field $case_name"
    else
      echo "FAIL: $fee_field $case_name: status $actual_status, expected $expected_status" >&2
      failure_count=$((failure_count + 1))
    fi
  done
done
# The JSON API returns a None field that is not last in its record as null, so a first genesis has the timestamp null.
# Columns: case | jq update of valid parameters | expected status | stderr fragment
readonly PARAMETER_CASES=(
  "timestamp null (None)|.|0|-"
  "timestamp omitted|del(.messageFeeGovernanceTimestampSeconds)|1|the parameters have the keys"
  "timestamp 1|.messageFeeGovernanceTimestampSeconds = \"1\"|1|messageFeeGovernanceTimestampSeconds is \"1\", expected null"
  "timestamp 0|.messageFeeGovernanceTimestampSeconds = \"0\"|1|messageFeeGovernanceTimestampSeconds is \"0\", expected null"
  "unknown key|.unknownParameter = \"1\"|1|the parameters have the keys"
  "instrument id with a space|.feeInstrument.id = \"Amulet wrote \"|1|feeInstrument"
  "instrument id with a line end|.feeInstrument.id = \"Amulet\\nfees\"|1|feeInstrument"
  "instrument id with a final line end|.feeInstrument.id = \"Amulet\\n\"|1|feeInstrument"
  "instrument id empty|.feeInstrument.id = \"\"|1|feeInstrument"
  "instrument id not text|.feeInstrument.id = 1|1|feeInstrument"
  "fee admin of the operator|.onboardingFeeAdmin = \"LabsOperator::1220\" + (\"bb\" * 32)|1|onboardingFeeAdmin is LabsOperator::1220"
  "fee admin guardianGovernance|.onboardingFeeAdmin = .guardianGovernance|1|onboardingFeeAdmin is guardianGovernance::1220"
  "fee admin feeCustody|.onboardingFeeAdmin = .feeCustody|1|onboardingFeeAdmin is feeCustody::1220"
  "fee admin with the name in another namespace|.onboardingFeeAdmin = \"onboardingFeeAdmin::1220\" + (\"bb\" * 32)|1|your party record has $ONBOARDING_FEE_ADMIN_PARTY"
  "fee admin null|.onboardingFeeAdmin = null|1|onboardingFeeAdmin is null"
)
for parameter_case in "${PARAMETER_CASES[@]}"; do
  IFS='|' read -r case_name parameter_update expected_status stderr_fragment <<<"$parameter_case"
  parameters="$(first_genesis_parameters_with_fees 0 1 1 | jq -cS "$parameter_update")"
  actual_status=0
  ( check_first_genesis_parameters "$parameters" ) > /dev/null 2> "$GENESIS_TEST_STDERR" || actual_status=$?
  if [[ "$actual_status" != "$expected_status" ]]; then
    echo "FAIL: $case_name: status $actual_status, expected $expected_status" >&2
    failure_count=$((failure_count + 1))
  elif [[ "$stderr_fragment" != "-" ]] && ! grep -qF -- "$stderr_fragment" "$GENESIS_TEST_STDERR"; then
    echo "FAIL: $case_name: stderr '$(head -c 300 "$GENESIS_TEST_STDERR")' lacks '$stderr_fragment'" >&2
    failure_count=$((failure_count + 1))
  else
    echo "ok: $case_name"
  fi
done
# load_parties runs in a new shell: the party variables of this shell are readonly.
# Columns: case | jq update of a valid party record | expected status | stderr fragment
readonly PARTY_RECORD_CASES=(
  "four parties|.|0|-"
  "no onboardingFeeAdmin|del(.parties.onboardingFeeAdmin)|1|has no onboardingFeeAdmin"
  "onboardingFeeAdmin not a party id|.parties.onboardingFeeAdmin = \"onboardingFeeAdmin\"|1|onboardingFeeAdmin is not <hint>"
  "onboardingFeeAdmin in another namespace|.parties.onboardingFeeAdmin = \"onboardingFeeAdmin::1220\" + (\"bb\" * 32)|1|are not in one namespace"
)
party_record_file="$(mktemp)"
for record_case in "${PARTY_RECORD_CASES[@]}"; do
  IFS='|' read -r case_name record_update expected_status stderr_fragment <<<"$record_case"
  jq -n --arg gg "$GG_PARTY" --arg fee "$FEE_CUSTODY_PARTY" --arg ntt "$NTT_CUSTODY_PARTY" --arg admin "$ONBOARDING_FEE_ADMIN_PARTY" \
    '{synchronizerId: "global-domain::1220", parties: {guardianGovernance: $gg, feeCustody: $fee, nttCustody: $ntt, onboardingFeeAdmin: $admin}}' |
    jq "$record_update" > "$party_record_file"
  actual_status=0
  PARTIES_FILE="$party_record_file" bash -c 'source "$1" && load_parties && [[ "$ONBOARDING_FEE_ADMIN_PARTY" == onboardingFeeAdmin::1220* ]]' \
    _ "$GUARDIAN_TEST_DIR/../lib.sh" > /dev/null 2> "$GENESIS_TEST_STDERR" || actual_status=$?
  if [[ "$actual_status" == "$expected_status" ]] && { [[ "$stderr_fragment" == "-" ]] || grep -qF -- "$stderr_fragment" "$GENESIS_TEST_STDERR"; }; then
    echo "ok: party record $case_name"
  else
    echo "FAIL: party record $case_name: status $actual_status, expected $expected_status: $(head -c 300 "$GENESIS_TEST_STDERR")" >&2
    failure_count=$((failure_count + 1))
  fi
done
rm -f "$party_record_file"
# check_genesis_response_shape: an ML-DSA-65 owner signature is exactly 3309 bytes, 6618 lowercase hex characters.
readonly RESPONSE_HASH_HEX="$(printf '5a%.0s' $(seq 1 32))"
readonly RESPONSE_OWNER_FINGERPRINT="1220$(printf 'dd%.0s' $(seq 1 32))"
readonly RESPONSE_SIGNATURE_HEX="$(printf 'ab%.0s' $(seq 1 3309))"
response_parties_file="$(mktemp)"
response_file="$(mktemp)"
trap 'rm -f "$GENESIS_TEST_STDERR" "$response_parties_file" "$response_file"' EXIT
jq -n --arg fingerprint "$RESPONSE_OWNER_FINGERPRINT" '{ownerFingerprints: [$fingerprint]}' > "$response_parties_file"
# Columns: case | jq update of a valid response | expected status
readonly GENESIS_RESPONSE_CASES=(
  "signature of 6618 lowercase hex|.|0"
  "signature of 128 hex (Ed25519)|.signature = .signature[0:128]|1"
  "signature of 6616 hex|.signature = .signature[0:6616]|1"
  "signature of 6620 hex|.signature = .signature + \"ab\"|1"
  "signature in uppercase|.signature = (\"AB\" * 3309)|1"
  "signature with a trailing line end|.signature = .signature + \"\\n\"|1"
  "another hash|.hash = (\"00\" + .hash[2:])|1"
  "owner key outside the namespace|.ownerFingerprint = (\"1220\" + (\"ee\" * 32))|1"
  "version 2|.version = 2|1"
  "unknown key|.extra = 1|1"
)
for response_case in "${GENESIS_RESPONSE_CASES[@]}"; do
  IFS='|' read -r case_name response_update expected_status <<<"$response_case"
  jq -n --arg hash "$RESPONSE_HASH_HEX" --arg fingerprint "$RESPONSE_OWNER_FINGERPRINT" --arg signature "$RESPONSE_SIGNATURE_HEX" \
    '{version: 1, guardian: "guardian-1", ownerFingerprint: $fingerprint, hash: $hash, signature: $signature}' |
    jq "$response_update" > "$response_file"
  actual_status=0
  ( check_genesis_response_shape "$response_file" "$RESPONSE_HASH_HEX" "$response_parties_file" ) > /dev/null 2>&1 || actual_status=$?
  if [[ "$actual_status" == "$expected_status" ]]; then
    echo "ok: response $case_name"
  else
    echo "FAIL: response $case_name: status $actual_status, expected $expected_status" >&2
    failure_count=$((failure_count + 1))
  fi
done
echo "$(( ${#FEE_CASES[@]} + 2 * ${#ONBOARDING_FEE_FORM_CASES[@]} + ${#PARAMETER_CASES[@]} + ${#PARTY_RECORD_CASES[@]} + ${#GENESIS_RESPONSE_CASES[@]} )) cases, $failure_count failed"
(( failure_count == 0 ))
