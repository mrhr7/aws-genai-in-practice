# The agent's code package: build.sh makes build/agent.zip, and Terraform uploads it to S3.
resource "aws_s3_bucket" "code" {
  bucket_prefix = "ops-copilot-agent-code-"
  force_destroy = true # the lab's destroy also removes the uploaded package
}

resource "aws_s3_bucket_public_access_block" "code" {
  bucket                  = aws_s3_bucket.code.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_object" "agent" {
  bucket = aws_s3_bucket.code.id
  key    = "ops-copilot/agent-${filemd5("${path.module}/build/agent.zip")}.zip" # a new key for new code
  source = "${path.module}/build/agent.zip"
}
