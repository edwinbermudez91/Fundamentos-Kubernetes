detect_platform() {
  local os="Desconocido" detail=""
  case "$(uname -s 2>/dev/null || echo unknown)" in
    Darwin) os="macOS" ;;
    Linux)
      if grep -qiE "microsoft|wsl" /proc/version 2>/dev/null; then
        os="WSL2"
      elif [[ -d /opt/iximiuz || "${HOSTNAME:-}" == *iximiuz* || "${HOSTNAME:-}" == dev-machine ]]; then
        os="iximiuz Labs"
      else
        os="Linux"
      fi ;;
    MINGW*|MSYS*|CYGWIN*) os="Windows (Git Bash)" ;;
  esac
  if [[ "${1:-}" != catalog && "${1:-}" != catalogo && "${1:-}" != stacks ]] && command -v docker >/dev/null 2>&1; then
    local dinfo
    dinfo="$(docker info --format '{{.OperatingSystem}}' 2>/dev/null || true)"
    if [[ "$dinfo" == *"Docker Desktop"* ]]; then
      detail="Docker Desktop"
    elif [[ -n "$dinfo" ]]; then
      detail="Docker Engine"
    fi
  fi
  if [[ -n "$detail" ]]; then
    echo "$os · $detail"
  else
    echo "$os"
  fi
}

PLATFORM="$(detect_platform "${1:-}")"
# En el proceso padre del menú interactivo no imprimimos el banner (lo dibuja cada iteración del subproceso).
if [[ "${1:-menu}" != menu || ! -t 0 || ! -t 1 || "${KUBECAFE_IN_MENU:-0}" == 1 ]]; then
  if [[ "${KUBECAFE_IN_MENU:-0}" == 1 && -t 1 && -n "$accent" ]]; then
    clear 2>/dev/null || true
  fi
  print_banner "$PLATFORM"
fi

# Kind envía información del proveedor a stderr. Conservar los errores reales
# y separar stdout porque puede contener un kubeconfig.
run_kind() {
  { kind "$@" 2>&1 1>&3 | sed -e '/^using docker due to KIND_EXPERIMENTAL_PROVIDER$/d' -e '/^No kind clusters found\.$/d' >&2; } 3>&1
}

NODE_IMAGE_DEFAULT=kindest/node:v1.36.4@sha256:099e049362a1526b2db71494e1947aae99bd16290d7c895f2b7ea312e3cbfaed
NODE_IMAGE="$NODE_IMAGE_DEFAULT"
K8S_VERSION_DEFAULT=v1.36.4
K8S_VERSION="$K8S_VERSION_DEFAULT"
CILIUM_VERSION=1.20.5
CALICO_VERSION=v3.33.1
GATEWAY_VERSION=v1.6.3
METRICS_VERSION=v0.9.2
HEADLAMP_VERSION=0.46.0
PROMETHEUS_VERSION=94.2.0
ARGOCD_VERSION=v3.6.7
HARBOR_VERSION=1.20.0
TRIVY_VERSION=0.39.0
LOKI_VERSION=22.8.0
TEMPO_VERSION=3.2.2
ALLOY_VERSION=1.17.0
CERT_MANAGER_VERSION=v1.22.0
KYVERNO_VERSION=3.10.0
KEDA_VERSION=2.21.2
ARGO_ROLLOUTS_VERSION=2.44.2
METALLB_VERSION=0.16.2
CLOUDNATIVE_PG_VERSION=0.30.0
CUSTOM_VERSIONS=N
PROMETHEUS_RELEASE=kube-prometheus-stack
PHASE="comprobar el entorno"
CREATED=N

validate_version() {
  local label="$1" val="$2"
  if [[ "$val" == "stable" && "$label" == "Argo CD" ]]; then return 0; fi
  if [[ ! "$val" =~ ^v?[0-9]+\.[0-9]+\.[0-9]+(-[a-zA-Z0-9._-]+)?$ ]]; then
    fail "Versión inválida para $label: '$val'."
  fi
}

apply_k8s_version() {
  local ver="$1"
  [[ "$ver" == v* ]] || ver="v$ver"
  validate_version "Kubernetes" "$ver"
  K8S_VERSION="$ver"
  if [[ "$ver" == "$K8S_VERSION_DEFAULT" ]]; then
    NODE_IMAGE="$NODE_IMAGE_DEFAULT"
  else
    NODE_IMAGE="kindest/node:$ver"
    CUSTOM_VERSIONS=S
  fi
}

# Selector de las últimas 3 versiones curadas (+ entrada manual opcional).
pick_version() {
  local label="$1" v1="$2" v2="$3" v3="$4"
  local choice ver
  choice="$(pick_item "Versión de $label" \
    "$v1 · Recomendada (curso)" \
    "$v2 · Alternativa reciente" \
    "$v3 · Previa compatible" \
    "Otra versión (manual)")"
  if [[ "$choice" == "__KUBECAFE_BACK__" ]]; then echo "__KUBECAFE_BACK__"; return 0; fi
  if [[ "$choice" == "Otra versión (manual)" ]]; then
    read -r -p "  ${bold}Versión de $label [$v1] ›${reset} " ver
    ver="${ver:-$v1}"
  else
    ver="${choice%% *}"
  fi
  validate_version "$label" "$ver"
  echo "$ver"
}

fail() {
  echo "❌ Error al $PHASE. $*" >&2
  if [[ -n "${LOG:-}" ]]; then echo "  Registro: $LOG" >&2; fi
  if [[ "$CREATED" == S ]]; then
    echo "Diagnóstico: kubectl --context kind-$CLUSTER_NAME get pods -A -o wide" >&2
    kubectl get nodes >&2 || true
    kubectl get pods -A --field-selector=status.phase!=Running >&2 || true
    kubectl get events -A --field-selector=type=Warning | tail -10 >&2 || true
  fi
  exit 1
}
trap 'fail "Consulta el error anterior (línea $LINENO)."' ERR

confirm_delete() {
  local answer expected="ELIMINAR $1"
  printf '\n  %s⚠  Se perderán las cargas y los datos de %s.%s\n' "$warning" "$1" "$reset" >&2
  printf '  Escribe la frase completa, incluido el nombre:\n\n    %s%s%s\n\n' "$bold" "$expected" "$reset" >&2
  while true; do
    printf '  Confirmación [Enter para cancelar] › ' >&2
    if ! IFS= read -r answer || [[ -z "$answer" ]]; then break; fi
    if [[ "$answer" == "$expected" ]]; then return 0; fi
    if [[ ! -t 0 || "$answer" == cancelar || "$answer" == no ]]; then break; fi
    if [[ "$answer" == ELIMINAR ]]; then
      printf '  Falta el nombre. Escribe %s%s%s\n' "$warning" "$expected" "$reset" >&2
    else
      printf '  La frase no coincide. Escribe %s%s%s\n' "$warning" "$expected" "$reset" >&2
    fi
  done
  echo "Operación cancelada. No se eliminó ningún clúster."
  exit 0
}

# Helper para preguntas Sí/No tolerante a mayúsculas, espacios y teclas repetidas (ej. SS, si, yes)
ask_yes_no() {
  local prompt="$1"
  local default_val="${2:-S}"
  local ans
  while true; do
    read -r -p "$prompt" ans
    ans="$(echo "$ans" | tr -d '[:space:]' | tr '[:upper:]' '[:lower:]')"
    if [[ -z "$ans" ]]; then
      echo "$default_val"
      return 0
    fi
    case "$ans" in
      s|si|sí|ss|y|yes|yy) echo "S"; return 0 ;;
      n|no|nn)             echo "N"; return 0 ;;
      *) echo "   ⚠️  Entrada no válida ('$ans'). Escribe S (sí) o N (no)." >&2 ;;
    esac
  done
}
