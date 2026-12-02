# The vector store: an S3 Vectors index shaped for a Bedrock knowledge base.
resource "aws_s3vectors_vector_bucket" "kb" {
  vector_bucket_name = "ops-copilot-kb-vectors"
  force_destroy      = true
}

resource "aws_s3vectors_index" "runbooks" {
  vector_bucket_name = aws_s3vectors_vector_bucket.kb.vector_bucket_name
  index_name         = "runbooks"
  data_type          = "float32"
  dimension          = var.dimensions # the same size the knowledge base asks Titan for
  distance_metric    = "cosine"

  metadata_configuration {
    # The knowledge base stores each chunk's text and its own bookkeeping here. They are large, and never
    # used in filters, so they stay out of the small filterable metadata budget.
    non_filterable_metadata_keys = ["AMAZON_BEDROCK_TEXT", "AMAZON_BEDROCK_METADATA"]
  }
}
