# 6.1 Foundation Model API Integration: Sync, Async, Streaming, Resilience and Routing

A model behind an API has to handle real users, real teams and real failures. This lecture covers the ways to call a model, how to keep the API fair and resilient, and how to route each request to the right model.

## What you'll learn

- Synchronous, asynchronous (SQS), streaming and batch calls, and when to use each
- Streaming with ConverseStream and API Gateway
- Retries, throttling, usage plans and quotas, token limits and timeouts
- Tracing requests across services with AWS X-Ray
- Model routing, from static configuration to Bedrock intelligent prompt routing

**Exam focus:** AIP-C01 tasks 2.4 and 2.5  
**Hands-on:** Lab L08 builds a resilient API and workflow with Terraform.

## Official documentation

- [Content Domain 2: Implementation and Integration](https://docs.aws.amazon.com/aws-certification/latest/ai-professional-01/ai-professional-01-domain2.html)
- [Inference using Converse API - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/conversation-inference.html)
- [ConverseStream - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/APIReference/API_runtime_ConverseStream.html)
- [Monitor your token usage by counting tokens before running inference](https://docs.aws.amazon.com/bedrock/latest/userguide/count-tokens.html)
- [Understanding intelligent prompt routing in Amazon Bedrock - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/prompt-routing.html)
- [Process multiple prompts with batch inference - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/batch-inference.html)
- [Throttle requests to your REST APIs for better throughput in API Gateway](https://docs.aws.amazon.com/apigateway/latest/developerguide/api-gateway-request-throttling.html)
- [Usage plans and API keys for REST APIs in API Gateway - Amazon API Gateway](https://docs.aws.amazon.com/apigateway/latest/developerguide/api-gateway-api-usage-plans.html)
- [Amazon API Gateway now supports response streaming for REST APIs - AWS](https://aws.amazon.com/about-aws/whats-new/2025/11/api-gateway-response-streaming-rest-apis)
- [Retry behavior - AWS SDKs and Tools](https://docs.aws.amazon.com/sdkref/latest/guide/feature-retry-behavior.html)
- [What is AWS X-Ray? - AWS X-Ray](https://docs.aws.amazon.com/xray/latest/devguide/aws-xray.html)

---
[Back to the course index](../README.md)
