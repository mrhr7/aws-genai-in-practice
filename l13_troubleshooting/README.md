# 9.4 Lab L13: Troubleshooting Bedrock Calls: Break It, Read It, Fix It

The hands-on lab for the lecture "Troubleshooting GenAI". We break Ops Copilot on purpose, four times, and fix it each time. Too much context, an output limit that cuts the answer off, a tool schema Bedrock rejects, and an IAM policy that denies a cross-Region inference profile. Every drill starts from the real error message.

## What you'll learn

- Recognize a context window overflow from its ValidationException, and fix it by sending less
- Check the stop reason, and tell a complete answer from one cut off by maxTokens
- Read a tool schema validation error, and fix the JSON schema
- Grant IAM access to a cross-Region inference profile, and the model in every Region it uses
- Decide from the error name whether a retry can help

**Exam focus:** AIP-C01 task 5.2  
**Cost:** less than a cent per run (a few small Nova Micro calls); destroyed at the end of the lab  
**Hands-on:** Builds on the lecture "Troubleshooting GenAI".

## Files

- [`drill.py`](./drill.py)
- [`outputs.tf`](./outputs.tf)
- [`role.tf`](./role.tf)
- [`runbook.md`](./runbook.md)
- [`terraform.tf`](./terraform.tf)
- [`variables.tf`](./variables.tf)

## Run it

Needs Lab L01 (its state bucket), and Python with `boto3`.

```bash
cd l13_troubleshooting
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

Run each drill, then its fix:

```bash
python drill.py long;  python drill.py long --fix    # context window overflow
python drill.py short; python drill.py short --fix   # answer cut off by maxTokens
python drill.py tool;  python drill.py tool --fix    # tool schema rejected
python drill.py profile                              # access denied on the inference profile
terraform apply -var cross_region=true               # the fix: allow the profile
python drill.py profile
```

Clean up: `terraform destroy`.

## Notes

- **Set your own `expires_at`.** The date above is only an example.
- **`drill.py` runs as the lab's role**, `ops-copilot-app`, so its errors come from that role's policy, not from
  your own permissions.
- **The fix for the profile drill is in Terraform**, `cross_region = true`. Run the drill again after the apply.
  IAM changes can take a few seconds to apply.

## Official documentation

- [Troubleshooting Amazon Bedrock API Error Codes - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/troubleshooting-api-error-codes.html)
- [Using the Converse API (moved) - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/conversation-inference-call.html)
- [Call a tool with the Converse API or InvokeModel - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/tool-use-inference-call.html)
- [Route model inference requests across AWS Regions with cross-Region inference](https://docs.aws.amazon.com/bedrock/latest/userguide/cross-region-inference.html)
- [Prerequisites for inference profiles - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/inference-profiles-prereq.html)
- [Converse - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/APIReference/API_runtime_Converse.html)

---
[Back to the course index](../README.md)
