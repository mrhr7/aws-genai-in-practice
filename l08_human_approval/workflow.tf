# The incident workflow: a model reads the alarm and proposes one action, and the workflow acts on it.
# With require_approval = true, the workflow first waits for a person to approve the proposal.

locals {
  instructions = <<-EOT
    You are Ops Copilot. Read one alarm and propose the smallest action that fixes it.
    Reply with JSON only, in this shape:
    {"severity": "SEV1, SEV2 or SEV3", "action": "rollback, restart or none",
     "services": ["service names"], "reason": "one short sentence"}
  EOT

  states = merge({
    "Propose an action" = {
      Type     = "Task"
      Resource = "arn:aws:states:::bedrock:invokeModel" # a direct Bedrock call, no Lambda function
      Arguments = {
        ModelId = "arn:aws:bedrock:${var.region}::foundation-model/${var.model_id}"
        Body = {
          system          = [{ text = local.instructions }]
          messages        = [{ role = "user", content = [{ text = "{% $states.input.alarm %}" }] }]
          inferenceConfig = { maxTokens = 300, temperature = 0 }
        }
      }
      # Keep the alarm and the model's proposal in variables that later states can read.
      Assign = {
        alarm    = "{% $states.input.alarm %}"
        proposal = "{% $parse($replace($states.result.Body.output.message.content[0].text, /```(json)?/, '')) %}"
      }
      TimeoutSeconds = 30
      Retry = [{
        ErrorEquals     = ["Bedrock.ThrottlingException"]
        IntervalSeconds = 2, BackoffRate = 2, MaxAttempts = 3, JitterStrategy = "FULL"
      }]
      Catch = [{ ErrorEquals = ["States.ALL"], Next = "Hand over to on-call" }]
      Next  = var.require_approval ? "Wait for approval" : "Act on the proposal"
    }

    "Act on the proposal" = {
      # In this lab, acting means writing the action to a table, so nothing real is rolled back.
      Type     = "Task"
      Resource = "arn:aws:states:::dynamodb:putItem"
      Arguments = {
        TableName = aws_dynamodb_table.actions.name
        Item = {
          execution   = { S = "{% $states.context.Execution.Name %}" }
          action      = { S = "{% $proposal.action %}" }
          services    = { S = "{% $join($proposal.services, ', ') %}" }
          reason      = { S = "{% $proposal.reason %}" }
          approved_by = { S = var.require_approval ? "{% $approved_by %}" : "nobody" }
        }
      }
      End = true
    }

    "Hand over to on-call" = {
      Type    = "Pass"
      Comment = "The model failed or nobody answered: a person handles this alarm, and nothing is done automatically."
      End     = true
    }
  }, var.require_approval ? local.approval_states : null)

  approval_states = {
    "Wait for approval" = {
      Type     = "Task"
      Resource = "arn:aws:states:::sqs:sendMessage.waitForTaskToken" # pause until someone sends the token back
      Arguments = {
        QueueUrl = one(aws_sqs_queue.approvals[*].url)
        MessageBody = {
          alarm    = "{% $alarm %}"
          proposal = "{% $proposal %}"
          token    = "{% $states.context.Task.Token %}"
        }
      }
      Assign         = { approved_by = "{% $states.result.approved_by %}" }
      TimeoutSeconds = 900 # nobody answered in 15 minutes
      Catch = [
        { ErrorEquals = ["Rejected"], Next = "Rejected: do nothing" },
        { ErrorEquals = ["States.Timeout"], Next = "Hand over to on-call" },
      ]
      Next = "Act on the proposal"
    }

    "Rejected: do nothing" = {
      Type = "Pass"
      End  = true
    }
  }
}

resource "aws_sfn_state_machine" "incident" {
  name     = "ops-copilot-incident-actions"
  role_arn = aws_iam_role.workflow.arn
  type     = "STANDARD" # only Standard workflows can wait for a task token

  definition = jsonencode({
    Comment       = "Ops Copilot proposes an action for an alarm, then acts on it"
    QueryLanguage = "JSONata"
    StartAt       = "Propose an action"
    States        = local.states
  })
}

# What the workflow may do: call one model, write one table, and send to the approval queue.
resource "aws_iam_role" "workflow" {
  name = "ops-copilot-incident-actions"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "states.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "workflow" {
  role = aws_iam_role.workflow.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = concat([
      {
        Effect   = "Allow"
        Action   = "bedrock:InvokeModel"
        Resource = "arn:aws:bedrock:${var.region}::foundation-model/${var.model_id}"
      },
      {
        Effect   = "Allow"
        Action   = "dynamodb:PutItem"
        Resource = aws_dynamodb_table.actions.arn
      },
      ], var.require_approval ? [{
        Effect   = "Allow"
        Action   = "sqs:SendMessage"
        Resource = one(aws_sqs_queue.approvals[*].arn)
    }] : [])
  })
}
