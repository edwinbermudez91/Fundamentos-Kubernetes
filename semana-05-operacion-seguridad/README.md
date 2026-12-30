# ![🛡️ Semana 05: Salud, Límites, Seguridad y RBAC (Probes, Quotas, SecurityContext, NetworkPolicy, RBAC)](../recursos/titulos/readme-semana-05-salud-l-mites-seguridad-y-rbac-p-ce5db48a95.svg)

> ⬅️ [Anterior: Semana 04](../semana-04-configuracion-almacenamiento/README.md) · 🏠 [Inicio](../README.md) · 🎓 [Certificados](../certificados/README.md) · [Siguiente: Semana 06](../semana-06-helm/README.md) ➡️

> *"En KubeCafé no basta con servir café: necesitamos termómetros en cada máquina (`Probes`), topes de agua y electricidad para que una mesa no apague toda la sucursal (`Limits` y `ResourceQuotas`), baristas trabajando con guantes sin permisos de administrador (`SecurityContext` y `RBAC`), y puertas internas para que solo el personal autorizado entre a la bodega (`NetworkPolicies`)."*

---

## 🧭 Antes de empezar

**Nivel** Avanzado · **Duración estimada** 90–120 min de práctica guiada + tiempo de retos · **Requisito** Pods, Services y namespaces (CNI compatible para `NetworkPolicy`).

### 🗺️ Tu ruta guiada en esta semana (síguela en orden)

| Paso | Qué hacer | Acceso directo |
| :---: | :--- | :--- |
| **1** | **Mira la clase y la presentación (PDF)** | <img src="../recursos/insignias/botones/icon-pdf.svg" height="14" align="absmiddle" alt="PDF" /> [**`5.KubeCafe-Operacion-Salud-y-Seguridad.pdf`**](../recursos/diapositivas/5.KubeCafe-Operacion-Salud-y-Seguridad.pdf) · <img src="../recursos/insignias/botones/icon-youtube.svg" width="14" height="14" align="absmiddle" alt="YouTube" /> [Sesión 11](https://www.youtube.com/watch?v=VeWxXpMb_GU) · <img src="../recursos/insignias/botones/icon-youtube.svg" width="14" height="14" align="absmiddle" alt="YouTube" /> [Sesión 12](https://www.youtube.com/watch?v=ukfP3ru8oZI) |
| **2** | **Prepara dónde practicar** (clúster local o en línea) | 🧪 [Playground iximiuz](https://labs.iximiuz.com/trainings/fundamentos-de-docker-y-kubernetes-2ae16ea8/) *(o verifica tu clúster)* |
| **3** | **Revisa el mapa de temas** (Probes, Límites, RBAC, NetworkPolicy) | [📂 Contenido de la Semana](#-contenido-de-la-semana) |
| **4** | **Ejecuta los laboratorios de salud y seguridad** (`1.ejemplos/`) | [🧪 Abrir `1.ejemplos/`](./1.ejemplos/README.md) |
| **5** | **Resuelve los 4 retos rotos** (`+40 XP`) | [💥 Abrir `2.reto-roto/`](./2.reto-roto/README.md) |
| **6** | **Cierra la semana y avanza** | [📋 Cierre](#cierre-de-la-semana) · [Siguiente: Semana 06 ➡️](../semana-06-helm/README.md) |

<details>
<summary><img src="../recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>📚 Documentación oficial, comunidad y recursos extra</b></summary>

- **Documentación oficial:** [Probes](https://kubernetes.io/es/docs/concepts/workloads/pods/pod-lifecycle/#container-probes) · [Resource Management](https://kubernetes.io/es/docs/concepts/configuration/manage-resources-containers/) · [ResourceQuotas](https://kubernetes.io/es/docs/concepts/policy/resource-quotas/) · [LimitRanges](https://kubernetes.io/es/docs/concepts/policy/limit-range/) · [Security Context](https://kubernetes.io/docs/tasks/configure-pod-container/security-context/) · [RBAC](https://kubernetes.io/es/docs/reference/access-authn-authz/rbac/) · [NetworkPolicies](https://kubernetes.io/es/docs/concepts/services-networking/network-policies/)
- **Comunidad oficial CNCF:** [Únete a Cloud Native Medellín en CNCF Community Groups](https://ocgroups.dev/cncf/group/2majk4r)

</details>

---

## 🎯 Objetivos de Aprendizaje

Al finalizar esta semana serás capaz de:
1. Configurar sondas **`StartupProbe`**, **`ReadinessProbe`** y **`LivenessProbe`** para evitar enviar tráfico a Pods que aún arrancan o están bloqueados.
2. Dimensionar **`requests`** y **`limits`** de CPU/RAM, diagnosticar **`OOMKilled` (`Exit Code 137`)** y aplicar **`ResourceQuota`** + **`LimitRange`** por `Namespace`.
3. Endurecer contenedores con **`securityContext`** (`runAsNonRoot`, `allowPrivilegeEscalation: false`, `capabilities.drop: ["ALL"]`, `readOnlyRootFilesystem`).
4. Aplicar el principio de mínimo privilegio con **`RBAC`** (`ServiceAccount`, `Role`, `RoleBinding`) y validar permisos con `kubectl auth can-i`.
5. Aislar tráfico entre Pods con **`NetworkPolicy` nativa de Kubernetes** (`networking.k8s.io/v1`).
6. Resolver los **4 Retos Rotos** en [`2.reto-roto/`](./2.reto-roto) para sumar **+40 XP**.

---

## 📂 Contenido de la Semana

### 🧪 Ejemplos Prácticos (`1.ejemplos/`)

Ejecuta los 6 laboratorios en orden desde [`1.ejemplos/README.md`](./1.ejemplos/README.md):

| Lab | Archivos YAML | Qué aprenderás | Guía paso a paso |
| :-: | :--- | :--- | :--- |
| **01** | [`01-probes-salud-startup-liveness-readiness.yaml`](./1.ejemplos/01-probes-salud-startup-liveness-readiness.yaml) | `startupProbe`, `readinessProbe` y `livenessProbe` | [Ver paso a paso](./1.ejemplos/README.md#lab-01) |
| **02** | [`02-recursos-limits-oomkilled.yaml`](./1.ejemplos/02-recursos-limits-oomkilled.yaml) | `requests`, `limits` y simulación de `OOMKilled` (`137`) | [Ver paso a paso](./1.ejemplos/README.md#lab-02) |
| **03** | [`03a`](./1.ejemplos/03a-namespace.yaml) · [`03b`](./1.ejemplos/03b-resourcequota.yaml) · [`03c`](./1.ejemplos/03c-limitrange.yaml) · [`03d`](./1.ejemplos/03d-pod-sin-limites.yaml) | `Namespace`, `ResourceQuota` y `LimitRange` | [Ver paso a paso](./1.ejemplos/README.md#lab-03) |
| **04** | [`04-security-context-nonroot.yaml`](./1.ejemplos/04-security-context-nonroot.yaml) | `SecurityContext` no-root, `readOnlyRootFilesystem` y `capabilities` | [Ver paso a paso](./1.ejemplos/README.md#lab-04) |
| **05** | [`05a`](./1.ejemplos/05a-serviceaccount.yaml) · [`05b`](./1.ejemplos/05b-role.yaml) · [`05c`](./1.ejemplos/05c-rolebinding.yaml) | `RBAC` con mínimo privilegio y `kubectl auth can-i` | [Ver paso a paso](./1.ejemplos/README.md#lab-05) |
| **06** | [`06a`](./1.ejemplos/06a-pods-y-servicio.yaml) · [`06b`](./1.ejemplos/06b-netpol-solo-backend.yaml) · [`06c`](./1.ejemplos/06c-netpol-default-deny.yaml) · [`06d`](./1.ejemplos/06d-ns-externo-y-politica.yaml) | Aislamiento de red con `NetworkPolicy` (*Zero Trust*) | [Ver paso a paso](./1.ejemplos/README.md#lab-06) |

## 💥 Retos Rotos de la Semana 05 (`2.reto-roto/` · `+40 XP`)

En [`2.reto-roto/README.md`](./2.reto-roto/README.md) encontrarás las instrucciones completas y **4 incidentes de salud y seguridad** (+10 XP por reto):

| # | Archivo del Reto | Error / Síntoma | Pista rápida | Guía | XP |
| :-: | :--- | :--- | :--- | :-: | :-: |
| **01** | [`01-liveness-probe-ruta-rota.yaml`](./2.reto-roto/01-liveness-probe-ruta-rota.yaml) | Reinicios continuos (`Unhealthy` HTTP 404 en `livenessProbe`). | Corrige el `path` que verifica la sonda HTTP. | [📘 Guía](./2.reto-roto/README.md) | **+10 XP** |
| **02** | [`02-pod-oomkilled-limite-bajo.yaml`](./2.reto-roto/02-pod-oomkilled-limite-bajo.yaml) | Contenedor muere con `OOMKilled` (`Exit Code 137`). | Sube `resources.limits.memory` por encima del consumo real. | [📘 Guía](./2.reto-roto/README.md) | **+10 XP** |
| **03** | [`03-security-context-root-bloqueado.yaml`](./2.reto-roto/03-security-context-root-bloqueado.yaml) | `CreateContainerConfigError` (`runAsNonRoot` con imagen root). | Define un UID no-root válido (`runAsUser: 10001`). | [📘 Guía](./2.reto-roto/README.md) | **+10 XP** |
| **04** | [`04-rbac-permisos-insuficientes.yaml`](./2.reto-roto/04-rbac-permisos-insuficientes.yaml) | El `ServiceAccount` recibe `Forbidden` al listar Pods. | Alinea `Role` (`verbs`/`resources`) y `RoleBinding`. | [📘 Guía](./2.reto-roto/README.md) | **+10 XP** |

> 🚀 **Entrega:** sigue la [guía paso a paso](../aportes-comunidad/soluciones-retos/README.md) para copiar, verificar y enviar los retos de la semana 05.

## Cierre de la semana

### Auto-chequeo rápido

En un laboratorio aislado, con 05a–05c aplicados y permiso para suplantar identidades, comprueba los permisos:

```bash
kubectl auth can-i list pods -n default --as=system:serviceaccount:default:barista-readonly
kubectl auth can-i delete pods -n default --as=system:serviceaccount:default:barista-readonly
```

**Esperado (en orden):** `yes` y `no`.

### Autoevaluación

¿Qué ocurre si falla la sonda de disponibilidad y la de vida sigue respondiendo?

<details>
<summary>Compara tu respuesta</summary>

El Pod deja de estar listo para recibir tráfico normal del Service. Ese fallo por sí solo no reinicia el contenedor.

</details>

### Criterios de aprobación

La semana se completa al validar los **4 retos** (+40 XP en total). Cada reto suma 10 XP. La bitácora opcional (`bitacora.md`, más de 40 caracteres) suma otros 10 XP.

Para copiar y enviar los retos, sigue la [guía paso a paso de entrega](../aportes-comunidad/soluciones-retos/README.md). Desde la raíz del repositorio, sustituye `TU_USUARIO` por tu usuario de GitHub y verifica la semana:

```bash
./scripts/verificar-reto.sh TU_USUARIO semana-05
```

### Limpieza del laboratorio

Confirma el contexto con `kubectl config current-context`. Retira el RoleBinding de la práctica antes del Role y la ServiceAccount. Elimina solo las políticas y cuotas de tu laboratorio.

---

<div align="center">

⬅️ [**Anterior: Semana 04 — Config & Almacenamiento**](../semana-04-configuracion-almacenamiento/README.md) • 🏠 [Inicio del Workshop](../README.md) • ➡️ [**Siguiente: Semana 06 — Empaquetado con Helm**](../semana-06-helm/README.md)

</div>
