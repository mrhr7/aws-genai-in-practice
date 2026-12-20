# 9.6 Lab L14: Capstone: a Prompt Pipeline with a Quality Gate

The capstone lab for the lecture "Capstone Architecture Review". Terraform builds a delivery pipeline for Ops Copilot's prompt with AWS CodePipeline and CodeBuild. Every change runs a quality gate first: Nova Micro answers our golden set with the new prompt, Nova Pro judges the answers, and the pipeline deploys the prompt only if the score passes. We ship a risky change, and watch the gate stop it.

## What you'll learn

- Build a CodePipeline with a source, a quality gate and a deploy stage, with Terraform
- Run a golden-set evaluation with an LLM judge as a CodeBuild step that can fail the pipeline
- Deploy a prompt as configuration, to AWS Systems Manager Parameter Store
- Read a failed gate in the CodePipeline console, and its build log
- Retry throttled Bedrock calls with adaptive backoff

**Exam focus:** AIP-C01 tasks 2.3 and 5.1  
**Cost:** a few cents per run (CodeBuild minutes and judge tokens); destroyed at the end of the lab  
**Hands-on:** Builds on the lecture "Capstone Architecture Review".

## Files

- [`app.tf`](./app.tf)
- [`outputs.tf`](./outputs.tf)
- [`pipeline.tf`](./pipeline.tf)
- [`roles.tf`](./roles.tf)
- [`ship.sh`](./ship.sh)
- [`source/buildspec-deploy.yml`](./source/buildspec-deploy.yml)
- [`source/buildspec-gate.yml`](./source/buildspec-gate.yml)
- [`source/gate.py`](./source/gate.py)
- [`source/golden.json`](./source/golden.json)
- [`source/prompt.txt`](./source/prompt.txt)
- [`source/runbook.md`](./source/runbook.md)
- [`terraform.tf`](./terraform.tf)
- [`variables.tf`](./variables.tf)
- [`watch.sh`](./watch.sh)

## Run it

Needs Lab L01 (its state bucket).

```bash
cd l14_capstone_pipeline
export AWS_PROFILE=aip-sandbox

# the state bucket from Lab L01, passed to the backend at init
printf 'bucket = "%s"\n' "$(aws s3api list-buckets --prefix aws-genai-tfstate- \
  --query 'Buckets[0].Name' --output text)" > backend.hcl

# when this lab should be gone, in UTC: tomorrow evening (the L01 report emails you after that)
echo 'expires_at = "2026-12-31T18:00:00Z"' > terraform.tfvars

terraform init -backend-config=backend.hcl
terraform plan -out=tfplan
terraform apply tfplan
./watch.sh        # the first run ships today's prompt
```

Change `source/prompt.txt`, then ship it and watch the gate:

```bash
./ship.sh && ./watch.sh
```

In the console, open **CodePipeline → ops-copilot**, then the Gate stage's log, and **Systems Manager →
Parameter Store → /ops-copilot/system-prompt**.

Clean up: `terraform destroy`.

## Notes

- **Set your own `expires_at`.** The date above is only an example.
- **The pipeline starts a run as soon as it's created.** `time_sleep` waits 20 seconds for the new IAM
  permissions first, so that run doesn't fail.
- **The pipeline role needs `s3:GetObjectVersionTagging`** because the source object has tags (from
  `default_tags`), and CodePipeline copies them.
- **The judge is a model too.** Scores vary a little between runs. Keep a margin between a good prompt's score
  and the threshold.

## Official documentation

- [What is AWS CodePipeline? - AWS CodePipeline](https://docs.aws.amazon.com/codepipeline/latest/userguide/welcome.html)
- [Amazon S3 source action reference - AWS CodePipeline](https://docs.aws.amazon.com/codepipeline/latest/userguide/action-reference-S3.html)
- [AWS CodeBuild build and test action reference - AWS CodePipeline](https://docs.aws.amazon.com/codepipeline/latest/userguide/action-reference-CodeBuild.html)
- [Build specification reference for CodeBuild - AWS CodeBuild](https://docs.aws.amazon.com/codebuild/latest/userguide/build-spec-ref.html)
- [AWS Systems Manager Parameter Store - AWS Systems Manager](https://docs.aws.amazon.com/systems-manager/latest/userguide/systems-manager-parameter-store.html)
- [Evaluate model performance using another LLM as a judge - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/evaluation-judge.html)

---
[Back to the course index](../README.md)
