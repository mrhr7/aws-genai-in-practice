# 8.4 Lab L11: Invocation Logs, Dashboard and Prompt Caching

The hands-on lab for the lectures "Cost Optimization", "Performance Optimization" and "Monitoring GenAI". We turn on Amazon Bedrock model invocation logging, tag every model call with the investigation it belongs to, and count the tokens of each investigation with a saved Logs Insights query. Then we add a prompt cache point after Ops Copilot's long runbook, and watch most of the input tokens move to the cache, in the terminal, in the logs and on a CloudWatch dashboard.

## What you'll learn

- Turn on Bedrock model invocation logging to CloudWatch Logs with Terraform
- Tag model calls with requestMetadata, and find them in the invocation logs
- Count tokens per investigation with a saved CloudWatch Logs Insights query
- Build a CloudWatch dashboard from Bedrock's own metrics: calls, latency and tokens
- Cache a long, repeated system prompt with a Converse cache point, and measure the effect

**Exam focus:** AIP-C01 tasks 4.1 and 4.3  
**Cost:** a fraction of a cent per run; destroyed at the end of the lab  
**Hands-on:** Builds on the lectures "Cost Optimization", "Performance Optimization" and "Monitoring GenAI".

## Files

- [`dashboard.tf`](./dashboard.tf)
- [`investigate.py`](./investigate.py)
- [`logging.tf`](./logging.tf)
- [`outputs.tf`](./outputs.tf)
- [`query.tf`](./query.tf)
- [`runbook.md`](./runbook.md)
- [`terraform.tf`](./terraform.tf)
- [`variables.tf`](./variables.tf)

## Run it

Needs Lab L01 (its state bucket), and Python with `boto3`.

```bash
cd l11_observe_cache
export AWS_PROFILE=aip-sandbox

# the state bucket from Lab L01, passed to the backend at init
printf 'bucket = "%s"\n' "$(aws s3api list-buckets --prefix aws-genai-tfstate- \
  --query 'Buckets[0].Name' --output text)" > backend.hcl

# when this lab should be gone, in UTC: tomorrow evening (the L01 report emails you after that)
echo 'expires_at = "2026-12-31T18:00:00Z"' > terraform.tfvars

terraform init -backend-config=backend.hcl
terraform plan -out=tfplan
terraform apply tfplan
```

Run one investigation without the cache, and two with it:

```bash
python investigate.py INC-101
python investigate.py INC-102 --cache
python investigate.py INC-103 --cache
```

In the console, open **CloudWatch → Log groups → /ops-copilot/bedrock-invocations**, then **Logs Insights →
Saved queries → ops-copilot/tokens-per-investigation** (select the log group and run it), and **Dashboards →
ops-copilot**.

Clean up:

```bash
terraform destroy
```

## Notes

- **Set your own `expires_at`.** The date above is only an example.
- **Invocation logging is one setting per account and Region.** If your account already logs model calls
  somewhere else, `terraform apply` replaces that setting, and `terraform destroy` turns logging off.
- **The cache lives for five minutes.** Each cache hit resets the timer. Wait five minutes and run
  `--cache` again, and the first question writes the cache again.
- **Nova needs at least 1,000 tokens before a cache point.** A shorter prefix isn't cached.
- **Metrics arrive a few minutes late.** The dashboard shows the last 15 minutes. Wait a few minutes after
  the investigations, or pick a longer time range at the top of the dashboard.

## Official documentation

- [Monitor model invocation using CloudWatch Logs and Amazon S3 - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/model-invocation-logging.html)
- [Prompt caching for faster model inference - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/prompt-caching.html)
- [Monitor the bedrock-runtime endpoint - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/monitoring.html)
- [Converse - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/APIReference/API_runtime_Converse.html)
- [Analyzing log data with CloudWatch Logs Insights - Amazon CloudWatch Logs](https://docs.aws.amazon.com/AmazonCloudWatch/latest/logs/AnalyzingLogData.html)
- [CloudWatch Logs Insights language query syntax - Amazon CloudWatch Logs](https://docs.aws.amazon.com/AmazonCloudWatch/latest/logs/CWL_QuerySyntax.html)
- [Using Amazon CloudWatch dashboards - Amazon CloudWatch](https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/CloudWatch_Dashboards.html)
- [aws_bedrock_model_invocation_logging_configuration (Terraform AWS provider)](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/bedrock_model_invocation_logging_configuration)

---
[Back to the course index](../README.md)
