# ![🎓 Proyecto Final: KubeCafé Express — Abre tu sucursal y consigue la insignia Arquitecto K8s 🥇](../recursos/titulos/readme-proyecto-final-kubecaf-express-abre-tu-suc-25206b723b.svg)

> ⬅️ [Anterior: Semana 06](../semana-06-helm/README.md) · 🏠 [Inicio](../README.md) · 🎓 [Certificados](../certificados/README.md)

<p align="center">
  <img src="../recursos/insignias/proyecto-final.svg" width="180" alt="Insignia Proyecto Final: KubeCafé Express — Arquitecto K8s" />
</p>

¡Felicidades por llegar al **Proyecto Final** del workshop **Fundamentos de Kubernetes (7 Semanas)**! 🚀  

> 🎯 **Objetivo único:** Desplegar **tu propia sucursal de KubeCafé Express** de principio a fin (Docker → Harbor → Helm → Resiliencia/Seguridad → GitOps con Argo CD) y enviar tu PR validado para acreditar **+250 XP** y la insignia **Arquitecto K8s**.

<a id="ruta-misiones"></a>

## 🗺️ Tu ruta del Proyecto Final (síguela en orden)

| Paso | Misión | Qué lograrás | Acceso directo |
| :-: | :--- | :--- | :-: |
| **0** | **Elige tu clúster** | **Opción A** (Kind local) **o** **Opción B** (iximiuz online) | [Ir a Misión 0](#mision-0) |
| **1** | **Tu sucursal** (`+10 XP`) | Genera `mi-sucursal.yaml` y `argocd-application.yaml` | [Ir a Misión 1](#mision-1) |
| **2** | **Contenedores** (`+25 XP`) | Construye las 3 imágenes (`UID 10001`) y prueba con Compose | [Ir a Misión 2](#mision-2) |
| **3** | **Harbor y Helm** (`+40 XP`) | Publica en Harbor, despliega con Helm y pasa `helm test` | [Ir a Misión 3](#mision-3) |
| **4** | **Pruebas de fuego** (`+55 XP`) | Escalado, caos en PostgreSQL, `NetworkPolicy` y `PSS restricted` | [Ir a Misión 4](#mision-4) |
| **5** | **GitOps con Argo CD** (`+60 XP`) | Sincroniza desde tu Fork con `Auto-Sync` y `Self-Heal` | [Ir a Misión 5](#mision-5) |
| **★** | **Bonus Observabilidad** (`+100 XP` opc.) | Prometheus + Grafana (`ServiceMonitor`) | [Ir a Bonus](#bonus-obs) |
| **6** | **Entrega final** (`+60 XP`) | Bitácora, 2 capturas, validador y Pull Request | [Ir a Misión 6](#mision-6) |
| **?** | **¿Algo falló?** | Soluciones rápidas a errores comunes | [Troubleshooting](#troubleshooting) |

---

## 🏗️ Arquitectura Completa — Qué Vas a Construir

Antes de ejecutar comandos, entiende el **mapa completo de componentes** que vas a construir e integrar en Kubernetes con estándares de producción (`Zero Trust`, `Pod Security: restricted`, `StatefulSet` y `GitOps`):

<p align="center">
  <img src="./img/arquitectura-kubecafe-express.png" width="900" alt="Arquitectura Cloud Native y GitOps de KubeCafé Express" />
</p>

<details>
<summary><img src="../recursos/insignias/botones/pill-desplegar.svg" height="22" align="absmiddle" alt="Desplegar" /> &nbsp;<b>🗺️ Ver diagrama interactivo detallado (Mermaid)</b></summary>

```mermaid
flowchart TB
    subgraph EXT["🌐 Exterior, Máquina Pivote & GitOps (Fuente de Verdad)"]
        direction LR
        USER["👤 Cliente / Navegador\nNodePort :30080 o Gateway API"]
        DEV["💻 Máquina Local / Pivote\ndocker build & push -> :30002"]
        FORK["🐙 Tu Fork en GitHub\nChart Helm + mi-sucursal.yaml"]
        CI["🛡️ GitHub Actions CI\nhelm lint + Pruebas de Seguridad"]
        FORK -.->|"PR / Push"| CI
    end

    subgraph HARBOR_NS["🐳 Namespace: harbor"]
        HARBOR["🐳 Harbor Registry (Helm)\nDNS interno: harbor.local:30002\nWeb UI: NodePort :30002 · Trivy · PVCs"]
    end

    subgraph ARGO_NS["📦 Namespace: argocd"]
        ARGO["🔄 Argo CD (AppProject aislado)\nMulti-Source · Auto-Sync · Self-Heal"]
    end

    FORK -->|"GitOps Sync"| ARGO

    subgraph K8S["☸️ Namespace: kubecafe-express · Pod Security: restricted · ResourceQuota + LimitRange · NetPol: default-deny-all"]
        direction TB

        subgraph GOV["🔐 Identidad, Configuración y Observabilidad"]
            direction LR
            SA["🪪 ServiceAccount: kubecafe-app-sa\nautomountServiceAccountToken: false"]
            CM["📄 ConfigMap\nPerfil, Ciudad, Bebida, DB Host"]
            SEC["🔑 Secret\nAPI_KEY · INTERNAL_API_KEY · DB_PASSWORD"]
            TEST["🧪 Helm Test Pod (kubecafe-test)\nUID 10001 · RO RootFS"]
            OBS["📊 Prometheus + Grafana (Namespace: monitoring)\nServiceMonitor · Scrape /metrics :30090 / :30300 (Bonus)"]
        end

        subgraph APP["⚙️ Capa de Aplicación (UID 10001 · RO RootFS · Drop ALL · Seccomp RuntimeDefault)"]
            direction LR
            FE["🖥️ Mostrador (Deployment · 2 réplicas · PDB)\nNginx Alpine · :8080\nHeaders OWASP · Inyecta X-API-Key\nBloquea /api/internal/ con 403"]
            API["🧾 Caja (Deployment · 2 réplicas · PDB)\nPython ThreadingHTTPServer · :8000\ninitContainer wait-for-db\n/health · /ready · /metrics"]
            WORKER["👨‍🍳 Barista (Deployment · 1 réplica · HPA opcional)\nPython Worker · Sin puertos\nFOR UPDATE SKIP LOCKED\nAuth: INTERNAL_API_KEY"]
        end

        subgraph DATA["🗄️ Capa de Datos Persistente"]
            direction LR
            DB["🐘 Bodega DB (StatefulSet · Headless Svc)\nPostgreSQL Alpine · :5432\nUID 999 · RO RootFS + emptyDir /tmp y /var/run"]
            VCT[("💾 volumeClaimTemplates\nPVC -> StorageClass Dinámico -> PV")]
        end

        INTRUSO["🚫 Pod Intruso / Pod Privilegiado"]
    end

    ARGO -->|"Aprovisiona y reconcilia"| K8S
    USER -->|"HTTP :30080 -> :8080"| FE
    FE -->|"TCP :8000 + API_KEY\nNetPol Permitido"| API
    WORKER -->|"TCP :8000 + INTERNAL_API_KEY\nNetPol Permitido"| API
    API -->|"TCP :5432 (Único autorizado)\nNetPol Permitido"| DB
    DB --> VCT

    CM -.->|"envFrom"| API
    CM -.->|"envFrom"| WORKER
    SEC -.->|"API_KEY"| FE
    SEC -.->|"envFrom"| API
    SEC -.->|"envFrom"| WORKER
    SEC -.->|"envFrom"| DB
    TEST -.->|"Verifica :8000 y :8080"| API
    TEST -.->|"Verifica /api/inspection"| FE
    OBS -.->|"GET /metrics"| API
    INTRUSO -.->|"❌ Timeout :5432 (NetPol)\n❌ Forbidden (PSS restricted)"| DB
    DEV -->|"docker push (harbor.local:30002)"| HARBOR
    HARBOR -.->|"containerd pull (hosts.toml)"| APP

    style EXT fill:#0f172a,stroke:#334155,color:#f8fafc
    style HARBOR_NS fill:#082f49,stroke:#0284c7,color:#f0f9ff
    style ARGO_NS fill:#431407,stroke:#ea580c,color:#fff7ed
    style K8S fill:#f8fafc,stroke:#334155,color:#0f172a
    style GOV fill:#eff6ff,stroke:#3b82f6,color:#1e3a8a
    style APP fill:#f5f3ff,stroke:#7c3aed,color:#2e1065
    style DATA fill:#ecfdf5,stroke:#059669,color:#064e3b
    style SA fill:#1e40af,stroke:#1d4ed8,color:#fff
    style CM fill:#0f766e,stroke:#0d9488,color:#fff
    style SEC fill:#b45309,stroke:#d97706,color:#fff
    style TEST fill:#047857,stroke:#059669,color:#fff
    style OBS fill:#4338ca,stroke:#4f46e5,color:#fff
    style USER fill:#1e293b,color:#fff
    style DEV fill:#1e293b,color:#fff
    style FORK fill:#1e293b,color:#fff
    style CI fill:#0369a1,color:#fff
    style HARBOR fill:#0369a1,color:#fff
    style ARGO fill:#ea580c,color:#fff
    style FE fill:#0284c7,color:#fff
    style API fill:#7c3aed,color:#fff
    style WORKER fill:#d97706,color:#fff
    style DB fill:#0f766e,color:#fff
    style VCT fill:#16a34a,color:#fff
    style INTRUSO fill:#dc2626,color:#fff

    linkStyle default stroke:#16a34a,stroke-width:2.5px
    linkStyle 17 stroke:#dc2626,stroke-width:2.5px
```

</details>

### 🧩 Desglose por Componente (Responsabilidad, Seguridad y Objetos K8s)

Las etiquetas de la tabla corresponden a las imágenes base. Consulta el digest SHA-256 exacto en los Dockerfiles de [Mostrador](./app/mostrador/Dockerfile), [Caja](./app/caja/Dockerfile) y [Barista](./app/barista/Dockerfile). Para PostgreSQL, consulta [Compose](./docker-compose.yml) y los [valores de Helm](./chart/kubecafe-express/values.yaml).

| Capa | Componente | Objeto K8s | Imagen base | Puerto / Red | Seguridad clave |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Edge** | **🖥️ Mostrador** | `Deployment` (2) · `NodePort` · `PDB` | `nginx:1.31-alpine` | `:30080` → `caja:8000` | `UID 10001`, RO FS, headers OWASP, bloquea `/api/internal/` (`403`). |
| **API** | **🧾 Caja** | `Deployment` (2) · `ClusterIP` · `PDB` | `python:3.15-alpine` | `:8000` → `bodega-db:5432` | `UID 10001`, RO FS, `initContainer`, 3 probes, `API_KEY` + SQL param. |
| **Worker** | **👨‍🍳 Barista** | `Deployment` (1) · `HPA` (1–4 réplicas) | `python:3.15-alpine` | Consume `caja:8000` | `UID 10001`, RO FS, `INTERNAL_API_KEY`, `SKIP LOCKED`. |
| **Datos** | **🐘 Bodega DB** | `StatefulSet` · `Headless` · `PVC` | `postgres:16-alpine` | `:5432` (solo `caja`) | `UID 999`, RO FS + `emptyDir`, `StorageClass` dinámico. |
| **Red** | **🧱 NetworkPolicies** | 7 `NetworkPolicy` (Cilium) | Nativo K8s | `default-deny-all` | Solo tráfico mínimo por `app` y DNS `:53`. |
| **Gobierno** | **🔐 Identidad** | `SA`, `Quota`, `LimitRange`, `PSS` | Nativo K8s | Namespace `kubecafe-express` | `PSS: restricted`, sin token SA, límites CPU/RAM. |
| **Registry** | **🐳 Harbor** | `Helm` · `PVCs` · `NodePort` | Harbor + Trivy | `harbor.local:30002` | Proyecto público `kubecafe`, escaneo Trivy, persistente. |
| **Métricas** | **📊 Observabilidad** | `kube-prometheus-stack` | Prom + Grafana | `:30090` / `:30300` | `ServiceMonitor` scrape `/metrics` cada `15s`. |
| **GitOps** | **🐙 Argo CD** | `AppProject` · `Application` | Argo CD + Helm | Fork → clúster | `Auto-Sync`, `Self-Heal`, `prune`, `helm test` + CI. |

---

## 🎓 Arquitecto K8s · Rúbrica del proyecto final (+250 XP)

La insignia **Arquitecto K8s** aparece al acreditar el proyecto en tu [ficha de certificado](../certificados/README.md), sin exigir 1.000 XP. Para emitir el certificado necesitas completar los 32 retos semanales y recibir autorización. El **sello Capitán K8s** de la aplicación documenta la inspección técnica. El rango Capitán del portafolio se obtiene con los 32 retos.

Las estrellas indican la dificultad de cada misión. El evaluador acredita **250 XP en una sola entrega aprobada**. Los pesos de las misiones incluyen 200 XP de trabajo técnico y 50 XP de la bitácora obligatoria.

| Misión | Qué demostrar | Dificultad | Peso |
| :--- | :--- | :---: | :---: |
| **[1 · ☕ Sucursal](#mision-1)** | Genera `mi-sucursal.yaml` y `argocd-application.yaml` con tu perfil. | ⭐ | **`10 XP`** |
| **[2 · 🐳 Contenedores](#mision-2)** | Prueba las 3 imágenes con Compose y `UID 10001` (Caja multietapa). | ⭐⭐ | **`25 XP`** |
| **[3 · ⚓ Harbor y Helm](#mision-3)** | Publica en Harbor, despliega con storage dinámico y pasa `helm lint` / `test`. | ⭐⭐⭐ | **`40 XP`** |
| **[4 · 🛡️ Resiliencia](#mision-4)** | Escala Barista (`1 → 3`), recupera PostgreSQL y valida el bloqueo `:5432`. | ⭐⭐⭐⭐ | **`55 XP`** |
| **[5 · 🐙 GitOps](#mision-5)** | Demuestra `Auto-Sync` y `Self-Heal` de Argo CD desde tu Fork. | ⭐⭐⭐⭐⭐ | **`60 XP`** |
| **[6 · 🎓 Entrega](#mision-6)** | Bitácora (`50 XP`) + 2 capturas + validador + Pull Request (`10 XP`). | ⭐⭐⭐⭐ | **`60 XP`** |
| **Total acreditado** | **200 XP** trabajo técnico + **50 XP** bitácora obligatoria | 🏆 | **`250 XP`** |

<a id="bonus-comunidad"></a>

### 🚀 Ruta Bonus a los `1.000 XP` (Rango Máximo: 🏆 Almirante K8s)
El registro y los 32 retos suman **330 XP**. Con el proyecto aprobado llegas a **580 XP**. Si también completas las siete bitácoras semanales, alcanzas **650 XP**. Los siguientes bonus permiten llegar a **1.000 XP**. El bonus de producción se suma una sola vez aunque acredites varias funciones.

| Bonus | Qué entregar | Puntos |
| :--- | :--- | :---: |
| **Bonus Producción** | Activar `hpa.enabled: true`, **`monitoring.serviceMonitor.enabled: true`** ([guía Prometheus + Grafana](./observability/install-monitoring.md)) o `gateway.enabled: true` en `mi-sucursal.yaml` + [captura específica](#capturas-del-bonus) | **+100 XP** |
| **Video Demo Completo** | Grabar un video mostrando todo tu proyecto KubeCafé Express funcionando (Kind + Helm + Argo CD) y poner la URL en `comunidad-bonus.json` (`video_demo_url`) | **+100 XP** |
| **Publicación en Redes** | Compartir tu logro en LinkedIn/X/Instagram con `#CloudNativeMedellin` y poner la URL en `comunidad-bonus.json` (`social_post_url`) | **+50 XP** |
| **Peer Review / Ayuda** | Revisar un PR o ayudar en un Issue del repo y registrar la URL en `comunidad-bonus.json` (`peer_review_url`) | **+50 XP** |
| **Contribución PR** | Abrir un PR de mejora al workshop (guía, fix, test o lab) y registrar la URL en `comunidad-bonus.json` (`contribucion_pr_url`) | **+50 XP** |

#### Verificación de los bonus de comunidad

El formulario y el ranking muestran tres estados. Solo **verificado** suma puntos.
**Pendiente** indica que falta revisión y **corregir** indica que debes revisar la evidencia.
Si cambias el enlace se vuelve a evaluar. Una publicación no puntúa dos veces.

- Para una contribución enlaza tu PR en este repositorio. Debe cambiar algún archivo fuera de las entregas de estudiantes.
- Para ayuda entre pares enlaza un PR o issue de otra persona donde hayas comentado o enviado una revisión. Incluye una explicación que ayude a resolver el problema.
- Para videos y redes usa el enlace HTTPS directo y público. El equipo comprueba autoría, contenido y, en redes, el hashtag antes de acreditar los puntos.
- Si tu aporte figura como **pendiente**, espera a que se actualice el ranking. Si aparece **corregir**, revisa los requisitos y vuelve a enviar el enlace.

---

## 🧭 Las 6 Misiones Paso a Paso (Guía Detallada)

> [!CAUTION]
> **¡ATENCIÓN — REEMPLAZA `TU-USUARIO-GITHUB` POR TU USUARIO REAL DE GITHUB!**  
> En todos los comandos de esta guía donde veas **`TU-USUARIO-GITHUB`**, debes cambiarlo por tu usuario exacto de GitHub (por ejemplo `ing-ehbc` o `criguex`). Si lo copias literal, comandos como `git add`, `helm` o `kubectl apply` fallarán con `No such file or directory`.

<a id="mision-0"></a>

<img src="../recursos/titulos/pf-mision-0.svg?v=2" width="100%" alt="Misión 0: Prerrequisitos y Elección de Clúster" />

> [!IMPORTANT]
> **Elige UNA sola opción** para todo el Proyecto Final:

| Opción | Dónde corre | Ideal si… |
| :-: | :--- | :--- |
| **🅰️ Opción A · Local** | Tu computador (**Kind + Cilium**) | Ya tienes Docker, Kind y `kubectl` funcionando |
| **🅱️ Opción B · Online** | **iximiuz Labs** (Multi-nodo + Cilium) | No quieres instalar nada y prefieres navegador |

> [!TIP]
> ### 🅰️ Opción A — Clúster Local (Kind + Cilium)
> Usa tu clúster local de `semana-01-arquitectura/0.prepara-tu-laboratorio`. Crea primero tu Fork en GitHub; clónalo con `git clone https://github.com/TU-USUARIO-GITHUB/Fundamentos-Kubernetes.git` si todavía no lo tienes y abre una terminal en la raíz del clon:

```bash
# 1. Verifica versiones de herramientas
docker --version
kind --version
kubectl version --client
helm version
python3 --version
git --version

# 2. Verifica tu clúster Kind, nodos Ready y StorageClass por defecto
kind get clusters
kubectl get nodes -o wide
kubectl get sc

# 3. Confirma que Cilium está corriendo (necesario para NetworkPolicy en Misión 4)
kubectl get pods -n kube-system -l k8s-app=cilium
```

> 💡 **¿Qué debes ver?** Al menos 1 nodo en estado `Ready`, un `StorageClass` marcado como `(default)` (en Kind suele ser `standard`) y los pods de `cilium` en `Running`.

> [!TIP]
> ### 🅱️ Opción B — Clúster Online en iximiuz Labs (Multi-Nodo + Cilium)
> Usa el playground oficial [**Kubernetes Cluster Playground en iximiuz Labs**](https://labs.iximiuz.com/playgrounds/kubernetes-cluster) — **no necesitas instalar Kubernetes en tu equipo**:

<p align="center">
  <img src="./img/iximiuz-k8s-playground.jpg" width="760" alt="Configuración de Kubernetes Cluster Playground en iximiuz Labs con Cilium y containerd" />
</p>

1. En el panel izquierdo del Playground selecciona exactamente:
   - **Networking plugin:** `cilium` *(imprescindible para que funcione la `NetworkPolicy` Zero Trust de Misión 4)*
   - **Container runtime:** `containerd`
   - Haz clic en **`START PLAYGROUND`** *(te crea 4 VMs: `dev-machine` como máquina pivote, `cplane-01`, `node-01` y `node-02`)*.
   *(En la **Misión 3** instalaremos **Harbor Registry vía Helm** dentro del clúster para que los nodos descarguen tus imágenes sin depender de la máquina pivote).*
2. Desde la terminal de **`dev-machine`**, clona tu Fork y verifica el clúster:
   ```bash
   git clone https://github.com/TU-USUARIO-GITHUB/Fundamentos-Kubernetes.git
   cd Fundamentos-Kubernetes
   kubectl get nodes -o wide
   kubectl get pods -n kube-system -l k8s-app=cilium
   kubectl get sc
   ```
3. **Si `kubectl get sc` no muestra ningún `StorageClass` por defecto** (necesario para el `StatefulSet` de PostgreSQL en Misión 3), instala `local-path-provisioner` en 1 comando:
   ```bash
   kubectl apply -f https://raw.githubusercontent.com/rancher/local-path-provisioner/v0.0.30/deploy/local-path-storage.yaml
   kubectl patch storageclass local-path -p '{"metadata": {"annotations":{"storageclass.kubernetes.io/is-default-class":"true"}}}'
   kubectl get sc
   ```
4. **Si `helm` no está preinstalado en `dev-machine`**, instala la última versión oficial de Helm (v4):
   ```bash
   curl -fsSL https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-4 | bash
   helm version
   ```

**En cualquiera de las dos opciones**, desde la raíz de tu clon prepara el entorno Python que usa el validador de la Misión 6. Necesitas Python 3.12 con soporte para `venv`, compilador C/C++ y bibliotecas de desarrollo JPEG, zlib y WebP. Crea `.venv` solo si aún no existe; si ya existe, verifica que use Python 3.12 antes de instalar dependencias:

```bash
python3.12 -m venv .venv
PATH="$PWD/.venv/bin:$PATH" bash scripts/ci/python/instalar.sh
```

El verificador también requiere Helm. Si `venv` o alguna biblioteca falta en el playground, instálala en ese entorno antes de repetir los comandos; no continúes si la instalación informa un error.

> ⬆️ [Volver a la ruta](#ruta-misiones) · ➡️ [Siguiente: Misión 1 — Tu Sucursal](#mision-1)

---

<a id="mision-1"></a>

<img src="../recursos/titulos/pf-mision-1.svg?v=2" width="100%" alt="Misión 1: Pon tu Marca Real en el Proyecto" />

1. **Asegúrate de trabajar sobre tu propio Fork** (`https://github.com/TU-USUARIO-GITHUB/Fundamentos-Kubernetes`) y de estar en la raíz del repositorio. La ruta del proyecto usa la rama `main` de tu Fork:
   ```bash
   git status --short
   git remote -v
   ```
   Si hay cambios sin guardar, consérvalos antes de cambiar de rama. `origin` debe mostrar `github.com/TU-USUARIO-GITHUB/Fundamentos-Kubernetes`; si no, corrígelo ahora:
   ```bash
   git remote set-url origin https://github.com/TU-USUARIO-GITHUB/Fundamentos-Kubernetes.git
   git remote -v
   ```
   En GitHub, sincroniza primero tu Fork con el repositorio oficial mediante **Sync fork → Update branch** si aparece. Luego sincroniza el clon con tu Fork y asegúrate de quedar en `main`:
   ```bash
   git checkout main
   git pull --ff-only origin main
   ```
   Si Git todavía no tiene tu identidad configurada y el commit la solicita, configúrala en este repositorio:
   ```bash
   git config user.name "Tu nombre"
   git config user.email "tu-correo@ejemplo.com"
   ```

2. **Ejecuta el script generador** con tu usuario exacto de GitHub:
   El generador sobrescribe los archivos de la carpeta de entrega y `proyecto-final/.env` si ya existen. Si estás retomando el proyecto, conserva tus cambios y no lo ejecutes de nuevo sin revisarlos.
   ```bash
   ./proyecto-final/scripts/preparar-mi-sucursal.sh TU-USUARIO-GITHUB
   ```
   Esto lee tu perfil desde `asistentes.json` (nombre, rol, rango, XP y motivación original) y detecta tus semanas completadas en `aportes-comunidad/soluciones-retos/TU-USUARIO-GITHUB/`. Si aún no estás en `asistentes.json`, genera un perfil base que puedes editar.

3. **Revisa los archivos generados** en `aportes-comunidad/soluciones-retos/TU-USUARIO-GITHUB/proyecto-final/`:
   - `mi-sucursal.yaml` → valores Helm personalizados con tu perfil, nombre de cafetería, ciudad y bebida estrella.
   - `argocd-application.yaml` → manifiesto GitOps Multi-Source apuntando a **tu Fork**.
   - `README.md` → plantilla con las 4 preguntas técnicas de arquitectura.
   - `bitacora.md` → diario paso a paso de cada misión (**+50 XP**).
   - `comunidad-bonus.json` → plantilla opcional para sumar hasta **+250 XP** de bonus de comunidad (video demo, LinkedIn, peer review, PR).
   - `evidencias/` → carpeta donde guardarás tus capturas `.png`.

4. **Personaliza tu sucursal (opcional):** abre `mi-sucursal.yaml` y ajusta `cafeName`, `city` o `signatureDrink`. Estos valores son para Helm; Compose usa el archivo `proyecto-final/.env` generado por el script. Si quieres ver los mismos cambios en Compose, edita allí `CAFE_NAME`, `CITY` y `SIGNATURE_DRINK`. No publiques ese archivo ni incluyas credenciales reales.

> ⬅️ [Misión 0](#mision-0) · ⬆️ [Volver a la ruta](#ruta-misiones) · ➡️ [Siguiente: Misión 2 — Contenedores](#mision-2)

---

<a id="mision-2"></a>

<img src="../recursos/titulos/pf-mision-2.svg?v=2" width="100%" alt="Misión 2: Containeriza tu Cafetería" />

En esta misión construirás las 3 imágenes endurecidas (Caja con construcción multietapa, Barista y Mostrador), validarás que corren como **usuario no-root (`UID 10001`)** y probarás el flujo completo en local con Docker Compose:

```bash
cd proyecto-final

# 1. Construye las 3 imágenes endurecidas (todas corren como UID 10001 non-root)
docker build -t kubecafe-caja:1.0.0 ./app/caja
docker build -t kubecafe-barista:1.0.0 ./app/barista
docker build -t kubecafe-mostrador:1.0.0 ./app/mostrador
docker images | grep kubecafe

# 2. Verifica que ninguna imagen corre como root (debe mostrar uid=10001)
docker run --rm --entrypoint id kubecafe-caja:1.0.0
docker run --rm --entrypoint id kubecafe-barista:1.0.0
docker run --rm --entrypoint id kubecafe-mostrador:1.0.0

# 3. (Seguridad) Escanea vulnerabilidades en las 3 imágenes con Trivy (también se ejecuta en CI):
# trivy image --severity HIGH,CRITICAL --ignore-unfixed kubecafe-caja:1.0.0
# trivy image --severity HIGH,CRITICAL --ignore-unfixed kubecafe-barista:1.0.0
# trivy image --severity HIGH,CRITICAL --ignore-unfixed kubecafe-mostrador:1.0.0

# 4. Levanta el stack completo (PostgreSQL 16 + Caja + Barista + Mostrador)
docker compose up -d
docker compose ps
```

> 🛡️ **¿Aún no tienes Trivy instalado?** Consulta la [**Guía de Seguridad y Métodos de Instalación de Trivy (`recursos/guia-trivy-seguridad.md`)**](../recursos/guia-trivy-seguridad.md#-métodos-de-instalación) *(también puedes ejecutarlo sin instalar nada usando Docker)*.

5. **Valida el funcionamiento y los controles de seguridad en local:**
   ```bash
   # Inspección de salud y controles de seguridad
   curl -s http://localhost:8080/api/inspection | python3 -m json.tool

   # Verifica que el proxy Nginx bloquea los endpoints internos (/api/internal/* -> 403)
   curl -s -o /dev/null -w "HTTP %{http_code} (esperado: 403)\n" -X POST http://localhost:8080/api/internal/claim

   # Crea un pedido desde la web (http://localhost:8080) o vía curl y observa al Barista procesarlo:
   curl -s -X POST http://localhost:8080/api/orders \
     -H "Content-Type: application/json" \
     -d '{"customer":"Prueba Local","drink":"Tinto Especial"}' | python3 -m json.tool
   docker compose logs --tail=15 kubecafe-barista
   ```

6. **Abre `http://localhost:8080`**, verifica que el pedido pasa de `en_cola ➔ preparando ➔ listo` y luego **apaga Compose** antes de pasar a Kubernetes (para liberar el puerto `8080`):
   ```bash
   docker compose down -v
   ```
   Este comando también elimina el volumen de PostgreSQL de este Compose y los pedidos de prueba guardados allí. Úsalo solo para cerrar el laboratorio local cuando ya no necesites esos datos.

> ⬅️ [Misión 1](#mision-1) · ⬆️ [Volver a la ruta](#ruta-misiones) · ➡️ [Siguiente: Misión 3 — Harbor y Helm](#mision-3)

---

<a id="mision-3"></a>

<img src="../recursos/titulos/pf-mision-3.svg?v=2" width="100%" alt="Misión 3: Registry Harbor y Despliegue Dinámico" />

En entornos con máquina pivote (como `dev-machine` en **iximiuz Labs**) o múltiples nodos, las imágenes construidas en Misión 2 solo viven en esa máquina. Para que los nodos del clúster (y luego **Argo CD** en Misión 5) puedan descargarlas siempre, instalaremos **Harbor Registry vía Helm** antes de desplegar nuestra aplicación.

Sigue estos pasos desde la carpeta `proyecto-final/`:

#### 1. Instala Harbor vía Helm y sube tus 3 imágenes:

> [!IMPORTANT]
> **Guía completa de Harbor:** Abre [**`registry/install-harbor.md`**](./registry/install-harbor.md), **ejecuta todos sus pasos** (instalar Harbor con Helm, configurar Docker/`containerd`, subir las 3 imágenes al proyecto público `kubecafe` y actualizar `mi-sucursal.yaml`) y luego **vuelve aquí** para continuar con el despliegue del Helm Chart.

Si estás en **Kind local** y prefieres no instalar Harbor, carga las imágenes en el clúster que corresponde al contexto activo:

```bash
KIND_CONTEXT="$(kubectl config current-context)"
if [[ "$KIND_CONTEXT" == kind-* ]]; then
  KIND_CLUSTER="${KIND_CONTEXT#kind-}"
  kind load docker-image kubecafe-caja:1.0.0 kubecafe-barista:1.0.0 kubecafe-mostrador:1.0.0 --name "$KIND_CLUSTER"
else
  echo "El contexto activo no es de Kind; comprueba el clúster antes de continuar." >&2
fi
```

#### 2. Valida y despliega el Helm Chart:

> [!CAUTION]
> **Cambia `TU-USUARIO-GITHUB`** en la ruta `-f ../aportes-comunidad/soluciones-retos/TU-USUARIO-GITHUB/proyecto-final/mi-sucursal.yaml` por tu usuario real de GitHub antes de ejecutar los comandos.

> [!NOTE]
> **¡Aún NO actives `monitoring.serviceMonitor.enabled: true` en Misión 3!**  
> Déjalo comentado en `mi-sucursal.yaml` hasta llegar a **Bonus Observabilidad** (después de instalar `kube-prometheus-stack`), porque el CRD `ServiceMonitor` (`monitoring.coreos.com/v1`) se instala junto con Prometheus. Si ya lo activaste y ves `no matches for kind "ServiceMonitor"`, coméntalo temporalmente o agrega `--set monitoring.serviceMonitor.enabled=false` al `helm upgrade`.

```bash
# Valida la sintaxis y el renderizado del Helm Chart con tu mi-sucursal.yaml
helm lint ./chart/kubecafe-express
helm template kubecafe ./chart/kubecafe-express \
  -f ../aportes-comunidad/soluciones-retos/TU-USUARIO-GITHUB/proyecto-final/mi-sucursal.yaml >/dev/null &&
  echo "✅ Chart válido"
```

Si `helm lint` o `helm template` informa un error, corrígelo antes de continuar:

```bash
# Despliega o actualiza KubeCafé Express (usando las imágenes configuradas en mi-sucursal.yaml)
helm upgrade --install kubecafe ./chart/kubecafe-express \
  --namespace kubecafe-express \
  --create-namespace \
  -f ../aportes-comunidad/soluciones-retos/TU-USUARIO-GITHUB/proyecto-final/mi-sucursal.yaml
```

#### 3. Verifica el despliegue y ejecuta `helm test`:

```bash
# Espera a que el StatefulSet de PostgreSQL y los Deployments estén listos
kubectl rollout status statefulset/kubecafe-bodega-db -n kubecafe-express --timeout=120s
kubectl rollout status deployment/kubecafe-caja -n kubecafe-express --timeout=120s
kubectl rollout status deployment/kubecafe-barista -n kubecafe-express --timeout=120s
kubectl rollout status deployment/kubecafe-mostrador -n kubecafe-express --timeout=120s

# Inspecciona todos los recursos creados (StatefulSet, Pods, PVC->PV->SC, NetPol, PDB, Quota)
kubectl get sts,pods,svc,pvc,pv,sc,netpol,pdb,resourcequota -n kubecafe-express

# 4. Ejecuta la prueba automatizada de Helm (valida /ready, /metrics y /api/inspection bajo NetworkPolicy)
helm test kubecafe -n kubecafe-express
```

4. **Accede a tu sucursal web:**
   - **Opción A — Vía `NodePort` (Linux / iximiuz Labs / Kind con IP directa):**
     ```bash
     export NODE_IP=$(kubectl get nodes -o jsonpath='{.items[0].status.addresses[?(@.type=="InternalIP")].address}')
     export MOSTRADOR_PORT=$(kubectl get svc kubecafe-mostrador -n kubecafe-express -o jsonpath='{.spec.ports[0].nodePort}')
     echo "☕ Mostrador KubeCafé: http://$NODE_IP:$MOSTRADOR_PORT"
     ```
   - **Opción B — Vía `kubectl port-forward` (macOS / Windows con Docker Desktop si `NODE_IP` no es ruteable desde el host):**
     ```bash
     kubectl port-forward svc/kubecafe-mostrador 8080:80 -n kubecafe-express
     # Luego abre http://localhost:8080 en tu navegador
     ```

5. **Verificación visual obligatoria:**
   - Abre la URL del Mostrador y comprueba que aparece **tu nombre, ciudad y bebida estrella**.
   - Revisa que los **6 controles del Sello de Inspección Capitán K8s** estén en verde (`✅`): `Non-Root`, `Read-Only RootFS`, `Zero SA Token`, `PostgreSQL StatefulSet`, `Secret Auth (API + DB)` y `Baristas Activos`.
   - Comprueba también las métricas Prometheus en `/api/metrics` (`kubecafe_db_up 1`, `kubecafe_baristas_active`, `kubecafe_orders_total`).

> ⬅️ [Misión 2](#mision-2) · ⬆️ [Volver a la ruta](#ruta-misiones) · ➡️ [Siguiente: Misión 4 — Pruebas de Fuego](#mision-4)

---

<a id="mision-4"></a>

<img src="../recursos/titulos/pf-mision-4.svg?v=2" width="100%" alt="Misión 4: Pruebas de Fuego y Resiliencia" />

Ejecuta las **4 pruebas prácticas** y anota lo observado en tu `bitacora.md`:

#### 1. ⚡ Hora Pico — Escalado en paralelo sin duplicar pedidos

Para practicar el escalado manual, deja `hpa.enabled` en `false`.
Con el HPA activo, el controlador decide las réplicas de Barista a partir del consumo
de CPU y Helm omite `spec.replicas`. Observa el comportamiento con
`kubectl get hpa -n kubecafe-express -w`. Compara el consumo de CPU y el número de réplicas antes y después de simular la hora pico.

1. En la web del Mostrador haz clic en **`⚡ Simular Hora Pico (5 pedidos)`** (puedes pulsarlo 2 veces para generar 10 pedidos).
2. Escala los Baristas de `1` a `3` réplicas en caliente:
   ```bash
   kubectl scale deployment kubecafe-barista --replicas=3 -n kubecafe-express
   kubectl get pods -n kubecafe-express -l app=kubecafe-barista -w
   ```
   Presiona `Ctrl+C` cuando hayas observado las tres réplicas para continuar.
3. Abre los logs combinados de todos los Baristas y verifica que cada pod toma pedidos distintos sin colisiones (`FOR UPDATE SKIP LOCKED` en PostgreSQL):
   ```bash
   kubectl logs -l app=kubecafe-barista -n kubecafe-express --tail=20 --prefix=true
   ```

#### 2. 🐘 Caos en la Bodega — Persistencia real con `StatefulSet` + `PVC`
1. Verifica cuántos pedidos tienes registrados actualmente en tu tablero web.
2. Elimina el Pod de PostgreSQL en pleno funcionamiento:
   ```bash
   kubectl delete pod kubecafe-bodega-db-0 -n kubecafe-express
   kubectl wait --for=condition=Ready pod/kubecafe-bodega-db-0 -n kubecafe-express --timeout=90s
   kubectl get pod kubecafe-bodega-db-0 -n kubecafe-express
   kubectl get pvc pgdata-kubecafe-bodega-db-0 -n kubecafe-express
   ```
3. Recarga la URL de tu Mostrador (`http://$NODE_IP:$MOSTRADOR_PORT` o `http://localhost:8080` si usas `port-forward`): el `StatefulSet` recreó **`kubecafe-bodega-db-0`** con la misma identidad de red y re-adjuntó el mismo `PVC`, por lo que **ningún pedido se perdió**.

#### 3. 🧱 Zero Trust — `NetworkPolicy` bloqueando acceso a la BD (`:5432`) y endpoints internos
1. Intenta conectarte a la IP del Pod de PostgreSQL desde un Pod intruso en el mismo namespace. El intento debe expirar por la política de red:
   ```bash
   DB_IP="$(kubectl get pod kubecafe-bodega-db-0 -n kubecafe-express -o jsonpath='{.status.podIP}')"
   echo "IP de PostgreSQL: $DB_IP"
   ```
   Comprueba que se haya mostrado una IP antes de ejecutar:
   ```bash
   kubectl run intruso --rm -i --restart=Never --image=busybox:1.36 -n kubecafe-express -- \
     sh -c 'nc -zv -w 3 "$1" 5432' sh "$DB_IP"
   ```
   Una conexión exitosa indica que no se bloqueó. Si el Pod no arranca, falla la descarga de la imagen o aparece otro error, investígalo: no demuestra el bloqueo. `kubectl run` termina con error cuando `nc` agota el tiempo; ese fallo es esperado en esta prueba.
2. Confirma también que el proxy del Mostrador bloquea cualquier intento externo hacia `/api/internal/claim` (debe devolver `HTTP 403`):
   Si accedes mediante `port-forward`, mantenlo activo en otra terminal y usa:
   ```bash
   curl -s -o /dev/null -w "HTTP %{http_code} (esperado: 403)\n" \
     -X POST "http://localhost:8080/api/internal/claim"
   ```
   Si usas `NodePort`, reemplaza `localhost:8080` por la IP y el puerto obtenidos en la Misión 3.

#### 4. 🛡️ Sello `Pod Security Standards: restricted` (Nivel CKS)
Todos los Pods de KubeCafé Express (`caja`, `barista`, `mostrador`, `bodega-db` y `test-connection`) están configurados para cumplir **`restricted`**, con `runAsNonRoot: true`, `allowPrivilegeEscalation: false`, `capabilities.drop: ["ALL"]` y `seccompProfile: RuntimeDefault`. También usan `readOnlyRootFilesystem: true` como protección adicional.

Verifica que tu namespace cumple y **bloquea Pods inseguros a nivel de Admission Controller**:
```bash
# 1. Activa Pod Security Standards en modo 'restricted' sobre el namespace
kubectl label namespace kubecafe-express \
  pod-security.kubernetes.io/enforce=restricted \
  pod-security.kubernetes.io/audit=restricted \
  pod-security.kubernetes.io/warn=restricted \
  --overwrite

# 2. Confirma las etiquetas aplicadas (no debe emitir ningún warning sobre los Pods existentes)
kubectl get namespace kubecafe-express --show-labels

# 3. Prueba positiva: verifica que helm test sigue pasando en verde bajo modo restricted
helm test kubecafe -n kubecafe-express

# 4. Prueba negativa: el API Server debe rechazar este Pod sin crearlo
kubectl run pod-inseguro --image=busybox:1.36 -n kubecafe-express \
  --dry-run=server \
  --overrides='{"spec":{"containers":[{"name":"pod-inseguro","image":"busybox:1.36","command":["sleep","30"],"securityContext":{"privileged":true,"runAsUser":0}}]}}' \
  -- sleep 30
```
> 💡 **Resultado esperado en el paso 4:** error `Forbidden` que menciona `violates PodSecurity "restricted:..."`. Un error diferente, por ejemplo de conexión o permisos, no demuestra que la política haya rechazado el Pod.

> ⬅️ [Misión 3](#mision-3) · ⬆️ [Volver a la ruta](#ruta-misiones) · ➡️ [Siguiente: Misión 5 — GitOps Argo CD](#mision-5)

---

<a id="mision-5"></a>

<img src="../recursos/titulos/pf-mision-5.svg?v=2" width="100%" alt="Misión 5: Aprovisionamiento con Argo CD" />

En esta misión cederás el control del despliegue a **Argo CD** para que **tu propio Fork de GitHub** sea la única fuente de verdad.

> [!IMPORTANT]
> **Verifica que tus imágenes apunten a Harbor en `mi-sucursal.yaml` antes de hacer `git push`:**
> Argo CD lee `mi-sucursal.yaml` directamente desde GitHub. Si completaste [**`registry/install-harbor.md`**](./registry/install-harbor.md) en Misión 3, confirma que `mi-sucursal.yaml` ya tiene `image.repository` apuntando a `harbor.local:30002/kubecafe/kubecafe-*` *(con `image:` anidado dentro del `barista:` existente, sin duplicar la clave)* y que el proyecto `kubecafe` en Harbor es **público**. Si usas Kind local sin Harbor, confirma que ejecutaste `kind load docker-image ...`.

#### 1. Sube tu carpeta de proyecto final a tu Fork
*(Argo CD lee desde GitHub, no desde tu disco local)*:

<details>
<summary><img src="../recursos/insignias/botones/pill-desplegar.svg" height="22" align="absmiddle" alt="Desplegar" /> &nbsp;<b>🔐 ¿Estás en iximiuz Labs (<code>dev-machine</code>) y Git te pide usuario/contraseña? Autentícate en 15 seg sin crear tokens</b></summary>
<br>

1. Instala GitHub CLI (`gh`) si aún no está instalado:
   ```bash
   command -v gh >/dev/null || (sudo apt-get update && sudo apt-get install -y gh)
   ```
2. Inicia el flujo por navegador:
   ```bash
   gh auth login -h github.com -p https --web
   ```
   - Si pregunta `Authenticate Git with your GitHub credentials?` escribe **`Y`** y presiona `Enter`.
   - En pantalla aparecerá un código temporal de 8 caracteres (ej. **`1234-ABCD`**). **Cópialo**.
3. Abre en el navegador de tu computador: **[`https://github.com/login/device`](https://github.com/login/device)**
4. Pega el código de 8 caracteres, haz clic en **Continue** y luego en **Authorize github**.
5. De vuelta en la terminal de `dev-machine`, enlaza Git con `gh` y configura tu identidad de commit:
   ```bash
   gh auth setup-git
   git config user.name "TU-USUARIO-GITHUB"
   git config user.email "tu-correo@ejemplo.com"
   ```
*(Al apagar el playground la VM temporal se destruye automáticamente; si deseas revocar el acceso antes, puedes hacerlo en GitHub → Settings → Applications → Authorized OAuth Apps).*

</details>

> [!CAUTION]
> **¡No copies `TU-USUARIO-GITHUB` literal!** Reemplázalo por tu usuario real de GitHub en la ruta de `git add`. La Misión 1 deja la terminal en la rama `main` de tu Fork; esta primera subida publica los manifiestos que Argo CD necesita. En la Misión 6 añadirás la bitácora y evidencias con otro commit antes de abrir un único PR.

```bash
# Vuelve a la raíz del repositorio (en Misión 2 entraste a proyecto-final/)
cd "$(git rev-parse --show-toplevel)"
git status
git add aportes-comunidad/soluciones-retos/TU-USUARIO-GITHUB/proyecto-final/
git commit -m "feat(proyecto-final): inicializar mi sucursal KubeCafé Express"
git pull --rebase origin main
git push origin main
```
#### 2. Limpia el release manual de Helm
*(Recomendado para una adopción limpia por Argo CD; el `PVC` del `StatefulSet` no se borra al desinstalar el release, por lo que tus datos pueden persistir si reutilizas el namespace).*
```bash
helm uninstall kubecafe -n kubecafe-express
```

#### 3. Instala Argo CD, conecta tu Fork y ejecuta las pruebas GitOps

> [!IMPORTANT]
> **Guía completa de Argo CD:** Abre [**`gitops/install-argocd.md`**](./gitops/install-argocd.md), **ejecuta todos sus pasos** (instalar Argo CD + CRDs con `--server-side`, exponer `NodePort` HTTP `80` con `server.insecure: "true"`, aplicar `AppProject` + `Application` y validar las 2 pruebas `Auto-Sync` y `Self-Heal`) y luego **vuelve aquí** para continuar con la **Misión 6**.

> ⬅️ [Misión 4](#mision-4) · ⬆️ [Volver a la ruta](#ruta-misiones) · ➡️ [Bonus: Observabilidad](#bonus-obs) · [Misión 6: Entrega](#mision-6)

---

<a id="bonus-obs"></a>

<img src="../recursos/titulos/pf-mision-obs.svg?v=2" width="100%" alt="Bonus: Monitoreo con Prometheus y Grafana" />

Conecta tu sucursal **KubeCafé Express** a un stack real de observabilidad con **Prometheus** y **Grafana** para monitorear en tiempo real los pedidos (`kubecafe_orders_total`), baristas activos (`kubecafe_baristas_active`) y estado de PostgreSQL (`kubecafe_db_up`).

> [!IMPORTANT]
> **Guía completa de Observabilidad:** Abre [**`observability/install-monitoring.md`**](./observability/install-monitoring.md), **ejecuta todos sus pasos** (instalar `kube-prometheus-stack` vía Helm en el namespace `monitoring`, activar `monitoring.serviceMonitor.enabled: true` en `mi-sucursal.yaml`, verificar el target `UP` en Prometheus y crear tu dashboard en Grafana) y luego **vuelve aquí** para continuar con la **Misión 6**.

> ⬅️ [Misión 5](#mision-5) · ⬆️ [Volver a la ruta](#ruta-misiones) · ➡️ [Siguiente: Misión 6 — Entrega Final](#mision-6)

---

<a id="mision-6"></a>

<img src="../recursos/titulos/pf-mision-6.svg?v=2" width="100%" alt="Misión 6: Evidencias, Bitácora y Pull Request" />

#### Validación de Argo CD

Conserva el nombre `kubecafe-<usuario en minúsculas>` y el namespace `argocd` de la plantilla.
El verificador local usa el esquema de Application de Argo CD v3.2.0 y comprueba el proyecto
`kubecafe-project`, el destino `https://kubernetes.default.svc` en `kubecafe-express`,
el chart `proyecto-final/chart/kubecafe-express`, el release `kubecafe` y la referencia
`$values` a tu propio archivo. Usa la misma revisión del fork en todas las fuentes.
Puedes añadir la carpeta `observabilidad` de tu entrega como tercera fuente.
La validación local no comprueba que la rama exista ni que la aplicación esté sincronizada.

#### Capturas del bonus

Guarda en `evidencias/` una captura adicional que corresponda a la opción activada.
El bonus de 100 XP se otorga una sola vez. Sin esta captura puedes completar la entrega base.

| Opción | Archivo |
| --- | --- |
| HPA | `bonus-hpa.png` |
| ServiceMonitor | `bonus-servicemonitor.png` o `bonus-grafana-dashboard.png` |
| Gateway API | `bonus-gateway.png` |

Cada captura debe tener al menos 320 × 180 píxeles (también en vertical).
Si las dos obligatorias son idénticas, la entrega queda pendiente. Si reutilizas una
obligatoria para el bonus, conservas la entrega base pero no sumas ese bonus.
Se comparan los píxeles decodificados, incluso al cambiar de nombre o de formato sin pérdidas.
El verificador decodifica cada captura y comprueba que el formato coincida con su extensión
(`.png`, `.jpg`, `.jpeg` o `.webp`). El contenido de la captura se revisa manualmente.

#### Entrega obligatoria

El README y la bitácora deben superar los 200 caracteres cada uno. Completa las cuatro
respuestas y todos los campos de la bitácora. El ranking concede los 250 XP cuando
el verificador en modo entrega aprueba el conjunto, incluidas las dos capturas.

1. **Toma las 2 capturas obligatorias** y guárdalas dentro de `aportes-comunidad/soluciones-retos/TU-USUARIO-GITHUB/proyecto-final/evidencias/`:
   - En tu Mostrador, haz clic en **`📸 Modo Certificado`** y guarda la captura como **`evidencias/sello-capitan-k8s.png`**.
   - En la UI de Argo CD mostrando tu app en verde (`Synced & Healthy`), guarda la captura como **`evidencias/argocd-synced.png`**.

2. **Completa tu documentación técnica:**
   - Responde las **4 preguntas de arquitectura** en `aportes-comunidad/soluciones-retos/TU-USUARIO-GITHUB/proyecto-final/README.md` (reemplazando todos los `...`).
   - Completa tu **bitácora paso a paso** en `aportes-comunidad/soluciones-retos/TU-USUARIO-GITHUB/proyecto-final/bitacora.md` (**+50 XP**).
     Si no realizaste el bonus opcional de observabilidad, reemplaza su `...` por `No realizado (opcional)` para que el verificador no lo considere un campo pendiente.
   - *(Opcional — Ruta a `1.000 XP` / 🏆 Almirante K8s)*: rellena las URLs reales en `comunidad-bonus.json` (`video_demo_url`, `social_post_url`, `peer_review_url`, `contribucion_pr_url`) y adjunta captura del Bonus Producción en `evidencias/` si activaste HPA, **Observabilidad ([guía Prometheus + Grafana](./observability/install-monitoring.md))** o Gateway API.

3. **Ejecuta el validador automático** antes de abrir tu PR *(cambia `TU-USUARIO-GITHUB` por tu usuario)*:
   ```bash
   cd "$(git rev-parse --show-toplevel)"
   VIRTUAL_ENV="$PWD/.venv" ./proyecto-final/scripts/verificar-proyecto-final.sh TU-USUARIO-GITHUB
   ```
   Asegúrate de que muestre `🏆 ¡Validación completada!` sin errores ni avisos pendientes.
   Mientras sigues trabajando puedes correrlo con `--borrador` (los pendientes de entrega generan avisos, pero los archivos obligatorios ausentes siguen causando errores). Sin esa bandera es el modo entrega: bitácora, las 4 respuestas y las 2 capturas (`sello-capitan-k8s` y `argocd-synced`) son obligatorias, y `repoURL` debe ser de tu Fork (`github.com/TU-USUARIO-GITHUB/`).

4. **Sube tus cambios finales a tu Fork y abre el Pull Request** hacia `main` en `edwinbermudez91/Fundamentos-Kubernetes`:

   > [!CAUTION]
   > **Reemplaza `TU-USUARIO-GITHUB`** por tu usuario real de GitHub en las dos líneas siguientes antes de ejecutar.

   ```bash
   cd "$(git rev-parse --show-toplevel)"
   git add aportes-comunidad/soluciones-retos/TU-USUARIO-GITHUB/proyecto-final/
   git commit -m "feat(proyecto-final): entrega completa KubeCafé Express - @TU-USUARIO-GITHUB"
   git pull --rebase origin main
   git push origin main
   ```

   En GitHub, abre **Pull requests → New pull request**. Elige como base `edwinbermudez91/Fundamentos-Kubernetes:main` y como comparación tu Fork (`TU-USUARIO-GITHUB:main`). En **Files changed**, comprueba que la entrega solo incluya `aportes-comunidad/soluciones-retos/TU-USUARIO-GITHUB/proyecto-final/` antes de crear el PR; después escribe un título y una descripción y selecciona **Create pull request**.

5. **Comparte tu logro en LinkedIn** (puedes copiar y adaptar esta plantilla):

> ☕ **¡Abrí mi propia sucursal Cloud Native en Kubernetes!**  
> Completé el Proyecto Final **KubeCafé Express** del workshop **Fundamentos de Kubernetes (7 Semanas)** con **@Cloud Native Colombia (Armenia, Bogota, Cali, Medellin)**<br>
> ✅ 3 microservicios containerizados (`UID 10001`, compilación en varias etapas para Caja)<br>
> ✅ PostgreSQL en `StatefulSet` con `StorageClass` dinámico y `initContainer`  
> ✅ Zero Trust con `NetworkPolicy`, `readOnlyRootFilesystem`, `PDB` y `/metrics` Prometheus  
> ✅ Aprovisionado con **Helm** y **GitOps en Argo CD (`Auto-Sync` + `Self-Heal`)** desde mi Fork  
> 🔗 Mi Fork y bitácora: `https://github.com/TU-USUARIO-GITHUB/Fundamentos-Kubernetes`  
> #Kubernetes #DevOps #CloudNative #ArgoCD #Helm #Docker #SRE

---

### 🧹 Al terminar el laboratorio

Confirma `kubectl config current-context` y revisa qué recursos pertenecen a tu práctica antes de retirarlos. Si ya activaste Argo CD, no basta con desinstalar Helm: la aplicación puede reconciliar y recrear los recursos, y eliminar la `Application` generada puede borrarlos por su finalizador.

El PVC de PostgreSQL puede sobrevivir a la eliminación del StatefulSet. Revísalo con `kubectl get pvc -n kubecafe-express`; borrar un PVC o PV puede borrar datos según su política de recuperación. Conserva o respalda los datos antes de decidir qué eliminar. Harbor y el stack de monitoreo tienen sus propios recursos y volúmenes: no elimines sus namespaces o el clúster si se comparten con otras prácticas.

---

<a id="troubleshooting"></a>

## 🛟 Troubleshooting Rápido

| Síntoma | Causa más común | Solución rápida |
| :--- | :--- | :--- |
| `ImagePullBackOff` | Las imágenes quedaron solo en la máquina pivote (`dev-machine`) o faltó configurar Harbor / `containerd` | Sigue [**`registry/install-harbor.md`**](./registry/install-harbor.md) (Harbor vía Helm + `hosts.toml` en los nodos + proyecto `kubecafe` público + `mi-sucursal.yaml`). En Kind local sin Harbor, usa `kind load` |
| `kubecafe-bodega-db-0` en `Pending` | El clúster no tiene `StorageClass` por defecto | Revisa `kubectl get sc` y define `database.storageClassName` en `mi-sucursal.yaml` |
| `pod/kubecafe-caja` espera en `Init:0/1` | PostgreSQL aún está inicializando la BD | Espera ~20s o revisa `kubectl logs kubecafe-bodega-db-0 -n kubecafe-express` |
| No abre `http://$NODE_IP:30080` en macOS/Windows | Docker Desktop no rutea directamente la IP interna del nodo Kind | Usa `kubectl port-forward svc/kubecafe-mostrador 8080:80 -n kubecafe-express` y abre `http://localhost:8080` |
| Pod `intruso` sí conecta al puerto `5432` | Tu clúster Kind usa `kindnet` (no soporta `NetworkPolicy`) | Usa el clúster con **Cilium** de `semana-01-arquitectura/0.prepara-tu-laboratorio` |
| `verificar-proyecto-final.sh` dice `Falta PyYAML` | Python local no tiene el paquete `pyyaml` | Desde la raíz, usa el entorno de los prerrequisitos y ejecuta `PATH="$PWD/.venv/bin:$PATH" bash scripts/ci/python/instalar.sh` |
| `no matches for kind "ServiceMonitor"` | Activaste `monitoring.serviceMonitor.enabled: true` antes de instalar Prometheus | Déjalo comentado en `mi-sucursal.yaml` (o usa `--set monitoring.serviceMonitor.enabled=false`) hasta completar [**`observability/install-monitoring.md`**](./observability/install-monitoring.md) |
| Argo CD muestra `ComparisonError` | No hiciste `git push` de `mi-sucursal.yaml` a tu Fork o la rama no es `main` | Verifica `repoURL` y `targetRevision` en `argocd-application.yaml` y haz `git push` |
| Argo CD queda `OutOfSync` tras Misión 3 | Quedaron anotaciones del release manual de Helm | Ejecuta `helm uninstall kubecafe -n kubecafe-express` y vuelve a hacer **Sync** en Argo CD |

---

<div align="center">

⬅️ [Anterior: Semana 06](../semana-06-helm/README.md) · 🏠 [Inicio](../README.md) · 🎓 [Certificados](../certificados/README.md)

</div>
