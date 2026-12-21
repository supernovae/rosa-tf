#------------------------------------------------------------------------------
# ROSA HCP Account Roles Module - Provider Requirements
#------------------------------------------------------------------------------

terraform {
  required_version = ">= 1.17.3, < 2.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.75.0, < 7.0.0"
    }
    rhcs = {
      source  = "terraform-redhat/rhcs"
      version = "= 1.7.14"
    }
    time = {
      source  = "hashicorp/time"
      version = ">= 0.14.2, < 1.0.0"
    }
  }
}
