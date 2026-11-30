output "docs_bucket" {
  value = aws_s3_bucket.docs.id
}

output "vector_index" {
  value = "${aws_s3vectors_vector_bucket.ops_copilot.vector_bucket_name}/${aws_s3vectors_index.docs.index_name} (${aws_s3vectors_index.docs.dimension} dimensions, ${aws_s3vectors_index.docs.distance_metric})"
}

output "bda_project" {
  value = aws_bedrockdataautomation_project.docs.name
}
