# The front door: monitoring sends each alarm to POST /alarms, and the API starts the workflow.
# No Lambda function in between: API Gateway calls Step Functions directly.
resource "aws_apigatewayv2_api" "alarms" {
  name          = "ops-copilot-alarms"
  protocol_type = "HTTP"
}

resource "aws_apigatewayv2_integration" "start" {
  api_id              = aws_apigatewayv2_api.alarms.id
  integration_type    = "AWS_PROXY"
  integration_subtype = "StepFunctions-StartExecution"
  credentials_arn     = aws_iam_role.api.arn
  request_parameters = {
    StateMachineArn = aws_sfn_state_machine.incident.arn
    Name            = "$request.body.name"
    Input           = "$request.body"
  }
}

resource "aws_apigatewayv2_route" "alarms" {
  api_id             = aws_apigatewayv2_api.alarms.id
  route_key          = "POST /alarms"
  target             = "integrations/${aws_apigatewayv2_integration.start.id}"
  authorization_type = "AWS_IAM" # only signed requests from our account get in
}

resource "aws_apigatewayv2_stage" "default" {
  api_id      = aws_apigatewayv2_api.alarms.id
  name        = "$default"
  auto_deploy = true

  default_route_settings {
    throttling_rate_limit  = 5 # requests per second, so an alarm storm can't flood the model
    throttling_burst_limit = 10
  }
}

resource "aws_iam_role" "api" {
  name = "ops-copilot-alarms-api"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "apigateway.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "api" {
  role = aws_iam_role.api.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "states:StartExecution"
      Resource = aws_sfn_state_machine.incident.arn
    }]
  })
}
