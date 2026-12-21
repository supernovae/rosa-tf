mock_provider "rhcs" {}

variables {
  ocm_url   = "https://api.openshift.com"
  ocm_token = "mock"
}

run "separate_products_and_channels" {
  command = plan
  override_module {
    target  = module.catalog["classic_stable"]
    outputs = { versions = ["4.22.9", "4.22.25", "4.22.26-rc.1"] }
  }
  override_module {
    target  = module.catalog["hcp_stable"]
    outputs = { versions = ["5.0.4", "4.22.25"] }
  }
  override_module {
    target  = module.catalog["classic_eus"]
    outputs = { versions = ["4.18.44", "4.18.43"] }
  }
  override_module {
    target  = module.catalog["hcp_eus"]
    outputs = { versions = [] }
  }
  assert {
    condition = (
      output.latest_by_minor.classic_stable == { "4.22" = "4.22.25" } &&
      output.latest_by_minor.hcp_stable == { "4.22" = "4.22.25", "5.0" = "5.0.4" } &&
      output.latest_by_minor.classic_eus == { "4.18" = "4.18.44" } &&
      length(output.latest_by_minor.hcp_eus) == 0
    )
    error_message = "Compare numeric patches within each release line and never fill an empty catalog from another product or channel."
  }
}

run "reject_unknown_endpoint" {
  command = plan
  variables { ocm_url = "https://example.org" }
  expect_failures = [var.ocm_url]
}

run "hcp_uses_dedicated_collection" {
  command = plan
  module {
    source = "../../modules/cluster/rosa-versions"
  }
  variables {
    hosted_cp     = true
    channel_group = "eus"
    channel       = "stable-5.0"
  }
  assert {
    condition = (
      data.rhcs_versions.catalog.product == "hcp" &&
      strcontains(data.rhcs_versions.catalog.search, "channel_group = 'stable'") &&
      strcontains(data.rhcs_versions.catalog.search, "hosted_control_plane_enabled = 't'")
    )
    error_message = "An explicit channel must override the group while using the HCP collection."
  }
}

run "classic_uses_default_collection" {
  command = plan
  module {
    source = "../../modules/cluster/rosa-versions"
  }
  variables {
    hosted_cp     = false
    channel_group = "eus"
  }
  assert {
    condition = (
      data.rhcs_versions.catalog.product == null &&
      data.rhcs_versions.catalog.search == "enabled = 't' and rosa_enabled = 't' and channel_group = 'eus'"
    )
    error_message = "Classic must query the default ROSA collection for the selected group."
  }
}

run "reject_unlisted_pin" {
  command = plan
  module {
    source = "../../modules/cluster/rosa-versions"
  }
  variables {
    hosted_cp         = true
    channel_group     = "stable"
    openshift_version = "5.0.4"
  }
  expect_failures = [output.versions]
}
