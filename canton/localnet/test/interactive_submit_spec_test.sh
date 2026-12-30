#!/usr/bin/env bash
# Table test of signingAlgorithmSpecForKey in interactive_submit.js: the Ledger API signing algorithm of each signer key.
# Owner keys are ML-DSA-65. The NTT admin parties are Ed25519. Every other key type is refused.
# Needs Node.js with ML-DSA in its crypto module (Node 24.7 or later).
# Usage: canton/localnet/test/interactive_submit_spec_test.sh
set -euo pipefail
LOCALNET_TEST_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly LOCALNET_TEST_DIR

node - "$LOCALNET_TEST_DIR/../interactive_submit.js" <<'NODE'
'use strict';
const crypto = require('crypto');
const { signingAlgorithmSpecForKey } = require(process.argv[2]);
const privateKeyOf = (keyType, options) => crypto.generateKeyPairSync(keyType, options).privateKey;
// Columns: case, private key, expected spec or expected error text.
const cases = [
  ['ed25519 maps to ED25519', privateKeyOf('ed25519'), { spec: 'SIGNING_ALGORITHM_SPEC_ED25519' }],
  ['ml-dsa-65 maps to ML_DSA_65', privateKeyOf('ml-dsa-65'), { spec: 'SIGNING_ALGORITHM_SPEC_ML_DSA_65' }],
  ['ml-dsa-44 is refused', privateKeyOf('ml-dsa-44'), { error: 'no Ledger API signing algorithm for key type ml-dsa-44' }],
  ['ml-dsa-87 is refused', privateKeyOf('ml-dsa-87'), { error: 'no Ledger API signing algorithm for key type ml-dsa-87' }],
  ['ec is refused', privateKeyOf('ec', { namedCurve: 'P-256' }), { error: 'no Ledger API signing algorithm for key type ec' }],
  ['x25519 is refused', privateKeyOf('x25519'), { error: 'no Ledger API signing algorithm for key type x25519' }],
];
let failureCount = 0;
for (const [caseName, privateKey, expected] of cases) {
  let outcome;
  try {
    outcome = { spec: signingAlgorithmSpecForKey(privateKey) };
  } catch (error) {
    outcome = { error: error.message };
  }
  const passed = expected.spec !== undefined
    ? outcome.spec === expected.spec
    : outcome.error !== undefined && outcome.error.includes(expected.error);
  if (passed) {
    console.log(`ok: ${caseName}`);
  } else {
    console.error(`FAIL: ${caseName}: got ${JSON.stringify(outcome)}, expected ${JSON.stringify(expected)}`);
    failureCount += 1;
  }
}
console.log(`${cases.length} cases, ${failureCount} failed`);
process.exit(failureCount === 0 ? 0 : 1);
NODE
