# Cost Awareness & Cleanup — CloudForge Next

## 1. Expected Monthly AWS Cost (Student / Low-Traffic Workload)
| Service | Configuration | Estimated Cost |
|---|---|---|
| **Amazon S3 (3 Private Buckets)** | `< 50 MB` static assets + 30-day noncurrent version expiry | **~$0.00 – $0.05 / month** (Free Tier / minimal storage) |
| **AWS IAM & OIDC** | Identity Provider + Roles | **$0.00** (Always free) |
| **Amazon CloudWatch** | 1 Dashboard, 1 Alarm, 14-day Log Group retention | **$0.00** (Within AWS Free Tier: 3 dashboards, 10 alarms, 5 GB logs) |
| **Amazon SNS** | Email notifications | **$0.00** (First 1,000 email notifications free) |
| **AWS CodeBuild** *(when enabled)* | `BUILD_GENERAL1_SMALL` | **$0.00** (100 build minutes/month free tier) |
| **AWS CodePipeline** *(when enabled)* | 1 active V2 pipeline | **~$1.00 / month** (after first free pipeline or per active minute) |
| **Amazon CloudFront** *(when enabled)* | `PriceClass_200` | **$0.00** (Within 1 TB/month Always Free tier) |
| **GitHub Actions & GitHub Pages** | Public repo fallback | **$0.00** |

## 2. Built-In Cost Controls
- **S3 Lifecycle Policies:** Noncurrent object versions expire after **30 days**; artifacts expire after **60 days**; incomplete multipart uploads abort after **7 days**.
- **CloudWatch Log Retention:** Set to **14 days** instead of infinite retention.
- **CloudFront Price Class:** Set to `PriceClass_200` (excludes highest-cost edge regions).
- **Resource Tagging:** Every AWS resource carries `Project = "CloudForge-Next"`, `CostCenter = "Academic-DevOps-ESE"`, and `ManagedBy = "Terraform"`.

## 3. Complete Cleanup Commands (After Examination)
To avoid any ongoing charges after the 14 December 2026 examination:
```bash
cd CloudForge-Next/terraform
# Empty versioned S3 buckets first if force_destroy = false, then destroy:
terraform plan -destroy -out=destroy.tfplan
terraform apply destroy.tfplan
```
*(Never run `terraform destroy` on any older CloudForge project directory; this project's state is completely isolated inside `CloudForge-Next/terraform`.)*
