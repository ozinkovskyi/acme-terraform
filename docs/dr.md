# Disaster recovery

## Scenarios

### RDS instance failure

Multi-AZ in prod handles AZ-level failure automatically (~60s failover). For complete primary loss:

1. Trigger snapshot restore: `aws rds restore-db-instance-from-db-snapshot --db-instance-identifier acme-prod-restore --db-snapshot-identifier <latest>`
2. Update Terraform `aws_db_instance.this` to point at the restored instance OR import the restore into state
3. Update Postgres connection strings in k8s secret `acme/db-credentials`
4. Restart consumer pods

**Estimated RTO**: 30 minutes from decision-to-restore to running pods.
**RPO**: 5 minutes (default RDS automated backup interval).

### EKS cluster compromise

Worst case: a compromised IAM role with cluster-admin. Response:

1. Disable the compromised role in IAM
2. Rotate the cluster's KMS key (encryption_config) — requires creating a NEW cluster because EKS doesn't support in-place KMS rotation
3. Restore application state to the new cluster via Helm deploy from the same charts

This is destructive. Coordinate with security team before pulling the trigger.

### S3 bucket deletion / state corruption

State bucket `acme-tf-state-prod` has versioning enabled. To recover:

1. List versions: `aws s3api list-object-versions --bucket acme-tf-state-prod --prefix platform.tfstate`
2. Restore the last-good version: `aws s3api copy-object --bucket acme-tf-state-prod --copy-source acme-tf-state-prod/platform.tfstate?versionId=<v> --key platform.tfstate`
3. `terraform refresh` to align state with reality

## Backups outside RDS

Audit log bucket has cross-region replication to `us-west-2`. To restore from cross-region:

```bash
aws s3 sync s3://acme-audit-logs-prod-replica-us-west-2 ./local-restore --region us-west-2
```

## Contacts

- AWS Enterprise Support: <case URL in 1Password>
- Datadog support: <case URL in 1Password>
- Cloudflare emergency: <phone in 1Password>
