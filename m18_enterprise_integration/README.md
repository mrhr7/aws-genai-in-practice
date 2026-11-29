# 6.2 Enterprise Integration: Events, Legacy Systems, Identity, CI/CD

A generative AI service has to fit into the company's existing systems, identities and release process. This lecture connects one without tying everything together, from legacy systems and events to identity, data residency and CI/CD.

## What you'll learn

- API-based integration with legacy systems, and event-driven integration with Amazon EventBridge
- Webhooks and data synchronization
- Identity federation, role-based access and least privilege for models and data
- Keeping data in place with AWS Outposts, AWS Wavelength and private connectivity
- A central GenAI gateway, and a CI/CD pipeline that tests prompts, scans for security issues and rolls back

**Exam focus:** AIP-C01 task 2.3  
**Hands-on:** Labs L08 and L14 practise this lecture.

## Files

- [`alarm_summarizer.py`](./alarm_summarizer.py)

## Official documentation

- [Content Domain 2: Implementation and Integration](https://docs.aws.amazon.com/aws-certification/latest/ai-professional-01/ai-professional-01-domain2.html)
- [What Is Amazon EventBridge? - Amazon EventBridge](https://docs.aws.amazon.com/eventbridge/latest/userguide/eb-what-is.html)
- [Amazon EventBridge event patterns - Amazon EventBridge](https://docs.aws.amazon.com/eventbridge/latest/userguide/eb-event-patterns.html)
- [API destinations as targets in Amazon EventBridge - Amazon EventBridge](https://docs.aws.amazon.com/eventbridge/latest/userguide/eb-api-destinations.html)
- [Amazon EventBridge Pipes - Amazon EventBridge](https://docs.aws.amazon.com/eventbridge/latest/userguide/eb-pipes.html)
- [Prerequisites for inference profiles - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/inference-profiles-prereq.html)
- [Create an application inference profile - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/inference-profiles-create.html)
- [What is IAM Identity Center? - AWS IAM Identity Center](https://docs.aws.amazon.com/singlesignon/latest/userguide/what-is.html)
- [What is AWS Outposts? - AWS Outposts](https://docs.aws.amazon.com/outposts/latest/userguide/what-is-outposts.html)
- [What is AWS Wavelength? - AWS Wavelength](https://docs.aws.amazon.com/wavelength/latest/developerguide/what-is-wavelength.html)
- [Guidance for Multi-Provider Generative AI Gateway on AWS](https://docs.aws.amazon.com/solutions/multi-provider-generative-ai-gateway-on-aws/)
- [Configuring stage rollback - AWS CodePipeline](https://docs.aws.amazon.com/codepipeline/latest/userguide/stage-rollback.html)
- [Working with deployment configurations in CodeDeploy - AWS CodeDeploy](https://docs.aws.amazon.com/codedeploy/latest/userguide/deployment-configurations.html)

---
[Back to the course index](../README.md)
