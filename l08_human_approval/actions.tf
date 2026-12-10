# The action log: every action the workflow takes, and who approved it.
resource "aws_dynamodb_table" "actions" {
  name         = "ops-copilot-actions"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "execution"

  attribute {
    name = "execution"
    type = "S"
  }
}
