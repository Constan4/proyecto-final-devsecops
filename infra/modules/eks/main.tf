terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

resource "aws_eks_cluster" "this" {
  name     = var.project
  version  = var.kubernetes_version
  role_arn = var.cluster_role_arn

  vpc_config {
    subnet_ids = concat(var.public_subnet_ids, var.private_subnet_ids)
  }

  # Quien crea el clúster (yo) es administrador
  access_config {
    authentication_mode                         = "API"
    bootstrap_cluster_creator_admin_permissions = true
  }

  # Evita el soporte extendido, que cuesta 6 veces más
  upgrade_policy {
    support_type = "STANDARD"
  }
}

resource "aws_eks_node_group" "this" {
  cluster_name    = aws_eks_cluster.this.name
  node_group_name = "default"
  node_role_arn   = var.node_role_arn
  subnet_ids      = var.private_subnet_ids
  instance_types  = [var.instance_type]

  # Un nodo basta para la práctica y no se pasa del límite de vCPU de una cuenta nueva
  scaling_config {
    desired_size = 1
    min_size     = 1
    max_size     = 2
  }
}

# El pipeline de GitHub puede desplegar, pero solo en el namespace "app"
resource "aws_eks_access_entry" "github" {
  cluster_name  = aws_eks_cluster.this.name
  principal_arn = var.github_role_arn
}

resource "aws_eks_access_policy_association" "github" {
  cluster_name  = aws_eks_cluster.this.name
  principal_arn = aws_eks_access_entry.github.principal_arn
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSEditPolicy"

  access_scope {
    type       = "namespace"
    namespaces = ["app"]
  }
}
