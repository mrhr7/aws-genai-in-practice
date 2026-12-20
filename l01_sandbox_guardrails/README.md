# 2.3 Lab L01: Terraform Sandbox Guardrails: Budgets, Alerts, State

The hands-on lab for the lectures "AWS Budgets, Cost Anomaly Detection and Spend Limits for GenAI" and "Sandbox Account". You write the Terraform for the guards that every later lab relies on, apply it to your sandbox account, break it on purpose, and check the result with the AWS CLI and in the console. Running cost: effectively zero per month.

## What you'll learn

- Create an AWS Budgets budget with three alerts, and a Cost Anomaly Detection daily summary
- Build a versioned, locked-down S3 bucket for Terraform remote state
- Email a daily report of any course resource past its ExpiresAt tag (EventBridge Scheduler, Lambda, SNS)
- Read and fix a Terraform variable validation error
- Verify what Terraform created with the AWS CLI and in the AWS Console

**Exam focus:** AIP-C01 tasks 3.2, 4.1 and 4.3  
**Cost:** about $0.00 to $0.02 per month; kept for the whole course

## Files

- [`anomaly.tf`](./anomaly.tf)
- [`budget.tf`](./budget.tf)
- [`leftovers.py`](./leftovers.py)
- [`leftovers.tf`](./leftovers.tf)
- [`outputs.tf`](./outputs.tf)
- [`state.tf`](./state.tf)
- [`terraform.tf`](./terraform.tf)
- [`variables.tf`](./variables.tf)

## Run it

```bash
cd l01_sandbox_guardrails
aws sso login --profile aip-sandbox      # or: aws login --profile aip-sandbox
export AWS_PROFILE=aip-sandbox

# your own alert address; every alert in the course goes here
echo 'alert_email = "you@example.com"' > terraform.tfvars

terraform init
terraform plan -out=tfplan
terraform apply tfplan
terraform output
```

Then confirm the subscription in the "AWS Notification - Subscription Confirmation" email. Nothing arrives
until you do.

## Notes

- **This lab stays deployed** for the whole course. It costs about $0.00 to $0.02 a month.
- **Its state is local**, in `terraform.tfstate` in this folder, because the bucket it creates can't hold the
  state of the configuration that creates it. Keep a copy of that file somewhere safe: it's Terraform's only
  record of these resources.
- **Already have an AWS managed "AWS services" anomaly monitor?** Reuse it instead of creating a second one:
  add `existing_anomaly_monitor_arn = "arn:aws:ce::<account>:anomalymonitor/<id>"` to `terraform.tfvars`.
- **Test the leftover report** by hand: `aws lambda invoke --function-name aws-genai-leftovers out.json`.
- **At the end of the course**, run `terraform destroy`. The state bucket is versioned, so empty it first
  (all versions), or the bucket can't be deleted.

## Official documentation

- [aws_budgets_budget resource - Terraform AWS provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/budgets_budget)
- [aws_ce_anomaly_monitor resource - Terraform AWS provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ce_anomaly_monitor)
- [aws_ce_anomaly_subscription resource - Terraform AWS provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ce_anomaly_subscription)
- [aws_scheduler_schedule resource - Terraform AWS provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/scheduler_schedule)
- [Backend Type: s3 | Terraform | HashiCorp Developer](https://developer.hashicorp.com/terraform/language/backend/s3)
- [Managing your costs with AWS Budgets - AWS Cost Management](https://docs.aws.amazon.com/cost-management/latest/userguide/budgets-managing-costs.html)
- [Getting started with AWS Cost Anomaly Detection - AWS Cost Management](https://docs.aws.amazon.com/cost-management/latest/userguide/getting-started-ad.html)
- [GetResources - Resource Groups Tagging API](https://docs.aws.amazon.com/resourcegroupstagging/latest/APIReference/API_GetResources.html)
- [What is Amazon EventBridge Scheduler? - EventBridge Scheduler](https://docs.aws.amazon.com/scheduler/latest/UserGuide/what-is-scheduler.html)
- [AWS Budgets Pricing - Amazon Web Services](https://aws.amazon.com/aws-cost-management/aws-budgets/pricing/)

---
[Back to the course index](../README.md)
