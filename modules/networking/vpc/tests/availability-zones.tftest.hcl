mock_provider "aws" {
  mock_data "aws_ec2_instance_type_offerings" {
    defaults = { locations = ["us-east-1b", "us-east-1c", "us-east-1d"] }
  }
}

run "initial_placement" {
  command = apply
  module {
    source = "../availability-zones"
  }
  variables { az_count = 3 }
  override_data {
    target = data.aws_availability_zones.available
    values = { names = ["us-east-1d", "us-east-1c", "us-east-1b"] }
  }
  assert {
    condition     = join(",", output.names) == "us-east-1b,us-east-1c,us-east-1d"
    error_message = "Initial placement must retain the existing alphabetical order."
  }
}

run "new_zone_preserves_subnet_indices" {
  command = plan
  module {
    source = "../availability-zones"
  }
  variables { az_count = 3 }
  override_data {
    target = data.aws_ec2_instance_type_offerings.available
    values = { locations = ["us-east-1a", "us-east-1b", "us-east-1c", "us-east-1d"] }
  }
  override_data {
    target = data.aws_availability_zones.available
    values = { names = ["us-east-1a", "us-east-1b", "us-east-1c", "us-east-1d"] }
  }
  assert {
    condition     = output.names == run.initial_placement.names
    error_message = "A new earlier zone must not change the selected subnets."
  }
}

run "missing_selected_zone" {
  command = plan
  module {
    source = "../availability-zones"
  }
  variables { az_count = 3 }
  override_data {
    target = data.aws_availability_zones.available
    values = { names = ["us-east-1a", "us-east-1c", "us-east-1d"] }
  }
  expect_failures = [terraform_data.selected]
}

run "single_zone_known_at_plan" {
  command   = plan
  state_key = "single"
  module {
    source = "../availability-zones"
  }
  variables { az_count = 1 }
  override_data {
    target = data.aws_availability_zones.available
    values = { names = ["us-east-1c", "us-east-1b"] }
  }
  assert {
    condition     = length(output.names) == 1 && output.names[0] == "us-east-1b"
    error_message = "The first eligible zone must be known before apply."
  }
}

run "insufficient_zones" {
  command   = plan
  state_key = "insufficient"
  module {
    source = "../availability-zones"
  }
  variables { az_count = 3 }
  override_data {
    target = data.aws_availability_zones.available
    values = { names = ["us-east-1b", "us-east-1c"] }
  }
  expect_failures = [terraform_data.selected]
}
