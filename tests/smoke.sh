#!/usr/bin/env bash
set -euo pipefail
REGION="${AWS_REGION:-us-east-2}"
P="fd-${ENV:-dev}"

for s in network data compute monitoring waf budgets; do
  st=$(aws cloudformation describe-stacks --region "$REGION" --stack-name "${P}-${s}" \
    --query "Stacks[0].StackStatus" --output text)
  echo "${P}-${s}: ${st}"
  case "$st" in CREATE_COMPLETE|UPDATE_COMPLETE) ;; *) exit 1 ;; esac
done

ALB=$(aws cloudformation describe-stacks --region "$REGION" --stack-name "${P}-compute" \
  --query "Stacks[0].Outputs[?OutputKey=='AlbDnsName'].OutputValue" --output text)
for i in $(seq 1 12); do
  code=$(curl -s -o /dev/null -w "%{http_code}" --max-time 10 "http://${ALB}" || true)
  echo "attempt ${i}: HTTP ${code}"
  [ "$code" = "200" ] && exit 0
  sleep 15
done
exit 1
