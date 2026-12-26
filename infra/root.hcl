# Configuración común de todos los módulos

locals {
  region  = "eu-west-1"
  project = "devsecops"
}

# El estado se guarda en un bucket de S3 (cada módulo en su carpeta)
remote_state {
  backend = "s3"
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }
  config = {
    bucket       = "tfstate-${local.project}-${get_aws_account_id()}"
    key          = "${path_relative_to_include()}/terraform.tfstate"
    region       = local.region
    encrypt      = true
    use_lockfile = true
  }
}

generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
provider "aws" {
  region = "${local.region}"

  default_tags {
    tags = {
      Project = "${local.project}"
    }
  }
}
EOF
}

inputs = {
  project = local.project
}
