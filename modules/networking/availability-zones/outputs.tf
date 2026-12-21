output "names" {
  description = "Ordered availability zones selected for the managed VPC."
  # The input is known at plan time, including on the first subnet plan.
  value = terraform_data.selected.input
}
