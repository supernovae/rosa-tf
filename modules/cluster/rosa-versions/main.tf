# Inherit the caller's RHCS endpoint and identity, including GovCloud.
terraform {
  required_version = ">= 1.16.1, < 2.0.0"
  required_providers {
    rhcs = {
      source  = "terraform-redhat/rhcs"
      version = "= 1.7.14"
    }
  }
}

locals {
  requested_versions = toset([for pin in [var.openshift_version, var.machine_pool_version] : pin if pin != null])
  # An explicit RHCS channel (e.g. stable-4.22) overrides channel_group.
  group = var.channel == null ? var.channel_group : split("-", var.channel)[0]
  filters = compact([
    "enabled = 't'",
    "rosa_enabled = 't'",
    "channel_group = '${replace(local.group, "'", "''")}'",
    var.hosted_cp ? "hosted_control_plane_enabled = 't'" : null,
    # Keep deployment plans small. Only discovery needs the entire catalog.
    length(local.requested_versions) == 0 ? null : "(${join(" or ", [
      for pin in local.requested_versions : "raw_id = '${replace(pin, "'", "''")}'"
    ])})"
  ])
}

data "rhcs_versions" "catalog" {
  # Filtering the Classic collection for HCP alone misses HCP-only releases.
  product = var.hosted_cp ? "hcp" : null
  search  = join(" and ", local.filters)
}

locals {
  versions = [
    for item in data.rhcs_versions.catalog.items : item.name
    # An older HCP pool can be on a different minor within the same group.
    if var.channel == null || (item.name == var.machine_pool_version && item.name != var.openshift_version) || contains(item.available_channels, var.channel)
  ]
  missing = setsubtract(local.requested_versions, local.versions)
}
