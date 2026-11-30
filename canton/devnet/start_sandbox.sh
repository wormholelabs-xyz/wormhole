#!/usr/bin/env bash
# Start a Canton sandbox with the Ledger API v2 (gRPC) on :6865 for the Tilt `canton` component.
# bootstrap.sh uploads and vets the DAR.
# Run from a directory without `*.canton` or daml.yaml: `dpm sandbox` auto-loads a bootstrap script from its working dir.
set -euo pipefail

cd /tmp

# 0.0.0.0: the guardian pod reaches the Ledger API through the k8s service.
echo "[canton] starting dpm sandbox (Ledger API gRPC on :6865)"
exec dpm sandbox --no-tty \
  -C canton.participants.sandbox.ledger-api.address=0.0.0.0
