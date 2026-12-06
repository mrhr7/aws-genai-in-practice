output "invocation_log_group" {
  value = aws_cloudwatch_log_group.invocations.name
}

output "dashboard" {
  value = aws_cloudwatch_dashboard.ops_copilot.dashboard_name
}
