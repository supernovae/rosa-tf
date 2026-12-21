output "ocm_url" {
  description = "OCM endpoint queried for the catalog."
  value       = var.ocm_url
}

output "latest_by_minor" {
  description = "Enabled ROSA catalog entries only. Verify regional eligibility, support and CMVP status separately."
  value = {
    for key, minors in local.patches : key => {
      for minor, patches in minors : minor => "${minor}.${max(patches...)}"
    }
  }
}
