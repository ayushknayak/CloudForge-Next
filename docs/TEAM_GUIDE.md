# Team Guide & Presentation Scripts — CloudForge Next

This project is designed for a **3-member college team** so every member owns a clear domain while understanding the full end-to-end architecture.

---

## Responsibility Division

### Member 1: Frontend Application, Git & Build
- **Owns:** `frontend/` (React + Vite), responsive CSS, Vitest unit tests, ESLint, Git branching, and release versioning (`VITE_APP_VERSION`, `VITE_DEPLOY_ENV`, `VITE_BUILD_SHA`).
- **Key talking points:**
  1. Built a 7-section College IT Department portal (`Home`, `About`, `Faculty`, `Notices`, `Events`, `Placements`, `Contact`) as a pure static bundle (`dist/`) suitable for S3.
  2. Visible release bar shows `ENV` (`LOCAL`, `STAGING`, `PRODUCTION`), `Release v1.0.0`, and Git short SHA for instant verification during deployment and rollback.
  3. Configured `vite.config.js` with `base: './'` so the exact same artifact works on S3/CloudFront root paths and GitHub Pages subpaths.
  4. Automated quality gates: `npm run lint` (ESLint) and `npm run test` (Vitest + React Testing Library).

### Member 2: Terraform, AWS S3, IAM, CloudFront & Security
- **Owns:** `terraform/` (`providers.tf`, `variables.tf`, `main.tf`, `outputs.tf`, `modules/static_site`), `docs/SECURITY.md`, and `docs/COST_AND_CLEANUP.md`.
- **Key talking points:**
  1. Modular Terraform in `ap-south-1` (Mumbai) with isolated state and unique `${project_prefix}-<env>-${account_id}` bucket names.
  2. All S3 buckets (`staging`, `production`, `artifacts`) enforce **Block Public Access**, **Versioning**, **SSE-S3 AES256 encryption**, and **30-day noncurrent version lifecycle rules**.
  3. **AWS OIDC** (`token.actions.githubusercontent.com`) eliminates long-lived `AWS_ACCESS_KEY_ID` / `AWS_SECRET_ACCESS_KEY` secrets.
  4. **CloudFront OAC** (`modules/static_site`) is coded in Terraform behind `enable_cloudfront` so it can be enabled immediately once AWS verifies the account.

### Member 3: CI/CD Pipeline, Monitoring, Rollback & Testing
- **Owns:** `.github/workflows/` (`ci-cd.yml`, `rollback.yml`, `security-scan.yml`), `buildspec.yml`, `terraform/modules/monitoring`, `docs/MONITORING.md`, and `docs/ROLLBACK.md`.
- **Key talking points:**
  1. Implemented both the **UC11 AWS-native pipeline** (`terraform/modules/cicd` + `buildspec.yml`) and the **working GitHub Actions fallback** (`ci-cd.yml`).
  2. **Build Once, Promote Many:** `build-and-test` produces a single versioned tarball (`cloudforge-next-v1.0.0-<sha>.tar.gz`), deploys to `staging`, pauses at the `production` manual approval gate, and promotes the exact same tested artifact.
  3. **Observability:** CloudWatch Log Group (14-day retention), CloudWatch Dashboard, `DeploymentFailures` Metric Alarm, and SNS email alerts.
  4. **Rollback:** Dedicated `rollback.yml` workflow restores any previous release tag/SHA to `staging` or `production` with automated test verification.

---

## 2-Minute Presentation Script (Per Member)

### Member 1 Script
> "Good morning. Our project **CloudForge Next** solves manual, error-prone website deployment for our College IT Department under Use Case UC11. I built the React + Vite static frontend with seven responsive sections—Home, About, Faculty, Notices, Events, Placements, and Contact—plus a top status bar showing the active environment, release version, and Git commit SHA. Before any build is packaged, ESLint and Vitest automated tests verify code quality and UI behavior."

### Member 2 Script
> "I designed the Infrastructure as Code in Terraform targeting `ap-south-1`. Using reusable modules, we provision private S3 buckets for Staging, Production, and versioned build artifacts—each with Public Access Block, Versioning, AES256 encryption, and lifecycle cost controls. Instead of storing static AWS keys in GitHub, we use AWS IAM OIDC federation with least-privilege permissions. Our CloudFront OAC distribution module is also ready in Terraform behind a feature flag, pending AWS account verification."

### Member 3 Script
> "I implemented the CI/CD automation, monitoring, and rollback. Every push to `main` triggers build, lint, unit tests, `npm audit`, and Gitleaks secret scanning. The tested artifact deploys automatically to Staging, pauses for a human approval gate, and promotes the exact same artifact to Production. We also configured CloudWatch dashboards, failure alarms, SNS email alerts, and a one-click `rollback.yml` workflow to restore any previous release."
