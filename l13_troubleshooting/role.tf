data "aws_caller_identity" "current" {}

# Ops Copilot runs as this role. Anyone in our account who may assume roles can use it, for this lab.
resource "aws_iam_role" "app" {
  name = "ops-copilot-app"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root" }
      Action    = "sts:AssumeRole"
    }]
  })
}

locals {
  model = "amazon.nova-micro-v1:0"

  # Nova Micro in our Region only
  in_region = ["arn:aws:bedrock:${var.region}::foundation-model/${local.model}"]

  # the cross-Region inference profile, and the model in every Region the profile can send a request to
  cross_region = [
    "arn:aws:bedrock:${var.region}:${data.aws_caller_identity.current.account_id}:inference-profile/us.${local.model}",
    "arn:aws:bedrock:*::foundation-model/${local.model}",
  ]
}

resource "aws_iam_role_policy" "invoke" {
  name = "invoke-nova-micro"
  role = aws_iam_role.app.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "bedrock:InvokeModel"
      Resource = var.cross_region ? local.cross_region : local.in_region
    }]
  })
}
