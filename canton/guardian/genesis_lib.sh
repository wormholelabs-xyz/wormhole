# Genesis checks that read only their arguments. genesis.sh and genesis_coordinator.sh source this file after lib.sh.
# Runbook: docs/canton_guardian_operations.md, Section 7.2.
# shellcheck shell=bash

readonly GENESIS_OFFER_TEMPLATE="#wormhole-genesis:Wormhole.Genesis:WormholeGenesisOffer"
readonly GENESIS_OFFER_MODULE_ENTITY="Wormhole.Genesis:WormholeGenesisOffer"
readonly CORE_STATE_TEMPLATE="#wormhole-core:Wormhole.Core.State:CoreState"
readonly EMITTER_REGISTRY_TEMPLATE="#wormhole-core:Wormhole.Core.State:EmitterRegistry"
readonly REPLAY_ROOT_REGISTRY_TEMPLATE="#wormhole-core:Wormhole.Core.State:ReplayRootRegistry"
readonly GUARDIAN_GOVERNANCE_REPLAY_NODE_TEMPLATE="#wormhole-core:Wormhole.Core.Replay:GuardianGovernanceReplayNode"
readonly NTT_GOVERNANCE_TEMPLATE="#ntt:Wormhole.Ntt.Governance:NttGovernance"
readonly COIN_FACTORY_TEMPLATE="#token-cip0056:Token.CIP0056.CoinFactory:CoinFactory"
# Wormhole.Core.Replay.claimedRootsNamespace: the namespace of the guardianGovernance claimed-roots tree.
readonly CLAIMED_ROOTS_NAMESPACE="wormhole-core:replay-roots"
# Wormhole.Core.Replay.coreGovernanceReplayNamespace and the prefix of Wormhole.Ntt.Governance.nttGovernanceReplayNamespaceFor.
# shellcheck disable=SC2034 # used by the scripts that source this file
readonly CORE_GOVERNANCE_REPLAY_NAMESPACE="wormhole-core:governance"
# shellcheck disable=SC2034
readonly NTT_GOVERNANCE_REPLAY_NAMESPACE_PREFIX="ntt-governance:"
# The Wormhole governance emitter: chain 1 (Solana), address 0x04. The ledger accepts any other value.
readonly GOVERNANCE_CHAIN_ID="1"
readonly GOVERNANCE_CONTRACT="0000000000000000000000000000000000000000000000000000000000000004"

# hex_to_base64 <lowercase hex>
hex_to_base64() {
  local hex="$1" position
  [[ "$hex" =~ ^([0-9a-f]{2})+$ ]] || die "not lowercase hex of whole bytes: '$hex'"
  for (( position = 0; position < ${#hex}; position += 2 )); do
    # shellcheck disable=SC2059 # the format string is the byte escape
    printf "\\x${hex:position:2}"
  done | base64 | tr -d '\n'
}

# base64_to_hex <base64>
base64_to_hex() {
  printf '%s' "$1" | base64 -d | od -An -v -tx1 | tr -d ' \n'
}

# read_genesis_parameters <file>: the agreed GenesisParameters as one compact JSON line with sorted keys.
read_genesis_parameters() {
  [[ -f "$1" ]] || die "$1 is not a file"
  jq -ceS 'if type == "object" then . else error("not a JSON object") end' "$1" || die "$1 is not a JSON object"
}

# genesis_parameters_digest <parameters-json>: SHA-256 of the canonical parameter JSON. Guardians compare it out of band.
genesis_parameters_digest() {
  jq -cS . <<<"$1" | tr -d '\n' | openssl dgst -sha256 -r | cut -d' ' -f1
}

# check_first_genesis_parameters <parameters-json>: the rules of runbook 7.2, "Check the offer", that need no ledger.
# Uses the four parties of load_parties.
check_first_genesis_parameters() {
  local parameters="$1" failures
  failures="$(jq -r --arg gg "$GG_PARTY" --arg fee "$FEE_CUSTODY_PARTY" --arg ntt "$NTT_CUSTODY_PARTY" \
    --arg feeAdmin "$ONBOARDING_FEE_ADMIN_PARTY" --arg chain "$GOVERNANCE_CHAIN_ID" --arg contract "$GOVERNANCE_CONTRACT" '
    def expect(condition; text): if condition then empty else text end;
    def party: type == "string" and test("^[A-Za-z][A-Za-z0-9_-]*::1220[0-9a-f]{64}$");
    expect(keys == ["feeCustody", "feeInstrument", "firstEmitterId", "firstNttManagerId",
        "genesisGuardianSet", "genesisKind", "governanceChainId", "governanceContract", "guardianGovernance",
        "initialMessageFee", "messageFeeGovernanceTimestampSeconds", "nttCustody", "onboardingFeeAdmin", "registrationFee",
        "replayRootClaimFee"]; "the parameters have the keys \(keys | join(","))"),
    expect(.messageFeeGovernanceTimestampSeconds == null;
      "messageFeeGovernanceTimestampSeconds is \(.messageFeeGovernanceTimestampSeconds | tojson), expected null"),
    expect(.guardianGovernance == $gg; "guardianGovernance is \(.guardianGovernance), your party record has \($gg)"),
    expect(.feeCustody == $fee; "feeCustody is \(.feeCustody), your party record has \($fee)"),
    expect(.nttCustody == $ntt; "nttCustody is \(.nttCustody), your party record has \($ntt)"),
    expect(.onboardingFeeAdmin == $feeAdmin; "onboardingFeeAdmin is \(.onboardingFeeAdmin), your party record has \($feeAdmin)"),
    expect(.governanceChainId == $chain; "governanceChainId is \(.governanceChainId), expected \($chain)"),
    expect(.governanceContract == {tag: "EmitterAddress", value: $contract}; "governanceContract is \(.governanceContract | tojson), expected the address \($contract)"),
    # String rules: jq 1.6 compares numbers as doubles and accepts 10^16 + 1. 10^16 is the only valid 17-digit fee.
    def onboarding_fee: type == "string" and test("^[1-9][0-9]{0,16}$") and (length <= 16 or . == "10000000000000000");
    expect(.initialMessageFee == "0"; "initialMessageFee is \(.initialMessageFee), expected 0"),
    expect((.registrationFee | onboarding_fee) and (.replayRootClaimFee | onboarding_fee);
      "an onboarding fee is outside 1 to 10000000000000000: registrationFee \(.registrationFee), replayRootClaimFee \(.replayRootClaimFee)"),
    expect((.feeInstrument | type == "object" and keys == ["admin", "id"]) and (.feeInstrument.admin | party)
        and (.feeInstrument.id | type == "string" and test("\\A[A-Za-z0-9._-]{1,64}\\z")); "feeInstrument is not {admin, id}"),
    expect(.feeInstrument.admin != $gg and .feeInstrument.admin != $fee; "the feeInstrument admin is guardianGovernance or feeCustody"),
    expect(.genesisKind == {tag: "FirstGenesis", value: {}}; "genesisKind is \(.genesisKind | tojson), expected FirstGenesis"),
    expect(.firstEmitterId == "0" and .firstNttManagerId == "0"; "firstEmitterId or firstNttManagerId is not 0"),
    expect(.genesisGuardianSet | type == "object" and keys == ["guardianSetIndex", "guardians"]
        and (.guardianSetIndex | type == "string" and test("^(0|[1-9][0-9]{0,9})$"))
        and (.guardians | type == "array" and length >= 1 and length <= 255)
        and all(.guardians[]; keys == ["address", "publicKey"]
          and (.address | .tag == "GuardianAddress" and (.value | test("^[0-9a-f]{40}$")) and .value != "0000000000000000000000000000000000000000")
          and (.publicKey | .tag == "GuardianPublicKey" and (.value | test("^04[0-9a-f]{128}$"))))
        and ([.guardians[].address.value] | length == (unique | length))
        and ([.guardians[].publicKey.value] | length == (unique | length));
      "genesisGuardianSet is not an index and 1 to 255 distinct guardians, each with an address and a public key")
    ' <<<"$parameters")" || die "the genesis parameters do not have the expected form"
  if [[ -n "$failures" ]]; then
    printf 'FAIL: %s\n' "$failures" >&2
    die "the genesis parameters break a rule of runbook 7.2"
  fi
}

# describe_genesis_parameters <parameters-json>: the values that you compare with your own record.
describe_genesis_parameters() {
  jq -r '"  guardian set index \(.genesisGuardianSet.guardianSetIndex), \(.genesisGuardianSet.guardians | length) guardians:",
    (.genesisGuardianSet.guardians[] | "    \(.address.value)"),
    "  governance emitter: chain \(.governanceChainId), address \(.governanceContract.value)",
    "  onboarding fee admin \(.onboardingFeeAdmin)",
    "  fee instrument \(.feeInstrument.id) of \(.feeInstrument.admin)",
    "  fees: message \(.initialMessageFee), registration \(.registrationFee), replay root claim \(.replayRootClaimFee)"' <<<"$1"
  echo "  parameter digest $(genesis_parameters_digest "$1") (compare it with the other guardians)"
}

# check_offer_carries_parameters <offer-created-event-json> <parameters-json>: the offer has exactly the operator and
# the agreed parameters.
check_offer_carries_parameters() {
  local offer="$1" parameters="$2"
  jq -e '.createArgument | type == "object" and keys == ["operator", "parameters"]' <<<"$offer" > /dev/null ||
    die "the offer keys are not exactly operator and parameters"
  if [[ "$(jq -cS .createArgument.parameters <<<"$offer")" != "$(jq -cS . <<<"$parameters")" ]]; then
    diff <(jq -S .createArgument.parameters <<<"$offer") <(jq -S . <<<"$parameters") >&2 || true
    die "the offer parameters differ from the agreed parameters. Do not sign."
  fi
}

# check_genesis_request_shape <request-file>
check_genesis_request_shape() {
  [[ -f "$1" ]] || die "$1 is not a file"
  jq -e 'keys == ["commandId", "executeAt", "hashingSchemeVersion", "offerContractId", "parameters", "preparedAt",
      "preparedTransaction", "preparedTransactionHash", "version"]
    and .version == 1 and .hashingSchemeVersion == "HASHING_SCHEME_VERSION_V2"
    and (.executeAt | test("^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$"))
    and (.offerContractId | test("^00[0-9a-f]+$")) and (.parameters | type == "object")
    and (.preparedTransaction | type == "string" and length > 0) and (.preparedTransactionHash | type == "string" and length > 0)' \
    "$1" > /dev/null || die "$1 is not a genesis request with the hashing scheme version 2"
}

# check_genesis_response_shape <response-file> <request-hash-hex> <parties-file>: the response of a guardian is for this
# request and has an ML-DSA-65 signature (3309 bytes, 6618 lowercase hex characters) by an owner key of the namespace.
check_genesis_response_shape() {
  local response_file="$1" request_hash_hex="$2" parties_file="$3"
  [[ -f "$response_file" ]] || die "$response_file is not a file"
  jq -e --arg hash "$request_hash_hex" --slurpfile parties "$parties_file" 'keys == ["guardian", "hash", "ownerFingerprint", "signature", "version"]
    and .version == 1 and .hash == $hash and (.signature | type == "string" and length == 6618 and test("^[0-9a-f]+$"))
    and (.ownerFingerprint as $fingerprint | $parties[0].ownerFingerprints | index($fingerprint) != null)' "$response_file" > /dev/null ||
    die "$response_file is not a response for this request by an owner key of the namespace"
}
