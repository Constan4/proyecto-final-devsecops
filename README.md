# Proyecto final DevSecOps

API en Flask con Postgres y Nginx que recorre todo el ciclo DevSecOps: Docker Compose, integración continua, despliegue en una máquina virtual, infraestructura como código, Kubernetes y observabilidad.

```mermaid
flowchart LR
    PR[Pull request] --> CI[CI: secretos, lint, tests,<br/>dependencias, imagen]
    CI --> main[Rama main]
    main -->|automático| GHCR[Imagen en GHCR] --> VM[EC2 con<br/>Docker Compose]
    main -->|manual| ECR[Imagen en ECR] --> EKS[Clúster EKS]
    TG[Terragrunt] --> EKS
    EKS --> Prom[Prometheus] --> Graf[Grafana]
    Prom --> Alert[Alertmanager]
```

## Estructura

| Carpeta | Contenido |
|---|---|
| `api/` | API en Flask, tests y Dockerfile |
| `db/`, `nginx/` | Tablas con datos de prueba y configuración del reverse proxy |
| `.github/workflows/` | CI, CD a la VM y CD a EKS |
| `infra/` | Módulos de Terraform y su configuración con Terragrunt |
| `k8s/` | Manifiestos de la aplicación |
| `monitoring/` | Métricas, dashboard y alertas |
| `docs/runbook.md` | Qué hacer cuando salta una alerta |

## Ejecutar en local

```bash
cp .env.example .env
docker compose up -d --build --wait
curl http://localhost:8080/health
curl http://localhost:8080/users
```

Para borrarlo todo, datos incluidos: `docker compose down -v`

Los tests, desde `api/`:

```bash
pip install -r requirements-dev.txt
pytest --cov=app
ruff check . && ruff format --check .
```

## CI

Se ejecuta en cada pull request y otra vez antes de cada despliegue.

| Job | Herramienta | Artefacto |
|---|---|---|
| Escaneo de secretos | Gitleaks | |
| Lint y formato | Ruff | |
| Tests, cobertura y paquete | Pytest y build | `coverage.xml` y `dist` |
| Auditoría de dependencias | pip-audit | |
| Prueba y escaneo de la imagen | Docker Compose y Trivy | `trivy-report.html` |

El pipeline se para si hay una vulnerabilidad crítica con parche disponible. Las altas quedan en el informe.

## CD a la VM

Al hacer merge en `main` se pasa el CI, se sube la imagen a GHCR y se despliega por SSH en una EC2 con Docker Compose. Después se valida con `curl` y se muestran los logs.

Para volver a una versión anterior se relanza el workflow de ese commit.

## Infraestructura

Cada módulo está en `infra/modules` y su configuración en `infra/live`. El estado se guarda en S3.

| Orden | Módulo | Qué crea |
|---|---|---|
| 1 | `vpc` | Red con dos subredes públicas, dos privadas y un NAT |
| 2 | `iam` | Roles del clúster, de los nodos y de GitHub Actions |
| 3 | `eks` | Clúster de Kubernetes con un nodo |
| 4 | `k8s` | Namespace de la aplicación, Prometheus, Grafana y Alertmanager |
| 5 | `ecr` | Repositorio de imágenes |

```bash
bash infra/aplicar.sh     # orden directo
bash infra/destruir.sh    # orden inverso
```

## CD a EKS

Se lanza a mano desde la pestaña Actions, porque el clúster solo está encendido cuando hace falta. GitHub entra en AWS con un rol temporal (OIDC), así que no hay claves de AWS guardadas, y ese rol solo puede desplegar en el namespace `app`.

## Observabilidad

```bash
kubectl apply -f monitoring/
```

El dashboard tiene las cuatro golden signals: tráfico, errores, latencia y saturación. Hay tres alertas, cada una con su apartado en el [runbook](docs/runbook.md): `ApiCaida`, `ErroresAltos` y `CpuAlta`.

## Variables y secretos de GitHub

| Nombre | Tipo | Para qué |
|---|---|---|
| `DB_PASSWORD` | Secret | Contraseña de Postgres (solo letras y números) |
| `VM_SSH_KEY` | Secret | Clave privada para entrar en la EC2 |
| `VM_HOST` | Variable | IP pública de la EC2 |
| `AWS_ROLE_ARN` | Variable | Rol que devuelve el módulo `iam` |

## Limitaciones

- En EKS la base de datos usa un volumen temporal. La API solo lee datos de prueba, que se cargan al arrancar. Con datos reales usaría RDS.
- La aplicación se sirve por HTTP. Para producción faltaría un dominio con certificado.
- El puerto 22 de la VM está abierto porque la IP de GitHub cambia en cada ejecución. Solo se puede entrar con clave.
