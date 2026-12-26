# Runbook

Qué hacer cuando salta una alerta de la aplicación.

## Primeros pasos, sea cual sea la alerta

1. **Alerta:** abrir Prometheus y ver cuál es y desde cuándo.
2. **Métricas:** abrir el dashboard *API - Golden signals* de Grafana y ver qué ha cambiado: tráfico, errores, latencia o CPU.
3. **Estado:** ver si los pods están bien y qué ha pasado hace poco.
4. **Logs:** leer el error concreto.

```bash
# Prometheus en http://localhost:9090/alerts
kubectl port-forward -n monitoring svc/monitoring-kube-prometheus-prometheus 9090:9090

# Grafana en http://localhost:3000
kubectl port-forward -n monitoring svc/monitoring-grafana 3000:80

# Estado y logs
kubectl get pods -n app
kubectl get events -n app --sort-by=.lastTimestamp
kubectl logs -n app -l app=api --tail=50
```

No hay trazas: con una sola API, las métricas dicen dónde está el fallo y los logs dicen por qué.

## ApiCaida

**Qué significa:** Prometheus lleva un minuto sin ver ninguna réplica de la API. Los usuarios reciben un error 502.

**Diagnóstico:** `kubectl get pods -n app -l app=api`

| Qué veo | Causa | Solución |
|---|---|---|
| No hay pods | El deployment está a cero réplicas | `kubectl scale deployment api -n app --replicas=2` |
| `CrashLoopBackOff` | La API falla al arrancar | Ver el error con `kubectl logs -n app -l app=api --previous`. Si viene del último despliegue, `kubectl rollout undo deployment/api -n app` |
| `ImagePullBackOff` | La imagen no está en ECR | Volver a lanzar el workflow *CD a EKS* |
| `Pending` | No caben más pods en el nodo | Ver el motivo con `kubectl describe pod -n app -l app=api` |

**Comprobación:** los pods están en `Running`, `/health` devuelve 200 y la alerta desaparece en menos de un minuto.

## ErroresAltos

**Qué significa:** más del 5% de las peticiones acaba en error 5xx durante dos minutos.

**Diagnóstico:** lo normal es que falle la base de datos. `/health` puede seguir en 200, porque no la consulta.

```bash
kubectl logs -n app -l app=api --tail=50 | grep -i error
kubectl get pods -n app -l app=db
```

| Qué veo | Causa | Solución |
|---|---|---|
| `connection to server at "db" ... failed` y no hay pod `db` | La base de datos está parada | `kubectl scale deployment db -n app --replicas=1` |
| El pod `db` está en marcha pero no responde | Postgres se ha quedado bloqueado | `kubectl rollout restart deployment/db -n app` |
| `password authentication failed` | Ha cambiado la contraseña del Secret | Reiniciar los dos: `kubectl rollout restart deployment/db deployment/api -n app` |
| Los errores empezaron justo al desplegar | Fallo en el código nuevo | `kubectl rollout undo deployment/api -n app` |

**Comprobación:** `/users` devuelve 200 y el panel de errores de Grafana vuelve a cero. La alerta tarda unos cinco minutos en apagarse, porque mira esa ventana de tiempo.

## CpuAlta

**Qué significa:** un nodo lleva cinco minutos por encima del 80% de CPU.

**Diagnóstico:** en el panel *Saturación* de Grafana, ver qué pod consume más y si ha subido el tráfico.

| Qué veo | Causa | Solución |
|---|---|---|
| Suben a la vez el tráfico y la CPU de la API | Más carga de la normal | Añadir un nodo (comando de abajo) y subir réplicas con `kubectl scale deployment api -n app --replicas=4` |
| Sube la CPU sin más tráfico | Un proceso atascado | `kubectl rollout restart deployment/<nombre> -n app` |

```bash
aws eks update-nodegroup-config --cluster-name devsecops --nodegroup-name default \
  --scaling-config minSize=1,maxSize=2,desiredSize=2
```

**Comprobación:** la CPU del nodo baja del 80%.

## Cómo provocar las alertas para probarlas

```bash
kubectl scale deployment api -n app --replicas=0   # ApiCaida, en unos 2 minutos
kubectl scale deployment db -n app --replicas=0    # ErroresAltos, en unos 3 minutos y con tráfico
```
