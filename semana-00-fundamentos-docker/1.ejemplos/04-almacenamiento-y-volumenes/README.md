# ![💾 Ejemplo 04: Almacenamiento y Volúmenes en Docker](../../../recursos/titulos/readme-ejemplo-04-almacenamiento-y-vol-menes-en-d-d9e6cf34ab.svg)

> 🧭 **Navegación:** ⬅️ [Ejemplo 03](../03-redes-comunicacion-contenedores/README.md) · ↩️ [Semana 00](../../README.md) · 🏠 [Inicio](../../../README.md) · [Ejemplo 05 ➡️](../05-registro-imagenes-harbor/README.md)

En este laboratorio aprenderás la diferencia crítica entre el **almacenamiento efímero** de un contenedor y el **almacenamiento persistente** con **Named Volumes** y **Bind Mounts**.

---

## ☕ La Analogía Paisa: El Libro Contable del Carrito

Un carrito de tintos en el Metro es reemplazable: si una llanta se pincha o la greca se apaga, cambias el carrito (`docker rm` y `docker run`).  
Pero la **libreta de ventas** (`ventas.json`) donde anotas a quién le fías y cuánto vendiste en el día **no puede quemarse con el carrito**.

* **Sin volumen (Efímero):** Si guardas las notas dentro de la gaveta del carrito viejo y botas el carrito a la basura... ¡perdiste las cuentas!
* **Con Named Volume (`docker volume`):** Es una caja fuerte independiente administrada por Docker. Destruyes el carrito, compras uno nuevo, le montas la caja fuerte y ¡todas las ventas siguen ahí!
* **Con Bind Mount (`-v host:cont`):** Es tener la libreta física en tu escritorio de la casa conectada por un cable directo al carrito. Puedes editar el archivo desde tu computador (con VS Code) y el contenedor lo lee de inmediato.

```mermaid
flowchart TD
    S0_L4_C["☕ Contenedor\n(app-ventas)"] -->|"Sin volumen"| S0_L4_E["🗑️ Capa Efímera\n(Se borra con docker rm)"]
    S0_L4_C -->|"-v datos-ventas:/app/data"| S0_L4_NV["📦 Named Volume\n(Persiste en Docker)"]
    S0_L4_C -->|"-v $(pwd)/local:/app/data"| S0_L4_BM["💻 Bind Mount\n(Carpeta real de tu PC)"]

    style S0_L4_C fill:#2563eb,color:#fff
    style S0_L4_E fill:#dc2626,color:#fff
    style S0_L4_NV fill:#16a34a,color:#fff
    style S0_L4_BM fill:#7c3aed,color:#fff

    linkStyle 0 stroke:#38BDF8,stroke-width:2.5px
    linkStyle 1 stroke:#10B981,stroke-width:2.5px
    linkStyle 2 stroke:#F59E0B,stroke-width:2.5px
```

---

## 🔬 Los Experimentos Prácticos y Auditoría de Seguridad

### Paso 0: Construir la imagen
Desde la raíz del repositorio:

```bash
docker build -t app-ventas:v1.0 semana-00-fundamentos-docker/1.ejemplos/04-almacenamiento-y-volumenes
```

---

### 🧪 Experimento 1: Sin Volumen (La Tragedia de los Datos Efímeros)

1. Corre el contenedor **sin montar volúmenes**:
   ```bash
   docker run -d -p 8080:8080 --name test-efimero app-ventas:v1.0
   ```

2. Registra ventas:
   * Abre **[http://localhost:8080](http://localhost:8080)** y haz clic en *"Registrar Venta de Tinto"* varias veces.
   * O por terminal:
     ```bash
     curl "http://localhost:8080/vender?tipo=Tinto+Campesino&cliente=Carlos"
     curl "http://localhost:8080/vender?tipo=Perico&cliente=Mariana"
     curl http://localhost:8080/api
     ```

3. Ahora simula un fallo y destruye el contenedor:
   ```bash
   docker rm -f test-efimero
   ```

4. Vuelve a crear el contenedor:
   ```bash
   docker run -d -p 8080:8080 --name test-efimero app-ventas:v1.0
   curl http://localhost:8080/api
   ```
   💥 **Resultado:** `"total_registros": 0`. **¡Todos los datos se perdieron para siempre!** La capa de escritura del contenedor murió con él.

Limpia el contenedor de prueba:
```bash
docker rm -f test-efimero
```

---

### 🧪 Experimento 2: Con Named Volume (Persistencia Real)

Los **Named Volumes** son administrados por el Docker Engine en una zona aislada y segura del disco del host.

1. Comprueba con `docker volume ls` que `datos-tintos` no exista. Si ya existe, elige otro nombre y sustitúyelo en todos los comandos; `docker volume create` reutiliza un volumen existente.

   Crea el volumen dedicado:
   ```bash
   docker volume create datos-tintos
   ```

2. Inspecciona el volumen:
   ```bash
   docker volume inspect datos-tintos
   ```

3. Inicia un contenedor montando el volumen en `/app/datos`:
   ```bash
   docker run -d -p 8080:8080 \
     --name carrito-1 \
     -v datos-tintos:/app/datos \
     app-ventas:v1.0
   ```

4. Registra nuevas ventas:
   ```bash
   curl "http://localhost:8080/vender?tipo=Tinto+Especial+Paisa&cliente=Don+Guillermo"
   curl "http://localhost:8080/vender?tipo=Cafe+de+Origen&cliente=Sofia"
   curl http://localhost:8080/api
   ```

5. **¡Destruye el contenedor sin piedad!**
   ```bash
   docker rm -f carrito-1
   ```

6. Crea un contenedor COMPLETAMENTE NUEVO (`carrito-2`) usando el mismo volumen:
   ```bash
   docker run -d -p 8080:8080 \
     --name carrito-2 \
     -v datos-tintos:/app/datos \
     app-ventas:v1.0
   ```

7. Consulta los datos del nuevo contenedor:
   ```bash
   curl http://localhost:8080/api
   ```
   🎉 **Resultado:** ¡Todas las ventas de Don Guillermo y Sofía siguen intactas! Observa que el campo `hostname_contenedor` muestra qué contenedor específico generó cada registro.

Limpia el contenedor:
```bash
docker rm -f carrito-2
```

---

### 🧪 Experimento 3: Con Bind Mount (Sincronización en Vivo con tu Máquina)

Un **Bind Mount** conecta directamente una carpeta de tu máquina anfitrión (Host) con una ruta dentro del contenedor. Es ideal para desarrollo local.

1. Desde la raíz del repositorio y con un usuario sin privilegios, crea una carpeta nueva y exclusiva para esta práctica. `mktemp` no reutiliza una carpeta existente. En este experimento el contenedor se ejecuta con el UID y GID de tu usuario para poder escribir en ella sin abrir permisos a otros usuarios:
   ```bash
   DATOS_LOCALES="$(mktemp -d "$(pwd)/kubecafe-ventas.XXXXXX")"
   printf '%s\n' "$DATOS_LOCALES"
   ```

2. Corre el contenedor montando esa carpeta:
   ```bash
   docker run -d -p 8080:8080 \
     --name carrito-bind \
     --user "$(id -u):$(id -g)" \
     -v "$DATOS_LOCALES:/app/datos" \
     app-ventas:v1.0
   ```

3. Registra una venta:
   ```bash
   curl "http://localhost:8080/vender?tipo=Tinto+con+Panela&cliente=Estudiante+Cloud+Native"
   ```

4. Inspecciona el archivo directamente desde tu propia máquina:
   ```bash
   cat "$DATOS_LOCALES/ventas.json"
   ```
   ✨ **¡Magia!** El archivo existe en tu disco local. Si editas `ventas.json` desde tu editor de código o terminal, el contenedor verá el cambio en tiempo real.

   Mantén la misma terminal para la limpieza. Si el montaje no permite escribir, revisa los permisos y la configuración de archivos compartidos de Docker Desktop; no abras los permisos de una carpeta existente.
---

### 🧪 Experimento 4: Auditoría de Seguridad con Trivy (CLI)

En aplicaciones con almacenamiento de datos persistentes (como `ventas.json`), la seguridad del contenedor es fundamental. Ejecuta el análisis de la imagen y de las instrucciones de construcción directamente desde tu línea de comandos con el paquete `trivy`:

```bash
# 1. Escanear vulnerabilidades conocidas (CVEs) en la imagen:
trivy image --severity HIGH,CRITICAL app-ventas:v1.0

# 2. Auditar buenas prácticas en el Dockerfile:
trivy config semana-00-fundamentos-docker/1.ejemplos/04-almacenamiento-y-volumenes

# Alternativa mediante contenedor efímero si no tienes el paquete instalado:
docker run --rm -v /var/run/docker.sock:/var/run/docker.sock aquasec/trivy:latest image --severity HIGH,CRITICAL app-ventas:v1.0
```

> 🛡️ **Resultado esperado:** Trivy muestra las vulnerabilidades conocidas y los hallazgos de configuración que detecte. El número depende de la imagen y de la base de datos de Trivy; revisa cada resultado antes de decidir cómo corregirlo. Separar los datos de la imagen no garantiza por sí solo su seguridad. Consulta la [Guía de Seguridad con Trivy](../../../recursos/guia-trivy-seguridad.md).

---

### Limpieza Final

Detén y elimina el contenedor de esta práctica:

```bash
docker rm -f carrito-bind
```

**Opcional: eliminar datos.** Ejecuta el siguiente bloque solo si el volumen y la carpeta son los que creaste para esta práctica y ya no necesitas sus datos. Conserva la ruta impresa en el paso 1: si abriste otra terminal, identifica y revisa esa carpeta antes de limpiar.

```bash
docker volume rm datos-tintos
rm "${DATOS_LOCALES:?Identifica la carpeta de la práctica}/ventas.json"
rmdir "${DATOS_LOCALES:?Identifica la carpeta de la práctica}"
```

`rmdir` solo elimina la carpeta si está vacía; si contiene otros archivos, revísalos antes de actuar. Si no registraste una venta, omite el comando `rm`.

---

## 🌉 El Puente a Kubernetes: ¿Cómo se traduce esto?

| En Docker | En Kubernetes | Explicación |
| :--- | :--- | :--- |
| **Capa de contenedor (sin volumen)** | **`emptyDir: {}`** | Almacenamiento temporal que se borra al morir el Pod. |
| **Bind Mount (`-v $(pwd):/cont`)** | **`hostPath`** | Monta una carpeta del nodo físico en el Pod (usado en DaemonSets y Kind). |
| **Named Volume (`docker volume`)** | **`PersistentVolume (PV)` + `PVC`** | Almacenamiento desacoplado del ciclo de vida del Pod (disco en la nube: AWS EBS, Azure Disk, NFS, etc.). |
| Docker Volume Driver | **`StorageClass` + CSI** | Aprovisiona discos automáticamente cuando un Pod lo solicita. |

---

<div align="center">

⬅️ [Ejemplo 03](../03-redes-comunicacion-contenedores/README.md) · ↩️ [Semana 00](../../README.md) · 🏠 [Inicio](../../../README.md) · [Ejemplo 05 ➡️](../05-registro-imagenes-harbor/README.md)

</div>
