#!/usr/bin/env bash
# Table test of api() in lib.sh against a JSON Ledger API stub on 127.0.0.1: each request body reaches the server
# complete. A genesis execute body with 13 ML-DSA-65 signatures for each of three parties is about 176 KB. Linux
# limits one process argument to 128 KiB and macOS limits all arguments to 1 MiB, so a body must not be an argument.
# Needs bash, curl, jq and python3.
# Usage: canton/guardian/test/api_request_body_test.sh
set -uo pipefail
GUARDIAN_TEST_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly GUARDIAN_TEST_DIR
# shellcheck source=SCRIPTDIR/../lib.sh
source "$GUARDIAN_TEST_DIR/../lib.sh"
readonly STUB_START_MAX_ATTEMPTS=50
readonly STUB_MAX_REQUEST_BYTES=$(( 4 * 1024 * 1024 ))

work_dir="$(mktemp -d)"
stub_pid=""
# shellcheck disable=SC2329 # invoked via trap
cleanup() {
  [[ -z "$stub_pid" ]] || kill "$stub_pid" 2> /dev/null || true
  rm -rf "$work_dir"
}
trap cleanup EXIT

# The stub answers each POST with {"receivedBytes": <body length>, "bodySha256": <hex>}.
python3 -I -c '
import hashlib, json, sys
from http.server import BaseHTTPRequestHandler, HTTPServer
max_request_bytes = int(sys.argv[2])
class LedgerApiStub(BaseHTTPRequestHandler):
    def log_message(self, *_):
        pass
    def do_POST(self):
        if self.path == "/unavailable":
            self.send_error(503)
            return
        length = int(self.headers.get("Content-Length", "0"))
        if length > max_request_bytes:
            self.send_error(413)
            return
        body = self.rfile.read(length)
        encoded = json.dumps({"receivedBytes": len(body), "bodySha256": hashlib.sha256(body).hexdigest()}).encode()
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(encoded)))
        self.end_headers()
        self.wfile.write(encoded)
server = HTTPServer(("127.0.0.1", 0), LedgerApiStub)
with open(sys.argv[1], "w") as port_file:
    port_file.write(str(server.server_port))
server.serve_forever()
' "$work_dir/port" "$STUB_MAX_REQUEST_BYTES" &
stub_pid=$!
for _ in $(seq 1 "$STUB_START_MAX_ATTEMPTS"); do
  [[ -s "$work_dir/port" ]] && break
  sleep 0.1
done
[[ -s "$work_dir/port" ]] || { echo "FAIL: the Ledger API stub did not start" >&2; exit 1; }

PARTICIPANT_JSON_API_URL="http://127.0.0.1:$(cat "$work_dir/port")"
CURL_MAX_TIME_SECONDS=30
SESSION_DIR="$work_dir/session"
ADMIN_TOKEN_FILE="$work_dir/admin.token"
mkdir -p "$SESSION_DIR"
printf 'test-token\n' > "$ADMIN_TOKEN_FILE"

# Columns: case | body bytes
readonly BODY_CASES=(
  "small body|64"
  "genesis execute body of 176 KB|180224"
  "body over 1 MiB|1572864"
)
failure_count=0
for body_case in "${BODY_CASES[@]}"; do
  IFS='|' read -r case_name body_bytes <<<"$body_case"
  body="$(head -c "$((body_bytes - 13))" /dev/zero | tr '\0' a | jq -Rc '{filler: .}')"
  expected_sha256="$(printf '%s' "$body" | openssl dgst -sha256 -r | cut -d' ' -f1)"
  response="$(api admin POST /v2/test "$body" 2> "$work_dir/api.err")" || {
    echo "FAIL: $case_name: api failed: $(head -c 300 "$work_dir/api.err")" >&2
    failure_count=$((failure_count + 1))
    continue
  }
  if [[ "$(jq -r .receivedBytes <<<"$response")" == "${#body}" && "$(jq -r .bodySha256 <<<"$response")" == "$expected_sha256" ]]; then
    echo "ok: $case_name (${#body} bytes)"
  else
    echo "FAIL: $case_name: the stub received $response, expected ${#body} bytes with SHA-256 $expected_sha256" >&2
    failure_count=$((failure_count + 1))
  fi
done
# A refused submission: the guardian sees what to do.
if api admin POST /unavailable '{}' > /dev/null 2> "$work_dir/api.err"; then
  echo "FAIL: HTTP 503: api did not fail" >&2
  failure_count=$((failure_count + 1))
elif ! grep -q "wait 20 minutes" "$work_dir/api.err"; then
  echo "FAIL: HTTP 503: no advice in: $(head -c 300 "$work_dir/api.err")" >&2
  failure_count=$((failure_count + 1))
else
  echo "ok: HTTP 503 gives the advice to wait"
fi
echo "$((${#BODY_CASES[@]} + 1)) cases, $failure_count failed"
(( failure_count == 0 ))
