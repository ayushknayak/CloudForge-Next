# CloudForge Next — Static Website CI/CD (UC11)

**CloudForge Next** is a production-structured DevOps capstone project built for **University Use Case UC11: Static Website CI/CD with S3, CloudFront, and Multi-Environment** (End-Semester Examination: **14 December 2026**).

It delivers a modern, responsive **College IT Department Website** (React + Vite) backed by modular **Terraform** Infrastructure as Code, **GitHub Actions** CI/CD with **AWS OIDC**, multi-environment staging/production gates, automated rollback, DevSecOps scanning, and CloudWatch/SNS observability.

---

## Project Structure

```text
CloudForge-Next/
├── .github/
│   └── workflows/
│       ├── ci-cd.yml            # Build, lint, test, audit, staging, manual approval, production
│       ├── rollback.yml         # On-demand rollback to any previous release tag/SHA
│       └── security-scan.yml    # Gitleaks secret scan, npm audit, Terraform fmt/validate
├── buildspec.yml                # AWS CodeBuild specification (for native AWS CI/CD)
├── frontend/                    # React + Vite College IT Department Website
│   ├── src/
│   │   ├── __tests__/           # Vitest + React Testing Library automated tests
│   │   ├── data/                # Department data (Faculty, Notices, Events, Placements)
│   │   ├── styles/              # Responsive CSS
│   │   ├── App.jsx
│   │   └── main.jsx
│   ├── eslint.config.js
│   ├── package.json
│   └── vite.config.js
├── terraform/                   # Modular AWS Infrastructure as Code (ap-south-1)
│   ├── environments/            # Environment-specific tfvars examples
│   ├── modules/
│   │   ├── cicd/                # CodeConnections, CodeBuild, CodePipeline (gated)
│   │   ├── monitoring/          # CloudWatch Log Group, Dashboard, Alarm, SNS Topic
│   │   └── static_site/         # Private S3 bucket, versioning, encryption, optional CloudFront OAC
│   ├── main.tf
│   ├── outputs.tf
│   ├── providers.tf
│   ├── terraform.tfvars.example
│   └── variables.tf
└── docs/                        # Complete examination & operational documentation
    ├── ARCHITECTURE.md
    ├── COST_AND_CLEANUP.md
    ├── DEPLOYMENT_GUIDE.md
    ├── EXAM_DEMO.md
    ├── LIMITATIONS.md
    ├── MONITORING.md
    ├── ROLLBACK.md
    ├── RUBRIC_CHECKLIST.md
    ├── SECURITY.md
    ├── TEAM_GUIDE.md
    └── VIVA_QUESTIONS.md
```

---

## Quick Start (Local Frontend)

```bash
cd frontend
npm install
npm run lint
npm run test
npm run build
npm run preview
```

## Quick Start (Terraform Validation)

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
terraform fmt -check -recursive
terraform init -backend=false
terraform validate
```

> **Note on AWS Account Restrictions:** See [docs/LIMITATIONS.md](docs/LIMITATIONS.md) for the exact status of AWS CloudFront account verification, AWS CodeBuild concurrency quota (`0`), and the working GitHub Actions + OIDC + GitHub Pages fallback architecture.

---

## Documentation Index

| Document | Purpose |
|---|---|
| [Architecture](docs/ARCHITECTURE.md) | Target UC11 vs. Fallback architecture & Mermaid diagrams |
| [Deployment Guide](docs/DEPLOYMENT_GUIDE.md) | Step-by-step local, GitHub, and AWS setup |
| [Team Guide](docs/TEAM_GUIDE.md) | 3-member division of work & viva presentation scripts |
| [Exam Demo](docs/EXAM_DEMO.md) | Live 14 Dec 2026 demonstration script |
| [Rubric Checklist](docs/RUBRIC_CHECKLIST.md) | 70-mark rubric mapping & verifiable evidence |
| [Security](docs/SECURITY.md) | OIDC, IAM least privilege, S3 Public Access Block, DevSecOps |
| [Monitoring](docs/MONITORING.md) | CloudWatch dashboard, alarms, SNS alerts, failure simulation |
| [Rollback](docs/ROLLBACK.md) | Rollback workflow and recovery procedure |
| [Cost & Cleanup](docs/COST_AND_CLEANUP.md) | Expected monthly cost & `terraform destroy` cleanup |
| [Limitations](docs/LIMITATIONS.md) | Current AWS account blockers & honest gap analysis |
| [Viva Questions](docs/VIVA_QUESTIONS.md) | 32 likely viva questions with concise answers |
