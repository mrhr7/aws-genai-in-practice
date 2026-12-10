# A saved Logs Insights query: tokens per investigation, from the request metadata in every log record.
resource "aws_cloudwatch_query_definition" "tokens" {
  name            = "ops-copilot/tokens-per-investigation"
  log_group_names = [aws_cloudwatch_log_group.invocations.name]
  query_string    = <<-EOT
    filter ispresent(requestMetadata.investigation)
    | stats count(*) as calls,
            sum(input.inputTokenCount) as new_input_tokens,
            sum(input.cacheReadInputTokenCount) as cache_read_tokens
      by requestMetadata.investigation
  EOT
}
