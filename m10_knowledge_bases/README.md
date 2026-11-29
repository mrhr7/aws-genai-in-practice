# 4.3 Amazon Bedrock Knowledge Bases: Retrieval-Augmented Generation End to End

A model can't answer questions about your own systems unless you give it your documents. In this lecture, you build a managed Amazon Bedrock knowledge base over four Ops Copilot runbooks and get answers back with citations.

## What you'll learn

- How retrieval-augmented generation (RAG) works: ingestion (parse, chunk, embed, store) and query (retrieve, augment, generate)
- When to choose a managed or a customer-managed knowledge base
- The difference between the Retrieve and RetrieveAndGenerate APIs
- How incremental sync keeps a knowledge base current
- How grounding and citations reduce hallucinations

**Exam focus:** AIP-C01 tasks 1.4, 1.5 and 3.1  
**Hands-on:** Lab L04 builds a knowledge base like this one with Terraform.

## Files

- [`runbooks/checkout-high-latency.md`](./runbooks/checkout-high-latency.md)
- [`runbooks/orders-db-connection-pool.md`](./runbooks/orders-db-connection-pool.md)
- [`runbooks/payments-api-crash-loop.md`](./runbooks/payments-api-crash-loop.md)
- [`runbooks/tls-certificate-rotation.md`](./runbooks/tls-certificate-rotation.md)

## Official documentation

- [Content Domain 1: Foundation Model Integration, Data Management, and Compliance](https://docs.aws.amazon.com/aws-certification/latest/ai-professional-01/ai-professional-01-domain1.html)
- [Content Domain 3: AI Safety, Security, and Governance](https://docs.aws.amazon.com/aws-certification/latest/ai-professional-01/ai-professional-01-domain3.html)
- [Retrieve data and generate AI responses with Amazon Bedrock Knowledge Bases](https://docs.aws.amazon.com/bedrock/latest/userguide/knowledge-base.html)
- [How Amazon Bedrock knowledge bases work - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/kb-how-it-works.html)
- [Build a managed knowledge base - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/kb-build-managed.html)
- [Sync your data with your Amazon Bedrock knowledge base - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/kb-data-source-sync-ingest.html)
- [Retrieve - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/APIReference/API_agent-runtime_Retrieve.html)
- [RetrieveAndGenerate - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/APIReference/API_agent-runtime_RetrieveAndGenerate.html)
- [Amazon Bedrock Pricing](https://aws.amazon.com/bedrock/pricing/)

---
[Back to the course index](../README.md)
