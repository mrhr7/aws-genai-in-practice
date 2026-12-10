# Approval requests wait in this queue, each with the proposal and a task token, until a person answers.
resource "aws_sqs_queue" "approvals" {
  count                      = var.require_approval ? 1 : 0
  name                       = "ops-copilot-approvals"
  visibility_timeout_seconds = 10 # a message someone looked at, but did not answer, comes back quickly
}
