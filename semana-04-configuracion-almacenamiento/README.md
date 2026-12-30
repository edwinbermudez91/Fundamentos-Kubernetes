# ![💾 Semana 04: Configuración y Datos Persistentes (ConfigMaps, Secrets, Volumes y PV/PVC)](../recursos/titulos/readme-semana-04-configuraci-n-y-datos-persistent-79ebfaedeb.svg)

> ⬅️ [Anterior: Semana 03](../semana-03-services-gateway/README.md) · 🏠 [Inicio](../README.md) · 🎓 [Certificados](../certificados/README.md) · [Siguiente: Semana 05](../semana-05-operacion-seguridad/README.md) ➡️

> *"En KubeCafé, la receta y los precios del menú (`ConfigMap`) no vienen impresos dentro de la cafetera; y las llaves de la caja fuerte (`Secret`) jamás se dejan a la vista. Además, cuando cerramos el turno y cambiamos de cafetera (se reinicia un Pod), las ventas del día deben guardarse en una **Bodega Externa (`PersistentVolume`)** para no perder ningún dato."*

---

## 🧭 Antes de empezar

**Nivel** Intermedio · **Duración estimada** 90–120 min de práctica guiada + tiempo de retos · **Requisito** Pods, variables de entorno y volúmenes. Los Labs 07–08 usan almacenamiento dinámico; comprueba `kubectl get storageclass` y sigue la guía si tu clúster no trae uno.

### 🗺️ Tu ruta guiada en esta semana (síguela en orden)

| Paso | Qué hacer | Acceso directo |
| :---: | :--- | :--- |
| **1** | **Mira la clase y la presentación (PDF)** | <img src="../recursos/insignias/botones/icon-pdf.svg" height="14" align="absmiddle" alt="PDF" /> [**`4.KubeCafe-Configuracion-y-Almacenamiento.pdf`**](../recursos/diapositivas/4.KubeCafe-Configuracion-y-Almacenamiento.pdf) · <img src="../recursos/insignias/botones/icon-youtube.svg" width="14" height="14" align="absmiddle" alt="YouTube" /> [Sesión 9](https://www.youtube.com/watch?v=S1ufWJc2VR4) · <img src="../recursos/insignias/botones/icon-youtube.svg" width="14" height="14" align="absmiddle" alt="YouTube" /> [Sesión 10](https://www.youtube.com/watch?v=9TgZ5Xd8EA0) |
| **2** | **Prepara dónde practicar** (clúster local o en línea) | 🧪 [Playground iximiuz](https://labs.iximiuz.com/trainings/fundamentos-de-docker-y-kubernetes-2ae16ea8/) *(o verifica `kubectl get storageclass`)* |
| **3** | **Entiende ConfigMaps, Secrets, PV/PVC y StatefulSets** | [☕ Analogía KubeCafé](#-la-analogía-de-kubecafé-especias-caja-fuerte-y-bodega) |
| **4** | **Ejecuta los laboratorios de configuración y persistencia** (`1.ejemplos/`) | [🧪 Abrir `1.ejemplos/`](./1.ejemplos/README.md) |
| **5** | **Resuelve los 5 retos rotos** (`+50 XP`) | [💥 Abrir `2.reto-roto/`](./2.reto-roto/README.md) |
| **6** | **Cierra la semana y avanza** | [📋 Cierre](#cierre-de-la-semana) · [Siguiente: Semana 05 ➡️](../semana-05-operacion-seguridad/README.md) |

<details>
<summary><img src="../recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>📚 Documentación oficial, comunidad y recursos extra</b></summary>

- **Documentación oficial:** [ConfigMaps](https://kubernetes.io/es/docs/concepts/configuration/configmap/) · [Secrets](https://kubernetes.io/es/docs/concepts/configuration/secret/) · [Volumes](https://kubernetes.io/es/docs/concepts/storage/volumes/) · [Persistent Volumes (PV/PVC)](https://kubernetes.io/es/docs/concepts/storage/persistent-volumes/) · [StorageClasses](https://kubernetes.io/es/docs/concepts/storage/storage-classes/) · [Rancher `local-path-provisioner`](https://github.com/rancher/local-path-provisioner) · [StatefulSets](https://kubernetes.io/es/docs/concepts/workloads/controllers/statefulset/) · [Headless Services](https://kubernetes.io/es/docs/concepts/services-networking/service/#headless-services)
- **Comunidad oficial CNCF:** [Únete a Cloud Native Medellín en CNCF Community Groups](https://ocgroups.dev/cncf/group/2majk4r)

</details>

---

## 🎯 Objetivos de Aprendizaje

Al finalizar esta semana serás capaz de:
1. **Desacoplar la configuración del código** usando **`ConfigMaps`** (inyectados como variables de entorno o montados como archivos en volúmenes).
2. **Proteger credenciales sensibles** (contraseñas, tokens, API keys) con **`Secrets`** (`Opaque` / `stringData` / Base64).
3. **Diferenciar almacenamiento efímero vs. persistente:** `emptyDir` (vive lo que dura el Pod), `hostPath` (vive en el nodo) y **`PersistentVolume` (`PV`) + `PersistentVolumeClaim` (`PVC`)** (independiente del Pod).
4. **Entender el aprovisionamiento estático vs. dinámico** mediante **`StorageClass`** y comprobar que los datos sobreviven al reinicio o reemplazo de un Pod.
5. **Desplegar bases de datos con identidad estable (`StatefulSet` + `Headless Service`)** como MySQL (`mysql-0`, `volumeClaimTemplates`) conectadas a Backend y Frontend.
6. **Diagnosticar y resolver los 5 retos rotos** (`CreateContainerConfigError`, `Pending` PVC, `volumeMounts`, `MountVolume.SetUp failed`) para ganar **+50 XP**.

---

## ☕ La Analogía de KubeCafé: Especias, Caja Fuerte y Bodega

```mermaid
flowchart TD
    CM["🧂 ConfigMap\n(kubecafe-config)\nMenú, precios y moneda"] -->|"envFrom / archivo"| POD["☕ Pod Barista\n(Contenedor)"]
    SEC["🔐 Secret\n(kubecafe-receta-secreta)\nClaves y tokens"] -->|"secretKeyRef / readOnly"| POD
    POD -->|"volumeMounts: /datos"| PVC["📄 PersistentVolumeClaim\n(Contrato de espacio)"]
    PVC -->|"Bind"| PV["🏢 PersistentVolume\n(Bodega persistente)"]
    SC["⚙️ StorageClass"] -.->|"Aprovisionamiento dinámico"| PV

    style CM fill:#0284c7,color:#fff
    style SEC fill:#dc2626,color:#fff
    style POD fill:#16a34a,color:#fff
    style PVC fill:#7c3aed,color:#fff
    style PV fill:#2563eb,color:#fff
    style SC fill:#475569,color:#fff

    linkStyle 0 stroke:#38BDF8,stroke-width:2.5px
    linkStyle 1 stroke:#10B981,stroke-width:2.5px
    linkStyle 2 stroke:#10B981,stroke-width:2.5px
    linkStyle 3 stroke:#F59E0B,stroke-width:2.5px
    linkStyle 4 stroke:#F97316,stroke-width:2.5px
```

- **`ConfigMap`:** El tablero de precios y configuración no sensible. Puedes cambiar el menú sin reconstruir la imagen Docker.
- **`Secret`:** La clave de la caja fuerte o contraseña de base de datos. Se almacena codificada y se monta en memoria (`tmpfs`) o como variables protegidas.
- **`emptyDir`:** Una bandeja desechable sobre la barra. Si el Pod se borra, el contenido desaparece.
- **`PersistentVolume` (`PV`) y `PersistentVolumeClaim` (`PVC`):** El `PV` es la bodega física del local; el `PVC` es el contrato/ticket que pide espacio (`500Mi`, `1Gi`) para que tus Pods guarden datos de forma permanente.

---

## 🧪 Ejemplos Prácticos (`1.ejemplos/`)

Ejecuta los 8 laboratorios en orden. Guía detallada y comandos completos en [`1.ejemplos/README.md`](./1.ejemplos/README.md):

| # | Archivo YAML | Qué aprenderás | Guía paso a paso |
| :-: | :--- | :--- | :--- |
| **01** | [`01-configmap-variables-entorno.yaml`](./1.ejemplos/01-configmap-variables-entorno.yaml) | `ConfigMap` → `envFrom` en Pod | [Ver paso a paso](./1.ejemplos/README.md#lab-01) |
| **02** | [`02-configmap-volumen-archivo.yaml`](./1.ejemplos/02-configmap-volumen-archivo.yaml) | `ConfigMap` montado como archivo HTML en Nginx | [Ver paso a paso](./1.ejemplos/README.md#lab-02) |
| **03** | [`03-secret-credenciales.yaml`](./1.ejemplos/03-secret-credenciales.yaml) | `Secret` `Opaque` → `env` y volumen `readOnly` | [Ver paso a paso](./1.ejemplos/README.md#lab-03) |
| **04** | [`04-volumen-emptydir-vs-hostpath.yaml`](./1.ejemplos/04-volumen-emptydir-vs-hostpath.yaml) | Comparación `emptyDir` vs `hostPath` | [Ver paso a paso](./1.ejemplos/README.md#lab-04) |
| **05** | [`05-pv-pvc-paso-a-paso.yaml`](./1.ejemplos/05-pv-pvc-paso-a-paso.yaml) | `PV` (`Available`) → `PVC` (`Bound`) → persistencia | [Ver paso a paso](./1.ejemplos/README.md#lab-05) |
| **06** | [`06-pv-pvc-almacenamiento-persistente.yaml`](./1.ejemplos/06-pv-pvc-almacenamiento-persistente.yaml) | `PV` + `PVC` manual + Pod | [Ver paso a paso](./1.ejemplos/README.md#lab-06) |
| **07** | [`07-storageclass-dinamico-stateful.yaml`](./1.ejemplos/07-storageclass-dinamico-stateful.yaml) | `PVC` dinámico (`StorageClass`) + Deployment | [Ver paso a paso](./1.ejemplos/README.md#lab-07) |
| **08** | [`08-statefulset-mysql-headless-app.yaml`](./1.ejemplos/08-statefulset-mysql-headless-app.yaml) | `StatefulSet` MySQL + `Headless Service` + App | [Ver paso a paso](./1.ejemplos/README.md#lab-08) |

---

## 💥 Retos Rotos de la Semana 04 (`2.reto-roto/` · `+50 XP`)

En [`2.reto-roto/README.md`](./2.reto-roto/README.md) encontrarás las instrucciones completas y **5 incidentes de configuración y persistencia** (+10 XP por reto):

| # | Archivo del Reto | Error a resolver | Pista rápida | Guía | XP |
| :-: | :--- | :--- | :--- | :-: | :-: |
| **01** | [`01-configmap-clave-inexistente.yaml`](./2.reto-roto/01-configmap-clave-inexistente.yaml) | `CreateContainerConfigError` (key faltante) | Compara la clave en `configMapKeyRef` con `data:`. | [📘 Guía](./2.reto-roto/README.md) | **+10 XP** |
| **02** | [`02-secret-base64-roto.yaml`](./2.reto-roto/02-secret-base64-roto.yaml) | `secretKeyRef` a Secret/clave inexistente | Revisa `name` y `key` del `Secret` referenciado. | [📘 Guía](./2.reto-roto/README.md) | **+10 XP** |
| **03** | [`03-pvc-pendiente-storageclass.yaml`](./2.reto-roto/03-pvc-pendiente-storageclass.yaml) | PVC en `Pending` (`StorageClass` y tamaño) | Comprueba `kubectl get storageclass` y el tamaño pedido. | [📘 Guía](./2.reto-roto/README.md) | **+10 XP** |
| **04** | [`04-volumen-mountpath-roto.yaml`](./2.reto-roto/04-volumen-mountpath-roto.yaml) | `volumeMounts.name` != `volumes.name` | Ambos nombres deben ser idénticos. | [📘 Guía](./2.reto-roto/README.md) | **+10 XP** |
| **05** | [`05-configmap-volumen-roto.yaml`](./2.reto-roto/05-configmap-volumen-roto.yaml) | `MountVolume.SetUp failed` (`items.key`) | Verifica que `items[].key` exista en el `ConfigMap`. | [📘 Guía](./2.reto-roto/README.md) | **+10 XP** |

> 🚀 **Entrega:** sigue la [guía paso a paso](../aportes-comunidad/soluciones-retos/README.md) para copiar, verificar y enviar los retos de la semana 04.
> 📝 **Bitácora opcional (+10 XP):** [Formulario de Bitácora Semanal](https://github.com/edwinbermudez91/Fundamentos-Kubernetes/issues/new?template=bitacora-semanal.yml) eligiendo `semana-04`.

## Cierre de la semana

### Auto-chequeo rápido

Antes de limpiar los laboratorios, comprueba la variable del [ejemplo 01](./1.ejemplos/README.md#lab-01) y, si hiciste el [laboratorio de persistencia](./1.ejemplos/README.md#lab-05), lee el archivo desde el segundo Pod. Si ya limpiaste, vuelve a seguir el laboratorio correspondiente:

```bash
kubectl exec barista-config-env -- printenv MONEDA
kubectl exec recetario-web -- wget -qO- http://localhost
```

**Esperado:** el primer comando devuelve `COP`; el segundo muestra la receta guardada por el Pod anterior.

### Autoevaluación

¿Un cambio de MONEDA en el ConfigMap actualiza el entorno del proceso en ejecución?

<details>
<summary>Compara tu respuesta</summary>

Las variables se toman al iniciar el contenedor. Recrea el Pod y vuelve a consultar MONEDA para comparar.

</details>

### Criterios de aprobación

La semana se completa al validar los **5 retos** (+50 XP en total). Cada reto suma 10 XP. La bitácora opcional (`bitacora.md`, más de 40 caracteres) suma otros 10 XP.

Para copiar y enviar los retos, sigue la [guía paso a paso de entrega](../aportes-comunidad/soluciones-retos/README.md). Desde la raíz del repositorio, sustituye `TU_USUARIO` por tu usuario de GitHub y verifica la semana:

```bash
./scripts/verificar-reto.sh TU_USUARIO semana-04
```

### Limpieza del laboratorio

Confirma el contexto con `kubectl config current-context`. Retira los consumidores antes de sus ConfigMaps y Secrets. Revisa la política de recuperación del PV y guarda tus datos antes de eliminar un PVC.

---

<div align="center">

⬅️ [**Anterior: Semana 03 — Services & Gateway API**](../semana-03-services-gateway/README.md) • 🏠 [Inicio del Workshop](../README.md) • ➡️ [**Siguiente: Semana 05 — Salud & Seguridad**](../semana-05-operacion-seguridad/README.md)

</div>
