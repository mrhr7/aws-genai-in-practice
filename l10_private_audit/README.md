# 7.5 Lab L10: A Private Path to Bedrock (VPC Endpoint, KMS, CloudTrail)

The hands-on lab for the lectures "Data Security and Privacy" and "Governance and Responsible AI". We move Ops Copilot's ask function into a private subnet with no route to the internet, and watch it fail to reach Bedrock. Then we add an interface VPC endpoint with an endpoint policy that allows only one model, encrypt the function's logs with our own KMS key, and read the audit trail of every call in CloudTrail.

## What you'll learn

- Run a Lambda function in a private subnet with no internet gateway and no NAT gateway
- Reach Amazon Bedrock privately with a bedrock-runtime interface VPC endpoint and private DNS
- Allow only one model through the endpoint with a VPC endpoint policy, even when IAM allows more
- Encrypt CloudWatch Logs with a customer managed KMS key, scoped to one log group
- Prove the private path in CloudTrail: the source IP and the VPC endpoint ID of each Bedrock call

**Exam focus:** AIP-C01 tasks 3.2 and 3.3  
**Cost:** a few cents per run (the interface endpoint bills by the hour); destroyed at the end of the lab  
**Hands-on:** Builds on the lectures "Data Security and Privacy" and "Governance and Responsible AI".

## Files

- [`ask.py`](./ask.py)
- [`ask.sh`](./ask.sh)
- [`endpoint.tf`](./endpoint.tf)
- [`function.tf`](./function.tf)
- [`keys.tf`](./keys.tf)
- [`network.tf`](./network.tf)
- [`outputs.tf`](./outputs.tf)
- [`terraform.tf`](./terraform.tf)
- [`variables.tf`](./variables.tf)

## Run it

Needs Lab L01 (its state bucket), and `jq`.

```bash
cd l10_private_audit
export AWS_PROFILE=aip-sandbox

# the state bucket from Lab L01, passed to the backend at init
printf 'bucket = "%s"\n' "$(aws s3api list-buckets --prefix aws-genai-tfstate- \
  --query 'Buckets[0].Name' --output text)" > backend.hcl

# when this lab should be gone, in UTC: tomorrow evening (the L01 report emails you after that)
echo 'expires_at = "2026-12-31T18:00:00Z"' > terraform.tfvars

terraform init -backend-config=backend.hcl
terraform plan -out=tfplan
terraform apply tfplan

./ask.sh "In one sentence, what is an interface VPC endpoint?"   # times out: no way out of the subnet
```

Add the endpoint, and ask again:

```bash
echo 'private_endpoint = true' >> terraform.tfvars
terraform plan -out=tfplan
terraform apply tfplan

./ask.sh "In one sentence, what is an interface VPC endpoint?"
./ask.sh "In one sentence, what is an interface VPC endpoint?" amazon.nova-lite-v1:0   # denied by the endpoint policy
```

In the console, open **VPC → Endpoints**, **CloudWatch → Log groups → /aws/lambda/ops-copilot-private-ask**
and **KMS → Customer managed keys → ops-copilot-logs**. After about five minutes, open **CloudTrail → Event
history** and filter by the user name `ops-copilot-private-ask`.

Clean up:

```bash
terraform destroy
```

## Notes

- **Set your own `expires_at`.** The date above is only an example.
- **Creating takes a while.** A Lambda function in a VPC gets its own network interface in the subnet, and the
  interface endpoint takes a minute or two to create and to delete.
- **The KMS key isn't deleted right away.** KMS schedules the deletion, here after seven days, and a key
  pending deletion can't be used.
- **CloudTrail needs a few minutes.** Events show up in Event history about five minutes after the call, and
  they stay there for 90 days, after the resources are gone.

## Official documentation

- [Interface VPC endpoints (AWS PrivateLink) for Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/vpc-interface-endpoints.html)
- [Control access to VPC endpoints using endpoint policies](https://docs.aws.amazon.com/vpc/latest/privatelink/vpc-endpoints-access.html)
- [Access AWS services through AWS PrivateLink - Amazon Virtual Private Cloud](https://docs.aws.amazon.com/vpc/latest/privatelink/privatelink-access-aws-services.html)
- [Giving Lambda Event Functions access to resources in an Amazon VPC - AWS Lambda](https://docs.aws.amazon.com/lambda/latest/dg/configuration-vpc.html)
- [Encrypt log data in CloudWatch Logs using AWS Key Management Service](https://docs.aws.amazon.com/AmazonCloudWatch/latest/logs/encrypt-log-data-kms.html)
- [Key policies in AWS KMS - AWS Key Management Service](https://docs.aws.amazon.com/kms/latest/developerguide/key-policies.html)
- [Monitor Amazon Bedrock API calls using CloudTrail - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/logging-using-cloudtrail.html)
- [Working with CloudTrail event history - AWS CloudTrail](https://docs.aws.amazon.com/awscloudtrail/latest/userguide/view-cloudtrail-events.html)
- [aws_vpc_endpoint (Terraform AWS provider)](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc_endpoint)

---
[Back to the course index](../README.md)
