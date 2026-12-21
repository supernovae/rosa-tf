# Independent read-only catalog. A change here must never schedule an upgrade.
terraform {
  required_version = ">= 1.16.1, < 2.0.0"
  required_providers {
    rhcs = {
      source  = "terraform-redhat/rhcs"
      version = "= 1.7.14"
    }
  }
}

provider "rhcs" {
  url       = var.ocm_url
  token     = var.ocm_token
  token_url = var.ocm_url == "https://api.openshiftusgov.com" ? "https://sso.openshiftusgov.com/realms/redhat-external/protocol/openid-connect/token" : null
  client_id = var.ocm_url == "https://api.openshiftusgov.com" ? "console-dot" : null
}

module "catalog" {
  source = "../../modules/cluster/rosa-versions"
  for_each = {
    classic_stable = { hcp = false, channel = "stable" }
    classic_eus    = { hcp = false, channel = "eus" }
    hcp_stable     = { hcp = true, channel = "stable" }
    hcp_eus        = { hcp = true, channel = "eus" }
  }

  hosted_cp     = each.value.hcp
  channel_group = each.value.channel
}

locals {
  # RHCS determines availability. Group its results for display only.
  patches = {
    for key, catalog in module.catalog : key => {
      for parts in [for name in catalog.versions : split(".", name)] :
      join(".", slice(parts, 0, 2)) => tonumber(parts[2])...
      if length(parts) == 3 && can(tonumber(parts[2]))
    }
  }
}
