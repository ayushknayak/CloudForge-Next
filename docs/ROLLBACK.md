# Rollback Procedure & Verification — CloudForge Next

## 1. Rollback Mechanisms
CloudForge Next supports two complementary rollback mechanisms:

1. **Automated Workflow Rollback (`.github/workflows/rollback.yml`):**
   - Triggered manually via **GitHub → Actions → Rollback Deployment → Run workflow**.
   - Accepts `target_environment` (`staging` or `production`) and `release_tag` (any previous Git tag or commit SHA).
   - Checks out the exact target revision, runs `npm ci`, `npm run test`, and `npm run build` with `VITE_APP_VERSION=rollback-<tag>`, and redeploys to GitHub Pages (and/or AWS S3 via OIDC if configured).
2. **S3 Object Versioning Rollback (AWS):**
   - Because `staging`, `production`, and `artifacts` buckets all have `aws_s3_bucket_versioning` enabled, previous object versions and versioned release tarballs (`s3://<artifacts-bucket>/releases/cloudforge-next-<tag>.tar.gz`) are preserved for 30–60 days.

## 2. Step-by-Step Rollback Demo
1. Identify the last known-good commit SHA from `git log --oneline -n 5` (e.g., `a1b2c3d`).
2. Open **GitHub → Actions → Rollback Deployment → Run workflow**.
3. Choose `target_environment = production` and `release_tag = a1b2c3d`.
4. Approve the `production` environment gate if prompted.
5. Refresh the live website and confirm the top status bar displays `Release vrollback-a1b2c3d` and the restored content.

## 3. Local Verification Status
- Workflow syntax and Vitest/Vite build commands used by `rollback.yml` were verified locally (`npm run lint`, `npm run test`, `npm run build` all exited `0`).
- Live GitHub Actions execution requires pushing the repository to GitHub and configuring GitHub Pages/Environments.
