# 7.1 Amazon Bedrock Guardrails: Content Filters, Prompt Attacks, PII and Grounding

A guardrail protects users from the model, and the model from users. This lecture covers every safeguard in Amazon Bedrock Guardrails, then tests a real guardrail against a prompt injection, a dangerous request and personal data.

## What you'll learn

- The seven safeguards, from content filters and prompt attack detection to contextual grounding and Automated Reasoning checks
- The Standard and Classic tiers
- How a guardrail checks input and output, and the ApplyGuardrail API
- Reducing hallucinations with grounding checks
- Defense in depth with Amazon Comprehend, Lambda and API Gateway

**Exam focus:** AIP-C01 tasks 3.1 and 3.4  
**Hands-on:** Lab L09 builds guardrails with Terraform.

## Official documentation

- [Content Domain 3: AI Safety, Security, and Governance](https://docs.aws.amazon.com/aws-certification/latest/ai-professional-01/ai-professional-01-domain3.html)
- [Detect and filter harmful content by using Amazon Bedrock Guardrails](https://docs.aws.amazon.com/bedrock/latest/userguide/guardrails.html)
- [Safeguard tiers for guardrails policies - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/guardrails-tiers.html)
- [Detect prompt attacks with Amazon Bedrock Guardrails - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/guardrails-prompt-attack.html)
- [Use contextual grounding check to filter hallucinations in responses](https://docs.aws.amazon.com/bedrock/latest/userguide/guardrails-contextual-grounding-check.html)
- [What are Automated Reasoning checks in Amazon Bedrock Guardrails?](https://docs.aws.amazon.com/bedrock/latest/userguide/guardrails-automated-reasoning-checks.html)
- [Use the ApplyGuardrail API in your application - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/guardrails-use-independent-api.html)
- [Apply tags to user input to filter content - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/guardrails-tagging.html)
- [Enforce the use of specific guardrails in model inference requests](https://docs.aws.amazon.com/bedrock/latest/userguide/guardrails-permissions-id.html)
- [Apply cross-account safeguards with Amazon Bedrock Guardrails enforcements](https://docs.aws.amazon.com/bedrock/latest/userguide/guardrails-enforcements.html)
- [Trust and safety - Amazon Comprehend](https://docs.aws.amazon.com/comprehend/latest/dg/trust-safety.html)
- [Amazon Bedrock Pricing](https://aws.amazon.com/bedrock/pricing/)

---
[Back to the course index](../README.md)
