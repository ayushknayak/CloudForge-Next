# Examination Demonstration Script (14 December 2026)

Follow this step-by-step flow during the live viva / demonstration:

---

## Step 1: Show the Running Application (2 mins)
1. Open the local preview (`npm run preview`) or live GitHub Pages URL.
2. Point out the top environment bar: `ENV: ...`, `Release v1.0.0`, and `Build: <sha>`.
3. Click through all 7 tabs (`Home`, `About`, `Faculty`, `Notices`, `Events`, `Placements`, `Contact`) and resize the browser window to demonstrate responsive layout.
4. Submit a test inquiry on the `Contact` tab to show interactive state.

## Step 2: Show Local Quality Gates (2 mins)
Run in terminal inside `CloudForge-Next/frontend`:
```bash
npm run lint
npm run test
npm run build
```
Show that ESLint passes with 0 errors, Vitest passes all 3 test suites, and `dist/` is generated cleanly.

## Step 3: Show Terraform IaC & Validation (2 mins)
Inside `CloudForge-Next/terraform`:
1. Show `providers.tf`, `variables.tf`, `main.tf`, and `modules/` (`static_site`, `monitoring`, `cicd`).
2. Run:
   ```bash
   terraform fmt -check -recursive
   terraform validate
   ```
3. Explain the safety flags (`enable_cloudfront = false`, `enable_aws_cicd = false`) and why S3 buckets have `aws_s3_bucket_public_access_block`.

## Step 4: Demonstrate Live CI/CD Pipeline & Manual Approval (3 mins)
1. Make a small visible change (e.g., add a new notice in `src/data/departmentData.js` or bump `version` in `package.json`).
2. Commit and push to `main`.
3. Open **GitHub → Actions → CloudForge Next CI/CD**:
   - Show `Build, Lint, Test & Security Scan` running and uploading `cloudforge-next-dist`.
   - Show `Deploy to Staging` completing.
   - Show `Deploy to Production` paused at **Waiting for review** (Manual Approval).
4. Click **Review deployments → Approve and deploy**, then verify the live site updates.

## Step 5: Demonstrate Rollback & Limitations Honesty (2 mins)
1. Open **GitHub → Actions → Rollback Deployment → Run workflow**.
2. Select `production` and enter the previous commit SHA / release tag.
3. Explain `docs/LIMITATIONS.md` clearly: CloudFront and CodeBuild are coded in Terraform (`modules/static_site` and `modules/cicd`), while AWS account verification and CodeBuild concurrency quota `0` remain documented blockers.
