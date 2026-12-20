# 4.3 Lab L03: Data Prep and Vectors: Comprehend PII, Data Automation, S3 Vectors

The hands-on lab for the lectures "Data Pipelines for FMs" and "Embeddings and Vector Stores". Ops Copilot gets its knowledge: runbooks and postmortems go through a real ingest pipeline that validates them, reads a PDF with Amazon Bedrock Data Automation, masks personal data with Amazon Comprehend, and stores Titan embeddings in an Amazon S3 Vectors index. Then we search it by meaning, with a metadata filter. About two cents per run.

## What you'll learn

- Validate documents before they reach a vector store, with metadata as the gate
- Turn a PDF into clean Markdown with an Amazon Bedrock Data Automation project
- Mask personal data in postmortems with Amazon Comprehend, and keep what you need to search
- Embed chunks with Titan Text Embeddings V2 and store them in an S3 Vectors index with metadata
- Search by meaning with a metadata filter, read cosine distances, and fix an embedding dimension mismatch

**Exam focus:** AIP-C01 tasks 1.3, 1.4, 1.5 and 3.2  
**Cost:** about $0.02 per run; destroyed at the end of the lab  
**Hands-on:** Builds on the lectures "Data Pipelines for FMs" and "Embeddings and Vector Stores".

## Files

- [`bda.tf`](./bda.tf)
- [`docs/postmortems/2026-09-02-payments-down.pdf`](./docs/postmortems/2026-09-02-payments-down.pdf)
- [`docs/postmortems/2026-10-14-double-charge.md`](./docs/postmortems/2026-10-14-double-charge.md)
- [`docs/runbooks/checkout-api-high-latency.md`](./docs/runbooks/checkout-api-high-latency.md)
- [`docs/runbooks/edge-rotate-tls-certificate.md`](./docs/runbooks/edge-rotate-tls-certificate.md)
- [`docs/runbooks/payments-api-crash-loop.md`](./docs/runbooks/payments-api-crash-loop.md)
- [`docs/runbooks/payments-api-db-pool.md`](./docs/runbooks/payments-api-db-pool.md)
- [`docs/runbooks/untitled-draft.md`](./docs/runbooks/untitled-draft.md)
- [`docs.tf`](./docs.tf)
- [`ingest.py`](./ingest.py)
- [`lambda.tf`](./lambda.tf)
- [`outputs.tf`](./outputs.tf)
- [`search.py`](./search.py)
- [`set-dimensions.sh`](./set-dimensions.sh)
- [`terraform.tf`](./terraform.tf)
- [`variables.tf`](./variables.tf)
- [`vectors.tf`](./vectors.tf)

## Run it

Needs Lab L01 (its state bucket), and `jq`.

```bash
cd l03_data_prep_vectors
export AWS_PROFILE=aip-sandbox

# the state bucket from Lab L01, passed to the backend at init
printf 'bucket = "%s"\n' "$(aws s3api list-buckets --prefix aws-genai-tfstate- \
  --query 'Buckets[0].Name' --output text)" > backend.hcl

# when this lab should be gone, in UTC: tomorrow evening (the L01 report emails you after that)
echo 'expires_at = "2026-12-31T18:00:00Z"' > terraform.tfvars

terraform init -backend-config=backend.hcl
terraform plan -out=tfplan
terraform apply tfplan

# run the pipeline: validate, extract, redact, chunk, embed, store
aws lambda invoke --function-name ops-copilot-ingest out.json > /dev/null
jq . out.json

# search by meaning, then with a metadata filter
aws lambda invoke --function-name ops-copilot-search --cli-binary-format raw-in-base64-out \
  --payload '{"question": "payments-api pods keep restarting after a deploy"}' s.json > /dev/null
jq . s.json
aws lambda invoke --function-name ops-copilot-search --cli-binary-format raw-in-base64-out \
  --payload '{"question": "checkout is slow for customers", "service": "checkout-api"}' s.json > /dev/null
jq . s.json
```

Clean up:

```bash
terraform destroy
```

## Notes

- **Set your own `expires_at`.** The date above is only an example.
- **Model access:** Titan Text Embeddings V2 is enabled on first use. Bedrock Data Automation runs through the
  `us.data-automation-v1` profile, which can process a job in any US Region, so the policy allows that profile
  in every Region.
- **Your own documents:** add them to `docs/` and to the `docs` map in `docs.tf` with their `service` and
  `team`. A document without them is rejected by design.
- **Cost:** Data Automation bills per page, Comprehend per 100 characters, and Titan and S3 Vectors per use. A run
  with these seven documents costs about two cents.

## Official documentation

- [Working with S3 Vectors and vector buckets - Amazon Simple Storage Service](https://docs.aws.amazon.com/AmazonS3/latest/userguide/s3-vectors.html)
- [Metadata filtering - Amazon Simple Storage Service](https://docs.aws.amazon.com/AmazonS3/latest/userguide/s3-vectors-metadata-filtering.html)
- [Amazon Titan Text Embeddings models - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/titan-embedding-models.html)
- [Amazon Bedrock Data Automation: insights from unstructured data](https://docs.aws.amazon.com/bedrock/latest/userguide/bda.html)
- [Cross Region support required for Bedrock Data Automation - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/bda-cris.html)
- [Detecting PII entities - Amazon Comprehend](https://docs.aws.amazon.com/comprehend/latest/dg/how-pii.html)
- [DetectPiiEntities - Amazon Comprehend](https://docs.aws.amazon.com/comprehend/latest/APIReference/API_DetectPiiEntities.html)
- [aws_s3vectors_index resource (Terraform AWS provider)](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3vectors_index)
- [aws_bedrockdataautomation_project resource (Terraform AWS provider)](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/bedrockdataautomation_project)
- [Manage resource drift | Terraform | HashiCorp Developer](https://developer.hashicorp.com/terraform/tutorials/state/resource-drift)
- [S3 Pricing](https://aws.amazon.com/s3/pricing/)
- [Amazon Comprehend Pricing](https://aws.amazon.com/comprehend/pricing/)

---
[Back to the course index](../README.md)
