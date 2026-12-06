# AWS GenAI in Practice

**Hands-on lab code and lecture resources for the AWS Certified Generative AI Developer – Professional (AIP-C01)
exam.** Build Ops Copilot, an AI incident assistant on Amazon Bedrock, one lab at a time, with Terraform and Python.

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](./LICENSE)
![Exam: AIP-C01](https://img.shields.io/badge/exam-AIP--C01-orange.svg)
![Terraform 1.13+](https://img.shields.io/badge/terraform-1.13%2B-7B42BC.svg)
![Region: us-east-1](https://img.shields.io/badge/region-us--east--1-informational.svg)

This is the companion repository for the Udemy course **AWS GenAI in Practice**. The course teaches every domain of
the exam with real Amazon Bedrock and Amazon SageMaker AI work in the AWS Console, not just slides. Every lab runs
in your own sandbox account, and most cost less than a few cents.

Here you'll find:

- **The code for every hands-on lab:** Terraform and Python, exactly as shown in the videos, with the steps to run
  it, what it costs, and how to clean up.
- **A page for every lecture:** what it covers, what you'll learn, the exam tasks it maps to, and the official AWS
  documentation it's based on.
- **Lecture resources**, such as the click-by-click sandbox setup guide.

## The capstone: Ops Copilot

Across the course, the labs build one system step by step: **Ops Copilot**, an AI incident and root-cause assistant
for the platform team of a fictional online company. An on-call engineer asks "why are checkout errors up since
lunch?", and Ops Copilot answers with evidence, cites the runbook, and suggests a next step. It never changes anything
by itself: it only uses approved, read-only tools. The idea comes from Formula 1's race-day root-cause agent on Amazon
Bedrock, a public AWS case study.

## Before you start

1. **Use a dedicated sandbox AWS account.** Lectures 2 and 3 explain why, and
   [the setup guide](./m03_sandbox_account/sandbox-setup-guide.md) walks you through it.
2. **Sign in without access keys.** The labs expect an AWS CLI profile named `aip-sandbox` that uses IAM Identity
   Center (`aws sso login`) or console credentials (`aws login`), and the Region **us-east-1**:
   ```bash
   aws sso login --profile aip-sandbox     # or: aws login --profile aip-sandbox
   export AWS_PROFILE=aip-sandbox
   ```
3. **Install the tools:** [Terraform](https://developer.hashicorp.com/terraform/install) 1.13 or later,
   [AWS CLI v2](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html) (2.32 or later), `jq`,
   and a bash shell (Linux, macOS, WSL or Git Bash).
4. **Run Lab L01 first.** It builds the cost guards (a budget, anomaly alerts and a daily leftover report) and the S3
   bucket that holds the Terraform state of every later lab.

## Cost and safety rules

- **Every lab is destroyed at the end**, except Lab L01, which costs about $0.00 to $0.02 a month and protects the
  rest. Each lab's page lists what it costs.
- **Every lab tags its resources** with `Course=aws-genai`, its lab number, and an `ExpiresAt` time. If you forget to
  destroy a lab, the L01 leftover report emails you the next evening.
- **Expensive services stay in the console.** SageMaker AI endpoints, Provisioned Throughput, model customization
  jobs and OpenSearch are explored in the lectures, stopping before anything is created.
- **Never commit** `terraform.tfvars`, `backend.hcl`, state files or credentials. The `.gitignore` here keeps them out.

## Course contents

### Section 1: Start here: the AIP-C01 exam and the Ops Copilot capstone

| # | Lecture | |
|---|---|---|
| 1.1 | [AWS GenAI Developer Pro (AIP-C01): Build an AI Ops Copilot and Pass the Exam](./m01_course_and_exam/) | Lecture |

### Section 2: A safe, cheap AWS sandbox

| # | Lecture | |
|---|---|---|
| 2.1 | [AWS Budgets, Cost Anomaly Detection and Spend Limits for GenAI](./m02_cost_guards/) | Lecture |
| 2.2 | [Sandbox Account: IAM Identity Center and Bedrock Model Access](./m03_sandbox_account/) | Lecture |
| 2.3 | [Lab L01: Terraform Sandbox Guardrails: Budgets, Alerts, State](./l01_sandbox_guardrails/) | 🧪 Lab |

### Section 3: Designing GenAI solutions and choosing models

| # | Lecture | |
|---|---|---|
| 3.1 | [Designing GenAI Solutions: The AWS Well-Architected Generative AI Lens](./m04_genai_lens/) | Lecture |
| 3.2 | [Choosing Models on Bedrock: Converse API and Cross-Region Inference](./m05_choosing_models/) | Lecture |
| 3.3 | [Lab L02: First Bedrock App: Converse, AppConfig, Inference Profile](./l02_first_bedrock_app/) | 🧪 Lab |
| 3.4 | [Customizing Models: Fine-Tuning, Distillation, Provisioned Throughput](./m06_customizing_models/) | Lecture |
| 3.5 | [SageMaker AI for GenAI: JumpStart, Endpoints and Large Models](./m07_sagemaker_for_genai/) | Lecture |

### Section 4: Data, embeddings and retrieval

| # | Lecture | |
|---|---|---|
| 4.1 | [Data Pipelines for FMs: Validation, Multimodal Data and PII](./m08_data_pipelines/) | Lecture |
| 4.2 | [Embeddings and Vector Stores: S3 Vectors, OpenSearch, pgvector](./m09_embeddings_vector_stores/) | Lecture |
| 4.3 | [Lab L03: Data Prep and Vectors: Comprehend PII, Data Automation, S3 Vectors](./l03_data_prep_vectors/) | 🧪 Lab |
| 4.4 | [Amazon Bedrock Knowledge Bases: Retrieval-Augmented Generation End to End](./m10_knowledge_bases/) | Lecture |
| 4.5 | [Advanced Retrieval: Chunking, Metadata Filters, Hybrid Search and Reranking](./m11_advanced_retrieval/) | Lecture |
| 4.6 | [Lab L04: RAG Knowledge Base: S3 Vectors, Filters, Reranking, Sync](./l04_rag_knowledge_base/) | 🧪 Lab |

### Section 5: Prompts, flows and agents

| # | Lecture | |
|---|---|---|
| 5.1 | [Prompt Engineering and Amazon Bedrock Prompt Management](./m12_prompt_management/) | Lecture |
| 5.2 | [Amazon Bedrock Flows and Conversational Systems](./m13_flows_conversations/) | Lecture |
| 5.3 | [Lab L05: Prompt Management and Bedrock Flows: Versions and Aliases](./l05_prompts_flows/) | 🧪 Lab |
| 5.4 | [AI Agents on AWS: Tools, Reasoning Traces and the AgentCore Harness](./m14_agents/) | Lecture |
| 5.5 | [Lab L06: An Agent with Read-Only Tools: AgentCore Harness and Gateway](./l06_agent_tools/) | 🧪 Lab |
| 5.6 | [Agentic AI with Strands Agents, MCP and Amazon Bedrock AgentCore](./m15_strands_mcp_agentcore/) | Lecture |
| 5.7 | [Lab L07: An Agent in Code on AgentCore Runtime, with AgentCore Memory](./l07_agent_runtime_memory/) | 🧪 Lab |
| 5.8 | [Orchestration and Safeguards for AI Workflows with AWS Step Functions](./m16_orchestration_safeguards/) | Lecture |

### Section 6: APIs and enterprise integration

| # | Lecture | |
|---|---|---|
| 6.1 | [Foundation Model API Integration: Sync, Async, Streaming, Resilience and Routing](./m17_fm_api_integration/) | Lecture |
| 6.2 | [Enterprise Integration: Events, Legacy Systems, Identity, CI/CD](./m18_enterprise_integration/) | Lecture |
| 6.3 | [Lab L08: The AI Proposes, a Human Approves (Step Functions)](./l08_human_approval/) | 🧪 Lab |
| 6.4 | [Developer and Business Tools: Kiro, Q Developer, Amplify, Quick](./m19_developer_business_tools/) | Lecture |

### Section 7: Safety, security and governance

| # | Lecture | |
|---|---|---|
| 7.1 | [Amazon Bedrock Guardrails: Content Filters, Prompt Attacks, PII and Grounding](./m20_guardrails_safety/) | Lecture |
| 7.2 | [Lab L09: A Guardrail for Ops Copilot (Bedrock Guardrails)](./l09_guardrails/) | 🧪 Lab |
| 7.3 | [Data Security and Privacy: Private Endpoints, KMS and PII](./m21_data_security_privacy/) | Lecture |
| 7.4 | [Governance and Responsible AI: Audit, Lineage and Model Cards](./m22_governance_responsible_ai/) | Lecture |
| 7.5 | [Lab L10: A Private Path to Bedrock (VPC Endpoint, KMS, CloudTrail)](./l10_private_audit/) | 🧪 Lab |

### Section 8: Cost, performance and monitoring

| # | Lecture | |
|---|---|---|
| 8.1 | [Cost Optimization: Tokens, Model Tiers, Service Tiers, Caching](./m23_cost_optimization/) | Lecture |
| 8.2 | [Performance Optimization: Latency, Throughput, Retrieval Speed](./m24_performance_optimization/) | Lecture |
| 8.3 | [Monitoring GenAI: Invocation Logs, Metrics, Traces and Anomalies](./m25_monitoring_observability/) | Lecture |
| 8.4 | [Lab L11: Invocation Logs, Dashboard and Prompt Caching](./l11_observe_cache/) | 🧪 Lab |

### Section 9: Evaluation, troubleshooting and the capstone review

| # | Lecture | |
|---|---|---|
| 9.1 | [Evaluating GenAI Systems: Metrics, LLM-as-a-Judge, RAG and Agent Evaluation](./m26_evaluation/) | Lecture |
| 9.2 | [Lab L12: LLM-as-a-Judge Evaluation of a Golden Set](./l12_evaluation/) | 🧪 Lab |
| 9.3 | [Troubleshooting GenAI: Context Limits, API Errors and Retrieval](./m27_troubleshooting/) | Lecture |
| 9.4 | [Lab L13: Troubleshooting Bedrock Calls: Break It, Read It, Fix It](./l13_troubleshooting/) | 🧪 Lab |
| 9.5 | [Capstone Architecture Review: Ops Copilot End to End](./m28_capstone_review/) | Lecture |
| 9.6 | [Lab L14: Capstone: a Prompt Pipeline with a Quality Gate](./l14_capstone_pipeline/) | 🧪 Lab |

### Section 10: Exam preparation

| # | Lecture | |
|---|---|---|
| 10.1 | [AIP-C01 Exam Strategy: Scenarios, Keywords, Traps and Practice](./m29_exam_strategy/) | Lecture |

## About

Lab code and lecture pages are generated from the same files that produce the videos, so they always match.
Practice questions in the course are original scenarios; they are not, and never paraphrase, real exam questions.

Found a problem, or did AWS change something? Please open an issue.

## License

The contents of this repository are released under the [MIT License](./LICENSE). The course videos, quizzes and
practice test on Udemy are not part of this repository.

Amazon Web Services, AWS, Amazon Bedrock and Amazon SageMaker are trademarks of Amazon.com, Inc. or its affiliates. This channel is not affiliated with or endorsed by AWS.
