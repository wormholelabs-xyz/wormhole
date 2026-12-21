# Shared functions for the NTT LocalNet scripts. Source this file; do not run it.
# shellcheck shell=bash disable=SC2034
# shellcheck source=gg_lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/gg_lib.sh"
# shellcheck source=ntt_offline_lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/ntt_offline_lib.sh"

# Package pins of the NTT run. ntt_upload_dars.sh checks each DAR against them with ==.
# wormhole-core-bridge 0.15.0 (Daml SDK 3.7.3): the LocalNet core DAR, the core DALF of the NTT DAR and the watcher filter.
readonly WORMHOLE_CORE_VERSION="0.15.0"
readonly WORMHOLE_CORE_PACKAGE_ID="eac4e3620b6f339bd3d0fe91729b39d434752b08e2af1c3a5b13afa04f1fff07"
# NTT_PIN_VERSION selects one entry of ntt_pinned_package_id.
readonly NTT_VERSION="${NTT_PIN_VERSION:-0.14.0}"
NTT_PACKAGE_ID="$(ntt_pinned_package_id "$NTT_VERSION")" || exit 1
readonly NTT_PACKAGE_ID
# wormhole-ntt-token 0.3.0 (CantonExamples tag token-cip0056-v0.3.0): its CoinFactory template is the canonical burn/mint factory.
readonly TOKEN_CIP0056_VERSION="0.3.0"
readonly TOKEN_CIP0056_PACKAGE_ID="8e38bd9e570cad4fa67a301a6a9b276da632ea22a4dadfd3cd22fb3fe5255a19"
readonly NTT_CANTON_DIR="${NTT_REPO_DIR:-$(cd "$REPO_ROOT/.." && pwd)/ntt}/canton"
readonly NTT_DAR="$NTT_CANTON_DIR/ntt/.daml/dist/wormhole-ntt-manager-$NTT_VERSION.dar"
# wormhole-core-genesis 0.10.0 on ntt 0.14.0, wormhole-ntt-token 0.3.0 and core 0.15.0: NTT commit NTT_PINNED_COMMIT.
# ntt_upload_dars.sh checks that this DAR carries exactly the pinned ntt package.
readonly WORMHOLE_GENESIS_VERSION="0.10.0"
readonly WORMHOLE_GENESIS_PACKAGE_ID="e31f617b616b7c9107e17ca4213966f10d1c0abec2c3f5a5282d703137ce049f"
readonly WORMHOLE_GENESIS_DAR="$NTT_CANTON_DIR/genesis/.daml/dist/wormhole-core-genesis-$WORMHOLE_GENESIS_VERSION.dar"

NTT_CUSTODY_ARTIFACTS="$LOCALNET_STATE_DIR/custody-artifacts.json"
NTT_CUSTODY_PARTY=""
if ntt_requires_custody_party "$NTT_VERSION"; then
  [[ -f "$NTT_CUSTODY_ARTIFACTS" ]] || fail "ntt $NTT_VERSION needs nttCustody: $NTT_CUSTODY_ARTIFACTS does not exist"
  NTT_CUSTODY_PARTY="$(jq -er .partyId "$NTT_CUSTODY_ARTIFACTS")"
  [[ "$NTT_CUSTODY_PARTY" == nttCustody::* ]] || fail "$NTT_CUSTODY_ARTIFACTS partyId is not an nttCustody party: $NTT_CUSTODY_PARTY"
fi

NTT_CONTRACTS="$LOCALNET_STATE_DIR/ntt-contracts.json"
NTT_KEY_DIR="$LOCALNET_STATE_DIR/ntt-keys"
# Two of the three current guardianGovernance owner keys (after gg_rotate_owner_key.sh: owner1, owner2, owner6).
read -r -a NTT_GG_SIGNING_OWNERS <<<"${NTT_GG_SIGNING_OWNERS:-owner1 owner2}"
# Current guardian set index and its devnet key indices (after gg_guardian_set_rotation.sh 0 1).
NTT_GUARDIAN_SET_INDEX="${NTT_GUARDIAN_SET_INDEX:-1}"
NTT_GUARDIAN_KEY_INDICES="${NTT_GUARDIAN_KEY_INDICES:-1}"

readonly NTT_GOVERNANCE_TEMPLATE="#wormhole-ntt-manager:Wormhole.Ntt.Governance:NttGovernance"
readonly NTT_MANAGER_TEMPLATE="#wormhole-ntt-manager:Wormhole.Ntt.Manager:NttManager"
readonly DEPOSIT_PREAPPROVAL_TEMPLATE="#wormhole-ntt-manager:Wormhole.Ntt.Deposit:DepositPreapproval"
readonly COIN_FACTORY_TEMPLATE="#wormhole-ntt-token:Token.CIP0056.CoinFactory:CoinFactory"
readonly EMPTY_EXTRA_ARGS='{"context": {"values": {}}, "meta": {"values": {}}}'

mkdir -p "$NTT_KEY_DIR"

gg_ceremony_signers_json() {
  gg_signers_json "${NTT_GG_SIGNING_OWNERS[@]}"
}

# ntt_custody_signers_json: nttCustody signatures. Its signing keys are the guardianGovernance owner keys.
ntt_custody_signers_json() {
  [[ -n "$NTT_CUSTODY_PARTY" ]] || fail "ntt_custody_signers_json: ntt $NTT_VERSION has no nttCustody party"
  gg_ceremony_signers_json | jq -e --arg party "$NTT_CUSTODY_PARTY" \
    'if length == 1 then {($party): (to_entries[0].value)} else error("expected one guardianGovernance signer entry, found \(length)") end'
}

# Wallet (validator) API, as the wallet user. validator_api_url <validator>
validator_api_url() {
  echo "http://localhost:$(validator_port_prefix "$1")903/api/validator/v0"
}

# wallet_onboard <validator> <user>: onboard the user and print its party id.
wallet_onboard() {
  curl --max-time 120 -sSf -X POST "$(validator_api_url "$1")/register" -H "@$(subject_auth_header_file "$2")" \
    -H 'Content-Type: application/json' -d '{}' | jq -er .party_id
}

wallet_tap() {
  curl --max-time 120 -sSf -X POST "$(validator_api_url "$1")/wallet/tap" -H "@$(subject_auth_header_file "$2")" \
    -H 'Content-Type: application/json' -d "$(jq -n --arg amount "$3" '{amount: $amount}')" >/dev/null
}

# wallet_create_transfer_preapproval <validator> <user>: print the TransferPreapproval contract id.
wallet_create_transfer_preapproval() {
  curl --max-time 120 -sSf -X POST "$(validator_api_url "$1")/wallet/transfer-preapproval" \
    -H "@$(subject_auth_header_file "$2")" -H 'Content-Type: application/json' -d '{}' \
    | jq -er .transfer_preapproval_contract_id
}

# request_amulet_transfer_preapproval <validator> <receiver> <submit-mode> <command-id>: print the contract id of the
# receiver's Amulet TransferPreapproval. If there is none, the receiver proposes one; the validator's wallet user
# (named as the validator, as on LocalNet) accepts it and pays the fee. The wait is bounded at
# PREAPPROVAL_WAIT_MAX_POLLS * PREAPPROVAL_WAIT_POLL_SECONDS.
#   submit-mode local:       the receiver is a local party of <validator>.
#   submit-mode ntt-custody: the receiver is nttCustody; the guardianGovernance owner keys sign (submit_guardian_ceremony).
request_amulet_transfer_preapproval() {
  local validator_name="$1" receiver="$2" submit_mode="$3" command_id="$4" receiver_only provider_party proposal poll preapprovals
  case "$submit_mode" in
    local | ntt-custody) ;;
    *) fail "request_amulet_transfer_preapproval: submit mode is local or ntt-custody, not '$submit_mode'" ;;
  esac
  check_party_id receiver "$receiver" || fail "request_amulet_transfer_preapproval: bad receiver"
  receiver_only="$(jq -n --arg party "$receiver" '[$party]')"
  preapprovals="$(active_contracts "$validator_name" "$receiver" ":Splice.AmuletRules:TransferPreapproval" | amulet_preapprovals_of_receiver "$receiver")"
  if [[ "$(jq length <<<"$preapprovals")" -eq 0 ]]; then
    provider_party="$(curl_bounded -sSf "$(validator_api_url "$validator_name")/validator-user" \
      -H "@$(subject_auth_header_file "$validator_name")" | jq -er .party_id)"
    wallet_tap "$validator_name" "$validator_name" "10.0"
    proposal="$(create_command "$TRANSFER_PREAPPROVAL_PROPOSAL_TEMPLATE" \
      "$(transfer_preapproval_proposal_arguments "$receiver" "$provider_party" "$(dso_party)")")" \
      || fail "request_amulet_transfer_preapproval: bad proposal arguments"
    if [[ "$submit_mode" == local ]]; then
      submit_local "$validator_name" "$command_id" "$receiver_only" "$proposal" > /dev/null
    else
      submit_guardian_ceremony "$command_id" "$receiver_only" "$proposal" "$(ntt_custody_signers_json)" > /dev/null
    fi
    echo "TransferPreapprovalProposal for $receiver, provider $provider_party" >&2
    for (( poll = 1; poll <= PREAPPROVAL_WAIT_MAX_POLLS; poll++ )); do
      preapprovals="$(active_contracts "$validator_name" "$receiver" ":Splice.AmuletRules:TransferPreapproval" | amulet_preapprovals_of_receiver "$receiver")"
      [[ "$(jq length <<<"$preapprovals")" -eq 0 ]] || break
      sleep "$PREAPPROVAL_WAIT_POLL_SECONDS"
    done
  fi
  [[ "$(jq length <<<"$preapprovals")" -eq 1 ]] \
    || fail "expected one Amulet TransferPreapproval of $receiver, found $(jq length <<<"$preapprovals")"
  jq -er '.[0].contractId' <<<"$preapprovals"
}

# check_party_is_not_a_wallet_user <validator> <party>: fails if a WalletAppInstall of that end user exists there.
check_party_is_not_a_wallet_user() {
  local installs
  installs="$(active_contracts "$1" "$2" ":Splice.Wallet.Install:WalletAppInstall" | wallet_installs_of_party "$2")"
  [[ "$(jq length <<<"$installs")" -eq 0 ]] || fail "$2 is a wallet user on $1 ($(jq length <<<"$installs") WalletAppInstall)"
}

# wallet_install_count_of_party <validator> <party>: the number of WalletAppInstall contracts of that end user there.
wallet_install_count_of_party() {
  active_contracts "$1" "$2" ":Splice.Wallet.Install:WalletAppInstall" | wallet_installs_of_party "$2" | jq length
}

# amulet_transfer_factory <sender> <receiver> <amount> <input-holding-cids-json>: the registry's factory,
# transfer kind and choice context for an Amulet transfer.
amulet_transfer_factory() {
  local dso
  dso="$(dso_party)"
  curl --max-time 120 -sSf -X POST -H "$SCAN_HOST_HEADER" -H 'Content-Type: application/json' \
    "$SCAN_URL/registry/transfer-instruction/v1/transfer-factory" \
    -d "$(jq -n --arg dso "$dso" --arg sender "$1" --arg receiver "$2" --arg amount "$3" --argjson inputs "$4" '{
      choiceArguments: {expectedAdmin: $dso,
        transfer: {sender: $sender, receiver: $receiver, amount: $amount, instrumentId: {admin: $dso, id: "Amulet"},
                   requestedAt: (now - 60 | todate), executeBefore: (now + 3600 | todate), inputHoldingCids: $inputs, meta: {values: {}}},
        extraArgs: {context: {values: {}}, meta: {values: {}}}},
      excludeDebugFields: true}')"
}

# amulet_holdings_with_round <validator> <party>: [{contractId, amount, createdRound}] of the party's unlocked Amulets.
amulet_holdings_with_round() {
  active_contracts "$1" "$2" ":Splice.Amulet:Amulet" \
    | jq -c --arg owner "$2" '[.[] | select(.createArgument.owner == $owner)
        | {contractId, amount: .createArgument.amount.initialAmount, createdRound: (.createArgument.amount.createdAt.number | tonumber)}]'
}

# latest_open_round: the highest open mining round number that Scan reports.
latest_open_round() {
  curl --max-time 120 -sSf -X POST -H "$SCAN_HOST_HEADER" -H 'Content-Type: application/json' \
    "$SCAN_URL/api/scan/v0/open-and-issuing-mining-rounds" \
    -d '{"cached_open_mining_round_contract_ids": [], "cached_issuing_round_contract_ids": []}' \
    | jq -er '[.open_mining_rounds[].contract.payload.round.number | tonumber] | max'
}

# covering_guardian_governance_replay_node <namespace> <digest-hex>: the active GuardianGovernanceReplayNode of
# guardianGovernance in that namespace that covers the digest.
covering_guardian_governance_replay_node() {
  covering_guardian_governance_replay_node_id \
    "$(active_contracts "$SUBMITTING_VALIDATOR" "$GG_PARTY" "$GUARDIAN_GOVERNANCE_REPLAY_NODE_TEMPLATE_SUFFIX")" \
    "$GG_PARTY" "$1" "$2"
}

# claimed_roots_node_covering <consumer> <namespace>: the gg claimed-roots GuardianGovernanceReplayNode that covers
# claimedRootDigest of the pair. ClaimReplayRoot and RegisterManager take it as claimedRootsNodeCid.
claimed_roots_node_covering() {
  covering_guardian_governance_replay_node "$CLAIMED_ROOTS_NAMESPACE" \
    "$(generate_vaa -kind claimed-root-digest -consumer-party "$1" -namespace "$2" | jq -er .digestHex)"
}

# ntt_namespace_for <BurnMint|LockUnlock> <instrument-json> [<admin> <manager-id>]: Wormhole.Ntt.Manager.nttDeploymentNamespaceFor.
# BurnMint takes the instrument only; LockUnlock also takes the registering admin and the NttGovernance nextId.
ntt_namespace_for() {
  local token_config="$1" instrument_json="$2"
  local namespace_flags=(-namespace-token-config "$token_config" -namespace-instrument-admin "$(jq -er .admin <<<"$instrument_json")"
    -namespace-instrument-id "$(jq -er .id <<<"$instrument_json")")
  case "$token_config" in
    BurnMint) (($# == 2)) || fail "ntt_namespace_for BurnMint takes only the instrument" ;;
    LockUnlock)
      (($# == 4)) || fail "ntt_namespace_for LockUnlock needs the admin and the manager id"
      namespace_flags+=(-namespace-admin-party "$3" -namespace-manager-id "$4")
      ;;
    *) fail "ntt_namespace_for: token config $token_config is not BurnMint or LockUnlock" ;;
  esac
  generate_vaa -kind ntt-namespace "${namespace_flags[@]}" | jq -er .namespace
}

# registration_claimed_roots_node <BurnMint|LockUnlock> <instrument-json> <admin>: the claimed-roots node that covers
# the replay root of the next registration on the current NttGovernance root.
registration_claimed_roots_node() {
  case "$1" in
    BurnMint) claimed_roots_node_covering "$GG_PARTY" "$(ntt_namespace_for BurnMint "$2")" ;;
    LockUnlock) claimed_roots_node_covering "$GG_PARTY" "$(ntt_namespace_for LockUnlock "$2" "$3" "$(ntt_governance_next_id)")" ;;
    *) fail "registration_claimed_roots_node: token config $1 is not BurnMint or LockUnlock" ;;
  esac
}

# ntt_governance_next_id: the nextId of the NttGovernance root of guardianGovernance.
ntt_governance_next_id() {
  active_contracts "$SUBMITTING_VALIDATOR" "$GG_PARTY" ":Wormhole.Ntt.Governance:NttGovernance" \
    | jq -er --arg gg "$GG_PARTY" '[.[] | select(.createArgument.guardianGovernance == $gg)]
        | if length == 1 then .[0].createArgument.nextId else error("expected one NttGovernance, found \(length)") end'
}

# ntt_transfer_vaa <ntt-transfer flags...>: a VAA from the current guardian set.
ntt_transfer_vaa() {
  generate_vaa -kind ntt-transfer -signing-set-index "$NTT_GUARDIAN_SET_INDEX" \
    -signing-key-indices "$NTT_GUARDIAN_KEY_INDICES" "$@"
}

# allocate_external_party <validator> <party-hint> <key-file-prefix>: print {partyId, fingerprint, keyFile}.
allocate_external_party() {
  node "$LOCALNET_SCRIPT_DIR/allocate_external_party.js" "$(json_api_url "$1")" "$gg_work_dir/script.jwt" \
    "$LOGICAL_SYNCHRONIZER_ID" "$2" "$3"
}

# current_emitter <emitter-id>: the active Emitter of guardianGovernance with that id, as created event JSON.
current_emitter() {
  active_contracts "$SUBMITTING_VALIDATOR" "$GG_PARTY" ":Wormhole.Core.State:Emitter" \
    | jq -ec --arg gg "$GG_PARTY" --arg id "$1" '[.[] | select(.createArgument.owner == $gg and .createArgument.emitterId == $id)]
        | if length == 1 then .[0] else error("expected one active emitter \($id), found \(length)") end'
}

# current_ntt_manager <manager-address-hex>: the active NttManager of guardianGovernance with that address, as created
# event JSON.
current_ntt_manager() {
  active_contracts "$SUBMITTING_VALIDATOR" "$GG_PARTY" ":Wormhole.Ntt.Manager:NttManager" \
    | jq -ec --arg gg "$GG_PARTY" --arg address "$1" '[.[] | select(.createArgument.guardianGovernance == $gg
          and .createArgument.managerAddress.value == $address)]
        | if length == 1 then .[0] else error("expected one active NttManager \($address), found \(length)") end'
}

# current_locked_ledger <manager-address-hex>: the active LockedLedger of that manager, as created event JSON.
current_locked_ledger() {
  active_contracts "$SUBMITTING_VALIDATOR" "$GG_PARTY" ":Wormhole.Ntt.Ledger:LockedLedger" \
    | jq -ec --arg gg "$GG_PARTY" --arg address "$1" '[.[] | select(.createArgument.guardianGovernance == $gg
          and .createArgument.managerAddress.value == $address)]
        | if length == 1 then .[0] else error("expected one active LockedLedger \($address), found \(length)") end'
}

# ntt_manager_governance_vaa <kind> <sequence> <manager-address-hex> <config-epoch> [<kind flags>...]: a governance VAA of
# the current guardian set for kind ntt-accept-admin, ntt-set-paused or ntt-propose-admin.
ntt_manager_governance_vaa() {
  local kind="$1" sequence="$2" manager_address="$3" config_epoch="$4"
  shift 4
  generate_vaa -kind "$kind" -signing-set-index "$NTT_GUARDIAN_SET_INDEX" -signing-key-indices "$NTT_GUARDIAN_KEY_INDICES" \
    -sequence "$sequence" -manager-address "$manager_address" -config-epoch "$config_epoch" "$@"
}

# check_message_fee_is_zero: the NTT scripts publish with feeAllocation None.
check_message_fee_is_zero() {
  local message_fee
  message_fee="$(active_contracts "$SUBMITTING_VALIDATOR" "$GG_PARTY" :Wormhole.Core.State:CoreState \
    | jq -er --arg gg "$GG_PARTY" '[.[] | select(.createArgument.guardianGovernance == $gg)]
        | if length == 1 then .[0].createArgument.messageFee else error("expected one CoreState, found \(length)") end')" || return 1
  [[ "$message_fee" == "0" ]] || { echo "the message fee is $message_fee, expected 0" >&2; return 1; }
}

current_ntt_governance() {
  active_contracts "$SUBMITTING_VALIDATOR" "$GG_PARTY" ":Wormhole.Ntt.Governance:NttGovernance" \
    | jq -er --arg gg "$GG_PARTY" '[.[] | select(.createArgument.guardianGovernance == $gg)]
        | if length == 1 then .[0].contractId else error("expected one NttGovernance, found \(length)") end'
}

current_emitter_registry() {
  core_contract_id emitterRegistry
}


readonly DISCLOSURE_SERVICE_CONTAINER_UID=65532
# restrict_secret_to_service_user <file>: mode 0600. The disclosure service refuses a secret that other users can read.
# Docker Desktop maps a bind mount to the container user; on Linux the file must belong to the distroless nonroot user.
restrict_secret_to_service_user() {
  chmod 600 "$1"
  if [[ "$(uname -s)" == Linux ]]; then
    chown "$DISCLOSURE_SERVICE_CONTAINER_UID:$DISCLOSURE_SERVICE_CONTAINER_UID" "$1" \
      || fail "cannot give $1 to uid $DISCLOSURE_SERVICE_CONTAINER_UID; run the script as root"
  fi
}
