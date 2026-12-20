# 4.6 Lab L04: RAG Knowledge Base: S3 Vectors, Filters, Reranking, Sync

The hands-on lab for the lectures "Amazon Bedrock Knowledge Bases" and "Advanced Retrieval". We build the knowledge base from the second one with Terraform: an Amazon Bedrock knowledge base on an Amazon S3 Vectors index, fed by runbooks and postmortems with metadata files. Then we query it with the Retrieve and RetrieveAndGenerate APIs, filter by metadata, rerank, and watch an answer go stale until we sync. About two cents per run.

## What you'll learn

- Create a knowledge base on an S3 Vectors index with Terraform, with the right non-filterable metadata keys
- Configure an S3 data source with fixed-size chunking, and metadata files for filtering
- Give the knowledge base's service role exactly what it needs, including the reranker
- Query with Retrieve and RetrieveAndGenerate, with a metadata filter and with Cohere Rerank
- See why answers go stale, and how an incremental sync fixes them

**Exam focus:** AIP-C01 tasks 1.4 and 1.5  
**Cost:** about $0.02 per run; destroyed at the end of the lab  
**Hands-on:** Builds on the lectures "Amazon Bedrock Knowledge Bases" and "Advanced Retrieval".

## Files

- [`answer.sh`](./answer.sh)
- [`ask.sh`](./ask.sh)
- [`data.tf`](./data.tf)
- [`docs/checkout-high-latency.md`](./docs/checkout-high-latency.md)
- [`docs/checkout-high-latency.md.metadata.json`](./docs/checkout-high-latency.md.metadata.json)
- [`docs/orders-db-connection-pool.md`](./docs/orders-db-connection-pool.md)
- [`docs/orders-db-connection-pool.md.metadata.json`](./docs/orders-db-connection-pool.md.metadata.json)
- [`docs/payments-api-crash-loop.md`](./docs/payments-api-crash-loop.md)
- [`docs/payments-api-crash-loop.md.metadata.json`](./docs/payments-api-crash-loop.md.metadata.json)
- [`docs/postmortem-2025-11-checkout-latency.md`](./docs/postmortem-2025-11-checkout-latency.md)
- [`docs/postmortem-2025-11-checkout-latency.md.metadata.json`](./docs/postmortem-2025-11-checkout-latency.md.metadata.json)
- [`docs/postmortem-2026-03-payments-crash-loop.md`](./docs/postmortem-2026-03-payments-crash-loop.md)
- [`docs/postmortem-2026-03-payments-crash-loop.md.metadata.json`](./docs/postmortem-2026-03-payments-crash-loop.md.metadata.json)
- [`docs/tls-certificate-rotation.md`](./docs/tls-certificate-rotation.md)
- [`docs/tls-certificate-rotation.md.metadata.json`](./docs/tls-certificate-rotation.md.metadata.json)
- [`kb.tf`](./kb.tf)
- [`outputs.tf`](./outputs.tf)
- [`sync.sh`](./sync.sh)
- [`terraform.tf`](./terraform.tf)
- [`variables.tf`](./variables.tf)
- [`vectors.tf`](./vectors.tf)

## Run it

Needs Lab L01 (its state bucket), and `jq`.

```bash
cd l04_rag_knowledge_base
export AWS_PROFILE=aip-sandbox

# the state bucket from Lab L01, passed to the backend at init
printf 'bucket = "%s"\n' "$(aws s3api list-buckets --prefix aws-genai-tfstate- \
  --query 'Buckets[0].Name' --output text)" > backend.hcl

# when this lab should be gone, in UTC: tomorrow evening (the L01 report emails you after that)
echo 'expires_at = "2026-12-31T18:00:00Z"' > terraform.tfvars

terraform init -backend-config=backend.hcl
terraform plan -out=tfplan
terraform apply tfplan

bash sync.sh                                   # the first sync: parse, chunk, embed, store

Q="what happened last time payments-api crashed after a deploy?"
bash ask.sh "$Q"                               # Retrieve: ranked chunks
bash ask.sh "$Q" --filter doc_type=postmortem  # with a metadata filter
bash ask.sh "$Q" --rerank                      # with Cohere Rerank 3.5
bash answer.sh "$Q"                            # RetrieveAndGenerate: a cited answer
```

Break it: a stale answer.

```bash
sed -i 's/--to previous/--to last-known-good/' docs/payments-api-crash-loop.md
terraform apply                                # uploads the changed runbook
bash answer.sh "how do I roll back payments-api?"   # still the old command
bash sync.sh                                   # 1 modified document
bash answer.sh "how do I roll back payments-api?"   # the new command
sed -i 's/--to last-known-good/--to previous/' docs/payments-api-crash-loop.md   # put the runbook back
```

Clean up:

```bash
terraform destroy
```

## Notes

- **Set your own `expires_at`.** The date above is only an example.
- **Cohere Rerank 3.5** is a third-party model. The first call accepts its AWS Marketplace offer, which sends you
  an email. It's pay-per-use, about $2 per 1,000 queries, with no subscription fee.
- **Sync after every change.** The knowledge base only sees changes in S3 after an ingestion job. In production,
  start one from an S3 event, as the pro tip in the video shows.

## Official documentation

- [Prerequisites for using a vector store you created for a knowledge base](https://docs.aws.amazon.com/bedrock/latest/userguide/knowledge-base-setup.html)
- [Create a service role for Amazon Bedrock Knowledge Bases - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/kb-permissions.html)
- [Permissions for reranking in Amazon Bedrock - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/rerank-prereq.html)
- [Sync your data with your Amazon Bedrock knowledge base - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/kb-data-source-sync-ingest.html)
- [Connect to Amazon S3 for your knowledge base - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/s3-data-source-connector.html)
- [Configure and customize queries and response generation - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/kb-test-config.html)
- [Retrieve - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/APIReference/API_agent-runtime_Retrieve.html)
- [RetrieveAndGenerate - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/APIReference/API_agent-runtime_RetrieveAndGenerate.html)
- [aws_bedrockagent_knowledge_base resource (Terraform AWS provider)](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/bedrockagent_knowledge_base)
- [aws_bedrockagent_data_source resource (Terraform AWS provider)](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/bedrockagent_data_source)
- [Amazon Bedrock Pricing](https://aws.amazon.com/bedrock/pricing/)

---
[Back to the course index](../README.md)
