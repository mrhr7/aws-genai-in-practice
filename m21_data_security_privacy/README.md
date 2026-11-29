# 7.2 Data Security and Privacy: Private Endpoints, KMS and PII

Before a generative AI service goes live, the security team will ask where the data goes and who can reach it. This lecture answers those questions, from what Amazon Bedrock does with your prompts to private network paths, encryption and personal data.

## What you'll learn

- What Amazon Bedrock does, and doesn't do, with your prompts
- Private network paths with VPC interface endpoints and AWS PrivateLink
- Least-privilege IAM with endpoint conditions, and encryption with AWS KMS
- Fine-grained data access with AWS Lake Formation
- Personal data: find it with Macie and Comprehend, mask or tokenize it, keep it out of logs, delete it on time

**Exam focus:** AIP-C01 task 3.2  
**Hands-on:** Lab L10 builds the security and audit controls with Terraform.

## Official documentation

- [Content Domain 3: AI Safety, Security, and Governance](https://docs.aws.amazon.com/aws-certification/latest/ai-professional-01/ai-professional-01-domain3.html)
- [Data protection - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/data-protection.html)
- [Build Generative AI Applications with Foundation Models - Amazon Bedrock FAQs](https://aws.amazon.com/bedrock/faqs/)
- [Interface VPC endpoints (AWS PrivateLink) for Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/vpc-interface-endpoints.html)
- [Control access to VPC endpoints using endpoint policies](https://docs.aws.amazon.com/vpc/latest/privatelink/vpc-endpoints-access.html)
- [AWS global condition context keys - AWS Identity and Access Management](https://docs.aws.amazon.com/IAM/latest/UserGuide/reference_policies_condition-keys.html)
- [Data encryption - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/data-encryption.html)
- [Methods for fine-grained access control - AWS Lake Formation](https://docs.aws.amazon.com/lake-formation/latest/dg/access-control-fine-grained.html)
- [What is Amazon Macie? - Amazon Macie](https://docs.aws.amazon.com/macie/latest/user/what-is-macie.html)
- [Detecting PII entities - Amazon Comprehend](https://docs.aws.amazon.com/comprehend/latest/dg/how-pii.html)
- [Help protect sensitive log data with masking - Amazon CloudWatch Logs](https://docs.aws.amazon.com/AmazonCloudWatch/latest/logs/mask-sensitive-log-data.html)
- [Managing the lifecycle of objects - Amazon Simple Storage Service](https://docs.aws.amazon.com/AmazonS3/latest/userguide/object-lifecycle-mgmt.html)

---
[Back to the course index](../README.md)
