#!/usr/bin/env bash
source "$(dirname "$0")/common.sh"
need aws; need jq; need curl
fail=0
chk() { if eval "$2" >/dev/null 2>&1; then echo "PASS  $1"; else echo "FAIL  $1"; fail=1; fi; }

FN=$(tfout lambda_function_name); TBL=$(tfout dynamodb_table); RDS=$(tfout rds_identifier)
APP=$(tfout amplify_app_id);      BR=$(tfout amplify_branch);  DOM=$(tfout amplify_default_domain)

chk "Lambda exists"          "aws lambda get-function --function-name $FN"
chk "Lambda invokes OK"      "aws lambda invoke --function-name $FN --cli-binary-format raw-in-base64-out /tmp/v.json && grep -q 'Hello' /tmp/v.json"
chk "DynamoDB table ACTIVE"  "[ \"\$(aws dynamodb describe-table --table-name $TBL --query Table.TableStatus --output text)\" = ACTIVE ]"
chk "DynamoDB has items"     "[ \"\$(aws dynamodb scan --table-name $TBL --select COUNT --query Count --output text)\" -ge 1 ]"
chk "RDS available"          "[ \"\$(aws rds describe-db-instances --db-instance-identifier $RDS --query 'DBInstances[0].DBInstanceStatus' --output text)\" = available ]"
chk "RDS NOT public"         "[ \"\$(aws rds describe-db-instances --db-instance-identifier $RDS --query 'DBInstances[0].PubliclyAccessible' --output text)\" = False ]"
chk "RDS single-AZ"          "[ \"\$(aws rds describe-db-instances --db-instance-identifier $RDS --query 'DBInstances[0].MultiAZ' --output text)\" = False ]"
chk "Amplify site HTTP 200"  "curl -sf https://$BR.$DOM"
chk "Budget exists"          "aws budgets describe-budgets --account-id \$(aws sts get-caller-identity --query Account --output text) --query 'Budgets[].BudgetName' --output text | grep -q ."
chk "TTL reaper scheduled"   "aws scheduler get-schedule --name $(tfout reaper_schedule_name)"
exit $fail
