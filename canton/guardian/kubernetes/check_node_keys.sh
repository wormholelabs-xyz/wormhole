#!/usr/bin/env bash
# Checks that each signing key of the participant is an ML-DSA-65 key in the KMS, and that the KMS signs with the root key.
set -euo pipefail
# shellcheck source=../lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"
load_config
run_console 600 node-keys "$GUARDIAN_SCRIPT_DIR/kubernetes/check_node_keys.canton"
