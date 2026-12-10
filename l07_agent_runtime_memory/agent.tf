# The agent: our own Python code, hosted on AgentCore Runtime. AgentCore runs it in an isolated
# microVM for each session, and scales it; we only bring the code.

data "aws_caller_identity" "current" {}

locals {
  account = data.aws_caller_identity.current.account_id
}

# The runtime's role: call the model, write logs and traces, and (with memory) read and write events.
resource "aws_iam_role" "agent" {
  name = "ops-copilot-chat"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "bedrock-agentcore.amazonaws.com" }
      Action    = "sts:AssumeRole"
      Condition = { StringEquals = { "aws:SourceAccount" = local.account } }
    }]
  })
}

resource "aws_iam_role_policy" "agent" {
  role = aws_iam_role.agent.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = concat([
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
        Sid      = "Code" # the runtime reads our code package
        Effect   = "Allow"
        Action   = "s3:GetObject"
        Resource = "${aws_s3_bucket.code.arn}/*"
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
          "arn:aws:bedrock-agentcore:${var.region}:${local.account}:workload-identity-directory/default/workload-identity/ops_copilot_chat-*",
        ]
      },
      ], var.use_memory ? [{
        Sid    = "Memory" # only this memory, and only its events
        Effect = "Allow"
        Action = ["bedrock-agentcore:CreateEvent", "bedrock-agentcore:ListEvents", "bedrock-agentcore:GetEvent",
        "bedrock-agentcore:GetMemory"]
        Resource = aws_bedrockagentcore_memory.chat[0].arn
    }] : [])
  })
}

resource "aws_bedrockagentcore_agent_runtime" "chat" {
  agent_runtime_name = "ops_copilot_chat"
  role_arn           = aws_iam_role.agent.arn

  agent_runtime_artifact {
    code_configuration {
      entry_point = ["main.py"]
      runtime     = "PYTHON_3_13"
      code {
        s3 {
          bucket = aws_s3_bucket.code.id
          prefix = aws_s3_object.agent.key # a new key for every new package, so the runtime updates
        }
      }
    }
  }

  network_configuration {
    network_mode = "PUBLIC"
  }

  environment_variables = merge(
    { MODEL_ID = var.model_id },
    var.use_memory ? { MEMORY_ID = aws_bedrockagentcore_memory.chat[0].id } : {},
  )

  depends_on = [aws_iam_role_policy.agent]
}
