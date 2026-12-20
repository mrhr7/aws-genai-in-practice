# 3.3 Lab L02: First Bedrock App: Converse, AppConfig, Inference Profile

The hands-on lab for the lecture "Choosing Models on Bedrock". Ops Copilot makes its first Amazon Bedrock call: a Lambda function turns a CloudWatch alarm into a three-line summary for the on-call engineer. The model ID lives in AWS AppConfig, so you switch models without a redeploy, and an IAM policy decides which models are allowed. One run costs less than a cent.

## What you'll learn

- Create an application inference profile that copies a cross-Region profile, to track one app's usage and cost
- Keep the model ID in AWS AppConfig, with a JSON Schema validator and a deployment strategy
- Call the Converse API from Lambda, with an IAM policy scoped to the model in every Region it runs in
- Switch the model at run time, read the AccessDeniedException, and roll back
- Store Terraform state in the Lab L01 bucket with a partial backend configuration

**Exam focus:** AIP-C01 tasks 1.2, 3.2 and 4.1  
**Cost:** less than $0.01 per run; destroyed at the end of the lab

## Files

- [`alarm.json`](./alarm.json)
- [`appconfig.tf`](./appconfig.tf)
- [`bedrock.tf`](./bedrock.tf)
- [`lambda.tf`](./lambda.tf)
- [`outputs.tf`](./outputs.tf)
- [`rollback-model.sh`](./rollback-model.sh)
- [`summarize.py`](./summarize.py)
- [`switch-model.sh`](./switch-model.sh)
- [`terraform.tf`](./terraform.tf)
- [`variables.tf`](./variables.tf)

## Run it

Needs Lab L01 (its state bucket), and `jq`.

```bash
cd l02_first_bedrock_app
export AWS_PROFILE=aip-sandbox

# the state bucket from Lab L01, passed to the backend at init
printf 'bucket = "%s"\n' "$(aws s3api list-buckets --prefix aws-genai-tfstate- \
  --query 'Buckets[0].Name' --output text)" > backend.hcl

# when this lab should be gone, in UTC: tomorrow evening (the L01 report emails you after that)
echo 'expires_at = "2026-12-31T18:00:00Z"' > terraform.tfvars

terraform init -backend-config=backend.hcl
terraform plan -out=tfplan
terraform apply tfplan

# the first call
aws lambda invoke --function-name ops-copilot-summarize --payload fileb://alarm.json out.json > /dev/null
jq . out.json
```

Break it, then roll back:

```bash
bash switch-model.sh us.amazon.nova-lite-v1:0     # a new AppConfig version: Nova Lite
sleep 16                                            # the function polls AppConfig every 15 seconds
aws lambda invoke --function-name ops-copilot-summarize --payload fileb://alarm.json out.json > /dev/null
jq -r .errorMessage out.json                        # AccessDeniedException: IAM allows only our profile

bash rollback-model.sh                              # deploy version 1 again, delete the others
```

Clean up:

```bash
terraform destroy
```

## Notes

- **Set your own `expires_at`.** The date above is only an example.
- **Destroy within the hour, or roll back first.** AppConfig won't delete a configuration profile that still has
  versions Terraform doesn't manage, so run `rollback-model.sh` before `terraform destroy` if you switched the
  model. AppConfig deletion protection can also block deleting an environment or profile that was read in the
  last hour, unless it was created in the past hour. If it does, wait an hour, or delete it in the console.
- **Model access:** Amazon Nova models are enabled on first use. If your account or organization denies
  `bedrock:InvokeModel`, the first call fails with AccessDeniedException.

## Official documentation

- [Inference using Converse API - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/conversation-inference.html)
- [Set up a model invocation resource using inference profiles - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/inference-profiles.html)
- [Create an application inference profile - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/inference-profiles-create.html)
- [Prerequisites for inference profiles - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/inference-profiles-prereq.html)
- [Route model inference requests across AWS Regions with cross-Region inference](https://docs.aws.amazon.com/bedrock/latest/userguide/cross-region-inference.html)
- [What is AWS AppConfig? - AWS AppConfig](https://docs.aws.amazon.com/appconfig/latest/userguide/what-is-appconfig.html)
- [Understanding validators - AWS AppConfig](https://docs.aws.amazon.com/appconfig/latest/userguide/appconfig-creating-configuration-and-profile-validators.html)
- [Working with deployment strategies - AWS AppConfig](https://docs.aws.amazon.com/appconfig/latest/userguide/appconfig-creating-deployment-strategy.html)
- [Retrieving configuration data without AWS AppConfig Agent - AWS AppConfig](https://docs.aws.amazon.com/appconfig/latest/userguide/about-data-plane.html)
- [Using AWS AppConfig Agent with AWS Lambda - AWS AppConfig](https://docs.aws.amazon.com/appconfig/latest/userguide/appconfig-integration-lambda-extensions.html)
- [Configuring AWS AppConfig deletion protection - AWS AppConfig](https://docs.aws.amazon.com/appconfig/latest/userguide/deletion-protection.html)
- [aws_bedrock_inference_profile resource (Terraform AWS provider)](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/bedrock_inference_profile)
- [aws_appconfig_deployment resource (Terraform AWS provider)](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/appconfig_deployment)
- [Backend Type: s3 | Terraform | HashiCorp Developer](https://developer.hashicorp.com/terraform/language/backend/s3)
- [Amazon Bedrock Pricing](https://aws.amazon.com/bedrock/pricing/)

---
[Back to the course index](../README.md)
