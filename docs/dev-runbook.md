# Dev environment runbook

The dev environment is intentionally permissive: public EKS endpoint, smaller instances, no deletion protection, no multi-AZ RDS. **Do not put real customer data here.**

## Spinning it up

```bash
cd envs/dev
terraform init
terraform plan -var-file=dev.tfvars
terraform apply -var-file=dev.tfvars
```

`dev.tfvars` (gitignored) typically contains:

```hcl
region = "us-east-1"
env    = "dev"
```

## Tearing it down

```bash
terraform destroy -var-file=dev.tfvars
```

Verify with:

```bash
aws eks list-clusters --region us-east-1
aws rds describe-db-instances --region us-east-1 --query 'DBInstances[?DBInstanceIdentifier==`acme-dev`]'
```

The S3 state bucket and DynamoDB lock table do NOT get destroyed by Terraform — they're managed out-of-band so we can lock state. Delete them manually if you really want zero footprint.

## Accessing the cluster

```bash
aws eks update-kubeconfig --region us-east-1 --name acme-dev
kubectl get nodes
```

If you get `error: You must be logged in to the server (Unauthorized)`, your IAM role isn't in the `aws-auth` configmap. Add it via the eks-management runbook (separate doc).

### Cost notes

- Dev nightly destroy/recreate is intentionally NOT automated; teams that want zero cost overnight should run `terraform destroy -var-file=dev.tfvars` at end of day. Cluster Autoscaler scales node count to `min_size=1` when idle.
- The 3 NAT gateways are the largest fixed cost (~$96/mo). Consider single-AZ NAT in dev — file an ADR if you want to make that change.
