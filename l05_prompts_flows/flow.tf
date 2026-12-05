# The alert-triage flow: classify the alarm, then page someone for a SEV1, or open a ticket for anything else.
#
#   FlowInput --> classify --> route --SEV1--> page   --> PageOut
#                                    \-other-> ticket --> TicketOut

data "aws_caller_identity" "current" {}

# The flow runs with its own role: it may read our three prompts and call the model, nothing else.
resource "aws_iam_role" "flow" {
  name = "ops-copilot-triage-flow"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "bedrock.amazonaws.com" }
      Action    = "sts:AssumeRole"
      Condition = { StringEquals = { "aws:SourceAccount" = data.aws_caller_identity.current.account_id } }
    }]
  })
}

resource "aws_iam_role_policy" "flow" {
  role = aws_iam_role.flow.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["bedrock:GetPrompt", "bedrock:RenderPrompt"]
        Resource = [for p in aws_bedrockagent_prompt.triage : "${p.arn}*"] # the prompts and their versions
      },
      {
        Effect   = "Allow"
        Action   = "bedrock:InvokeModel"
        Resource = "arn:aws:bedrock:${var.region}::foundation-model/${var.model_id}"
      },
    ]
  })
}

resource "aws_bedrockagent_flow" "triage" {
  name               = "alert-triage"
  description        = "Pages for SEV1 alarms, opens a ticket for everything else"
  execution_role_arn = aws_iam_role.flow.arn

  definition {
    # The flow's input: the alarm text.
    node {
      name = "FlowInput"
      type = "Input"
      configuration {
        input {}
      }
      output {
        name = "document"
        type = "String"
      }
    }

    # One prompt node per prompt. Each passes the alarm into the prompt's {{alarm}} variable.
    dynamic "node" {
      for_each = { classify = "triage-classify", page = "triage-page", ticket = "triage-ticket" }
      content {
        name = node.key
        type = "Prompt"
        configuration {
          prompt {
            source_configuration {
              resource {
                # No version: the prompt's working draft. A version number: that saved, unchangeable version.
                prompt_arn = (var.prompt_version == null
                  ? aws_bedrockagent_prompt.triage[node.value].arn
                : "${aws_bedrockagent_prompt.triage[node.value].arn}:${var.prompt_version}")
              }
            }
          }
        }
        input {
          name       = "alarm" # must match the prompt's variable
          type       = "String"
          expression = "$.data"
        }
        output {
          name = "modelCompletion"
          type = "String"
        }
      }
    }

    # The condition node reads the label from classify. The first condition that is true wins.
    node {
      name = "route"
      type = "Condition"
      configuration {
        condition {
          condition {
            name       = "IsSev1"
            expression = "severity == \"SEV1\""
          }
          condition {
            name = "default" # everything else
          }
        }
      }
      input {
        name       = "severity"
        type       = "String"
        expression = "$.data"
      }
    }

    # Two outputs: the flow returns whichever one the route reached.
    dynamic "node" {
      for_each = toset(["PageOut", "TicketOut"])
      content {
        name = node.key
        type = "Output"
        configuration {
          output {}
        }
        input {
          name       = "document"
          type       = "String"
          expression = "$.data"
        }
      }
    }

    # Data connections (names: letters and digits only) carry values from one node's output to another node's input.
    dynamic "connection" {
      for_each = {
        "InputToClassify" = ["FlowInput", "document", "classify", "alarm"]
        "InputToPage"     = ["FlowInput", "document", "page", "alarm"]
        "InputToTicket"   = ["FlowInput", "document", "ticket", "alarm"]
        "ClassifyToRoute" = ["classify", "modelCompletion", "route", "severity"]
        "PageToOut"       = ["page", "modelCompletion", "PageOut", "document"]
        "TicketToOut"     = ["ticket", "modelCompletion", "TicketOut", "document"]
      }
      content {
        name   = connection.key
        source = connection.value[0]
        target = connection.value[2]
        type   = "Data"
        configuration {
          data {
            source_output = connection.value[1]
            target_input  = connection.value[3]
          }
        }
      }
    }

    # Conditional connections: which way the route sends the flow.
    connection {
      name   = "RouteSev1"
      source = "route"
      target = "page"
      type   = "Conditional"
      configuration {
        conditional {
          condition = "IsSev1"
        }
      }
    }
    connection {
      name   = "RouteDefault"
      source = "route"
      target = "ticket"
      type   = "Conditional"
      configuration {
        conditional {
          condition = "default"
        }
      }
    }
  }

  depends_on = [aws_iam_role_policy.flow]
}
