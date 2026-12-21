variable "ocm_url" {
  type        = string
  description = "OCM API endpoint for the authenticated partition."
  validation {
    condition     = contains(["https://api.openshift.com", "https://api.openshiftusgov.com"], var.ocm_url)
    error_message = "Use the commercial or GovCloud OCM API URL from rosa whoami."
  }
}

variable "ocm_token" {
  type        = string
  sensitive   = true
  ephemeral   = true
  description = "Access token from the same OCM session."
  validation {
    condition     = length(trimspace(var.ocm_token)) > 0
    error_message = "An authenticated OCM session is required."
  }
}
