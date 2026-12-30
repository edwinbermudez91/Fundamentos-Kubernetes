# ![🐳 Semana 0: Fundamentos de Docker — De Código a Contenedor para Kubernetes](../recursos/titulos/readme-semana-0-fundamentos-de-docker-de-c-digo-a-1fed713e66.svg)

> 🏠 [Inicio](../README.md) · 🎓 [Certificados](../certificados/README.md) · [Siguiente: Semana 01](../semana-01-arquitectura/README.md) ➡️

¡Bienvenido al punto de partida! Antes de que Kubernetes pueda orquestar, balancear y autorreparar aplicaciones, necesitamos lo más elemental: **el contenedor**.

En este módulo aprenderás qué es un contenedor, cómo escribir un `Dockerfile`, cómo construir y correr imágenes con Docker y cómo se conecta todo con Kubernetes.

Consulta el [glosario inicial](../README.md#glosario-inicial) si encuentras términos nuevos.

---

## 🧭 Antes de empezar

**Nivel** Inicial · **Duración estimada** 60–90 min de práctica guiada + tiempo de retos · **Requisito** Terminal y Docker (`docker info`) o el playground en línea.

### 🗺️ Tu ruta guiada en esta semana (síguela en orden)

| Paso | Qué hacer | Acceso directo |
| :---: | :--- | :--- |
| **1** | **Mira la clase y la presentación (PDF)** | <img src="../recursos/insignias/botones/icon-pdf.svg" height="14" align="absmiddle" alt="PDF" /> [**`0.Fundamentos-Docker.pdf`**](../recursos/diapositivas/0.Fundamentos-Docker.pdf) · <img src="../recursos/insignias/botones/icon-youtube.svg" width="14" height="14" align="absmiddle" alt="YouTube" /> [Sesión 1](https://www.youtube.com/watch?v=kcOfQfzBeLI) · <img src="../recursos/insignias/botones/icon-youtube.svg" width="14" height="14" align="absmiddle" alt="YouTube" /> [Sesión 2](https://www.youtube.com/watch?v=fATTA7wIA7Q&t=3294s) |
| **2** | **Prepara dónde practicar** (sin instalar nada o en tu equipo) | 🧪 [Playground iximiuz](https://labs.iximiuz.com/trainings/fundamentos-de-docker-y-kubernetes-2ae16ea8/) *(o verifica `docker info`)* |
| **3** | **Entiende lo esencial** (VMs vs Contenedores, KubeCafé y comandos) | [🧠 Conceptos clave](#-conceptos-clave-en-2-minutos) |
| **4** | **Haz la práctica guiada** (6 ejemplos paso a paso) | [🧪 Abrir `1.ejemplos/`](./1.ejemplos/README.md) |
| **5** | **Resuelve los 5 retos rotos** (`+50 XP`) | [💥 Abrir `2.reto-roto/`](./2.reto-roto/README.md) |
| **6** | **Conecta con Kubernetes**, cierra la semana y avanza | [🌉 Puente a K8s](#-el-puente-de-docker-a-kubernetes) · [📋 Cierre](#cierre-de-la-semana) · [Semana 01 ➡️](../semana-01-arquitectura/README.md) |

<details>
<summary><img src="../recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>📚 Documentación oficial, comunidad y recursos extra</b></summary>

- **Documentación oficial de Docker:** [Docker Docs](https://docs.docker.com/) · [Referencia de Dockerfile](https://docs.docker.com/reference/dockerfile/) · [Referencia de CLI](https://docs.docker.com/reference/cli/docker/) · [Guía de Volúmenes](https://docs.docker.com/engine/storage/volumes/) · [Guía de Redes](https://docs.docker.com/engine/network/) · [Mejores Prácticas de Dockerfile](https://docs.docker.com/develop/develop-images/dockerfile_best-practices/)
- **Comunidad oficial CNCF:** [Únete a Cloud Native Medellín en CNCF Community Groups](https://ocgroups.dev/cncf/group/2majk4r)
- **Práctica extra en navegador:** [KodeKloud Studio — Docker Labs](https://kodekloud.com/studio/labs/docker)

</details>

---

## 🎯 Objetivos de Aprendizaje

Al terminar esta semana podrás:

1. Construir una imagen con un `Dockerfile` y ejecutar un contenedor.
2. Publicar el puerto de la aplicación y comprobar la respuesta HTTP.
3. Detectar errores de configuración y reducir los privilegios del proceso.

---

## 🧠 Conceptos clave en 2 minutos

Seguro has escuchado el dilema más viejo de la informática:
> *— "¡Pero en mi máquina sí funciona!"*  
> *— "¡Pues entonces llevemos tu máquina a producción!"* 😅

Eso es exactamente lo que hace un contenedor: empaqueta tu código junto con sus dependencias, librerías, variables y configuraciones en una unidad estándar, inmutable y ligera.

### 1. ¿Máquinas Virtuales (VMs) vs. Contenedores?

```mermaid
graph TB
    subgraph VM ["🖥️ Máquina Virtual (Pesada)"]
        A1["Tu Aplicación"] --> L1["Librerías / Binarios"]
        L1 --> OS1["Sistema Operativo Completo (Guest OS: GBs)"]
        OS1 --> HYP["Hipervisor (VirtualBox, VMware)"]
        HYP --> HOST1["Sistema Operativo Host e Infraestructura"]
    end

    subgraph DOCKER ["🐳 Contenedores (Ligeros)"]
        A2["Tu Aplicación"] --> L2["Librerías / Binarios"]
        L2 --> DE["Docker Engine / Contenedor"]
        DE --> KERNEL["Kernel Compartido del Sistema Operativo (Linux)"]
        KERNEL --> HOST2["Infraestructura"]
    end

    linkStyle 0 stroke:#38BDF8,stroke-width:2.5px
    linkStyle 1 stroke:#10B981,stroke-width:2.5px
    linkStyle 2 stroke:#F59E0B,stroke-width:2.5px
    linkStyle 3 stroke:#F97316,stroke-width:2.5px
    linkStyle 4 stroke:#A855F7,stroke-width:2.5px
    linkStyle 5 stroke:#22D3EE,stroke-width:2.5px
    linkStyle 6 stroke:#EC4899,stroke-width:2.5px
    linkStyle 7 stroke:#38BDF8,stroke-width:2.5px
```

* **Máquina Virtual:** Incluye un sistema operativo entero dentro de otro. Tarda minutos en encender y consume gigabytes de RAM.
* **Contenedor:** No duplica el sistema operativo. Comparte el **Kernel de Linux** con el anfitrión y aísla los procesos mediante dos tecnologías nativas:
  * **Namespaces:** Le dan al contenedor la ilusión de tener su propia red, sus propios procesos (PID 1) y su propio sistema de archivos.
  * **Cgroups (Control Groups):** Le ponen un techo de consumo de CPU y memoria RAM para que no tumbe el computador anfitrión.

### 2. Anatomía del Ecosistema Docker (Del Grano a la Taza)

```mermaid
flowchart LR
    G["🌱 Código Fuente\n(Grano verde)"] --> DF["📜 Dockerfile\n(Receta del tostador)"]
    DF -->|"docker build"| IMG["📦 Imagen OCI\n(Bolsa de café sellada)"]
    IMG -->|"docker push"| REG["🏪 Registry\n(Bodega Mayorista)"]
    IMG -->|"docker run"| CONT["☕ Contenedor\n(Taza de café servida)"]
    IMG -->|"kind load"| K8S["☸️ Clúster Kind / KubeCafé\n(Mesas de barismo)"]

    style G fill:#f1f8e9,stroke:#558b2f,stroke-width:2px,color:#000
    style DF fill:#e1f5fe,stroke:#0288d1,stroke-width:2px,color:#000
    style IMG fill:#fff3e0,stroke:#f57c00,stroke-width:2px,color:#000
    style CONT fill:#e8f5e9,stroke:#388e3c,stroke-width:2px,color:#000
    style K8S fill:#fce4ec,stroke:#c2185b,stroke-width:2px,color:#000

    linkStyle 0 stroke:#38BDF8,stroke-width:2.5px
    linkStyle 1 stroke:#10B981,stroke-width:2.5px
    linkStyle 2 stroke:#F59E0B,stroke-width:2.5px
    linkStyle 3 stroke:#F97316,stroke-width:2.5px
    linkStyle 4 stroke:#A855F7,stroke-width:2.5px
```

1. **`Dockerfile`:** Archivo de texto plano con instrucciones para construir la imagen.
2. **Imagen (`Image`):** Paquete de solo lectura compuesto por capas. Es inmutable: si cambias una línea de código, se genera una nueva versión/tag.
3. **Contenedor (`Container`):** Una instancia viva de una imagen. Agrega una capa temporal de lectura y escritura encima de la imagen.
4. **Registro (`Registry`):** Catálogo remoto (como Docker Hub o GitHub Packages) donde almacenas y descargas imágenes con `docker pull` y `docker push`.

### 3. ☕ La Analogía de KubeCafé (El hilo conductor de la Semana 00 a la 06)

Para entender Docker y cómo se conecta con Kubernetes, imagina que estamos montando una cafetería de especialidad de alta escala (**KubeCafé**):

| Concepto en Semana 00 | En KubeCafé | ¿Qué significa en la práctica? |
| :--- | :--- | :--- |
| **Código Fuente (`app.py`)** | 🌱 **Grano verde / crudo** | Tu receta original y lógica de negocio sin procesar. |
| **`Dockerfile`** | 📜 **Receta del tostador** | Pasos exactos escritos en texto para tostar, moler y empacar. |
| **Imagen Docker (`Image`)** | 📦 **Bolsa de café sellada** | Paquete inmutable sellado al vacío: sabe exactamente igual en Medellín, Bogotá o Tokio. |
| **Registry (`Harbor / Hub`)** | 🏪 **Bodega Mayorista** | Almacén central donde guardas y distribuyes tus bolsas selladas (`docker push` / `pull`). |
| **Contenedor (`Container`)** | ☕ **Taza de café servida** | La bebida caliente ya preparada y ejecutándose en memoria RAM y CPU. |
| **Kubernetes (Semanas 01–06)** | 🏢 **Operación completa de KubeCafé** | Pone las tazas en **🍽️ Bandejas (`Pods`)** sobre **🪵 Mesas de barismo (`Nodes`)** atendidas por **👨‍🍳 Baristas (`kubelet`)**, **🤵 Meseros (`Services`)** y una **🏢 Oficina de Gerencia (`Control Plane`)**. |

👉 *¿Quieres ver cómo se conecta toda la cafetería hasta la Semana 06? Explora la guía: [**☕ Kubernetes explicado con la Analogía del Café (KubeCafé)**](../recursos/de-un-tinto-a-kubernetes.md).*

<details>
<summary><img src="../recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>🛠️ Comandos esenciales de Docker (chuleta rápida)</b></summary>

| ¿Qué quiero hacer? | Comando | Explicación sencilla |
| :--- | :--- | :--- |
| **Construir una imagen** | `docker build -t mi-app:v1.0 .` | Lee el `Dockerfile` en el directorio actual (`.`) y le pone el tag `mi-app:v1.0`. |
| **Listar imágenes locales** | `docker images` | Muestra qué imágenes tienes descargadas o construidas en tu máquina. |
| **Correr un contenedor** | `docker run -d -p 8080:80 --name mi-servidor nginx:alpine` | `-d`: en segundo plano.<br>`-p 8080:80`: conecta puerto 8080 de tu máquina con el 80 del contenedor.<br>`--name`: nombre amigable. |
| **Ver contenedores activos** | `docker ps` | Muestra los contenedores que están corriendo actualmente. |
| **Ver todos los contenedores** | `docker ps -a` | Muestra activos y detenidos (útil si fallaron al arrancar). |
| **Ver logs en vivo** | `docker logs -f mi-servidor` | Muestra la salida estándar y errores que escupe la app. |
| **Entrar a la terminal del contenedor** | `docker exec -it mi-servidor sh` | Abre una terminal interactiva (`-it`) dentro del contenedor. |
| **Detener un contenedor** | `docker stop mi-servidor` | Envía una señal `SIGTERM` para apagarlo limpiamente. |
| **Eliminar un contenedor** | `docker rm mi-servidor` | Elimina el contenedor detenido de tu disco. |
| **Revisar contenedores detenidos** | `docker ps -a` | Identifica los contenedores de tu práctica antes de eliminarlos por nombre con `docker rm`. |

</details>

<details>
<summary><img src="../recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>🛡️ Buenas prácticas al construir imágenes (de novato a pro)</b></summary>

| Buena Práctica | ¿Por qué es obligatoria? | Ejemplo en el `Dockerfile` |
| :--- | :--- | :--- |
| **1. Nunca corras como `root`** | Por defecto los contenedores corren como superusuario (UID 0). Si tu app es vulnerada, el atacante puede escapar al host o nodo de K8s. | `RUN adduser -u 10001 -S appuser`<br>`USER appuser` |
| **2. Usa siempre `.dockerignore`** | Evita que se filtren contraseñas (`.env`), llaves SSH o carpetas pesadas (`.git/`, `node_modules/`, cachés). | Crear archivo `.dockerignore` listando `.env`, `*.log`, `.git/`. |
| **3. Fija versiones (Pinned Tags)** | Evita usar `:latest` porque puede cambiar en cualquier momento y romper tu despliegue sin previo aviso. | `FROM python:3.12-alpine` en lugar de `FROM python:latest`. |
| **4. Asigna propiedad al copiar (`--chown`)** | Evita errores de permisos donde el usuario sin privilegios no puede leer o escribir sus propios archivos. | `COPY --chown=appuser:appgroup app.py .` |
| **5. Escucha en `0.0.0.0`, no en `127.0.0.1`** | En Docker, `127.0.0.1` es el loopback interno y rechazará peticiones que vengan de fuera del contenedor. | `HTTPServer(("0.0.0.0", 8080), ...)` |
| **6. Usa la forma `exec` en `CMD`** | Usar corchetes `["python", "app.py"]` permite que el proceso reciba señales del SO (`SIGTERM`) para apagarse limpiamente. | `CMD ["python", "app.py"]` en vez de `CMD python app.py`. |
| **7. Escanea vulnerabilidades con Trivy** | Detecta CVEs en paquetes del SO y dependencias antes de desplegar en producción. | `trivy image --severity HIGH,CRITICAL mi-app:v1.0`<br>*(Ver [Guía de Trivy](../recursos/guia-trivy-seguridad.md))* |

</details>

---

## 🧪 Práctica guiada: 6 Ejemplos (`1.ejemplos/`)

Ejecuta los laboratorios en orden. Cada uno incluye su código, su `Dockerfile` y una guía paso a paso:

| # | Laboratorio | Conceptos Clave | Guía Paso a Paso |
| :-: | :--- | :--- | :--- |
| **01** | **Servidor Web Estático** | `FROM`, `COPY`, `EXPOSE` y `CMD` con Nginx sobre Alpine Linux (~25MB). | 🔗 [Ver Guía del Ejemplo 01](./1.ejemplos/01-servidor-web-html/README.md) |
| **02** | **API REST con Buenas Prácticas** | Usuario no-root (`appuser`), variables de entorno (`ENV`), `.dockerignore`, proceso PID 1 e interfaz interactiva animada. | 🔗 [Ver Guía del Ejemplo 02](./1.ejemplos/02-app-python-api/README.md) |
| **03** | **Redes y Comunicación entre Contenedores** | Redes bridge personalizadas (`docker network create`), resolución DNS automática por nombre y aislamiento de red. | 🔗 [Ver Guía del Ejemplo 03](./1.ejemplos/03-redes-comunicacion-contenedores/README.md) |
| **04** | **Almacenamiento y Persistencia con Volúmenes** | Datos efímeros vs **Named Volumes** (`docker volume`) vs **Bind Mounts** (`-v`), evitando la pérdida de datos al recrear contenedores. | 🔗 [Ver Guía del Ejemplo 04](./1.ejemplos/04-almacenamiento-y-volumenes/README.md) |
| **05** | **Registro de Imágenes con Harbor** | Autenticación, etiquetado (`tag`), publicación (`push`), escaneo de seguridad en registro y descarga (`pull`). | 🔗 [Ver Guía del Ejemplo 05](./1.ejemplos/05-registro-imagenes-harbor/README.md) |
| **06** | **IA Local con Ollama** | Modelo de lenguaje en CPU dentro de Docker, límites de recursos, volumen para modelos, `Modelfile` y API REST segura en localhost. | 🔗 [Ver Guía del Ejemplo 06](./1.ejemplos/06-ia-local-ollama/README.md) |

> 👉 Empieza aquí: [**Abrir índice de `1.ejemplos/`**](./1.ejemplos/README.md)

---

## 💥 Retos rotos de la Semana 0 (`2.reto-roto/` · `+50 XP`)

En [`2.reto-roto/`](./2.reto-roto/README.md) encontrarás 5 desafíos reales con errores comunes que debes investigar, depurar y corregir:

| Reto | Tipo de Error / Tema | Nivel | Enlace al Reto |
| :---: | :--- | :---: | :--- |
| **01** | Proceso en segundo plano apaga el contenedor (PID 1) | 🟢 Principiante | 🔗 [Reto 01: Dockerfile Roto](./2.reto-roto/01-dockerfile-roto/README.md) |
| **02** | Contenedor crashea por falta de variable de entorno (`ENV`) | 🟢 Principiante | 🔗 [Reto 02: Variable Faltante](./2.reto-roto/02-variable-entorno-faltante/README.md) |
| **03** | Contenedor vulnerable ejecutándose como `root` (Seguridad) | 🟡 Intermedio | 🔗 [Reto 03: Contenedor Root](./2.reto-roto/03-contenedor-como-root/README.md) |
| **04** | Fuga de contraseñas y secretos por falta de `.dockerignore` | 🟢 Principiante | 🔗 [Reto 04: Archivos Secretos](./2.reto-roto/04-dockerignore-y-archivos-secretos/README.md) |
| **05** | Conexión rechazada por enlazar a `127.0.0.1` y puerto desalineado | 🟢 Principiante | 🔗 [Reto 05: Host Desalineado](./2.reto-roto/05-puerto-y-host-desalineado/README.md) |

<details>
<summary><img src="../recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>🕵️‍♂️ Diccionario rápido: ¿qué le duele a mi contenedor Docker?</b></summary>

| Síntoma en Docker | Causa más probable | Cómo solucionarlo |
| :--- | :--- | :--- |
| **El contenedor se apaga solo al segundo de iniciarlo** | El proceso principal (PID 1) terminó o se envió a segundo plano (ej: `nginx` sin `daemon off;` o un script que no se queda escuchando). | Asegúrate de que el comando en `CMD` o `ENTRYPOINT` corra en primer plano (*foreground*). |
| **El contenedor termina con `Exited (1)` de inmediato** | Falta una variable de entorno requerida o la app arrojó una excepción al iniciar. | Revisa con `docker logs NOMBRE_CONTENEDOR` e inyecta la variable con `ENV` o `docker run -e`. |
| **`docker run --rm NOMBRE_IMAGEN whoami` responde `root`** | La imagen no declaró la directiva `USER`, por lo que corre con los máximos privilegios de superusuario. | Crea un usuario y grupo no-root en el `Dockerfile` y define `USER NOMBRE_USUARIO`. |
| **`curl: (52) Empty reply` o `Connection refused` (Contenedor activo)** | La app dentro del contenedor escucha en `127.0.0.1` (loopback interno) en lugar de `0.0.0.0`, o el puerto interno no coincide con el mapeo. | Enlaza el servidor a `0.0.0.0` y alinea el puerto del proceso con el puerto de la derecha en `-p <host>:<contenedor>`. |
| **Secretos o claves privadas visibles al inspeccionar la imagen** | No existe un archivo `.dockerignore` y se copió toda la carpeta local con `COPY . .`. | Crea un `.dockerignore` excluyendo `.env`, `.git/`, logs y llaves, y copia solo archivos específicos. |
| **`docker: Error response from daemon: Ports are not available`** | El puerto de tu máquina anfitrión ya está ocupado por otra app o por otro contenedor. | Cambia el puerto de la izquierda: `-p 8081:80` o detén el proceso que usa el puerto (`lsof -i :8080`). |
| **El archivo no existe dentro del contenedor** | Olvidaste la instrucción `COPY` en el `Dockerfile` o el archivo fue excluido por `.dockerignore`. | Revisa tu `Dockerfile` y valida que la ruta de origen y destino existan. |

</details>

---

## 🌉 El puente: de Docker a Kubernetes

Docker es excelente para empaquetar y correr contenedores en **una sola máquina**. En la **Semana 01** entra Kubernetes para resolver lo que pasa en producción real:

| Pregunta de Producción | Con Docker solo | Con Kubernetes (Orquestador) |
| :--- | :--- | :--- |
| **¿Qué pasa si el servidor físico se apaga a las 3 a.m.?** | Tu contenedor muere hasta que alguien entre manualmente a levantarlo. | **Self-healing:** K8s detecta el nodo caído y recrea los Pods en otro servidor en segundos. |
| **¿Llegó el Black Friday y el tráfico se multiplicó por 10?** | Tienes que entrar por SSH a varios servidores y hacer `docker run` a mano. | **Auto-scaling:** con un HPA configurado y métricas disponibles, K8s puede ajustar las réplicas según la carga. |
| **¿Cómo actualizo la versión sin cortar el servicio?** | Detienes el contenedor viejo y arrancas el nuevo (caída de servicio de unos segundos/minutos). | **Rolling Updates:** K8s levanta la versión nueva, espera que esté lista (`Ready`) y luego apaga la vieja con cero caída. |
| **¿Quién balancea la carga entre 15 réplicas?** | Tienes que configurar un Nginx o HAProxy externo manualmente. | **Service:** K8s te entrega una IP interna estable y balancea el tráfico automáticamente entre todos los Pods. |

<details>
<summary><img src="../recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>🔁 Tabla de equivalencias: Docker vs. Kubernetes</b></summary>

| Concepto en Docker (Imperativo) | Equivalente en Kubernetes (Declarativo) |
| :--- | :--- |
| `docker run -d --name app -p 8080:80 nginx:alpine` | Archivo `pod.yaml` con `containerPort: 80` + `kubectl apply -f pod.yaml` |
| `docker ps` | `kubectl get pods` |
| `docker logs -f app` | `kubectl logs -f app` |
| `docker exec -it app sh` | `kubectl exec -it app -- sh` |
| `docker stop app && docker rm app` | `kubectl delete pod app` |
| Redes de Docker (`docker network create`) | **CNI** y abstracción de `Service` (ClusterIP / NodePort) |
| Volúmenes (`docker run -v host:cont`) | **PersistentVolumeClaims (PVC)** y `emptyDir` |

</details>

---

## Cierre de la semana

### Auto-chequeo rápido

Con el servidor del [ejemplo 01](./1.ejemplos/01-servidor-web-html/README.md) ejecutándose, verifica la respuesta en el puerto publicado. Si ya lo limpiaste, vuelve a iniciarlo siguiendo ese ejemplo:

```bash
curl -I http://localhost:8080
```

**Esperado:** una respuesta `HTTP/1.1 200 OK` de Nginx.

### Autoevaluación

Si Nginx escucha en el puerto 80, ¿qué URL abres con `-p 8080:80`?

<details>
<summary><img src="../recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>Compara tu respuesta</b></summary>

Abre `http://localhost:8080`. El primer número indica el puerto del equipo y el segundo, el del contenedor.

</details>

### Criterios de aprobación

La semana se completa al validar los **5 retos** (+50 XP en total). Cada reto suma 10 XP. La bitácora opcional (`bitacora.md`, más de 40 caracteres) suma otros 10 XP. Para copiar y enviar tu entrega, sigue la [guía paso a paso](../aportes-comunidad/soluciones-retos/README.md).

Desde la raíz del repositorio, sustituye `TU_USUARIO` por tu usuario de GitHub y verifica la semana:

```bash
./scripts/verificar-reto.sh TU_USUARIO semana-00
```

### Limpieza del laboratorio

Identifica tu contenedor con `docker ps -a`, detenlo con `docker stop NOMBRE` y retíralo con `docker rm NOMBRE`. Conserva los volúmenes que contengan datos útiles.

---

<div align="center">

🏠 [Inicio del Workshop](../README.md) • ➡️ [**Siguiente: Semana 01 — Arquitectura & Pods**](../semana-01-arquitectura/README.md)

</div>
