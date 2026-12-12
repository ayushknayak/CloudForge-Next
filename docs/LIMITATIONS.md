# Limitations & Unresolved AWS Restrictions — CloudForge Next

This document records the exact, verified state of AWS account restrictions and incomplete requirements so that no blocked or unverified resource is misrepresented as deployed.

---

## 1. Current AWS CLI & Account Status
- **AWS CLI Session:** During Phase 1 audit (`aws sts get-caller-identity`), the local AWS CLI session returned:
  `Your session has expired. Please reauthenticate using 'aws login'.`
- Consequently, live AWS resource provisioning (`terraform apply`) and live quota queries have **not** been executed in this session.

## 2. Known AWS Account Restrictions (Pending AWS Support / Verification)
1. **Amazon CloudFront (`AccessDenied: Your account must be verified before you can add new CloudFront resources`):**
   - **Impact:** CloudFront distributions and Origin Access Control (OAC) cannot be provisioned until AWS Support completes account verification.
   - **Code Status:** Fully authored and validated in `terraform/modules/static_site/main.tf` behind `enable_cloudfront = false`.
   - **Working Fallback:** GitHub Pages provides HTTPS static hosting for the production fallback, while S3 buckets remain strictly private.

2. **AWS CodeBuild (`Cannot have more than 0 builds in queue for the account. The account's limit of concurrently running builds is 0`):**
   - **Impact:** AWS CodeBuild and CodePipeline cannot execute builds until the submitted CodeBuild quota increase request is approved (> 0 concurrent builds).
   - **Code Status:** Fully authored in `buildspec.yml` and `terraform/modules/cicd/main.tf` behind `enable_aws_cicd = false`.
   - **Working Fallback:** `.github/workflows/ci-cd.yml` runs build, lint, test, security scan, staging, manual approval, and production deployment independently of CodeBuild.

3. **ACM Custom Domain & Route 53 HTTPS:**
   - **Impact:** No custom domain has been registered or purchased; therefore, ACM custom-certificate validation is **incomplete**.
   - **Code Status:** Supported via `enable_custom_domain`, `acm_certificate_arn`, `staging_domain_name`, and `production_domain_name` in `terraform/variables.tf`. When CloudFront is enabled without a custom domain, CloudFront default HTTPS (`cloudfront_default_certificate = true`) is used.

4. **GitHub Environment Protection Rules:**
   - Manual approval on the `production` GitHub Environment requires enabling **Required reviewers** in GitHub Repository Settings (available on public repositories on GitHub Free, or paid plans for private repositories).
