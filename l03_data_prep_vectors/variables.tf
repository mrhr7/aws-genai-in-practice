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

variable "embedding_model" {
  description = "The embedding model on Amazon Bedrock."
  type        = string
  default     = "amazon.titan-embed-text-v2:0"
}

variable "dimensions" {
  description = "Vector size. Titan Text Embeddings V2 returns 1024, 512 or 256; the index must use the same."
  type        = number
  default     = 1024
}
