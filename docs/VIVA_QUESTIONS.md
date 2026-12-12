# Viva Questions & Answers — CloudForge Next (UC11)

32 likely examination questions with concise, accurate answers.

1. **What problem does CloudForge Next solve?**
   Manual website deployments are slow, error-prone, and hard to roll back. CloudForge Next automates building, testing, security scanning, staging deployment, manual approval, and production release.

2. **Why is this project called UC11?**
   UC11 is the university DevOps use case: *Static Website CI/CD with S3, CloudFront, and Multi-Environment*.

3. **Why did you choose React + Vite for the frontend?**
   Vite compiles React into a lightweight, pure static `dist/` bundle (`HTML/CSS/JS`) with fast builds and zero server-side runtime, making it ideal for S3 + CDN hosting.

4. **Why is `base: './'` set in `vite.config.js`?**
   So asset paths are relative and work identically on an S3/CloudFront root domain and a GitHub Pages subpath (`/CloudForge-Next/`).

5. **How can an examiner verify which environment and version are running?**
   The top status bar on every page displays `ENV` (`LOCAL`, `STAGING`, `PRODUCTION`), `Release v<version>`, and `Build: <sha>`.

6. **Why do we keep S3 buckets private with Public Access Block enabled?**
   Public S3 buckets expose raw storage and bypass CDN security controls. Blocking all public access ensures only authenticated CloudFront OAC or IAM OIDC roles can read/write objects.

7. **What is CloudFront OAC (Origin Access Control)?**
   OAC replaces legacy OAI and uses SigV4 signing so CloudFront can securely fetch objects from a private S3 bucket using a bucket policy restricted by `AWS:SourceArn`.

8. **Why does Terraform use two AWS providers (`ap-south-1` and `us-east-1`)?**
   Primary resources (S3, IAM, CloudWatch, CodePipeline) live in `ap-south-1` (Mumbai), whereas ACM TLS certificates for CloudFront must be created in `us-east-1` (N. Virginia).

9. **What is the difference between `terraform plan` and `terraform apply`?**
   `terraform plan` previews infrastructure changes without modifying AWS, while `terraform apply` executes the approved plan.

10. **How do you prevent Terraform state collisions with older projects?**
    `CloudForge-Next/terraform` uses an isolated directory, unique `${project_prefix}-<env>-${account_id}` resource names, and its own separate state file.

11. **Why should `.tfstate` and `.tfvars` never be committed to Git?**
    State files can contain sensitive outputs/ARNs and `.tfvars` may hold environment-specific secrets or emails. Both are excluded in `.gitignore`.

12. **What is AWS OIDC and why is it better than IAM access keys?**
    OpenID Connect lets GitHub Actions request short-lived temporary credentials via `sts:AssumeRoleWithWebIdentity`, eliminating long-lived `AWS_ACCESS_KEY_ID` and `AWS_SECRET_ACCESS_KEY` secrets.

13. **How is the GitHub OIDC IAM role restricted (least privilege)?**
    Its trust policy allows only `repo:<owner>/CloudForge-Next:*`, and its permissions policy grants access only to the 3 project S3 buckets, `CloudForgeNext/CICD` metrics, and the project SNS topic.

14. **What does "Build Once, Promote Many" mean in your pipeline?**
    `build-and-test` compiles and tests `dist/` once, packages it as `cloudforge-next-v<version>-<sha>.tar.gz`, deploys it to Staging, and promotes that exact same tested artifact to Production after approval.

15. **Why is there a Manual Approval gate between Staging and Production?**
    To allow a human reviewer to verify the Staging deployment visually and functionally before exposing changes to end users in Production.

16. **How does your fallback architecture work when CloudFront and CodeBuild are blocked?**
    GitHub Actions runs lint, Vitest, `npm audit`, and Vite build, deploys to Staging, pauses at the `production` environment approval gate, and publishes to GitHub Pages over HTTPS.

17. **Does GitHub Actions replace AWS CodeBuild/CodePipeline for UC11?**
    No. We explicitly document GitHub Actions as a working fallback while keeping `buildspec.yml` and `terraform/modules/cicd` ready for AWS once the CodeBuild concurrency quota (`0`) is increased.

18. **What happens if a unit test or ESLint check fails?**
    The `build-and-test` job fails immediately, stopping the pipeline before Staging or Production is touched.

19. **What security scans run in your DevSecOps workflow?**
    Gitleaks scans Git history for leaked secrets, `npm audit --audit-level=high` checks for vulnerable dependencies, and `terraform fmt`/`validate` checks IaC correctness.

20. **How does CloudFront handle React client-side routing or 404s?**
    `custom_error_response` in `modules/static_site/main.tf` maps 403/404 responses to `/index.html` with HTTP 200.

21. **Why is S3 Versioning enabled on all three buckets?**
    It protects against accidental deletion or bad deployments and allows restoring previous object versions.

22. **How are S3 costs controlled even with Versioning enabled?**
    Lifecycle rules expire noncurrent object versions after 30 days, expire old build artifacts after 60 days, and abort incomplete multipart uploads after 7 days.

23. **What CloudWatch monitoring resources does Terraform create?**
    A Log Group (`/cloudforge-next/cicd` with 14-day retention), a CloudWatch Dashboard, a Metric Alarm (`DeploymentFailures >= 1`), and an SNS topic for email alerts.

24. **How do you simulate a failure to test alerting?**
    Either break a unit test to fail the CI pipeline, or publish a `DeploymentFailures = 1` metric data point via `aws cloudwatch put-metric-data` to trigger the CloudWatch Alarm and SNS email.

25. **How do you perform a rollback?**
    Run the `Rollback Deployment` (`rollback.yml`) workflow via `workflow_dispatch`, choose `staging` or `production`, and enter the previous Git tag or commit SHA.

26. **Why do we invalidate CloudFront (`/*`) after a Production S3 sync?**
    CloudFront caches edge objects; invalidation forces edge locations to fetch the newly deployed `index.html` and assets immediately.

27. **Why is `enable_custom_domain` set to `false` by default?**
    Because no custom domain has been purchased or validated with ACM yet; CloudFront default HTTPS is used until a domain is configured.

28. **What is `buildspec.yml`?**
    The declarative build specification used by AWS CodeBuild defining `install`, `pre_build` (lint/test/audit), `build` (Vite), and `post_build` phases plus `dist/` artifacts.

29. **What is AWS CodeConnections?**
    AWS's managed connector (`aws_codestarconnections_connection`) that securely links GitHub repositories to AWS CodePipeline without personal access tokens.

30. **Why is `PriceClass_200` chosen for CloudFront?**
    It covers North America, Europe, Asia (including India), Middle East, and Africa while excluding the most expensive edge regions to control costs.

31. **How do you clean up all AWS resources after the exam?**
    Empty the versioned S3 buckets and run `terraform plan -destroy` followed by `terraform apply` inside `CloudForge-Next/terraform`.

32. **What is the difference between `npm install` and `npm ci` in CI/CD?**
    `npm ci` performs a clean, deterministic install strictly from `package-lock.json` and fails if `package.json` and the lockfile are out of sync, which is ideal for CI pipelines.
