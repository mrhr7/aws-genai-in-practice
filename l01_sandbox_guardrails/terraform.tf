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
}

# Credentials come from your IAM Identity Center session (AWS_PROFILE), never from this file.
provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Course    = "aws-genai"
      Lab       = "l01"
      ManagedBy = "terraform"
    }
  }
}
