# The pipeline reads its source, a zip of source/, from this bucket. It keeps every version.
resource "aws_s3_bucket" "pipeline" {
  bucket_prefix = "ops-copilot-pipeline-"
  force_destroy = true
}

resource "aws_s3_bucket_versioning" "pipeline" {
  bucket = aws_s3_bucket.pipeline.id
  versioning_configuration {
    status = "Enabled"
  }
}

# The first version of the source: the prompt as it is today
data "archive_file" "source" {
  type        = "zip"
  source_dir  = "${path.module}/source"
  output_path = "${path.module}/ops-copilot.zip"
}

resource "aws_s3_object" "source" {
  bucket     = aws_s3_bucket.pipeline.id
  key        = "source/ops-copilot.zip"
  source     = data.archive_file.source.output_path
  depends_on = [aws_s3_bucket_versioning.pipeline]

  lifecycle {
    ignore_changes = [source, etag] # later versions come from ship.sh
  }
}

# The build logs. Terraform creates the groups, so destroy removes them too.
resource "aws_cloudwatch_log_group" "build" {
  for_each          = toset(["gate", "deploy"])
  name              = "/aws/codebuild/ops-copilot-${each.key}"
  retention_in_days = 1
}

# Two build projects: the quality gate, and the deployment of the prompt
resource "aws_codebuild_project" "stage" {
  for_each      = toset(["gate", "deploy"])
  name          = "ops-copilot-${each.key}"
  service_role  = aws_iam_role.build.arn
  build_timeout = 10

  source {
    type      = "CODEPIPELINE"
    buildspec = "buildspec-${each.key}.yml"
  }
  artifacts {
    type = "CODEPIPELINE"
  }
  environment {
    compute_type = "BUILD_GENERAL1_SMALL"
    image        = "aws/codebuild/amazonlinux-x86_64-standard:5.0"
    type         = "LINUX_CONTAINER"
  }
}

# New IAM permissions take a few seconds to reach every service. The pipeline's first run starts at
# once, so it waits for them.
resource "time_sleep" "iam" {
  create_duration = "20s"
  depends_on      = [aws_iam_role_policy.pipeline, aws_iam_role_policy.build]
}

resource "aws_codepipeline" "main" {
  name          = "ops-copilot"
  role_arn      = aws_iam_role.pipeline.arn
  pipeline_type = "V2"
  depends_on    = [time_sleep.iam, aws_cloudwatch_log_group.build] # its first run starts at once

  artifact_store {
    location = aws_s3_bucket.pipeline.id
    type     = "S3"
  }

  stage {
    name = "Source"
    action {
      name             = "Source"
      category         = "Source"
      owner            = "AWS"
      provider         = "S3"
      version          = "1"
      output_artifacts = ["source"]
      configuration = {
        S3Bucket             = aws_s3_bucket.pipeline.id
        S3ObjectKey          = aws_s3_object.source.key
        PollForSourceChanges = "false" # ship.sh starts each run
      }
    }
  }

  # Ops Copilot answers the golden set with the new prompt, and a judge scores it
  stage {
    name = "Gate"
    action {
      name            = "GoldenSet"
      category        = "Build"
      owner           = "AWS"
      provider        = "CodeBuild"
      version         = "1"
      input_artifacts = ["source"]
      configuration   = { ProjectName = aws_codebuild_project.stage["gate"].name }
    }
  }

  # Only a prompt that passed the gate gets here
  stage {
    name = "Deploy"
    action {
      name            = "PublishPrompt"
      category        = "Build"
      owner           = "AWS"
      provider        = "CodeBuild"
      version         = "1"
      input_artifacts = ["source"]
      configuration   = { ProjectName = aws_codebuild_project.stage["deploy"].name }
    }
  }
}
