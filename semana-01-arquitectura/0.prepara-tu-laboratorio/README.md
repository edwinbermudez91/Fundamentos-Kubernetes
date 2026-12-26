# ![🛠️ Prepara tu Laboratorio de Kubernetes — Semana 01](../../recursos/titulos/readme-prepara-tu-laboratorio-de-kubernetes-seman-012f0e1503.svg)

> 🧭 **Navegación:** ↩️ [Semana 01](../README.md) · 🏠 [Inicio](../../README.md) · [Siguiente: Ejemplos ➡️](../1.ejemplos/README.md)

¡Bienvenido a la guía de alistamiento de tu entorno local! Aquí dejarás listas las herramientas esenciales de todo ingeniero Cloud Native: **`kubectl`**, **`kind`**, **`kubectx` / `kubens`**, **`k9s`**, **`stern`** y **`Headlamp`**.

> [!TIP]
> **¿No puedes instalar Docker o Kind en tu computador?**  
> Si tu equipo tiene recursos limitados de RAM/CPU o restricciones en tu sistema operativo, puedes practicar de forma 100% gratuita desde tu navegador con terminales interactivas en la nube:
> * 🧪 **iximiuz Labs (Playgrounds de Linux, Docker y K8s):** [labs.iximiuz.com](https://labs.iximiuz.com/)
> * 🐳 **Laboratorios de Docker:** [KodeKloud Studio — Docker Labs](https://kodekloud.com/studio/labs/docker)
> * ☸️ **Laboratorios de Kubernetes:** [KodeKloud Studio — Kubernetes Labs](https://kodekloud.com/studio/labs/kubernetes)

---

## 📑 Índice Rápido

* [🚀 Opción 1 (Recomendada): Setup Automático en 1 Comando (`setup-lab.sh`)](#-opción-1-recomendada-setup-automático-en-1-comando-setup-labsh)
* [🛠️ Opción 2: Instalación Manual Paso a Paso](#-opción-2-instalación-manual-paso-a-paso)
  0. [🧱 Paso 0 (Prerrequisito): Instalar Docker y Verificar Recursos](#-paso-0-prerrequisito-instalar-docker-y-verificar-recursos)
  1. [☸️ Paso 1: Instalar `kubectl`, Alias `k` y Autocompletado](#-paso-1-instalar-kubectl-alias-k-y-autocompletado)
  2. [🐳 Paso 2: ¿Qué es Kind y cómo crear tu Clúster Local?](#-paso-2-qué-es-kind-y-cómo-crear-tu-clúster-local)
  3. [🛠️ Paso 3: Personalizando tu Clúster de Kind con YAML (Multi-Nodo, Cilium y Gateway API)](#️-paso-3-personalizando-tu-clúster-de-kind-con-yaml)
  4. [🧰 Paso 4: Kit de Supervivencia CLI (`kubectx`, `kubens`, `k9s` y `stern`)](#-paso-4-kit-de-supervivencia-cli-kubectx-kubens-k9s-y-stern)
  5. [🖥️ Paso 5: Consola Visual Open Source — Headlamp](#️-paso-5-consola-visual-open-source--headlamp)

---

## 🚀 Opción 1 (Recomendada): Setup Automático en 1 Comando (`setup-lab.sh`)

¿Quieres tener todo el laboratorio listo en minutos sin crear archivos YAML ni correr comando por comando? El asistente interactivo [`setup-lab.sh`](./setup-lab.sh) crea tu clúster Kind, instala Cilium, Gateway API, LoadBalancer, `metrics-server` y Headlamp automáticamente.

### 📦 ¿Qué necesitas tener instalado antes de ejecutar el script?
Asegúrate de contar con estas herramientas (si te falta alguna, instálala primero en la [Opción 2 Manual](#-opción-2-instalación-manual-paso-a-paso) de abajo):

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

### ☕ Administrar el laboratorio con `setup-lab.sh` v1.4

Sin argumentos se abre el **menú interactivo** (si tienes instalado [**Gum**](https://github.com/charmbracelet/gum), podrás navegar con **flechas `↑↓ + Enter`**; si no, usa el menú numerado nativo en Bash). Usa `NO_COLOR=1 ./setup-lab.sh` para desactivar colores.

#### 1. Perfiles de clúster (`create` / `recreate`)

| Perfil | Workers | Qué incluye | Ideal si… |
| :--- | :-: | :--- | :--- |
| **`basico`** | `0` | Red de Kind + `metrics-server` | Tu equipo tiene **4 GB de RAM** o estás empezando |
| **`completo`** *(default)* | `2` | Cilium, Gateway API, LoadBalancer, `metrics-server` y Headlamp | Quieres todo el curso (**semanas 00–06**) |
| **`personalizado`** | Elegibles | Eliges cada componente con preguntas o banderas (`--no-lb`, `--workers 1`, etc.) | Quieres ajustar CPU/RAM a medida |

#### 2. Comandos principales

| Comando | Qué hace |
| :--- | :--- |
| `./setup-lab.sh` | Abre el menú interactivo (opciones `0–12`). |
| `./setup-lab.sh create --profile completo` | Crea el clúster (`--dry-run` simula sin cambiar nada). |
| `./setup-lab.sh prepare --week 03` | Instala **solo** lo necesario para esa semana (`00`–`06` o `final`). |
| `./setup-lab.sh verify --week 03` | Ejecuta pruebas funcionales con limpieza automática al terminar. |
| `./setup-lab.sh install --component grafana` | Instala un componente adicional (o lo repara con `repair`). |
| `./setup-lab.sh status` | Muestra nodos, servicios y cargas de `kube-system`. |
| `./setup-lab.sh doctor` *(o `diagnostico`)* | Revisa API, nodos, CoreDNS y componentes sin modificar nada. |
| `./setup-lab.sh export-diagnostics` | Genera un informe saneado (**sin nombres de clúster, IPs, rutas ni credenciales**). |
| `./setup-lab.sh headlamp` | Muestra los comandos para abrir Headlamp y pedir un token temporal. |
| `./setup-lab.sh recreate` / `delete` | Recrean o borran el clúster (piden escribir **`ELIMINAR nombre`**). |

> **Nombre del clúster:** por defecto es `kubecafe`; usa `--name OTRO` en cualquier comando para manejar varios laboratorios. Si usas `--dry-run`, ves el plan sin tocar tu equipo.

#### 3. Preparación y verificación por semanas

```bash
./setup-lab.sh prepare --week 03
./setup-lab.sh verify --week 03
```

| Semana | Qué prepara y verifica |
| :-: | :--- |
| **`00` · Docker** | Docker Engine, BuildKit, red bridge y persistencia en volumen (limpieza automática) |
| **`01` · Arquitectura** | Nodos Ready, CoreDNS, Headlamp y resolución DNS desde un Pod temporal |
| **`02` · Deployments** | Nodos Ready, `metrics-server` y CoreDNS |
| **`03` · Networking** | Cilium CNI, CRDs de Gateway API, `LoadBalancer` IPPool y CoreDNS |
| **`04` · Storage** | `StorageClass` por defecto y creación/borrado de PVC temporal |
| **`05` · Seguridad** | Cilium (`NetworkPolicy`), `metrics-server` y RBAC (`auth can-i`) |
| **`06` · Helm** | Helm CLI + `helm lint` y `helm template` sobre `kubecafe-chart` |
| **`final`** | Prometheus, Grafana, Argo CD, Harbor y Trivy Operator |

#### 4. Componentes instalables y reparables

```bash
./setup-lab.sh install --component prometheus
./setup-lab.sh install --component argocd
./setup-lab.sh install --component harbor
./setup-lab.sh install --component trivy
./setup-lab.sh repair  --component metrics-server
```

| Componente | Namespace | Qué instala / para qué sirve | Versión / Repo relacionado |
| :--- | :--- | :--- | :--- |
| **`cilium`** | `kube-system` | CNI eBPF + Gateway API CRDs + `NetworkPolicy` | v1.20.5 · Gateway API v1.6.3 |
| **`loadbalancer`** | `kube-system` | `CiliumLoadBalancerIPPool` + `L2AnnouncementPolicy` *(requiere Cilium)* | Incluido en Cilium |
| **`metrics-server`** | `kube-system` | Habilita `kubectl top nodes` / `pods` en Kind | v0.9.2 |
| **`headlamp`** | `kube-system` | Consola web visual con rol de lectura `view` | v0.46.0 |
| **`prometheus`** | `monitoring` | Recolección de métricas (`kube-prometheus-stack`, sin Alertmanager) | [Labs Observabilidad](https://github.com/edwinbermudez91/labs-observabilidad) |
| **`grafana`** | `monitoring` | Dashboards (`NodePort :30300`, comparte release con Prometheus) | [Labs Observabilidad](https://github.com/edwinbermudez91/labs-observabilidad) |
| **`argocd`** | `argocd` | GitOps continuo sobre tu Fork de GitHub | [Argo CD CAPA](https://github.com/edwinbermudez91/argocd) |
| **`harbor`** | `harbor` | Registry OCI privado (`NodePort :30002`, Trivy integrado) | [Proyecto Final](../../proyecto-final/registry/install-harbor.md) |
| **`trivy`** | `trivy-system` | `trivy-operator` acotado a `default` (bajo consumo de RAM) | [Blindando Kubernetes](https://github.com/edwinbermudez91/blindando-kubernetes) |

> **Conservación de prácticas:** repetir `create` valida tu perfil sin borrar recursos. El ConfigMap `kube-system/kubecafe-lab` guarda lo esperado. Los registros locales se guardan en `${XDG_STATE_HOME:-$HOME/.local/state}/kubecafe`; para compartir ayuda usa siempre **`./setup-lab.sh export-diagnostics`**.

#### 5. Acceso a Headlamp

Ejecuta `./setup-lab.sh headlamp` y sigue los 2 comandos que imprime (túnel en una terminal y token temporal en otra). Abre [http://localhost:8080](http://localhost:8080) y pega el token *(no lo compartas en capturas ni PRs)*.

> [!TIP]
> **🍏 macOS con Docker Desktop:** si quieres abrir la IP del `LoadBalancer` (`http://172.18.x.x`) directo en tu navegador, instala **`docker-mac-net-connect`** (o usa OrbStack / `port-forward`):
> ```bash
> brew install chipmk/tap/docker-mac-net-connect
> sudo brew services restart chipmk/tap/docker-mac-net-connect
> ```

---

## 🛠️ Opción 2: Instalación Manual Paso a Paso
*(Usa esta sección únicamente si necesitas instalar `docker`, `kubectl`, `kind` o `helm` desde cero, o si prefieres crear y configurar cada componente manualmente).*

## 🧱 Paso 0 (Prerrequisito): Instalar Docker y Verificar Recursos

Como usaremos **Kind** (*Kubernetes in Docker*), cada nodo de nuestro clúster correrá como un contenedor. Por lo tanto, **es indispensable tener Docker instalado y en ejecución** antes de continuar.

### 🖥️ Requisitos recomendados de tu equipo para el laboratorio
* **CPU:** Mínimo 2 vCPUs asignadas a Docker (recomendado **4 vCPUs**).
* **Memoria RAM:** Mínimo **4 GB de RAM** libres para Docker (recomendado **6 GB a 8 GB** para clústeres multi-nodo con Cilium o Gateway API).
* **Disco:** Al menos **15 GB** de espacio libre para descargar las imágenes de los nodos e imágenes de contenedores.

---

### 📦 Cómo instalar Docker según tu Sistema Operativo

<details open>
<summary><img src="../../recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>🍏 macOS (Docker Desktop, OrbStack o Colima)</b></summary>
<br>

* **Opción A — Docker Desktop (Oficial):**
  ```bash
  brew install --cask docker
  ```
  *(O descárgalo desde [docs.docker.com/desktop/setup/install/mac-install/](https://docs.docker.com/desktop/setup/install/mac-install/)).* Luego abre la aplicación **Docker** desde tus Aplicaciones y espera a que el ícono de la ballena indique *Engine running*.

* **Opción B — OrbStack (Alternativa ultra ligera y rápida para Mac):**
  ```bash
  brew install --cask orbstack
  ```
</details>

<details>
<summary><img src="../../recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>🪟 Windows (Docker Desktop + WSL 2)</b></summary>
<br>

1. Asegúrate de tener activado **WSL 2** abriendo PowerShell como Administrador:
   ```powershell
   wsl --install
   ```
2. Instala **Docker Desktop**:
   ```powershell
   winget install -e --id Docker.DockerDesktop
   ```
   *(O descárgalo desde [docs.docker.com/desktop/setup/install/windows-install/](https://docs.docker.com/desktop/setup/install/windows-install/)).*
3. Abre **Docker Desktop**, ve a **Settings → Resources → WSL Integration** y activa la integración con tu distribución de Ubuntu/WSL.
</details>

<details>
<summary><img src="../../recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>🐧 Linux (Docker Engine Oficial — Ubuntu / Debian / Fedora)</b></summary>
<br>

1. Instala **Docker Engine** usando el script oficial de conveniencia o desde los repositorios oficiales ([docs.docker.com/engine/install/](https://docs.docker.com/engine/install/)):
   ```bash
   curl -fsSL https://get.docker.com -o get-docker.sh
   sudo sh get-docker.sh
   rm get-docker.sh
   ```
2. **¡Muy importante en Linux!** Agrega tu usuario al grupo `docker` para no tener que usar `sudo` en cada comando (Kind lo requiere):
   ```bash
   sudo usermod -aG docker $USER
   newgrp docker
   ```
</details>

### ✅ Verifica que Docker esté listo y corriendo
Ejecuta ambos comandos en tu terminal; si ambos responden sin errores, ya cumpliste el prerrequisito:
```bash
docker --version
docker ps
```

---

## ☸️ Paso 1: Instalar `kubectl`, Alias `k` y Autocompletado

**`kubectl`** (*Kube Control*) es la herramienta oficial de línea de comandos de Kubernetes. Es el "control remoto" con el que te comunicas con el **API Server** del clúster para desplegar Pods, inspeccionar logs y diagnosticar problemas.

### 📚 Documentación Oficial de Kubernetes (Guárdala en tus favoritos)
* 🌐 **Documentación Principal de Kubernetes (Español):** [https://kubernetes.io/es/docs/home/](https://kubernetes.io/es/docs/home/)
* 🛠️ **Guía Oficial de Instalación de Herramientas (`kubectl`):** [https://kubernetes.io/es/docs/tasks/tools/](https://kubernetes.io/es/docs/tasks/tools/)
* ⚡ **Cheat Sheet Oficial de `kubectl` (Referencia Rápida y Autocompletado):** [https://kubernetes.io/es/docs/reference/kubectl/cheatsheet/](https://kubernetes.io/es/docs/reference/kubectl/cheatsheet/)
* 📖 **Referencia de Comandos `kubectl`:** [https://kubernetes.io/docs/reference/kubectl/](https://kubernetes.io/docs/reference/kubectl/)

---

### 💻 Cómo instalar `kubectl` según tu Sistema Operativo

<details open>
<summary><img src="../../recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>🍏 macOS (Homebrew o Binario Oficial)</b></summary>
<br>

**Opción A — Con Homebrew (Recomendada):**
```bash
brew install kubectl
```

**Opción B — Descarga directa del binario oficial (Apple Silicon M1/M2/M3/M4):**
```bash
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/darwin/arm64/kubectl"
chmod +x ./kubectl
sudo mv ./kubectl /usr/local/bin/kubectl
```
</details>

<details>
<summary><img src="../../recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>🐧 Linux (Ubuntu / Debian / Fedora / Binario Oficial)</b></summary>
<br>

**Opción A — Descarga directa del binario oficial (x86_64 / AMD64):**
```bash
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl
rm kubectl
```
*(Si usas arquitectura ARM64 en Linux, cambia `linux/amd64` por `linux/arm64`).*

**Opción B — Con paquete `apt` (Ubuntu / Debian):**
```bash
sudo apt-get update
sudo apt-get install -y apt-transport-https ca-certificates curl gnupg
curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.32/deb/Release.key | sudo gpg --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
echo 'deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v1.32/deb/ /' | sudo tee /etc/apt/sources.list.d/kubernetes.list
sudo apt-get update
sudo apt-get install -y kubectl
```
</details>

<details>
<summary><img src="../../recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>🪟 Windows (Winget, Chocolatey o PowerShell)</b></summary>
<br>

Abre **PowerShell como Administrador** y ejecuta una de las siguientes opciones:

```powershell
# Opción A: Con Windows Package Manager (Winget)
winget install -e --id Kubernetes.kubectl

# Opción B: Con Chocolatey
choco install kubernetes-cli
```
*(Nota: Si ya tienes instalado **Docker Desktop** en Windows o macOS, `kubectl` ya viene incluido automáticamente).*
</details>

---

### ⌨️ Verificar la instalación, configurar el alias `k` y activar el Autocompletado (`Tab`)

Comprueba primero que el cliente de `kubectl` esté instalado:
```bash
kubectl version --client
```

> [!TIP]
> **¿Por qué configurar el autocompletado y el alias `k`?**  
> En lugar de escribir `kubectl describe deployment mi-aplicacion-super-larga -n kube-system`, podrás escribir `k desc<TAB> deploy<TAB> mi-<TAB> -n kube-<TAB>` y la tecla **`Tab`** completará automáticamente los subcomandos, los tipos de recursos y hasta los nombres reales de tus Pods vivos en el clúster. ¡Es el primer paso que todo ingeniero configura en certificaciones como **CKA / CKAD / CKS**!

Selecciona tu terminal y ejecuta el bloque correspondiente para dejar **el autocompletado de `kubectl` + el alias `k` con autocompletado** configurados de forma permanente:

<details open>
<summary><img src="../../recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>🐚 Zsh (Por defecto en macOS y muy común en Linux)</b></summary>
<br>

```zsh
cat << 'EOF' >> ~/.zshrc

# --- Autocompletado de kubectl y alias k ---
autoload -Uz compinit
compinit
source <(kubectl completion zsh)
alias k=kubectl
compdef __start_kubectl k
EOF

source ~/.zshrc
```
</details>

<details>
<summary><img src="../../recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>🐚 Bash (Por defecto en Linux Ubuntu / Debian / WSL / Git Bash)</b></summary>
<br>

1. Asegúrate de tener instalado el paquete `bash-completion` (en Linux):
```bash
sudo apt-get update && sudo apt-get install -y bash-completion
```

2. Agrega el autocompletado y el alias `k` a tu `~/.bashrc`:
```bash
cat << 'EOF' >> ~/.bashrc

# --- Autocompletado de kubectl y alias k ---
source <(kubectl completion bash)
alias k=kubectl
complete -o default -F __start_kubectl k
EOF

source ~/.bashrc
```
</details>

<details>
<summary><img src="../../recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>🪟 PowerShell (Windows)</b></summary>
<br>

Ejecuta en PowerShell para agregar el alias `k` y el autocompletado a tu perfil (`$PROFILE`):
```powershell
if (!(Test-Path -Path $PROFILE)) { New-Item -ItemType File -Path $PROFILE -Force }

Add-Content -Path $PROFILE -Value @'

# --- Autocompletado de kubectl y alias k ---
Set-Alias -Name k -Value kubectl
kubectl completion powershell | Out-String | Invoke-Expression
Register-ArgumentCompleter -CommandName 'k' -ScriptBlock $__kubectlCompleterBlock
'@

. $PROFILE
```
</details>

**¡Pruébalo!** Escribe en tu terminal `k get no` y presiona la tecla **`Tab`**: verás cómo se autocompleta a `k get nodes`.

---

## 🐳 Paso 2: ¿Qué es Kind y cómo crear tu Clúster Local?

**Kind** significa **K**ubernetes **in** **D**ocker ([kind.sigs.k8s.io](https://kind.sigs.k8s.io/)).

Tradicionalmente, para tener un clúster de Kubernetes en tu computador necesitabas crear varias máquinas virtuales pesadas que consumían toda tu memoria RAM. **Kind hace trampa (de la buena):** simula cada servidor de Kubernetes (*Nodo*) usando un simple contenedor de Docker. Es súper rápido, ligero y se borra en segundos sin dejar basura en tu sistema.

### 📦 Cómo instalar Kind rápidamente

* **macOS:** `brew install kind`
* **Windows (PowerShell):** `winget install Kubernetes.kind` o `choco install kind`
* **Linux:**
  ```bash
  [ $(uname -m) = x86_64 ] && curl -Lo ./kind https://kind.sigs.k8s.io/dl/v0.27.0/kind-linux-amd64
  [ $(uname -m) = aarch64 ] && curl -Lo ./kind https://kind.sigs.k8s.io/dl/v0.27.0/kind-linux-arm64
  chmod +x ./kind && sudo mv ./kind /usr/local/bin/kind
  ```

### ⚡ Comandos básicos de Kind que usarás todos los días

```bash
# 1. Crear un clúster sencillo (1 solo nodo) con nombre personalizado
kind create cluster --name cnm-lab

# 2. Ver cuántos clústeres de Kind tienes creados
kind get clusters

# 3. Crear un clúster personalizado usando un archivo YAML (¡Lo haremos abajo!)
kind create cluster --name cnm-pro --config semana-01-arquitectura/0.prepara-tu-laboratorio/kind-multinode.yaml

# 4. Borrar un clúster cuando termines de practicar (libera tu RAM)
kind delete cluster --name cnm-lab
```

---

## 🛠️ Paso 3: Personalizando tu Clúster de Kind con YAML

Por defecto, Kind crea un solo servidor que hace de jefe (*Control Plane*) y obrero (*Worker*) al mismo tiempo. En esta carpeta tienes plantillas YAML para crear clústeres como en el mundo real:

<details>
<summary><img src="../../recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>📄 1. Clúster Multi-Nodo Estándar (1 Cerebro + 2 Obreros) — <code>kind-multinode.yaml</code></b></summary>
<br>

Ideal para ver cómo Kubernetes reparte tus Pods en distintos servidores usando el CNI estándar de Kind (`kindnet`). Funciona directamente de la caja sin pasos adicionales:

```yaml
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
nodes:
  # El cerebro del clúster (Control Plane)
  - role: control-plane
  # Los servidores obreros donde correrán tus aplicaciones
  - role: worker
  - role: worker
```

**Cómo crearlo:**
```bash
kind create cluster --name cnm-multinodo --config semana-01-arquitectura/0.prepara-tu-laboratorio/kind-multinode.yaml
```
*En unos segundos todos tus nodos estarán automáticamente en estado `Ready`.*
</details>

<details>
<summary><img src="../../recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>🐝 2. Clúster Multi-Nodo con Cilium CNI (1 Cerebro + 2 Obreros) — <code>kind-cilium.yaml</code></b></summary>
<br>

**Cilium** es un plugin de red (CNI) de última generación impulsado por **eBPF** (tecnología que inyecta programas seguros directamente en el kernel de Linux sin tocar el código fuente). Proporciona conectividad de red de altísimo rendimiento, seguridad avanzada y observabilidad profunda para tus Pods.

### Manifiesto de Kind (`kind-cilium.yaml`):

```yaml
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4

# Deshabilitamos el CNI por defecto (kindnet) para que Cilium tome el control
networking:
  disableDefaultCNI: true
  # Opcional: Reemplazo completo de kube-proxy mediante eBPF
  # kubeProxyMode: "none"

nodes:
  # El cerebro del clúster (Control Plane)
  - role: control-plane
  # Servidores obreros donde correrán los Pods y el agente de Cilium
  - role: worker
  - role: worker
```

### Paso a paso para crearlo e instalar Cilium:

#### 1. Crear el clúster con Kind:
```bash
kind create cluster --name cnm-cilium --config semana-01-arquitectura/0.prepara-tu-laboratorio/kind-cilium.yaml
```

> [!NOTE]
> **¿Por qué los nodos arrancan en estado `NotReady`?**  
> Al desactivar el CNI por defecto (`disableDefaultCNI: true`), los nodos no tienen un proveedor de red asignado aún. Es completamente normal que `kubectl get nodes` muestre `NotReady` hasta que Cilium quede instalado y asigne las redes a cada nodo.

#### 2. Instalar el CLI de Cilium (o usar Helm):

* **En macOS (Homebrew):**
  ```bash
  brew install cilium-cli
  ```
* **En Linux:**
  ```bash
  CILIUM_CLI_VERSION=$(curl -s https://raw.githubusercontent.com/cilium/cilium-cli/main/stable.txt)
  CLI_ARCH=amd64
  if [ "$(uname -m)" = "arm64" ]; then CLI_ARCH=arm64; fi
  curl -L --fail --remote-name-all https://github.com/cilium/cilium-cli/releases/download/${CILIUM_CLI_VERSION}/cilium-linux-${CLI_ARCH}.tar.gz
  sudo tar xzvfC cilium-linux-${CLI_ARCH}.tar.gz /usr/local/bin
  rm cilium-linux-${CLI_ARCH}.tar.gz
  ```
* *(Alternativa con Helm si no usas cilium-cli):*
  ```bash
  helm repo add cilium https://helm.cilium.io/
  helm repo update
  helm install cilium cilium/cilium --namespace kube-system
  ```

#### 3. Desplegar Cilium en el clúster:
```bash
cilium install
```

#### 4. Validar que todo esté verde (`Ready`):
```bash
# Espera a que los pods de Cilium estén listos
cilium status --wait

# Revisa tus nodos: ¡ahora todos deben estar en Ready!
kubectl get nodes
```

> [!TIP]
> Puedes validar la conectividad interna completa entre Pods ejecutando:
> ```bash
> cilium connectivity test
> ```

</details>

<details>
<summary><img src="../../recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>🌐 3. Clúster listo para Gateway API / Ingress (Puertos 80 y 443 abiertos) — <code>kind-gateway.yaml</code></b></summary>
<br>

Ideal para la **Semana 3 (Redes con Gateway API)**. Conecta los puertos `80` y `443` de tu computador directamente con el clúster para exponer tus `Gateway` y `HTTPRoute` en el navegador sin usar `port-forward`:

```yaml
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
nodes:
  - role: control-plane
    kubeadmConfigPatches:
      - |
        kind: InitConfiguration
        nodeRegistration:
          kubeletExtraArgs:
            node-labels: "ingress-ready=true"
    extraPortMappings:
      - containerPort: 80
        hostPort: 80
        protocol: TCP
      - containerPort: 443
        hostPort: 443
        protocol: TCP
  - role: worker
```
**Cómo crearlo:**
```bash
kind create cluster --name cnm-redes --config semana-01-arquitectura/0.prepara-tu-laboratorio/kind-gateway.yaml
```
</details>

---

## 🧰 Paso 4: Kit de Supervivencia CLI (`kubectx`, `kubens`, `k9s` y `stern`)

Cuando tienes varios clústeres (`cnm-lab`, `cnm-cilium`, o el clúster del trabajo) y decenas de Pods ejecutándose al mismo tiempo, escribir comandos largos de `kubectl` es lento y propenso a errores.

Aquí tienes el resumen y la guía detallada de las **4 herramientas de terminal imprescindibles**:

| Herramienta | ¿Para qué sirve en palabras sencillas? | Comando rápido |
| :--- | :--- | :--- |
| **[kubectx](https://github.com/ahmetb/kubectx)** | **El control remoto de clústeres.** Cambia de un clúster (contexto) a otro en 1 segundo. | `kubectx kind-cnm-lab` |
| **[kubens](https://github.com/ahmetb/kubectx)** | **El selector de Namespaces.** Se instala junto con `kubectx` y te ahorra escribir `-n <namespace>` en cada comando. | `kubens kube-system` |
| **[k9s](https://k9scli.io/)** | **El panel de control interactivo en tu terminal.** Explora Pods, logs, eventos y shells con atajos de teclado. | `k9s` |
| **[stern](https://github.com/stern/stern)** | **El megáfono de logs multi-Pod.** Muestra los logs en vivo de varios Pods/contenedores a la vez diferenciados por colores. | `stern mi-app` |

---

### 🔀 1. `kubectx` y `kubens` — El control remoto de Clústeres y Namespaces

Normalmente, para cambiar de clúster o de namespace por defecto con `kubectl` tendrías que escribir comandos larguísimos como:
`kubectl config use-context kind-cnm-lab` o `kubectl config set-context --current --namespace=kube-system`.

Con **`kubectx`** y **`kubens`** ([github.com/ahmetb/kubectx](https://github.com/ahmetb/kubectx)) lo haces en una sola palabra.

#### 📦 Cómo instalar `kubectx` y `kubens`:

* **🍏 macOS (Homebrew):**
  ```bash
  brew install kubectx
  ```
* **🐧 Linux (Ubuntu / Debian / Git Clone):**
  ```bash
  # En Ubuntu 22.04+ / Debian:
  sudo apt update && sudo apt install -y kubectx

  # O instalación universal en cualquier distro Linux:
  sudo git clone https://github.com/ahmetb/kubectx /opt/kubectx
  sudo ln -s /opt/kubectx/kubectx /usr/local/bin/kubectx
  sudo ln -s /opt/kubectx/kubens /usr/local/bin/kubens
  ```
* **🪟 Windows (Winget / Chocolatey):**
  ```powershell
  winget install ahmetb.kubectx
  winget install ahmetb.kubens
  # O con Chocolatey: choco install kubectx kubens
  ```

#### 🚀 Cómo usar `kubectx` (Cambiar de Clúster):
```bash
# 1. Ver todos tus clústeres disponibles (resalta el actual)
kubectx

# 2. Cambiar al clúster de laboratorio 'kind-cnm-lab'
kubectx kind-cnm-lab

# 3. Volver rápidamente al clúster en el que estabas antes (como 'cd -')
kubectx -

# 4. Ponerle un apodo corto a un clúster con nombre largo
kubectx lab=kind-cnm-lab
```

#### 🚀 Cómo usar `kubens` (Cambiar de Namespace activo):
```bash
# 1. Ver todos los namespaces del clúster actual
kubens

# 2. Cambiar al namespace 'kube-system' (ahora 'kubectl get pods' consulta kube-system directamente)
kubens kube-system

# 3. Volver al namespace anterior (por ejemplo, 'default')
kubens -
```

---

### 🐶 2. `k9s` — El Panel de Control Interactivo en tu Terminal

**[k9s](https://k9scli.io/)** transforma tu terminal en un dashboard en vivo. Te permite navegar por tus Pods, Nodos, Deployments y Services usando el teclado, ver el consumo de CPU/RAM, leer logs en vivo o abrir una consola dentro de un contenedor con una sola tecla.

#### 📦 Cómo instalar `k9s`:

* **🍏 macOS (Homebrew):**
  ```bash
  brew install derailed/k9s/k9s
  ```
* **🐧 Linux (Binario Oficial / Homebrew / Pacman):**
  ```bash
  # Descarga e instala el paquete .deb oficial (Ubuntu/Debian amd64):
  wget https://github.com/derailed/k9s/releases/latest/download/k9s_linux_amd64.deb
  sudo apt install ./k9s_linux_amd64.deb && rm k9s_linux_amd64.deb
  ```
* **🪟 Windows (Winget / Chocolatey):**
  ```powershell
  winget install Derailed.k9s
  # O con Chocolatey: choco install k9s
  ```

#### ⌨️ Cómo usar `k9s` y atajos esenciales:
Ejecuta en tu terminal:
```bash
k9s
```

Una vez dentro de `k9s`, usa estos atajos de teclado:
| Tecla / Comando | Acción dentro de `k9s` |
| :---: | :--- |
| **`0`** | Ver Pods de **todos** los namespaces (`all`). |
| **`:pods`** o **`:po`** + `Enter` | Ir a la vista de **Pods**. |
| **`:nodes`** o **`:no`** + `Enter` | Ir a la vista de **Nodos** del clúster. |
| **`:ns`** + `Enter` | Ir a la vista de **Namespaces** y presiona `Enter` para entrar a uno. |
| **`l`** *(letra L)* | Ver los **Logs** en vivo del Pod seleccionado (`Esc` para regresar). |
| **`d`** | Hacer un **`describe`** del recurso seleccionado. |
| **`s`** | Abrir una **Shell interactiva (`sh`/`bash`)** dentro del contenedor seleccionado. |
| **`y`** | Ver el manifiesto **YAML** del recurso. |
| **`Ctrl + d`** | Eliminar el Pod o recurso seleccionado (con confirmación). |
| **`:q`** + `Enter` | Salir de `k9s`. |

---

### 📢 3. `stern` — El Megáfono de Logs Multi-Pod en Tiempo Real

Cuando tienes un Deployment con 5 réplicas de tu aplicación, `kubectl logs <nombre-pod>` te obliga a revisar Pod por Pod para encontrar un error. **[stern](https://github.com/stern/stern)** te permite hacer *tail* de los logs de **todos los Pods y contenedores que coincidan con un nombre o etiqueta al mismo tiempo**, asignándole un color distinto a cada Pod.

#### 📦 Cómo instalar `stern`:

* **🍏 macOS (Homebrew):**
  ```bash
  brew install stern
  ```
* **🐧 Linux (Binario Oficial):**
  ```bash
  STERN_VERSION=$(curl -s https://api.github.com/repos/stern/stern/releases/latest | grep tag_name | cut -d '"' -f 4 | sed 's/v//')
  curl -Lo stern.tar.gz "https://github.com/stern/stern/releases/download/v${STERN_VERSION}/stern_${STERN_VERSION}_linux_amd64.tar.gz"
  tar -xzf stern.tar.gz stern
  sudo mv stern /usr/local/bin/ && rm stern.tar.gz
  ```
* **🪟 Windows (Winget / Chocolatey):**
  ```powershell
  winget install stern.stern
  # O con Chocolatey: choco install stern
  ```

#### 🚀 Ejemplos prácticos de uso con `stern`:
```bash
# 1. Ver en vivo los logs de todos los Pods cuyo nombre contenga 'hola' o 'nginx'
stern hola

# 2. Ver los logs de TODOS los Pods del namespace actual al mismo tiempo
stern .

# 3. Ver los logs de todos los Pods de Cilium en el namespace kube-system
stern cilium -n kube-system

# 4. Ver solo los logs de los últimos 5 minutos y filtrar por etiqueta (label)
stern -l app=backend --since 5m
```

---

## 🖥️ Paso 5: Consola Visual Open Source — Headlamp

Si además de la terminal quieres inspeccionar tu clúster desde una interfaz gráfica moderna en tu navegador o escritorio, te recomendamos **[Headlamp](https://headlamp.dev/)**, la consola visual open source respaldada oficialmente por **Kubernetes SIGs**.

> 📖 **Guía completa con las 3 modalidades (Escritorio, Helm en el Clúster y Docker):**  
> Revisa el paso a paso detallado en [**`semana-01-arquitectura/headlamp.md`**](../headlamp.md).

### ⚡ Opción A: Instalar Headlamp como App de Escritorio (La más rápida)
Lee automáticamente tu archivo `~/.kube/config` sin necesidad de crear recursos ni tokens manuales:
* **🍏 macOS:** `brew install --cask headlamp`
* **🪟 Windows:** `winget install Headlamp.Headlamp`
* **🐧 Linux:** `flatpak install flathub io.headlamp.Headlamp` *(o descarga desde [GitHub Releases](https://github.com/kubernetes-sigs/headlamp/releases))*

### 🚀 Opción B: Desplegar Headlamp dentro del Clúster con Helm

1. **Añadir el repositorio de Helm e instalar Headlamp en `kube-system`:**
   ```bash
   helm repo add headlamp https://kubernetes-sigs.github.io/headlamp/
   helm repo update
   helm install headlamp headlamp/headlamp --version 0.46.0 --namespace kube-system --set service.type=NodePort --set clusterRoleBinding.clusterRoleName=view
   ```

2. **Esperar a que Headlamp esté disponible**
   ```bash
   kubectl -n kube-system rollout status deployment/headlamp --timeout=180s
   ```

3. **Solicitar un token temporal de lectura**
   ```bash
   kubectl -n kube-system create token headlamp --duration=2h
   ```

4. **Abrir la consola en tu navegador:**
   * **Vía Port-Forward (Universal en macOS / Windows / Linux):**
     ```bash
     kubectl port-forward -n kube-system svc/headlamp 8000:80
     ```
     Ingresa a **[http://localhost:8000](http://localhost:8000)** y pega el token del paso anterior.
   * **Vía NodePort directo (en Linux):**
     Consulta el puerto `3XXXX` con `kubectl get svc -n kube-system headlamp` y la IP del nodo con `kubectl get nodes -o wide`, y abre `http://<IP_DEL_NODO>:<PUERTO_NODEPORT>`.

---

<div align="center">

↩️ [Semana 01](../README.md) · 🏠 [Inicio](../../README.md) · [Siguiente: Ejemplos ➡️](../1.ejemplos/README.md)

</div>
