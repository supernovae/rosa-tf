terraform {
  required_version = ">= 1.17.3, < 2.0.0"

  required_providers {
    null = {
      source  = "hashicorp/null"
      version = ">= 3.3.2, < 4.0.0"
    }
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.75.0, < 7.0.0"
    }
    random = {
      source  = "hashicorp/random"
      version = ">= 3.9.1, < 4.0.0"
    }
    time = {
      source  = "hashicorp/time"
      version = ">= 0.14.2, < 1.0.0"
    }
  }
}
