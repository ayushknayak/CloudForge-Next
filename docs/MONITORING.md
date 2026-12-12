# Monitoring, Reliability & Failure Handling — CloudForge Next

## 1. Configured Observability Stack (`terraform/modules/monitoring/main.tf`)
| Component | Resource | Purpose |
|---|---|---|
| **CloudWatch Log Group** | `/cloudforge-next/cicd` | Stores CodeBuild execution logs (14-day retention for cost control) |
| **CloudWatch Dashboard** | `cloudforge-next-observability` | Visualizes `DeploymentSuccesses`, `DeploymentFailures`, and S3 `NumberOfObjects` |
| **CloudWatch Metric Alarm** | `cloudforge-next-deploy-failure-alarm` | Triggers when `CloudForgeNext/CICD:DeploymentFailures >= 1` within 5 minutes |
| **SNS Topic & Email** | `cloudforge-next-alerts` | Delivers alarm notifications and CodePipeline manual approval emails |

## 2. CI/CD Availability & Verification Checks
- **Build & Test Gate:** `npm run lint`, `npm run test`, and `npm run build` must succeed before any artifact is packaged.
- **Artifact Integrity Check:** `deploy-staging` verifies `index.html` exists inside the downloaded artifact before syncing.
- **Live HTTPS Check:** `deploy-production` runs `curl -fsSL <page_url> | grep -q "Department of Information Technology"` after publishing to GitHub Pages.

## 3. Failure Simulation & Recovery Procedure
To demonstrate failure handling during the viva:
1. **Simulate a Test Failure:** Temporarily break a heading expectation in `frontend/src/__tests__/App.test.jsx` on a feature branch or PR.
2. **Observe Pipeline Stop:** `build-and-test` fails at `npm run test`; `deploy-staging` and `deploy-production` are automatically skipped, protecting live users.
3. **Simulate CloudWatch Alarm (when AWS is active):**
   ```bash
   aws cloudwatch put-metric-data \
     --namespace "CloudForgeNext/CICD" \
     --metric-name "DeploymentFailures" \
     --value 1 \
     --dimensions Environment=production \
     --region ap-south-1
   ```
   This transitions `cloudforge-next-deploy-failure-alarm` to `ALARM` state and sends an email via `cloudforge-next-alerts` SNS topic.
4. **Recover:** Fix the failing test or run `.github/workflows/rollback.yml` to restore the last known good release.
