#!/usr/bin/env bash
# Ask the knowledge base with the Retrieve API: the best chunks, ranked, with no generated answer.
# Usage: bash ask.sh "question" [--filter key=value] [--rerank]
set -euo pipefail
question=$1; shift
filter=null rerank=null
while [ $# -gt 0 ]; do
  case $1 in
    --filter)   # a metadata filter: only chunks whose metadata matches are ranked
      filter=$(jq -nc --arg k "${2%%=*}" --arg v "${2#*=}" '{equals: {key: $k, value: $v}}'); shift 2 ;;
    --rerank)   # Cohere Rerank 3.5 reads the question and the candidates together, and sorts them again
      rerank=$(jq -nc --arg m "arn:aws:bedrock:us-east-1::foundation-model/cohere.rerank-v3-5:0" \
        '{type: "BEDROCK_RERANKING_MODEL",
          bedrockRerankingConfiguration: {modelConfiguration: {modelArn: $m}, numberOfRerankedResults: 3}}'); shift ;;
    *) echo "unknown option $1" >&2; exit 2 ;;
  esac
done
config=$(jq -nc --argjson f "$filter" --argjson r "$rerank" '{vectorSearchConfiguration: ({numberOfResults: 5}
  + (if $f then {filter: $f} else {} end) + (if $r then {rerankingConfiguration: $r} else {} end))}')
aws bedrock-agent-runtime retrieve --knowledge-base-id "$(terraform output -raw knowledge_base_id)" \
  --retrieval-query "$(jq -nc --arg t "$question" '{text: $t}')" --retrieval-configuration "$config" --output json |
  jq -r '.retrievalResults | to_entries[] |
    "\(.key + 1).  score \((.value.score * 100 | round) / 100)  \(.value.metadata.doc_type)  \(.value.location.s3Location.uri | split("/") | last)"'
