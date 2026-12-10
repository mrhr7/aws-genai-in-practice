#!/bin/bash
# usage: ./evaluate.sh v1|v2 -- starts an LLM-as-a-judge evaluation job on the golden set, with prompt version v1 or v2
set -euo pipefail
bucket=$(terraform output -raw bucket)
jq --arg name "ops-copilot-$1-$(date +%H%M%S)" --arg role "$(terraform output -raw role_arn)" \
   --arg data "s3://$bucket/datasets/golden-$1.jsonl" --arg out "s3://$bucket/results/" '
  .jobName = $name | .roleArn = $role | .outputDataConfig.s3Uri = $out
  | .evaluationConfig.automated.datasetMetricConfigs[0].dataset.datasetLocation.s3Uri = $data' job.json > /tmp/job.json
aws bedrock create-evaluation-job --cli-input-json file:///tmp/job.json --query jobArn --output text
