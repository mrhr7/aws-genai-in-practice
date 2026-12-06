# Ops Copilot's ask function, inside the private subnet.
data "archive_file" "ask" {
  type        = "zip"
  source_file = "${path.module}/ask.py"
  output_path = "${path.module}/build/ask.zip"
}

resource "aws_cloudwatch_log_group" "ask" {
  name              = "/aws/lambda/ops-copilot-private-ask"
  retention_in_days = 7
  kms_key_id        = aws_kms_key.logs.arn # encrypted with our key
}

resource "aws_iam_role" "ask" {
  name = "ops-copilot-private-ask"
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Principal = { Service = "lambda.amazonaws.com" }, Action = "sts:AssumeRole" }]
  })
}

# Least privilege: Nova Micro and Nova Lite, our log group, and the network interfaces a VPC function needs.
resource "aws_iam_role_policy" "ask" {
  role = aws_iam_role.ask.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = "bedrock:InvokeModel"
        Resource = [for m in ["amazon.nova-micro-v1:0", "amazon.nova-lite-v1:0"] :
        "arn:aws:bedrock:${var.region}::foundation-model/${m}"]
      },
      {
        Effect   = "Allow"
        Action   = ["logs:CreateLogStream", "logs:PutLogEvents"]
        Resource = "${aws_cloudwatch_log_group.ask.arn}:*"
      },
    ]
  })
}

resource "aws_iam_role_policy_attachment" "vpc_access" {
  role       = aws_iam_role.ask.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole"
}

resource "aws_lambda_function" "ask" {
  function_name    = "ops-copilot-private-ask"
  role             = aws_iam_role.ask.arn
  runtime          = "python3.13"
  handler          = "ask.handler"
  architectures    = ["arm64"]
  memory_size      = 512
  timeout          = 15
  filename         = data.archive_file.ask.output_path
  source_code_hash = data.archive_file.ask.output_base64sha256

  vpc_config {
    subnet_ids         = [aws_subnet.private.id]
    security_group_ids = [aws_security_group.function.id]
  }

  depends_on = [aws_cloudwatch_log_group.ask, aws_iam_role_policy_attachment.vpc_access]
}
