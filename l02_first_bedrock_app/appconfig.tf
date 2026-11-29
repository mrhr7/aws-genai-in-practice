# The model ID and its settings live in AWS AppConfig, so switching models needs no redeploy.
resource "aws_appconfig_application" "ops_copilot" {
  name = "ops-copilot"
}

resource "aws_appconfig_environment" "lab" {
  application_id = aws_appconfig_application.ops_copilot.id
  name           = "lab"
}

resource "aws_appconfig_configuration_profile" "model" {
  application_id = aws_appconfig_application.ops_copilot.id
  name           = "model"
  location_uri   = "hosted"
  type           = "AWS.Freeform"

  # Every new version is checked against this schema before it can be deployed.
  validator {
    type = "JSON_SCHEMA"
    content = jsonencode({
      "$schema"            = "http://json-schema.org/draft-07/schema#"
      type                 = "object"
      required             = ["model_id", "max_tokens", "temperature"]
      additionalProperties = false
      properties = {
        model_id    = { type = "string", minLength = 1 }
        max_tokens  = { type = "integer", minimum = 1, maximum = 1000 }
        temperature = { type = "number", minimum = 0, maximum = 1 }
      }
    })
  }
}

resource "aws_appconfig_hosted_configuration_version" "model" {
  application_id           = aws_appconfig_application.ops_copilot.id
  configuration_profile_id = aws_appconfig_configuration_profile.model.configuration_profile_id
  content_type             = "application/json"
  content = jsonencode({
    model_id    = aws_bedrock_inference_profile.summarizer.arn
    max_tokens  = var.max_tokens
    temperature = 0
  })
}

# Instant, for a lab. In production: a gradual rollout with a bake time, and an alarm that rolls back.
resource "aws_appconfig_deployment_strategy" "instant" {
  name                           = "ops-copilot-instant"
  deployment_duration_in_minutes = 0
  growth_factor                  = 100
  final_bake_time_in_minutes     = 0
  replicate_to                   = "NONE"
}

resource "aws_appconfig_deployment" "model" {
  application_id           = aws_appconfig_application.ops_copilot.id
  environment_id           = aws_appconfig_environment.lab.environment_id
  configuration_profile_id = aws_appconfig_configuration_profile.model.configuration_profile_id
  configuration_version    = aws_appconfig_hosted_configuration_version.model.version_number
  deployment_strategy_id   = aws_appconfig_deployment_strategy.instant.id
}
