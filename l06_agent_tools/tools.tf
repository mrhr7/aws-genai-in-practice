# The tools: one Lambda function that answers two read-only questions.
data "archive_file" "tools" {
  type        = "zip"
  source_file = "${path.module}/tools/ops_tools.py"
  output_path = "${path.module}/build/ops_tools.zip"
}

resource "aws_cloudwatch_log_group" "tools" {
  name              = "/aws/lambda/ops-copilot-tools"
  retention_in_days = 7
}

resource "aws_iam_role" "tools" {
  name = "ops-copilot-tools"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

# The function only writes its own logs. It has no permission to change anything.
resource "aws_iam_role_policy" "tools" {
  role = aws_iam_role.tools.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["logs:CreateLogStream", "logs:PutLogEvents"]
      Resource = "${aws_cloudwatch_log_group.tools.arn}:*"
    }]
  })
}

resource "aws_lambda_function" "tools" {
  function_name    = "ops-copilot-tools"
  role             = aws_iam_role.tools.arn
  runtime          = "python3.13"
  handler          = "ops_tools.handler"
  filename         = data.archive_file.tools.output_path
  source_code_hash = data.archive_file.tools.output_base64sha256
  timeout          = 10
  depends_on       = [aws_cloudwatch_log_group.tools, aws_iam_role_policy.tools]
}
