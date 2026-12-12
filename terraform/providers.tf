terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.80"
    }
  }

  # Isolated local state by default for zero-cost student setup.
  # For team remote state, uncomment and configure an isolated S3 backend:
  # backend "s3" {
  #   bucket       = "cloudforge-next-tfstate-<account-id>"
  #   key          = "uc11/terraform.tfstate"
  #   region       = "ap-south-1"
  #   encrypt      = true
  #   use_lockfile = true
  # }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project    = "CloudForge-Next"
      UseCase    = "UC11-Static-Website-CICD"
      ManagedBy  = "Terraform"
      Owner      = var.owner_tag
      CostCenter = "Academic-DevOps-ESE"
    }
  }
}

# ACM certificates for CloudFront must be provisioned in us-east-1
provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"

  default_tags {
    tags = {
      Project    = "CloudForge-Next"
      UseCase    = "UC11-Static-Website-CICD"
      ManagedBy  = "Terraform"
      Owner      = var.owner_tag
      CostCenter = "Academic-DevOps-ESE"
    }
  }
}
