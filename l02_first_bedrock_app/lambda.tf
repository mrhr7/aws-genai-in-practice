# Ops Copilot's first Bedrock call: a Lambda function that summarizes a CloudWatch alarm.
data "archive_file" "summarize" {
  type        = "zip"
  source_file = "${path.module}/summarize.py"
  output_path = "${path.module}/build/summarize.zip"
}

resource "aws_cloudwatch_log_group" "summarize" {
  name              = "/aws/lambda/ops-copilot-summarize"
  retention_in_days = 7
}

resource "aws_iam_role" "summarize" {
  name = "ops-copilot-summarize"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

# least privilege: one inference profile and the models it routes to, one AppConfig profile, one log group
resource "aws_iam_role_policy" "summarize" {
  role = aws_iam_role.summarize.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = "bedrock:InvokeModel"
        Resource = concat(
          [aws_bedrock_inference_profile.summarizer.arn],
          aws_bedrock_inference_profile.summarizer.models[*].model_arn, # the model, in every Region it routes to
        )
      },
      {
        Effect   = "Allow"
        Action   = ["appconfig:StartConfigurationSession", "appconfig:GetLatestConfiguration"]
        Resource = "${aws_appconfig_environment.lab.arn}/configuration/${aws_appconfig_configuration_profile.model.configuration_profile_id}"
      },
      {
        Effect   = "Allow"
        Action   = ["logs:CreateLogStream", "logs:PutLogEvents"]
        Resource = "${aws_cloudwatch_log_group.summarize.arn}:*"
      },
    ]
  })
}

resource "aws_lambda_function" "summarize" {
  function_name    = "ops-copilot-summarize"
  role             = aws_iam_role.summarize.arn
  runtime          = "python3.13"
  handler          = "summarize.handler"
  architectures    = ["arm64"]
  memory_size      = 256
  timeout          = 30
  filename         = data.archive_file.summarize.output_path
  source_code_hash = data.archive_file.summarize.output_base64sha256

  environment {
    variables = {
      APPCONFIG_APPLICATION = aws_appconfig_application.ops_copilot.id
      APPCONFIG_ENVIRONMENT = aws_appconfig_environment.lab.environment_id
      APPCONFIG_PROFILE     = aws_appconfig_configuration_profile.model.configuration_profile_id
    }
  }

  depends_on = [aws_cloudwatch_log_group.summarize, aws_iam_role_policy.summarize, aws_appconfig_deployment.model]
}
