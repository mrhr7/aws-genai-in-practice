# Ops Copilot reads its system prompt from this parameter. The pipeline's Deploy stage writes it.
resource "aws_ssm_parameter" "prompt" {
  name  = "/ops-copilot/system-prompt"
  type  = "String"
  value = "not deployed yet"

  lifecycle {
    ignore_changes = [value]
  }
}
