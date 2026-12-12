variable "bucket_name" {
  description = "Globally unique S3 bucket name."
  type        = string
}

variable "environment" {
  description = "Environment name (staging or production)."
  type        = string
}

variable "enable_cloudfront" {
  description = "Whether to provision CloudFront OAC and distribution."
  type        = bool
  default     = false
}

variable "enable_custom_domain" {
  description = "Whether to attach custom domain and ACM certificate."
  type        = bool
  default     = false
}

variable "domain_name" {
  description = "Custom domain alias for CloudFront."
  type        = string
  default     = ""
}

variable "acm_certificate_arn" {
  description = "Validated ACM certificate ARN in us-east-1."
  type        = string
  default     = ""
}
