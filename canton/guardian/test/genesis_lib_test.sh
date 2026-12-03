#!/usr/bin/env bash
# Table test of check_first_genesis_parameters in genesis_lib.sh: the onboarding fee bounds and the message fee
# governance timestamp of a first genesis.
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
ONBOARDING_FEE_ADMIN="LabsOperator::1220$(printf 'bb%.0s' $(seq 1 32))"
INSTRUMENT_ADMIN="DSO::1220$(printf 'cc%.0s' $(seq 1 32))"
readonly GG_PARTY FEE_CUSTODY_PARTY NTT_CUSTODY_PARTY ONBOARDING_FEE_ADMIN INSTRUMENT_ADMIN
readonly GUARDIAN_ADDRESS="befa429d57cd18b7f8a4d91a2da9ab4af05d0fbe"
readonly GUARDIAN_PUBLIC_KEY="04d4a4629979f0c9fa0f0bb54edf33f87c8c5a1f42c0350a30d68f7e967023e34e495a8ebf5101036d0fd66e3b0a8c7c61b65fceeaf487ab3cd1b5b7b50beb7970"

# first_genesis_parameters_with_fees <message fee> <registration fee> <replay root claim fee>: valid first genesis
# parameters, apart from the fees.
first_genesis_parameters_with_fees() {
  jq -cnS --arg gg "$GG_PARTY" --arg fee "$FEE_CUSTODY_PARTY" --arg ntt "$NTT_CUSTODY_PARTY" \
    --arg admin "$ONBOARDING_FEE_ADMIN" --arg instrumentAdmin "$INSTRUMENT_ADMIN" --arg contract "$GOVERNANCE_CONTRACT" \
    --arg address "$GUARDIAN_ADDRESS" --arg publicKey "$GUARDIAN_PUBLIC_KEY" \
    --arg messageFee "$1" --arg registrationFee "$2" --arg claimFee "$3" '{
      coreGovernanceReplayRecord: {consumedGovernance: []}, feeCustody: $fee,
      feeInstrument: {admin: $instrumentAdmin, id: "Amulet"}, firstEmitterId: "0", firstNttManagerId: "0",
      genesisGuardianSet: {guardianSetIndex: "0", guardians: [{address: {tag: "GuardianAddress", value: $address},
        publicKey: {tag: "GuardianPublicKey", value: $publicKey}}]},
      genesisKind: {tag: "FirstGenesis", value: {}}, governanceChainId: "1",
      governanceContract: {tag: "EmitterAddress", value: $contract}, guardianGovernance: $gg,
      initialMessageFee: $messageFee, messageFeeGovernanceTimestampSeconds: null, nttCustody: $ntt, nttGovernanceReplayRecord: {consumedGovernance: []},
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
# The JSON API returns a None field that is not last in its record as null, so a first genesis has the timestamp null.
# Columns: case | jq update of valid parameters | expected status | stderr fragment
readonly MESSAGE_FEE_GOVERNANCE_TIMESTAMP_CASES=(
  "timestamp null (None)|.|0|-"
  "timestamp omitted|del(.messageFeeGovernanceTimestampSeconds)|1|the parameters have the keys"
  "timestamp 1|.messageFeeGovernanceTimestampSeconds = \"1\"|1|messageFeeGovernanceTimestampSeconds is \"1\", expected null"
  "timestamp 0|.messageFeeGovernanceTimestampSeconds = \"0\"|1|messageFeeGovernanceTimestampSeconds is \"0\", expected null"
  "unknown key|.unknownParameter = \"1\"|1|the parameters have the keys"
)
for timestamp_case in "${MESSAGE_FEE_GOVERNANCE_TIMESTAMP_CASES[@]}"; do
  IFS='|' read -r case_name parameter_update expected_status stderr_fragment <<<"$timestamp_case"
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
echo "$(( ${#FEE_CASES[@]} + ${#MESSAGE_FEE_GOVERNANCE_TIMESTAMP_CASES[@]} )) cases, $failure_count failed"
(( failure_count == 0 ))
