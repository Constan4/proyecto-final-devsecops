variable "project" {
  description = "Nombre del proyecto y del clúster"
  type        = string
}

variable "vpc_cidr" {
  description = "Rango de IPs de la VPC"
  type        = string
}

variable "azs" {
  description = "Zonas de disponibilidad (EKS pide dos como mínimo)"
  type        = list(string)
}
