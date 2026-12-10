# The agent: an AgentCore harness. We choose the model, the instructions and the tools; AgentCore runs the loop.

# The harness's role: call the model, call our gateway, and write its logs and traces.
resource "aws_iam_role" "agent" {
  name = "ops-copilot-agent"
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

locals {
  account = data.aws_caller_identity.current.account_id
}

resource "aws_iam_role_policy" "agent" {
  role = aws_iam_role.agent.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "Model"
        Effect = "Allow"
        Action = ["bedrock:InvokeModel", "bedrock:InvokeModelWithResponseStream"]
        Resource = [
          "arn:aws:bedrock:${var.region}:${local.account}:inference-profile/${var.model_id}",
          "arn:aws:bedrock:*::foundation-model/${trimprefix(var.model_id, "us.")}", # every US Region it routes to
        ]
      },
      {
        Sid      = "Tools"
        Effect   = "Allow"
        Action   = "bedrock-agentcore:InvokeGateway"
        Resource = aws_bedrockagentcore_gateway.ops.gateway_arn
      },
      {
        Sid      = "ManagedImage" # the harness pulls its managed container image from ECR Public
        Effect   = "Allow"
        Action   = ["ecr-public:GetAuthorizationToken", "sts:GetServiceBearerToken"]
        Resource = "*"
      },
      {
        Sid    = "Logs"
        Effect = "Allow"
        Action = ["logs:CreateLogGroup", "logs:DescribeLogStreams", "logs:CreateLogStream", "logs:PutLogEvents"]
        Resource = [
          "arn:aws:logs:${var.region}:${local.account}:log-group:/aws/bedrock-agentcore/runtimes/*",
          "arn:aws:logs:${var.region}:${local.account}:log-group:/aws/bedrock-agentcore/runtimes/*:log-stream:*",
        ]
      },
      {
        Sid      = "Traces"
        Effect   = "Allow"
        Action   = ["xray:PutTraceSegments", "xray:PutTelemetryRecords", "logs:DescribeLogGroups"]
        Resource = "*"
      },
      {
        Sid       = "Metrics"
        Effect    = "Allow"
        Action    = "cloudwatch:PutMetricData"
        Resource  = "*"
        Condition = { StringEquals = { "cloudwatch:namespace" = "bedrock-agentcore" } }
      },
      {
        Sid    = "WorkloadIdentity"
        Effect = "Allow"
        Action = ["bedrock-agentcore:GetWorkloadAccessToken", "bedrock-agentcore:GetWorkloadAccessTokenForJWT"]
        Resource = [
          "arn:aws:bedrock-agentcore:${var.region}:${local.account}:workload-identity-directory/default",
          "arn:aws:bedrock-agentcore:${var.region}:${local.account}:workload-identity-directory/default/workload-identity/harness_ops_copilot_investigator-*",
        ]
      },
    ]
  })
}

resource "aws_bedrockagentcore_harness" "investigator" {
  harness_name       = "ops_copilot_investigator"
  execution_role_arn = aws_iam_role.agent.arn

  model {
    bedrock_model_config {
      model_id    = var.model_id
      temperature = 0
    }
  }

  # The instructions live in their own file, so changing them is a small, reviewable diff.
  system_prompt {
    text = file("${path.module}/system_prompt.txt")
  }

  # One tool source: our gateway, which offers get_error_rate and list_deployments.
  tool {
    type = "agentcore_gateway"
    name = "ops-tools"
    config {
      agentcore_gateway {
        gateway_arn = aws_bedrockagentcore_gateway.ops.gateway_arn
        outbound_auth {
          aws_iam = true # the harness signs its calls to the gateway with its own role
        }
      }
    }
  }

  # Only the gateway's tools. Without this list, the built-in tools (shell, files) are allowed too.
  allowed_tools = ["@ops-tools/*"]

  # Stopping conditions for the agent loop.
  max_iterations  = 6
  timeout_seconds = 120

  memory {
    disabled {} # each question stands alone in this lab
  }

  depends_on = [aws_iam_role_policy.agent, aws_bedrockagentcore_gateway_target.tools]
}
