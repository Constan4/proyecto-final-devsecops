#!/bin/bash
# Borra la infraestructura en orden inverso, para no seguir pagando.
# Si se corta a medias, se puede volver a lanzar.
set -e
cd "$(dirname "$0")/live"

# Prometheus y Alertmanager se borran antes que el resto.
# Si no, Helm se queda esperando 10 minutos y el destroy falla.
if aws eks update-kubeconfig --name devsecops --region eu-west-1; then
  kubectl delete prometheus,alertmanager --all -n monitoring || true
fi

for modulo in ecr k8s eks iam vpc; do
  echo "===== Destruyendo $modulo ====="
  terragrunt destroy --working-dir "$modulo"
done
