#!/usr/bin/env bash
# Signs each hash of the to-sign.json of `./guardian sign`, on the machine that has the owner key.
# Usage: sign_file.sh <to-sign.json> <signer> [signer arguments]. Example: sign_file.sh to-sign.json ./openssl.sh owner.pem
set -euo pipefail
[[ $# -ge 2 && -f "$1" ]] || { echo "usage: $0 <to-sign.json> <signer> [signer arguments]" >&2; exit 2; }
file="$1"
shift
signatures="{}"
hashes="$(jq -er 'keys[]' "$file")"
while read -r hash; do
  signature="$("$@" "$hash" < /dev/null)"
  [[ "${#signature}" -eq 6618 && "$signature" =~ ^[0-9a-f]+$ ]] || { echo "error: the signer did not print an ML-DSA-65 signature, 6618 hex characters" >&2; exit 1; }
  signatures="$(jq --arg hash "$hash" --arg signature "$signature" '. + {($hash): $signature}' <<<"$signatures")"
done <<<"$hashes"
printf '%s\n' "$signatures" > "$file"
echo "Signed $(jq length "$file") hashes in $file"
