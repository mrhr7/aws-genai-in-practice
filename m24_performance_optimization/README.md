# 8.2 Performance Optimization: Latency, Throughput, Retrieval Speed

Users judge an AI assistant by how fast it feels, and it has to stay fast under load. This lecture breaks latency into its parts and shows how to improve each one, within your token quotas.

## What you'll learn

- What latency is made of: time to first token, output speed and total time
- Streaming, pre-computation, parallel calls, latency-optimized inference and the Priority tier
- Faster retrieval with index tuning, query preprocessing and hybrid scoring
- More throughput within your token quotas
- The right parameters for each task, capacity planning and auto-scaling

**Exam focus:** AIP-C01 task 4.2  
**Hands-on:** Lab L11 builds observability and cost controls with Terraform.

## Official documentation

- [Content Domain 4: Operational Efficiency and Optimization for GenAI Applications](https://docs.aws.amazon.com/aws-certification/latest/ai-professional-01/ai-professional-01-domain4.html)
- [Monitor bedrock-runtime inference using CloudWatch metrics - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/monitoring-runtime-metrics.html)
- [Optimize model inference for latency - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/latency-optimized-inference.html)
- [Service tiers for optimizing performance and cost - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/service-tiers-inference.html)
- [How tokens are counted in Amazon Bedrock - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/quotas-token-burndown.html)
- [Route model inference requests across AWS Regions with cross-Region inference](https://docs.aws.amazon.com/bedrock/latest/userguide/cross-region-inference.html)
- [k-Nearest Neighbor (k-NN) search in Amazon OpenSearch Service](https://docs.aws.amazon.com/opensearch-service/latest/developerguide/knn.html)
- [Automatic scaling of Amazon SageMaker AI models - Amazon SageMaker AI](https://docs.aws.amazon.com/sagemaker/latest/dg/endpoint-auto-scaling.html)
- [Influence response generation with inference parameters - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/inference-parameters.html)

---
[Back to the course index](../README.md)
