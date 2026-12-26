include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "../../modules/eks"
}

# EKS necesita los datos que devuelven la VPC y el IAM.
# Los mock_outputs solo sirven para hacer plan o validate antes de crearlos.
dependency "vpc" {
  config_path = "../vpc"

  mock_outputs = {
    public_subnet_ids  = ["subnet-1", "subnet-2"]
    private_subnet_ids = ["subnet-3", "subnet-4"]
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan", "destroy"]
}

dependency "iam" {
  config_path = "../iam"

  mock_outputs = {
    cluster_role_arn = "arn:aws:iam::123456789012:role/cluster"
    node_role_arn    = "arn:aws:iam::123456789012:role/nodes"
    github_role_arn  = "arn:aws:iam::123456789012:role/github"
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan", "destroy"]
}

inputs = {
  kubernetes_version = "1.36"
  instance_type      = "m7i-flex.large"

  public_subnet_ids  = dependency.vpc.outputs.public_subnet_ids
  private_subnet_ids = dependency.vpc.outputs.private_subnet_ids

  cluster_role_arn = dependency.iam.outputs.cluster_role_arn
  node_role_arn    = dependency.iam.outputs.node_role_arn
  github_role_arn  = dependency.iam.outputs.github_role_arn
}
