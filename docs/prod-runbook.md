# Prod environment runbook

## ⚠ Apply discipline

Production applies are gated by:
1. PR approval from a different person than the author
2. `terraform plan` posted in the PR (via CI) and reviewed
3. Apply runs from a specific GitHub Actions workflow, NOT from local laptops
4. Slack `#ops-changes` announcement before AND after

NEVER `terraform apply` from a laptop against prod. The state lock will block it (DynamoDB lock table requires the CI runner's role), but the discipline is more important than the technical guard.

## Common operations

### Increasing EKS node group size

Edit `envs/prod/main.tf`:
- `desired_size` for steady-state
- `max_size` if you also need headroom for spikes

`min_size` stays. Apply. Cluster Autoscaler picks up the new bounds within a minute.

### Postgres minor version upgrade

Set `engine_version` in `envs/prod/main.tf` from `16.4` to the target. Apply during the documented maintenance window (Sun 04:00-05:00 UTC). RDS performs in-place upgrade with ~30s downtime if `multi_az = true`.

For **major** version upgrades: use a blue/green deployment, not direct `engine_version` change. See `docs/dr.md` for the runbook.

### Rotating the Postgres master password

Built into the module — `random_password.master` will regenerate on next apply if you set `keepers = { rotate = "<timestamp>" }`. To rotate now:

1. Add the keeper in `modules/rds/main.tf` with current timestamp
2. Apply — generates new password
3. Update the k8s secret `acme/db-credentials` from the new module output
4. Restart all consumer pods (they pick up the new secret on pod start)

### Emergency: scale EKS to zero

Don't. If you need to disable the platform, drop the ALB target groups or revoke the security group ingress — leave the cluster + RDS up so recovery is fast. Scaling EKS to zero loses ephemeral state in pods.

## On-call escalation

- L1: oncall via PagerDuty
- L2: platform team
- L3: AWS Enterprise Support — call number in `docs/dr.md`
