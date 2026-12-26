variable "project" {
  description = "Nombre del proyecto y del clúster"
  type        = string
}

variable "kubernetes_version" {
  type = string
}

variable "instance_type" {
  description = "Tipo de instancia de los nodos"
  type        = string
}

variable "public_subnet_ids" {
  type = list(string)
}

variable "private_subnet_ids" {
  type = list(string)
}

variable "cluster_role_arn" {
  type = string
}

variable "node_role_arn" {
  type = string
}

variable "github_role_arn" {
  type = string
}
