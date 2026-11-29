# 4.2 Embeddings and Vector Stores: S3 Vectors, OpenSearch, pgvector

Keyword search fails when an on-call engineer describes a problem in different words than the runbook uses. Embeddings fix that. This lecture runs a real similarity experiment, then shows how to choose an embedding model and a vector store.

## What you'll learn

- What an embedding is, shown with Amazon Titan Text Embeddings V2 at 1,024 and 256 dimensions
- How to choose an embedding model
- How to choose a vector store: Amazon S3 Vectors, OpenSearch Serverless, Aurora PostgreSQL with pgvector, or the Bedrock managed store
- Metadata filters, multiple indexes and sharding for scale
- A real S3 vector bucket and index in the console

**Exam focus:** AIP-C01 tasks 1.4 and 1.5  
**Hands-on:** Lab L03 builds the vector store with Terraform.

## Official documentation

- [Content Domain 1: Foundation Model Integration, Data Management, and Compliance](https://docs.aws.amazon.com/aws-certification/latest/ai-professional-01/ai-professional-01-domain1.html)
- [Amazon Titan Text Embeddings models - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/titan-embedding-models.html)
- [Amazon Titan Text Embeddings V2, optimized for RAG - AWS News Blog](https://aws.amazon.com/blogs/aws/amazon-titan-text-v2-now-available-in-amazon-bedrock-optimized-for-improving-rag/)
- [Working with S3 Vectors and vector buckets - Amazon Simple Storage Service](https://docs.aws.amazon.com/AmazonS3/latest/userguide/s3-vectors.html)
- [Prerequisites for using a vector store you created for a knowledge base](https://docs.aws.amazon.com/bedrock/latest/userguide/knowledge-base-setup.html)
- [Working with vector search collections - Amazon OpenSearch Service](https://docs.aws.amazon.com/opensearch-service/latest/developerguide/serverless-vector-search.html)
- [Scale to zero for Amazon OpenSearch Serverless - Amazon OpenSearch Service](https://docs.aws.amazon.com/opensearch-service/latest/developerguide/serverless-scale-to-zero.html)
- [Using Aurora PostgreSQL as a Knowledge Base for Amazon Bedrock - Amazon Aurora](https://docs.aws.amazon.com/AmazonRDS/latest/AuroraUserGuide/AuroraPostgreSQL.VectorDB.html)

---
[Back to the course index](../README.md)
