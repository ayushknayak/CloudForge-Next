# Architecture — CloudForge Next (UC11)

## 1. Problem & Solution Overview

Manual website deployment is slow, error-prone, and lacks auditability or fast rollback. **CloudForge Next** implements an automated CI/CD pipeline where every push to `main` builds, lints, unit-tests, security-scans, and packages the College IT Department website once, deploys to **Staging**, waits for **Manual Approval**, and promotes the exact same tested artifact to **Production**.

---

## 2. Target UC11 AWS-Native Architecture

When AWS account verification (CloudFront) and service quotas (CodeBuild concurrent builds > 0) are active, Terraform provisions the full UC11 AWS-native pipeline in `ap-south-1`:

```mermaid
flowchart LR
    Dev["Developer Push (GitHub)"] --> Conn["AWS CodeConnections"]
    Conn --> CP["AWS CodePipeline V2"]
    CP --> CB["AWS CodeBuild (Lint, Test, Audit, Vite Build)"]
    CB --> Art["Private S3 Artifacts Bucket"]
    CP --> StgS3["Private Staging S3 Bucket"]
    StgS3 --> StgCF["Staging CloudFront (OAC + HTTPS)"]
    CP --> Gate["Manual Approval Stage + SNS Email"]
    Gate -->|Approved| ProdS3["Private Production S3 Bucket"]
    ProdS3 --> ProdCF["Production CloudFront (OAC + HTTPS)"]
    CB --> CW["CloudWatch Logs & Dashboard"]
    CP --> SNS["SNS Failure / Approval Alerts"]
```

---

## 3. Working Fallback Architecture (When CloudFront / CodeBuild Are Restricted)

Because the AWS account currently has CloudFront verification pending and CodeBuild concurrency limit `0`, **CloudForge Next** provides a fully functional, independent fallback pipeline using GitHub Actions + AWS OIDC + GitHub Pages (HTTPS), while keeping S3 buckets **strictly private**:

```mermaid
flowchart LR
    Dev["Developer Push (GitHub main)"] --> GHA["GitHub Actions: Build, Lint, Vitest, npm audit"]
    GHA --> Art["Versioned Artifact (.tar.gz)"]
    Art --> StgEnv["GitHub Environment: staging"]
    StgEnv -->|Optional AWS OIDC| StgS3["Private Staging S3 + Artifact Archive"]
    StgEnv --> Approval["Manual Approval Gate (GitHub Environment: production)"]
    Approval -->|Approved| ProdEnv["GitHub Pages (HTTPS Hosting)"]
    Approval -->|Optional AWS OIDC| ProdS3["Private Production S3 Bucket"]
    GHA --> Sec["Security Workflow: Gitleaks + Terraform Validate"]
```

> **Honest Distinction:** GitHub Actions + GitHub Pages is a **fallback** for blocked AWS CodeBuild/CodePipeline and CloudFront services. It does **not** replace the mandatory AWS-native UC11 services; instead, the Terraform `modules/cicd` and `modules/static_site` (`enable_cloudfront`) remain ready to activate as soon as AWS lifts account restrictions.

---

## 4. Multi-Environment & Artifact Promotion Flow

1. **Build Once:** `frontend/dist` is built once and archived as `cloudforge-next-v<version>-<sha>.tar.gz`.
2. **Staging Verification:** The tested artifact is deployed to the `staging` environment first.
3. **Human Gate:** Production deployment pauses at the `production` environment approval gate.
4. **Promote Same Artifact:** On approval, the exact same tested artifact is deployed to `production` (never rebuilt from scratch).
5. **Rollback:** `rollback.yml` redeploys any prior release tag or commit SHA to `staging` or `production`.
