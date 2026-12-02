output "knowledge_base_id" {
  value = aws_bedrockagent_knowledge_base.ops.id
}

output "data_source_id" {
  value = aws_bedrockagent_data_source.docs.data_source_id
}

output "docs_bucket" {
  value = aws_s3_bucket.docs.id
}
