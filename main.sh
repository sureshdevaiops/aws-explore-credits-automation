#!/usr/bin/env bash
# AWS Explore credits automation  |  us-east-1  |  Terraform
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
source "$ROOT/scripts/common.sh"

usage() { cat <<U
Usage: ./main.sh <command>
  deploy    Terraform apply + Amplify deploy + Bedrock call + Lambda/DynamoDB seed
  validate  Check every resource actually works and is private/cheap
  verify    Ask AWS (Free Tier API) whether each activity is COMPLETED
  cleanup   Terraform destroy (only resources in this project's state)
  all       deploy -> validate -> poll verify -> cleanup (if AUTO_CLEANUP=yes)
U
}

case "${1:-}" in
  deploy)   "$ROOT/scripts/deploy.sh" ;;
  validate) "$ROOT/scripts/validate.sh" ;;
  verify)   "$ROOT/scripts/verify-credits.sh" ;;
  cleanup)  "$ROOT/scripts/cleanup.sh" ;;
  all)
    "$ROOT/scripts/deploy.sh"
    "$ROOT/scripts/validate.sh"
    deadline=$(( $(date +%s) + ${VERIFY_TIMEOUT_MIN:-60} * 60 ))
    ok=0
    while [ "$(date +%s)" -lt "$deadline" ]; do
      if "$ROOT/scripts/verify-credits.sh" --strict; then ok=1; break; fi
      echo "Not all activities confirmed yet; retrying in 5 min..."; sleep 300
    done
    if [ "$ok" = 1 ] && [ "${AUTO_CLEANUP:-yes}" = "yes" ]; then
      AUTO_APPROVE=yes "$ROOT/scripts/cleanup.sh"
    else
      echo "Skipping cleanup now. The TTL reaper will delete RDS/DynamoDB/Amplify after ${TTL_HOURS:-24}h,"
      echo "or run ./main.sh cleanup yourself once verify shows COMPLETED."
    fi ;;
  *) usage; exit 1 ;;
esac
