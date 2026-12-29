# ![🌱 Semana 1: El motor por dentro y tu primer Pod](../recursos/titulos/readme-semana-1-el-motor-por-dentro-y-tu-primer-p-ec542b058b.svg)

> ⬅️ [Anterior: Semana 00](../semana-00-fundamentos-docker/README.md) · 🏠 [Inicio](../README.md) · 🎓 [Certificados](../certificados/README.md) · [Siguiente: Semana 02](../semana-02-deployments/README.md) ➡️

¡Bienvenido a la primera semana! Hoy pasaremos de entender qué hace Kubernetes en teoría a levantar nuestro propio clúster local y desplegar nuestra primera aplicación.

Consulta el [glosario inicial](../README.md#glosario-inicial) para repasar los términos de Docker y Kubernetes que aparecen en la ruta.

---

## 🧭 Antes de empezar

**Nivel** Inicial · **Duración estimada** 60–90 min de práctica guiada + tiempo de retos · **Requisito** Imágenes y puertos de Docker; Kind y `kubectl` o el playground en línea.

### 🗺️ Tu ruta guiada en esta semana (síguela en orden)

| Paso | Qué hacer | Acceso directo |
| :---: | :--- | :--- |
| **1** | **Mira la clase y la presentación (PDF)** | <img src="../recursos/insignias/botones/icon-pdf.svg" height="14" align="absmiddle" alt="PDF" /> [**`1.KubeCafe-De-Docker-a-Kubernetes.pdf`**](../recursos/diapositivas/1.KubeCafe-De-Docker-a-Kubernetes.pdf) · <img src="../recursos/insignias/botones/icon-youtube.svg" width="14" height="14" align="absmiddle" alt="YouTube" /> [Sesión 3](https://www.youtube.com/watch?v=wGE0L44AUaw) · <img src="../recursos/insignias/botones/icon-youtube.svg" width="14" height="14" align="absmiddle" alt="YouTube" /> [Sesión 4](https://www.youtube.com/watch?v=k-BKF5hXW3s) |
| **2** | **Prepara tu clúster** (local con Kind + Cilium + Headlamp o en línea) | [🛠️ `0.prepara-tu-laboratorio/`](./0.prepara-tu-laboratorio/README.md) · [🧪 Playground iximiuz](https://labs.iximiuz.com/trainings/fundamentos-de-docker-y-kubernetes-2ae16ea8/) |
| **3** | **Entiende la arquitectura** con KubeCafé y el simulador interactivo | [🧠 Resumen en 2 minutos](#-resumen-en-2-minutos-bienvenido-a--kubecafé) · [🎮 Simulador K8s](https://edwinbermudez91.github.io/Fundamentos-Kubernetes/recursos/simulador-interactivo-kubernetes.html) |
| **4** | **Despliega los laboratorios de Pods** (`1.ejemplos/`) | [🧪 Abrir `1.ejemplos/`](./1.ejemplos/README.md) |
| **5** | **Resuelve los 4 retos rotos** (`+40 XP`) | [💥 Abrir `2.reto-roto/`](./2.reto-roto/README.md) |
| **6** | **Cierra la semana y avanza** | [📋 Cierre](#cierre-de-la-semana) · [Siguiente: Semana 02 ➡️](../semana-02-deployments/README.md) |

<details>
<summary><img src="../recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>📚 Documentación oficial, comunidad y recursos extra</b></summary>

- **Documentación oficial de Kubernetes:** [Documentación Principal (Español)](https://kubernetes.io/es/docs/home/) · [Cheat Sheet Oficial de `kubectl`](https://kubernetes.io/es/docs/reference/kubectl/cheatsheet/) · [Componentes de la Arquitectura K8s](https://kubernetes.io/es/docs/concepts/overview/components/) · [Guía Oficial de Pods](https://kubernetes.io/es/docs/concepts/workloads/pods/) · [InitContainers](https://kubernetes.io/es/docs/concepts/workloads/pods/init-containers/) · [Documentación Oficial de Kind](https://kind.sigs.k8s.io/)
- **Simulador local:** [`../recursos/simulador-interactivo-kubernetes.html`](../recursos/simulador-interactivo-kubernetes.html)
- **Comunidad oficial CNCF:** [Únete a Cloud Native Medellín en CNCF Community Groups](https://ocgroups.dev/cncf/group/2majk4r)

</details>

---

## 🎯 Objetivos de Aprendizaje

1. Identificar el nodo que ejecuta un Pod y consultar sus eventos.
2. Desplegar un Pod desde YAML y comprobar que está listo.
3. Distinguir fallos de planificación, descarga de imagen y ejecución.

## 🧠 Resumen en 2 minutos: Bienvenido a ☕ KubeCafé

En la **Semana 00** aprendimos a tostar el **🌱 Grano verde** (`Código`), seguir la **📜 Receta** (`Dockerfile`), empacar la **📦 Bolsa sellada** (`Imagen Docker`) y servir una **☕ Taza de café** (`Contenedor`).

Ahora en la **Semana 01** abrimos nuestra cafetería de especialidad (**KubeCafé**), donde todo está organizado entre la **🏢 Oficina de Gerencia (`Control Plane`)** y las **🪵 Mesas de Barismo (`Worker Nodes`)**:

> 💡 **Palabras clave de la cafetería en lenguaje cotidiano:**
> * **👨‍🍳 Barista:** Es la persona experta que prepara las bebidas de café detrás de la barra y maneja la máquina cafetera (en Kubernetes es el **`kubelet`**).
> * **🪵 Barismo / Mesa de barismo:** El *barismo* es el oficio de preparar buen café. Una *mesa de barismo* es el mesón o estación de trabajo donde están conectadas las **cafeteras / máquinas de café** (**CPU**) y el agua (**RAM**) para preparar las tazas (representa un **`Worker Node`** o servidor).
> * **🧾 Pedido / Orden:** La solicitud escrita donde se detalla exactamente qué recursos o características necesita la aplicación (representa tu archivo manifiesto **`.yaml`**).
> * **🥛 Sidecar (Acompañante):** Como el vasito de agua que te sirven en la misma bandeja junto al café; es un contenedor auxiliar que acompaña al contenedor principal dentro del mismo **`Pod`**.

| Componente Técnico | En ☕ KubeCafé | ¿Cuál es su función en la cafetería y en el clúster? |
| :--- | :--- | :--- |
| **Contenedor** | ☕ **Taza de café servida** | La bebida lista y ejecutándose en memoria/CPU. |
| **Pod** | 🍽️ **Bandeja de servicio** | Unidad mínima de K8s: lleva la **☕ taza de café principal** + el **🥛 vaso de agua** (*Sidecar*). Nunca se sirven tazas sueltas sin bandeja. |
| **Worker Node** | 🪵 **Mesa de barismo** | Estación de trabajo física o virtual con agua (**RAM**) y cafeteras (**CPU**). |
| **Kubelet** | 👨‍🍳 **Barista de la mesa** | Agente en cada nodo: recibe órdenes de gerencia y vigila que las tazas no se enfríen. |
| **Control Plane** | 🏢 **Oficina de Gerencia** | Coordina toda la cafetería sin preparar café directamente. |
| **kube-apiserver** | 🛎️ **Caja / Mostrador** | Ventanilla única: todos tus comandos (`kubectl`) y reportes entran por aquí. |
| **etcd** | 📖 **Libro contable** | Base de datos llave-valor inmutable donde se registran todas las órdenes activas y el estado de las mesas. |
| **kube-scheduler** | 📋 **Despachador de mesas** | Mira qué mesa de barismo tiene cafetera y agua libre para asignar la bandeja (`Pod`). |
| **Controller Manager** | 🧐 **Supervisor de salón** | Si una taza se derrama, detecta la falta y ordena preparar otra inmediatamente. |

👉 *¿Quieres ver cómo se conecta KubeCafé hasta la Semana 06 (Services, Gateway API, ConfigMaps, Secrets, PV y Helm)? Lee: [**☕ Kubernetes explicado con la Analogía del Café (KubeCafé)**](../recursos/de-un-tinto-a-kubernetes.md).*

```mermaid
flowchart TD
    U["👨‍💻 Tú (kubectl)"] -->|"1. Envías tu orden\n(k apply -f pod.yaml)"| APIServer

    subgraph Gerencia["🏢 Control Plane (Oficina de Gerencia)"]
        APIServer["🛎️ kube-apiserver (Caja / Mostrador)"]
        ETCD["📖 etcd (Libro Contable)"]
        Scheduler["📋 kube-scheduler (Despachador)"]
        Controller["🧐 Controller Manager (Supervisor)"]

        APIServer <--> ETCD
        APIServer <--> Scheduler
        APIServer <--> Controller
    end

    subgraph Mesa1["🪵 Worker Node 1 (Mesa de Barismo Norte)"]
        Kubelet1["👨‍🍳 kubelet (Barista 1)"]
        subgraph PodA["🍽️ Pod (Bandeja: IP 10.244.0.5)"]
            TazaA["☕ Taza Principal (Nginx :80)"]
            AguaA["🥛 Vaso Agua (Sidecar)"]
        end
    end

    APIServer -.->|"2. Ordena preparar bandeja"| Kubelet1
    Kubelet1 -->|"3. Sirve y vigila"| PodA

    style Gerencia fill:#fff8e1,stroke:#f57f17,stroke-width:2px,color:#000
    style Mesa1 fill:#e3f2fd,stroke:#1565c0,stroke-width:2px,color:#000

    linkStyle 0 stroke:#38BDF8,stroke-width:2.5px
    linkStyle 1 stroke:#10B981,stroke-width:2.5px
    linkStyle 2 stroke:#F59E0B,stroke-width:2.5px
    linkStyle 3 stroke:#F97316,stroke-width:2.5px
    linkStyle 4 stroke:#A855F7,stroke-width:2.5px
    linkStyle 5 stroke:#22D3EE,stroke-width:2.5px
```

---

## 🧪 Laboratorio en Vivo (Hands-on)

> [!TIP]
> **¿Prefieres practicar en el navegador sin levantar un clúster local?**  
> Puedes realizar ejercicios interactivos guiados con terminal en la nube en [**KodeKloud Studio — Kubernetes Labs**](https://kodekloud.com/studio/labs/kubernetes).

### Paso 1: Crea tu clúster local
Si usas **Kind**, puedes crear un clúster básico con:
```bash
kind create cluster --name cnm-lab
```
O si quieres el **clúster completo del workshop en 1 solo comando** (multi-nodo configurable, **Cilium CNI**, **Gateway API CRDs**, **LoadBalancer IPPool** basado en Docker, **`metrics-server`** y **Headlamp**), clona el repo desde la carpeta donde quieras guardarlo y entra a su raíz. Si ya tienes el repositorio clonado, abre una terminal en su raíz y ejecuta solo el último comando:
```bash
git clone https://github.com/edwinbermudez91/Fundamentos-Kubernetes.git
cd Fundamentos-Kubernetes
bash semana-01-arquitectura/0.prepara-tu-laboratorio/setup-lab.sh
```
*(Consulta todos los detalles y opciones en [`0.prepara-tu-laboratorio/README.md`](./0.prepara-tu-laboratorio/README.md)).*
Verifica que tu clúster esté vivo:
```bash
kubectl cluster-info
kubectl get nodes
```

### Paso 2: Despliega tu primer Pod y recorre los 7 ejemplos prácticos
Aplica el primer Pod básico en tu clúster:
```bash
kubectl apply -f semana-01-arquitectura/1.ejemplos/01-mi-primer-pod.yaml
```
> 💡 **Nota sobre los nombres:** El archivo es `01-mi-primer-pod.yaml`, pero el Pod creado en el clúster se llama **`hola-medellin`** (`metadata.name`).

Revisa que esté corriendo (`Running`):
```bash
kubectl get pods
```

#### 🧪 Catálogo de Ejemplos (`1.ejemplos/`)

Sigue los 7 ejemplos en orden desde [`1.ejemplos/README.md`](./1.ejemplos/README.md):

| # | Archivo YAML | Nombre del Pod (`metadata.name`) | Qué aprenderás | Guía paso a paso |
| :-: | :--- | :--- | :--- | :--- |
| **01** | [`01-mi-primer-pod.yaml`](./1.ejemplos/01-mi-primer-pod.yaml) | `hola-medellin` | Estructura básica mínima de un Pod | [Ver paso a paso](./1.ejemplos/README.md#ejemplo-01) |
| **02** | [`02-pod-multi-contenedor.yaml`](./1.ejemplos/02-pod-multi-contenedor.yaml) | `pod-dos-contenedores` | Patrón *Sidecar* y volumen `emptyDir` compartido | [Ver paso a paso](./1.ejemplos/README.md#ejemplo-02) |
| **03** | [`03-pod-con-recursos-y-env.yaml`](./1.ejemplos/03-pod-con-recursos-y-env.yaml) | `pod-recursos-y-variables` | `requests`, `limits` y Downward API (`fieldRef`) | [Ver paso a paso](./1.ejemplos/README.md#ejemplo-03) |
| **04** | [`04-pod-con-init-container.yaml`](./1.ejemplos/04-pod-con-init-container.yaml) | `pod-con-init-container` | Tareas previas con `initContainers` | [Ver paso a paso](./1.ejemplos/README.md#ejemplo-04) |
| **05** | [`05-pod-con-health-checks.yaml`](./1.ejemplos/05-pod-con-health-checks.yaml) | `pod-con-health-checks` | `readinessProbe` y `livenessProbe` (*Self-Healing*) | [Ver paso a paso](./1.ejemplos/README.md#ejemplo-05) |
| **06** | [`06-pod-inferencia-ia-ollama.yaml`](./1.ejemplos/06-pod-inferencia-ia-ollama.yaml) | `pod-inferencia-ia` | Inferencia LLM local en CPU con **Ollama** | [Ver paso a paso](./1.ejemplos/README.md#ejemplo-06) |
| **07** | [`07-pod-observabilidad-metricas-logs.yaml`](./1.ejemplos/07-pod-observabilidad-metricas-logs.yaml) | `pod-observabilidad-kubecafe` | Métricas **Prometheus** (`:9113/metrics`) y logs JSON | [Ver paso a paso](./1.ejemplos/README.md#ejemplo-07) |

### Paso 3: Conéctate a tu Pod desde tu navegador
Usa `port-forward` para abrir un túnel desde tu computador hasta el Pod:
```bash
kubectl port-forward pod/hola-medellin 8080:80
```
👉 Abre en tu navegador **[http://localhost:8080](http://localhost:8080)** y verás tu servidor respondiendo.

### Paso 4: Visualiza tu clúster con la consola Open Source (Headlamp)
Para gestionar y entender mucho más rápido todo lo que pasa en tu clúster (nodos, pods, namespaces y eventos en tiempo real) sin depender exclusivamente de comandos en la terminal, te recomendamos usar **[Headlamp](https://headlamp.dev/)**, una consola visual open source moderna respaldada por Kubernetes SIGs.

Puedes utilizarla de tres formas según lo que prefieras:
1. **Como aplicación nativa de escritorio** (Windows, macOS o Linux, conectada a tu `~/.kube/config`).
2. **Dentro del clúster con Helm** (expuesta vía `NodePort` en `kube-system`).
3. **Como contenedor de Docker local**.

👉 **Sigue el tutorial paso a paso para instalarla en cualquiera de sus modalidades en:**  
🔗 [**Guía de Instalación y Uso de Headlamp (`headlamp.md`)**](./headlamp.md)

---

## 💥 Los Retos Rotos de la Semana 1 (`2.reto-roto/`)

En [`2.reto-roto/README.md`](./2.reto-roto/README.md) encontrarás las instrucciones completas y **4 incidentes reales en KubeCafé** (+10 XP por cada reto solucionado):

| # | Archivo del Reto | ¿Qué pasó en ☕ KubeCafé? | Estado / Síntoma | Pista rápida | Guía |
| :-: | :--- | :--- | :--- | :--- | :-: |
| **01** | [`01-pod-con-errores.yaml`](./2.reto-roto/01-pod-con-errores.yaml) | El barista buscó una 📦 **bolsa de café** con etiqueta mal escrita y puerto inválido. | `ImagePullBackOff` / Error de puerto | Revisa `image:` y `containerPort:` con `kubectl describe pod`. | [📘 Guía](./2.reto-roto/README.md) |
| **02** | [`02-pod-crashloop.yaml`](./2.reto-roto/02-pod-crashloop.yaml) | La ☕ **taza se sirve pero se derrama** al instante porque el comando falla. | `CrashLoopBackOff` | Mira la salida de `kubectl logs <pod>` y corrige `command:`. | [📘 Guía](./2.reto-roto/README.md) |
| **03** | [`03-pod-pendiente-infinito.yaml`](./2.reto-roto/03-pod-pendiente-infinito.yaml) | La orden del pedido pide **64 cafeteras (CPU)** y ninguna 🪵 mesa tiene capacidad. | `Pending` (`Insufficient cpu`) | Baja `resources.requests` a valores que quepan en tu nodo. | [📘 Guía](./2.reto-roto/README.md) |
| **04** | [`04-pod-yaml-molesto.yaml`](./2.reto-roto/04-pod-yaml-molesto.yaml) | El archivo de pedido entregado en 🛎️ **Caja (`apiserver`)** tiene errores de escritura y formato YAML. | Error de validación al hacer `apply` | Revisa indentación, `apiVersion` y `kind` (o usa `--dry-run=client`). | [📘 Guía](./2.reto-roto/README.md) |

👉 Abre la [**Guía de Retos Rotos (`2.reto-roto/README.md`)**](./2.reto-roto/README.md) para no perder la navegación de vuelta a esta semana.

### ¿Cómo superarlos y ganar hasta +40 XP?
1. Intenta aplicar cada archivo en tu clúster:
   ```bash
   kubectl apply -f semana-01-arquitectura/2.reto-roto/01-pod-con-errores.yaml
   ```
2. Investiga qué le duele usando `kubectl get pods`, `kubectl describe pod <nombre>` y `kubectl logs <nombre>`.
3. Copia los 4 archivos a `aportes-comunidad/soluciones-retos/<tu-usuario>/semana-01/`, corrígelos conservando sus nombres (`01-pod-con-errores.yaml`, `02-pod-crashloop.yaml`, `03-pod-pendiente-infinito.yaml`, `04-pod-yaml-molesto.yaml`) y envía tu **Pull Request**.

---

## 🕵️‍♂️ Diccionario Rápido: ¿Qué le duele a mi Bandeja (`Pod`) en KubeCafé?

Cuando ejecutes `kubectl get pods`, el estado (`STATUS`) te dará la primera pista de dónde buscar:

| Estado del Pod | En ☕ KubeCafé | ¿Qué significa técnicamente? | Comando para descubrir el culpable |
| :--- | :--- | :--- | :--- |
| **`Pending`** | 📋 El **Despachador (`scheduler`)** dejó el pedido en sala de espera porque ninguna mesa tiene tanta agua o cafeteras libres. | Ningún Worker Node tiene suficiente RAM/CPU libre o hay una restricción (`taint`/`nodeSelector`). | `kubectl describe pod <nombre>` *(Mira la tabla de `Events` al final)*. |
| **`ImagePullBackOff`** / **`ErrImagePull`** | 👨‍🍳 El **Barista (`kubelet`)** fue a la bodega pero esa 📦 **bolsa de café** no existe o está bajo llave. | La imagen de Docker está mal escrita, el tag no existe o el repositorio es privado. | `kubectl describe pod <nombre>` *(Revisa qué imagen intentó descargar)*. |
| **`CrashLoopBackOff`** | ☕ La **taza se sirve pero se cae al piso** una y otra vez apenas el barista la suelta. | El contenedor arrancó, pero el proceso principal adentro terminó con error o se apagó. | `kubectl logs <nombre>` *(Lee el error que arrojó la aplicación)*. |
| **`Error de validación al hacer apply`** | 🛎️ La **Caja Registradora (`apiserver`)** rechazó la orden porque el formulario YAML está mal escrito o mal indentado. | El archivo YAML tiene un error de sintaxis, indentación o un campo mal escrito. | Usa `kubectl explain pod --recursive` o revisa la línea del error en terminal. |

## Cierre de la semana

### Auto-chequeo rápido

Con el Pod del ejemplo 01 aplicado, consulta su estado:

```bash
kubectl get pod hola-medellin
```

**Esperado:** `READY` muestra `1/1` y `STATUS` muestra `Running`.

### Autoevaluación

¿Cómo distinguirías un Pod sin nodo asignado de otro cuya imagen no se puede descargar?

<details>
<summary>Compara tu respuesta</summary>

Consulta `kubectl describe pod NOMBRE`. Busca el nodo asignado y los eventos `FailedScheduling` o `Failed to pull image`.

</details>

### Criterios de aprobación

La semana se completa al validar los **4 retos** (+40 XP en total). Cada reto suma 10 XP. La bitácora opcional (`bitacora.md`, más de 40 caracteres) suma otros 10 XP.

Guarda tus soluciones en `aportes-comunidad/soluciones-retos/TU_USUARIO/semana-01/`. Desde la raíz del repositorio, sustituye `TU_USUARIO` por tu usuario de GitHub y verifica tu entrega antes de abrir el PR.

```bash
./scripts/verificar-reto.sh TU_USUARIO semana-01
```

### Limpieza del laboratorio

Confirma el contexto con `kubectl config current-context`. Retira el Pod con `kubectl delete pod hola-medellin` si lo creaste para la práctica. Conserva el clúster para la semana 02.

---

<div align="center">

⬅️ [**Anterior: Semana 00 — Docker**](../semana-00-fundamentos-docker/README.md) • 🏠 [Inicio del Workshop](../README.md) • ➡️ [**Siguiente: Semana 02 — Deployments**](../semana-02-deployments/README.md)

</div>
