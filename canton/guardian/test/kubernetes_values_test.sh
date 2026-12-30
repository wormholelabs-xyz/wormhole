#!/usr/bin/env bash
# Renders the pinned Splice charts with the fixed guardian settings and checks the result. Needs no cluster.
# Usage: canton/guardian/test/kubernetes_values_test.sh <directory with the two chart files>
set -uo pipefail
KUBERNETES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../kubernetes" && pwd)"
readonly KUBERNETES_DIR
readonly SPLICE_VERSION=0.11.0
CHART_DIR="$(cd "${1:?usage: $0 <directory with the two chart files>}" && pwd)"
readonly CHART_DIR
HELM="${HELM:-helm}"
RENDER_DIR="$(mktemp -d)"
readonly RENDER_DIR
trap 'rm -rf "$RENDER_DIR"' EXIT
failures=0

pass() { echo "PASS $1"; }
fail() { echo "FAIL $1"; failures=$((failures + 1)); }

# render <participant|validator> <output name> [helm arguments]
render() {
  local chart="$1" output="$RENDER_DIR/$2.yaml"
  shift 2
  "$HELM" template "$chart" "$CHART_DIR/splice-$chart-$SPLICE_VERSION.tgz" --namespace canton \
    -f "$KUBERNETES_DIR/$chart.yaml" -f "$KUBERNETES_DIR/$chart.guardian.example.yaml" "$@" > "$output" 2> "$output.error" ||
    { fail "render $chart: $(head -c 600 "$output.error")"; return 1; }
}

expect_text() { if tr -s ' \n' ' ' < "$RENDER_DIR/$1.yaml" | grep -qF -- "$3"; then pass "$2"; else fail "$2: '$3' is missing"; fi; }
expect_no_text() { if grep -qiF -- "$3" "$RENDER_DIR/$1.yaml"; then fail "$2: found '$3'"; else pass "$2"; fi; }

if (cd "$CHART_DIR" && shasum -a 256 -c "$KUBERNETES_DIR/charts/$SPLICE_VERSION.sha256" > /dev/null 2>&1); then
  pass "the chart files have the pinned checksums"
else
  fail "the chart files do not have the pinned checksums"
fi

if render participant participant; then
  expect_text participant "the keys are in the KMS" "provider = kms"
  expect_text participant "the KMS is AWS KMS" 'type = aws'
  expect_text participant "new signing keys are ML-DSA-65" "keys.default = ml-dsa-65"
  expect_text participant "signatures are ML-DSA-65" "algorithms.default = ml-dsa-65"
  expect_text participant "session signing keys are off" "session-signing-keys.enabled = false"
  expect_text participant "the participant has its own service account" "serviceAccountName: canton-participant"
  expect_text participant "the admin API checks logins" "SPLICE_PARTICIPANT_ADMIN_API_JWKS_URL"
  expect_text participant "the image has a digest" "canton-participant:$SPLICE_VERSION@sha256:"
  expect_no_text participant "private keys cannot be downloaded" "enable-key-download = yes"
  expect_no_text participant "no login check is off" "auth-services=["
  expect_no_text participant "no AWS access key is set" "AWS_SECRET_ACCESS_KEY"
fi

if render validator validator; then
  expect_text validator "the validator app has a different service account" "serviceAccountName: canton-validator"
  expect_text validator "the onboarding secret comes from a Kubernetes secret" "name: splice-app-validator-onboarding-validator"
  expect_text validator "the image has a digest" "validator-app:$SPLICE_VERSION@sha256:"
  expect_no_text validator "the wallet page is off" "name: wallet-web-ui"
  expect_no_text validator "the name service page is off" "name: ans-web-ui"
  expect_no_text validator "the GKE storage class is not used" "standard-rwo"
  expect_no_text validator "no login check is off" "disable-auth"
fi

for chart in participant validator; do
  [[ -s "$RENDER_DIR/$chart.yaml" ]] || continue
  expect_no_text "$chart" "$chart: nothing is open to the internet" "kind: Ingress"
  expect_no_text "$chart" "$chart: no load balancer" "type: LoadBalancer"
done
identifier() { grep -A1 "name: $2" "$RENDER_DIR/$1.yaml" 2> /dev/null | sed -n 's/.*value: *//p' | tr -d '"'; }
participant_identifier="$(identifier participant CANTON_PARTICIPANT_IDENTIFIER)"
validator_identifier="$(identifier validator SPLICE_APP_VALIDATOR_PARTICIPANT_IDENTIFIER)"
if [[ -n "$participant_identifier" && "$participant_identifier" == "$validator_identifier" ]]; then
  pass "both charts use the same node name"
else
  fail "the node names are different: '$participant_identifier' and '$validator_identifier'"
fi

[[ "$failures" -eq 0 ]] || { echo "$failures checks failed"; exit 1; }
echo "all checks passed"
