terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

resource "aws_ecr_repository" "api" {
  name         = "api-${var.project}"
  force_delete = true # para poder destruirlo aunque tenga imágenes dentro

  image_scanning_configuration {
    scan_on_push = true
  }
}
