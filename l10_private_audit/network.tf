# A private network: one subnet, no internet gateway, no NAT gateway. Nothing in it can reach the internet.
data "aws_availability_zones" "available" {
  state = "available"
}

resource "aws_vpc" "private" {
  cidr_block           = "10.20.0.0/24"
  enable_dns_support   = true
  enable_dns_hostnames = true # needed for the endpoint's private DNS name
  tags                 = { Name = "ops-copilot-private" }
}

resource "aws_subnet" "private" {
  vpc_id            = aws_vpc.private.id
  cidr_block        = "10.20.0.0/26"
  availability_zone = data.aws_availability_zones.available.names[0]
  tags              = { Name = "ops-copilot-private" }
}

# The function may only send HTTPS, and only inside the VPC.
resource "aws_security_group" "function" {
  name   = "ops-copilot-function"
  vpc_id = aws_vpc.private.id
  egress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [aws_vpc.private.cidr_block]
  }
}
