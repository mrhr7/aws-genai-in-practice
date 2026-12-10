output "guardrail_id" {
  value = aws_bedrock_guardrail.ops_copilot.guardrail_id
}

output "guardrail_version" {
  value = aws_bedrock_guardrail_version.release.version
}
