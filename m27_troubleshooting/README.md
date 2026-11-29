# 9.2 Troubleshooting GenAI: Context Limits, API Errors and Retrieval

Generative AI fails in its own ways: answers that are cut off, requests that are throttled, prompts that regress and retrieval that drifts. This lecture shows how to recognize and fix each failure, with a step-by-step diagnosis flow.

## What you'll learn

- Context window overflow and truncated answers
- Bedrock API errors and what each one means, from validation and access errors to throttling
- Service quotas, and why cross-Region inference has more headroom
- Prompt regressions, and prompt maintenance with versions, tests and schema validation
- Retrieval problems: embedding mismatches, stale indexes and bad chunking

**Exam focus:** AIP-C01 task 5.2  
**Hands-on:** Lab L13 provokes these failures and fixes them.

## Official documentation

- [Content Domain 5: Testing, Validation, and Troubleshooting](https://docs.aws.amazon.com/aws-certification/latest/ai-professional-01/ai-professional-01-domain5.html)
- [Converse - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/APIReference/API_runtime_Converse.html)
- [Troubleshooting Amazon Bedrock API Error Codes - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/troubleshooting-api-error-codes.html)
- [Quotas for Amazon Bedrock - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/quotas.html)
- [How tokens are counted in Amazon Bedrock - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/quotas-token-burndown.html)
- [Route model inference requests across AWS Regions with cross-Region inference](https://docs.aws.amazon.com/bedrock/latest/userguide/cross-region-inference.html)
- [Construct and store reusable prompts with Prompt management in Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/prompt-management.html)
- [Sync your data with your Amazon Bedrock knowledge base - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/kb-data-source-sync-ingest.html)
- [What is Service Quotas? - Service Quotas](https://docs.aws.amazon.com/servicequotas/latest/userguide/intro.html)

---
[Back to the course index](../README.md)
