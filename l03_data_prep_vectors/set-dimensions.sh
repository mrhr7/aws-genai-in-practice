#!/usr/bin/env bash
# The break-it drill: change the search function's DIMENSIONS by hand, outside Terraform, the way a teammate
# might in the console. Usage: bash set-dimensions.sh 256
set -euo pipefail
fn=ops-copilot-search
vars=$(aws lambda get-function-configuration --function-name "$fn" --query Environment.Variables --output json)
aws lambda update-function-configuration --function-name "$fn" \
  --environment "{\"Variables\": $(jq -c --arg d "$1" '.DIMENSIONS = $d' <<<"$vars")}" \
  --query 'Environment.Variables.DIMENSIONS' --output text
aws lambda wait function-updated --function-name "$fn"
