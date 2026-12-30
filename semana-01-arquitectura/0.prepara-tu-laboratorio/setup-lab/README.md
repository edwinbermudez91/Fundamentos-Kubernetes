# Mantenimiento de setup-lab.sh

Para usar el laboratorio basta con [setup-lab.sh](../setup-lab.sh). El menú y los comandos siguen funcionando aunque se copie el archivo fuera del repositorio.

Para las guías de la v1.2 ejecuta `bash setup-lab.sh menu-v1.2`. Conserva la numeración clásica y la confirmación de borrado. En el menú clásico la opción 8 elimina y la 9 verifica. En el menú actual la opción 8 exporta el diagnóstico y la 15 elimina.

## Modificar el código

Edita los archivos `.bash` de esta carpeta. El generador une los módulos en el orden definido por `MODULES` en [build.py](build.py). Comparten variables y funciones en una misma sesión de Bash. Algunos ejecutan instrucciones al cargarse, así que evita ejecutarlos por separado.

| Área | Módulos |
| --- | --- |
| Inicio y argumentos | `catalogo`, `inicio`, `entorno`, `cli`, `ayuda` |
| Experiencia de terminal | `interfaz`, `menu`, `preferencias`, `perfiles` |
| Conexión y diagnóstico | `cluster`, `salud`, `informe` |
| Curso | `guias`, `semanas`, `limpieza` |
| Operaciones | `acciones`, `aprovisionamiento`, `componentes` |

Si agregas un módulo que no sea un producto, registra su nombre sin extensión en `MODULES`. Desde la raíz del repositorio ejecuta los siguientes comandos con Bash y Python 3 con PyYAML instalado. Puedes usar el [entorno de CI](../../../scripts/README.md#entorno-de-python-para-ci).

```bash
lab=semana-01-arquitectura/0.prepara-tu-laboratorio
python3 "$lab/setup-lab/build.py"
python3 "$lab/setup-lab/build.py" --check
python3 scripts/ci/test_setup_lab.py
```

El generador valida la sintaxis antes de reemplazar el archivo ejecutable. Incluye en el mismo commit los módulos modificados y el script generado. La prueba de sincronización de CI falla si ambos difieren.

## Módulos de productos

El directorio `components/` agrupa el ciclo de vida de cada producto. Los nombres de función usan guion bajo, por ejemplo `install_metrics_server` para la opción pública `--component metrics-server`.

| Archivos en `components/` | Responsabilidad |
| --- | --- |
| `cilium.bash`, `calico.bash` | Descargar, instalar y comprobar el CNI seleccionado. Cambiarlo exige recrear el clúster. |
| `loadbalancer.bash` | Calcular el rango de IP y aplicar el pool y la política L2 de Cilium. |
| `metrics-server.bash`, `headlamp.bash` | Preparar, instalar, comprobar y retirar los servicios del laboratorio. |
| `prometheus.bash`, `grafana.bash` | Gestionar una única instalación de kube-prometheus-stack. Desinstalar cualquiera de los dos retira ambos. |
| `argocd.bash`, `harbor.bash`, `trivy.bash` | Instalar, comprobar y retirar los complementos del proyecto final. |

Los módulos opcionales de la v1.7 se registran en [catalogo.txt](catalogo.txt) y se agrupan en [stacks.json](stacks.json). Usan `cloud_install` con versiones fijas y caché de Helm. Hubble comparte el release de Cilium y MetalLB reutiliza el cálculo del rango de Docker. Consulta la [guía de uso](../guia-setup-automatico.md) para los requisitos de red, la selección de logs y las pruebas de cada stack.

## Registrar un producto

Para añadir un complemento opcional de la v1.7, crea `components/nombre.bash` y una fila en [catalogo.txt](catalogo.txt). El generador incorpora el módulo y su registro al script autónomo. El orden de las filas determina el orden del menú.

| Campo | Uso |
| --- | --- |
| producto | Nombre de CLI y de archivo sin extensión. |
| tipo | `cloud` para productos opcionales y `extra` solo para el proyecto final. Los tipos `base` y `red` requieren además integración en el aprovisionamiento inicial. |
| namespace | Espacio de nombres del componente. |
| versión | Variable definida en `entorno.bash`. |
| CNI | `-` para cualquier red, o el CNI requerido. |
| requiere | Nombres separados por comas sin espacios, o `-` si no hay dependencias. |
| instalación | Producto que gestiona la instalación. Usa su propio nombre salvo que comparta instalación, como Grafana con Prometheus. |

Define `install_nombre`, `healthy_nombre`, `installed_nombre` y, salvo para la red, `uninstall_nombre`. La detección recibe la ruta del kubeconfig como primer argumento. La función de salud devuelve cero si el producto funciona. El generador rechaza ciclos, dependencias ausentes y grupos incompatibles. El script resuelve primero los requisitos y comprueba los consumidores instalados antes de retirar un producto.

Los productos del perfil inicial se descargan antes de recrear el clúster. Conserva este orden en `aprovisionamiento.bash`. Las funciones `access_*` añaden filas y comandos a las variables locales de `access`. El script generado incorpora todos los módulos sin cargar archivos en tiempo de ejecución.

## Stacks y presupuesto de recursos

Define la lista de productos por stack en [stacks.json](stacks.json). En `estimaciones_mcpu_mib` cada instalación tiene un par de enteros positivos, CPU en milicore y memoria en MiB. Son presupuestos iniciales para laboratorios locales. Ajústalos según el consumo observado. Grafana comparte el presupuesto de Prometheus.

El generador resuelve los requisitos del catálogo, descarta instalaciones duplicadas y rechaza los stacks con productos desconocidos, redes incompatibles o estimaciones ausentes. [stacks.bash](stacks.bash) ejecuta el plan y reutiliza el instalador de cada producto. Los cambios ya aplicados se conservan si un paso posterior falla.

[recursos.py](recursos.py) se integra en el archivo distribuido. Usa una muestra de `docker stats` y las solicitudes de los Pods, incluidas las de inicialización y las pendientes. Solo cuenta la capacidad asignable de nodos Ready habilitados. Limita la suma de nodos Kind al motor compartido y descuenta las solicitudes del presupuesto global. Para cada recurso toma el menor valor entre la capacidad libre de Kubernetes y la capacidad de Docker tras restar el uso actual. Resta un 10 % del total como margen. La estimación no necesita Metrics Server. El plan se evalúa antes de iniciar la primera instalación.

## Integración en Kind

El [workflow de integración](../../../.github/workflows/setup-lab-kind.yml) se ejecuta en PR y pushes a `main` que coinciden con sus filtros de rutas. También puedes iniciarlo desde **Actions → KubeCafé · integración de setup-lab → Run workflow**. Cada fila de la matriz usa un clúster independiente de un nodo.

| CNI | Productos que se instalan dos veces | Qué comprueba además |
| --- | --- | --- |
| Calico | `metallb` | IP externa, HTTP, aislamiento, recuperación y semana 03 |
| Cilium | `hubble` | Al retirar UI y Relay, Cilium sigue operativo |
| Kindnet | `loki tempo alloy` | Alloy se retira antes de sus dependencias |
| Kindnet | `cert-manager kyverno keda argo-rollouts cloudnative-pg` | Disponibilidad de los controladores tras la reinstalación |

[El ciclo de productos](../../../scripts/ci/ciclo-productos.sh) instala y verifica cada producto, desinstala en orden inverso y comprueba la retirada antes de reinstalar y volver a verificar. Cada trabajo termina con `doctor` e intenta eliminar el clúster incluso si falla una prueba. Para los operadores se comprueba la disponibilidad de los controladores. Por ejemplo, la prueba de CloudNativePG no crea una base de datos.

### Reproducir la prueba de Calico

Ejecuta este bloque en Bash desde la raíz del repositorio con Docker, Kind, Helm y kubectl disponibles. Usa un kubeconfig temporal y crea un clúster desechable. Los scripts comprueban que el nombre empiece por `kc171-` y coincida con el contexto activo. No los ejecutes en un laboratorio con datos que quieras conservar.

```bash
(
  set -e
  lab=semana-01-arquitectura/0.prepara-tu-laboratorio/setup-lab.sh
  tmp=$(mktemp -d)
  export KUBECONFIG="$tmp/config"
  cluster="kc171-red-$$"
  existentes=$(kind get clusters)
  if grep -Fxq "$cluster" <<< "$existentes"; then exit 1; fi
  trap 'kind delete cluster --name "$cluster"; rm -f "$KUBECONFIG"; rmdir "$tmp"' EXIT
  bash "$lab" create --name "$cluster" --profile basico --workers 0 --cni calico --no-lb --no-headlamp --no-metrics
  bash scripts/ci/ciclo-productos.sh "$cluster" metallb
  bash scripts/ci/red-calico.sh "$cluster"
  bash "$lab" verify --name "$cluster" --week 03
  bash "$lab" doctor --name "$cluster"
)
```

[La prueba de red](../../../scripts/ci/red-calico.sh) usa dos rutas distintas. Primero comprueba la IP externa desde Docker. Después envía peticiones a la IP interna del Service desde dos Pods.

| Momento | Pod `permitido` | Pod `bloqueado` |
| --- | --- | --- |
| Antes de la política | Recibe `kc171-ok` | Recibe `kc171-ok` |
| Con la política `solo-permitido` | Recibe `kc171-ok` | Se agota el tiempo de espera |
| Después de retirar la política | Sin nueva consulta | Vuelve a recibir `kc171-ok` |

El mensaje `wget: download timed out` es el resultado esperado solo durante el bloqueo. Busca al final `Calico OK: restricción selectiva y recuperación`. Ante un fallo en Actions, abre **Recopilar eventos ante fallos** y revisa los Pods y eventos antes de repetir el trabajo.
