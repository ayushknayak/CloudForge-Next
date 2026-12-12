# Deployment Guide — CloudForge Next

## 1. Prerequisites
- **Node.js** 22+ / 24+ and **npm**
- **Git** and a **GitHub** repository (`CloudForge-Next`)
- **Terraform** >= 1.6.0
- **AWS CLI v2** (authenticated via `aws login` or SSO; never use root credentials)

---

## 2. Local Application Build & Verification

```bash
cd CloudForge-Next/frontend
npm install
npm run lint
npm run test
npm run build
npm run preview
```

---

## 3. GitHub Repository & Fallback CI/CD Setup

1. Create a new GitHub repository named `CloudForge-Next` and push this folder.
2. In GitHub **Settings → Pages**:
   - Set **Source** to **GitHub Actions**.
3. In GitHub **Settings → Environments**:
   - Create `staging` environment.
   - Create `production` environment and enable **Required reviewers** (note: private repositories on GitHub Free plan may not support environment protection rules; public repositories support them).
4. Optional AWS OIDC integration (in **Settings → Secrets and variables → Actions → Variables**):
   - `AWS_OIDC_ROLE_ARN`: Output `github_oidc_role_arn` from Terraform
   - `S3_STAGING_BUCKET`: Output `staging_bucket_name` from Terraform
   - `S3_PRODUCTION_BUCKET`: Output `production_bucket_name` from Terraform
   - `S3_ARTIFACTS_BUCKET`: Output `artifacts_bucket_name` from Terraform
   - `CLOUDFRONT_PROD_DIST_ID`: Output from Terraform (once CloudFront is enabled)

---

## 4. Terraform Infrastructure Deployment (AWS `ap-south-1`)

> **Important:** Never run `terraform apply` without first verifying `aws sts get-caller-identity` and reviewing `terraform plan`.

```bash
cd CloudForge-Next/terraform
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your github_repo and optional alert_email

aws sts get-caller-identity
terraform init
terraform fmt -check -recursive
terraform validate
terraform plan -out=tfplan
# Review tfplan carefully, then apply:
terraform apply tfplan
```

### Enabling Restricted AWS Services Later
1. **CloudFront (after AWS account verification):**
   Set `enable_cloudfront = true` in `terraform.tfvars` and run `terraform plan` + `terraform apply`.
2. **AWS CodeBuild & CodePipeline (after CodeBuild concurrency quota > 0):**
   Set `enable_aws_cicd = true` in `terraform.tfvars`, run `terraform plan` + `terraform apply`, and authorize the pending GitHub connection in AWS Console → **Developer Tools → Connections**.
