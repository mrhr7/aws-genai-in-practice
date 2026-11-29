output "budget_name" {
  value = aws_budgets_budget.sandbox.name
}

output "anomaly_monitor_arn" {
  value = local.anomaly_monitor_arn
}

output "state_bucket" {
  description = "Remote state bucket for every later lab."
  value       = aws_s3_bucket.tfstate.bucket
}

output "leftover_function" {
  value = aws_lambda_function.leftovers.function_name
}

# paste into later labs: S3 native state locking (use_lockfile), no DynamoDB table needed
output "backend_snippet" {
  value = <<-EOT
    backend "s3" {
      bucket       = "${aws_s3_bucket.tfstate.bucket}"
      key          = "labs/<lab>/terraform.tfstate"
      region       = "${var.region}"
      use_lockfile = true
    }
  EOT
}
