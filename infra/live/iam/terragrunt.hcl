include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "../../modules/iam"
}

inputs = {
  github_repo = "Constan4/proyecto-final-devsecops"
}
