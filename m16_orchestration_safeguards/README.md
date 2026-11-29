# 5.5 Orchestration and Safeguards for AI Workflows with AWS Step Functions

Models and agents need explicit control around them. This lecture uses AWS Step Functions to add stopping conditions, retries, fallbacks and human approval to an AI workflow, so that it fails safely instead of silently.

## What you'll learn

- Standard and Express workflows, and when to use each
- A ReAct loop with a hard stopping condition
- Retries with exponential backoff and jitter, catches, fallbacks, timeouts and circuit breakers
- Human approval with task tokens
- Graceful degradation and model ensembles

**Exam focus:** AIP-C01 tasks 1.2 and 2.1  
**Hands-on:** Lab L08 builds a resilient API and workflow with Terraform.

## Official documentation

- [Content Domain 1: Foundation Model Integration, Data Management, and Compliance](https://docs.aws.amazon.com/aws-certification/latest/ai-professional-01/ai-professional-01-domain1.html)
- [Content Domain 2: Implementation and Integration](https://docs.aws.amazon.com/aws-certification/latest/ai-professional-01/ai-professional-01-domain2.html)
- [What is Step Functions? - AWS Step Functions](https://docs.aws.amazon.com/step-functions/latest/dg/welcome.html)
- [Choosing workflow type in Step Functions - AWS Step Functions](https://docs.aws.amazon.com/step-functions/latest/dg/choosing-workflow-type.html)
- [Handling errors in Step Functions workflows - AWS Step Functions](https://docs.aws.amazon.com/step-functions/latest/dg/concepts-error-handling.html)
- [Discover service integration patterns in Step Functions - AWS Step Functions](https://docs.aws.amazon.com/step-functions/latest/dg/connect-to-resource.html)
- [Invoke and customize Amazon Bedrock models with Step Functions](https://docs.aws.amazon.com/step-functions/latest/dg/connect-bedrock.html)
- [Map workflow state - AWS Step Functions](https://docs.aws.amazon.com/step-functions/latest/dg/state-map.html)
- [Using Amazon Augmented AI for Human Review - Amazon SageMaker AI](https://docs.aws.amazon.com/sagemaker/latest/dg/a2i-use-augmented-ai-a2i-human-review-loops.html)
- [AWS Step Functions Pricing](https://aws.amazon.com/step-functions/pricing/)

---
[Back to the course index](../README.md)
