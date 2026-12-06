# One dashboard for Ops Copilot's model: calls, latency and tokens, from Bedrock's own metrics.
locals {
  model = ["ModelId", "amazon.nova-micro-v1:0"]
}

resource "aws_cloudwatch_dashboard" "ops_copilot" {
  dashboard_name = "ops-copilot"
  dashboard_body = jsonencode({
    start = "-PT15M" # the last 15 minutes: one lab run
    widgets = [
      {
        type = "metric", x = 0, y = 0, width = 8, height = 6
        properties = {
          title = "Model calls", region = var.region, stat = "Sum", view = "singleValue", setPeriodToTimeRange = true
          metrics = [concat(["AWS/Bedrock", "Invocations"], local.model, [{ label = "calls" }])]
        }
      },
      {
        type = "metric", x = 8, y = 0, width = 16, height = 6
        properties = {
          title = "Latency (ms)", region = var.region, period = 60, view = "timeSeries"
          metrics = [
            concat(["AWS/Bedrock", "InvocationLatency"], local.model, [{ stat = "Average", label = "average" }]),
            concat(["AWS/Bedrock", "InvocationLatency"], local.model, [{ stat = "p90", label = "p90" }]),
          ]
        }
      },
      {
        type = "metric", x = 0, y = 6, width = 24, height = 5
        properties = {
          title = "Input tokens", region = var.region, stat = "Sum", view = "singleValue", setPeriodToTimeRange = true
          metrics = [
            concat(["AWS/Bedrock", "InputTokenCount"], local.model, [{ label = "new input" }]),
            concat(["AWS/Bedrock", "CacheWriteInputTokenCount"], local.model, [{ label = "written to cache" }]),
            concat(["AWS/Bedrock", "CacheReadInputTokenCount"], local.model, [{ label = "read from cache" }]),
          ]
        }
      },
    ]
  })
}
