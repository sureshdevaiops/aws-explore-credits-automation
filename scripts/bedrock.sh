#!/usr/bin/env bash
# Terraform has no resource for "using Bedrock", so we make one tiny, cheap call.
source "$(dirname "$0")/common.sh"
need aws; need jq
MODEL="${BEDROCK_MODEL_ID:-amazon.nova-micro-v1:0}"
echo "Calling Bedrock model $MODEL (max 60 output tokens)..."
if OUT=$(aws bedrock-runtime converse --model-id "$MODEL" \
  --messages '[{"role":"user","content":[{"text":"Say hello in one short sentence."}]}]' \
  --inference-config '{"maxTokens":60,"temperature":0.2}' --output json 2>&1); then
  echo "$OUT" | jq -r '.output.message.content[0].text'
else
  echo "Bedrock call failed:"; echo "$OUT"
  echo "If it is an access error: Console -> Bedrock -> Model catalog, enable the model, re-run scripts/bedrock.sh."
  echo "Note: if the AWS activity specifically requires the console Playground, do that step manually (1 prompt)."
  exit 1
fi
