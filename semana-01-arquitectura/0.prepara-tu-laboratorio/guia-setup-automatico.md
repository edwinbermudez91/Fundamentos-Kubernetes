# 🚀 Opción 1 — Setup Automático con `setup-lab.sh` (`v1.6`)

> 🧭 **Navegación:** ↩️ [Elegir opción](./README.md) · 🏠 [Inicio](../../README.md) · [Ver Opción 2: Instalación Manual ➡️](./guia-instalacion-manual.md)

¿Quieres tener todo el laboratorio listo en minutos sin crear archivos YAML ni correr comando por comando? El asistente interactivo [`setup-lab.sh`](./setup-lab.sh) crea tu clúster Kind, instala Cilium, Gateway API, LoadBalancer, `metrics-server` y Headlamp automáticamente.

### 📦 ¿Qué necesitas tener instalado antes de ejecutar el script?
Asegúrate de contar con estas herramientas (si te falta alguna, instálala primero en la [Opción 2 Manual](./guia-instalacion-manual.md) de abajo):

| Herramienta | ¿Para qué la usa el script? | Verifica que esté lista |
| :--- | :--- | :--- |
| **Docker** (corriendo) | Motor donde corren los nodos de Kind (mín. 4 GB RAM, 2 vCPUs). | `docker info >/dev/null && echo "OK"` |
| **Kind** | Crea, lista, recrea o elimina el clúster Kubernetes local. | `kind version` |
| **kubectl** | Instala CRDs, parcha `metrics-server`, solicita tokens temporales y consulta nodos/servicios. | `kubectl version --client` |
| **Helm** | Despliega **Cilium CNI** y la consola visual **Headlamp**. | `helm version` |
| **curl** | Descarga Gateway API y metrics-server cuando los seleccionas. | `curl --version` |
| **Python 3** | Solo para LoadBalancer. Calcula el rango IPv4 con la biblioteca estándar. | `python3 --version` |

### Versiones de referencia

El asistente usa Kubernetes 1.36.4 con la imagen de Kind fijada por digest, Cilium 1.20.5, Gateway API v1.6.3, metrics-server v0.9.2 y Headlamp 0.46.0. Consulta el [perfil actual](../../COMPATIBILIDAD.md) para elegir las herramientas locales.

Antes de recrear, descarga los archivos necesarios y conserva el nombre del clúster. Para borrar o recrear escribe `ELIMINAR nombre` cuando lo pida. Por ejemplo, para un clúster llamado `kubecafe`, escribe exactamente `ELIMINAR kubecafe`. Si falta el nombre o la frase no coincide, la terminal te permite reintentar. Pulsa **Enter** sin escribir nada para cancelar. Con entrada redirigida, una confirmación incorrecta cancela la operación. La recreación elimina las cargas y datos del clúster anterior.

### ▶️ Cómo ejecutar el script

**Opción A — Enlace directo (sin clonar el repositorio):**
```bash
curl -fsSL https://raw.githubusercontent.com/edwinbermudez91/Fundamentos-Kubernetes/main/semana-01-arquitectura/0.prepara-tu-laboratorio/setup-lab.sh -o /tmp/setup-lab.sh && bash /tmp/setup-lab.sh
```
*(Se descarga a `/tmp/setup-lab.sh` y se ejecuta con `bash` para que las preguntas interactivas funcionen correctamente).*

**Opción B — Desde el repositorio clonado:**
```bash
git clone https://github.com/edwinbermudez91/Fundamentos-Kubernetes.git 2>/dev/null || true
cd Fundamentos-Kubernetes
bash semana-01-arquitectura/0.prepara-tu-laboratorio/setup-lab.sh
```

### ☕ Administrar el laboratorio con `setup-lab.sh` v1.6

Sin argumentos se abre el **menú interactivo** (si tienes instalado [**Gum**](https://github.com/charmbracelet/gum), podrás navegar con **flechas `↑↓ + Enter`**; si no, usa el menú numerado nativo en Bash). Usa `NO_COLOR=1 ./setup-lab.sh` para desactivar colores.

#### 1. ¿Qué hace cada opción del menú (`0–16`)?

| Opción | Sección | Qué realiza | ¿Modifica el clúster? | Equivalente CLI |
| :-: | :--- | :--- | :-: | :--- |
| **`[ 1]`** | Clúster y operación | Crea un clúster Kind con el perfil que elijas (`basico`, `completo` o `personalizado`). Pide el nombre (por defecto `kubecafe`). | Sí (crea) | `./setup-lab.sh create --profile completo` |
| **`[ 2]`** | Clúster y operación | Muestra la tabla alineada de nodos (`Estado`, `Rol`, `Versión`), el CNI activo y el estado de todos los componentes del curso. | No (solo lectura) | `./setup-lab.sh status --name NOMBRE` |
| **`[ 3]`** | Clúster y operación | Revisa herramientas locales, API, nodos, CoreDNS, Cilium, LoadBalancer, `metrics-server`, Headlamp y los extras v1.4, y sugiere reparaciones. | No (solo lectura) | `./setup-lab.sh doctor --name NOMBRE` |
| **`[ 4]`** | Clúster y operación | Ejecuta `doctor` y lanza un Pod temporal `busybox` para probar resolución DNS (`kubernetes.default.svc.cluster.local`). Se limpia solo al terminar. | Temporal | `./setup-lab.sh verify --name NOMBRE` |
| **`[ 5]`** | Clúster y operación | Despliega un componente base o extra v1.4 en un clúster existente (si ya funciona, no lo toca). | Sí (instala) | `./setup-lab.sh install --component COMP` |
| **`[ 6]`** | Clúster y operación | Reinstala o corrige un componente dañado o faltante (`cilium`, `loadbalancer`, `metrics-server`, `headlamp` o extras v1.4). | Sí (repara) | `./setup-lab.sh repair --component COMP` |
| **`[ 7]`** | Clúster y operación | Muestra URLs, túneles `port-forward` y comandos de acceso/password para **Headlamp**, **Grafana (`:30300`)**, **Argo CD** y **Harbor (`:30002`)** según estén instalados. | No (solo lectura) | `./setup-lab.sh access --name NOMBRE` |
| **`[ 8]`** | Clúster y operación | Exporta un informe de diagnóstico saneado (**sin nombres de clúster, IPs, rutas ni tokens**), incluyendo CNI activo y versiones (`chmod 600`). | No (solo lectura) | `./setup-lab.sh export-diagnostics` |
| **`[ 9]`** | Aprendizaje por semanas | Instala únicamente los componentes necesarios para la semana seleccionada (`00`–`06` o `final`). | Sí (prepara) | `./setup-lab.sh prepare --week 03` |
| **`[10]`** | Aprendizaje por semanas | Valida los requisitos de la semana elegida usando recursos temporales que se eliminan al finalizar. | Temporal | `./setup-lab.sh verify --week 03` |
| **`[11]`** | Aprendizaje por semanas | Limpia recursos temporales de prueba de una semana (`kc-dns-*`, `kubecafe-check-*`, `kc-pvc-*` y redes/volúmenes `kc-*` de Docker). | Sí (solo temporales) | `./setup-lab.sh clean --week 00` |
| **`[12]`** | Aprendizaje por semanas | Muestra la ruta local, el enlace a GitHub y el reto roto de la semana elegida (`00`–`06` o `final`). | No (solo lectura) | `./setup-lab.sh guide --week 03` |
| **`[13]`** | Mantenimiento y riesgo | Desinstala un componente (`headlamp`, `metrics-server`, `prometheus`, `grafana`, `argocd`, `harbor` o `trivy`) para liberar RAM sin borrar el clúster. | Sí (quita componente) | `./setup-lab.sh uninstall --component COMP` |
| **`[14]`** | Mantenimiento y riesgo | Descarga primero las dependencias, pide escribir **`ELIMINAR nombre`**, borra el clúster elegido y lo vuelve a crear con el nuevo perfil. | **Sí (borra datos)** | `./setup-lab.sh recreate --name NOMBRE` |
| **`[15]`** | Mantenimiento y riesgo | Lista los clústeres Kind detectados, pide escribir **`ELIMINAR nombre`** y elimina el clúster seleccionado. | **Sí (borra datos)** | `./setup-lab.sh delete --name NOMBRE` |
| **`[16]`** | Mantenimiento y riesgo | Consulta, modifica o restablece tus preferencias locales (`cluster`, `profile`, `cni`, `cache_dir`) en `~/.config/kubecafe/config`. | No (solo config local) | `./setup-lab.sh config` |
| **`[ 0]`** | — | Sale del asistente sin realizar cambios. | No | — |

> [!TIP]
> **Selector automático de clústeres:** en todas las acciones sobre clústeres existentes (incluidas **`[11]` Recrear** y **`[12]` Eliminar**), el script **lista tus clústeres Kind detectados** para que elijas por número o flechas sin riesgo de escribir un nombre equivocado.  
> En modo CLI el nombre por defecto es `kubecafe`; usa `--name OTRO` para elegir otro y `--dry-run` para simular cualquier comando sin aplicar cambios.

#### 2. Perfiles de clúster (`create` / `recreate`)

| Perfil | Workers | Qué incluye | Ideal si… |
| :--- | :-: | :--- | :--- |
| **`basico`** | `0` | Red nativa de Kind + `metrics-server` | Tu equipo tiene **4 GB de RAM** o estás empezando |
| **`completo`** *(default)* | `2` | Cilium, Gateway API, LoadBalancer, `metrics-server` y Headlamp | Quieres todo el curso (**semanas 00–06**) |
| **`personalizado`** | Elegibles | Eliges cada componente con preguntas o banderas (`--workers 1`, `--no-lb`, `--no-cilium`, `--no-metrics`, `--no-headlamp`, `--lb-start`/`--lb-stop`) | Quieres ajustar CPU, RAM o rango IPv4 a medida |

#### 3. ¿Cómo funciona el asistente por semanas? (`[9]`–`[12]`)

El flujo semanal te permite alistar, comprobar y limpiar **solo lo que necesitas para cada clase** sin reinstalar todo el laboratorio:

1. **`[ 9]` Preparar (`prepare --week W`):** revisa los requisitos de la semana. Si ya están instalados y sanos (por ejemplo, si creaste el clúster con perfil `completo`), muestra `✓` en cada uno sin reinstalarlos; si falta alguno (p. ej. `headlamp`, `metrics-server`, `loadbalancer` o los extras de `final`), **lo instala automáticamente**.
2. **`[10]` Verificar (`verify --week W`):** ejecuta pruebas reales de esa semana (red/volumen temporal en Docker, resolución DNS desde un Pod, PVC temporal, `helm lint`, etc.) y **limpia los recursos temporales** al terminar.
3. **`[12]` Guía / reto (`guide --week W`):** muestra el tema, la ruta local, el enlace a GitHub y el reto roto de esa semana (con opción de abrirlo en el navegador).
4. **`[11]` Limpiar (`clean --week W`):** borra únicamente los recursos temporales de prueba (`kc-dns-*`, `kubecafe-check-*`, `kc-pvc-*` y redes/volúmenes `kc-*` de Docker) **sin tocar tu clúster ni tus prácticas**.

```bash
bash setup-lab.sh prepare --week 03
bash setup-lab.sh verify  --week 03
bash setup-lab.sh guide   --week 03
bash setup-lab.sh clean   --week 03
```

| Semana | `[9]` Qué prepara (`prepare`) | `[10]` Qué valida (`verify`) | `[11]` Qué limpia (`clean`) |
| :-: | :--- | :--- | :--- |
| **`00` · Docker** | Verifica Docker Engine y BuildKit *(no requiere Kind)* | Red bridge, volumen temporal y persistencia de datos | Redes/volúmenes Docker `kc-net-*` y `kc-vol-*` |
| **`01` · Arquitectura** | Comprueba nodos, CoreDNS e instala **Headlamp** si falta | Nodos Ready, CoreDNS, Headlamp y resolución DNS desde Pod temporal | Pods temporales `kc-dns-*` y `kubecafe-check-*` |
| **`02` · Deployments** | Comprueba nodos e instala **`metrics-server`** si falta | Nodos Ready, `metrics-server` (`kubectl top`) y CoreDNS | Pods temporales en `default` |
| **`03` · Networking** | Con **Cilium**: verifica/repara Cilium + Gateway API y configura **LoadBalancer**. Con **Calico**: informa que LB/GatewayClass requieren Cilium | **Cilium**: CNI, CRDs Gateway API, IPPool y CoreDNS. **Calico**: CNI Calico y CoreDNS | Pods temporales en `default` |
| **`04` · Storage** | Verifica que exista una **`StorageClass`** y nodos Ready | `StorageClass` por defecto y creación/borrado de un PVC temporal | PVCs temporales `kc-pvc-*` |
| **`05` · Seguridad** | Verifica CNI compatible con `NetworkPolicy` (**Cilium o Calico**) e instala `metrics-server` si falta | CNI (`NetworkPolicy`), `metrics-server` y RBAC (`auth can-i`) | Pods temporales en `default` |
| **`06` · Helm** | Verifica **Helm CLI** *(no requiere Kind)* | Helm CLI, `helm lint` y `helm template` sobre `kubecafe-chart` | Sin recursos temporales locales |
| **`final`** | Instala **Prometheus/Grafana, Argo CD, Harbor y Trivy Operator** si faltan | Salud de los 5 componentes adicionales del Proyecto Final | Pods/PVCs temporales en `default` |

#### 4. Detalle de componentes instalables y reparables (`install` / `repair`)

```bash
# Componentes base (curso semanas 01–06)
./setup-lab.sh install --component cilium
./setup-lab.sh install --component loadbalancer
./setup-lab.sh install --component metrics-server
./setup-lab.sh install --component headlamp

# Componentes adicionales v1.4 (Observabilidad, GitOps y Seguridad)
./setup-lab.sh install --component prometheus
./setup-lab.sh install --component grafana
./setup-lab.sh install --component argocd
./setup-lab.sh install --component harbor
./setup-lab.sh install --component trivy

# Reparar cualquiera si falla
./setup-lab.sh repair --component metrics-server
```

**Componentes base del curso:**

| Componente | Namespace | Qué instala y para qué sirve | Detalles / Notas |
| :--- | :--- | :--- | :--- |
| **`cilium`** | `kube-system` | Reemplaza la red por defecto por **Cilium CNI (eBPF)** e instala los CRDs de **Gateway API** (`GatewayClass`, `Gateway`, `HTTPRoute`, `GRPCRoute`, `ReferenceGrant`, `BackendTLSPolicy`, `TLSRoute`). | v1.20.5 · Gateway API v1.6.3. Activable con `--cni cilium` (por defecto). Cambiar de CNI exige recrear el clúster. |
| **`calico`** | `kube-system` | Alternativa de red **Calico CNI** (`calico-node` + `calico-kube-controllers`) con soporte nativo de **`NetworkPolicy`**. **No habilita** LoadBalancer (Cilium L2) ni CRDs de Gateway API. | v3.33.1 (`podSubnet: 192.168.0.0/16`). Activable con `--cni calico`. Headlamp queda como `NodePort`. |
| **`loadbalancer`** | `kube-system` | Calcula un rango IPv4 libre en la red Docker `kind` y crea `CiliumLoadBalancerIPPool` (`kubecafe-docker-pool`) y `CiliumL2AnnouncementPolicy` (`kubecafe-l2-policy`). | Requiere **Cilium**. Puedes fijar el rango con `--lb-start` y `--lb-stop`. |
| **`metrics-server`** | `kube-system` | Instala **Metrics Server** con `--kubelet-insecure-tls` (necesario en Kind) para habilitar `kubectl top nodes` / `pods` y HPA. | v0.9.2 · 1 réplica para ahorrar memoria. |
| **`headlamp`** | `kube-system` | Despliega la consola visual **Headlamp** (`LoadBalancer` si hay Cilium LB, si no `NodePort`) con acceso **`cluster-admin`** para el laboratorio local. | v0.46.0 · Solo para laboratorio local en Kind; no uses `cluster-admin` en clústeres compartidos o de producción. |

**Componentes adicionales v1.4 (Proyecto Final y repositorios complementarios):**

| Componente | Namespace | Acceso / Puerto | Qué instala y qué debes saber | Repositorio / Guía |
| :--- | :--- | :--- | :--- | :--- |
| **`prometheus`** | `monitoring` | Interno en clúster (`kube-prometheus-stack`) | Instala la pila **Prometheus** mediante Helm (`alertmanager.enabled=false` para reducir consumo de RAM) y habilita el descubrimiento de `ServiceMonitor` en cualquier namespace. | [Labs Observabilidad](https://github.com/edwinbermudez91/labs-observabilidad) |
| **`grafana`** | `monitoring` | **`NodePort :30300`** *(o `port-forward`)* | Comparte el mismo release Helm **`kube-prometheus-stack`** con `prometheus`. Configura la contraseña inicial desde **`$GRAFANA_PASSWORD`** (por defecto `KubeCafe2026!`). | [Labs Observabilidad](https://github.com/edwinbermudez91/labs-observabilidad) |
| **`argocd`** | `argocd` | `deployment/argocd-server` *(vía `port-forward`)* | Despliega los manifiestos oficiales estables de **Argo CD** (`--server-side`) para practicar **GitOps** sincronizando aplicaciones desde tu Fork de GitHub. | [Argo CD CAPA](https://github.com/edwinbermudez91/argocd) |
| **`harbor`** | `harbor` | **`NodePort :30002`** (`http://harbor.local:30002`) | Instala **Harbor Registry** privado vía Helm con **Trivy integrado** para escanear imágenes (`trivy.enabled=true`). Usa TLS deshabilitado en local y contraseña desde **`$HARBOR_PASSWORD`** (por defecto `Harbor12345`). | [Instalar Harbor](../../proyecto-final/registry/install-harbor.md) |
| **`trivy`** | `trivy-system` | CRD `VulnerabilityReport` vía `kubectl` | Instala **Trivy Operator** (Aqua Security) **acotado al namespace `default`** (`targetNamespaces="default"`) y con `ignoreUnfixed=true` para detectar vulnerabilidades sin saturar la RAM del equipo. | [Blindando Kubernetes](https://github.com/edwinbermudez91/blindando-kubernetes) |

> [!NOTE]
> **Selector de versiones (últimas 3 curadas + manual):**
> En modo interactivo (`personalizado` o `[5] Instalar componente`), puedes elegir entre **3 versiones probadas** (con `[1]` recomendada del curso por defecto) o escribir una manual. También puedes fijarlas por CLI:
>
> | Producto | Bandera CLI | `[1]` Recomendada | `[2]` Alternativa | `[3]` Previa |
> | :--- | :--- | :--- | :--- | :--- |
> | **Kubernetes (Kind)** | `--k8s-version` | `v1.36.4` | `v1.35.8` | `v1.34.11` |
> | **Cilium** | `--cilium-version` | `1.20.5` | `1.20.4` | `1.20.3` |
| **Calico** | `--calico-version` | `v3.33.1` | `v3.32.4` | `v3.32.3` |
> | **Gateway API** | `--gateway-version` | `v1.6.3` | `v1.7.0` | `v1.7.1` |
> | **metrics-server** | `--metrics-version` | `v0.9.2` | `v0.9.1` | `v0.9.0` |
> | **Headlamp** | `--headlamp-version` | `0.46.0` | `0.45.0` | `0.44.0` |
> | **Prometheus / Grafana** | `--prometheus-version` | `94.2.0` | `94.1.0` | `94.0.0` |
> | **Argo CD** | `--argocd-version` | `v3.6.7` | `v3.5.13` | `v3.4.19` |
> | **Harbor (chart)** | `--harbor-version` | `1.20.0` | `1.19.5` | `1.18.6` |
> | **Trivy Operator (chart)** | `--trivy-version` | `0.39.0` | `0.38.1` | `0.37.0` |

> [!NOTE]
> **Variables de entorno, caché y autocompletado:**
> - `GRAFANA_PASSWORD` — contraseña admin de Grafana al instalar `prometheus`/`grafana`.
> - `HARBOR_PASSWORD` — contraseña admin de Harbor al instalar `harbor`.
> - `NO_COLOR=1` — desactiva colores ANSI y el modo Gum.
> - `KUBECAFE_NO_UPDATE_CHECK=1` — omite la comprobación silenciosa de nueva versión al abrir el menú.
> - `--output RUTA` — indica dónde guardar el informe de `export-diagnostics`.
> - `--cache-dir DIR` *(o `KUBECAFE_CACHE_DIR`)* — guarda/reutiliza manifiestos y charts descargados (modo offline/talleres).
> - Autocompletado en terminal: `eval "$(./setup-lab.sh completion zsh)"` *(o `bash`)*.

#### 6. Preferencias persistentes (`config`)

Guarda tus opciones habituales en **`~/.config/kubecafe/config`** (100% opcional; cualquier bandera CLI tiene prioridad sobre el archivo):

```bash
# Ver configuración actual
bash setup-lab.sh config

# Cambiar valores por defecto
bash setup-lab.sh config --set-name mi-lab --set-profile completo --set-cni calico
bash setup-lab.sh config --set-cache-dir "$HOME/.cache/kubecafe"

# Volver a los valores por defecto del curso
bash setup-lab.sh config --reset
```

| Clave | Qué controla | Valor por defecto |
| :--- | :--- | :--- |
| **`cluster`** | Nombre por defecto del clúster (sin escribir `--name`) | `kubecafe` |
| **`profile`** | Perfil por defecto (`basico`, `completo`, `personalizado`) | `completo` |
| **`cni`** | CNI por defecto (`cilium`, `calico`, `kindnet`) | `cilium` |
| **`cache_dir`** | Carpeta local para reutilizar manifiestos y charts de Helm | *(sin caché)* |

> **Conservación de prácticas:** repetir `create` valida tu perfil sin borrar recursos. El ConfigMap `kube-system/kubecafe-lab` guarda lo esperado. Los registros locales se guardan en `${XDG_STATE_HOME:-$HOME/.local/state}/kubecafe`; para compartir ayuda usa siempre **`./setup-lab.sh export-diagnostics`**.

#### 5. Acceso a Headlamp

Ejecuta `./setup-lab.sh headlamp` (u opción **`[7]`**) y sigue los 2 comandos que imprime: túnel en una terminal y token temporal en otra. Abre [http://localhost:8080](http://localhost:8080) *(o la IP de LoadBalancer si usas `docker-mac-net-connect` / OrbStack / Linux)* y pega el token *(no lo compartas en capturas ni PRs)*.

> [!TIP]
> **🍏 macOS con Docker Desktop:** si quieres abrir la IP del `LoadBalancer` (`http://172.18.x.x`) directo en tu navegador, instala **`docker-mac-net-connect`** (o usa OrbStack / `port-forward`):
> ```bash
> brew install chipmk/tap/docker-mac-net-connect
> sudo brew services restart chipmk/tap/docker-mac-net-connect
> ```

---

> 🧭 **Navegación:** ↩️ [Elegir opción](./README.md) · 🏠 [Inicio](../../README.md) · [Ver Opción 2: Instalación Manual ➡️](./guia-instalacion-manual.md)

