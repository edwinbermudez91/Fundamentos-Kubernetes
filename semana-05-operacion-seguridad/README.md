# ![🛡️ Semana 05: Salud, Límites, Seguridad y RBAC (Probes, Quotas, SecurityContext, NetworkPolicy, RBAC)](../recursos/titulos/readme-semana-05-salud-l-mites-seguridad-y-rbac-p-ce5db48a95.svg)

> ⬅️ [Anterior: Semana 04](../semana-04-configuracion-almacenamiento/README.md) · 🏠 [Inicio](../README.md) · 🎓 [Certificados](../certificados/README.md) · [Siguiente: Semana 06](../semana-06-helm/README.md) ➡️

> *"En KubeCafé no basta con servir café: necesitamos termómetros en cada máquina (`Probes`), topes de agua y electricidad para que una mesa no apague toda la sucursal (`Limits` y `ResourceQuotas`), baristas trabajando con guantes sin permisos de administrador (`SecurityContext` y `RBAC`), y puertas internas para que solo el personal autorizado entre a la bodega (`NetworkPolicies`)."*

---

## 🧭 Antes de empezar

**Nivel** Avanzado · **Duración estimada** 90–120 min de práctica guiada + tiempo de retos · **Requisito** Pods, Services y namespaces (CNI compatible para `NetworkPolicy`).

### 🗺️ Tu ruta guiada en esta semana (síguela en orden)

| Paso | Qué hacer | Acceso directo |
| :---: | :--- | :--- |
| **1** | **Revisa la presentación (PDF)** y los objetivos de la semana | 📊 [**`5.KubeCafe-Operacion-Salud-y-Seguridad.pdf`**](../recursos/diapositivas/5.KubeCafe-Operacion-Salud-y-Seguridad.pdf) · [🎯 Objetivos](#-objetivos-de-aprendizaje) |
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

| Carpeta | Contenido | Acceso |
| :--- | :--- | :---: |
| **`1.ejemplos/`** | 6 laboratorios guiados paso a paso (`Probes`, `OOMKilled`, `ResourceQuota`, `SecurityContext`, `RBAC`, `NetworkPolicy`) | [🧪 Abrir Ejemplos](./1.ejemplos/README.md) |
| **`2.reto-roto/`** | 4 escenarios reales con errores a diagnosticar (`+40 XP`) | [💥 Abrir Retos Rotos](./2.reto-roto/README.md) |

## Cierre de la semana

### Resultado esperado

Tras aplicar 05a, 05b y 05c, ejecuta `kubectl auth can-i list pods -n default --as=system:serviceaccount:default:barista-readonly` con permiso de suplantación. Espera `yes`. Repite con `delete` en lugar de `list` y espera `no` en un laboratorio aislado.

### Autoevaluación

¿Qué ocurre si falla la sonda de disponibilidad y la de vida sigue respondiendo?

<details>
<summary>Compara tu respuesta</summary>

El Pod deja de estar listo para recibir tráfico normal del Service. Ese fallo por sí solo no reinicia el contenedor.

</details>

### Criterios de aprobación

La semana se completa al validar los **4 retos** (+40 XP en total). Cada reto suma 10 XP. La bitácora opcional (`bitacora.md`, más de 40 caracteres) suma otros 10 XP.

Guarda tus soluciones en `aportes-comunidad/soluciones-retos/TU_USUARIO/semana-05/`. Desde la raíz del repositorio, sustituye `TU_USUARIO` por tu usuario de GitHub y verifica tu entrega antes de abrir el PR.

```bash
./scripts/verificar-reto.sh TU_USUARIO semana-05
```

### Limpieza del laboratorio

Confirma el contexto con `kubectl config current-context`. Retira el RoleBinding de la práctica antes del Role y la ServiceAccount. Elimina solo las políticas y cuotas de tu laboratorio.

---

<div align="center">

⬅️ [**Anterior: Semana 04 — Config & Almacenamiento**](../semana-04-configuracion-almacenamiento/README.md) • 🏠 [Inicio del Workshop](../README.md) • ➡️ [**Siguiente: Semana 06 — Empaquetado con Helm**](../semana-06-helm/README.md)

</div>
