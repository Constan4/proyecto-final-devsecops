#!/bin/bash
# Crea la infraestructura en orden directo.
# En cada módulo Terraform enseña el plan y pide confirmación.
set -e
cd "$(dirname "$0")/live"

for modulo in vpc iam eks k8s ecr; do
  echo "===== Aplicando $modulo ====="
  terragrunt apply --working-dir "$modulo" --backend-bootstrap
done
