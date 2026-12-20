# 5.3 Lab L05: Prompt Management and Bedrock Flows: Versions and Aliases

The hands-on lab for the lectures "Prompt Engineering and Amazon Bedrock Prompt Management" and "Amazon Bedrock Flows and Conversational Systems". We build Ops Copilot's alert-triage flow: three prompts in Amazon Bedrock Prompt Management and a flow that pages for an outage and opens a ticket for everything else. We test it in the console, release it with an alias, and break production with a one-word typo. Then we fix the release process with prompt versions, so the same typo can't reach production again.

## What you'll learn

- Create prompts with variables, a model and inference settings in Prompt Management with Terraform
- Build a flow with prompt nodes and a condition node, and read it in the flow builder
- Test a prompt and a flow in the console, and read the flow's trace
- Release a flow with a version and an alias, and call the alias from code
- Pin prompt versions in flow nodes, so a prompt edit can't break production

**Exam focus:** AIP-C01 task 1.6  
**Cost:** under one cent per run; destroyed at the end of the lab  
**Hands-on:** Builds on the lectures "Prompt Engineering and Amazon Bedrock Prompt Management" and "Amazon Bedrock Flows and Conversational Systems".

## Files

- [`flow.tf`](./flow.tf)
- [`outputs.tf`](./outputs.tf)
- [`prompts.tf`](./prompts.tf)
- [`terraform.tf`](./terraform.tf)
- [`triage.py`](./triage.py)
- [`variables.tf`](./variables.tf)

## Run it

Needs Lab L01 (its state bucket), and Python with `boto3`.

```bash
cd l05_prompts_flows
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

In the console, under **Amazon Bedrock → Flows → alert-triage**: test the flow in the flow builder, then
**Create alias** named `prod`, with **Prepare and create a new version**. Then call it like an application:

```bash
python triage.py "build-runner-3: disk usage at 82% for 30 minutes, no customer impact"          # TicketOut
python triage.py "checkout-api: 100% of card payments failing for 6 minutes, customers cannot check out"  # PageOut
```

Break it: a teammate's typo in the ticket prompt.

```bash
sed -i "35s/{{alarm}}/{{alert}}/" prompts.tf && terraform apply
python triage.py "build-runner-3: disk usage at 82% for 30 minutes, no customer impact"   # FAILED
sed -i "35s/{{alert}}/{{alarm}}/" prompts.tf && terraform apply                       # undo it
```

Fix it: in **Prompt Management**, open each of the three prompts and choose **Create version**. Then pin the
flow to version 1 of every prompt:

```bash
echo 'prompt_version = 1' >> terraform.tfvars
terraform plan -out=tfplan      # three prompt_arn values end in :1
terraform apply tfplan
```

In the console, on the flow's **Aliases** tab, edit `prod` and choose **Prepare and create a new version**. Now the
same typo stays in the prompt's draft, and production keeps working.

Clean up (the alias was made in the console, so delete it first):

```bash
FLOW=$(terraform output -raw flow_id)
aws bedrock-agent delete-flow-alias --flow-identifier $FLOW --alias-identifier \
  $(aws bedrock-agent list-flow-aliases --flow-identifier $FLOW --query "flowAliasSummaries[?name=='prod'].id" --output text)
terraform destroy
```

## Notes

- **Set your own `expires_at`.** The date above is only an example.
- **The AWS CLI has no `invoke-flow`.** InvokeFlow returns an event stream, so `triage.py` uses boto3.
- **Prefer the CLI to the console?** The same release steps are `create-prompt-version`, `prepare-flow`,
  `create-flow-version`, and `create-flow-alias` or `update-flow-alias`, all under `aws bedrock-agent`. A release
  pipeline runs them after the tests pass.
- **Terraform and aliases.** The AWS provider manages prompts and flows, but not their versions or aliases. That's
  why this lab creates them in the console, and deletes the alias before `terraform destroy`.

## Official documentation

- [Construct and store reusable prompts with Prompt management in Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/prompt-management.html)
- [Create a prompt using Prompt management - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/prompt-management-create.html)
- [Deploy a prompt to your application using versions in Prompt management](https://docs.aws.amazon.com/bedrock/latest/userguide/prompt-management-deploy.html)
- [Build an end-to-end generative AI workflow with Amazon Bedrock Flows](https://docs.aws.amazon.com/bedrock/latest/userguide/flows.html)
- [Node types for your flow - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/flows-nodes.html)
- [Deploy a flow to your application using versions and aliases - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/flows-deploy.html)
- [Track each step in your flow by viewing its trace in Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/flows-trace.html)
- [Create a service role for Amazon Bedrock Flows in Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/flows-permissions.html)
- [InvokeFlow - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/APIReference/API_agent-runtime_InvokeFlow.html)
- [aws_bedrockagent_prompt (Terraform AWS provider)](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/bedrockagent_prompt)
- [aws_bedrockagent_flow (Terraform AWS provider)](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/bedrockagent_flow)

---
[Back to the course index](../README.md)
