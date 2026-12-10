output "harness_arn" {
  value = aws_bedrockagentcore_harness.investigator.arn
}

output "gateway_url" {
  value = aws_bedrockagentcore_gateway.ops.gateway_url
}
