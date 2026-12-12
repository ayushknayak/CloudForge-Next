data "aws_caller_identity" "current" {}

locals {
  account_id             = data.aws_caller_identity.current.account_id
  staging_bucket_name    = "${var.project_prefix}-staging-${local.account_id}"
  production_bucket_name = "${var.project_prefix}-production-${local.account_id}"
  artifacts_bucket_name  = "${var.project_prefix}-artifacts-${local.account_id}"
  oidc_provider_arn      = var.enable_oidc_provider ? aws_iam_openid_connect_provider.github[0].arn : var.existing_oidc_provider_arn
}

# Private S3 Bucket for Versioned Build & Release Artifacts
resource "aws_s3_bucket" "artifacts" {
  bucket        = local.artifacts_bucket_name
  force_destroy = false

  tags = {
    Environment = "shared"
    Component   = "CICD-Artifacts"
  }
}

resource "aws_s3_bucket_public_access_block" "artifacts" {
  bucket = aws_s3_bucket.artifacts.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "artifacts" {
  bucket = aws_s3_bucket.artifacts.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "artifacts" {
  bucket = aws_s3_bucket.artifacts.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
    bucket_key_enabled = true
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "artifacts" {
  bucket = aws_s3_bucket.artifacts.id

  rule {
    id     = "cleanup-old-artifacts"
    status = "Enabled"

    filter {}

    expiration {
      days = 60
    }

    noncurrent_version_expiration {
      noncurrent_days = 30
    }
  }
}

# Staging Static Site Infrastructure
module "staging_site" {
  source = "./modules/static_site"

  bucket_name          = local.staging_bucket_name
  environment          = "staging"
  enable_cloudfront    = var.enable_cloudfront
  enable_custom_domain = var.enable_custom_domain
  domain_name          = var.staging_domain_name
  acm_certificate_arn  = var.acm_certificate_arn
}

# Production Static Site Infrastructure
module "production_site" {
  source = "./modules/static_site"

  bucket_name          = local.production_bucket_name
  environment          = "production"
  enable_cloudfront    = var.enable_cloudfront
  enable_custom_domain = var.enable_custom_domain
  domain_name          = var.production_domain_name
  acm_certificate_arn  = var.acm_certificate_arn
}

# CloudWatch & SNS Monitoring
module "monitoring" {
  source = "./modules/monitoring"

  project_prefix         = var.project_prefix
  aws_region             = var.aws_region
  alert_email            = var.alert_email
  staging_bucket_name    = module.staging_site.bucket_id
  production_bucket_name = module.production_site.bucket_id
}

# GitHub OIDC Provider (No long-lived AWS access keys required)
resource "aws_iam_openid_connect_provider" "github" {
  count = var.enable_oidc_provider ? 1 : 0

  url             = "https://token.actions.githubusercontent.com"
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = ["6938fd4d98bab03faadb97b34396831e3780aea1", "1c58a3a8518e8759bf075b76b750d4f2df264fcd"]

  tags = {
    Component = "IAM-OIDC"
  }
}

# Least-privilege IAM Role for GitHub Actions OIDC
resource "aws_iam_role" "github_actions" {
  name = "${var.project_prefix}-github-oidc-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Federated = local.oidc_provider_arn
      }
      Action = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringEquals = {
          "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
        }
        StringLike = {
          "token.actions.githubusercontent.com:sub" = "repo:${var.github_repo}:*"
        }
      }
    }]
  })

  tags = {
    Component = "IAM-OIDC-Role"
  }
}

resource "aws_iam_role_policy" "github_actions" {
  name = "${var.project_prefix}-github-oidc-policy"
  role = aws_iam_role.github_actions.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "S3BucketSyncAndArtifacts"
        Effect = "Allow"
        Action = [
          "s3:ListBucket",
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject"
        ]
        Resource = [
          aws_s3_bucket.artifacts.arn,
          "${aws_s3_bucket.artifacts.arn}/*",
          module.staging_site.bucket_arn,
          "${module.staging_site.bucket_arn}/*",
          module.production_site.bucket_arn,
          "${module.production_site.bucket_arn}/*"
        ]
      },
      {
        Sid    = "CloudWatchCustomMetrics"
        Effect = "Allow"
        Action = [
          "cloudwatch:PutMetricData"
        ]
        Resource = "*"
        Condition = {
          StringEquals = {
            "cloudwatch:namespace" = "CloudForgeNext/CICD"
          }
        }
      },
      {
        Sid      = "SNSPublishAlerts"
        Effect   = "Allow"
        Action   = ["sns:Publish"]
        Resource = module.monitoring.sns_topic_arn
      },
      {
        Sid    = "CloudFrontInvalidation"
        Effect = "Allow"
        Action = [
          "cloudfront:CreateInvalidation"
        ]
        Resource = "*"
      }
    ]
  })
}

# Optional AWS-native CI/CD (CodeConnections + CodeBuild + CodePipeline)
module "aws_cicd" {
  count  = var.enable_aws_cicd ? 1 : 0
  source = "./modules/cicd"

  project_prefix        = var.project_prefix
  github_repo           = var.github_repo
  github_branch         = var.github_branch
  artifact_bucket_id    = aws_s3_bucket.artifacts.id
  artifact_bucket_arn   = aws_s3_bucket.artifacts.arn
  staging_bucket_id     = module.staging_site.bucket_id
  staging_bucket_arn    = module.staging_site.bucket_arn
  production_bucket_id  = module.production_site.bucket_id
  production_bucket_arn = module.production_site.bucket_arn
  log_group_name        = module.monitoring.log_group_name
  log_group_arn         = "arn:aws:logs:${var.aws_region}:${local.account_id}:log-group:${module.monitoring.log_group_name}"
  sns_topic_arn         = module.monitoring.sns_topic_arn
}
