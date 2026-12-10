#!/usr/bin/env bash
source "$(dirname "$0")/common.sh"
need aws; need terraform; need jq; need curl
: "${BUDGET_EMAIL:?Set BUDGET_EMAIL in config.env}"

ACCOUNT=$(aws sts get-caller-identity --query Account --output text)
echo "Account: $ACCOUNT | Region: $AWS_REGION"
confirm "Deploy temporary credit-activity resources into this account?" || exit 1

export TF_VAR_budget_email="$BUDGET_EMAIL"
export TF_VAR_monthly_budget_usd="${MONTHLY_BUDGET_USD:-10}"
export TF_VAR_ttl_hours="${TTL_HOURS:-24}"

terraform -chdir="$TF_DIR" init -input=false
terraform -chdir="$TF_DIR" apply -input=false -auto-approve

"$ROOT/scripts/amplify-deploy.sh"
"$ROOT/scripts/bedrock.sh"

# Exercise Lambda -> DynamoDB so both show real usage
FN=$(tfout lambda_function_name)
aws lambda invoke --function-name "$FN" --cli-binary-format raw-in-base64-out /tmp/lambda-out.json >/dev/null
echo "Lambda invoked: $(cat /tmp/lambda-out.json | head -c 120)"
echo
echo "IMPORTANT: Check your email and CONFIRM the AWS Budgets subscription."
echo "Deploy complete. Next: ./main.sh validate && ./main.sh verify"
