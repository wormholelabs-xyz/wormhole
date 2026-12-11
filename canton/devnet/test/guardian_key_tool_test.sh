#!/usr/bin/env bash
# Table test of guardian_key_tool.js: ML-DSA-65 (FIPS 204, pure, empty context) owner keys and signatures.
# Needs Node.js with ML-DSA in its crypto module (Node 24.7 or later). An older Node fails this test.
# Usage: canton/devnet/test/guardian_key_tool_test.sh
set -uo pipefail
DEVNET_TEST_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly DEVNET_TEST_DIR
readonly KEY_TOOL="$DEVNET_TEST_DIR/../guardian_key_tool.js"
# DER of AlgorithmIdentifier { id-ml-dsa-65 (2.16.840.1.101.3.4.3.18) } in a SubjectPublicKeyInfo.
readonly ML_DSA_65_SPKI_PREFIX_HEX="308207b2300b0609608648016503040312038207a100"
readonly ML_DSA_65_SPKI_BYTES=1974
readonly ML_DSA_65_SIGNATURE_HEX_CHARACTERS=6618
readonly HASH_HEX="1220$(printf 'ab%.0s' $(seq 1 32))"

work_dir="$(mktemp -d)"
trap 'rm -rf "$work_dir"' EXIT
failure_count=0
pass() { echo "ok: $1"; }
fail() { echo "FAIL: $1" >&2; failure_count=$((failure_count + 1)); }

# verify_signature <public-key-file> <hash-hex> <signature-hex>: exit 0 when the signature verifies.
verify_signature() {
  node -e '
    const crypto = require("crypto");
    const fs = require("fs");
    const [publicKeyFile, hashHex, signatureHex] = process.argv.slice(1);
    const publicKey = crypto.createPublicKey({ key: fs.readFileSync(publicKeyFile), format: "der", type: "spki" });
    process.exit(crypto.verify(null, Buffer.from(hashHex, "hex"), publicKey, Buffer.from(signatureHex, "hex")) ? 0 : 1);
  ' "$@"
}

if node -e 'require("crypto").generateKeyPairSync("ml-dsa-65")' 2> /dev/null; then
  pass "node $(node --version) has ML-DSA-65"
else
  fail "node $(node --version) has no ML-DSA-65; install Node 24.7 or later"
  exit 1
fi

node "$KEY_TOOL" generate "$work_dir/owner" > /dev/null || fail "generate exited non-zero"
public_key_bytes="$(wc -c < "$work_dir/owner.pub" | tr -d ' ')"
if [[ "$public_key_bytes" == "$ML_DSA_65_SPKI_BYTES" ]]; then
  pass "generate writes a $ML_DSA_65_SPKI_BYTES-byte SPKI"
else
  fail "generate wrote a $public_key_bytes-byte SPKI, expected $ML_DSA_65_SPKI_BYTES"
fi
public_key_prefix_hex="$(head -c 22 "$work_dir/owner.pub" | od -An -v -tx1 | tr -d ' \n')"
if [[ "$public_key_prefix_hex" == "$ML_DSA_65_SPKI_PREFIX_HEX" ]]; then
  pass "the SPKI has the ML-DSA-65 OID"
else
  fail "the SPKI starts with $public_key_prefix_hex, expected $ML_DSA_65_SPKI_PREFIX_HEX"
fi
if [[ "$(stat -f %Lp "$work_dir/owner.key" 2> /dev/null || stat -c %a "$work_dir/owner.key")" == 600 ]]; then
  pass "the private key file has mode 0600"
else
  fail "the private key file does not have mode 0600"
fi

first_signature="$(node "$KEY_TOOL" sign "$work_dir/owner.key" "$HASH_HEX")" || fail "sign exited non-zero"
second_signature="$(node "$KEY_TOOL" sign "$work_dir/owner.key" "$HASH_HEX")" || fail "second sign exited non-zero"
# POSIX regular expressions allow at most 255 repetitions: check the length and the characters apart.
if [[ "${#first_signature}" -eq "$ML_DSA_65_SIGNATURE_HEX_CHARACTERS" && "$first_signature" =~ ^[0-9a-f]+$ ]]; then
  pass "sign prints exactly $ML_DSA_65_SIGNATURE_HEX_CHARACTERS lowercase hex characters"
else
  fail "sign printed ${#first_signature} characters, expected $ML_DSA_65_SIGNATURE_HEX_CHARACTERS lowercase hex"
fi
# Columns: case | signature | hash | expected status
readonly VERIFY_CASES=(
  "first signature verifies|$first_signature|$HASH_HEX|0"
  "second signature verifies|$second_signature|$HASH_HEX|0"
  "first signature of another hash fails|$first_signature|1220$(printf 'cd%.0s' $(seq 1 32))|1"
  "first signature with a flipped last nibble fails|${first_signature%?}$([[ "${first_signature: -1}" == 0 ]] && echo 1 || echo 0)|$HASH_HEX|1"
)
for verify_case in "${VERIFY_CASES[@]}"; do
  IFS='|' read -r case_name signature_hex hash_hex expected_status <<<"$verify_case"
  actual_status=0
  verify_signature "$work_dir/owner.pub" "$hash_hex" "$signature_hex" 2> /dev/null || actual_status=$?
  if [[ "$actual_status" == "$expected_status" ]]; then pass "$case_name"; else fail "$case_name: status $actual_status, expected $expected_status"; fi
done
# ML-DSA-65 signing is hedged: two signatures of one hash differ. Callers must never compare signature bytes.
if [[ "$first_signature" != "$second_signature" ]]; then
  pass "two signatures of one hash differ"
else
  fail "two signatures of one hash are equal"
fi

# Columns: case | arguments (space-separated) | expected stderr text
readonly REJECT_CASES=(
  "hash that is not hex|sign $work_dir/owner.key 12zz|is not lowercase hex"
  "hash of odd length|sign $work_dir/owner.key 123|is not lowercase hex"
  "empty hash|sign $work_dir/owner.key ''|is not lowercase hex"
  "unknown command|verify $work_dir/owner.key $HASH_HEX|usage"
)
for reject_case in "${REJECT_CASES[@]}"; do
  IFS='|' read -r case_name arguments expected_text <<<"$reject_case"
  read -r -a argument_list <<<"$arguments"
  [[ "${argument_list[2]:-}" == "''" ]] && argument_list[2]=""
  if node "$KEY_TOOL" "${argument_list[@]}" > "$work_dir/reject.out" 2> "$work_dir/reject.err"; then
    fail "$case_name: the tool succeeded"
  elif ! grep -qF "$expected_text" "$work_dir/reject.err"; then
    fail "$case_name: stderr does not contain '$expected_text': $(head -c 200 "$work_dir/reject.err")"
  elif [[ -s "$work_dir/reject.out" ]]; then
    fail "$case_name: the tool printed to stdout"
  else
    pass "$case_name"
  fi
done

if [[ "$failure_count" -ne 0 ]]; then
  echo "FAIL: $failure_count guardian_key_tool.js cases"
  exit 1
fi
echo "PASS: guardian_key_tool.js"
