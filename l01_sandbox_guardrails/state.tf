# Remote state for every later lab. This lab itself keeps local state: the bucket can't hold
# the state of the configuration that creates it (the bootstrap problem).
resource "aws_s3_bucket" "tfstate" {
  bucket_prefix = "aws-genai-tfstate-"
}

resource "aws_s3_bucket_versioning" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id

  versioning_configuration {
    status = "Enabled" # recover an older state if one is ever corrupted
  }
}

# SSE-S3 on purpose: a customer managed KMS key costs about $1 a month, and this sandbox must cost
# nothing to keep. In a company account, use SSE-KMS with a customer managed key for state.
#trivy:ignore:AWS-0132
resource "aws_s3_bucket_server_side_encryption_configuration" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# old state versions are only for recovery: keep them 30 days, then let them go
resource "aws_s3_bucket_lifecycle_configuration" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id

  rule {
    id     = "expire-old-state-versions"
    status = "Enabled"

    filter {}

    noncurrent_version_expiration {
      noncurrent_days = 30
    }
  }
}
