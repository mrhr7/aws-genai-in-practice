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
  description = "The agent's model: a small, fast model that is good at calling tools (a US cross-Region profile)."
  type        = string
  default     = "us.amazon.nova-2-lite-v1:0"
}

variable "use_memory" {
  description = "Keep each conversation in AgentCore Memory, instead of in the agent's process."
  type        = bool
  default     = false
}
