# Two functions: ingest prepares documents and stores vectors; search answers questions from them.
data "aws_caller_identity" "me" {}

locals {
  model_arn       = "arn:aws:bedrock:${var.region}::foundation-model/${var.embedding_model}"
  bda_profile_arn = "arn:aws:bedrock:${var.region}:${data.aws_caller_identity.me.account_id}:data-automation-profile/us.data-automation-v1"
  functions       = toset(["ingest", "search"])
  env = {
    DOCS_BUCKET   = aws_s3_bucket.docs.id
    VECTOR_BUCKET = aws_s3vectors_vector_bucket.ops_copilot.vector_bucket_name
    INDEX_NAME    = aws_s3vectors_index.docs.index_name
    MODEL_ID      = var.embedding_model
    DIMENSIONS    = tostring(var.dimensions)
  }
}

data "archive_file" "code" {
  for_each    = local.functions
  type        = "zip"
  source_file = "${path.module}/${each.key}.py"
  output_path = "${path.module}/build/${each.key}.zip"
}

resource "aws_cloudwatch_log_group" "fn" {
  for_each          = local.functions
  name              = "/aws/lambda/ops-copilot-${each.key}"
  retention_in_days = 7
}

resource "aws_iam_role" "fn" {
  for_each = local.functions
  name     = "ops-copilot-${each.key}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

# ingest: read documents, extract PDFs, find personal data, embed, write vectors
resource "aws_iam_role_policy" "ingest" {
  role = aws_iam_role.fn["ingest"].id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      { Effect = "Allow", Action = "s3:ListBucket", Resource = aws_s3_bucket.docs.arn },
      { Effect = "Allow", Action = "s3:GetObject", Resource = "${aws_s3_bucket.docs.arn}/*" },
      { # cleaned text for us to read, and Data Automation's results
        Effect   = "Allow", Action = "s3:PutObject",
        Resource = ["${aws_s3_bucket.docs.arn}/clean/*", "${aws_s3_bucket.docs.arn}/bda-output/*"]
      },
      { # the US profile can run the job in any US Region, so allow it in every Region (only this profile)
        Effect = "Allow", Action = "bedrock:InvokeDataAutomationAsync",
        Resource = [aws_bedrockdataautomation_project.docs.arn,
        "arn:aws:bedrock:*:${data.aws_caller_identity.me.account_id}:data-automation-profile/us.data-automation-v1"]
      },
      {
        Effect   = "Allow", Action = "bedrock:GetDataAutomationStatus",
        Resource = "arn:aws:bedrock:${var.region}:${data.aws_caller_identity.me.account_id}:data-automation-invocation/*"
      },
      { Effect = "Allow", Action = "comprehend:DetectPiiEntities", Resource = "*" }, # no resource-level control
      { Effect = "Allow", Action = "bedrock:InvokeModel", Resource = local.model_arn },
      { Effect = "Allow", Action = "s3vectors:PutVectors", Resource = aws_s3vectors_index.docs.index_arn },
      {
        Effect   = "Allow", Action = ["logs:CreateLogStream", "logs:PutLogEvents"],
        Resource = "${aws_cloudwatch_log_group.fn["ingest"].arn}:*"
      },
    ]
  })
}

# search: embed the question, query the index. Read-only.
resource "aws_iam_role_policy" "search" {
  role = aws_iam_role.fn["search"].id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      { Effect = "Allow", Action = "bedrock:InvokeModel", Resource = local.model_arn },
      { # GetVectors is needed to return metadata with the results
        Effect   = "Allow", Action = ["s3vectors:QueryVectors", "s3vectors:GetVectors"],
        Resource = aws_s3vectors_index.docs.index_arn
      },
      {
        Effect   = "Allow", Action = ["logs:CreateLogStream", "logs:PutLogEvents"],
        Resource = "${aws_cloudwatch_log_group.fn["search"].arn}:*"
      },
    ]
  })
}

resource "aws_lambda_function" "fn" {
  for_each         = local.functions
  function_name    = "ops-copilot-${each.key}"
  role             = aws_iam_role.fn[each.key].arn
  runtime          = "python3.13"
  architectures    = ["arm64"]
  handler          = "${each.key}.handler"
  filename         = data.archive_file.code[each.key].output_path
  source_code_hash = data.archive_file.code[each.key].output_base64sha256
  memory_size      = 512
  timeout          = each.key == "ingest" ? 300 : 30 # ingest waits for Data Automation

  environment {
    variables = merge(local.env, each.key == "ingest" ? {
      BDA_PROJECT_ARN = aws_bedrockdataautomation_project.docs.arn
      BDA_PROFILE_ARN = local.bda_profile_arn
    } : {})
  }

  depends_on = [aws_cloudwatch_log_group.fn, aws_iam_role_policy.ingest, aws_iam_role_policy.search]
}
