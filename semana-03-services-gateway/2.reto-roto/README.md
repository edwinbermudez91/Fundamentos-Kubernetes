# ![💥 Retos Rotos de la Semana 03: Redes, Services y Gateway API](../../recursos/titulos/readme-retos-rotos-de-la-semana-03-redes-services-392fe934ee.svg)

> 🧭 **Navegación:** ⬅️ [Ejemplos](../1.ejemplos/README.md) · ↩️ [Semana 03](../README.md) · 🏠 [Inicio](../../README.md) · [Siguiente: Semana 04 ➡️](../../semana-04-configuracion-almacenamiento/README.md)

¡Bienvenido al laboratorio de investigación de incidentes de red de la **Semana 03**! Aquí aprenderás a diagnosticar y reparar los **4 fallos de conectividad más comunes** en Kubernetes.

Cada reto resuelto te otorga **+10 XP** (hasta **+40 XP** en total) para subir de rango en [`ASISTENTES.md`](../../ASISTENTES.md).

---

## 📑 Índice de Retos Rotos de la Semana 03

| # | Archivo del Reto | Nivel | Error / Síntoma Principal | En ☕ KubeCafé |
| :-: | :--- | :---: | :--- | :--- |
| **01** | [`01-service-selector-roto.yaml`](./01-service-selector-roto.yaml) | 🟢 Principiante | `Endpoints: <none>` porque el selector del Service no coincide con los Pods | El mesero busca en la mesa equivocada y no encuentra baristas. |
| **02** | [`02-service-targetport-incorrecto.yaml`](./02-service-targetport-incorrecto.yaml) | 🟡 Intermedio | `Connection refused`: el `targetPort` no coincide con el `containerPort` | El mesero toca la puerta trasera (`9090`) en vez de la barra (`80`). |
| **03** | [`03-nodeport-fuera-de-rango.yaml`](./03-nodeport-fuera-de-rango.yaml) | 🟡 Intermedio | Error del API Server al crear `NodePort` fuera de `30000-32767` | Quieren abrir una ventanilla en una dirección que no existe. |
| **04** | [`04-httproute-parentref-roto.yaml`](./04-httproute-parentref-roto.yaml) | 🔴 Ninja | `HTTPRoute` apunta a un `Gateway` inexistente y puerto erróneo | La recepcionista envía clientes a una puerta fantasma. |

---

## 🎯 Instrucciones para Resolver y Entregar

> Las rutas de los comandos de esta guía son relativas a la raíz del repositorio (`Fundamentos-Kubernetes`); ejecútalos desde esa carpeta. Sustituye `NOMBRE_SVC` o `NOMBRE` en los comandos de diagnóstico por el nombre real del recurso.

> **Requisito del reto 04:** el clúster debe tener instaladas las CRD de Gateway API para aceptar el recurso `HTTPRoute`. La [guía de ejemplos de Semana 03](../1.ejemplos/README.md) muestra cómo instalarlas en el Laboratorio 8; también explica cuándo se necesita un controlador para comprobar el enrutamiento.

1. **Reproduce e investiga el error en tu clúster:**
   ```bash
   kubectl apply -f semana-03-services-gateway/2.reto-roto/01-service-selector-roto.yaml
   ```
2. **Usa tus herramientas de diagnóstico de red:**
   - `kubectl get svc,endpoints` (¿Tiene IPs en `ENDPOINTS` o dice `<none>`?)
   - `kubectl get endpointslices -l kubernetes.io/service-name=NOMBRE_SVC` (Inspección moderna de los destinos del Service)
   - `kubectl describe svc NOMBRE_SVC` (Revisa `Selector`, `Port` y `TargetPort`)
   - `kubectl get pods --show-labels` (Compara las etiquetas reales de los Pods)
   - `kubectl describe httproute NOMBRE` (Revisa condiciones `Accepted` y `ResolvedRefs`)
3. **Entrega tus soluciones:** la [guía paso a paso](../../aportes-comunidad/soluciones-retos/README.md) indica qué copiar para la semana 03, cómo corregirlo y verificarlo, y cómo abrir el Pull Request.

---

<div align="center">

⬅️ [Ejemplos](../1.ejemplos/README.md) · ↩️ [Semana 03](../README.md) · 🏠 [Inicio](../../README.md) · [Siguiente: Semana 04 ➡️](../../semana-04-configuracion-almacenamiento/README.md)

</div>
