# AgentCore Gateway: turns our Lambda function into MCP tools that any agent can discover and call.
data "aws_caller_identity" "current" {}

# The gateway's own role: the only thing it may do is call our tools function.
resource "aws_iam_role" "gateway" {
  name = "ops-copilot-gateway"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "bedrock-agentcore.amazonaws.com" }
      Action    = "sts:AssumeRole"
      Condition = { StringEquals = { "aws:SourceAccount" = data.aws_caller_identity.current.account_id } }
    }]
  })
}

resource "aws_iam_role_policy" "gateway" {
  role = aws_iam_role.gateway.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "lambda:InvokeFunction"
      Resource = aws_lambda_function.tools.arn
    }]
  })
}

resource "aws_bedrockagentcore_gateway" "ops" {
  name            = "ops-copilot-gateway"
  role_arn        = aws_iam_role.gateway.arn
  protocol_type   = "MCP"
  authorizer_type = "AWS_IAM" # callers sign their requests with IAM, like any AWS API
}

# A target: the Lambda function, and the description of each tool. The model reads these descriptions
# to decide which tool to call, and with which arguments.
resource "aws_bedrockagentcore_gateway_target" "tools" {
  gateway_identifier = aws_bedrockagentcore_gateway.ops.gateway_id
  name               = "ops-tools"

  credential_provider_configuration {
    gateway_iam_role {} # the gateway calls Lambda with its own role
  }

  target_configuration {
    mcp {
      lambda {
        lambda_arn = aws_lambda_function.tools.arn

        tool_schema {
          inline_payload {
            name        = "get_error_rate"
            description = "Errors per minute for one service from 14:00 to 14:09, and its most common error message."
            input_schema {
              type = "object"
              property {
                name        = "service"
                type        = "string"
                description = "The service name, for example checkout-api"
                required    = true
              }
            }
          }
          inline_payload {
            name        = "list_deployments"
            description = "Today's deployments: time, service, version and who deployed. Optionally for one service."
            input_schema {
              type = "object"
              property {
                name        = "service"
                type        = "string"
                description = "Only this service. Leave it out to list every deployment."
              }
            }
          }
        }
      }
    }
  }

  depends_on = [aws_iam_role_policy.gateway]
}
