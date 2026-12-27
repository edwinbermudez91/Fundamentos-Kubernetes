# Mantenimiento de setup-lab.sh

Para usar el laboratorio basta con [setup-lab.sh](../setup-lab.sh). El menú y los comandos siguen funcionando aunque se copie el archivo fuera del repositorio.

Para las guías de la v1.2 ejecuta `bash setup-lab.sh menu-v1.2`. Conserva la numeración clásica y la confirmación de borrado. En el menú clásico la opción 8 elimina y la 9 verifica. En el menú actual la opción 8 exporta el diagnóstico y la 15 elimina.

## Modificar el código

Edita los archivos `.bash` de esta carpeta. El generador une los módulos en el orden definido por `MODULES` en [build.py](build.py). Comparten variables y funciones en una misma sesión de Bash. Algunos ejecutan instrucciones al cargarse, así que evita ejecutarlos por separado.

| Área | Módulos |
| --- | --- |
| Inicio y argumentos | `inicio`, `entorno`, `cli`, `ayuda` |
| Experiencia de terminal | `interfaz`, `menu`, `preferencias`, `perfiles` |
| Conexión y diagnóstico | `cluster`, `salud`, `informe` |
| Curso | `guias`, `semanas`, `limpieza` |
| Operaciones | `acciones`, `aprovisionamiento`, `componentes` |

Si agregas un módulo, registra su nombre sin extensión en `MODULES`. Desde la raíz del repositorio ejecuta los siguientes comandos con Python 3 y Bash.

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

Para incorporar un producto, registra `components/nombre` en `build.py`. Define `install_nombre`, `installed_nombre` y `healthy_nombre` en su módulo. El menú pasa la ruta de kubeconfig a `installed_nombre` para detectar una instalación aunque esté averiada. La función de salud devuelve cero si el producto funciona. Conecta la comprobación en `salud.bash` y las operaciones admitidas en `acciones.bash` y `componentes.bash`. Actualiza el menú, la ayuda, el autocompletado y las pruebas de la CLI.

Los productos del perfil inicial se descargan antes de recrear el clúster. Conserva este orden en `aprovisionamiento.bash`. Las funciones `access_*` añaden filas y comandos a las variables locales de `access`. El script generado incorpora todos los módulos sin cargar archivos en tiempo de ejecución.
