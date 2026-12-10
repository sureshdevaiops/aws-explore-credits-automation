#!/usr/bin/env bash
# Asks AWS itself (Free Tier API) which Explore activities are COMPLETED.
# We never assume a resource == a reward; only AWS's status counts.
# Usage: verify-credits.sh [--strict]   (strict: exit 1 unless all targets COMPLETED)
source "$(dirname "$0")/common.sh"
need aws; need jq
STRICT=0; [ "${1:-}" = "--strict" ] && STRICT=1
TARGETS='amplify|lambda|bedrock|rds|aurora|dynamodb'
IGNORE='ec2'   # EC2 reward already earned - ignored on purpose

if ! RAW=$(aws freetier list-account-activities --output json 2>&1); then
  echo "Could not call 'aws freetier list-account-activities' (CLI too old, or no permission)."
  echo "Update AWS CLI v2 and add freetier:ListAccountActivities, or check manually:"
  echo "  Console -> Billing and Cost Management -> Credits  /  Explore AWS activities"
  echo "$RAW" | head -3
  exit 2
fi

echo "$RAW" | jq -r '.activities[] | [.title, .status, (.reward.credit.amount // "?" | tostring)] | @tsv' |
while IFS=$'\t' read -r title status amt; do
  lt=$(echo "$title" | tr 'A-Z' 'a-z')
  if   echo "$lt" | grep -Eq "$IGNORE";  then tag="IGNORED (already earned)"
  elif echo "$lt" | grep -Eq "$TARGETS"; then tag="TARGET"
  else tag="other"; fi
  printf '%-10s $%-4s %-14s %s\n' "$status" "$amt" "$tag" "$title"
done

PENDING=$(echo "$RAW" | jq -r --arg t "$TARGETS" --arg i "$IGNORE" '
  [.activities[] | select((.title|ascii_downcase|test($t)) and (.title|ascii_downcase|test($i)|not))
   | select(.status!="COMPLETED")] | length')
echo; echo "Target activities not yet COMPLETED: $PENDING"
[ "$STRICT" = 1 ] && [ "$PENDING" -gt 0 ] && exit 1
exit 0
