#!/usr/bin/env bash
# Gives the participant pod its access to AWS KMS on an EKS cluster. Runs with your own AWS login.
#
#   aws_kms_access.sh create <EKS cluster name>   Before the first `./guardian up`: a role that can make keys and use them.
#   aws_kms_access.sh lock                        After it: the role can use only the keys of this node, and can make none.
#
# Settings: guardian.conf, as for ./guardian. The role is canton-<NAME>-kms, or KMS_ROLE.
set -euo pipefail
GUARDIAN_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
die() { echo "error: $*" >&2; exit 1; }
step="${1:-}"
NAME="" KUBE_NAMESPACE=canton KMS_REGION="" KMS_ROLE="" STATE_DIR="$HOME/wormhole-canton"
# shellcheck disable=SC1090
source "${GUARDIAN_CONF:-$GUARDIAN_DIR/guardian.conf}"
[[ -n "$NAME" && -n "$KMS_REGION" ]] || die "NAME or KMS_REGION is empty in guardian.conf"
for tool in aws jq; do command -v "$tool" > /dev/null || die "$tool is not installed"; done
role="${KMS_ROLE:-canton-$NAME-kms}"
export AWS_PAGER=""
account="$(aws sts get-caller-identity --query Account --output text)" || die "you are not logged in to AWS"
readonly USE_ACTIONS='["kms:DescribeKey","kms:GetPublicKey"]'

put_policy() { aws iam put-role-policy --role-name "$role" --policy-name kms --policy-document "$1"; }

case "$step" in
  create)
    cluster="${2:?usage: aws_kms_access.sh create <EKS cluster name>}"
    if ! aws iam get-role --role-name "$role" > /dev/null 2>&1; then
      aws iam create-role --role-name "$role" --query Role.Arn --output text --assume-role-policy-document \
        '{"Version":"2012-10-17","Statement":[{"Effect":"Allow","Principal":{"Service":"pods.eks.amazonaws.com"},"Action":["sts:AssumeRole","sts:TagSession"]}]}'
    fi
    # Canton puts this tag on each key that it makes. An owner key in the same account does not have it.
    put_policy "$(jq -nc --arg keys "arn:aws:kms:$KMS_REGION:$account:key/*" --arg region "$KMS_REGION" --argjson use "$USE_ACTIONS" '{Version: "2012-10-17", Statement: [
      {Effect: "Allow", Action: ["kms:CreateKey", "kms:TagResource"], Resource: "*", Condition: {StringEquals: {"aws:RequestedRegion": $region, "aws:RequestTag/CreatedBy": "Canton"}}},
      {Effect: "Allow", Action: (["kms:Sign", "kms:Decrypt"] + $use), Resource: $keys, Condition: {StringEquals: {"aws:ResourceTag/CreatedBy": "Canton"}}}]}')"
    [[ "$(aws eks list-pod-identity-associations --cluster-name "$cluster" --namespace "$KUBE_NAMESPACE" --service-account canton-participant --query 'length(associations)' --output text)" != 0 ]] ||
      aws eks create-pod-identity-association --cluster-name "$cluster" --namespace "$KUBE_NAMESPACE" --service-account canton-participant \
        --role-arn "arn:aws:iam::$account:role/$role" --query association.associationId --output text
    echo "The participant pod in $KUBE_NAMESPACE gets the role $role."
    ;;
  lock)
    identities="$STATE_DIR/identities.json"
    [[ -s "$identities" ]] || die "run ./guardian up first"
    [[ -s "$STATE_DIR/work/kms-keys" ]] || die "run ./guardian status first"
    signing="[]" encryption="[]"
    while read -r key; do
      key="${key##*/}"
      read -r usage spec arn < <(aws kms describe-key --region "$KMS_REGION" --key-id "$key" --query 'KeyMetadata.[KeyUsage,KeySpec,Arn]' --output text)
      case "$usage:$spec" in
        SIGN_VERIFY:ML_DSA_65) signing="$(jq -c --arg arn "$arn" '. + [$arn]' <<<"$signing")" ;;
        ENCRYPT_DECRYPT:RSA_2048) encryption="$(jq -c --arg arn "$arn" '. + [$arn]' <<<"$encryption")" ;;
        *) die "the key $key is $usage $spec. A node has ML_DSA_65 signing keys and one RSA_2048 encryption key." ;;
      esac
    done < "$STATE_DIR/work/kms-keys"
    [[ "$(jq length <<<"$signing"):$(jq length <<<"$encryption")" == 3:1 ]] || die "expected 3 signing keys and 1 encryption key"
    put_policy "$(jq -nc --argjson signing "$signing" --argjson encryption "$encryption" --argjson use "$USE_ACTIONS" '{Version: "2012-10-17", Statement: [
      {Effect: "Allow", Action: "kms:Sign", Resource: $signing}, {Effect: "Allow", Action: "kms:Decrypt", Resource: $encryption},
      {Effect: "Allow", Action: $use, Resource: ($signing + $encryption)}]}')"
    echo "The role $role can use only the 4 keys of this node, and can make no key."
    ;;
  *) sed -n '2,8s/^# \{0,1\}//p' "${BASH_SOURCE[0]}" >&2; exit 2 ;;
esac
