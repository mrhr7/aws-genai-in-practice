#!/bin/bash
# usage: ./watch.sh -- waits for the pipeline's latest run, then prints what each stage did in that run
set -euo pipefail
id=$(aws codepipeline list-pipeline-executions --pipeline-name ops-copilot \
       --query 'pipelineExecutionSummaries[0].pipelineExecutionId' --output text)
status() { aws codepipeline get-pipeline-execution --pipeline-name ops-copilot --pipeline-execution-id "$id" \
             --query pipelineExecution.status --output text; }
while [ "$(status)" = InProgress ]; do sleep 15; done
aws codepipeline list-action-executions --pipeline-name ops-copilot --filter pipelineExecutionId="$id" \
  --query 'reverse(actionExecutionDetails)[].[stageName, status]' --output text
echo "run: $(status)"
