# acme-terraform

Terraform IaC for the Acme Workflow platform. Provisions everything below us: networking, k8s, databases, queues, secrets, observability. The applications themselves (`acme-*`) are deployed by Helm (see `acme-helm-charts`); this repo creates the cluster they deploy to.

## Layout

```
.
├── envs/
│   ├── prod/      # us-east-1 production
│   ├── staging/   # us-east-1 staging
│   └── dev/       # us-east-1 dev
├── modules/
│   ├── network/   # VPC, subnets, NAT
│   ├── eks/       # EKS cluster + node groups
│   ├── rds/       # Postgres
│   ├── elasticache/  # Redis (BullMQ + cache)
│   ├── s3-bucket/ # Audit log + artifact buckets
│   └── observability/  # CloudWatch + ALB access logs
└── shared/
    ├── providers.tf
    └── versions.tf
```

## State backend

Remote state in S3 `acme-tf-state-<env>` with DynamoDB locking. NEVER commit `terraform.tfstate` files locally — `.gitignore` covers them but verify before pushing.

## Quickstart

```bash
cd envs/dev
terraform init
terraform plan -var-file=dev.tfvars
terraform apply -var-file=dev.tfvars
```

## Per-env runbooks

- [Dev](./docs/dev-runbook.md)
- [Staging](./docs/staging-runbook.md)
- [Prod](./docs/prod-runbook.md)
- [Disaster recovery](./docs/dr.md)

Platform docs: [acme-docs](https://github.com/ozinkovskyi/acme-docs).
