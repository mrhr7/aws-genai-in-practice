output "function_name" {
  value = aws_lambda_function.summarize.function_name
}

output "inference_profile_arn" {
  value = aws_bedrock_inference_profile.summarizer.arn
}

output "inference_profile_models" {
  description = "Where requests can run: the model in each Region the profile routes to."
  value       = aws_bedrock_inference_profile.summarizer.models[*].model_arn
}

# used by switch-model.sh and rollback-model.sh
output "appconfig" {
  value = {
    application = aws_appconfig_application.ops_copilot.id
    environment = aws_appconfig_environment.lab.environment_id
    profile     = aws_appconfig_configuration_profile.model.configuration_profile_id
    strategy    = aws_appconfig_deployment_strategy.instant.id
    version     = aws_appconfig_hosted_configuration_version.model.version_number # the reviewed one
  }
}
