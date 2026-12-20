# 5.7 Lab L07: An Agent in Code on AgentCore Runtime, with AgentCore Memory

The hands-on lab for the lecture "Agentic AI with Strands Agents, MCP and Amazon Bedrock AgentCore". We write Ops Copilot's chat agent in Python with Strands Agents, package it, and host it on Amazon Bedrock AgentCore Runtime with Terraform. In the console, we test a conversation with a session ID, stop the session, and watch the agent forget everything. Then we add AgentCore Memory, and the conversation survives.

## What you'll learn

- Package a Strands agent for AgentCore Runtime as a code zip in S3, built for Linux on ARM64
- Host it with Terraform: a runtime, its role, its versions and the DEFAULT endpoint
- Test a runtime agent in the console with a session ID and a JSON payload
- See why a session's microVM can't hold state, and keep conversations in AgentCore Memory
- Read a memory's events, expiry and long-term strategies in the console

**Exam focus:** AIP-C01 task 2.1  
**Cost:** a few cents per run; destroyed at the end of the lab  
**Hands-on:** Builds on the lecture "Agentic AI with Strands Agents, MCP and Amazon Bedrock AgentCore".

## Files

- [`agent/main.py`](./agent/main.py)
- [`agent/ops_data.py`](./agent/ops_data.py)
- [`agent/requirements.txt`](./agent/requirements.txt)
- [`agent.tf`](./agent.tf)
- [`ask.py`](./ask.py)
- [`build.sh`](./build.sh)
- [`code.tf`](./code.tf)
- [`memory.tf`](./memory.tf)
- [`outputs.tf`](./outputs.tf)
- [`terraform.tf`](./terraform.tf)
- [`variables.tf`](./variables.tf)

## Run it

Needs Lab L01 (its state bucket), Python with `pip` and `boto3`, and a Linux or macOS shell for `build.sh`
(on Windows, use WSL).

```bash
cd l07_agent_runtime_memory
export AWS_PROFILE=aip-sandbox

# the state bucket from Lab L01, passed to the backend at init
printf 'bucket = "%s"\n' "$(aws s3api list-buckets --prefix aws-genai-tfstate- \
  --query 'Buckets[0].Name' --output text)" > backend.hcl

# when this lab should be gone, in UTC: tomorrow evening (the L01 report emails you after that)
echo 'expires_at = "2026-12-31T18:00:00Z"' > terraform.tfvars

./build.sh                      # our code and its libraries, for Linux on ARM64, in build/agent.zip
terraform init -backend-config=backend.hcl
terraform plan -out=tfplan
terraform apply tfplan
```

In the console, under **Amazon Bedrock AgentCore → Agents**, open `ops_copilot_chat` and choose **Test agent**.
Enter a session ID with at least 33 characters, such as `incident-2026-12-06-1405-checkout-api`, and run
`{"prompt": "checkout-api has been failing since 14:05. What changed?"}`, then
`{"prompt": "Which version was deployed, and who deployed it?"}` in the same session.

Stop the session, and ask again:

```bash
python ask.py incident-2026-12-06-1405-checkout-api --stop
python ask.py incident-2026-12-06-1405-checkout-api "Which version was deployed, and who deployed it?"
```

Add AgentCore Memory (about 4 minutes), and repeat the test with a new session ID:

```bash
echo 'use_memory = true' >> terraform.tfvars
terraform apply
```

Clean up:

```bash
terraform destroy
# the runtime's log group isn't managed by Terraform
aws logs delete-log-group --log-group-name "$(aws logs describe-log-groups \
  --log-group-name-prefix /aws/bedrock-agentcore/runtimes/ops_copilot_chat \
  --query 'logGroups[0].logGroupName' --output text)"
```

## Notes

- **Set your own `expires_at`.** The date above is only an example.
- **Why `build.sh`?** AgentCore Runtime runs on Linux on ARM64 by default. Some libraries contain compiled
  code, so pip downloads the ARM64 builds with `--platform manylinux2014_aarch64`, even on an x86 laptop.
- **Session IDs need at least 33 characters.** Requests with the same session ID go to the same microVM, and
  to the same conversation in AgentCore Memory.
- **The tools read a fixed snapshot**, the same incident data as Lab L06, so the lab always tells the same
  story.
- **Short-term memory only.** The memory has no long-term strategies, so it stores events and never extracts
  facts or summaries. That keeps the lab simple and cheap.

## Official documentation

- [Host agent or tools with Amazon Bedrock AgentCore Runtime](https://docs.aws.amazon.com/bedrock-agentcore/latest/devguide/agents-tools-runtime.html)
- [Use isolated sessions for agents - Amazon Bedrock AgentCore](https://docs.aws.amazon.com/bedrock-agentcore/latest/devguide/runtime-sessions.html)
- [Direct code deployment for Python - Amazon Bedrock AgentCore](https://docs.aws.amazon.com/bedrock-agentcore/latest/devguide/runtime-get-started-code-deploy-python.html)
- [Add memory to your Amazon Bedrock AgentCore agent - Amazon Bedrock AgentCore](https://docs.aws.amazon.com/bedrock-agentcore/latest/devguide/memory.html)
- [Strands Agents SDK - Amazon Bedrock AgentCore](https://docs.aws.amazon.com/bedrock-agentcore/latest/devguide/strands-sdk-memory.html)
- [Strands Agents | The open source toolkit for production AI agents](https://strandsagents.com/latest/)
- [aws_bedrockagentcore_agent_runtime (Terraform AWS provider)](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/bedrockagentcore_agent_runtime)
- [aws_bedrockagentcore_memory (Terraform AWS provider)](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/bedrockagentcore_memory)

---
[Back to the course index](../README.md)
