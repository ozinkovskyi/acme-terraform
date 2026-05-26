# Staging environment runbook

Staging mirrors prod's topology (private EKS endpoint, multi-AZ-capable RDS, encrypted secrets) but at smaller scale and without deletion protection. Use it to verify Terraform changes before applying to prod.

## Apply flow

```bash
cd envs/staging
terraform init
terraform plan -var-file=staging.tfvars
terraform apply -var-file=staging.tfvars
```

Unlike dev, staging is **not** destroyed nightly. Treat it as a permanent environment for QA + integration testing.

## Promotion to prod

After a successful apply to staging:
1. Wait 24h
2. Run the staging-validation Helm tests (see acme-helm-charts)
3. If green, open a PR that copies the same module input changes from `envs/staging/main.tf` into `envs/prod/main.tf`
4. Apply prod via the gated CI workflow

## Differences from prod

| Setting | Staging | Prod |
|---|---|---|
| EKS endpoint | Private | Private |
| RDS instance | `db.t4g.large` | `db.r6g.xlarge` |
| RDS multi-AZ | No | Yes |
| RDS deletion_protection | No | Yes |
| Backup retention | 7d | 30d |
| Performance Insights | No | Yes |
