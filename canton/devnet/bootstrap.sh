#!/usr/bin/env bash
# Bootstrap the core bridge on the Canton sandbox: allocate guardianGovernance and create the CoreState
# (devnet guardian) with the Test.TestCore:setup Daml Script.
set -euo pipefail

# Localhost: the `canton` Service has no endpoint until the pod is Ready, which waits for this script (/canton/success).
LEDGER_API_HOST="${CANTON_HOST:-localhost}"
LEDGER_API_PORT="${CANTON_LEDGER_API_PORT:-6865}"
# The test DAR packs core's DALFs, so --upload-dar vets the core package too.
CORE_TEST_DAR_PATH=/canton/wormhole-core-bridge-test.dar
SETUP_RESULT_FILE=/canton/setup-result.json

/canton/devnet/wait_for_ledger.sh "${LEDGER_API_HOST}" "${LEDGER_API_PORT}"

echo "[canton] running Test.TestCore:setup"
# --upload-dar uploads and vets before the run; a bare upload races vetting (PACKAGE_SELECTION_FAILED on Canton 3.x).
dpm script \
  --dar "${CORE_TEST_DAR_PATH}" \
  --upload-dar yes \
  --script-name Test.TestCore:setup \
  --ledger-host "${LEDGER_API_HOST}" \
  --ledger-port "${LEDGER_API_PORT}" \
  --output-file "${SETUP_RESULT_FILE}"

# Result: {"_1": <GuardianGovernance>, "_2": <ContractId>}. The party id is the only quoted value with "::".
GOVERNANCE_PARTY="$(grep -oE '"[^"]*::[^"]*"' "${SETUP_RESULT_FILE}" | sed -n '1p' | tr -d '"')"
echo "[canton] setup complete; guardianGovernance party (--cantonReadAsParty): ${GOVERNANCE_PARTY}"

touch /canton/success
echo "[canton] bootstrap done; sleeping"
exec sleep infinity
