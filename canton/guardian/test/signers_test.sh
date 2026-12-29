#!/usr/bin/env bash
# Offline test of the signers. A stub replaces the AWS CLI. Usage: canton/guardian/test/signers_test.sh
set -euo pipefail
SIGNERS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../signers" && pwd)"
TEST_DIR="$(mktemp -d)"
trap 'rm -rf "$TEST_DIR"' EXIT
fail() { echo "FAIL $*"; exit 1; }
readonly FIRST_HASH=1220a1d045c3cc470b93b11df3dde878d64ad7cd253146f49e1e93bf5cec077fd072 SECOND_HASH=00ff
openssl genpkey -algorithm ML-DSA-65 -out "$TEST_DIR/owner.pem" 2> /dev/null || fail "this test needs OpenSSL 3.5 or later: $(openssl version)"
openssl pkey -in "$TEST_DIR/owner.pem" -pubout -out "$TEST_DIR/owner.pub"
is_valid_signature() {
  printf '%b' "$(sed 's/../\\x&/g' <<<"$1")" > "$TEST_DIR/message"
  printf '%b' "$(sed 's/../\\x&/g' <<<"$2")" > "$TEST_DIR/signature"
  openssl pkeyutl -verify -rawin -pubin -inkey "$TEST_DIR/owner.pub" -in "$TEST_DIR/message" -sigfile "$TEST_DIR/signature" > /dev/null 2>&1
}

signature="$("$SIGNERS_DIR/openssl.sh" "$TEST_DIR/owner.pem" "$FIRST_HASH")"
is_valid_signature "$FIRST_HASH" "$signature" || fail "openssl.sh: invalid signature"
! is_valid_signature "$SECOND_HASH" "$signature" || fail "the check accepts a signature of other bytes"
echo "PASS openssl.sh signs the bytes"
! "$SIGNERS_DIR/openssl.sh" "$TEST_DIR/owner.pem" "not hex" 2> /dev/null || fail "openssl.sh accepts text"
echo "PASS openssl.sh refuses text that is not hex"

# The stub signs the file of --message only with the expected key, algorithm and message type.
mkdir "$TEST_DIR/bin" && cat > "$TEST_DIR/bin/aws" <<STUB
#!/usr/bin/env bash
[[ "\$*" == "kms sign --key-id key-1 --signing-algorithm ML_DSA_SHAKE_256 --message-type RAW --message fileb://"*" --query Signature --output text" ]] || exit 9
openssl pkeyutl -sign -rawin -inkey "$TEST_DIR/owner.pem" -in "\${10#fileb://}" | base64
STUB
chmod +x "$TEST_DIR/bin/aws"
signature="$(PATH="$TEST_DIR/bin:$PATH" "$SIGNERS_DIR/aws_kms.sh" key-1 "$FIRST_HASH")" || fail "aws_kms.sh"
is_valid_signature "$FIRST_HASH" "$signature" || fail "aws_kms.sh: invalid signature"
echo "PASS aws_kms.sh signs the bytes"

jq -n --arg first "$FIRST_HASH" --arg second "$SECOND_HASH" '{($first): "", ($second): ""}' > "$TEST_DIR/to-sign.json"
cp "$TEST_DIR/to-sign.json" "$TEST_DIR/original.json"
! "$SIGNERS_DIR/sign_file.sh" "$TEST_DIR/to-sign.json" echo 2> /dev/null || fail "sign_file.sh accepts a bad signer"
cmp -s "$TEST_DIR/to-sign.json" "$TEST_DIR/original.json" || fail "a failed signer changed the file"
! "$SIGNERS_DIR/sign_file.sh" "$TEST_DIR/to-sign.json" printf "%0128d" 2> /dev/null || fail "sign_file.sh accepts a 64-byte signature"
echo "PASS sign_file.sh refuses a bad signer and keeps the file"
"$SIGNERS_DIR/sign_file.sh" "$TEST_DIR/to-sign.json" "$SIGNERS_DIR/openssl.sh" "$TEST_DIR/owner.pem" > /dev/null
for hash in "$FIRST_HASH" "$SECOND_HASH"; do is_valid_signature "$hash" "$(jq -r --arg hash "$hash" '.[$hash]' "$TEST_DIR/to-sign.json")" || fail "sign_file.sh: $hash"; done
echo "PASS sign_file.sh signs each hash"
echo "all passed"
