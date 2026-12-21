# Preserve the existing worker offering filter and alphabetical AZ ordering.
data "aws_ec2_instance_type_offerings" "available" {
  location_type = "availability-zone"

  filter {
    name   = "instance-type"
    values = ["m6i.xlarge"]
  }

  lifecycle {
    postcondition {
      condition     = length(self.locations) > 0
      error_message = "No m6i.xlarge offerings found for automatic availability zone selection."
    }
  }
}

data "aws_availability_zones" "available" {
  state = "available"

  filter {
    name   = "zone-name"
    values = data.aws_ec2_instance_type_offerings.available.locations
  }

  filter {
    name   = "opt-in-status"
    values = ["opt-in-not-required"]
  }
}

locals {
  eligible = sort(distinct(data.aws_availability_zones.available.names))
}

# Subnets are indexed by position. A newly offered zone must never displace
# an existing one. Remember the initial selection in Terraform state only.
resource "terraform_data" "selected" {
  input            = slice(local.eligible, 0, min(var.az_count, length(local.eligible)))
  triggers_replace = var.az_count

  lifecycle {
    ignore_changes = [input]

    postcondition {
      condition     = length(self.input) == var.az_count && length(setsubtract(self.input, local.eligible)) == 0
      error_message = "Automatic placement requires ${var.az_count} eligible zones and all previously selected zones must remain available. Review subnet placement before setting availability_zones explicitly."
    }
  }
}
