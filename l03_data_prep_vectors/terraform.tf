terraform {
  required_version = ">= 1.13"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.72"
    }
    archive = {
      source  = "hashicorp/archive"
      version = "~> 2.8"
    }
  }

  # State lives in the bucket from Lab L01. Its name is passed at init: -backend-config=backend.hcl
  backend "s3" {
    key          = "labs/l03/terraform.tfstate"
    region       = "us-east-1"
    use_lockfile = true
  }
}

# Credentials come from your IAM Identity Center session (AWS_PROFILE), never from this file.
provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Course    = "aws-genai"
      Lab       = "l03"
      ManagedBy = "terraform"
      ExpiresAt = var.expires_at # the L01 leftover report emails you if this lab outlives it
    }
  }
}
