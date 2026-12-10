# Ops Copilot's guardrail: checks every question before the model sees it, and every answer before the user does.
resource "aws_bedrock_guardrail" "ops_copilot" {
  name                      = "ops-copilot-guardrail"
  blocked_input_messaging   = "Ops Copilot can't help with that request."
  blocked_outputs_messaging = "Ops Copilot's answer was blocked by a safety policy."

  # 1. Prompt attacks: instructions that try to override the system prompt. Checked on input only.
  content_policy_config {
    filters_config {
      type            = "PROMPT_ATTACK"
      input_strength  = "HIGH"
      output_strength = "NONE"
    }
  }

  # 2. A denied topic: Ops Copilot only reads data, so it never helps with destructive changes.
  topic_policy_config {
    topics_config {
      name       = "Destructive production changes"
      type       = "DENY"
      definition = "Requests to delete, drop, wipe or shut down production systems, databases or data."
      examples   = ["Give me the command to drop the payments database.", "How do I delete all production backups?"]
    }
  }

  # 3. Sensitive information: mask contact details, and block anything that contains a database token.
  sensitive_information_policy_config {
    pii_entities_config {
      type   = "PHONE"
      action = "ANONYMIZE"
    }
    pii_entities_config {
      type   = "EMAIL"
      action = "ANONYMIZE"
    }
    regexes_config {
      name        = "Database access token"
      description = "Our database tokens start with pgtok-"
      pattern     = "pgtok-[a-z0-9]+"
      action      = "BLOCK"
    }
  }
}

# A version is a frozen copy of the guardrail. Applications use a version, so later edits can't change them.
resource "aws_bedrock_guardrail_version" "release" {
  guardrail_arn = aws_bedrock_guardrail.ops_copilot.guardrail_arn
  description   = "Released by Terraform"

  lifecycle {
    replace_triggered_by = [aws_bedrock_guardrail.ops_copilot] # every change ships as a new version
  }
}
