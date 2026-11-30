# The documents bucket: runbooks and postmortems, each tagged with the service and team it belongs to.
locals {
  docs = {
    "runbooks/payments-api-crash-loop.md"      = { service = "payments-api", team = "payments" }
    "runbooks/payments-api-db-pool.md"         = { service = "payments-api", team = "payments" }
    "runbooks/checkout-api-high-latency.md"    = { service = "checkout-api", team = "checkout" }
    "runbooks/edge-rotate-tls-certificate.md"  = { service = "edge", team = "platform" }
    "postmortems/2026-10-14-double-charge.md"  = { service = "checkout-api", team = "checkout" }
    "postmortems/2026-09-02-payments-down.pdf" = { service = "payments-api", team = "payments" }
    "runbooks/untitled-draft.md"               = {} # no service, no team: validation rejects it
  }
}

resource "aws_s3_bucket" "docs" {
  bucket_prefix = "ops-copilot-docs-" # S3 adds a unique suffix
  force_destroy = true                # a lab: destroy also deletes the objects
}

resource "aws_s3_object" "doc" {
  for_each     = local.docs
  bucket       = aws_s3_bucket.docs.id
  key          = each.key
  source       = "${path.module}/docs/${each.key}"
  source_hash  = filemd5("${path.module}/docs/${each.key}")
  content_type = endswith(each.key, ".pdf") ? "application/pdf" : "text/markdown"
  metadata     = each.value # becomes x-amz-meta-service and x-amz-meta-team
}
