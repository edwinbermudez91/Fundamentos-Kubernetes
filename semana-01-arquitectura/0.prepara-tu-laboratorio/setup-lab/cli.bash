CATALOG_LIVE=N
ACTION=${1:-menu}
[[ $# == 0 ]] || shift
load_user_config
CLUSTER_NAME="$DEFAULT_CLUSTER_CFG"
COMPONENT=""
STACK=""
WEEK=""
OUTPUT_FILE=""
PROFILE="$DEFAULT_PROFILE_CFG"
DRY=N
INTERACTIVE=N
LB_START="" LB_STOP=""
CNI="$DEFAULT_CNI_CFG"
WORKER_COUNT="" INSTALL_CILIUM="" INSTALL_LB="" INSTALL_METRICS="" INSTALL_HEADLAMP=""
COMPLETION_SHELL=""
CONFIG_ARGS=()
if [[ "$ACTION" == completion ]]; then
  COMPLETION_SHELL="${1:-bash}"
  shift || true
elif [[ "$ACTION" == config ]]; then
  CONFIG_ARGS=("$@")
  set --
fi
while (( $# )); do
  case "$1" in
    --help|-h) usage; exit 0 ;;
    --dry-run) DRY=S ;;
    --name|--stack|--component|--week|--output|--cache-dir|--workers|--profile|--cni|--lb-start|--lb-stop|\
    --k8s-version|--cilium-version|--calico-version|--gateway-version|--metrics-version|--headlamp-version|\
    --prometheus-version|--argocd-version|--harbor-version|--trivy-version)
      [[ -n "${2:-}" && "$2" != --* ]] || fail "Falta el valor de $1."
      case "$1" in
        --name) CLUSTER_NAME=$2; CATALOG_LIVE=S ;;
        --stack) STACK=$2 ;;
        --component) COMPONENT=$2 ;;
        --week) WEEK=$2 ;;
        --output) OUTPUT_FILE=$2 ;;
        --cache-dir) CACHE_DIR=$2 ;;
        --workers) WORKER_COUNT=$2 ;;
        --profile) PROFILE=$2 ;;
        --cni) CNI=$2 ;;
        --lb-start) LB_START=$2 ;;
        --lb-stop) LB_STOP=$2 ;;
        --k8s-version) apply_k8s_version "$2" ;;
        --cilium-version) validate_version "Cilium" "$2"; CILIUM_VERSION=$2; CUSTOM_VERSIONS=S ;;
        --calico-version) validate_version "Calico" "$2"; CALICO_VERSION=$2; CUSTOM_VERSIONS=S ;;
        --gateway-version) validate_version "Gateway API" "$2"; GATEWAY_VERSION=$2; CUSTOM_VERSIONS=S ;;
        --metrics-version) validate_version "metrics-server" "$2"; METRICS_VERSION=$2; CUSTOM_VERSIONS=S ;;
        --headlamp-version) validate_version "Headlamp" "$2"; HEADLAMP_VERSION=$2; CUSTOM_VERSIONS=S ;;
        --prometheus-version) validate_version "Prometheus/Grafana" "$2"; PROMETHEUS_VERSION=$2; CUSTOM_VERSIONS=S ;;
        --argocd-version) validate_version "Argo CD" "$2"; ARGOCD_VERSION=$2; CUSTOM_VERSIONS=S ;;
        --harbor-version) validate_version "Harbor" "$2"; HARBOR_VERSION=$2; CUSTOM_VERSIONS=S ;;
        --trivy-version) validate_version "Trivy Operator" "$2"; TRIVY_VERSION=$2; CUSTOM_VERSIONS=S ;;
      esac
      shift ;;
    --cilium) INSTALL_CILIUM=S ;;
    --no-cilium) INSTALL_CILIUM=N ;;
    --lb) INSTALL_LB=S ;;
    --no-lb) INSTALL_LB=N ;;
    --metrics) INSTALL_METRICS=S ;;
    --no-metrics) INSTALL_METRICS=N ;;
    --headlamp) INSTALL_HEADLAMP=S ;;
    --no-headlamp) INSTALL_HEADLAMP=N ;;
    *) fail "Opción desconocida: $1. Consulta --help." ;;
  esac
  shift
done

if [[ -n "$STACK" ]]; then
  case "$ACTION" in
    install|resources|verify) ;;
    *) fail "--stack requiere install, resources o verify." ;;
  esac
  [[ -z "$COMPONENT$WEEK" ]] || fail "No combines --stack con --component ni --week."
  [[ "$CUSTOM_VERSIONS" == N ]] || fail "Para versiones personalizadas usa install --component."
  select_stack "$STACK"
fi
if [[ "$ACTION" == resources && -n "$COMPONENT$WEEK" ]]; then fail "Usa resources o resources --stack NOMBRE."; fi

normalize_week() {
  case "${1:-}" in
    0|00) echo "00" ;;
    1|01) echo "01" ;;
    2|02) echo "02" ;;
    3|03) echo "03" ;;
    4|04) echo "04" ;;
    5|05) echo "05" ;;
    6|06) echo "06" ;;
    final|pf|proyecto-final) echo "final" ;;
    "") echo "" ;;
    *) fail "Semana inválida: $1. Usa: 00, 01, 02, 03, 04, 05, 06 o final." ;;
  esac
}
WEEK="$(normalize_week "$WEEK")"

emit_completion() {
  local shell_name="${1:-bash}"
  case "$shell_name" in
    bash)
      cat <<'BASH_COMP'
_kubecafe_setup_lab() {
  local cur prev
  cur="${COMP_WORDS[COMP_CWORD]}"
  prev="${COMP_WORDS[COMP_CWORD-1]}"
  case "$prev" in
    --component)
      COMPREPLY=( $(compgen -W "@PRODUCT_NAMES@" -- "$cur") )
      return 0 ;;
    --stack)
      COMPREPLY=( $(compgen -W "@STACK_NAMES@" -- "$cur") )
      return 0 ;;
    --week)
      COMPREPLY=( $(compgen -W "00 01 02 03 04 05 06 final" -- "$cur") )
      return 0 ;;
    --profile)
      COMPREPLY=( $(compgen -W "basico completo personalizado" -- "$cur") )
      return 0 ;;
    --cni)
      COMPREPLY=( $(compgen -W "cilium calico kindnet" -- "$cur") )
      return 0 ;;
    completion)
      COMPREPLY=( $(compgen -W "bash zsh" -- "$cur") )
      return 0 ;;
  esac
  if [[ "$cur" == -* ]]; then
    COMPREPLY=( $(compgen -W "--name --stack --component --week --output --workers --profile --cni --cilium --no-cilium --lb --no-lb --metrics --no-metrics --headlamp --no-headlamp --k8s-version --cilium-version --calico-version --gateway-version --metrics-version --headlamp-version --prometheus-version --argocd-version --harbor-version --trivy-version --dry-run --help" -- "$cur") )
  else
    COMPREPLY=( $(compgen -W "menu menu-v1.2 catalog stacks resources create recreate status doctor diagnostico verify prepare clean guide export-diagnostics access headlamp config install repair uninstall completion delete help" -- "$cur") )
  fi
}
complete -F _kubecafe_setup_lab setup-lab.sh ./setup-lab.sh
BASH_COMP
      ;;
    zsh)
      cat <<'ZSH_COMP'
#compdef setup-lab.sh
_kubecafe_setup_lab() {
  local -a cmds
  if [[ "${words[CURRENT-1]}" == --stack ]]; then
    compadd -- @STACK_NAMES@
    return
  fi
  if [[ "${words[CURRENT-1]}" == --component ]]; then
    compadd -- @PRODUCT_NAMES@
    return
  fi
  cmds=(
    'stacks:Listar stacks'
    'resources:Evaluar capacidad'
    'catalog:Catálogo de productos'
    'menu:Menú interactivo'
    'menu-v1.2:Menú clásico del curso'
    'create:Crear clúster Kind'
    'recreate:Recrear clúster Kind'
    'status:Consultar estado'
    'doctor:Diagnóstico solo lectura'
    'verify:Verificar clúster o semana'
    'prepare:Preparar semana'
    'clean:Limpiar recursos temporales de semana'
    'export-diagnostics:Exportar diagnóstico saneado'
    'access:Mostrar accesos a consolas instaladas'
    'headlamp:Mostrar acceso a Headlamp'
    'config:Consultar o cambiar preferencias locales'
    'install:Instalar componente'
    'repair:Reparar componente'
    'uninstall:Desinstalar componente'
    'completion:Generar autocompletado'
    'delete:Eliminar clúster'
  )
  _describe 'comando' cmds
}
compdef _kubecafe_setup_lab setup-lab.sh ./setup-lab.sh
ZSH_COMP
      ;;
    *) fail "Shell no soportado: $shell_name. Usa bash o zsh." ;;
  esac
}

case "$ACTION" in
  --help|-h|help) usage; exit 0 ;;
  completion) emit_completion "$COMPLETION_SHELL"; exit 0 ;;
  config) run_config_cmd ${CONFIG_ARGS[@]+"${CONFIG_ARGS[@]}"}; exit 0 ;;
  stacks) show_stacks; exit 0 ;;
  resources) ;;
  catalog|catalogo)
    ACTION=catalog
    [[ -z "$COMPONENT$WEEK" ]] || fail "Usa catalog o catalog --name N."
    if [[ "$CATALOG_LIVE" == N ]]; then show_catalog offline; exit 0; fi ;;
  diagnostico) ACTION=doctor ;;
  exportar|export|report) ACTION=export-diagnostics ;;
  menu-v1.2|menu|create|recreate|status|doctor|verify|prepare|clean|guide|export-diagnostics|access|headlamp|delete|install|repair|uninstall) ;;
  *) fail "Comando desconocido: $ACTION. Consulta --help." ;;
esac
