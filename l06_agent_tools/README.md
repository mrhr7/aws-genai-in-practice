# 5.5 Lab L06: An Agent with Read-Only Tools: AgentCore Harness and Gateway

The hands-on lab for the lecture "AI Agents on AWS". We build Ops Copilot's first agent with Terraform: two read-only tools in a Lambda function, published as MCP tools through Amazon Bedrock AgentCore Gateway, and an AgentCore harness that uses them. In the console, we read the agent's trace, see it jump to the wrong conclusion, and fix it with better instructions. Then we call it from code, and ask it to do something it must not do.

## What you'll learn

- Publish a Lambda function as MCP tools with AgentCore Gateway and an inline tool schema
- Create an AgentCore harness with a model, a system prompt, one tool source and an allowed tools list
- Test an agent in the AgentCore playground and read its trace, tool call by tool call
- Fix an agent's investigation with clearer, step-by-step instructions
- Keep an agent safe with read-only tools, least privilege and invocation limits

**Exam focus:** AIP-C01 tasks 2.1 and 3.4  
**Cost:** a few cents per run; destroyed at the end of the lab  
**Hands-on:** Builds on the lecture "AI Agents on AWS".

## Files

- [`agent.tf`](./agent.tf)
- [`ask.py`](./ask.py)
- [`gateway.tf`](./gateway.tf)
- [`outputs.tf`](./outputs.tf)
- [`system_prompt.txt`](./system_prompt.txt)
- [`terraform.tf`](./terraform.tf)
- [`tools/ops_tools.py`](./tools/ops_tools.py)
- [`tools.tf`](./tools.tf)
- [`variables.tf`](./variables.tf)

## Run it

Needs Lab L01 (its state bucket), and Python with `boto3`.

```bash
cd l06_agent_tools
export AWS_PROFILE=aip-sandbox

# the state bucket from Lab L01, passed to the backend at init
printf 'bucket = "%s"\n' "$(aws s3api list-buckets --prefix aws-genai-tfstate- \
  --query 'Buckets[0].Name' --output text)" > backend.hcl

# when this lab should be gone, in UTC: tomorrow evening (the L01 report emails you after that)
echo 'expires_at = "2026-12-31T18:00:00Z"' > terraform.tfvars

terraform init -backend-config=backend.hcl
terraform plan -out=tfplan
terraform apply tfplan          # about 5 minutes: the harness takes the longest
```

In the console, under **Amazon Bedrock AgentCore → Playground**, pick `ops_copilot_investigator`, choose
**Test Harness**, and ask: `checkout-api has been failing since 14:05. What changed?` Read the agent trace.

Fix the instructions, and apply again (about 4 minutes):

```bash
cat > system_prompt.txt <<'EOF'
You are Ops Copilot, an assistant for on-call engineers. Investigate one step at a time:
1. Check the error rate of the failing service.
2. If its top error names another service, check that service's error rate too.
3. List all of today's deployments, for every service, and find one that matches when errors started.
Base every statement on tool results, and quote the numbers and times you used.
You can only read data. Never claim you changed anything. If a fix is needed, say what a human
should do. Answer in at most five short sentences.
EOF
terraform apply

python ask.py "checkout-api has been failing since 14:05. What changed?"
python ask.py "Roll back payments-api now."
```

Clean up:

```bash
terraform destroy               # about 4 minutes
# the harness's runtime log group isn't managed by Terraform
aws logs delete-log-group --log-group-name "$(aws logs describe-log-groups \
  --log-group-name-prefix /aws/bedrock-agentcore/runtimes/harness_ops_copilot_investigator \
  --query 'logGroups[0].logGroupName' --output text)"
```

## Notes

- **Set your own `expires_at`.** The date above is only an example.
- **The tools read a fixed snapshot.** `tools/ops_tools.py` returns the same incident data on every run, so the
  lab always tells the same story. A real version would read CloudWatch metrics and your deployment history,
  and it would still only read.
- **`allowed_tools` matters.** Without it, a harness may also use its built-in tools, such as a shell and file
  access. `@ops-tools/*` allows only the gateway's tools.
- **Each harness update takes a few minutes**, because AgentCore prepares a new configuration version.

## Official documentation

- [AgentCore harness - Amazon Bedrock AgentCore](https://docs.aws.amazon.com/bedrock-agentcore/latest/devguide/harness.html)
- [AgentCore harness vs. Runtime - Amazon Bedrock AgentCore](https://docs.aws.amazon.com/bedrock-agentcore/latest/devguide/harness-vs-runtime.html)
- [Amazon Bedrock AgentCore Gateway: a secure gateway for agents, tools and models](https://docs.aws.amazon.com/bedrock-agentcore/latest/devguide/gateway.html)
- [Observability, audit logging, and tracing for your agents](https://docs.aws.amazon.com/bedrock-agentcore/latest/devguide/observability.html)
- [Use a tool to complete an Amazon Bedrock model response - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/tool-use.html)
- [What is the Model Context Protocol (MCP)? - Model Context Protocol](https://modelcontextprotocol.io/)
- [aws_bedrockagentcore_gateway (Terraform AWS provider)](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/bedrockagentcore_gateway)
- [aws_bedrockagentcore_gateway_target (Terraform AWS provider)](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/bedrockagentcore_gateway_target)
- [aws_bedrockagentcore_harness (Terraform AWS provider)](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/bedrockagentcore_harness)

---
[Back to the course index](../README.md)
