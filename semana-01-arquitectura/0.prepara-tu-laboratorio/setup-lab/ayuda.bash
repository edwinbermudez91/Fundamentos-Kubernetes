usage() {
  cat <<HELP
KubeCafé Lab Manager v$SCRIPT_VERSION · sin argumentos abre el menú interactivo

Comandos principales:
  stacks               Lista los stacks sin conectarse a Docker.
  resources [--stack S]  Evalúa la capacidad del clúster y el coste adicional.
  install --stack S    Instala un stack. Admite --dry-run para simular.
  verify --stack S     Verifica todos los componentes del stack.
  Stacks disponibles: @STACK_NAMES@

  catalog             Lista los productos sin necesitar Docker.
  catalog --name N    Muestra el estado y las restricciones del clúster N.
  menu-v1.2           Menú clásico del curso (8 elimina con confirmación, 9 verifica).
  create | recreate   Crea o recrea el clúster Kind (requiere confirmación al recrear).
                      Opciones: --profile basico|completo|personalizado
                                --cni cilium|calico|kindnet
                                --workers N | --cilium|--no-cilium | --lb|--no-lb
                                --metrics|--no-metrics | --headlamp|--no-headlamp
                                --lb-start IPv4 --lb-stop IPv4
  prepare --week W    Prepara solo lo necesario para la semana W (00..06 o final).
  verify  [--week W]  Valida DNS y salud del clúster, o los requisitos de la semana W.
  guide   --week W    Muestra la guía, ejemplo y reto de la semana W (y URL de GitHub).
  verify --component C   Comprueba el producto y sus dependencias sin modificarlos.
  install --component C  Instala un componente si no está sano.
  repair  --component C  Reinstala o corrige un componente.
  uninstall --component C  Desinstala un componente (no aplica al CNI activo).
  clean   --week W    Limpia recursos temporales de la semana W sin borrar el clúster.
  status              Muestra nodos y cargas/servicios en kube-system.
  doctor|diagnostico  Revisa herramientas, nodos, CNI, versiones y componentes (solo lectura).
  export-diagnostics  Genera un informe saneado sin IPs, rutas ni credenciales.
  access|headlamp     Muestra URLs, túneles y comandos de acceso para consolas instaladas.
  config              Consulta o cambia preferencias en ~/.config/kubecafe/config.
                      Opciones: --show | --set-name N | --set-profile P | --set-cni C
                                --set-cache-dir DIR | --reset
  completion bash|zsh Imprime el script de autocompletado para tu shell.
  delete              Elimina un clúster (pide escribir: ELIMINAR <nombre>).

Componentes válidos (--component):
  @PRODUCT_NAMES@

Opciones de versión (opcionales · por defecto usa las recomendadas del curso):
  --k8s-version V        Imagen de Kind (ej. v1.36.4, v1.35.8, v1.34.11).
  --cilium-version V     Chart de Cilium (ej. 1.20.5, 1.20.4, 1.20.3).
  --calico-version V     Manifiesto de Calico (ej. v3.33.1, v3.32.4, v3.32.3).
  --gateway-version V    CRDs Gateway API (ej. v1.6.3, v1.7.0, v1.7.1).
  --metrics-version V    metrics-server (ej. v0.9.2, v0.9.1, v0.9.0).
  --headlamp-version V   Chart de Headlamp (ej. 0.46.0, 0.45.0, 0.44.0).
  --prometheus-version V Chart kube-prometheus-stack (ej. 94.2.0, 94.1.0, 94.0.0).
  --argocd-version V     Manifiesto Argo CD (ej. v3.6.7, v3.5.13, v3.4.19 o stable).
  --harbor-version V     Chart de Harbor (ej. 1.20.0, 1.19.5, 1.18.6).
  --trivy-version V      Chart trivy-operator (ej. 0.39.0, 0.38.1, 0.37.0).

Opciones comunes:
  --name NOMBRE   Nombre del clúster (por defecto: kubecafe o ~/.config/kubecafe/config).
  --output RUTA   Archivo de salida para export-diagnostics.
  --cache-dir DIR Reutiliza manifiestos/charts descargados (modo offline/talleres).
  --dry-run       Simula la operación sin aplicar cambios.
  --help | -h     Muestra esta ayuda.

Variables opcionales: GRAFANA_PASSWORD, HARBOR_PASSWORD, NO_COLOR=1, KUBECAFE_NO_UPDATE_CHECK=1
HELP
}
