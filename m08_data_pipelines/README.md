# 4.1 Data Pipelines for FMs: Validation, Multimodal Data and PII

A foundation model is only as good as the data you give it, and that data can leak personal information. This lecture builds the steps that validate, process and clean data before a model sees it, for text, documents, audio and images.

## What you'll learn

- Validate data with AWS Glue Data Quality rules, Lambda checks and CloudWatch metrics
- Process documents, audio, images and tables with Amazon Comprehend, Bedrock Data Automation and Amazon Transcribe
- Find and mask personal data before it reaches a model
- Turn messy input into clean, consistent input
- Design the ingestion pipeline for Ops Copilot

**Exam focus:** AIP-C01 tasks 1.3 and 3.2  
**Hands-on:** Lab L03 prepares data and builds its vector store with Terraform.

## Official documentation

- [Content Domain 1: Foundation Model Integration, Data Management, and Compliance](https://docs.aws.amazon.com/aws-certification/latest/ai-professional-01/ai-professional-01-domain1.html)
- [AWS Glue Data Quality - AWS Glue](https://docs.aws.amazon.com/glue/latest/dg/glue-data-quality.html)
- [Data Quality Definition Language (DQDL) reference - AWS Glue](https://docs.aws.amazon.com/glue/latest/dg/dqdl.html)
- [Detecting PII entities - Amazon Comprehend](https://docs.aws.amazon.com/comprehend/latest/dg/how-pii.html)
- [Amazon Bedrock Data Automation: insights from unstructured data](https://docs.aws.amazon.com/bedrock/latest/userguide/bda.html)
- [What is Amazon Transcribe? - Amazon Transcribe](https://docs.aws.amazon.com/transcribe/latest/dg/what-is.html)
- [Amazon Bedrock Pricing](https://aws.amazon.com/bedrock/pricing/)

---
[Back to the course index](../README.md)
