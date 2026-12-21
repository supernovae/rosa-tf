# 2.0 provider baseline

Terraform and provider versions checked against stable releases on 2026-12-21.

| Component | Selected version |
| --- | --- |
| Terraform | 1.17.3 |
| terraform-redhat/rhcs | **1.7.14**, exact stable pin |
| hashicorp/aws | 6.75.0 |
| hashicorp/kubernetes | 3.6.0 |
| alekc/kubectl | 3.0.3 |
| hashicorp/random | 3.9.1 |
| hashicorp/time | 0.14.2 |
| hashicorp/tls | 4.4.2 |
| hashicorp/external | 2.4.2 |
| hashicorp/local | 2.9.1 |
| hashicorp/null | 3.3.2 where still required |

[RHCS 1.7.14](https://github.com/terraform-redhat/terraform-provider-rhcs/releases/tag/v1.7.14)
was published on 2026-11-23. The locks include Linux and macOS packages for
AMD64 and ARM64. Repository release approval remains pending.

## Review before applying

- [kubectl 3.x](https://github.com/alekc/terraform-provider-kubectl/releases/tag/v3.0.0)
  automatically migrates existing `alekc/kubectl` 2.x state on the first plan.
  Review any changes to `kubectl_manifest` resources in a fresh plan before
  applying, especially for manifests that share fields with operators.
- RHCS defaults to TLS 1.3. These roots leave `allow_tls12` unset.
  Check connectivity through any corporate proxy before deployment.
- RHCS marks proxy credentials, trust bundles and several identity fields
  sensitive. Keep downstream outputs that include them sensitive. Review
  replacement plans for changes to built-in identity providers.
- On HCP control planes at 4.20 or later, RHCS can update AWS tags in place.
  The configured map owns the full set of customer tags. Include any tags
  applied outside Terraform that must survive the next apply.
- Cluster replicas describe initial capacity. Resize existing pools through
  the corresponding imported machine-pool resource. See [machine pools](MACHINE-POOLS.md).

On future upgrades, compare the final schema and regenerate/review
[rhcs-capabilities.json](rhcs-capabilities.json). Run the capability checker,
all mocked cluster/pool tests, root validation and security scans. The checker
fails on new/removed resources, writable fields or types, and missing core wiring.

Do not infer region/platform support from an available provider field. Native
creation-only options remain immutable; do not create a second owner for default
worker pools, IdPs or log forwarders. See [capabilities](RHCS-CAPABILITIES.md).

2.0 is a fix-forward baseline with no supported 1.x state migration.
