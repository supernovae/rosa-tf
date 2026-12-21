terraform {
  required_version = ">= 1.17.3, < 2.0.0"
  required_providers {
    kubectl = {
      source  = "alekc/kubectl"
      version = ">= 3.0.3, < 4.0.0"
    }
  }
}
