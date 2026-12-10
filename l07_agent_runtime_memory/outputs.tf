output "runtime_arn" {
  value = aws_bedrockagentcore_agent_runtime.chat.agent_runtime_arn
}

output "memory_id" {
  value = var.use_memory ? aws_bedrockagentcore_memory.chat[0].id : "none"
}
