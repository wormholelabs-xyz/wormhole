#!/usr/bin/env bash
# Signs with an ML-DSA-65 key in a PEM file. Usage: openssl.sh <owner.pem> <bytes as hex>. Needs OpenSSL 3.5 or later.
set -euo pipefail
[[ $# -eq 2 && "$2" =~ ^([0-9a-f]{2})+$ ]] || { echo "usage: $0 <owner.pem> <bytes as hex>" >&2; exit 2; }
message_file="$(mktemp)"
trap 'rm -f "$message_file"' EXIT
printf '%b' "$(sed 's/../\\x&/g' <<<"$2")" > "$message_file"
openssl pkeyutl -sign -rawin -inkey "$1" -in "$message_file" | od -An -v -tx1 | tr -d ' \n'
