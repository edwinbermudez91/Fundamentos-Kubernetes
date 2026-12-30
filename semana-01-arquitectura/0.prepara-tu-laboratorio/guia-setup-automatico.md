# 🚀 Opción 1 — Setup Automático con `setup-lab.sh` (`v1.7.1`)

> 🧭 **Navegación:** ↩️ [Elegir opción](./README.md) · 🏠 [Inicio](../../README.md) · [Ver Opción 2: Instalación Manual ➡️](./guia-instalacion-manual.md)

![KubeCafé Lab Manager](https://img.shields.io/badge/Versión-v1.7.1-06B6D4?style=flat-square&logo=gnubash&logoColor=white)
![Autor](https://img.shields.io/badge/EHBC_Tecnología-@edwinbermudez91-F97316?style=flat-square)
![Compatibilidad](https://img.shields.io/badge/Compatible-v1.2_a_v1.7.1-10B981?style=flat-square)

**KubeCafé Lab Manager** ([`setup-lab.sh`](./setup-lab.sh)) es el asistente interactivo del curso en un **único archivo Bash**. Crea tu clúster local Kind, permite elegir **CNI (`Cilium`, `Calico` o `kindnet`)**, selecciona entre las **últimas 3 versiones**, prepara y valida cada **semana (`00`–`06` y `final`)**, y gestiona consolas y herramientas adicionales con tablas claras en terminal.

---

## 📑 Índice Rápido

- [1. Prerrequisitos](#-1-prerrequisitos)
- [2. Cómo ejecutarlo](#-2-cómo-ejecutarlo)
- [3. Vista previa del menú interactivo (`0–19`)](#-3-vista-previa-del-menú-interactivo-019)
- [4. Qué hace cada opción del menú](#-4-qué-hace-cada-opción-del-menú)
- [5. Perfiles de clúster y elección de CNI](#-5-perfiles-de-clúster-y-elección-de-cni)
- [6. Selector de últimas 3 versiones](#-6-selector-de-últimas-3-versiones)
- [7. Asistente por semanas (`[9]`–`[12]`)](#-7-asistente-por-semanas-912)
- [8. Componentes base y extras (`v1.4+`)](#-8-componentes-base-y-extras-v14)
  - [Práctica de Calico y MetalLB](#prueba-de-red-con-calico-y-metallb)
  - [Diez productos opcionales](#productos-opcionales-de-la-v17)
  - [Retirar y reinstalar componentes](#retirar-y-reinstalar-componentes)
- [9. Tablas de `status`, `doctor` y `access` (ejemplos reales)](#-9-tablas-de-status-doctor-y-access-ejemplos-reales)
- [10. Preferencias persistentes (`config`) y caché offline](#-10-preferencias-persistentes-config-y-caché-offline)
- [11. Recetas listas para copiar y pegar](#-11-recetas-listas-para-copiar-y-pegar)
- [12. Solución rápida de problemas](#-12-solución-rápida-de-problemas)

---

## 📦 1. Prerrequisitos

Si te falta alguna herramienta, instálala primero en la **[🛠️ Guía Manual](./guia-instalacion-manual.md)**.

| Herramienta | ¿Para qué la usa el script? | Comprueba que esté lista |
| :--- | :--- | :--- |
| **Docker** *(corriendo)* | Motor donde corren los nodos de Kind (mín. 4 GB RAM, 2 vCPUs). | `docker info >/dev/null && echo "OK"` |
| **Kind** | Crea, lista, recrea y elimina el clúster local. | `kind version` |
| **kubectl** | Aplica manifiestos, CRDs, tokens, RBAC y consultas de estado. | `kubectl version --client` |
| **Helm** | Despliega **Cilium**, **Headlamp**, **Prometheus/Grafana**, **Harbor** y **Trivy**. | `helm version` |
| **curl** | Descarga CRDs de Gateway API, Calico y `metrics-server`. | `curl --version` |
| **Python 3** | Para LoadBalancer calcula un rango IPv4 libre; al consultar o instalar stacks opcionales estima CPU y memoria. | `python3 --version` |
| **Gum** *(opcional)* | Habilita navegación con flechas `↑↓ + Enter` en el menú. | `gum --version` |

> **Versiones de referencia del curso:** Kubernetes **`v1.36.4`** (imagen fijada por *digest*), Cilium **`1.20.5`**, Calico **`v3.33.1`**, Gateway API **`v1.6.3`**, `metrics-server` **`v0.9.2`** y Headlamp **`0.46.0`**. Consulta también [COMPATIBILIDAD.md](../../COMPATIBILIDAD.md).

---

## ▶️ 2. Cómo ejecutarlo

> [!IMPORTANT]
> **¡Verifica tu ruta antes de ejecutar!**  
> Todos los comandos de esta guía (`./setup-lab.sh ...` y `bash setup-lab.sh ...`) deben ejecutarse **dentro de la carpeta `semana-01-arquitectura/0.prepara-tu-laboratorio`**.  
> Si estás en la raíz del repositorio `Fundamentos-Kubernetes`, ejecuta primero:
> ```bash
> cd semana-01-arquitectura/0.prepara-tu-laboratorio
> ```
> *(Puedes comprobar que estás en el lugar correcto con `ls setup-lab.sh`).*

**A. Usar una copia del repositorio *(recomendada)***

```bash
# 1. Solo la primera vez (si aún no lo tienes clonado)
git clone https://github.com/edwinbermudez91/Fundamentos-Kubernetes.git
cd Fundamentos-Kubernetes

# 2. Pasa siempre a la ruta de la Semana 01 antes de ejecutar el script
cd semana-01-arquitectura/0.prepara-tu-laboratorio
./setup-lab.sh --help
```

*(Si ya estás en la raíz del repositorio, ejecuta solo el paso 2).*

**B. Descargar solo el script (sin clonar el repositorio)**

```bash
mkdir -p "$HOME/kubecafe-lab"
cd "$HOME/kubecafe-lab"
curl -fsSL https://raw.githubusercontent.com/edwinbermudez91/Fundamentos-Kubernetes/main/semana-01-arquitectura/0.prepara-tu-laboratorio/setup-lab.sh -o setup-lab.sh
chmod +x setup-lab.sh
./setup-lab.sh --help
```

**Abrir el menú interactivo:**
- Menú actual (`v1.7.1`, opciones `0–19`): `./setup-lab.sh`
- Menú clásico (`v1.2`, para seguir clases grabadas antiguas): `./setup-lab.sh menu-v1.2`  
  *(En el menú clásico la opción **9** verifica y la **8** elimina. En el actual la **8** exporta el diagnóstico y la **15** elimina).*

> [!TIP]
> **Autocompletado en tu terminal** *(ejecuta dentro de `semana-01-arquitectura/0.prepara-tu-laboratorio`)*:  
> añade `eval "$(bash setup-lab.sh completion zsh)"` en `~/.zshrc` (o `bash` en `~/.bashrc`). Funciona incluso con Docker apagado.

---

## 🖥️ 3. Vista previa del menú interactivo (`0–19`)

```text
  ╭────────────────────────────────────────────────────────────────╮
  │  ☕ KubeCafé Lab Manager  v1.7.1                               │
  │  EHBC Tecnología · @edwinbermudez91                            │
  │  Cloud Native Medellín · macOS · Docker Desktop                │
  ╰────────────────────────────────────────────────────────────────╯
  ✓  Docker disponible · 10 CPU · 7934 MiB RAM
  UI: menú numerado (instala gum para navegación con flechas)

  ▸ Clústeres Kind detectados ───────────────────────────────────
  ● kubecafe

  ▸ Clúster y operación ─────────────────────────────────────────
  [ 1] 🚀 Crear laboratorio           [ 2] 📊 Consultar estado
  [ 3] 🩺 Diagnóstico (doctor)        [ 4] 🌐 Verificar DNS y red
  [ 5] 🧩 Instalar componente         [ 6] 🔧 Reparar componente
  [ 7] 💻 Accesos y consolas          [ 8] 📄 Exportar diagnóstico

  ▸ Aprendizaje por semanas ─────────────────────────────────────
  [ 9] 📚 Preparar semana             [10] 🧪 Verificar semana
  [11] 🧹 Limpiar semana              [12] 📖 Abrir guía / reto

  ▸ Mantenimiento y zona de riesgo ──────────────────────────────
  [13] ➖ Desinstalar componente      [14] 🔄 Recrear clúster
  [15] 🔥 Eliminar clúster            [16] 🔧 Preferencias (config)
  [17] 📦 Catálogo de productos
  [18] Instalar stack               [19] Evaluar recursos

  ────────────────────────────────────────────────────────────────
  [ 0] 🚪 Salir
```

> [!NOTE]
> - En **todos los submenús** tienes **`[ 0] ← Volver al menú principal`** (también acepta `b`, `volver` o `atras`).
> - Al finalizar cualquier acción, pulsa **`Enter`** para volver al menú o **`q`** para salir.
> - Para **borrar o recrear** (`[14]`/`[15]`), debes escribir exactamente **`ELIMINAR <nombre>`**. Pulsa `Enter` vacío para cancelar.

---

## 📋 4. Qué hace cada opción del menú

| Opción | Categoría | Qué realiza | ¿Modifica el clúster? | Equivalente CLI |
| :-: | :--- | :--- | :-: | :--- |
| **`[ 1]`** | Operación | Crea un clúster Kind (`completo` por defecto). Si el nombre ya existe, avisa sin fallar. | Sí (crea) | `bash setup-lab.sh create --profile completo` |
| **`[ 2]`** | Operación | Tabla alineada de **nodos** (`Estado`, `Rol`, `Versión`), CNI activo y estado de componentes. | No | `bash setup-lab.sh status --name NOMBRE` |
| **`[ 3]`** | Operación | Tabla de diagnóstico con herramientas, CNI, versiones y **acción sugerida** por componente. | No | `bash setup-lab.sh doctor --name NOMBRE` |
| **`[ 4]`** | Operación | Ejecuta `doctor` + Pod temporal `busybox` para probar resolución DNS (autolimpieza). | Temporal | `bash setup-lab.sh verify --name NOMBRE` |
| **`[ 5]`** | Operación | Lista todos los componentes en **verde** (`● instalado`), **rojo** (`○ disponible`) o **bloqueado** si el CNI es incompatible. | Sí (instala) | `bash setup-lab.sh install --component COMP` |
| **`[ 6]`** | Operación | Reinstala o repara un componente faltante o dañado. | Sí (repara) | `bash setup-lab.sh repair --component COMP` |
| **`[ 7]`** | Operación | Tabla unificada de URLs, `LoadBalancer`/`NodePort`, túneles y comandos de **tokens/contraseñas**. | No | `bash setup-lab.sh access --name NOMBRE` |
| **`[ 8]`** | Operación | Genera informe saneado (`chmod 600`) **sin nombres de clúster, IPs, rutas ni tokens**. | No | `bash setup-lab.sh export-diagnostics` |
| **`[ 9]`** | Semanas | Revisa requisitos de la semana (`00`–`06` o `final`) e instala **solo lo que falte**. | Sí (si falta) | `bash setup-lab.sh prepare --week 03` |
| **`[10]`** | Semanas | Prueba funcionalmente la semana con recursos temporales autolimpiables. | Temporal | `bash setup-lab.sh verify --week 03` |
| **`[11]`** | Semanas | Limpia recursos temporales (`kc-dns-*`, `kubecafe-check-*`, `kc-pvc-*`, Docker `kc-*`). | Solo temp. | `bash setup-lab.sh clean --week 00` |
| **`[12]`** | Semanas | Muestra tema, enlace a GitHub, ruta local y reto roto (opcional abrir en navegador). | No | `bash setup-lab.sh guide --week 03` |
| **`[13]`** | Mantenimiento | Muestra **solo los componentes instalados** y desinstala el elegido esperando la baja del namespace. | Sí (quita) | `bash setup-lab.sh uninstall --component COMP` |
| **`[14]`** | Riesgo | Descarga dependencias primero, confirma **`ELIMINAR nombre`**, borra y recrea el clúster. | **Sí (borra)** | `bash setup-lab.sh recreate --name NOMBRE` |
| **`[15]`** | Riesgo | Lista los clústeres Kind detectados, confirma **`ELIMINAR nombre`** y lo elimina. | **Sí (borra)** | `bash setup-lab.sh delete --name NOMBRE` |
| **`[16]`** | Mantenimiento | Consulta, edita o restablece `~/.config/kubecafe/config`. | Config local | `bash setup-lab.sh config` |
| **`[17]`** | Consulta | Catálogo y estado de los productos en el clúster seleccionado. | No | `bash setup-lab.sh catalog --name NOMBRE` |
| **`[18]`** | Operación | Revisa los requisitos e instala el stack elegido. | Sí | `bash setup-lab.sh install --stack operacion` |
| **`[19]`** | Consulta | Calcula la CPU y RAM necesarias para un stack. | No | `bash setup-lab.sh resources --stack operacion` |
| **`[ 0]`** | — | Sale del asistente limpiamente. | No | — |

---

## 🧩 5. Perfiles de clúster y elección de CNI

### Perfiles (`--profile`)

| Perfil | Workers | CNI por defecto | Qué incluye | Ideal si… |
| :--- | :-: | :-: | :--- | :--- |
| **`completo`** *(default)* | `2` | `cilium` | Cilium, Gateway API, LoadBalancer, `metrics-server` y Headlamp | Quieres todo el curso (**semanas 00–06**) |
| **`basico`** | `0` | `kindnet` | Red nativa de Kind + `metrics-server` | Tu equipo tiene **4 GB de RAM** |
| **`personalizado`** | Elegibles | A elección | Eliges workers, CNI, LB, `metrics-server`, Headlamp y versiones | Ajustas recursos o pruebas **Calico** |

### Opciones de CNI (`--cni`)

| CNI | Balanceador compatible | Stack de red | NetworkPolicy | GatewayClass de Cilium |
| --- | --- | --- | --- | --- |
| `cilium` | LB IPAM y anuncios L2 de Cilium | `red-cilium` incluye Hubble | Sí | Sí |
| `calico` | MetalLB en modo L2 | `red-metallb` | Sí | No |
| `kindnet` | MetalLB en modo L2 | `red-metallb` | Sin aplicación de políticas | No |

Elige **Calico** para practicar aislamiento junto con MetalLB. Usa **Cilium** si necesitas Hubble o Gateway API. Con **Kindnet** puedes practicar la asignación de IP externas. La opción `--lb` activa el balanceador propio de Cilium. Con Calico o Kindnet instala MetalLB después de crear el clúster. El asistente bloquea MetalLB en Cilium.

> Cambiar de CNI exige recrear el clúster (`[14]` o `recreate --cni ...`). Si intentas instalar `calico` teniendo `cilium` activo, el menú lo marca como **`⊘ bloqueado (CNI actual: cilium)`** y explica cómo cambiarlo.

---

## 🔢 6. Selector de últimas 3 versiones

En **`personalizado`** o al elegir **`[5] Instalar componente`**, responde **`n`** a *`¿Usar las versiones recomendadas del curso? [S/n]`* para elegir entre las **últimas 3 versiones reales verificadas** (o una manual).

| Producto | Bandera CLI | `[1]` Recomendada | `[2]` Alternativa | `[3]` Previa |
| :--- | :--- | :--- | :--- | :--- |
| **Kubernetes (Kind)** | `--k8s-version` | `v1.36.4` *(digest)* | `v1.35.8` | `v1.34.11` |
| **Cilium** | `--cilium-version` | `1.20.5` | `1.20.4` | `1.20.3` |
| **Calico** | `--calico-version` | `v3.33.1` | `v3.32.4` | `v3.32.3` |
| **Gateway API** | `--gateway-version` | `v1.6.3` | `v1.7.0` | `v1.7.1` |
| **metrics-server** | `--metrics-version` | `v0.9.2` | `v0.9.1` | `v0.9.0` |
| **Headlamp** | `--headlamp-version` | `0.46.0` | `0.45.0` | `0.44.0` |
| **Prometheus / Grafana** | `--prometheus-version` | `94.2.0` | `94.1.0` | `94.0.0` |
| **Argo CD** | `--argocd-version` | `v3.6.7` | `v3.5.13` | `v3.4.19` |
| **Harbor (chart)** | `--harbor-version` | `1.20.0` | `1.19.5` | `1.18.6` |
| **Trivy Operator (chart)** | `--trivy-version` | `0.39.0` | `0.38.1` | `0.37.0` |

> [!IMPORTANT]
> **`V` es un marcador, no una versión para copiar.** En la ayuda, por ejemplo,
> `--k8s-version V` significa que debes reemplazar `V` por una versión real:
> `--k8s-version v1.35.8`. La `v` minúscula inicial sí pertenece al nombre de
> algunas versiones (como Kubernetes o Calico); si la quitas, la descarga puede
> buscar un tag que no existe. Otros productos muestran la versión sin `v`, por
> ejemplo `--cilium-version 1.20.4`. Copia el formato de la fila del producto.
>
> En `--k8s-version`, el script agrega la `v` si la omites. Para los demás
> componentes, conserva el formato de la versión que elegiste.

---

## 📚 7. Asistente por semanas (`[9]`–`[12]`)

El flujo semanal te permite alistar, comprobar y limpiar **solo lo que necesitas para cada clase** sin reinstalar todo el laboratorio:

1. **`[ 9]` Preparar (`prepare --week W`):** revisa los requisitos. Si ya están sanos, muestra `✓` en cada uno; si falta alguno, **lo instala automáticamente**.
2. **`[10]` Verificar (`verify --week W`):** ejecuta pruebas reales de la semana y **limpia los recursos temporales** al terminar.
3. **`[12]` Guía / reto (`guide --week W`):** muestra tema, enlace a GitHub, ruta local y reto roto.
4. **`[11]` Limpiar (`clean --week W`):** borra únicamente los recursos temporales (`kc-dns-*`, `kubecafe-check-*`, `kc-pvc-*`, Docker `kc-*`).

| Semana | `[9]` Qué prepara (`prepare`) | `[10]` Qué valida (`verify`) | `[11]` Qué limpia (`clean`) |
| :-: | :--- | :--- | :--- |
| **`00` · Docker** | Verifica Docker Engine y BuildKit *(no requiere Kind)* | Red bridge, volumen temporal y persistencia de datos | Redes/volúmenes Docker `kc-net-*` y `kc-vol-*` |
| **`01` · Arquitectura** | Comprueba nodos, CoreDNS e instala **Headlamp** si falta | Nodos Ready, CoreDNS, Headlamp y DNS desde Pod temporal | Pods `kc-dns-*` y `kubecafe-check-*` |
| **`02` · Deployments** | Comprueba nodos e instala **`metrics-server`** si falta | Nodos Ready, `metrics-server` (`kubectl top`) y CoreDNS | Pods temporales en `default` |
| **`03` · Networking** | **Cilium**: verifica CNI, Gateway API y LB. **Calico**: indica cómo usar MetalLB para LoadBalancer | **Cilium**: CNI, CRDs Gateway API, IPPool y CoreDNS. **Calico**: CNI, CoreDNS y MetalLB si está instalado | Pods temporales en `default` |
| **`04` · Storage** | Verifica que exista una **`StorageClass`** y nodos Ready | `StorageClass` por defecto, PVC en estado `Bound` y lectura y escritura desde un Pod temporal | Pods `kc-storage-*` y PVCs `kc-pvc-*` |
| **`05` · Seguridad** | Verifica CNI compatible (**Cilium o Calico**) y `metrics-server` | CNI (`NetworkPolicy`), `metrics-server` y RBAC (`auth can-i`) | Pods temporales en `default` |
| **`06` · Helm** | Verifica **Helm CLI** *(no requiere Kind)* | Helm CLI, `helm lint` y `helm template` sobre `kubecafe-chart` | Sin recursos temporales locales |
| **`final`** | Instala **Prometheus/Grafana, Argo CD, Harbor y Trivy** si faltan | Salud de los 5 componentes adicionales del Proyecto Final | Pods/PVCs temporales en `default` |

---

## 🔧 8. Componentes base y extras (`v1.4+`)

Consulta el catálogo sin iniciar Docker o añade el nombre del clúster para ver su estado real.

```bash
./setup-lab.sh catalog
./setup-lab.sh catalog --name kubecafe
./setup-lab.sh install --name kubecafe --component loadbalancer --dry-run
```

La columna de versión muestra la referencia del laboratorio. El estado puede ser `OK`, `disponible`, `reparar` o `bloqueado`. La simulación muestra los requisitos declarados sin modificar recursos. Durante la instalación se comprueba el CNI y se preparan las dependencias necesarias. El componente `loadbalancer` usa Cilium. Para Calico o Kindnet elige `metallb`.

**Prometheus y Grafana comparten una instalación de Helm.** Al retirar cualquiera de ellos se eliminan ambos. Usa `uninstall --component grafana --dry-run` para consultar el grupo antes de actuar.


### Instalar un stack

Un stack reúne componentes para una práctica. Si ya tienes un clúster llamado `kubecafe`, prueba el de observabilidad con estos pasos.

```bash
# 1. Consulta la lista, incluso sin Docker.
./setup-lab.sh stacks

# 2. Consulta los recursos actuales y simula la instalación.
./setup-lab.sh resources --name kubecafe
./setup-lab.sh install --stack observabilidad --name kubecafe --dry-run

# 3. Instala y comprueba el estado del grupo.
./setup-lab.sh install --stack observabilidad --name kubecafe
./setup-lab.sh verify --stack observabilidad --name kubecafe
```

| Stack | Productos | Uso |
| --- | --- | --- |
| `operacion` | Metrics Server, Headlamp | Consultar métricas y usar la consola |
| `networking` | Cilium, LoadBalancer | Publicar servicios en una red Cilium existente |
| `observabilidad` | Metrics Server, Prometheus, Grafana | Consultar métricas y paneles |
| `gitops` | Argo CD, Harbor | Desplegar aplicaciones y almacenar imágenes |
| `seguridad` | Trivy Operator | Analizar cargas en el namespace `default` |
| `final` | Prometheus, Grafana, Argo CD, Harbor, Trivy Operator | Preparar los complementos del proyecto final |

El menú **[18]** pide confirmación antes de instalar. **[19]** muestra el presupuesto, igual que `resources --stack observabilidad`. La CLI instala directamente si la capacidad estimada es suficiente. Ambas vías respetan el CNI y omiten los productos sanos. Si una descarga falla, vuelve a ejecutar el mismo comando para completar los componentes pendientes.

La simulación requiere acceso al clúster, Docker y Python 3. Lee **Utilizable** y **Adicional** en milicore de CPU (1000 m = 1 CPU) y MiB de RAM. Se reserva el 10 % de la capacidad del motor. Si falta CPU o memoria, o no se pueden medir los recursos, la instalación se detiene antes de aplicar cambios. Libera recursos o aumenta la capacidad de Docker y repite la consulta.

Los valores son estimaciones para prácticas locales. La carga puede cambiar y el cálculo no comprueba el disco, la ubicación de cada Pod ni los picos durante la descarga de imágenes. Para versiones personalizadas utiliza `install --component`.

### Prueba de red con Calico y MetalLB

Usa un nombre libre. Si ya existe `lab-calico`, elige otro y sustitúyelo también en el contexto `kind-lab-calico`. Comprueba que el rango del pool no coincida con el de otro clúster en la misma red Docker.

```bash
kind get clusters
./setup-lab.sh create --name lab-calico --profile basico --cni calico --no-lb
./setup-lab.sh resources --name lab-calico --stack red-metallb
./setup-lab.sh install --name lab-calico --stack red-metallb --dry-run
./setup-lab.sh install --name lab-calico --stack red-metallb
./setup-lab.sh verify --name lab-calico --stack red-metallb
./setup-lab.sh verify --name lab-calico --week 03
```

Con MetalLB instalado, la semana 03 debe mostrar `Calico CNI OK`, `CoreDNS OK` y `MetalLB L2 OK`. Sin MetalLB, la semana puede aprobar porque el balanceador es opcional. Usa la verificación del stack si necesitas comprobarlo expresamente.

**Prueba HTTP desde la red de Kind.** Ejecuta el bloque en Bash. El servidor de prueba devuelve `red-ok`. En Docker Desktop, la IP externa puede ser accesible solo desde la red Docker.

```bash
(
  set -e
  k() { kubectl --context kind-lab-calico "$@"; }
  k create namespace demo-metal
  k -n demo-metal run web --image=busybox:1.37 --port=8080 --command -- sh -c 'echo red-ok >/tmp/index.html; exec httpd -f -p 8080 -h /tmp'
  k -n demo-metal wait --for=condition=Ready pod/web --timeout=120s
  k -n demo-metal expose pod web --type=LoadBalancer --port=80 --target-port=8080
  k -n demo-metal wait --for=jsonpath='{.status.loadBalancer.ingress[0].ip}' svc/web --timeout=120s
  ip=$(k -n demo-metal get svc/web -o jsonpath='{.status.loadBalancer.ingress[0].ip}')
  echo "IP asignada por MetalLB: $ip"
  # La asignación de IP puede preceder al anuncio L2.
  for intento in {1..10}; do
    if docker run --rm --network kind busybox:1.37 wget -T 3 -qO- "http://$ip/" | grep -Fx red-ok; then
      exit 0
    fi
    echo "Esperando respuesta HTTP ($intento/10)..."
    sleep 2
  done
  exit 1
)
```

| Si observas… | Qué revisar |
| --- | --- |
| `EXTERNAL-IP` en `<pending>` | Consulta `kubectl --context kind-lab-calico -n demo-metal describe svc web` y comprueba el pool con `kubectl --context kind-lab-calico -n metallb-system get ipaddresspools`. |
| Hay IP pero HTTP no responde | Comprueba `kubectl --context kind-lab-calico -n demo-metal get pods,endpointslices`. Si el anuncio L2 acaba de crearse, repite la petición desde la red `kind` con la IP mostrada. |
| Quieres validar NetworkPolicy | Sigue la [prueba automatizada con dos clientes](./setup-lab/README.md#integración-en-kind) en un clúster desechable. La petición HTTP anterior solo comprueba el balanceador. |

Para repetir la práctica, retira únicamente el namespace que creaste en este ejercicio.

```bash
kubectl --context kind-lab-calico delete namespace demo-metal
```

### Productos opcionales de la v1.7

Los diez productos nuevos se instalan a demanda. `prepare --week final` conserva los cinco complementos del proyecto final. Para una primera práctica, elige un stack de la tabla y comprueba el presupuesto antes de instalar.

| Stack | Productos | Requisito o resultado |
| --- | --- | --- |
| `red-cilium` | Hubble UI y Relay, Cilium y su LoadBalancer | Clúster con Cilium. Consulta el mapa de tráfico con `access`. |
| `red-metallb` | MetalLB | Clúster con Kindnet o Calico. Configura un pool de 16 direcciones en la red Docker de Kind. |
| `telemetria` | Loki, Tempo y Grafana Alloy | Alloy envía los logs seleccionados a Loki y las trazas OTLP a Tempo. |
| `politicas` | cert-manager y Kyverno | Instala los controladores. Crea después tus emisores y políticas. |
| `entrega` | Argo Rollouts y KEDA | Permite crear recursos `Rollout` y `ScaledObject`. |
| `datos` | CloudNativePG | Instala el operador. Crea un recurso `Cluster` de PostgreSQL para iniciar una base de datos. |

```bash
./setup-lab.sh install --name kubecafe --stack telemetria --dry-run
./setup-lab.sh install --name kubecafe --stack telemetria
./setup-lab.sh verify --name kubecafe --stack telemetria

# Un solo producto, con verificación de sus dependencias
./setup-lab.sh install --name kubecafe --component cert-manager
./setup-lab.sh verify --name kubecafe --component cert-manager
```

**Red.** Usa `hubble` para activar la consola en Cilium sin añadir un LoadBalancer. Abre el túnel con `kubectl --context kind-kubecafe -n kube-system port-forward svc/hubble-ui 12000:80` y visita `http://localhost:12000`. Si Docker cambia la IP del control plane, comprueba `doctor` y ejecuta `repair --component cilium` en el clúster afectado. Para probar `metallb` crea otro laboratorio con `./setup-lab.sh create --name lab-l2 --profile basico` y usa `--name lab-l2` en cada comando. Comprueba que el rango elegido no se solape con pools de otros clústeres de la misma red. En Docker Desktop la IP puede ser accesible solo desde la red de Kind.

**Telemetría local.** Alloy solo recoge logs de Pods de `default` etiquetados con `kubecafe.io/logs=true`. Usa aplicaciones de prueba que no registren datos sensibles. Envía trazas OTLP HTTP a `http://alloy.alloy.svc:4318/v1/traces`. Si usas Grafana, añade Loki en `http://loki.loki.svc:3100` y Tempo en `http://tempo.tempo.svc:3200`. Los servicios son internos, sin autenticación de aplicación ni persistencia garantizada. No los expongas a Internet.

**Políticas.** Kyverno 1.20 usa `policies.kyverno.io/v1`. Para una validación limitada a un namespace usa `NamespacedValidatingPolicy`. La API antigua `kyverno.io/v1 Policy` rechaza nuevas políticas en esta versión.

### Retirar y reinstalar componentes

La instalación acepta `--stack`. La retirada se hace por componente. En un laboratorio de prueba con `telemetria`, retira primero Alloy porque depende de Loki y Tempo. Este ejercicio puede perder logs y trazas locales.

```bash
./setup-lab.sh catalog --name kubecafe
./setup-lab.sh uninstall --name kubecafe --component alloy --dry-run
./setup-lab.sh uninstall --name kubecafe --component alloy
./setup-lab.sh uninstall --name kubecafe --component tempo
./setup-lab.sh uninstall --name kubecafe --component loki
./setup-lab.sh install --name kubecafe --stack telemetria
./setup-lab.sh verify --name kubecafe --component alloy
./setup-lab.sh doctor --name kubecafe
```

La verificación de Alloy también comprueba Loki y Tempo. Si falla, usa `catalog --name kubecafe` para localizar el componente afectado. Al retirar Hubble se desactivan UI y Relay y se conserva Cilium. Antes de retirar un operador, revisa sus recursos personalizados y respalda los datos que quieras conservar. Helm puede dejar namespaces y CRD en el clúster.

### Base del curso (`kube-system`)

| Componente | Qué instala y para qué sirve | Detalles |
| :--- | :--- | :--- |
| **`cilium`** | CNI eBPF + CRDs de **Gateway API** (`GatewayClass`, `Gateway`, `HTTPRoute`, `GRPCRoute`, `ReferenceGrant`, `BackendTLSPolicy`, `TLSRoute`). | v1.20.5 · Gateway API v1.6.3 |
| **`loadbalancer`** | Calcula un rango IPv4 libre en Docker `kind` y crea `CiliumLoadBalancerIPPool` y `CiliumL2AnnouncementPolicy`. | Requiere `--cni cilium` (`--lb-start` / `--lb-stop` opcionales) |
| **`metrics-server`** | Habilita `kubectl top nodes` / `pods` y HPA en Kind (`--kubelet-insecure-tls`). | v0.9.2 · 1 réplica |
| **`headlamp`** | Consola web visual con acceso **`cluster-admin`** para el laboratorio local (`LoadBalancer` si hay LB, si no `NodePort`). | v0.46.0 · ⚠️ No usar `cluster-admin` en producción |

### Extras del Proyecto Final y repositorios complementarios

| Componente | Namespace | Exposición automática *(con LB / sin LB)* | Qué instala y detalles | Guía / Repo |
| :--- | :--- | :--- | :--- | :--- |
| **`prometheus`** | `monitoring` | Interno en clúster | `kube-prometheus-stack` sin Alertmanager (ahorra RAM) y `ServiceMonitor` abierto a todos los namespaces. | [Labs Observabilidad](https://github.com/edwinbermudez91/labs-observabilidad) |
| **`grafana`** | `monitoring` | **`LoadBalancer`** / `NodePort :30300` | Comparte release con `prometheus`. Password inicial en **`$GRAFANA_PASSWORD`** (default `KubeCafe2026!`). | [Labs Observabilidad](https://github.com/edwinbermudez91/labs-observabilidad) |
| **`argocd`** | `argocd` | **`LoadBalancer`** / `ClusterIP` | Manifiestos oficiales estables (`--server-side`) para GitOps desde tu Fork. | [Argo CD CAPA](https://github.com/edwinbermudez91/argocd) |
| **`harbor`** | `harbor` | **`LoadBalancer`** / `NodePort :30002` | Registry OCI privado con **Trivy integrado** (`trivy.enabled=true`). Password en **`$HARBOR_PASSWORD`** (default `Harbor12345`). | [Instalar Harbor](../../proyecto-final/registry/install-harbor.md) |
| **`trivy`** | `trivy-system` | CRD `VulnerabilityReport` | `trivy-operator` acotado a `default` (`ignoreUnfixed=true`) y con *toleration* de `nodeCollector` para el control-plane. | [Blindando Kubernetes](https://github.com/edwinbermudez91/blindando-kubernetes) |

---

## 📊 9. Tablas de `status`, `doctor` y `access` (ejemplos reales)

<details open>
<summary><img src="../../recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>Ejemplo: <code>[7] access</code> — Consolas, IPs LoadBalancer y credenciales</b></summary>
<br>

```text
  ▸ Consolas y accesos disponibles
  ┌──────────────────┬───────────────┬──────────────────┬────────────────────────────┐
  │ Consola          │ Namespace     │ Tipo             │ URL / Acceso               │
  ├──────────────────┼───────────────┼──────────────────┼────────────────────────────┤
  │ Headlamp         │ kube-system   │ LoadBalancer     │ http://172.18.255.200      │
  │ Harbor Registry  │ harbor        │ LoadBalancer     │ http://172.18.255.201      │
  └──────────────────┴───────────────┴──────────────────┴────────────────────────────┘

  ▸ Comandos rápidos
  ▸ Headlamp (cluster-admin · acceso completo local)
    Túnel : kubectl --context kind-kubecafe -n kube-system port-forward svc/headlamp 8080:80
    Token : kubectl --context kind-kubecafe -n kube-system create token headlamp --duration=2h

  ▸ Harbor Registry (usuario: admin)
    Túnel : kubectl --context kind-kubecafe -n harbor port-forward svc/harbor 30002:80
    Pass  : kubectl --context kind-kubecafe -n harbor get secret harbor-core -o jsonpath='{.data.HARBOR_ADMIN_PASSWORD}' | base64 -d; echo
```
</details>

<details>
<summary><img src="../../recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>Ejemplo: <code>[2] status</code> — Nodos y estado de componentes</b></summary>
<br>

```text
  ▸ Nodos del clúster (kubecafe · CNI: cilium) ──────────────────
  ┌──────────────────────────┬────────────┬────────────────┬──────────────┐
  │ Nodo                     │ Estado     │ Rol            │ Versión      │
  ├──────────────────────────┼────────────┼────────────────┼──────────────┤
  │ kubecafe-control-plane   │ Ready      │ control-plane  │ v1.36.4      │
  │ kubecafe-worker          │ Ready      │ worker         │ v1.36.4      │
  │ kubecafe-worker2         │ Ready      │ worker         │ v1.36.4      │
  └──────────────────────────┴────────────┴────────────────┴──────────────┘

  ▸ Componentes del curso ───────────────────────────────────────
  metrics-server    ● OK  (ns kube-system)
  headlamp          ● OK  (ns kube-system)
  cilium            ● OK  (ns kube-system)
  calico            ○ -   (ns kube-system)
  loadbalancer      ● OK  (ns kube-system)
  prometheus        ● OK  (ns monitoring)
  grafana           ● OK  (ns monitoring)
  argocd            ● OK  (ns argocd)
  harbor            ● OK  (ns harbor)
  trivy             ● OK  (ns trivy-system)
```
</details>

<details>
<summary><img src="../../recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>Ejemplo: <code>[3] doctor</code> — Diagnóstico con versiones y acciones sugeridas</b></summary>
<br>

```text
  Clúster         kind-kubecafe
  CNI / K8s       cilium · v1.36.4
  Versiones       Cilium 1.20.5 · GW v1.6.3 · HL 0.46.0

  ┌──────────────────┬───────────────┬─────────────┬────────────────────────────┐
  │ Componente       │ Namespace     │ Estado      │ Acción sugerida            │
  ├──────────────────┼───────────────┼─────────────┼────────────────────────────┤
  │ nodes            │ kube-system   │ OK          │ Sin accion                 │
  │ coredns          │ kube-system   │ OK          │ Sin accion                 │
  │ cilium           │ kube-system   │ OK          │ Sin accion                 │
  │ loadbalancer     │ kube-system   │ OK          │ Sin accion                 │
  └──────────────────┴───────────────┴─────────────┴────────────────────────────┘
  ████████████████████████████ 100%  diagnóstico (2s)
```
</details>

---

## ⚙️ 10. Preferencias persistentes (`config`) y caché offline

### Archivo `~/.config/kubecafe/config` (`[16]`)
Es **100% opcional** y las banderas CLI siempre tienen prioridad. Ejecuta desde `semana-01-arquitectura/0.prepara-tu-laboratorio/`:

```bash
# Asegúrate de estar en la carpeta del script
cd semana-01-arquitectura/0.prepara-tu-laboratorio

# Ver configuración actual (no requiere Docker)
bash setup-lab.sh config

# Guardar tus preferencias habituales
bash setup-lab.sh config --set-name mi-lab --set-profile completo --set-cni calico
bash setup-lab.sh config --set-cache-dir "$HOME/.cache/kubecafe"

# Restablecer a los valores por defecto del curso
bash setup-lab.sh config --reset
```

| Clave | Qué controla | Default |
| :--- | :--- | :--- |
| **`cluster`** | Nombre por defecto del clúster (sin `--name`) | `kubecafe` |
| **`profile`** | Perfil por defecto (`basico`, `completo`, `personalizado`) | `completo` |
| **`cni`** | CNI por defecto (`cilium`, `calico`, `kindnet`) | `cilium` |
| **`cache_dir`** | Carpeta local para reutilizar manifiestos y charts `.tgz` | *(sin caché)* |

### Variables de entorno opcionales

| Variable | Uso |
| :--- | :--- |
| `GRAFANA_PASSWORD` | Contraseña inicial de admin en Grafana |
| `HARBOR_PASSWORD` | Contraseña inicial de admin en Harbor |
| `KUBECAFE_CACHE_DIR` | Equivalente a `--cache-dir DIR` (modo offline/talleres) |
| `NO_COLOR=1` | Desactiva colores ANSI y el modo Gum |
| `KUBECAFE_NO_UPDATE_CHECK=1` | Omite la comprobación silenciosa de nueva versión |

---

## 🧪 11. Recetas listas para copiar y pegar

> Primero ubícate en la carpeta del script:
> ```bash
> cd semana-01-arquitectura/0.prepara-tu-laboratorio
> ```

```bash
# 💻 Equipo con poca RAM (4 GB)
bash setup-lab.sh create --profile basico

# 🚀 Curso completo (Cilium + Gateway API + LoadBalancer + Headlamp admin)
bash setup-lab.sh create --profile completo

# 🐯 Clúster con Calico (NetworkPolicy, sin LoadBalancer de Cilium)
bash setup-lab.sh create --name lab-calico --cni calico

# 🔢 Probar otra versión de Kubernetes y Cilium (simulado con --dry-run)
bash setup-lab.sh create --k8s-version v1.35.8 --cilium-version 1.20.4 --dry-run

# 📦 Reutilizar descargas en talleres con internet lento
bash setup-lab.sh create --cache-dir "$HOME/.cache/kubecafe"

# 🧹 Liberar RAM quitando Harbor o Trivy sin borrar el clúster
bash setup-lab.sh uninstall --name kubecafe --component harbor
bash setup-lab.sh uninstall --name kubecafe --component trivy

# 📄 Generar informe saneado para pedir ayuda (sin IPs ni tokens)
bash setup-lab.sh export-diagnostics --name kubecafe
```

---

## 🛟 12. Solución rápida de problemas

| Síntoma | Causa | Solución |
| :--- | :--- | :--- |
| `No such file or directory: setup-lab.sh` | Estás ejecutando el script desde la raíz del repo u otra carpeta | Pasa primero a la ruta: `cd semana-01-arquitectura/0.prepara-tu-laboratorio`. |
| `Inicia Docker y revisa docker context show.` | Docker Desktop o daemon apagado | Abre Docker Desktop y espera a *Engine running*. |
| `No se puede instalar 'calico' porque ya usa CNI 'cilium'` | No se mezclan dos CNIs en el mismo clúster | Usa `[14] Recrear clúster` o `create --name otro --cni calico`. |
| Namespace en `Terminating` al reinstalar | Borrado previo aún en curso | `v1.5+` ya espera automáticamente (`--wait=true`); reintenta cuando termine. |
| En **macOS** no abre `http://172.18.255.200` directo | Docker Desktop no enruta la red `kind` al host | Usa el comando `port-forward` de `[7] access` o instala `docker-mac-net-connect`: |

```bash
# Opcional en macOS (enrutar IPs de LoadBalancer 172.18.x.x al navegador)
brew install chipmk/tap/docker-mac-net-connect
sudo brew services restart chipmk/tap/docker-mac-net-connect
```

---

> 🧭 **Navegación:** ↩️ [Elegir opción](./README.md) · 🏠 [Inicio](../../README.md) · [Ver Opción 2: Instalación Manual ➡️](./guia-instalacion-manual.md)
