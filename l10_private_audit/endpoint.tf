# The private path to Bedrock: an interface endpoint in our subnet, for bedrock-runtime only.
resource "aws_security_group" "endpoint" {
  count  = var.private_endpoint ? 1 : 0
  name   = "ops-copilot-bedrock-endpoint"
  vpc_id = aws_vpc.private.id
  ingress {
    from_port       = 443
    to_port         = 443
    protocol        = "tcp"
    security_groups = [aws_security_group.function.id] # only our function may connect
  }
}

resource "aws_vpc_endpoint" "bedrock_runtime" {
  count               = var.private_endpoint ? 1 : 0
  vpc_id              = aws_vpc.private.id
  service_name        = "com.amazonaws.${var.region}.bedrock-runtime"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = [aws_subnet.private.id]
  security_group_ids  = [aws_security_group.endpoint[0].id]
  private_dns_enabled = true # the normal Bedrock hostname now resolves to this endpoint
  tags                = { Name = "ops-copilot-bedrock-runtime" }

  # The endpoint policy: through this endpoint, only Nova Micro can be called.
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = "*"
      Action    = ["bedrock:InvokeModel", "bedrock:InvokeModelWithResponseStream"]
      Resource  = "arn:aws:bedrock:${var.region}::foundation-model/amazon.nova-micro-v1:0"
    }]
  })
}
