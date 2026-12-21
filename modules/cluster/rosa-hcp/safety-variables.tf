variable "cluster_delete_protection" {
  type        = bool
  description = "OCM cluster deletion protection (defaults to true). Apply false separately before destroy."
  default     = null
}

variable "delete_protection" {
  type        = bool
  description = "RHCS alias for cluster_delete_protection. Use one name or set both to the same value."
  default     = null

  validation {
    condition     = var.delete_protection == null || var.cluster_delete_protection == null || var.delete_protection == var.cluster_delete_protection
    error_message = "Conflicting cluster_delete_protection and delete_protection values. Use one name across all tfvars files or set both to the same value."
  }
}
