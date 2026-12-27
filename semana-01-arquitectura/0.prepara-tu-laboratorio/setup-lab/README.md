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

Si agregas un módulo que no sea un producto, registra su nombre sin extensión en `MODULES`. Desde la raíz del repositorio ejecuta los siguientes comandos con Python 3 y Bash.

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
