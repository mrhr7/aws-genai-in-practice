#!/bin/bash
# usage: ./ship.sh -- packs source/ into a zip, uploads it, and starts the pipeline (like a merge to main)
set -euo pipefail
(cd source && python -m zipfile -c ../ops-copilot.zip *)
aws s3 cp --quiet ops-copilot.zip "s3://$(terraform output -raw bucket)/source/ops-copilot.zip"
aws codepipeline start-pipeline-execution --name ops-copilot --query pipelineExecutionId --output text
