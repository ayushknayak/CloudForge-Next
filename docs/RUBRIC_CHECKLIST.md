# Evaluation Rubric Checklist (70 Marks) — CloudForge Next

This checklist maps each university evaluation criterion to concrete, verifiable files and outputs in `CloudForge-Next`.

| Criterion | Max Marks | Supporting Evidence in `CloudForge-Next` | Current Status |
|---|---:|---|---|
| **1. Problem Understanding & Architecture** | 8 | [ARCHITECTURE.md](ARCHITECTURE.md) (Target UC11 + Fallback Mermaid diagrams, build-once-promote-many flow) | Complete |
| **2. AWS Services Implementation** | 12 | `terraform/main.tf`, `modules/static_site`, `modules/cicd`, `modules/monitoring` (S3, IAM OIDC, CloudWatch, SNS coded; CloudFront & CodeBuild gated by AWS account limits) | IaC Ready; Live Apply Pending `aws login` & Quota Approval |
| **3. Infrastructure as Code** | 10 | Modular Terraform (`providers.tf`, `variables.tf`, `main.tf`, `outputs.tf`, `modules/*`, `environments/*`, `.gitignore`, `terraform fmt`/`validate`) | Complete & Validated |
| **4. CI/CD Pipeline & Rollback** | 10 | `.github/workflows/ci-cd.yml`, `rollback.yml`, `buildspec.yml` (lint, Vitest, audit, versioned artifact, staging, approval gate, production, rollback) | Workflows Complete; GitHub Push Pending |
| **5. Security & DevSecOps** | 8 | [SECURITY.md](SECURITY.md), `.github/workflows/security-scan.yml` (OIDC, least-privilege IAM, S3 Public Access Block, AES256, Gitleaks, `npm audit`) | Complete (0 prod vulns) |
| **6. Monitoring & Reliability** | 7 | `terraform/modules/monitoring/main.tf`, [MONITORING.md](MONITORING.md) (CloudWatch Dashboard, Log Group, Metric Alarm, SNS alerts, curl verification) | IaC & Docs Complete |
| **7. Cost Awareness & Cleanup** | 3 | [COST_AND_CLEANUP.md](COST_AND_CLEANUP.md) (S3 lifecycle 30/60-day rules, 14-day log retention, `PriceClass_200`, `terraform destroy` plan) | Complete |
| **8. Documentation & Git** | 5 | `README.md` + 11 docs in `docs/`, clean `.gitignore`, isolated directory | Complete |
| **9. Demonstration & Viva** | 7 | [TEAM_GUIDE.md](TEAM_GUIDE.md), [EXAM_DEMO.md](EXAM_DEMO.md), [VIVA_QUESTIONS.md](VIVA_QUESTIONS.md) (32 Q&As) | Ready for 14 Dec 2026 |
| **TOTAL** | **70** | | |

> **Academic Integrity Note:** This table documents implemented artifacts and verified local checks. It does not guarantee marks or claim that restricted AWS resources (CloudFront, CodeBuild) are live when account verification/quotas are still pending.
