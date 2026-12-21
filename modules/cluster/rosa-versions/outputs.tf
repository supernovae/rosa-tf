output "versions" {
  description = "Enabled ROSA patches matching the selected architecture and channel."
  value       = local.versions
  precondition {
    condition     = length(local.missing) == 0
    error_message = "RHCS does not list ${join(", ", local.missing)} for ROSA ${var.hosted_cp ? "HCP" : "Classic"} on ${coalesce(var.channel, var.channel_group)}. Check the OCM partition and run make rosa-versions."
  }
}
