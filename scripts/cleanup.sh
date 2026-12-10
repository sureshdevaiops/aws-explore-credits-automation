#!/usr/bin/env bash
# Destroys ONLY what this project's Terraform state created. Your DevOps labs are untouched.
source "$(dirname "$0")/common.sh"
need aws; need terraform
echo "This destroys: Amplify app, Lambda, DynamoDB table, RDS instance, budget, reaper."
confirm "Proceed with cleanup?" || exit 1
export TF_VAR_budget_email="${BUDGET_EMAIL:-unused@example.com}"
terraform -chdir="$TF_DIR" destroy -input=false -auto-approve
echo "Cleanup complete. Double-check Console -> RDS and Billing -> Bills for stragglers."
