output "api_url" {
  value = aws_apigatewayv2_api.alarms.api_endpoint
}

output "approval_queue_url" {
  value = var.require_approval ? aws_sqs_queue.approvals[0].url : "none"
}
