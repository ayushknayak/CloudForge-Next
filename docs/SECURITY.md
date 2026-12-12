# Security & DevSecOps — CloudForge Next

## 1. Identity & Access Management (No Hard-Coded Credentials)
- **GitHub OIDC Federation (`terraform/main.tf`):** Uses `aws_iam_openid_connect_provider` (`token.actions.githubusercontent.com`) and `aws_iam_role.github_actions` with `sts:AssumeRoleWithWebIdentity`.
- **Condition Scoping:** Trust policy restricts assumption strictly to `repo:<owner>/CloudForge-Next:*` and `aud = sts.amazonaws.com`.
- **Zero Static Secrets:** No `AWS_ACCESS_KEY_ID` or `AWS_SECRET_ACCESS_KEY` is stored in code, `.env`, or GitHub Secrets.
- **Least-Privilege IAM Policies:**
  - GitHub OIDC role can access only the three project S3 buckets (`staging`, `production`, `artifacts`), publish `CloudForgeNext/CICD` metrics, publish to the project SNS topic, and trigger CloudFront invalidations.
  - CodeBuild and CodePipeline roles (`modules/cicd/main.tf`) are scoped strictly to project ARNs.

## 2. Storage & Transport Security
- **S3 Public Access Block:** All 3 buckets (`staging`, `production`, `artifacts`) enforce `block_public_acls = true`, `block_public_policy = true`, `ignore_public_acls = true`, and `restrict_public_buckets = true`.
- **Encryption at Rest:** Server-side encryption (`AES256` with `bucket_key_enabled = true`) is enabled on every S3 bucket.
- **S3 Versioning:** Enabled on all buckets to protect against accidental overwrites and support rollback.
- **CloudFront OAC (`modules/static_site/main.tf`):** Uses Origin Access Control (`sigv4`, `signing_behavior = "always"`) with `AWS:SourceArn` bucket policy condition and `viewer_protocol_policy = "redirect-to-https"`.
- **Fallback HTTPS:** GitHub Pages serves the production fallback over HTTPS.

## 3. Automated DevSecOps Scanning (`.github/workflows/security-scan.yml`)
- **Secret Scanning:** Gitleaks (`gitleaks/gitleaks-action@v2`) scans full Git history on every push/PR and weekly schedule.
- **Dependency Vulnerability Audit:** `npm audit --audit-level=high` runs in both `ci-cd.yml` and `security-scan.yml`. Local production audit (`npm audit --omit=dev`) verified **0 vulnerabilities**.
- **IaC Validation:** `terraform fmt -check -recursive` and `terraform validate` run automatically on every change.
- **State Safety:** `.gitignore` excludes `*.tfstate`, `*.tfstate.*`, `*.tfvars`, `.terraform/`, and `.env`.
