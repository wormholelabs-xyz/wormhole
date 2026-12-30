#!/usr/bin/env bash
# Signs with an AWS KMS key of the type ML_DSA_65. Usage: aws_kms.sh <key id or ARN> <bytes as hex>.
# Needs AWS CLI 2 and the permission kms:Sign.
set -euo pipefail
[[ $# -eq 2 && "$2" =~ ^([0-9a-f]{2})+$ ]] || { echo "usage: $0 <key id or ARN> <bytes as hex>" >&2; exit 2; }
region_arguments=()
[[ "$1" =~ ^arn:aws[a-z-]*:kms:([a-z0-9-]+): ]] && region_arguments=(--region "${BASH_REMATCH[1]}")
message_file="$(mktemp)"
trap 'rm -f "$message_file"' EXIT
printf '%b' "$(sed 's/../\\x&/g' <<<"$2")" > "$message_file"
aws kms sign ${region_arguments[@]+"${region_arguments[@]}"} --key-id "$1" --signing-algorithm ML_DSA_SHAKE_256 --message-type RAW --message "fileb://$message_file" \
  --query Signature --output text | base64 -d | od -An -v -tx1 | tr -d ' \n'
