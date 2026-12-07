# Trunk-Based Development Strategy (HLD Section 4.2)

## Core Principles

1. **Single Long-Lived Trunk (`main`):** All verified IaC and pipeline changes merge directly into `main` via short-lived PRs (`feat/*`, `fix/*`, `chore/*`).
2. **Short-Lived Feature Branches:** Branches live < 48 hours and require passing `validate`, `security-scan`, and `cost-estimation` checks before merge.
3. **Environment Promotion via Trunk:** Merging to `main` automatically deploys `nonprod`, followed by manual-approval gated promotion to `prod`.
4. **Zero-Secret Hygiene:** Entra ID `App Registrations` (OIDC) replace static client secrets; `.tfstate` and `.tfvars` remain strictly excluded.
