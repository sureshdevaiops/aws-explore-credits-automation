#!/usr/bin/env bash
source "$(dirname "$0")/common.sh"
need aws; need jq; need curl
APP=$(tfout amplify_app_id); BR=$(tfout amplify_branch)
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
cat > "$W/index.html" <<H
<!doctype html><html><head><meta charset="utf-8"><title>Explore Credits</title></head>
<body style="font-family:sans-serif"><h1>Hello from AWS Amplify</h1><p>Temporary site. Deployed $(date -u +%FT%TZ)</p></body></html>
H
if command -v zip >/dev/null; then (cd "$W" && zip -q site.zip index.html)
else (cd "$W" && python3 -m zipfile -c site.zip index.html); fi

J=$(aws amplify create-deployment --app-id "$APP" --branch-name "$BR" --output json)
JOB=$(echo "$J" | jq -r .jobId); URL=$(echo "$J" | jq -r .zipUploadUrl)
curl -sS -f -T "$W/site.zip" -H "Content-Type: application/zip" "$URL" >/dev/null
aws amplify start-deployment --app-id "$APP" --branch-name "$BR" --job-id "$JOB" >/dev/null

echo "Amplify deployment $JOB started; waiting..."
for _ in $(seq 1 40); do
  S=$(aws amplify get-job --app-id "$APP" --branch-name "$BR" --job-id "$JOB" --query 'job.summary.status' --output text)
  echo "  status: $S"
  [ "$S" = "SUCCEED" ] && { echo "Amplify live: https://$BR.$(tfout amplify_default_domain)"; exit 0; }
  [[ "$S" == FAILED || "$S" == CANCELLED ]] && { echo "Amplify deployment $S"; exit 1; }
  sleep 6
done
echo "Timed out waiting for Amplify"; exit 1
