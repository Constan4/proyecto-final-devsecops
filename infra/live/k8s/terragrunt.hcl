include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "../../modules/k8s"
}

dependency "eks" {
  config_path = "../eks"

  mock_outputs = {
    cluster_name = "devsecops"
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "destroy"]
}

inputs = {
  cluster_name = dependency.eks.outputs.cluster_name
}
