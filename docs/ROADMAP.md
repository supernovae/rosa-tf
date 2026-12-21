# 2.0 release checklist

Version 2.0 requires fresh Terraform state. Maintain 1.x deployments on their
existing release and plan workload and data migration separately.

[Release metadata](../release-status.json) records the target version, exact
RHCS pin and release approval. The [release workflow](../.github/workflows/release.yml)
checks that metadata against the requested tag, provider constraints and locks
before publishing from `main`.

## Changes in 2.0.0

- Four-root EFS/layer integration and explicit layer support boundaries.
- Stable RHCS pin with Linux/macOS provider checksums.
- Native component routes: Classic console/downloads/OAuth; HCP console/downloads.
- Opt-in HCP Spot pools, reserved scheduling taint, on-demand base and IMDSv2.
- Deletion protection, explicit regional OpenShift version choice and private seeds.
- Removal of the no-op version check, unsupported HCP cluster-wide autoscaler
  controls, legacy bootstrap fixtures and automatic VPC orphan deletion.
- No permanent cluster-admin token creation, misleading Kubernetes destroy-bypass
  switch, obsolete HCP output aliases or deprecated AutoNode CLI output.
- No migration-only NetApp Delete-policy classes; retained classes are the baseline.
- Immutable CI Action references, enforced scans and a stable-release gate.

## Required before tagging

1. Stable RHCS 1.7.14 adoption and final-schema comparison are complete. Recheck
   release notes if moving to a later stable version.
2. Keep all exact provider constraints, inventory and cross-platform locks in sync.
3. Pass formatting, provider validation, fresh-bootstrap, network, pool, route,
   layer and repository contracts, plus security scans with reviewed exceptions.
4. Complete real deployment/teardown and recovery acceptance for all four target
   environments. Verify the actual support/catalog matrix; document exclusions
   instead of claiming universal support.
5. Validate private custom routes, certificate rotation and rollback. Test Spot
   interruption/drain behavior and retain on-demand critical services.
6. Review state handling, identity, account lifecycle, costs and backup/restore
   evidence. Set release status to ready and approval true in a reviewed PR.
7. Run the release workflow on reviewed main with the explicit target tag.

No timer or automatic dependency update may bypass this checklist. Native
resource presence in RHCS is not a promise that every region enables its API.

## Verification scope

Local checks cover all four roots with no Terraform validation warnings, mocked
bootstrap/pool/route/network/storage behavior, layer templates and pinned release
schemas, example inputs, release/default safety guards, GitOps authentication,
ShellCheck and local documentation file links. The module Checkov scan passes
with the checked-in policy configuration; public-ingress and administrative-IAM
checks are no longer globally exempted.

Hosted CI runs vulnerability and secret scans. Record live acceptance
separately from automated results. Passing CI does not certify production
support, regional eligibility or compliance.
