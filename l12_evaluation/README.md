# 9.2 Lab L12: LLM-as-a-Judge Evaluation of a Golden Set

The hands-on lab for the lecture "Evaluating GenAI Systems". We write a golden set of six incident questions with the answers our runbook gives, and build it with Terraform, in two prompt versions: the question alone, and the question with the runbook. Two Amazon Bedrock evaluation jobs let Nova Pro judge Nova Micro's answers, and the reports show, in numbers, which version is better.

## What you'll learn

- Write a golden set: prompts with reference answers, as a JSON Lines dataset in Amazon S3
- Build two prompt versions of the same golden set with Terraform
- Start Amazon Bedrock LLM-as-a-judge evaluation jobs with the AWS CLI
- Read the correctness, completeness and helpfulness scores of each job, and the answers behind them
- Use evaluation as a regression test before you ship a prompt change

**Exam focus:** AIP-C01 task 5.1  
**Cost:** a few cents per run (judge tokens); destroyed at the end of the lab  
**Hands-on:** Builds on the lecture "Evaluating GenAI Systems".

## Files

- [`dataset.tf`](./dataset.tf)
- [`evaluate.sh`](./evaluate.sh)
- [`golden.json`](./golden.json)
- [`job.json`](./job.json)
- [`outputs.tf`](./outputs.tf)
- [`role.tf`](./role.tf)
- [`runbook.md`](./runbook.md)
- [`terraform.tf`](./terraform.tf)
- [`variables.tf`](./variables.tf)

## Run it

Needs Lab L01 (its state bucket), and `jq`.

```bash
cd l12_evaluation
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

Start the two evaluation jobs, and wait for them (about 15 minutes):

```bash
./evaluate.sh v1   # the question alone
./evaluate.sh v2   # the question with the runbook
aws bedrock list-evaluation-jobs --name-contains ops-copilot-v --query 'jobSummaries[].[jobName,status]' --output text
```

In the console, open **Amazon Bedrock → Evaluations**, and open each job's report.

Clean up: delete the jobs, then destroy.

```bash
aws bedrock batch-delete-evaluation-job --job-identifiers $(aws bedrock list-evaluation-jobs \
  --name-contains ops-copilot-v --query 'jobSummaries[].jobArn' --output text)
terraform destroy
```

## Notes

- **Set your own `expires_at`.** The date above is only an example.
- **Why the AWS CLI for the jobs?** The Terraform AWS provider has `aws_bedrock_evaluation_job`, but at the
  time of recording it rejects the task type `General` that LLM-as-a-judge jobs need. So Terraform builds the
  data and the role, and `evaluate.sh` starts the jobs from `job.json`.
- **Scores can vary a little.** The judge is a model too. Look at the size of the difference, and read the
  answers behind a score.
- **Evaluation jobs stay in the console until you delete them**, even after their results bucket is gone.

## Official documentation

- [Evaluate model performance using another LLM as a judge - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/evaluation-judge.html)
- [Create a prompt dataset for a model evaluation job that uses a model as judge](https://docs.aws.amazon.com/bedrock/latest/userguide/model-evaluation-prompt-datasets-judge.html)
- [Metrics for LLM-as-a-judge model evaluation - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/model-evaluation-metrics-llm-as-a-judge.html)
- [Reports of LLM-as-a-judge model evaluation jobs - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/model-evaluation-type-judge-reports.html)
- [Required service role permissions for creating a model evaluation job that uses…](https://docs.aws.amazon.com/bedrock/latest/userguide/judge-service-roles.html)
- [CreateEvaluationJob - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/APIReference/API_CreateEvaluationJob.html)

---
[Back to the course index](../README.md)
