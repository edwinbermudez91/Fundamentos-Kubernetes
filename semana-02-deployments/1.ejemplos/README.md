# ![🧪 Ejemplos Prácticos de la Semana 02: Deployments y Auto-Curación](../../recursos/titulos/readme-ejemplos-pr-cticos-de-la-semana-02-deploym-878a5ad8ac.svg)

> 🧭 **Navegación:** ⬅️ [Semana 02](../README.md) · 🏠 [Inicio](../../README.md) · [Siguiente: Retos Rotos ➡️](../2.reto-roto/README.md)

¡Bienvenido a la carpeta de laboratorios de la **Semana 02**! Aquí aprenderás a operar Kubernetes como se hace en las empresas reales: con **Deployments**, réplicas garantizadas, cero tiempo de inactividad (*Zero Downtime*) y recuperación automática de fallos (*Self-Healing*).

---

## 📦 Paso 0: Prepara tu Entorno (Clonar y Ruta de Trabajo)

Los comandos de los laboratorios se ejecutan desde la **raíz del repositorio (`Fundamentos-Kubernetes`)**. Si ya tienes el repositorio clonado, abre la terminal en esa carpeta y omite este bloque; si no, ejecútalo desde la carpeta donde quieras guardar el clon:

```bash
# 1. Clonar el repositorio oficial del workshop
git clone https://github.com/edwinbermudez91/Fundamentos-Kubernetes.git

# 2. Entrar a la raíz del repositorio (ruta de trabajo)
cd Fundamentos-Kubernetes
```

---

<a id="indice"></a>

## 📑 Índice de Ejemplos

| Manifiesto | Concepto Clave | Equivalente en ☕ KubeCafé |
| :--- | :--- | :--- |
| [`01-primer-deployment-replicas.yaml`](./01-primer-deployment-replicas.yaml) | ReplicaSet y coincidencia de etiquetas (`matchLabels`) | Orden permanente: *"Mantén siempre 3 bandejas listas"*. |
| [`02-rolling-update-cero-caidas.yaml`](./02-rolling-update-cero-caidas.yaml) | Estrategia `RollingUpdate`, `maxSurge` y `maxUnavailable` | Cambio de receta progresivo taza a taza sin parar el servicio. |
| [`03-estrategia-recreate.yaml`](./03-estrategia-recreate.yaml) | Estrategia `Recreate` (apagado total previo) | Cierre temporal de salón para remodelación o cambio de tubería. |
| [`04-deployment-con-recursos-y-probes.yaml`](./04-deployment-con-recursos-y-probes.yaml) | Probes, recursos y usuario no privilegiado | Estándar de calidad para servir en alta concurrencia. |
| [`05-deployment-ia-inferencia.yaml`](./05-deployment-ia-inferencia.yaml) | Microservicio de Inferencia de IA escalable | Barista Virtual recomendador de café con escalado horizontal. |

---

<a id="lab-01"></a>

## 🚀 Laboratorio 1: Tu Primer Deployment y la Magia del Self-Healing

```mermaid
flowchart TD
    S2_DEP["🔄 Deployment: cafecito-app\n(replicas: 3)"] --> S2_RS["📋 ReplicaSet\n(Vigila que siempre haya 3)"]
    S2_RS --> S2_P1["☕ Pod 1"]
    S2_RS --> S2_P2["☕ Pod 2"]
    S2_RS --> S2_P3["☕ Pod 3 (si muere, nace otro)"]

    style S2_DEP fill:#2563eb,color:#fff
    style S2_RS fill:#7c3aed,color:#fff
    style S2_P1 fill:#16a34a,color:#fff
    style S2_P2 fill:#16a34a,color:#fff
    style S2_P3 fill:#16a34a,color:#fff

    linkStyle 0 stroke:#38BDF8,stroke-width:2.5px
    linkStyle 1 stroke:#10B981,stroke-width:2.5px
    linkStyle 2 stroke:#F59E0B,stroke-width:2.5px
    linkStyle 3 stroke:#F97316,stroke-width:2.5px
```

### Paso 1: Aplica el Deployment básico
```bash
kubectl apply -f semana-02-deployments/1.ejemplos/01-primer-deployment-replicas.yaml
```

### Paso 2: Observa la jerarquía (Deployment ➔ ReplicaSet ➔ Pods)
Ejecuta este comando para ver cómo el Deployment controla al ReplicaSet y este a su vez a los 3 Pods:
```bash
kubectl get deployments,replicasets,pods -l app=cafecito
```

Verás una salida similar a:
```text
NAME                            READY   UP-TO-DATE   AVAILABLE   AGE
deployment.apps/cafecito-app    3/3     3            3           20s

NAME                                       DESIRED   CURRENT   READY   AGE
replicaset.apps/cafecito-app-6d8bfd8858    3         3         3       20s

NAME                                READY   STATUS    RESTARTS   AGE
pod/cafecito-app-6d8bfd8858-4k2lp   1/1     Running   0          20s
pod/cafecito-app-6d8bfd8858-9x7zm   1/1     Running   0          20s
pod/cafecito-app-6d8bfd8858-m8p1q   1/1     Running   0          20s
```

### Paso 3: ¡El experimento del Self-Healing! 🔥
En otra terminal o en la misma, identifica uno de los Pods creados y reemplaza `NOMBRE_POD` por su nombre real:
```bash
kubectl delete pod NOMBRE_POD
```
De inmediato corre:
```bash
kubectl get pods -l app=cafecito
```
**¿Qué ocurrió?**  
Kubernetes crea un Pod nuevo con otro nombre para recuperar las **3 réplicas** deseadas. El tiempo hasta que esté listo depende del clúster.

> ⬆️ [Índice](#indice) · ➡️ [Siguiente: Laboratorio 2](#lab-02)


---

<a id="lab-02"></a>

## 📈 Laboratorio 2: Escalado Horizontal en Vivo (Hora Pico en KubeCafé)

¿Llegó la hora pico de la tarde y necesitamos duplicar la capacidad de atención?

### Forma Imperativa (Rápida en terminal):
```bash
kubectl scale deployment cafecito-app --replicas=6
```
Revisa las 6 bandejas naciendo:
```bash
kubectl get pods -l app=cafecito -w
```
Presiona `Ctrl+C` para dejar de observar y continuar.

### Forma Declarativa (Buena práctica en producción):
Abre `semana-02-deployments/1.ejemplos/01-primer-deployment-replicas.yaml`, cambia `replicas: 3` a `replicas: 4` y aplica:
```bash
kubectl apply -f semana-02-deployments/1.ejemplos/01-primer-deployment-replicas.yaml
```
Al terminar, restaura `replicas: 3` en el archivo para no incluir el cambio del laboratorio en una entrega.

> ⬅️ [Laboratorio 1](#lab-01) · ⬆️ [Índice](#indice) · ➡️ [Siguiente: Laboratorio 3](#lab-03)


---

<a id="lab-03"></a>

## 🔄 Laboratorio 3: Rolling Update (Actualización con Cero Caídas)

```mermaid
flowchart TD
    S2_RU["🔄 RollingUpdate\n(maxSurge: 1, maxUnavailable: 0)"] --> S2_V1["📦 ReplicaSet v1 (Baja 3 -> 2 -> 0)"]
    S2_RU --> S2_V2["✨ ReplicaSet v2 (Sube 0 -> 1 -> 3)"]

    style S2_RU fill:#2563eb,color:#fff
    style S2_V1 fill:#d97706,color:#fff
    style S2_V2 fill:#16a34a,color:#fff

    linkStyle 0 stroke:#38BDF8,stroke-width:2.5px
    linkStyle 1 stroke:#10B981,stroke-width:2.5px
```

Aplica el Deployment con estrategia `RollingUpdate`:
```bash
kubectl apply -f semana-02-deployments/1.ejemplos/02-rolling-update-cero-caidas.yaml
```

Verifica que esté corriendo con 4 réplicas:
```bash
kubectl get pods -l app=api-pedidos
```

### Simulando la actualización de versión:
Imagina que construiste la versión `v2.0`. Para actualizar en caliente sin detener el tráfico:
```bash
kubectl set env deployment/api-pedidos-rolling VERSION=v2.0
```
Mira en tiempo real cómo Kubernetes va apagando una taza vieja y encendiendo una nueva:
```bash
kubectl rollout status deployment/api-pedidos-rolling
```

### Consultando el historial de versiones:
```bash
kubectl rollout history deployment/api-pedidos-rolling
```

> ⬅️ [Laboratorio 2](#lab-02) · ⬆️ [Índice](#indice) · ➡️ [Siguiente: Laboratorio 4](#lab-04)


---

<a id="lab-04"></a>

## 🚨 Laboratorio 4: El Botón de Pánico (*Rollback* en 3 Segundos)

¿Qué pasa si la versión nueva tenía un bug y la app empieza a fallar en producción?

Simulemos un error desplegando una imagen que no existe:
```bash
kubectl set image deployment/api-pedidos-rolling api=python:imagen-fantasma-999
```

Revisa el estado:
```bash
kubectl rollout status deployment/api-pedidos-rolling --timeout=30s
```
El comando termina con un error de tiempo de espera porque la imagen no existe. El despliegue queda atascado y `maxUnavailable: 0` conserva los Pods anteriores; continúa con el rollback.

### Ejecuta el Rollback inmediato:
```bash
kubectl rollout undo deployment/api-pedidos-rolling
```
¡Listo! Kubernetes revierte de inmediato a la última revisión estable que funcionaba:
```bash
kubectl rollout status deployment/api-pedidos-rolling
```

> ⬅️ [Laboratorio 3](#lab-03) · ⬆️ [Índice](#indice) · ➡️ [Siguiente: Laboratorio 5](#lab-05)


---

<a id="lab-05"></a>

## 🧹 Laboratorio 5: Estrategia `Recreate` (`03-estrategia-recreate.yaml`)

A diferencia de `RollingUpdate`, la estrategia `Recreate` apaga todos los Pods antiguos **antes** de crear los nuevos (útil para migraciones de base de datos o volúmenes exclusivos `ReadWriteOnce`).

```bash
kubectl apply -f semana-02-deployments/1.ejemplos/03-estrategia-recreate.yaml
kubectl get pods -l app=batch-procesador
```

Prueba actualizar la imagen o el comando y observa en vivo cómo terminan primero las 2 réplicas antes de nacer las nuevas:
```bash
kubectl set image deployment/batch-procesador-recreate worker=busybox:1.36
kubectl get pods -l app=batch-procesador -w
```
Presiona `Ctrl+C` cuando termines de observar.

> ⬅️ [Laboratorio 4](#lab-04) · ⬆️ [Índice](#indice) · ➡️ [Siguiente: Laboratorio 6](#lab-06)


---

<a id="lab-06"></a>

## 🛡️ Laboratorio 6: Estándar de Producción (`04-deployment-con-recursos-y-probes.yaml`)

Este manifiesto (`portal-clientes-prod`) combina **usuario no-root (`10001`)**, `requests`/`limits`, variables de entorno y sondas `livenessProbe` / `readinessProbe`:

```bash
kubectl apply -f semana-02-deployments/1.ejemplos/04-deployment-con-recursos-y-probes.yaml
kubectl get pods -l app=portal-clientes
```

Verifica que el contenedor no corre como `root` y prueba el portal web:
```bash
# Comprobar usuario no privilegiado (uid=10001):
kubectl exec deployment/portal-clientes-prod -- id

# Abrir túnel hacia el puerto 8080 del contenedor unprivileged:
kubectl port-forward deployment/portal-clientes-prod 8080:8080
```
Abre **[http://localhost:8080](http://localhost:8080)** en tu navegador para confirmar que Nginx responde correctamente. Presiona `Ctrl+C` en la terminal del túnel antes de continuar.

> ⬅️ [Laboratorio 5](#lab-05) · ⬆️ [Índice](#indice) · ➡️ [Siguiente: Laboratorio 7](#lab-07)


---

<a id="lab-07"></a>

## 🤖 Laboratorio 7: Barista IA (Inferencia Escalable)

Aplica el Deployment del Barista Virtual de KubeCafé:
```bash
kubectl apply -f semana-02-deployments/1.ejemplos/05-deployment-ia-inferencia.yaml
```

Abre un túnel hacia una de las réplicas y déjalo activo:
```bash
kubectl port-forward deployment/barista-ia 8080:8080
```

En otra terminal, o en el navegador, prueba pedir recomendaciones:
```bash
curl http://localhost:8080/
```
Respuesta esperada:
```json
{
  "modelo": "KubeCafe-Barista-AI-v1",
  "pod": "barista-ia-5f8cb47d9f-x9j2",
  "recomendacion": "Te recomiendo un Expreso doble con granos de origen Huila (tueste medio).",
  "latencia_inferencia_ms": 18.4,
  "timestamp": 1793836800.0
}
```
Presiona `Ctrl+C` en la terminal del túnel cuando termines. Si escalas el Deployment con `kubectl scale deployment barista-ia --replicas=5`, habrá cinco réplicas; el `port-forward` sigue conectado a un solo Pod y no demuestra balanceo entre ellas.

> ⬅️ [Laboratorio 6](#lab-06) · ⬆️ [Índice](#indice) · ➡️ [Limpieza y cierre](#limpieza)


---

<a id="limpieza"></a>

## 🧹 Limpieza del Laboratorio
Cuando termines de practicar, confirma el contexto y namespace con `kubectl config current-context` y `kubectl config view --minify -o 'jsonpath={..namespace}{"\n"}'` (vacío significa `default`). Comprueba que los Deployments de estos manifiestos pertenecen a tu práctica antes de eliminarlos:
```bash
kubectl delete -f semana-02-deployments/1.ejemplos/
```

---

<div align="center">

⬅️ [Semana 02](../README.md) · 🏠 [Inicio](../../README.md) · [Siguiente: Retos Rotos ➡️](../2.reto-roto/README.md)

</div>
