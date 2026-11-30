# 4.5 Advanced Retrieval: Chunking, Metadata Filters, Hybrid Search and Reranking

A knowledge base that returns a similar chunk isn't good enough: it has to return the right one. This lecture tunes retrieval with chunking, metadata, hybrid search and reranking, on a real knowledge base over Ops Copilot's runbooks and postmortems.

## What you'll learn

- Chunking strategies: default, fixed-size, hierarchical, semantic, and custom chunking with Lambda
- A metadata framework with sidecar files, and metadata filters
- Hybrid search and reranking
- Query decomposition and query expansion
- Consistent retrieval through function calling and the Model Context Protocol

**Exam focus:** AIP-C01 tasks 1.4 and 1.5  
**Hands-on:** Lab L04 builds and tunes a knowledge base with Terraform.

## Files

- [`kb/checkout-high-latency.md`](./kb/checkout-high-latency.md)
- [`kb/checkout-high-latency.md.metadata.json`](./kb/checkout-high-latency.md.metadata.json)
- [`kb/orders-db-connection-pool.md`](./kb/orders-db-connection-pool.md)
- [`kb/orders-db-connection-pool.md.metadata.json`](./kb/orders-db-connection-pool.md.metadata.json)
- [`kb/payments-api-crash-loop.md`](./kb/payments-api-crash-loop.md)
- [`kb/payments-api-crash-loop.md.metadata.json`](./kb/payments-api-crash-loop.md.metadata.json)
- [`kb/postmortem-2025-11-checkout-latency.md`](./kb/postmortem-2025-11-checkout-latency.md)
- [`kb/postmortem-2025-11-checkout-latency.md.metadata.json`](./kb/postmortem-2025-11-checkout-latency.md.metadata.json)
- [`kb/postmortem-2026-03-payments-crash-loop.md`](./kb/postmortem-2026-03-payments-crash-loop.md)
- [`kb/postmortem-2026-03-payments-crash-loop.md.metadata.json`](./kb/postmortem-2026-03-payments-crash-loop.md.metadata.json)
- [`kb/tls-certificate-rotation.md`](./kb/tls-certificate-rotation.md)
- [`kb/tls-certificate-rotation.md.metadata.json`](./kb/tls-certificate-rotation.md.metadata.json)

## Official documentation

- [Content Domain 1: Foundation Model Integration, Data Management, and Compliance](https://docs.aws.amazon.com/aws-certification/latest/ai-professional-01/ai-professional-01-domain1.html)
- [How content chunking works for knowledge bases - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/kb-chunking.html)
- [Use a custom transformation Lambda function to define how your data is ingested](https://docs.aws.amazon.com/bedrock/latest/userguide/kb-custom-transformation.html)
- [Connect to Amazon S3 for your knowledge base - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/s3-data-source-connector.html)
- [Configure and customize queries and response generation - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/kb-test-config.html)
- [Supported Regions and models for reranking in Amazon Bedrock - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/rerank-supported.html)
- [RetrievalFilter - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/APIReference/API_agent-runtime_RetrievalFilter.html)
- [Amazon Bedrock Pricing](https://aws.amazon.com/bedrock/pricing/)

---
[Back to the course index](../README.md)
