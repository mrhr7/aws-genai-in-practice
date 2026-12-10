#!/bin/bash
# usage: ./ask.sh "question" [model id] -- invokes the private function and prints what it returned
payload=$(jq -nc --arg q "$1" --arg m "${2:-amazon.nova-micro-v1:0}" '{question: $q, model: $m}')
aws lambda invoke --function-name ops-copilot-private-ask --cli-binary-format raw-in-base64-out \
  --payload "$payload" --query FunctionError --output text /tmp/answer.json > /dev/null
jq -r 'if .errorType then "\(.errorType): \(.errorMessage)" else .answer end' /tmp/answer.json
