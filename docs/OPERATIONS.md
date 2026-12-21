# Safe operations

Use the [two-phase deployment guide](DEPLOYMENT.md). This 2.0 branch is a
development baseline and does not support applying over 1.x production state.

## Plans, state and credentials

Verify account, region, provider lock and endpoint identity before planning.
Review every replacement/deletion, IAM change and public endpoint. Apply the
reviewed saved plan; treat it and state as secrets. Do not post full plans,
bootstrap passwords or kubeconfigs in PRs. Use protected remote state with
locking, recovery/versioning and a separate access policy from workloads.

Use organizational SSO/short-lived credentials. Bootstrap administrators are
for initial access only; establish organizational RBAC and rotate/revoke access
under a tested recovery process. Never bypass CA verification to make a layer
apply, or force manifest ownership over a different manager.

## Updates

Platform operators are delivered by approved catalogs, not arbitrary upstream
images. Review InstallPlans and actual installed versions, image mirrors,
architecture and support before approval. Back up and test restore first for
stateful changes. Editing a protected creation-only/version field is not an
automatic upgrade procedure; use the reviewed ROSA upgrade workflow.

Keep Terraform platform ownership separate from workload Argo Applications.
Enable pruning only after reviewing object ownership and data retention.
Disabling a layer can remove some resources while retained objects remain;
read the layer guide and inspect the complete plan. Do not use skip flags as
a shortcut for dropping state or abandoning resources.

## Decommission

1. Confirm exact account/cluster ownership and obtain change approval. Preserve
   recovery copies, credentials, keys and workload definitions independently.
2. Stop workload writes, verify recoverability and review retained resources.
3. Remove cluster-facing layers while the API and authorized access still exist.
4. Disable cluster protection in a separate reviewed apply as shown below.
5. Review the destroy plan, apply it and wait for confirmed deletion. Keep IAM
   in place while uninstall runs. RHCS 1.7.14 retains failed deletions in state.
6. Inspect residual resources and recovery/account dependencies before cleanup.

### Disable protection before destroy

All four cluster environments default to `cluster_delete_protection = true`.
The RHCS name `delete_protection` works too. Use the same name across your
base, overlays and command line. If both are set, they must agree. An omitted
or null setting leaves the other in effect. With neither set, protection is on.

**Check existing private tfvars before upgrading.** A previously undeclared
`delete_protection = false` now takes effect. Remove it for normal deployments.

[RHCS requires a separate apply](https://github.com/terraform-redhat/terraform-provider-rhcs/blob/v1.7.14/provider/clusterrosa/common/delete_protection.go)
to update OCM. Passing false only to `terraform destroy` skips that update.
OCM protects the cluster itself. Other resources can still be removed before
a protected deletion fails.

After removing the cluster-facing layers, use the same workspace, private
base and any remaining infrastructure overlays. Keep saved plans private.
The following example uses the seed's `cluster_delete_protection` spelling.
If your base uses `delete_protection`, use that name in both commands.

```sh
terraform output -raw cluster_id
terraform plan -var-file=private.tfvars -var='cluster_delete_protection=false' -out=unprotect.tfplan
terraform show unprotect.tfplan
```

Confirm the ID and an in-place `delete_protection` change from true to false.
Stop for replacements, unrelated changes or provider read warnings. If already
disabled, verify the refreshed plan before proceeding.

```sh
terraform apply unprotect.tfplan
terraform output cluster_delete_protection
```

Require `false` and a clean provider read. The output reflects saved state.
RHCS can report false with a warning when it cannot read protection. Resolve
any such warning first. If you cancel decommissioning, remove the override
and apply with protection enabled again.

```sh
terraform plan -destroy -var-file=private.tfvars -var='cluster_delete_protection=false' -out=destroy.tfplan
terraform show destroy.tfplan
```

Only after reviewing every deletion, run `terraform apply destroy.tfplan`.
Keep storage destruction safeguards in place. If a previous destroy partially
completed, reconcile state and the actual resources first. A normal apply can
recreate resources removed by the earlier attempt.

`scripts/vpc-cleanup.sh VPC_ID` is **read-only inventory**. Unattached does not
mean unowned or safe to delete. There is no VPC-wide orphan-deletion fallback,
automatic destroy-time shell cleanup or name-substring ownership inference.
Shared account IAM, BYO-VPC, KMS, retained S3/EFS/NetApp data need separate review.
Never remove state merely to make a failed destroy look successful.

## Recovery and acceptance

Use the [OADP](OADP.md), [EFS](EFS-STORAGE.md), [NetApp](NETAPP-STORAGE.md) and
[observability recovery](OBSERVABILITY-AWS-RECOVERY.md) guides. A completed backup
object is not proof of usable data. Test isolated restores, guest/application
consistency, KMS access and RPO/RTO. Retention is not the same as immutable backup.

Investigate failed catalog resolution, Pending PVCs, IAM denials and scheduling
events without relaxing security settings. Preserve redacted evidence and exact
installed versions for support; never claim schema-only tests certify deployment.
