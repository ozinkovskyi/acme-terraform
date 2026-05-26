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
