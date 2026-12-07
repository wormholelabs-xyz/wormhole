#!/usr/bin/env bash
# Start anvil (Wormhole chain 2) on 127.0.0.1:8545 and deploy the Wormhole core with guardian set 0 = devnet key 0.
# Builds ethereum/ with forge-std and the pinned OpenZeppelin commit from the submodules of an NTT checkout.
# Usage: NTT_EVM_DIR=<NTT checkout>/evm evm_core_devnet.sh
# Output: the core address on stdout and in $LOCALNET_STATE_DIR/guardian-network/eth-core-contract.
set -euo pipefail
LOCALNET_SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=env.sh
source "$LOCALNET_SCRIPT_DIR/env.sh"

readonly ANVIL_MNEMONIC="myth like bonus scare over problem client lizard pioneer submit female collect"
readonly ANVIL_RPC="http://127.0.0.1:8545"
readonly ANVIL_EVM_CHAIN_ID=1337
# Anvil account 0 of ANVIL_MNEMONIC.
readonly EVM_DEPLOYER_KEY="0x4f3edf983ac636a65a842ce7c78d9aa706d3b113bce9c46f30d7d21715b23b1d"
readonly DEVNET_GUARDIAN_0_ADDRESS="0xbeFA429d57cD18b7F8A4d91A2da9AB4AF05d0FBe"
readonly WORMHOLE_CHAIN_ID=2
readonly GOVERNANCE_CHAIN_ID=1
readonly GOVERNANCE_CONTRACT="0x0000000000000000000000000000000000000000000000000000000000000004"
# ethereum/Makefile pins this OpenZeppelin commit (v4.8.1).
readonly OPENZEPPELIN_COMMIT="0457042d93d9dfd760dbaa06a4d2f1216fdbe297"
readonly ANVIL_READY_SECONDS=30
readonly GUARDIAN_NETWORK_DIR="$LOCALNET_STATE_DIR/guardian-network"

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

: "${NTT_EVM_DIR:?set NTT_EVM_DIR to the evm directory of an NTT checkout with its submodules}"
openzeppelin_commit="$(git -C "$NTT_EVM_DIR/lib/openzeppelin-contracts" rev-parse HEAD)"
[[ "$openzeppelin_commit" == "$OPENZEPPELIN_COMMIT" ]] \
  || fail "OpenZeppelin in $NTT_EVM_DIR is $openzeppelin_commit, ethereum/Makefile pins $OPENZEPPELIN_COMMIT"
[[ -f "$NTT_EVM_DIR/lib/forge-std/src/Script.sol" ]] || fail "$NTT_EVM_DIR/lib/forge-std is empty"

if ! cast chain-id --rpc-url "$ANVIL_RPC" >/dev/null 2>&1; then
  mkdir -p "$GUARDIAN_NETWORK_DIR"
  nohup anvil --silent --mnemonic "$ANVIL_MNEMONIC" --block-time 1 --host 127.0.0.1 --port 8545 --accounts 16 \
    --chain-id "$ANVIL_EVM_CHAIN_ID" > "$GUARDIAN_NETWORK_DIR/anvil.log" 2>&1 &
  deadline=$((SECONDS + ANVIL_READY_SECONDS))
  until cast chain-id --rpc-url "$ANVIL_RPC" >/dev/null 2>&1; do
    ((SECONDS < deadline)) || fail "anvil not ready after ${ANVIL_READY_SECONDS}s"
    sleep 1
  done
fi
[[ "$(cast chain-id --rpc-url "$ANVIL_RPC")" == "$ANVIL_EVM_CHAIN_ID" ]] || fail "the chain on $ANVIL_RPC is not $ANVIL_EVM_CHAIN_ID"

cd "$REPO_ROOT/ethereum"
{ git check-ignore -q lib/forge-std && git check-ignore -q node_modules; } || fail "lib/forge-std or node_modules is not git-ignored in ethereum/"
ln -sfn "$NTT_EVM_DIR/lib/forge-std" lib/forge-std
mkdir -p node_modules/@openzeppelin
ln -sfn "$NTT_EVM_DIR/lib/openzeppelin-contracts/contracts" node_modules/@openzeppelin/contracts
forge build --skip test --contracts contracts >/dev/null
forge script ./forge-scripts/DeployCore.s.sol:DeployCore --sig "run(address[],uint16,uint16,bytes32,uint256)" \
  "[$DEVNET_GUARDIAN_0_ADDRESS]" "$WORMHOLE_CHAIN_ID" "$GOVERNANCE_CHAIN_ID" "$GOVERNANCE_CONTRACT" "$ANVIL_EVM_CHAIN_ID" \
  --rpc-url "$ANVIL_RPC" --private-key "$EVM_DEPLOYER_KEY" --broadcast >/dev/null
core_contract="$(jq -er '.returns.deployedAddress.value' "broadcast/DeployCore.s.sol/$ANVIL_EVM_CHAIN_ID/run-latest.json")"
[[ "$(cast call --rpc-url "$ANVIL_RPC" "$core_contract" "getCurrentGuardianSetIndex()(uint32)")" == 0 ]] \
  || fail "the new core is not at guardian set 0"
[[ "$(cast call --rpc-url "$ANVIL_RPC" "$core_contract" "chainId()(uint16)")" == "$WORMHOLE_CHAIN_ID" ]] \
  || fail "the new core is not on Wormhole chain $WORMHOLE_CHAIN_ID"
mkdir -p "$GUARDIAN_NETWORK_DIR"
echo "$core_contract" > "$GUARDIAN_NETWORK_DIR/eth-core-contract"
echo "$core_contract"
