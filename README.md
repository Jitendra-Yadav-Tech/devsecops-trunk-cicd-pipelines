<div align="center">

# 🔐 DevSecOps Trunk-Based CI/CD Pipelines

[![GitHub Actions](https://img.shields.io/badge/GitHub_Actions-Reusable_Workflows-2088FF?style=for-the-badge&logo=githubactions&logoColor=white)](https://github.com/features/actions)
[![DevSecOps](https://img.shields.io/badge/DevSecOps-Trivy_%7C_Checkov_%7C_TFLint-EF4444?style=for-the-badge&logo=shield&logoColor=white)](#)
[![FinOps](https://img.shields.io/badge/FinOps-Infracost_Gate-10B981?style=for-the-badge&logo=cashapp&logoColor=white)](#)
[![License: MIT](https://img.shields.io/badge/License-MIT-7C3AED?style=for-the-badge)](LICENSE)

**Reusable 5-stage DevSecOps CI/CD pipeline templates (`validate`, `security-scan`, `cost-estimation`, `apply`, `drift-detection`) built for Trunk-Based SCM and Entra ID OIDC promotion across `nonprod` and `prod` Azure Landing Zones.**

</div>

---

## 🔄 Trunk-Based CI/CD Pipeline Flow

```mermaid
flowchart LR
    Dev["4.1 Terraform IaC"] --> Trunk["4.2 Trunk-Based SCM (main)"]
    Trunk --> S1["Stage 1: validate (fmt, validate, tflint)"]
    S1 --> S2["Stage 2: security-scan (Trivy & Checkov)"]
    S2 --> S3["Stage 3: cost-estimation (Infracost)"]
    S3 --> S4["Stage 4: apply (nonprod to prod via Entra ID OIDC)"]
    S4 --> S5["Stage 5: drift-detection (Scheduled Plan Check)"]
```

### Branching Strategies & DevSecOps Shift-Left

- **Trunk-Based Branching Strategy:** Single long-lived `main` branch; `feature/*` merges via PR and drives `dev-pipeline`, `qa-pipeline`, and `prod-pipeline` to Azure Cloud.
- **Git Flow Strategy (Azure Repo):** Long-lived `main/master` and `develop` branches with `feature/*`, `release/*`, and `hotfix/*` targeting `Dev VM`, `QA VM`, and `Prod VM`.
- **DevSecOps — Shift Left:** `SonarQube`, security scans, and build validation execute on PRs prior to merge.
- **Build & Artifact Policy:** Frontend (`npm install`, `npm run build`, `Upload Dist` -> `/var/www/html`) builds per environment; Java / .NET follow **Build Once, Deploy to Multiple Environments**.

---

## 📁 Repository Structure

```text
devsecops-trunk-cicd-pipelines/
├── pipelines/
│   ├── ci-cd-trunk-orchestrator.yml    # End-to-end trunk orchestrator
│   ├── reusable-validate.yml           # Stage 1: fmt, validate, tflint
│   ├── reusable-security-scan.yml      # Stage 2: Trivy & Checkov
│   ├── reusable-cost-estimation.yml    # Stage 3: Infracost breakdown
│   ├── reusable-apply.yml              # Stage 4: Entra ID OIDC apply
│   └── reusable-drift-detection.yml    # Stage 5: Scheduled drift detection
├── docs/
│   └── trunk-based-branching-strategy.md
├── scripts/
│   ├── validate-trunk-policy.ps1           # Branch & secret-hygiene check
│   ├── check-drift.ps1                     # Detailed-exitcode drift runner
│   └── pre_apply_gate.py                   # Pre-apply governance gate
├── .gitignore
├── LICENSE
└── README.md
```

---

## ⚡ Quick-Start Commands

```powershell
# 1. Copy reusable pipeline templates into your target Terraform repository's .github/workflows/
New-Item -ItemType Directory -Force -Path ".github/workflows"
Copy-Item "pipelines/*.yml" -Destination ".github/workflows/"

# 2. Validate trunk branch naming and ensure no .tfstate/.tfvars are tracked
./scripts/validate-trunk-policy.ps1

# 3. Run pre-apply governance gate locally before apply
python3 scripts/pre_apply_gate.py --env nonprod --dir environments/nonprod

# 4. Run drift detection against an environment
./scripts/check-drift.ps1 -Environment prod
```
