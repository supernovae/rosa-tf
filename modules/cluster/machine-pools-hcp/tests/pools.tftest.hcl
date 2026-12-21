mock_provider "rhcs" {}
mock_provider "aws" {}
variables {
  cluster_id        = "test-cluster"
  openshift_version = "4.22.0"
  subnet_id         = "subnet-0123456789abcdef0"
  machine_pools     = [{ name = "batch", instance_type = "m6i.xlarge", spot = { enabled = true, max_price = 0.2 }, autoscaling = { enabled = true, min = 0, max = 3 } }]
}
run "isolated_spot_imdsv2" {
  command = plan
  assert {
    condition     = rhcs_hcp_machine_pool.pool["batch"].aws_node_pool.use_spot_instances && rhcs_hcp_machine_pool.pool["batch"].aws_node_pool.max_spot_price == 0.2 && rhcs_hcp_machine_pool.pool["batch"].aws_node_pool.ec2_metadata_http_tokens == "required"
    error_message = "Use the native Spot schema with a numeric price and IMDSv2."
  }
  assert {
    condition     = rhcs_hcp_machine_pool.pool["batch"].replicas == null && rhcs_hcp_machine_pool.pool["batch"].labels["rosa-tf.io/capacity-type"] == "spot" && anytrue([for t in rhcs_hcp_machine_pool.pool["batch"].taints : t.key == "rosa-tf.io/spot" && t.schedule_type == "NoSchedule"])
    error_message = "Spot must be explicitly targeted/tolerated and autoscaling must not set replicas."
  }
}
run "on_demand_pools" {
  command = plan
  variables {
    machine_pools = [
      { name = "system", instance_type = "m6i.xlarge" },
      { name = "monitoring", instance_type = "c7g.2xlarge", spot = { enabled = false } }
    ]
  }
  assert {
    condition = alltrue([
      for pool in rhcs_hcp_machine_pool.pool :
      pool.aws_node_pool.use_spot_instances == null &&
      pool.aws_node_pool.max_spot_price == null &&
      pool.labels["rosa-tf.io/capacity-type"] == "on-demand" &&
      pool.taints == null
    ])
    error_message = "Both default and explicitly disabled Spot must omit the RHCS Spot fields and keep on-demand scheduling."
  }
}
run "native_reservation_and_tuning" {
  command = plan
  variables {
    machine_pools = [{
      name                            = "reserved", instance_type = "m6i.xlarge"
      capacity_reservation_id         = "cr-0123456789abcdef0"
      capacity_reservation_preference = "capacity-reservations-only"
      kubelet_configs                 = "bounded-pids"
      tuning_configs                  = ["latency"]
      upgrade_acknowledgements_for    = "4.22"
      aws_tags                        = { Workload = "reserved" }
    }]
  }
  assert {
    condition     = rhcs_hcp_machine_pool.pool["reserved"].aws_node_pool.capacity_reservation_id == "cr-0123456789abcdef0" && rhcs_hcp_machine_pool.pool["reserved"].kubelet_configs == "bounded-pids" && rhcs_hcp_machine_pool.pool["reserved"].tuning_configs == tolist(["latency"]) && !rhcs_hcp_machine_pool.pool["reserved"].ignore_deletion_error
    error_message = "Native reservations/tuning must be passed through while preserving deletion failures."
  }
}
run "rolling_upgrade_management" {
  command = plan
  variables {
    machine_pools = [{
      name          = "workers"
      instance_type = "m6i.xlarge"
      management    = { type = "Replace", max_surge = "25%", max_unavailable = "0" }
    }]
  }
  assert {
    condition = (
      rhcs_hcp_machine_pool.pool["workers"].management.type == "Replace" &&
      rhcs_hcp_machine_pool.pool["workers"].management.max_surge == "25%" &&
      rhcs_hcp_machine_pool.pool["workers"].management.max_unavailable == "0"
    )
    error_message = "HCP must pass the native upgrade strategy and string limits through to RHCS."
  }
}
run "reject_spot_reservation" {
  command = plan
  variables { machine_pools = [{ name = "bad", instance_type = "m6i.xlarge", spot = { enabled = true }, capacity_reservation_id = "cr-0123456789abcdef0" }] }
  expect_failures = [rhcs_hcp_machine_pool.pool]
}
run "reject_bad_price" {
  command = plan
  variables { machine_pools = [{ name = "batch", instance_type = "m6i.xlarge", spot = { enabled = true, max_price = -1 } }] }
  expect_failures = [rhcs_hcp_machine_pool.pool]
}
run "reject_unknown_az" {
  command = plan
  variables { machine_pools = [{ name = "batch", instance_type = "m6i.xlarge", availability_zone = "unknown" }] }
  expect_failures = [rhcs_hcp_machine_pool.pool]
}
run "reject_bad_scaling" {
  command = plan
  variables { machine_pools = [{ name = "batch", instance_type = "m6i.xlarge", autoscaling = { enabled = true, min = 3, max = 1 } }] }
  expect_failures = [rhcs_hcp_machine_pool.pool]
}

run "hcp_pool_new_major" {
  command = plan
  variables { openshift_version = "5.0.4" }
  assert {
    condition     = rhcs_hcp_machine_pool.pool["batch"].version == "5.0.4"
    error_message = "Pass the HCP catalog version through to RHCS."
  }
}
