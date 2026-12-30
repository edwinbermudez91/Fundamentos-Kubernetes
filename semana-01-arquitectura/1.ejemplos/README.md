# ![📂 Ejemplos Prácticos de Pods: Modo Imperativo vs. Declarativo (Semana 1)](../../recursos/titulos/readme-ejemplos-pr-cticos-de-pods-modo-imperativo-ed8b1c8992.svg)

> 🧭 **Navegación:** ⬅️ [Semana 01](../README.md) · 🏠 [Inicio](../../README.md) · [Siguiente: Retos Rotos ➡️](../2.reto-roto/README.md)

En esta guía tienes **7 laboratorios progresivos de Pods** listos para ejecutar paso a paso, más una sección opcional de referencia rápida sobre **modo imperativo vs. declarativo**, `--dry-run` y `kubectl explain`.

> [!TIP]
> En los comandos verás el alias corto **`k`** de `kubectl`. Configúralo en la terminal actual como se indica abajo; también puedes sustituir `k` por `kubectl`.

---

<a id="catalogo"></a>

## 🧭 Empieza aquí: Catálogo de los 7 Ejemplos

Los comandos de los ejemplos se ejecutan desde la **raíz del repositorio**. Si ya tienes el repositorio clonado, abre la terminal en esa carpeta y omite este bloque; si no, ejecútalo desde la carpeta donde quieras guardar el clon:

```bash
git clone https://github.com/edwinbermudez91/Fundamentos-Kubernetes.git
cd Fundamentos-Kubernetes
```

En cada terminal nueva, define el alias antes de usar los comandos con `k`:

```bash
alias k=kubectl
```

> ⚠️ **¡Ojo con los nombres!**  
> El **archivo `.yaml`** se usa con `-f` (ej: `k apply -f semana-01-arquitectura/1.ejemplos/01-mi-primer-pod.yaml`).
> El **nombre del Pod (`metadata.name`)** se usa para inspeccionarlo (ej: `k get pod hola-medellin`, `k logs`, `k port-forward`).

| # | Ejemplo (síguelos en orden) | Archivo YAML | Nombre del Pod | Concepto clave |
| :-: | :--- | :--- | :--- | :--- |
| **01** | [☕ Tu primer Pod básico](#ejemplo-01) | [`01-mi-primer-pod.yaml`](./01-mi-primer-pod.yaml) | `hola-medellin` | Estructura mínima de un Pod |
| **02** | [🥛 Multi-Contenedor / Sidecar](#ejemplo-02) | [`02-pod-multi-contenedor.yaml`](./02-pod-multi-contenedor.yaml) | `pod-dos-contenedores` | 2 contenedores + volumen `emptyDir` |
| **03** | [⚖️ Recursos y Downward API](#ejemplo-03) | [`03-pod-con-recursos-y-env.yaml`](./03-pod-con-recursos-y-env.yaml) | `pod-recursos-y-variables` | `requests`, `limits` y `fieldRef` |
| **04** | [🧼 InitContainers](#ejemplo-04) | [`04-pod-con-init-container.yaml`](./04-pod-con-init-container.yaml) | `pod-con-init-container` | Tareas previas antes de arrancar la app |
| **05** | [🌡️ Sondas de Salud](#ejemplo-05) | [`05-pod-con-health-checks.yaml`](./05-pod-con-health-checks.yaml) | `pod-con-health-checks` | `readinessProbe` y `livenessProbe` |
| **06** | [🤖 Inferencia IA con Ollama](#ejemplo-06) | [`06-pod-inferencia-ia-ollama.yaml`](./06-pod-inferencia-ia-ollama.yaml) | `pod-inferencia-ia` | LLM local en CPU + API REST |
| **07** | [📊 Observabilidad completa](#ejemplo-07) | [`07-pod-observabilidad-metricas-logs.yaml`](./07-pod-observabilidad-metricas-logs.yaml) | `pod-observabilidad-kubecafe` | Métricas Prometheus (`:9113`) + logs JSON |

---

## 📚 Referencia opcional (antes o durante los ejercicios)

Despliega solo lo que necesites consultar para no perder el hilo de los ejercicios:

<a id="imperativo-vs-declarativo"></a>
<details>
<summary><img src="../../recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>⚖️ 1. Modo Imperativo (Interactivo) vs. Modo Declarativo</b></summary>
<br>

En Kubernetes existen dos filosofías para crear y administrar recursos. En [**☕ KubeCafé**](../../recursos/de-un-tinto-a-kubernetes.md), imagínalo como la diferencia entre **gritarle un pedido rápido al cajero** vs. **entregar la orden oficial impresa y archivada en el Libro Contable (`etcd`)**:

```mermaid
flowchart LR
    subgraph Imperativo ["⚡ Modo Imperativo / Interactivo (Pedido a viva voz)"]
        I1["👤 Ingeniero"] -->|"k run / k create / k edit\n(Cómo hacerlo paso a paso)"| API1["🛎️ kube-apiserver (Caja)"]
    end
    subgraph Declarativo ["📜 Modo Declarativo (Orden Oficial en Git)"]
        D1["👤 Ingeniero"] -->|"Escribe estado deseado"| Y["📄 archivo.yaml (Orden)"]
        Y -->|"k apply -f archivo.yaml\n(Qué bandeja final quiero)"| API2["🛎️ kube-apiserver (Caja)"]
    end

    linkStyle 0 stroke:#38BDF8,stroke-width:2.5px
    linkStyle 1 stroke:#10B981,stroke-width:2.5px
    linkStyle 2 stroke:#F59E0B,stroke-width:2.5px
```

| Característica | ⚡ Modo Imperativo / Interactivo | 📜 Modo Declarativo |
| :--- | :--- | :--- |
| **En ☕ KubeCafé** | Pides en el mostrador a viva voz: *"¡Sírvanme un expreso rápido!"*. | Entregas una orden escrita y firmada con la receta exacta que queda archivada. |
| **¿Qué le dices a K8s?** | **Cómo** hacer algo mediante órdenes directas en la terminal. | **Qué** estado final deseas alcanzar descrito en un archivo `.yaml`. |
| **Comandos típicos** | `k run`, `k create`, `k expose`, `k scale`, `k edit`, `k delete pod X` | `k apply -f archivo.yaml`, `k diff -f archivo.yaml`, `k delete -f archivo.yaml` |
| **Trazabilidad / Auditoría** | ❌ Baja (si no guardas el comando, nadie sabe qué cambiaste). | ✅ Alta (el archivo YAML vive en Git con historial de commits y PRs). |
| **Idempotencia** | ❌ Si ejecutas `k run mi-pod` dos veces, la segunda vez falla (`AlreadyExists`). | ✅ Si ejecutas `k apply -f pod.yaml` 10 veces, K8s solo aplica cambios si los hay. |
| **¿Cuándo usarlo?** | Laboratorios rápidos, *troubleshooting* en vivo y exámenes (**CKA / CKAD**). | **Siempre en Producción**, ambientes compartidos, CI/CD y GitOps (ArgoCD/Flux). |

</details>

<details>
<summary><img src="../../recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>⚡ 2. Creación interactiva e imperativa (<code>k run</code>, <code>k exec</code>)</b></summary>
<br>

#### A. Crear un Pod rápidamente desde la terminal (`k run`)

```bash
# Crear un Pod con Nginx exponiendo el puerto 80 y agregando etiquetas (labels):
k run pod-rapido --image=nginx:alpine --port=80 --labels="entorno=lab,semana=1"

# Verificar que está corriendo:
k get pods --show-labels
```

#### B. Crear un Pod temporal e interactivo de diagnóstico (`--rm -it`)

```bash
# Levanta Busybox, abre una shell interactiva (-it) y lo borra al escribir 'exit' (--rm):
k run debug-red --rm -it --image=busybox:1.36 --restart=Never -- sh

# Dentro del Pod puedes probar:
# / # nslookup kubernetes.default
# / # wget -qO- http://localhost
# / # exit
```

#### C. Ejecutar un comando puntual o abrir sesión en un Pod existente (`k exec`)

```bash
# 1. Ejecutar un comando puntual sin quedarte adentro:
k exec pod-rapido -- nginx -v
k exec pod-rapido -- ls -la /usr/share/nginx/html

# 2. Entrar de forma interactiva (-it) a la terminal del Pod:
k exec -it pod-rapido -- sh
```

</details>

<details>
<summary><img src="../../recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>🧪 3. Simulación con <code>--dry-run</code> y exportación a YAML</b></summary>
<br>

> **El secreto de velocidad:** No escribas YAML desde cero. Usa `--dry-run=client -o yaml` para generar la plantilla y redirígela a un archivo con `>`.

- **`--dry-run=client`:** Simula localmente en tu equipo (no envía nada al clúster).
- **`--dry-run=server`:** Envía la petición al API Server para validar permisos, cuotas y *Admission Controllers*, pero **no guarda el objeto en `etcd`**.

```bash
# 1. Ver en pantalla cómo sería el YAML de un Pod sin crearlo:
k run mi-servidor --image=nginx:alpine --port=80 --dry-run=client -o yaml

# 2. Exportar esa plantilla directamente a un archivo YAML:
k run mi-servidor --image=nginx:alpine --port=80 --dry-run=client -o yaml > mi-servidor-pod.yaml

# 3. Crear un Pod con variables y comando personalizado en un archivo:
k run tarea-batch --image=busybox:1.36 --env="CIUDAD=Medellin" --dry-run=client -o yaml -- sh -c "echo Hola && sleep 3600" > tarea-batch.yaml

# 4. Validar contra el servidor un archivo YAML existente:
k apply -f semana-01-arquitectura/1.ejemplos/01-mi-primer-pod.yaml --dry-run=server

# 5. Exportar el manifiesto completo de un Pod que YA está corriendo:
k get pod hola-medellin -o yaml > hola-medellin-backup.yaml
```

</details>

<details>
<summary><img src="../../recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>📖 4. Ayuda en terminal (<code>--help</code>, <code>kubectl explain</code> y <code>--recursive</code>)</b></summary>
<br>

```bash
# Ver ejemplos oficiales de uso:
k run --help
k apply --help
k create --help

# Explicar la estructura raíz de un Pod y navegar sus campos con puntos (.):
k explain pod
k explain pod.spec.containers.ports
k explain pod.spec.containers.livenessProbe
k explain pod.spec.containers.resources

# Ver el árbol completo de propiedades o filtrar con grep:
k explain pod --recursive
k explain pod.spec.containers --recursive
k explain pod.spec --recursive | grep -i -C 3 "probe"
```

</details>

<details>
<summary><img src="../../recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>🔄 5. Ciclo de vida con manifiestos (<code>apply</code>, <code>create</code>, <code>replace</code>, <code>delete</code>)</b></summary>
<br>

| Acción | Comando | ¿Qué hace exactamente? |
| :--- | :--- | :--- |
| **Aplicar (Crear o Actualizar)** | `k apply -f archivo.yaml` | **Estándar Declarativo.** Si no existe lo crea; si ya existe aplica solo el cambio. |
| **Crear (Estricto)** | `k create -f archivo.yaml` | **Imperativo con archivo.** Da error si el objeto ya existe. |
| **Comparar antes de actualizar** | `k diff -f archivo.yaml` | Muestra qué líneas cambiarían en el clúster si hicieras `k apply -f`. |
| **Reemplazar** | `k replace -f archivo.yaml` | Sustituye el objeto vivo por el archivo completo (debe existir). |
| **Recrear forzosamente** | `k replace --force -f archivo.yaml` | Borra el Pod y lo vuelve a crear (útil para campos inmutables). |
| **Actualizar en caliente** | `k edit pod <nombre>` o `k set image...` | Edita el YAML vivo o cambia una imagen sin tocar tu archivo local. |
| **Eliminar** | `k delete -f archivo.yaml` | Borra únicamente los recursos definidos en ese archivo `.yaml`. |

```bash
# Desde la raíz del repositorio:
k apply -f semana-01-arquitectura/1.ejemplos/01-mi-primer-pod.yaml
k label -f semana-01-arquitectura/1.ejemplos/01-mi-primer-pod.yaml ambiente=desarrollo --overwrite
k set image pod/hola-medellin servidor-web=nginx:1.27-alpine
k edit pod hola-medellin
k replace --force -f semana-01-arquitectura/1.ejemplos/01-mi-primer-pod.yaml
k delete -f semana-01-arquitectura/1.ejemplos/01-mi-primer-pod.yaml
```

</details>

---

<a id="ejemplo-01"></a>

## ☕ Ejemplo 01 · Tu primer Pod básico

| Dato | Valor |
| :--- | :--- |
| **Archivo YAML** | [`01-mi-primer-pod.yaml`](./01-mi-primer-pod.yaml) |
| **Nombre del Pod** | `hola-medellin` |
| **Contenedor** | `servidor-web` (`nginx:alpine`, puerto `80`) |
| **En KubeCafé** | Una bandeja (`Pod`) con una sola taza de café (`servidor-web`). |

**1. Aplicar el manifiesto**

```bash
k apply -f semana-01-arquitectura/1.ejemplos/01-mi-primer-pod.yaml
```

**2. Verificar estado, IP, nodo y etiquetas**

```bash
k get pod hola-medellin -o wide
k get pod hola-medellin --show-labels
```

**3. Abrir en el navegador con `port-forward`**

```bash
k port-forward pod/hola-medellin 8080:80
```

👉 Abre **[http://localhost:8080](http://localhost:8080)** (o ejecuta `curl http://localhost:8080`). Presiona `Ctrl + C` para cerrar el túnel.

**4. Inspeccionar eventos y limpiar**

```bash
k describe pod hola-medellin
k delete -f semana-01-arquitectura/1.ejemplos/01-mi-primer-pod.yaml
```

> ⬆️ [Volver al catálogo](#catalogo) · ➡️ [Siguiente: Ejemplo 02 — Sidecar](#ejemplo-02)

---

<a id="ejemplo-02"></a>

## 🥛 Ejemplo 02 · Multi-Contenedor / Patrón Sidecar

| Dato | Valor |
| :--- | :--- |
| **Archivo YAML** | [`02-pod-multi-contenedor.yaml`](./02-pod-multi-contenedor.yaml) |
| **Nombre del Pod** | `pod-dos-contenedores` |
| **Contenedores** | `servidor-web` (Nginx `:80`) + `generador-contenido` (Busybox sidecar) |
| **Volumen compartido** | `contenido-compartido` (`emptyDir`) |

```mermaid
graph LR
    subgraph Pod ["🍽️ Pod: pod-dos-contenedores (Misma IP / Localhost)"]
        subgraph V ["💾 Volumen Compartido (emptyDir)"]
            F["📄 index.html"]
        end
        C2["🥛 Sidecar: generador-contenido"] -->|"Escribe datos cada 5s"| V
        V -->|"Lee y sirve"| C1["☕ Principal: servidor-web (Nginx :80)"]
    end
    U["👤 Cliente / Navegador"] -->|"Puerto 8080"| C1

    linkStyle 0 stroke:#38BDF8,stroke-width:2.5px
    linkStyle 1 stroke:#10B981,stroke-width:2.5px
    linkStyle 2 stroke:#F59E0B,stroke-width:2.5px
```

> Dos contenedores en el mismo Pod comparten **IP/red** (`localhost`), **almacenamiento** (`emptyDir`) y **ciclo de vida** (nacen y mueren juntos en el mismo nodo).

**1. Aplicar y esperar `READY 2/2`**

```bash
k apply -f semana-01-arquitectura/1.ejemplos/02-pod-multi-contenedor.yaml
k get pod pod-dos-contenedores
```

**2. Ver logs de cada contenedor usando `-c`**

```bash
k logs pod-dos-contenedores -c servidor-web
k logs pod-dos-contenedores -c generador-contenido
```

**3. Inspeccionar el archivo compartido y probar en navegador**

```bash
k exec -it pod-dos-contenedores -c servidor-web -- cat /usr/share/nginx/html/index.html
k port-forward pod/pod-dos-contenedores 8080:80
```

👉 Abre **[http://localhost:8080](http://localhost:8080)** y refresca cada pocos segundos para ver la fecha actualizarse sola.

**4. Limpiar**

```bash
k delete -f semana-01-arquitectura/1.ejemplos/02-pod-multi-contenedor.yaml
```

> ⬅️ [Ejemplo 01](#ejemplo-01) · ⬆️ [Catálogo](#catalogo) · ➡️ [Siguiente: Ejemplo 03 — Recursos y Downward API](#ejemplo-03)

---

<a id="ejemplo-03"></a>

## ⚖️ Ejemplo 03 · Recursos y variables con Downward API

| Dato | Valor |
| :--- | :--- |
| **Archivo YAML** | [`03-pod-con-recursos-y-env.yaml`](./03-pod-con-recursos-y-env.yaml) |
| **Nombre del Pod** | `pod-recursos-y-variables` |
| **Contenedor** | `app-demo` (`busybox:1.36`) |
| **Conceptos** | `requests` (`50m` / `64Mi`), `limits` (`200m` / `128Mi`) y `valueFrom.fieldRef` |

**1. Aplicar y comprobar estado**

```bash
k apply -f semana-01-arquitectura/1.ejemplos/03-pod-con-recursos-y-env.yaml
k get pod pod-recursos-y-variables
```

**2. Ver variables inyectadas por la Downward API en los logs**

```bash
k logs pod-recursos-y-variables -f
```

Salida esperada (presiona `Ctrl + C` para salir):

```text
=== Contenedor con variables y límites configurados ===
Entorno: laboratorio-medellin
Mensaje: Bienvenidos a Fundamentos de Kubernetes
Nombre del Pod (Downward API): pod-recursos-y-variables
IP del Pod: 10.244.0.7
```

**3. Validar entorno y límites aplicados**

```bash
k exec pod-recursos-y-variables -- env | grep -E "ENTORNO|MENSAJE|MI_POD"
k describe pod pod-recursos-y-variables | grep -A 8 "Limits:"
```

**4. Limpiar**

```bash
k delete -f semana-01-arquitectura/1.ejemplos/03-pod-con-recursos-y-env.yaml
```

> ⬅️ [Ejemplo 02](#ejemplo-02) · ⬆️ [Catálogo](#catalogo) · ➡️ [Siguiente: Ejemplo 04 — InitContainers](#ejemplo-04)

---

<a id="ejemplo-04"></a>

## 🧼 Ejemplo 04 · Inicialización con `initContainers`

| Dato | Valor |
| :--- | :--- |
| **Archivo YAML** | [`04-pod-con-init-container.yaml`](./04-pod-con-init-container.yaml) |
| **Nombre del Pod** | `pod-con-init-container` |
| **InitContainer** | `inicializador` (`busybox:1.36` genera `/trabajo/index.html`) |
| **Principal** | `servidor-web` (`nginx:alpine` sirve `/usr/share/nginx/html`) |

```mermaid
flowchart TD
    S1_INIT["1️⃣ initContainer: inicializador\n(Prepara /trabajo/index.html)"] -->|"Exit 0 ✅"| S1_VOL["📁 Volumen emptyDir\ndatos-inicio"]
    S1_VOL -->|"Montado en /usr/share/nginx/html"| S1_MAIN["2️⃣ Contenedor Principal:\nservidor-web (Nginx)"]

    style S1_INIT fill:#d97706,color:#fff
    style S1_VOL fill:#7c3aed,color:#fff
    style S1_MAIN fill:#16a34a,color:#fff

    linkStyle 0 stroke:#10B981,stroke-width:2.5px
    linkStyle 1 stroke:#38BDF8,stroke-width:2.5px
```

**1. Aplicar y observar la transición `Init:0/1` → `Running`**

```bash
k apply -f semana-01-arquitectura/1.ejemplos/04-pod-con-init-container.yaml && k get pod pod-con-init-container -w
```

*(Presiona `Ctrl + C` cuando llegue a `1/1 Running`.)*

**2. Ver logs del `initContainer`**

```bash
k logs pod-con-init-container -c inicializador
```

**3. Comprobar la página generada y limpiar**

```bash
k port-forward pod/pod-con-init-container 8080:80
```

👉 Abre **[http://localhost:8080](http://localhost:8080)** y luego limpia:

```bash
k delete -f semana-01-arquitectura/1.ejemplos/04-pod-con-init-container.yaml
```

> ⬅️ [Ejemplo 03](#ejemplo-03) · ⬆️ [Catálogo](#catalogo) · ➡️ [Siguiente: Ejemplo 05 — Sondas de Salud](#ejemplo-05)

---

<a id="ejemplo-05"></a>

## 🌡️ Ejemplo 05 · Sondas de salud y auto-recuperación

| Dato | Valor |
| :--- | :--- |
| **Archivo YAML** | [`05-pod-con-health-checks.yaml`](./05-pod-con-health-checks.yaml) |
| **Nombre del Pod** | `pod-con-health-checks` |
| **Sondas** | `readinessProbe` (¿listo para tráfico?) + `livenessProbe` (¿sigue vivo?) |

| Sonda | ¿Qué pasa si falla? |
| :--- | :--- |
| **`readinessProbe`** | Pasa a `0/1 NotReady` y **deja de recibir tráfico**, pero **NO** se reinicia. |
| **`livenessProbe`** | Kubernetes **mata el contenedor y lo reinicia automáticamente**. |

**1. Aplicar y ver cómo pasa de `0/1` a `1/1 Running`**

```bash
k apply -f semana-01-arquitectura/1.ejemplos/05-pod-con-health-checks.yaml && k get pod pod-con-health-checks -w
```

**2. Inspeccionar la configuración de sondas**

```bash
k describe pod pod-con-health-checks | grep -E "Liveness|Readiness" -A 3
```

**3. Simular una falla para ver la auto-recuperación (`RESTARTS: 1`)**

```bash
# Terminal 1 (vigilar el Pod):
k get pod pod-con-health-checks -w

# Terminal 2 (provocar error 404):
k exec pod-con-health-checks -- mv /usr/share/nginx/html/index.html /usr/share/nginx/html/index.bak
```

En ~15 segundos verás pasar el Pod a `0/1` y luego reiniciarse automáticamente con `RESTARTS: 1` y el archivo restaurado.

**4. Limpiar**

```bash
k delete -f semana-01-arquitectura/1.ejemplos/05-pod-con-health-checks.yaml
```

> ⬅️ [Ejemplo 04](#ejemplo-04) · ⬆️ [Catálogo](#catalogo) · ➡️ [Siguiente: Ejemplo 06 — IA con Ollama](#ejemplo-06)

---

<a id="ejemplo-06"></a>

## 🤖 Ejemplo 06 · Inferencia de IA local con Ollama

| Dato | Valor |
| :--- | :--- |
| **Archivo YAML** | [`06-pod-inferencia-ia-ollama.yaml`](./06-pod-inferencia-ia-ollama.yaml) |
| **Nombre del Pod** | `pod-inferencia-ia` |
| **Contenedor** | `motor-ollama` (`ollama/ollama:latest`, puerto `11434`) |
| **Modelo sugerido** | `smollm2:135m` (~90 MB, fluido en CPU) |

```mermaid
flowchart LR
    U["👨‍💻 Tú (Terminal / curl)"] -->|"port-forward :11434"| API["⚙️ Contenedor: motor-ollama\n(API REST :11434)"]
    subgraph PodIA ["🍽️🤖 Pod: pod-inferencia-ia"]
        API -->|"Carga pesos GGUF"| V[("💾 Volumen emptyDir\n(/root/.ollama)")]
        P["🌡️ readinessProbe & livenessProbe\n(GET / :11434)"] -.->|"Vigila salud"| API
        R["⚖️ Limits: 2Gi RAM / 2 CPU"] -.->|"Protege al Nodo"| API
    end

    linkStyle 0 stroke:#38BDF8,stroke-width:2.5px
    linkStyle 1 stroke:#10B981,stroke-width:2.5px
    linkStyle 2 stroke:#F59E0B,stroke-width:2.5px
    linkStyle 3 stroke:#F97316,stroke-width:2.5px
```

**1. Desplegar el Pod y descargar el micro-modelo**

```bash
k apply -f semana-01-arquitectura/1.ejemplos/06-pod-inferencia-ia-ollama.yaml
k get pod pod-inferencia-ia -w
```

Cuando esté `1/1 Running`:

```bash
k exec -it pod-inferencia-ia -- ollama pull smollm2:135m
```

**2. Probar en terminal o como API REST**

```bash
# Opción A — Pregunta directa en terminal:
k exec -it pod-inferencia-ia -- ollama run smollm2:135m "Explain what a Kubernetes Pod is in two short sentences"

# Opción B — Exponer API REST (:11434):
k port-forward pod/pod-inferencia-ia 11434:11434
```

En otra terminal (con `port-forward` abierto):

```bash
curl http://localhost:11434/api/generate -d '{
  "model": "smollm2:135m",
  "prompt": "Why do we use containers and Kubernetes?",
  "stream": false
}'
```

**3. Limpiar**

```bash
k delete -f semana-01-arquitectura/1.ejemplos/06-pod-inferencia-ia-ollama.yaml
```

> ⬅️ [Ejemplo 05](#ejemplo-05) · ⬆️ [Catálogo](#catalogo) · ➡️ [Siguiente: Ejemplo 07 — Observabilidad](#ejemplo-07)

---

<a id="ejemplo-07"></a>

## 📊 Ejemplo 07 · Observabilidad sencilla (métricas, logs y eventos)

| Dato | Valor |
| :--- | :--- |
| **Archivo YAML** | [`07-pod-observabilidad-metricas-logs.yaml`](./07-pod-observabilidad-metricas-logs.yaml) |
| **Nombre del Pod** | `pod-observabilidad-kubecafe` |
| **Contenedores** | `configurar-medidor-nginx` (*init*), `app-cafetera` (Nginx `:80`), `exportador-metricas` (Prometheus `:9113`), `simulador-pedidos` (logs JSON) |

```mermaid
flowchart LR
    subgraph PodObs ["🍽️📊 Pod: pod-observabilidad-kubecafe"]
        S["📢 Sidecar: simulador-pedidos\n(Pide café cada 3s y emite Logs JSON)"] -->|"GET http://localhost:80"| C1["☕ Principal: app-cafetera\n(Nginx + /stub_status)"]
        E["📈 Sidecar: exportador-metricas\n(nginx-prometheus-exporter :9113)"] -->|"Lee /stub_status"| C1
    end
    U["👨‍💻 Tú (Terminal / Navegador)"] -->|"port-forward :9113/metrics"| E
    U -->|"stern / kubectl logs"| S

    linkStyle 0 stroke:#38BDF8,stroke-width:2.5px
    linkStyle 1 stroke:#10B981,stroke-width:2.5px
    linkStyle 2 stroke:#F59E0B,stroke-width:2.5px
    linkStyle 3 stroke:#F97316,stroke-width:2.5px
```

**1. (Opcional) Activar `metrics-server` en Kind para usar `kubectl top`**

```bash
k apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
k patch deployment metrics-server -n kube-system --type='json' \
  -p='[{"op": "add", "path": "/spec/template/spec/containers/0/args/-", "value": "--kubelet-insecure-tls"}]'
k top nodes
k top pods --containers
```

**2. Desplegar el Pod y seguir logs JSON**

```bash
k apply -f semana-01-arquitectura/1.ejemplos/07-pod-observabilidad-metricas-logs.yaml
k get pod pod-observabilidad-kubecafe
k logs -f pod-observabilidad-kubecafe -c simulador-pedidos
```

**3. Consultar métricas Prometheus (`:9113/metrics`) y eventos**

```bash
k port-forward pod/pod-observabilidad-kubecafe 9113:9113
```

En otra terminal (o abre **[http://localhost:9113/metrics](http://localhost:9113/metrics)**):

```bash
curl -s http://localhost:9113/metrics | grep ^nginx_
k get events --sort-by='.lastTimestamp' -w
```

**4. Limpiar**

```bash
k delete -f semana-01-arquitectura/1.ejemplos/07-pod-observabilidad-metricas-logs.yaml
```

---

<div align="center">

⬅️ [Semana 01](../README.md) · ⬆️ [Catálogo](#catalogo) · 🏠 [Inicio](../../README.md) · [Siguiente: Retos Rotos ➡️](../2.reto-roto/README.md)

</div>
