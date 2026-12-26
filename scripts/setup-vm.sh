#!/bin/bash
# Prepara la VM (Ubuntu) para el despliegue: instala Docker y Docker Compose.
# Se pega en "User data" al crear la EC2, o se ejecuta dentro con sudo.
set -e

curl -fsSL https://get.docker.com | sh
usermod -aG docker ubuntu
systemctl enable --now docker
