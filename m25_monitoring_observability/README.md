# 8.3 Monitoring GenAI: Invocation Logs, Metrics, Traces and Anomalies

You can't fix what you can't see. This lecture shows how to watch a generative AI system in production and notice when it starts to go wrong, from invocation logs and metrics to quality checks.

## What you'll learn

- Layers of observability, from operational metrics to business impact
- Amazon Bedrock model invocation logging, and what a log record contains
- CloudWatch metrics, anomaly detection on token bursts, and dashboards
- Tracing agents and tools, and checking vector store health
- GenAI-specific checks with golden datasets and output diffing

**Exam focus:** AIP-C01 task 4.3  
**Hands-on:** Lab L11 builds observability and cost controls with Terraform.

## Official documentation

- [Content Domain 4: Operational Efficiency and Optimization for GenAI Applications](https://docs.aws.amazon.com/aws-certification/latest/ai-professional-01/ai-professional-01-domain4.html)
- [Monitor model invocation using CloudWatch Logs and Amazon S3 - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/model-invocation-logging.html)
- [Monitor bedrock-runtime inference using CloudWatch metrics - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/monitoring-runtime-metrics.html)
- [Using CloudWatch anomaly detection - Amazon CloudWatch](https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/CloudWatch_Anomaly_Detection.html)
- [Generative AI observability - Amazon CloudWatch](https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/GenAI-observability.html)
- [Observability, audit logging, and tracing for your agents](https://docs.aws.amazon.com/bedrock-agentcore/latest/devguide/observability.html)
- [What is AWS X-Ray? - AWS X-Ray](https://docs.aws.amazon.com/xray/latest/devguide/aws-xray.html)
- [Monitoring Amazon OpenSearch Service domains - Amazon OpenSearch Service](https://docs.aws.amazon.com/opensearch-service/latest/developerguide/monitoring.html)
- [Sync your data with your Amazon Bedrock knowledge base - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/kb-data-source-sync-ingest.html)

---
[Back to the course index](../README.md)
