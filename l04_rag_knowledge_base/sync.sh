#!/usr/bin/env bash
# Sync the data source: start an ingestion job and wait for it. The knowledge base only sees what's in S3
# after a sync, and a sync only processes documents that are new, changed or deleted since the last one.
set -euo pipefail
kb=$(terraform output -raw knowledge_base_id)
ds=$(terraform output -raw data_source_id)
job=$(aws bedrock-agent start-ingestion-job --knowledge-base-id "$kb" --data-source-id "$ds" \
  --query ingestionJob.ingestionJobId --output text)
echo "ingestion job $job started"
get() { aws bedrock-agent get-ingestion-job --knowledge-base-id "$kb" --data-source-id "$ds" \
  --ingestion-job-id "$job" --query "$1" --output "${2:-text}"; }
until [[ "$(get ingestionJob.status)" =~ ^(COMPLETE|FAILED|STOPPED)$ ]]; do sleep 5; done
get ingestionJob json | jq '{status, documents: {scanned: .statistics.numberOfDocumentsScanned,
  new: .statistics.numberOfNewDocumentsIndexed, modified: .statistics.numberOfModifiedDocumentsIndexed,
  deleted: .statistics.numberOfDocumentsDeleted, failed: .statistics.numberOfDocumentsFailed},
  metadata_files: .statistics.numberOfMetadataDocumentsScanned}'
