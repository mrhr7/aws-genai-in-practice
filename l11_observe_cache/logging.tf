# Model invocation logging: Bedrock writes every model call in this account and Region to a log group,
# with the prompt, the answer, the token counts and our request metadata.
resource "aws_cloudwatch_log_group" "invocations" {
  name              = "/ops-copilot/bedrock-invocations"
  retention_in_days = 7 # prompts and answers are sensitive: keep them only as long as needed
}

resource "aws_iam_role" "logging" {
  name = "ops-copilot-bedrock-logging"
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

resource "aws_iam_role_policy" "logging" {
  role = aws_iam_role.logging.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["logs:CreateLogStream", "logs:PutLogEvents"]
      Resource = "${aws_cloudwatch_log_group.invocations.arn}:*"
    }]
  })
}

resource "aws_bedrock_model_invocation_logging_configuration" "this" {
  logging_config {
    text_data_delivery_enabled      = true
    image_data_delivery_enabled     = false
    embedding_data_delivery_enabled = false
    video_data_delivery_enabled     = false
    cloudwatch_config {
      log_group_name = aws_cloudwatch_log_group.invocations.name
      role_arn       = aws_iam_role.logging.arn
    }
  }
  depends_on = [aws_iam_role_policy.logging]
}

data "aws_caller_identity" "current" {}
