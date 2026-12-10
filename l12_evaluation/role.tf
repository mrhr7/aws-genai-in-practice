# The service role the evaluation job runs as: read the golden set, write the results, call the two models.
resource "aws_iam_role" "eval" {
  name = "ops-copilot-evaluation"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "bedrock.amazonaws.com" }
      Action    = "sts:AssumeRole"
      Condition = { StringEquals = { "aws:SourceAccount" = data.aws_caller_identity.current.account_id } }
    }]
  })
}

resource "aws_iam_role_policy" "eval" {
  role = aws_iam_role.eval.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["s3:GetObject", "s3:ListBucket", "s3:PutObject", "s3:GetBucketLocation"]
        Resource = [aws_s3_bucket.eval.arn, "${aws_s3_bucket.eval.arn}/*"]
      },
      {
        Effect = "Allow"
        Action = ["bedrock:InvokeModel", "bedrock:CreateModelInvocationJob", "bedrock:StopModelInvocationJob"]
        Resource = [
          "arn:aws:bedrock:${var.region}::foundation-model/amazon.nova-micro-v1:0",
          "arn:aws:bedrock:${var.region}::foundation-model/amazon.nova-pro-v1:0",
        ]
      },
    ]
  })
}

data "aws_caller_identity" "current" {}
