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
  description = "The model every prompt uses. A one-word label and two short texts don't need a big model."
  type        = string
  default     = "amazon.nova-micro-v1:0"
}

variable "prompt_version" {
  description = "Which saved version of the prompts the flow uses. null means the working draft, which anyone can edit."
  type        = number
  default     = null
}
