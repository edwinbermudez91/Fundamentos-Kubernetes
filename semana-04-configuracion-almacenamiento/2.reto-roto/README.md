# ![💥 Retos Rotos de la Semana 04: Configuración y Almacenamiento Persistente](../../recursos/titulos/readme-retos-rotos-de-la-semana-04-configuraci-n-aac398766f.svg)

> 🧭 **Navegación:** ⬅️ [Ejemplos](../1.ejemplos/README.md) · ↩️ [Semana 04](../README.md) · 🏠 [Inicio](../../README.md) · [Siguiente: Semana 05 ➡️](../../semana-05-operacion-seguridad/README.md)

¡Bienvenido al laboratorio de diagnóstico de configuración y almacenamiento de la **Semana 04**! Aquí repararás los **5 fallos más comunes** con `ConfigMaps`, `Secrets`, `Volumes` y `PV/PVC`.

Cada reto resuelto te otorga **+10 XP** (hasta **+50 XP** en total) para subir de rango en [`ASISTENTES.md`](../../ASISTENTES.md).

---

## 📑 Índice de Retos Rotos de la Semana 04

| # | Archivo del Reto | Nivel | Error / Síntoma Principal | En ☕ KubeCafé |
| :-: | :--- | :---: | :--- | :--- |
| **01** | [`01-configmap-clave-inexistente.yaml`](./01-configmap-clave-inexistente.yaml) | 🟢 Principiante | `CreateContainerConfigError`: clave inexistente en `configMapKeyRef` | El barista busca un ingrediente que no está en la despensa. |
| **02** | [`02-secret-base64-roto.yaml`](./02-secret-base64-roto.yaml) | 🟡 Intermedio | `CreateContainerConfigError`: `secretKeyRef` apunta a un Secret y clave inexistentes | La caja pide la llave de una bóveda que no existe. |
| **03** | [`03-pvc-pendiente-storageclass.yaml`](./03-pvc-pendiente-storageclass.yaml) | 🟡 Intermedio | `PVC` atascado en `Pending` por `storageClassName` y tamaño incompatible | Piden 50 bodegas VIP cuando solo hay 1 bodega manual de 1Gi. |
| **04** | [`04-volumen-mountpath-roto.yaml`](./04-volumen-mountpath-roto.yaml) | 🟢 Principiante | Rechazo del API Server: `volumeMounts.name` no coincide con `volumes.name` | Conectan la manguera a una tubería con nombre equivocado. |
| **05** | [`05-configmap-volumen-roto.yaml`](./05-configmap-volumen-roto.yaml) | 🟡 Intermedio | `ContainerCreating` infinito: `items[].key` del volumen no existe en el `ConfigMap` | Intentan colgar un cartel que nadie escribió en el tablero. |

---

## 🎯 Instrucciones para Resolver y Entregar

> Las rutas de los comandos de esta guía son relativas a la raíz del repositorio (`Fundamentos-Kubernetes`); ejecútalos desde esa carpeta. Sustituye `NOMBRE_POD` y `NOMBRE_PVC` en los comandos de diagnóstico por los nombres reales de los recursos.

1. **Reproduce e investiga cada fallo en tu clúster:**
   ```bash
   kubectl apply -f semana-04-configuracion-almacenamiento/2.reto-roto/01-configmap-clave-inexistente.yaml
   ```
2. **Usa tus herramientas de diagnóstico:**
   - `kubectl get pods,cm,secrets,pv,pvc`
   - `kubectl describe pod NOMBRE_POD` (revisa `Events` para ver `CreateContainerConfigError`)
   - `kubectl describe pvc NOMBRE_PVC` (revisa por qué queda en `Pending`)
3. **Entrega tus soluciones:** la [guía paso a paso](../../aportes-comunidad/soluciones-retos/README.md) indica qué copiar para la semana 04, cómo corregirlo y verificarlo, y cómo abrir el Pull Request.

---

<div align="center">

⬅️ [Ejemplos](../1.ejemplos/README.md) · ↩️ [Semana 04](../README.md) · 🏠 [Inicio](../../README.md) · [Siguiente: Semana 05 ➡️](../../semana-05-operacion-seguridad/README.md)

</div>
