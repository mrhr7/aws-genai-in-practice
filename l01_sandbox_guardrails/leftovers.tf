# Daily leftover report: a Lambda function, run by EventBridge Scheduler, emails every resource
# tagged Course=aws-genai whose ExpiresAt tag is in the past. It reports; it never deletes.
data "aws_caller_identity" "current" {}

# AWS managed key, not a customer managed one, for the same no-monthly-cost reason as the state bucket.
#trivy:ignore:AWS-0136
resource "aws_sns_topic" "alerts" {
  name              = "aws-genai-alerts"
  kms_master_key_id = "alias/aws/sns" # encrypted at rest with the AWS managed key: no extra cost
}

# AWS sends a confirmation email first: nothing arrives until you confirm it.
resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email
}

data "archive_file" "leftovers" {
  type        = "zip"
  source_file = "${path.module}/leftovers.py"
  output_path = "${path.module}/build/leftovers.zip"
}

resource "aws_cloudwatch_log_group" "leftovers" {
  name              = "/aws/lambda/aws-genai-leftovers"
  retention_in_days = 7
}

resource "aws_iam_role" "leftovers" {
  name = "aws-genai-leftovers"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

# least privilege: read tags, check that a tagged resource still exists, publish to one topic,
# write to one log group
resource "aws_iam_role_policy" "leftovers" {
  role = aws_iam_role.leftovers.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      { Effect = "Allow", Action = "tag:GetResources", Resource = "*" },
      {
        Effect   = "Allow"
        Action   = ["bedrock:GetPrompt", "bedrock:GetFlow", "bedrock-agentcore:GetHarness"]
        Resource = "*" # read-only: the tag index can list resources that were already deleted
      },
      { Effect = "Allow", Action = "sns:Publish", Resource = aws_sns_topic.alerts.arn },
      {
        Effect   = "Allow"
        Action   = ["logs:CreateLogStream", "logs:PutLogEvents"]
        Resource = "${aws_cloudwatch_log_group.leftovers.arn}:*"
      },
    ]
  })
}

resource "aws_lambda_function" "leftovers" {
  function_name    = "aws-genai-leftovers"
  role             = aws_iam_role.leftovers.arn
  runtime          = "python3.13"
  handler          = "leftovers.handler"
  architectures    = ["arm64"]
  memory_size      = 128
  timeout          = 30
  filename         = data.archive_file.leftovers.output_path
  source_code_hash = data.archive_file.leftovers.output_base64sha256

  environment {
    variables = {
      TOPIC_ARN = aws_sns_topic.alerts.arn
      TAG_KEY   = "Course"
      TAG_VALUE = "aws-genai"
    }
  }

  depends_on = [aws_cloudwatch_log_group.leftovers, aws_iam_role_policy.leftovers]
}

resource "aws_iam_role" "scheduler" {
  name = "aws-genai-leftovers-scheduler"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "scheduler.amazonaws.com" }
      Action    = "sts:AssumeRole"
      Condition = { StringEquals = { "aws:SourceAccount" = data.aws_caller_identity.current.account_id } }
    }]
  })
}

resource "aws_iam_role_policy" "scheduler" {
  role = aws_iam_role.scheduler.id
  policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Action = "lambda:InvokeFunction", Resource = aws_lambda_function.leftovers.arn }]
  })
}

resource "aws_scheduler_schedule" "leftovers" {
  name                         = "aws-genai-leftovers-daily"
  schedule_expression          = "cron(0 18 * * ? *)"
  schedule_expression_timezone = "UTC"

  flexible_time_window {
    mode = "OFF"
  }

  target {
    arn      = aws_lambda_function.leftovers.arn
    role_arn = aws_iam_role.scheduler.arn
  }
}
