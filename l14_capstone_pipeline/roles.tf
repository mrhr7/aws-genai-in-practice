data "aws_caller_identity" "current" {}

# The builds: read the source, call the two models, write the prompt parameter, and log
resource "aws_iam_role" "build" {
  name = "ops-copilot-build"
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Principal = { Service = "codebuild.amazonaws.com" }, Action = "sts:AssumeRole" }]
  })
}

resource "aws_iam_role_policy" "build" {
  role = aws_iam_role.build.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      { Effect = "Allow", Action = ["s3:GetObject", "s3:GetObjectVersion", "s3:PutObject"], Resource = "${aws_s3_bucket.pipeline.arn}/*" },
      {
        Effect = "Allow", Action = "bedrock:InvokeModel"
        Resource = [for m in ["amazon.nova-micro-v1:0", "amazon.nova-pro-v1:0"] : "arn:aws:bedrock:${var.region}::foundation-model/${m}"]
      },
      { Effect = "Allow", Action = "ssm:PutParameter", Resource = aws_ssm_parameter.prompt.arn },
      {
        Effect   = "Allow", Action = ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"]
        Resource = "arn:aws:logs:${var.region}:${data.aws_caller_identity.current.account_id}:log-group:/aws/codebuild/ops-copilot-*"
      },
    ]
  })
}

# The pipeline: move the source between stages, and start the builds
resource "aws_iam_role" "pipeline" {
  name = "ops-copilot-pipeline"
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Principal = { Service = "codepipeline.amazonaws.com" }, Action = "sts:AssumeRole" }]
  })
}

resource "aws_iam_role_policy" "pipeline" {
  role = aws_iam_role.pipeline.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow", Action = ["s3:GetObject", "s3:GetObjectVersion", "s3:GetObjectVersionTagging", "s3:PutObject", "s3:PutObjectTagging"]
        Resource = "${aws_s3_bucket.pipeline.arn}/*"
      },
      { Effect = "Allow", Action = ["s3:GetBucketVersioning", "s3:ListBucket"], Resource = aws_s3_bucket.pipeline.arn },
      { Effect = "Allow", Action = ["codebuild:StartBuild", "codebuild:BatchGetBuilds"], Resource = [for p in aws_codebuild_project.stage : p.arn] },
    ]
  })
}
