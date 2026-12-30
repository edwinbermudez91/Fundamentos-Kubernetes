usage() {
  printf 'KubeCafé Lab Manager v%s\n' "$SCRIPT_VERSION"
  printf 'Sin argumentos abre el menú interactivo. Usa «help» o «--help» para esta guía.\n\n'

  cat <<'HELP'
Ejemplos rápidos
  ./setup-lab.sh doctor
      Revisa herramientas y salud del clúster sin modificarlo.
  ./setup-lab.sh prepare --week 02
      Prepara el entorno de trabajo de la semana 02.
  ./setup-lab.sh guide --week 02
      Consulta la guía, el ejemplo y el reto de esa semana.
  ./setup-lab.sh verify --component cilium
      Comprueba Cilium y sus dependencias.
  ./setup-lab.sh install --component metrics-server --dry-run
      Simula una instalación y muestra los cambios previstos.
  ./setup-lab.sh install --stack observabilidad --dry-run
      Simula la instalación del stack de observabilidad.
  ./setup-lab.sh create --k8s-version v1.35.8 --cilium-version 1.20.4 --dry-run
      Prueba versiones concretas sin crear el clúster.
  ./setup-lab.sh create --profile basico --workers 2 --cni kindnet --dry-run
      Previsualiza un clúster Kind básico con dos nodos Worker.
  ./setup-lab.sh export-diagnostics --output diagnostico.txt
      Guarda un diagnóstico saneado en un archivo.
  ./setup-lab.sh config --show
      Consulta las preferencias guardadas.

Comandos principales
  Información y diagnóstico
HELP

  usage_item() { printf '    %-26s %s\n' "$1" "$2"; }
  usage_item 'stacks' 'Lista stacks disponibles; no requiere Docker.'
  usage_item 'resources [--stack S]' 'Calcula capacidad del clúster y coste adicional.'
  usage_item 'catalog' 'Lista productos y restricciones; no requiere Docker.'
  usage_item 'catalog --name N' 'Consulta productos y restricciones del clúster N.'
  usage_item 'status' 'Muestra nodos y cargas de kube-system.'
  usage_item 'doctor | diagnostico' 'Revisa herramientas, nodos, CNI y componentes.'
  usage_item 'export-diagnostics' 'Genera un informe saneado de diagnóstico.'

  printf '\n  Clúster y semanas\n'
  usage_item 'create | recreate' 'Crea o recrea un clúster Kind.'
  usage_item 'prepare --week W' 'Prepara la semana W (00..06 o final).'
  usage_item 'verify [--week W]' 'Verifica el clúster o los requisitos semanales.'
  usage_item 'guide --week W' 'Muestra guía, ejemplo, reto y URL de GitHub.'
  usage_item 'clean --week W' 'Limpia recursos semanales sin borrar el clúster.'
  usage_item 'delete' 'Elimina el clúster tras confirmar su nombre.'
  usage_item 'menu-v1.2' 'Abre el menú clásico del curso.'

  printf '\n  Componentes y acceso\n'
  usage_item 'install --stack S' 'Instala los componentes de un stack.'
  usage_item 'verify --stack S' 'Verifica todos los componentes del stack.'
  usage_item 'verify --component C' 'Comprueba un componente y sus dependencias.'
  usage_item 'install --component C' 'Instala un componente que no esté sano.'
  usage_item 'repair --component C' 'Reinstala o corrige un componente.'
  usage_item 'uninstall --component C' 'Desinstala un componente, salvo el CNI activo.'
  usage_item 'access | headlamp' 'Muestra URLs y comandos de acceso a consolas.'

  cat <<HELP

Stacks disponibles
HELP
  printf '  %s\n' "@STACK_NAMES@" | fold -s -w 68 | sed 's/[[:space:]]*$//; 2,$s/^/  /'

  cat <<'HELP'

Opciones para create/recreate
    --profile basico|completo|personalizado
    --cni cilium|calico|kindnet       --workers N
    --cilium | --no-cilium            --lb | --no-lb
    --metrics | --no-metrics          --headlamp | --no-headlamp
    --lb-start IPv4                   --lb-stop IPv4

Preferencias y shell
    config                 Consulta o cambia ~/.config/kubecafe/config.
      --show | --set-name N | --set-profile P | --set-cni C
      --set-cache-dir DIR | --reset
    completion bash|zsh    Imprime el autocompletado para tu shell.

Componentes válidos (--component)
HELP
  printf '  %s\n' "@PRODUCT_NAMES@" | fold -s -w 68 | sed 's/[[:space:]]*$//; 2,$s/^/  /'

  cat <<'HELP'

Opciones de versión (opcionales; por defecto usa las recomendadas del curso)
  En las opciones, V significa «valor de versión»: reemplázalo por una versión real.
  No escribas la V literal. Copia el formato indicado para cada producto; la v
  minúscula inicial forma parte de algunos tags y quitarla puede impedir la descarga.
    --k8s-version V        Imagen de Kind (ej. v1.36.4).
    --cilium-version V     Chart de Cilium (ej. 1.20.5).
    --calico-version V     Manifiesto de Calico (ej. v3.33.1).
    --gateway-version V    CRDs Gateway API (ej. v1.6.3).
    --metrics-version V    metrics-server (ej. v0.9.2).
    --headlamp-version V   Chart de Headlamp (ej. 0.46.0).
    --prometheus-version V Chart kube-prometheus-stack (ej. 94.2.0).
    --argocd-version V     Manifiesto Argo CD (ej. v3.6.7 o stable).
    --harbor-version V     Chart de Harbor (ej. 1.20.0).
    --trivy-version V      Chart trivy-operator (ej. 0.39.0).

Opciones comunes
    --name NOMBRE          Nombre del clúster (por defecto: kubecafe o config local).
    --output RUTA          Archivo de salida para export-diagnostics.
    --cache-dir DIR        Reutiliza manifiestos y charts descargados.
    --dry-run              Simula la operación sin aplicar cambios.
    --help | -h            Muestra esta ayuda.

Variables opcionales
    GRAFANA_PASSWORD, HARBOR_PASSWORD, NO_COLOR=1,
    KUBECAFE_NO_UPDATE_CHECK=1
HELP
}
