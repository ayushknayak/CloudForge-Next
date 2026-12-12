variable "aws_region" {
  description = "Primary AWS region for CloudForge Next resources."
  type        = string
  default     = "ap-south-1"
}

variable "project_prefix" {
  description = "Unique lowercase prefix for all CloudForge Next AWS resources."
  type        = string
  default     = "cloudforge-next"

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.project_prefix))
    error_message = "project_prefix must contain only lowercase letters, numbers, and hyphens."
  }
}

variable "owner_tag" {
  description = "Owner tag for cost allocation and governance."
  type        = string
  default     = "IT-Dept-Team"
}

variable "github_repo" {
  description = "GitHub repository in owner/repo format (used for OIDC trust and CodeConnections)."
  type        = string
  default     = "ayushknayak/CloudForge-Next"
}

variable "github_branch" {
  description = "Primary branch that triggers CI/CD."
  type        = string
  default     = "main"
}

variable "alert_email" {
  description = "Email address for CloudWatch / SNS deployment and failure alerts (leave empty to skip email subscription)."
  type        = string
  default     = ""
}

variable "enable_oidc_provider" {
  description = "Create AWS IAM OIDC identity provider for GitHub Actions (set false if one already exists in the account)."
  type        = bool
  default     = true
}

variable "existing_oidc_provider_arn" {
  description = "ARN of an existing GitHub OIDC provider if enable_oidc_provider is false."
  type        = string
  default     = ""
}

variable "enable_cloudfront" {
  description = "Provision CloudFront distributions and OAC. Keep false while AWS account CloudFront verification is pending."
  type        = bool
  default     = false
}

variable "enable_aws_cicd" {
  description = "Provision AWS CodeBuild, CodePipeline, and CodeConnections. Keep false while CodeBuild concurrency quota is 0."
  type        = bool
  default     = false
}

variable "enable_custom_domain" {
  description = "Attach an ACM certificate and custom domain aliases to CloudFront (requires validated domain and enable_cloudfront = true)."
  type        = bool
  default     = false
}

variable "staging_domain_name" {
  description = "Optional custom domain for staging CloudFront distribution."
  type        = string
  default     = ""
}

variable "production_domain_name" {
  description = "Optional custom domain for production CloudFront distribution."
  type        = string
  default     = ""
}

variable "acm_certificate_arn" {
  description = "Validated ACM certificate ARN in us-east-1 (required only if enable_custom_domain = true)."
  type        = string
  default     = ""
}
