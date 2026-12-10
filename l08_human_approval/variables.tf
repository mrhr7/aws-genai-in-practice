variable "region" {
  description = "Region for the course; Bedrock model availability is widest in us-east-1."
  type        = string
  default     = "us-east-1"
}

variable "expires_at" {
  description = "When this lab should be gone, in UTC (RFC 3339), for example 2026-12-01T18:00:00Z."
  type        = string

  validation {
    condition     = can(formatdate("YYYY", var.expires_at))
    error_message = "expires_at must be an RFC 3339 time in UTC, like 2026-12-01T18:00:00Z."
  }
}

variable "model_id" {
  description = "The model that reads an alarm and proposes an action: small, fast and cheap."
  type        = string
  default     = "amazon.nova-micro-v1:0"
}

variable "require_approval" {
  description = "Wait for a person to approve each proposed action before the workflow acts on it."
  type        = bool
  default     = false
}
