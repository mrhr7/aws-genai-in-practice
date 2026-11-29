# The system inference profile routes Nova Micro requests across several US Regions.
data "aws_bedrock_inference_profile" "source" {
  inference_profile_id = var.source_profile
}

# An application inference profile: a copy that only Ops Copilot uses. Its own ARN and tags
# let you track this application's usage and cost apart from everything else.
resource "aws_bedrock_inference_profile" "summarizer" {
  name        = "ops-copilot-summarizer"
  description = "Ops Copilot alarm summaries"

  model_source {
    copy_from = data.aws_bedrock_inference_profile.source.inference_profile_arn
  }

  tags = {
    App = "ops-copilot"
  }
}
