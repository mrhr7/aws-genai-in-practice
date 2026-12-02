# The data source: runbooks and postmortems, each with a metadata file next to it.
resource "aws_s3_bucket" "docs" {
  bucket_prefix = "ops-copilot-kb-" # S3 adds a unique suffix
  force_destroy = true              # a lab: destroy also deletes the objects
}

resource "aws_s3_object" "doc" {
  for_each     = fileset("${path.module}/docs", "*")
  bucket       = aws_s3_bucket.docs.id
  key          = each.value
  source       = "${path.module}/docs/${each.value}"
  source_hash  = filemd5("${path.module}/docs/${each.value}") # a changed file is uploaded again
  content_type = endswith(each.value, ".json") ? "application/json" : "text/markdown"
}
