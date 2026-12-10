#!/usr/bin/env bash
# Ask with the RetrieveAndGenerate API: retrieve the best chunks, then Amazon Nova Micro writes an answer from
# them, and every part of the answer cites the document it came from.
# Usage: bash answer.sh "question"
set -euo pipefail
# $search_results$ and $output_format_instructions$ are filled in by Bedrock: the retrieved chunks, and the
# rules that make the model cite them.
read -r -d '' prompt <<'EOF' || true
You are Ops Copilot, helping an on-call engineer. Answer in at most four short sentences, using only the
search results below. If they don't contain the answer, say so.

$search_results$

$output_format_instructions$
EOF
config=$(jq -nc --arg kb "$(terraform output -raw knowledge_base_id)" \
  --arg m "arn:aws:bedrock:us-east-1::foundation-model/amazon.nova-micro-v1:0" --arg p "$prompt" \
  '{type: "KNOWLEDGE_BASE", knowledgeBaseConfiguration: {knowledgeBaseId: $kb, modelArn: $m,
    generationConfiguration: {promptTemplate: {textPromptTemplate: $p}}}}')
aws bedrock-agent-runtime retrieve-and-generate --input "$(jq -nc --arg t "$1" '{text: $t}')" \
  --retrieve-and-generate-configuration "$config" --output json |
  jq -r '.output.text, "", "Sources:",
    ([.citations[].retrievedReferences[].location.s3Location.uri | split("/") | last] | unique[] | "  " + .)'
