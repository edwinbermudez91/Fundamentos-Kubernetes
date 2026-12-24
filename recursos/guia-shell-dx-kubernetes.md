# ⚡ Guía de Terminal Pro para Kubernetes (`kubectl`, alias, Starship y Krew)

> 🏠 [Inicio](../README.md) · ⬅️ [Recursos](./README.md) · 📋 [Cheat Sheet `kubectl`](./cheatsheet-kubectl.md) · 🏆 [Entregar Retos](../aportes-comunidad/soluciones-retos/README.md)

<div align="center">

[![Documentación Oficial kubectl](./insignias/botones/doc-kubectl.svg)](https://kubernetes.io/es/docs/reference/kubectl/cheatsheet/)
[![Krew Plugins](./insignias/botones/doc-krew.svg)](https://krew.sigs.k8s.io/)
[![Starship Prompt](./insignias/botones/doc-starship.svg)](https://starship.rs/)

</div>

Esta guía te ayuda a configurar tu terminal para trabajar **más rápido y con menos errores** en Kubernetes (tanto en los **Retos Rotos** como en exámenes prácticos **CKA / CKAD / CKS**).

> [!TIP]
> **¿Es tu primera vez?** No necesitas instalarlo todo. Empieza solo con el **[Nivel 0 (30 segundos, sin instalar nada)](#nivel-0)** y añade el resto cuando te sientas cómodo.

---

## 🗺️ Ruta de esta guía (elige hasta dónde llegar)

| Nivel | Qué logras | Tiempo | Ir |
| :-: | :--- | :-: | :-: |
| **0** | Escribir `k` en vez de `kubectl`, usar `Tab` y generar YAMLs con `$do` | `30 seg` | [Ir](#nivel-0) |
| **1** | Instalar utilidades visuales (`fzf`, `bat`, `jq`, `yq`, `Starship`) | `3 min` | [Ir](#paso-1) |
| **2** | Ver siempre tu **clúster y namespace** en el prompt (`Starship`) | `1 min` | [Ir](#paso-2) |
| **3** | Añadir atajos de diagnóstico (`kgp`, `kdp`, `klf`) en **Zsh o Bash** | `1 min` | [Ir](#paso-3) |
| **4** | Instalar plugins oficiales con **Krew** (`ctx`, `ns`, `neat`, `stern`, `tree`) | `3 min` | [Ir](#paso-4) |

### 🧩 ¿Qué es cada herramienta? (en español simple)

| Herramienta | ¿Para qué te sirve en el día a día? |
| :--- | :--- |
| **`alias k=kubectl`** | Escribes `k get pods` en vez de `kubectl get pods`. |
| **`kubectl completion`** | Al presionar `Tab`, la terminal completa nombres de Pods y comandos por ti. |
| **`$do`** | Atajo de `--dry-run=client -o yaml` para generar YAMLs sin crear nada en el clúster. |
| **`Starship`** | Cambia el texto de tu terminal para mostrar siempre en qué **clúster y namespace** estás. |
| **`fzf`** | Buscador interactivo (con `Ctrl+R` filtras cualquier comando viejo al instante). |
| **`bat`** | Como `cat`, pero muestra archivos YAML con **colores y números de línea**. |
| **`jq` / `yq`** | Sirven para leer y filtrar respuestas **JSON** (`jq`) o archivos **YAML** (`yq`). |
| **`Krew`** | La "tienda de plugins" oficial de `kubectl`. |
| **`ctx` / `ns`** | Te permiten cambiar de clúster (`ctx`) o namespace (`ns`) en un comando. |
| **`neat`** | Limpia campos basura (`managedFields`, `uid`, `resourceVersion`) al exportar un YAML. |
| **`stern`** | Muestra los **logs en vivo de varios Pods** a la vez con colores. |
| **`tree`** | Dibuja el árbol `Deployment → ReplicaSet → Pods` en la terminal. |

---

<a id="nivel-0"></a>

## ⚡ Nivel 0 · Configuración mínima en 30 segundos (sin instalar nada)

¿Solo quieres saber si usas **Zsh** o **Bash** y activar `k` + `Tab` + `$do`?

Primero mira qué shell usas:

```bash
echo $SHELL
```

- Si termina en **`/zsh`** (común en macOS): usa **`~/.zshrc`**.
- Si termina en **`/bash`** (común en Linux, WSL2 e **iximiuz Labs**): usa **`~/.bashrc`**.

Copia y pega **el bloque que corresponda a tu terminal**:

```bash
# Si usas Zsh (~/.zshrc):
cat << 'EOF' >> ~/.zshrc
source <(kubectl completion zsh)
alias k='kubectl'
compdef __start_kubectl k
export do="--dry-run=client -o yaml"
EOF
source ~/.zshrc
```

```bash
# Si usas Bash (~/.bashrc):
cat << 'EOF' >> ~/.bashrc
source <(kubectl completion bash)
alias k='kubectl'
complete -o default -F __start_kubectl k
export do="--dry-run=client -o yaml"
EOF
source ~/.bashrc
```

**Comprueba que funciona:**

```bash
k version --client
```

> ⬆️ [Volver al inicio de la guía](#-ruta-de-esta-guía-elige-hasta-dónde-llegar)

---

<a id="paso-1"></a>

## 🛠️ Paso 1 · Instalar herramientas (opcional)

Elige tu sistema operativo. **No necesitas instalar `kubectx` aquí si en el Paso 4 instalas `ctx`/`ns` con Krew** (son lo mismo).

<details open>
<summary><img src="./insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>🍎 macOS (con Homebrew)</b></summary>
<br>

```bash
# 1. Instalar herramientas de terminal, búsqueda y colores YAML/JSON
brew install fzf starship bat jq yq

# 2. (Opcional) Activar Ctrl+R interactivo de fzf
"$(brew --prefix)"/opt/fzf/install --key-bindings --completion --no-update-rc
```

</details>

<details>
<summary><img src="./insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>🐧 Linux (Ubuntu / Debian / WSL2)</b></summary>
<br>

```bash
# 1. Instalar herramientas base
sudo apt update && sudo apt install -y fzf bat jq curl git

# En Ubuntu/Debian el binario de bat se llama 'batcat'; creamos el alias 'bat':
mkdir -p ~/.local/bin
ln -sf /usr/bin/batcat ~/.local/bin/bat

# 2. Instalar Starship (prompt con clúster y namespace)
curl -sS https://starship.rs/install.sh | sh

# 3. Instalar yq (cambia amd64 por arm64 si usas ARM/Raspberry/Apple Silicon)
sudo wget -qO /usr/local/bin/yq https://github.com/mikefarah/yq/releases/latest/download/yq_linux_amd64
sudo chmod +x /usr/local/bin/yq
```

</details>

> ⬆️ [Volver al inicio de la guía](#-ruta-de-esta-guía-elige-hasta-dónde-llegar)

---

<a id="paso-2"></a>

## 🧭 Paso 2 · Ver tu clúster y namespace en el prompt (`Starship`)

El error más común en Kubernetes es ejecutar `kubectl delete` creyendo que estás en **Kind** cuando sigues conectado a otro clúster. Starship te lo muestra siempre en pantalla:

```text
~/Fundamentos-Kubernetes en ☕ ⛵ kind-kubecafe (default) ❯
```

1. **Crea (o reemplaza) el bloque `[kubernetes]` en `~/.config/starship.toml`:**

   ```bash
   mkdir -p ~/.config
   cat << 'EOF' > ~/.config/starship.toml
   [kubernetes]
   format = 'en [☕ ⛵ $context \($namespace\)](bold cyan) '
   disabled = false
   EOF
   ```

   *(Nota: usa `>` la primera vez para no duplicar la sección `[kubernetes]`. Si ya tienes un archivo `starship.toml` personalizado, agrega solo esas 3 líneas al final.)*

2. **Activa Starship en tu terminal:**

   ```bash
   # En Zsh:
   echo 'eval "$(starship init zsh)"' >> ~/.zshrc && source ~/.zshrc

   # En Bash:
   # echo 'eval "$(starship init bash)"' >> ~/.bashrc && source ~/.bashrc
   ```

> ⬆️ [Volver al inicio de la guía](#-ruta-de-esta-guía-elige-hasta-dónde-llegar)

---

<a id="paso-3"></a>

## ⚡ Paso 3 · Atajos rápidos de `kubectl` (Zsh o Bash)

Estos alias funcionan exactamente igual en **Zsh** y **Bash** y cubren el 90% del diagnóstico de los **Retos Rotos**:

| Alias | Comando real | Para qué sirve |
| :--- | :--- | :--- |
| `k` | `kubectl` | Comando base corto |
| `kgp` | `kubectl get pods -o wide` | Lista Pods con su IP y nodo |
| `kgd` | `kubectl get deployments -o wide` | Lista Deployments |
| `kgs` | `kubectl get services -o wide` | Lista Services y puertos |
| `kgn` | `kubectl get nodes -o wide` | Lista nodos del clúster |
| `kdp` | `kubectl describe pod` | Ver eventos y errores de un Pod |
| `klf` | `kubectl logs -f` | Seguir logs en vivo |
| `kex` | `kubectl exec -it` | Entrar a la terminal de un Pod |
| `kap` | `kubectl apply -f` | Aplicar un archivo YAML |
| `krep` | `kubectl replace --force -f` | Borrar y recrear un Pod desde YAML |

Pega este bloque en tu **`~/.zshrc`** (o **`~/.bashrc`**) y recarga con `source`:

```bash
# Atajos de diagnóstico KubeCafé (funcionan igual en Zsh y Bash)
alias kgp='kubectl get pods -o wide'
alias kgd='kubectl get deployments -o wide'
alias kgs='kubectl get services -o wide'
alias kgn='kubectl get nodes -o wide'
alias kdp='kubectl describe pod'
alias klf='kubectl logs -f'
alias kex='kubectl exec -it'
alias kap='kubectl apply -f'
alias krep='kubectl replace --force -f'
export do="--dry-run=client -o yaml"
export now="--force --grace-period=0"
```

### 💡 Ejemplo real: generar un YAML en 3 segundos con `$do`

```bash
# Crea el archivo pedidos-deployment.yaml SIN aplicarlo en el clúster:
k create deployment pedidos-demo --image=nginx:1.27-alpine --replicas=3 $do > pedidos-deployment.yaml

# Ver el YAML con colores en pantalla (requiere 'bat' del Paso 1):
k run barista-prueba --image=nginx:alpine --port=80 $do | bat -l yaml
```

> ⬆️ [Volver al inicio de la guía](#-ruta-de-esta-guía-elige-hasta-dónde-llegar)

---

<a id="paso-4"></a>

## 🧩 Paso 4 · Plugins oficiales con `Krew` (opcional)

[**Krew**](https://krew.sigs.k8s.io/) es el gestor oficial de plugins de `kubectl` (mantenido por Kubernetes SIG CLI).

### 1. Instalar Krew (macOS / Linux)

```bash
(
  set -x; cd "$(mktemp -d)" &&
  OS="$(uname | tr '[:upper:]' '[:lower:]')" &&
  ARCH="$(uname -m | sed -e 's/x86_64/amd64/' -e 's/\(arm\)\(64\)\?.*/\1\2/' -e 's/aarch64$/arm64/')" &&
  KREW="krew-${OS}_${ARCH}" &&
  curl -fsSLO "https://github.com/kubernetes-sigs/krew/releases/latest/download/${KREW}.tar.gz" &&
  tar zxvf "${KREW}.tar.gz" &&
  ./"${KREW}" install krew
)
```

### 2. Agregar Krew al `PATH` y recargar tu terminal

```bash
# En Zsh:
echo 'export PATH="${KREW_ROOT:-$HOME/.krew}/bin:$PATH"' >> ~/.zshrc && source ~/.zshrc

# En Bash:
# echo 'export PATH="${KREW_ROOT:-$HOME/.krew}/bin:$PATH"' >> ~/.bashrc && source ~/.bashrc
```

### 3. Instalar los 5 plugins más útiles

```bash
kubectl krew install ctx      # Cambiar de clúster con menú interactivo
kubectl krew install ns       # Cambiar de namespace con menú interactivo
kubectl krew install neat     # Limpiar metadatos internos al exportar un YAML
kubectl krew install stern    # Ver logs en vivo de varios Pods a la vez
kubectl krew install tree     # Ver árbol Deployment -> ReplicaSet -> Pods
```

### 🧪 Pruébalos con el ejemplo real de Semana 02

Primero aplica [`01-primer-deployment-replicas.yaml`](../semana-02-deployments/1.ejemplos/01-primer-deployment-replicas.yaml) desde la raíz del repo:

```bash
k apply -f semana-02-deployments/1.ejemplos/01-primer-deployment-replicas.yaml

# 1. Ver el árbol Deployment -> ReplicaSet -> Pods:
kubectl tree deployment cafecito-app

# 2. Ver los logs de los 3 Pods al mismo tiempo:
kubectl stern -l app=cafecito

# 3. Exportar un Pod limpio (sin metadatos internos basura):
kubectl get pod -l app=cafecito -o yaml | kubectl neat | bat -l yaml
```

> [!TIP]
> ¿Quieres confirmar que no dejaste nada colgado? Borra el ejemplo al terminar con `k delete -f semana-02-deployments/1.ejemplos/01-primer-deployment-replicas.yaml`.

---

## 📚 Documentación oficial

- **Kubernetes:** [Cheat Sheet `kubectl`](https://kubernetes.io/es/docs/reference/kubectl/cheatsheet/) · [Autocompletado Zsh](https://kubernetes.io/es/docs/tasks/tools/included/optional-kubectl-configs-zsh/) · [Autocompletado Bash](https://kubernetes.io/es/docs/tasks/tools/included/optional-kubectl-configs-bash-linux/)
- **Krew:** [Instalación oficial](https://krew.sigs.k8s.io/docs/user-guide/setup/install/) · [Catálogo de plugins](https://krew.sigs.k8s.io/plugins/)
- **Utilidades:** [Starship](https://starship.rs/guide/) · [fzf](https://github.com/junegunn/fzf) · [kubectx & kubens](https://github.com/ahmetb/kubectx)

---

<div align="center">

🏠 [Inicio](../README.md) · ⬅️ [Recursos](./README.md) · 📋 [Cheat Sheet `kubectl`](./cheatsheet-kubectl.md) · 🏆 [Entregar Retos](../aportes-comunidad/soluciones-retos/README.md)

</div>
