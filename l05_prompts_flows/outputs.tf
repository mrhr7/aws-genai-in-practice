output "flow_id" {
  value = aws_bedrockagent_flow.triage.id
}

output "prompt_ids" {
  value = { for k, p in aws_bedrockagent_prompt.triage : k => p.id }
}
