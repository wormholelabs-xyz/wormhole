#!/usr/bin/env bash
# Bootstrap `guardianGovernance` as an external party of a decentralized namespace (default 2-of-3 guardian keys)
# with the guardian_governance.canton console script against a running participant.
#
# GG_GENERATE_TEST_KEYS:
#   1 (default)  Local test: generate three ML-DSA-65 keypairs with guardian_key_tool.js as the owners. Not a custody model.
#   0            Caller supplies GG_OWNER_PUBKEY_1/2/3 (DER ML-DSA-65 public keys from guardian custody) and
#                GG_OWNER_SIGN_ARGV_1/2/3 (signer command per owner, JSON array; hex hash as last argument,
#                hex signature on stdout).
#
# The console is the Canton jar of canton/localnet/env.sh (CANTON_CONSOLE_JAR, Canton 3.7.7 or later): the dpm SDK
# 3.7.3 console cannot verify ML-DSA-65 signatures. GG_CANTON_JAR replaces it.
set -euo pipefail

HOST="${CANTON_HOST:-localhost}"
PORT="${CANTON_LEDGER_API_PORT:-6865}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../localnet/env.sh
source "${SCRIPT_DIR}/../localnet/env.sh"
CANTON_JAR="${GG_CANTON_JAR:-${CANTON_CONSOLE_JAR}}"
if [ ! -f "${CANTON_JAR}" ]; then
  echo "[guardian-governance] missing ${CANTON_JAR}; run canton/localnet/console_jar_from_image.sh or set GG_CANTON_JAR" >&2
  exit 1
fi

GENERATE_TEST_KEYS="${GG_GENERATE_TEST_KEYS:-1}"
KEY_DIR="${GG_KEY_DIR:-/tmp/guardian-governance-keys}"
export GG_ARTIFACTS_FILE="${GG_ARTIFACTS_FILE:-/tmp/guardian-governance-artifacts.json}"
export GG_THRESHOLD="${GG_THRESHOLD:-2}"
export GG_PARTY_NAME="${GG_PARTY_NAME:-guardianGovernance}"
# guardianGovernance gets feeCustody (the CoreState fee recipient) and nttCustody (the NTT reserve custodian) in the
# same namespace; AcceptGenesis needs both. Set a name empty to skip that party.
if [ "${GG_PARTY_NAME}" = "guardianGovernance" ]; then
  export GG_FEE_CUSTODY_PARTY_NAME="${GG_FEE_CUSTODY_PARTY_NAME-feeCustody}"
  export GG_NTT_CUSTODY_PARTY_NAME="${GG_NTT_CUSTODY_PARTY_NAME-nttCustody}"
else
  export GG_FEE_CUSTODY_PARTY_NAME="${GG_FEE_CUSTODY_PARTY_NAME:-}"
  export GG_NTT_CUSTODY_PARTY_NAME="${GG_NTT_CUSTODY_PARTY_NAME:-}"
fi

"${SCRIPT_DIR}/wait_for_ledger.sh" "${HOST}" "${PORT}"

if [ "${GENERATE_TEST_KEYS}" = "1" ]; then
  echo "[guardian-governance] GG_GENERATE_TEST_KEYS=1: generating three local test owner keys in ${KEY_DIR}"
  echo "[guardian-governance] (production must set GG_GENERATE_TEST_KEYS=0 and supply real custody-backed keys/signers -- see this script's header)"
  mkdir -p "${KEY_DIR}"
  for i in 1 2 3; do
    node "${SCRIPT_DIR}/guardian_key_tool.js" generate "${KEY_DIR}/owner${i}" >/dev/null
  done
  export GG_OWNER_PUBKEY_1="${KEY_DIR}/owner1.pub"
  export GG_OWNER_PUBKEY_2="${KEY_DIR}/owner2.pub"
  export GG_OWNER_PUBKEY_3="${KEY_DIR}/owner3.pub"
  for i in 1 2 3; do
    export "GG_OWNER_SIGN_ARGV_${i}=$(jq -cn --arg tool "${SCRIPT_DIR}/guardian_key_tool.js" \
      --arg key "${KEY_DIR}/owner${i}.key" '["node", $tool, "sign", $key]')"
  done
else
  : "${GG_OWNER_PUBKEY_1:?GG_OWNER_PUBKEY_1 is required when GG_GENERATE_TEST_KEYS=0}"
  : "${GG_OWNER_PUBKEY_2:?GG_OWNER_PUBKEY_2 is required when GG_GENERATE_TEST_KEYS=0}"
  : "${GG_OWNER_PUBKEY_3:?GG_OWNER_PUBKEY_3 is required when GG_GENERATE_TEST_KEYS=0}"
  : "${GG_OWNER_SIGN_ARGV_1:?GG_OWNER_SIGN_ARGV_1 is required when GG_GENERATE_TEST_KEYS=0}"
  : "${GG_OWNER_SIGN_ARGV_2:?GG_OWNER_SIGN_ARGV_2 is required when GG_GENERATE_TEST_KEYS=0}"
  : "${GG_OWNER_SIGN_ARGV_3:?GG_OWNER_SIGN_ARGV_3 is required when GG_GENERATE_TEST_KEYS=0}"
fi

CONSOLE_CONFIG_ARGS=()
if [ -n "${GG_CANTON_CONSOLE_CONFIG:-}" ]; then
  # Overrides the console config of the localhost sandbox.
  CONSOLE_CONFIG_ARGS=(-c "${GG_CANTON_CONSOLE_CONFIG}")
fi

echo "[guardian-governance] running guardian_governance.canton"
# SECURITY: -XX:-UseBASE64Intrinsics is the CVE-2026-114938 stopgap of canton/localnet/canton_console.sh.
java -XX:-UseBASE64Intrinsics -jar "${CANTON_JAR}" sandbox-console --no-tty "${CONSOLE_CONFIG_ARGS[@]}" \
  --bootstrap "${SCRIPT_DIR}/guardian_governance.canton" < /dev/null

echo "[guardian-governance] artifacts:"
cat "${GG_ARTIFACTS_FILE}"
