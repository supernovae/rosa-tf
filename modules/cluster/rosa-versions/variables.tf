variable "hosted_cp" {
  description = "Use the dedicated ROSA HCP collection."
  type        = bool
}

variable "channel_group" {
  description = "OCM channel group used when no explicit channel is set."
  type        = string
}

variable "channel" {
  description = "Optional explicit cluster channel, such as stable-4.22."
  type        = string
  default     = null
}

variable "openshift_version" {
  description = "Explicit cluster patch. Leave null for catalog discovery."
  type        = string
  default     = null
}

variable "machine_pool_version" {
  description = "Optional HCP pool patch in the same channel group."
  type        = string
  default     = null
}
