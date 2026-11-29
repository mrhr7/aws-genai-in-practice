# 5.2 Amazon Bedrock Flows and Conversational Systems

One overloaded prompt does too much and fails in ways that are hard to debug. This lecture splits the work into a chain of small steps with Amazon Bedrock Flows, then adds memory and clarification for conversations.

## What you'll learn

- Bedrock Flows node types, prompt chains and conditional branches
- Reusing prompts from Prompt Management, and pre- and post-processing with Lambda or inline code
- Flow versions, aliases, and pricing per node transition
- Conversation memory in DynamoDB, and intent recognition
- Clarification workflows with AWS Step Functions

**Exam focus:** AIP-C01 tasks 1.6 and 2.5  
**Hands-on:** Lab L05 builds prompts and flows with Terraform.

## Official documentation

- [Content Domain 1: Foundation Model Integration, Data Management, and Compliance](https://docs.aws.amazon.com/aws-certification/latest/ai-professional-01/ai-professional-01-domain1.html)
- [Content Domain 2: Implementation and Integration](https://docs.aws.amazon.com/aws-certification/latest/ai-professional-01/ai-professional-01-domain2.html)
- [Build an end-to-end generative AI workflow with Amazon Bedrock Flows](https://docs.aws.amazon.com/bedrock/latest/userguide/flows.html)
- [Node types for your flow - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/flows-nodes.html)
- [Deploy a flow to your application using versions and aliases - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/flows-deploy.html)
- [Track each step in your flow by viewing its trace in Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/flows-trace.html)
- [Custom classification - Amazon Comprehend](https://docs.aws.amazon.com/comprehend/latest/dg/how-document-classification.html)
- [Using time to live (TTL) in DynamoDB - Amazon DynamoDB](https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/TTL.html)
- [Amazon Bedrock Pricing](https://aws.amazon.com/bedrock/pricing/)

---
[Back to the course index](../README.md)
