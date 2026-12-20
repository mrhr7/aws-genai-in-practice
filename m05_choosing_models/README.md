# 3.2 Choosing Models on Bedrock: Converse API and Cross-Region Inference

Choose a foundation model on purpose, not by habit. This lecture compares models on what matters, calls every model through one API, tunes the inference parameters, and adds throughput and resilience with cross-Region inference.

## What you'll learn

- How to compare models on modality, context window, latency, price, quality and Bedrock data privacy
- The Amazon Bedrock Converse API vs InvokeModel: one request format, stop reasons and model-only fields
- How temperature, top P, top K, max tokens and stop sequences work together
- System-defined vs application inference profiles (geographic and global cross-Region inference)
- Switching models without code changes using AWS AppConfig gradual rollouts and rollback

**Exam focus:** AIP-C01 tasks 1.2, 1.3 and 4.2  
**Hands-on:** Lab L02 builds your first Amazon Bedrock application with Terraform.

## Official documentation

- [Content Domain 1: Foundation Model Integration, Data Management, and Compliance](https://docs.aws.amazon.com/aws-certification/latest/ai-professional-01/ai-professional-01-domain1.html)
- [Content Domain 4: Operational Efficiency and Optimization for GenAI Applications](https://docs.aws.amazon.com/aws-certification/latest/ai-professional-01/ai-professional-01-domain4.html)
- [Generative AI lifecycle - Generative AI Lens](https://docs.aws.amazon.com/wellarchitected/latest/generative-ai-lens/generative-ai-lifecycle.html)
- [Inference using Converse API - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/conversation-inference.html)
- [Influence response generation with inference parameters - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/inference-parameters.html)
- [Route model inference requests across AWS Regions with cross-Region inference](https://docs.aws.amazon.com/bedrock/latest/userguide/cross-region-inference.html)
- [Set up a model invocation resource using inference profiles - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/inference-profiles.html)
- [What is AWS AppConfig? - AWS AppConfig](https://docs.aws.amazon.com/appconfig/latest/userguide/what-is-appconfig.html)

---
[Back to the course index](../README.md)
