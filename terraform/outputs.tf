output "aws_account_id" {
  description = "AWS Account ID where resources are deployed."
  value       = local.account_id
}

output "staging_bucket_name" {
  description = "Private S3 bucket for Staging."
  value       = module.staging_site.bucket_id
}

output "production_bucket_name" {
  description = "Private S3 bucket for Production."
  value       = module.production_site.bucket_id
}

output "artifacts_bucket_name" {
  description = "Private S3 bucket for versioned CI/CD release artifacts."
  value       = aws_s3_bucket.artifacts.id
}

output "github_oidc_role_arn" {
  description = "IAM Role ARN for GitHub Actions OIDC authentication."
  value       = aws_iam_role.github_actions.arn
}

output "sns_topic_arn" {
  description = "SNS Topic ARN for deployment alerts."
  value       = module.monitoring.sns_topic_arn
}

output "cloudwatch_dashboard_name" {
  description = "CloudWatch Dashboard name."
  value       = module.monitoring.dashboard_name
}

output "staging_cloudfront_url" {
  description = "CloudFront HTTPS URL for Staging (null if CloudFront is disabled)."
  value       = module.staging_site.cloudfront_domain_name != null ? "https://${module.staging_site.cloudfront_domain_name}" : null
}

output "production_cloudfront_url" {
  description = "CloudFront HTTPS URL for Production (null if CloudFront is disabled)."
  value       = module.production_site.cloudfront_domain_name != null ? "https://${module.production_site.cloudfront_domain_name}" : null
}

output "codepipeline_name" {
  description = "AWS CodePipeline name (null if AWS CI/CD is disabled)."
  value       = var.enable_aws_cicd ? module.aws_cicd[0].codepipeline_name : null
}
