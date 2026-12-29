#!/usr/bin/env bash
set -euo pipefail

ENV="${ENV:-dev}"
REGION="${AWS_REGION:-us-east-2}"
ALERT_EMAIL="${ALERT_EMAIL:?set ALERT_EMAIL}"
T="$(cd "$(dirname "$0")/.." && pwd)/templates"
P="fd-${ENV}"

out() {
  aws cloudformation describe-stacks --region "$REGION" --stack-name "$1" \
    --query "Stacks[0].Outputs[?OutputKey=='$2'].OutputValue" --output text
}

dep() {
  local name="$1" file="$2"; shift 2
  echo "==> Deploying ${P}-${name}"
  aws cloudformation deploy --region "$REGION" \
    --stack-name "${P}-${name}" --template-file "${T}/${file}.yaml" \
    --capabilities CAPABILITY_NAMED_IAM --no-fail-on-empty-changeset \
    --parameter-overrides "$@"
}

dep network network Environment="$ENV"
N="${P}-network"

dep data data Environment="$ENV" \
  DbSubnetIds="$(out $N DbSubnetIds)" \
  DbSecurityGroupId="$(out $N DbSecurityGroupId)"

dep compute compute \
  VpcId="$(out $N VpcId)" \
  PublicSubnetIds="$(out $N PublicSubnetIds)" \
  AppSubnetIds="$(out $N AppSubnetIds)" \
  AlbSecurityGroupId="$(out $N AlbSecurityGroupId)" \
  AppSecurityGroupId="$(out $N AppSecurityGroupId)" \
  DataStackName="${P}-data"

dep monitoring monitoring Environment="$ENV" AlertEmail="$ALERT_EMAIL"

dep waf waf Environment="$ENV" AlbArn="$(out ${P}-compute AlbArn)"

dep budgets budgets AlertEmail="$ALERT_EMAIL"

echo "ALB: $(out ${P}-compute AlbDnsName)"
