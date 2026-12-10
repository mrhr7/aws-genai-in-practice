# The golden set: six incident questions with the answers our runbook gives. Two versions of the prompt:
# v1 sends the question alone, v2 sends the runbook first, as Ops Copilot does.
locals {
  golden  = jsondecode(file("${path.module}/golden.json"))
  runbook = file("${path.module}/runbook.md")
  prompts = {
    v1 = [for g in local.golden : g.question]
    v2 = [for g in local.golden : "Answer from this runbook, in at most two sentences.\n\n${local.runbook}\n\nQuestion: ${g.question}"]
  }
}

resource "aws_s3_bucket" "eval" {
  bucket_prefix = "ops-copilot-eval-"
  force_destroy = true # the job writes its results here; destroy removes them too
}

resource "aws_s3_bucket_cors_configuration" "eval" { # the Bedrock console reads datasets and results from the browser
  bucket = aws_s3_bucket.eval.id
  cors_rule {
    allowed_methods = ["GET", "PUT", "POST", "DELETE"]
    allowed_origins = ["*"]
    allowed_headers = ["*"]
    expose_headers  = ["Access-Control-Allow-Origin"]
  }
}

# One JSON line per question: the prompt, and the reference answer the judge compares with.
resource "aws_s3_object" "dataset" {
  for_each = local.prompts
  bucket   = aws_s3_bucket.eval.id
  key      = "datasets/golden-${each.key}.jsonl"
  content = join("\n", [for i, p in each.value : jsonencode({
    prompt            = p
    referenceResponse = local.golden[i].answer
  })])
}
