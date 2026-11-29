# Cost Anomaly Detection: many accounts already have an AWS managed "AWS services" monitor.
# Reuse it if you pass its ARN; otherwise create one.
resource "aws_ce_anomaly_monitor" "services" {
  count = var.existing_anomaly_monitor_arn == null ? 1 : 0

  name              = "aws-genai-services"
  monitor_type      = "DIMENSIONAL"
  monitor_dimension = "SERVICE"
}

locals {
  anomaly_monitor_arn = coalesce(var.existing_anomaly_monitor_arn, one(aws_ce_anomaly_monitor.services[*].arn))
}

# A daily email summary of anomalies whose total cost impact is at least the threshold.
resource "aws_ce_anomaly_subscription" "daily" {
  name             = "aws-genai-daily"
  frequency        = "DAILY"
  monitor_arn_list = [local.anomaly_monitor_arn]

  subscriber {
    type    = "EMAIL"
    address = var.alert_email
  }

  threshold_expression {
    dimension {
      key           = "ANOMALY_TOTAL_IMPACT_ABSOLUTE"
      match_options = ["GREATER_THAN_OR_EQUAL"]
      values        = [tostring(var.anomaly_threshold_usd)]
    }
  }
}
