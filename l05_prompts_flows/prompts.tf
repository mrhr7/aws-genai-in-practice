# Three prompts in Prompt Management. Each one does one small job, and each has one variable, {{alarm}},
# that the flow fills in with the alarm text.
locals {
  prompts = {
    "triage-classify" = {
      description = "Labels an alarm SEV1, SEV2 or SEV3"
      max_tokens  = 5
      text        = <<-EOT
        Classify the severity of this alarm.
        SEV1: customers can't use a core feature right now.
        SEV2: customers see errors or slowness, but can still work.
        SEV3: no customer impact.
        Answer with one word only: SEV1, SEV2 or SEV3.

        <alarm>{{alarm}}</alarm>
      EOT
    }
    "triage-page" = {
      description = "Writes a page for the on-call engineer"
      max_tokens  = 120
      text        = <<-EOT
        Write a page for the on-call engineer about this alarm, in two short sentences:
        what is broken, and the first thing to check. Plain text only.

        <alarm>{{alarm}}</alarm>
      EOT
    }
    "triage-ticket" = {
      description = "Writes a ticket for the team that owns the service"
      max_tokens  = 120
      text        = <<-EOT
        Write a ticket about this alarm for the team that owns the service. Plain text only.
        First line: a short title. Second line: one sentence that describes the problem.

        <alarm>{{alarm}}</alarm>
      EOT
    }
  }
}

resource "aws_bedrockagent_prompt" "triage" {
  for_each = local.prompts

  name            = each.key
  description     = each.value.description
  default_variant = "main"

  variant {
    name          = "main"
    template_type = "TEXT"
    model_id      = var.model_id

    template_configuration {
      text {
        text = each.value.text
        input_variable {
          name = "alarm"
        }
      }
    }

    inference_configuration {
      text {
        temperature = 0 # the same alarm gets the same answer
        max_tokens  = each.value.max_tokens
      }
    }
  }
}
