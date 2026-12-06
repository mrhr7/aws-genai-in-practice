# AgentCore Memory: stores each conversation as events, outside the agent's process.
# Short-term memory only: the agent reads back the turns of its own session. No long-term strategies.
resource "aws_bedrockagentcore_memory" "chat" {
  count = var.use_memory ? 1 : 0

  name                  = "ops_copilot_chat"
  description           = "Ops Copilot conversations, one session per incident"
  event_expiry_duration = 7 # days; the events delete themselves after that
}
