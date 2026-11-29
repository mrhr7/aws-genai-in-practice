variable "region" {
  description = "Region for the course; Bedrock model availability is widest in us-east-1."
  type        = string
  default     = "us-east-1"
}

variable "alert_email" {
  description = "Where budget, anomaly and leftover alerts go."
  type        = string

  validation {
    condition     = can(regex("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$", var.alert_email))
    error_message = "alert_email must be an email address, like you@example.com."
  }
}

variable "monthly_budget_usd" {
  description = "Monthly cost budget for the sandbox account."
  type        = number
  default     = 15
}

variable "early_warning_usd" {
  description = "Actual spend that triggers the first, early alert."
  type        = number
  default     = 5
}

variable "anomaly_threshold_usd" {
  description = "Only anomalies with at least this total cost impact are emailed."
  type        = number
  default     = 5
}

variable "existing_anomaly_monitor_arn" {
  description = "ARN of an existing AWS services anomaly monitor to reuse; null creates one."
  type        = string
  default     = null
}
