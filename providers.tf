provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "GUVI-Project-03"
      Environment = var.environment
      ManagedBy   = "Terraform"
    }
  }
}

data "aws_caller_identity" "current" {}
data "aws_region" "current" {}
