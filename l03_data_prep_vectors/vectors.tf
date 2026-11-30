# Amazon S3 Vectors: a vector bucket, and one index for Ops Copilot's documents.
resource "aws_s3vectors_vector_bucket" "ops_copilot" {
  vector_bucket_name = "ops-copilot-vectors"
  force_destroy      = true # a lab: destroy also deletes the indexes and vectors inside
}

resource "aws_s3vectors_index" "docs" {
  vector_bucket_name = aws_s3vectors_vector_bucket.ops_copilot.vector_bucket_name
  index_name         = "docs"
  data_type          = "float32"
  dimension          = var.dimensions # must match the embedding model's output
  distance_metric    = "cosine"

  metadata_configuration {
    # stored with each vector and returned with results, but not used in filters
    non_filterable_metadata_keys = ["text"]
  }
}
