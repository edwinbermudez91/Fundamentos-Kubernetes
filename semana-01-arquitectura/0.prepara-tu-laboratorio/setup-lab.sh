#!/usr/bin/env bash
# 🚀 KubeCafé Lab Manager v1.7.1 — Asistente por semanas, diagnóstico y componentes Cloud Native
# Por Edwin Bermúdez · EHBC Tecnología (@edwinbermudez91) · Cloud Native Medellín
# https://github.com/edwinbermudez91/Fundamentos-Kubernetes
# Compatible con comandos y perfiles de v1.2–v1.7.
# Generado por setup-lab/build.py. Edita los módulos de setup-lab/.
set -Eeuo pipefail

# El color es opcional. No enviar secuencias ANSI a archivos o tuberías.
accent='' bold='' muted='' warning='' good='' bad='' purple='' orange='' reset=''
cols=${COLUMNS:-80}
if [[ -t 1 ]]; then
  # Medir la salida incluso si stdin recibe respuestas por una tubería.
  if { size=$(stty size 2>/dev/null <&3); } 3<&1; then
    cols=${size##* }
  fi
  if [[ "${TERM:-dumb}" != dumb && -z "${NO_COLOR:-}" ]]; then
    accent=$'\033[1;36m' bold=$'\033[1m' muted=$'\033[2m'
    warning=$'\033[1;33m' good=$'\033[1;32m' bad=$'\033[1;31m'
    purple=$'\033[1;38;5;75m' orange=$'\033[1;38;5;208m' reset=$'\033[0m'
  fi
fi
[[ "$cols" =~ ^[1-9][0-9]*$ ]] || cols=80

HAS_GUM=N
if [[ -t 0 && -t 1 && -z "${NO_COLOR:-}" ]] && command -v gum >/dev/null 2>&1; then
  HAS_GUM=S
fi

SCRIPT_VERSION="1.7.1"
CONFIG_FILE="${XDG_CONFIG_HOME:-$HOME/.config}/kubecafe/config"
CACHE_DIR="${KUBECAFE_CACHE_DIR:-}"
DEFAULT_CLUSTER_CFG="kubecafe"
DEFAULT_PROFILE_CFG=""
DEFAULT_CNI_CFG=""

# Lectura segura de preferencias (clave=valor sin ejecutar código arbitrario).
load_user_config() {
  [[ -f "$CONFIG_FILE" ]] || return 0
  local line key val
  while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line%%#*}"
    [[ "$line" == *=* ]] || continue
    key="${line%%=*}"
    val="${line#*=}"
    key="${key// /}"
    val="${val# }"
    val="${val% }"
    case "$key" in
      cluster|DEFAULT_CLUSTER)
        if [[ "$val" =~ ^[a-z0-9]([a-z0-9-]*[a-z0-9])?$ ]]; then DEFAULT_CLUSTER_CFG="$val"; fi ;;
      profile|DEFAULT_PROFILE)
        case "$val" in basico|completo|personalizado) DEFAULT_PROFILE_CFG="$val" ;; esac ;;
      cni|DEFAULT_CNI)
        case "$val" in cilium|calico|kindnet) DEFAULT_CNI_CFG="$val" ;; esac ;;
      cache_dir|CACHE_DIR)
        if [[ -z "$CACHE_DIR" && -n "$val" ]]; then CACHE_DIR="$val"; fi ;;
    esac
  done < "$CONFIG_FILE"
}
START_TS=$(date +%s)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if REPO_ROOT="$(cd "$SCRIPT_DIR/../.." 2>/dev/null && pwd)"; then
  :
else
  REPO_ROOT="$PWD"
fi

# Repite un carácter UTF-8 de forma portable (GNU tr opera por bytes y rompe multibyte).
repeat_char() {
  local ch="$1" n="$2" out="" i
  for ((i = 0; i < n; i++)); do out+="$ch"; done
  printf '%s' "$out"
}

# Dibuja una tarjeta superior estilizada con bordes redondeados y acento de marca.
print_banner() {
  local sub="$1"
  local w=64
  (( cols < 68 )) && w=$(( cols - 4 ))
  (( w < 32 )) && w=32
  local line
  line="$(repeat_char '─' "$w")"
  local t1="☕ KubeCafé Lab Manager  v$SCRIPT_VERSION"
  local t2="EHBC Tecnología · @edwinbermudez91"
  local t3="Cloud Native Medellín · $sub"
  if (( ${#t2} > w - 4 )); then t2="${t2:0:$((w - 7))}..."; fi
  if (( ${#t3} > w - 4 )); then t3="${t3:0:$((w - 7))}..."; fi
  printf '\n  %s╭%s╮%s\n' "$accent" "$line" "$reset"
  printf '  %s│%s  %s%s%s%*s%s│%s\n' "$accent" "$reset" "$bold" "$t1" "$reset" "$(( w - 3 - ${#t1} > 0 ? w - 3 - ${#t1} : 0 ))" '' "$accent" "$reset"
  printf '  %s│%s  %s%s%s%*s%s│%s\n' "$accent" "$reset" "$orange" "$t2" "$reset" "$(( w - 2 - ${#t2} > 0 ? w - 2 - ${#t2} : 0 ))" '' "$accent" "$reset"
  printf '  %s│%s  %s%s%s%*s%s│%s\n' "$accent" "$reset" "$muted" "$t3" "$reset" "$(( w - 2 - ${#t3} > 0 ? w - 2 - ${#t3} : 0 ))" '' "$accent" "$reset"
  printf '  %s╰%s╯%s\n' "$accent" "$line" "$reset"
}

section() {
  local col="${2:-$accent}"
  if (( cols >= 68 )); then
    local pad=$(( 60 - ${#1} ))
    (( pad < 4 )) && pad=4
    printf '\n  %s▸ %s %s%s%s\n' "$col" "$1" "$muted" "$(repeat_char '─' "$pad")" "$reset"
  else
    printf '\n  %s▸ %s%s\n' "$col" "$1" "$reset"
  fi
}
# printf mide bytes en algunas versiones de Bash. Separar el relleno del texto.
field() { printf '  %s%s%s%*s%s%s%s\n' "$muted" "$1" "$reset" "$((16-${#1} > 0 ? 16-${#1} : 1))" '' "$bold" "$2" "$reset"; }
option() { printf '  %s[%*s]%s %s\n' "${3:-$accent}" "${OPTION_WIDTH:-2}" "$1" "$reset" "$2"; }
pair() {
  if (( cols >= 68 )); then
    printf '  %s[%*s]%s %s%*s' "${5:-$accent}" "${OPTION_WIDTH:-2}" "$1" "$reset" "$2" "$((28-${#2} > 0 ? 28-${#2} : 1))" ''
  else
    option "$1" "$2" "${5:-$accent}"
  fi
  option "$3" "$4" "${5:-$accent}"
}
feature() {
  if [[ "$2" == S ]]; then
    printf '  %s + %s %s\n' "$good" "$reset" "$1"
  else
    printf '  %s -  %s (omitido)%s\n' "$muted" "$1" "$reset"
  fi
}

# Selector interactivo: usa Gum (flechas) si está disponible o menú numerado en Bash.
# Dentro del menú principal (KUBECAFE_IN_MENU=1), añade siempre [0] ← Volver al menú principal.
pick_item() {
  local title="$1"; shift
  local items=("$@")
  local allow_back="${KUBECAFE_IN_MENU:-0}"
  local back_label="← Volver al menú principal"
  if [[ "$HAS_GUM" == S ]]; then
    local g_items=("${items[@]}")
    if [[ "$allow_back" == 1 ]]; then g_items+=("$back_label"); fi
    local picked
    picked="$(gum choose --header "  $title" --cursor "❯ " --cursor.foreground "#06B6D4" "${g_items[@]}")" || { echo "__KUBECAFE_BACK__"; return 0; }
    if [[ "$allow_back" == 1 && "$picked" == "$back_label" ]]; then
      echo "__KUBECAFE_BACK__"
      return 0
    fi
    echo "$picked"
  else
    section "$title" "$purple" >&2
    local i=1
    for item in "${items[@]}"; do
      option "$i" "$item" "$purple" >&2
      i=$((i+1))
    done
    if [[ "$allow_back" == 1 ]]; then
      option 0 "$back_label" "$muted" >&2
    fi
    local sel
    printf '\n' >&2
    read -r -p "  ${bold}Elige una opción [1] ›${reset} " sel || { if [[ "$allow_back" == 1 ]]; then echo "__KUBECAFE_BACK__"; return 0; fi; fail "Entrada cancelada."; }
    sel="${sel:-1}"
    if [[ "$allow_back" == 1 && ( "$sel" == 0 || "$sel" == b || "$sel" == B || "$sel" == volver || "$sel" == atras ) ]]; then
      echo "__KUBECAFE_BACK__"
      return 0
    fi
    if [[ ! "$sel" =~ ^[0-9]+$ ]] || (( sel < 1 || sel > ${#items[@]} )); then
      fail "Opción inválida."
    fi
    echo "${items[$((sel-1))]}"
  fi
}

check_back() {
  if [[ "$1" == "__KUBECAFE_BACK__" ]]; then exit 11; fi
}

progress_bar() {
  local current="$1" total="$2" label="${3:-}"
  local width=28 filled empty bar pct
  (( total > 0 )) || total=1
  (( current <= total )) || current=$total
  filled=$(( current * width / total ))
  empty=$(( width - filled ))
  pct=$(( current * 100 / total ))
  bar="$(repeat_char '█' "$filled")$(repeat_char '░' "$empty")"
  printf '  %s%s%s %3d%%  %s%s%s\n' "$good" "$bar" "$reset" "$pct" "$muted" "$label" "$reset"
}

elapsed() {
  local now
  now=$(date +%s)
  printf '%ds' "$(( now - START_TS ))"
}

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

# Bash 3.2 (macOS): los índices son internos, nunca proceden de la CLI.
PRODUCTS=()
ADDONS=()
CLOUD=()
REMOVABLE=()
register_product() {
  local i=${#PRODUCTS[@]}
  PRODUCTS[i]=$1
  PRODUCT_TYPE[i]=$2
  PRODUCT_NS[i]=$3
  PRODUCT_VERSION[i]=$4
  PRODUCT_CNI[i]=$5
  PRODUCT_OWNER[i]=$6
  PRODUCT_DEPS[i]=$7
  if [[ "$2" == cloud ]]; then CLOUD+=("$1"); fi
  if [[ "$2" == extra ]]; then ADDONS+=("$1"); fi
  if [[ "$2" != red ]]; then REMOVABLE+=("$1"); fi
}
register_product metrics-server base kube-system METRICS_VERSION - metrics-server ''
register_product headlamp base kube-system HEADLAMP_VERSION - headlamp ''
register_product cilium red kube-system CILIUM_VERSION cilium cilium ''
register_product calico red kube-system CALICO_VERSION calico calico ''
register_product loadbalancer red kube-system CILIUM_VERSION cilium loadbalancer 'cilium'
register_product prometheus extra monitoring PROMETHEUS_VERSION - prometheus ''
register_product grafana extra monitoring PROMETHEUS_VERSION - prometheus ''
register_product argocd extra argocd ARGOCD_VERSION - argocd ''
register_product harbor extra harbor HARBOR_VERSION - harbor ''
register_product trivy extra trivy-system TRIVY_VERSION - trivy ''
register_product hubble cloud kube-system CILIUM_VERSION cilium hubble 'cilium'
register_product loki cloud loki LOKI_VERSION - loki ''
register_product tempo cloud tempo TEMPO_VERSION - tempo ''
register_product alloy cloud alloy ALLOY_VERSION - alloy 'loki tempo'
register_product cert-manager cloud cert-manager CERT_MANAGER_VERSION - cert-manager ''
register_product kyverno cloud kyverno KYVERNO_VERSION - kyverno ''
register_product keda cloud keda KEDA_VERSION - keda ''
register_product argo-rollouts cloud argo-rollouts ARGO_ROLLOUTS_VERSION - argo-rollouts ''
register_product metallb cloud metallb-system METALLB_VERSION - metallb ''
register_product cloudnative-pg cloud cnpg-system CLOUDNATIVE_PG_VERSION - cloudnative-pg ''

product_index() {
  local i
  for i in "${!PRODUCTS[@]}"; do
    if [[ "${PRODUCTS[i]}" == "$1" ]]; then echo "$i"; return 0; fi
  done
  return 1
}

comp_namespace() {
  local i
  case "$1" in nodes|coredns) echo kube-system; return ;; esac
  i=$(product_index "$1") || return 1
  echo "${PRODUCT_NS[i]}"
}

PROMETHEUS_NS=$(comp_namespace prometheus)
ARGOCD_NS=$(comp_namespace argocd)
HARBOR_NS=$(comp_namespace harbor)
TRIVY_NS=$(comp_namespace trivy)

product_call() {
  local op="$1" product="$2"
  shift 2
  product_index "$product" >/dev/null || return 1
  "${op}_${product//-/_}" "$@"
}

compatible_product() {
  # El perfil con Cilium usa su propio proveedor L2.
  if [[ "$1" == metallb && "$2" == cilium ]]; then return 1; fi
  local i
  i=$(product_index "$1") || return 1
  [[ "${PRODUCT_CNI[i]}" == - || "${PRODUCT_CNI[i]}" == "$2" ]]
}

release_members() {
  local i j
  i=$(product_index "$1") || return 1
  for j in "${!PRODUCTS[@]}"; do
    if [[ "${PRODUCT_OWNER[j]}" == "${PRODUCT_OWNER[i]}" ]]; then echo "${PRODUCTS[j]}"; fi
  done
}

release_healthy() {
  local member members
  members=$(release_members "$1") || return 1
  for member in $members; do
    healthy "$member" || return 1
  done
}

show_catalog() {
  local i name version state req owner
  section "Catálogo de productos"
  printf '  %-16s %-12s %-15s %-12s %s\n' Producto Versión Namespace Estado Requisitos
  for i in "${!PRODUCTS[@]}"; do
    name=${PRODUCTS[i]}
    version=${PRODUCT_VERSION[i]}
    owner=${PRODUCT_OWNER[i]}
    req=${PRODUCT_DEPS[i]:--}
    if [[ "${PRODUCT_CNI[i]}" != - ]]; then
      req="CNI ${PRODUCT_CNI[i]}"
      if [[ -n "${PRODUCT_DEPS[i]}" ]]; then req+=" · requiere ${PRODUCT_DEPS[i]}"; fi
    fi
    if [[ "$name" == metallb ]]; then req="Kindnet o Calico"; fi
    if [[ "$owner" != "$name" ]]; then req="junto con $owner"; fi
    state=sin-consulta
    if [[ "$1" == live ]]; then
      if ! compatible_product "$name" "$CNI"; then state=bloqueado
      elif healthy "$name" >/dev/null 2>&1; then state=OK
      elif product_call installed "$name" "$KUBECONFIG"; then state=reparar
      else state=disponible
      fi
    fi
    printf '  %-16s %-12s %-15s %-12s %s\n' "$name" "${!version}" "${PRODUCT_NS[i]}" "$state" "$req"
  done
  echo "  Versiones de referencia del laboratorio. Usa install --component PRODUCTO --dry-run para ver el plan."
}

product_plan() {
  local i members
  i=$(product_index "$1") || fail "Componente inválido. Consulta catalog."
  members=$(release_members "$1" | paste -sd ' ' -)
  field "Componente" "$1"
  if [[ "${PRODUCT_CNI[i]}" != - ]]; then field "CNI requerido" "${PRODUCT_CNI[i]}"; fi
  if [[ -n "${PRODUCT_DEPS[i]}" ]]; then field "Requiere" "${PRODUCT_DEPS[i]}"; fi
  if [[ "$ACTION" == uninstall && "${PRODUCT_TYPE[i]}" == red ]]; then
    fail "El CNI y su LoadBalancer requieren recrear el clúster."
  fi
  if [[ "$members" != "$1" ]]; then field "Grupo Helm" "$members"; fi
}

# Validar el plan completo antes de modificar recursos.
check_product_plan() {
  local i j dep member
  i=$(product_index "$1") || fail "Producto desconocido."
  if [[ "$ACTION" == uninstall ]]; then
    for member in $(release_members "$1"); do
      for j in "${!PRODUCTS[@]}"; do
        if [[ " ${PRODUCT_DEPS[j]} " == *" $member "* ]] &&
            product_call installed "${PRODUCTS[j]}" "$KUBECONFIG"; then
          fail "Retira primero ${PRODUCTS[j]}, que requiere $member."
        fi
      done
    done
    return 0
  fi
  for dep in "$1" ${PRODUCT_DEPS[i]}; do
    compatible_product "$dep" "$CNI" || fail "$dep no es compatible con el CNI $CNI. Se conserva el clúster."
  done
}

ensure_dependencies() {
  local i dep
  i=$(product_index "$1") || return 1
  for dep in ${PRODUCT_DEPS[i]}; do
    if ! release_healthy "$dep"; then
      echo "  Preparando dependencia $dep para $1"
      bash "$SCRIPT_DIR/$(basename "${BASH_SOURCE[0]}")" install --name "$CLUSTER_NAME" --component "$dep"
      release_healthy "$dep" || fail "La dependencia $dep no está lista."
      load_plan
    fi
  done
}

# Los planes compilados incluyen requisitos y agrupan instalaciones compartidas.
STACK_NAMES=(operacion networking observabilidad gitops seguridad final telemetria red-cilium red-metallb politicas entrega datos)
select_stack() {
  case "$1" in
    operacion) STACK_LABEL='metrics-server, headlamp'
      STACK_PLAN=(metrics-server headlamp)
      STACK_CPU=(100 100)
      STACK_MEM=(128 128) ;;
    networking) STACK_LABEL='cilium, loadbalancer'
      STACK_PLAN=(cilium loadbalancer)
      STACK_CPU=(500 50)
      STACK_MEM=(768 64) ;;
    observabilidad) STACK_LABEL='metrics-server, prometheus, grafana'
      STACK_PLAN=(metrics-server prometheus)
      STACK_CPU=(100 1000)
      STACK_MEM=(128 1536) ;;
    gitops) STACK_LABEL='argocd, harbor'
      STACK_PLAN=(argocd harbor)
      STACK_CPU=(600 1200)
      STACK_MEM=(768 2048) ;;
    seguridad) STACK_LABEL='trivy'
      STACK_PLAN=(trivy)
      STACK_CPU=(500)
      STACK_MEM=(768) ;;
    final) STACK_LABEL='prometheus, grafana, argocd, harbor, trivy'
      STACK_PLAN=(prometheus argocd harbor trivy)
      STACK_CPU=(1000 600 1200 500)
      STACK_MEM=(1536 768 2048 768) ;;
    telemetria) STACK_LABEL='loki, tempo, alloy'
      STACK_PLAN=(loki tempo alloy)
      STACK_CPU=(350 300 200)
      STACK_MEM=(512 384 256) ;;
    red-cilium) STACK_LABEL='cilium, hubble, loadbalancer'
      STACK_PLAN=(cilium hubble loadbalancer)
      STACK_CPU=(500 200 50)
      STACK_MEM=(768 256 64) ;;
    red-metallb) STACK_LABEL='metallb'
      STACK_PLAN=(metallb)
      STACK_CPU=(200)
      STACK_MEM=(256) ;;
    politicas) STACK_LABEL='cert-manager, kyverno'
      STACK_PLAN=(cert-manager kyverno)
      STACK_CPU=(200 500)
      STACK_MEM=(256 768) ;;
    entrega) STACK_LABEL='argo-rollouts, keda'
      STACK_PLAN=(argo-rollouts keda)
      STACK_CPU=(200 250)
      STACK_MEM=(256 384) ;;
    datos) STACK_LABEL='cloudnative-pg'
      STACK_PLAN=(cloudnative-pg)
      STACK_CPU=(200)
      STACK_MEM=(256) ;;
    *) fail "Stack desconocido: $1. Consulta stacks." ;;
  esac
}

show_stacks() {
  local name
  section "Stacks disponibles"
  for name in "${STACK_NAMES[@]}"; do
    select_stack "$name"
    printf '  %-17s %s\n' "$name" "$STACK_LABEL"
  done
}

measure_capacity() {
  local rc=0
  section "Capacidad estimada · reserva del 10 %"
  python3 - "$cpu" "$ram" "$1" "$2" <<'PY_RESOURCES' || rc=$?
"""Presupuesto orientativo de CPU y memoria para un laboratorio Kind."""
import json
import math
import re
import subprocess
import sys

MIB = 1024 ** 2


def quantity(value, cpu=False):
    """Normaliza cantidades Kubernetes y unidades de docker stats a mCPU o MiB."""
    match = re.fullmatch(r"(\d+(?:\.\d+)?(?:[Ee][+-]?\d+)?)([a-zA-Z]*)", str(value))
    if not match:
        raise ValueError(f"Cantidad no válida: {value}")
    number, unit = match.groups()
    factors = {"": 1, "n": 1e-9, "u": 1e-6, "m": 0.001, "k": 1000}
    for power, prefix in enumerate("KMGTPE", 1):
        factors[prefix] = 1000 ** power
        factors[prefix + "i"] = 1024 ** power
    factor = factors[unit.rstrip("B")]
    return float(number) * factor * (1000 if cpu else 1 / MIB)


def request(spec, key):
    def amount(container):
        requests = container.get("resources", {}).get("requests", {})
        return quantity(requests.get(key, 0), key == "cpu")

    # Los init containers reiniciables siguen activos durante la aplicación.
    sidecars = peak = 0
    for init in spec.get("initContainers", []):
        current = amount(init)
        peak = max(peak, sidecars + current)
        if init.get("restartPolicy") == "Always":
            sidecars += current
    running = sidecars + sum(amount(c) for c in spec.get("containers", []))
    return max(peak, running, amount(spec)) + quantity(spec.get("overhead", {}).get(key, 0), key == "cpu")


def budget(cpu, ram, stats, nodes, pods):
    used_cpu = used_ram = 0
    if not stats.strip():
        raise ValueError("Docker no informó consumo de contenedores")
    for line in stats.splitlines():
        percent, memory = line.split()[:2]
        used_cpu += float(percent.rstrip("%")) * 10
        used_ram += quantity(memory)
    available = {}
    for node in nodes:
        if node["spec"].get("unschedulable") or not any(
            c["type"] == "Ready" and c["status"] == "True" for c in node["status"]["conditions"]
        ):
            continue
        alloc = node["status"]["allocatable"]
        available[node["metadata"]["name"]] = [quantity(alloc["cpu"], True), quantity(alloc["memory"])]
    if not available:
        raise ValueError("No hay nodos Ready disponibles")
    reserved = [0, 0]
    waiting = [0, 0]
    for pod in pods:
        spec = pod["spec"]
        name = spec.get("nodeName")
        if pod["status"].get("phase") in ("Succeeded", "Failed"):
            continue
        for index, key in enumerate(("cpu", "memory")):
            amount = request(spec, key)
            reserved[index] += amount
            if name in available:
                available[name][index] -= amount
            elif not name:
                waiting[index] += amount
    # Los nodos Kind comparten el mismo motor. No sumar capacidades de Docker por nodo.
    totals = [cpu * 1000, ram / MIB]
    result = []
    for i, used in enumerate((used_cpu, used_ram)):
        node_free = sum(max(0, node[i]) for node in available.values()) - waiting[i]
        free = max(0, min(node_free, totals[i] - reserved[i]))
        margin = math.ceil(totals[i] * 0.10)
        usable = max(0, math.floor(min(totals[i] - used, free) - margin))
        result.append((int(totals[i]), math.ceil(used), int(free), margin, usable))
    return result


def measure(args):
    cpu, ram, need_cpu, need_ram = map(int, args)
    stats = subprocess.check_output(["docker", "stats", "--no-stream", "--format",
                                     "{{.CPUPerc}} {{.MemUsage}}"], text=True, timeout=20)

    def items(resource):
        output = subprocess.check_output(["kubectl", "get", resource, "-A", "-o", "json",
                                          "--request-timeout=15s"], timeout=30)
        return json.loads(output)["items"]

    values = budget(cpu, ram, stats, items("nodes"), items("pods"))
    print("  Recurso       Docker    En uso   K8s libre   Reserva   Utilizable   Adicional")
    enough = True
    for label, row, need in zip(("CPU (m)", "RAM (MiB)"), values, (need_cpu, need_ram)):
        total, used, free, margin, usable = row
        print(f"  {label:<11}{total:>9}{used:>10}{free:>12}{margin:>10}{usable:>13}{need:>12}")
        if need > usable:
            print(f"  Insuficiente {label}. Faltan {need - usable} para el presupuesto estimado.")
            enough = False
    return 0 if enough else 2


if __name__ == "__main__":
    try:
        sys.exit(measure(sys.argv[1:]))
    except (ValueError, KeyError, OSError, subprocess.SubprocessError, IndexError) as error:
        sys.exit(f"No se pudo medir la capacidad: {error}")
PY_RESOURCES
  case "$rc" in
    0) echo "  Capacidad estimada suficiente." ;;
    2) fail "Capacidad insuficiente. Libera recursos o aumenta los límites de Docker." ;;
    *) fail "Medición incompleta. Revisa Docker, los nodos y el acceso de kubectl." ;;
  esac
}

run_stack() {
  local i owner cost_cpu cost_mem pending=() need_cpu=0 need_mem=0
  PHASE="evaluar el stack"
  if [[ "$ACTION" == resources && -z "$STACK" ]]; then
    measure_capacity 0 0
    return
  fi
  select_stack "$STACK"
  section "Stack $STACK · $STACK_LABEL"
  for owner in "${STACK_PLAN[@]}"; do
    check_product_plan "$owner"
  done
  for i in "${!STACK_PLAN[@]}"; do
    owner=${STACK_PLAN[i]}
    if release_healthy "$owner" >/dev/null 2>&1; then
      field "$owner" "OK · sin cambios"
      continue
    fi
    pending+=("$owner")
    cost_cpu=${STACK_CPU[i]}
    cost_mem=${STACK_MEM[i]}
    need_cpu=$((need_cpu + cost_cpu))
    need_mem=$((need_mem + cost_mem))
    field "$owner" "Pendiente · ~${cost_cpu}m CPU · ~${cost_mem} MiB"
  done
  if [[ "$ACTION" == verify ]]; then
    (( ${#pending[@]} == 0 )) || fail "Hay componentes ausentes o sin servicio en $STACK."
    echo "  Stack $STACK verificado."
    return
  fi
  if (( ${#pending[@]} == 0 )) && [[ "$ACTION" == install ]]; then
    echo "  Stack $STACK listo. Sin cambios."
    return
  fi
  measure_capacity "$need_cpu" "$need_mem"
  if [[ "$DRY" == S || "$ACTION" == resources ]]; then return 0; fi
  if [[ "$INTERACTIVE" == S ]] && [[ "$(ask_yes_no "¿Instalar $STACK? [s/N]: " N)" != S ]]; then
    echo "Operación cancelada."
    return 0
  fi
  for owner in "${pending[@]}"; do
    PHASE="instalar $owner en $STACK"
    KUBECAFE_CACHE_DIR="$CACHE_DIR" bash "$SCRIPT_DIR/$(basename "${BASH_SOURCE[0]}")" install --name "$CLUSTER_NAME" --component "$owner"
  done
  PHASE="verificar $STACK"
  for owner in "${STACK_PLAN[@]}"; do
    release_healthy "$owner" || fail "$owner aún no está listo. Repite verify --stack $STACK --name $CLUSTER_NAME."
  done
  echo "  Stack $STACK listo."
}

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
  printf '  %s\n' "operacion networking observabilidad gitops seguridad final telemetria red-cilium red-metallb politicas entrega datos" | fold -s -w 68 | sed 's/[[:space:]]*$//; 2,$s/^/  /'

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
  printf '  %s\n' "metrics-server headlamp cilium calico loadbalancer prometheus grafana argocd harbor trivy hubble loki tempo alloy cert-manager kyverno keda argo-rollouts metallb cloudnative-pg" | fold -s -w 68 | sed 's/[[:space:]]*$//; 2,$s/^/  /'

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

save_user_config() {
  mkdir -p "$(dirname "$CONFIG_FILE")"
  chmod 700 "$(dirname "$CONFIG_FILE")" 2>/dev/null || true
  {
    echo "# Preferencias locales de KubeCafé Lab Manager"
    echo "cluster=${DEFAULT_CLUSTER_CFG:-kubecafe}"
    if [[ -n "$DEFAULT_PROFILE_CFG" ]]; then echo "profile=$DEFAULT_PROFILE_CFG"; fi
    if [[ -n "$DEFAULT_CNI_CFG" ]]; then echo "cni=$DEFAULT_CNI_CFG"; fi
    if [[ -n "$CACHE_DIR" ]]; then echo "cache_dir=$CACHE_DIR"; fi
  } > "$CONFIG_FILE"
  chmod 600 "$CONFIG_FILE" 2>/dev/null || true
}

show_config_table() {
  local exists_txt="No creado (usa valores por defecto)"
  if [[ -f "$CONFIG_FILE" ]]; then exists_txt="Activo"; fi
  local c1=14 c2=32
  local sep_top sep_mid sep_bot
  sep_top="  ${muted}┌$(repeat_char '─' $((c1+2)))┬$(repeat_char '─' $((c2+2)))┐${reset}"
  sep_mid="  ${muted}├$(repeat_char '─' $((c1+2)))┼$(repeat_char '─' $((c2+2)))┤${reset}"
  sep_bot="  ${muted}└$(repeat_char '─' $((c1+2)))┴$(repeat_char '─' $((c2+2)))┘${reset}"

  section "⚙️  Preferencias (config)" "$accent"
  field "Archivo" "$CONFIG_FILE"
  field "Estado" "$exists_txt"
  printf '\n%s\n' "$sep_top"
  printf "  ${muted}│${reset} ${bold}%-${c1}s${reset} ${muted}│${reset} ${bold}%-${c2}s${reset} ${muted}│${reset}\n" "Clave" "Valor actual"
  printf '%s\n' "$sep_mid"
  printf "  ${muted}│${reset} %-${c1}s ${muted}│${reset} %-${c2}s ${muted}│${reset}\n" "cluster" "${DEFAULT_CLUSTER_CFG:-kubecafe}"
  printf "  ${muted}│${reset} %-${c1}s ${muted}│${reset} %-${c2}s ${muted}│${reset}\n" "profile" "${DEFAULT_PROFILE_CFG:-completo (defecto)}"
  printf "  ${muted}│${reset} %-${c1}s ${muted}│${reset} %-${c2}s ${muted}│${reset}\n" "cni" "${DEFAULT_CNI_CFG:-cilium (defecto)}"
  printf "  ${muted}│${reset} %-${c1}s ${muted}│${reset} %-${c2}s ${muted}│${reset}\n" "cache_dir" "${CACHE_DIR:-(sin cache)}"
  printf '%s\n' "$sep_bot"
}

run_config_cmd() {
  local changed=N
  while (( $# )); do
    case "$1" in
      --show|"") shift ;;
      --reset)
        rm -f "$CONFIG_FILE"
        DEFAULT_CLUSTER_CFG="kubecafe"
        DEFAULT_PROFILE_CFG=""
        DEFAULT_CNI_CFG=""
        CACHE_DIR=""
        echo "  ${good}✓${reset}  Preferencias restablecidas a los valores por defecto."
        show_config_table
        return 0 ;;
      --set-name)
        [[ -n "${2:-}" ]] || fail "Falta el valor de --set-name."
        [[ "$2" =~ ^[a-z0-9]([a-z0-9-]*[a-z0-9])?$ ]] || fail "Nombre inválido: $2."
        DEFAULT_CLUSTER_CFG="$2"; changed=S; shift 2 ;;
      --set-profile)
        [[ -n "${2:-}" ]] || fail "Falta el valor de --set-profile."
        case "$2" in basico|completo|personalizado) DEFAULT_PROFILE_CFG="$2"; changed=S ;; *) fail "Perfil inválido: $2." ;; esac
        shift 2 ;;
      --set-cni)
        [[ -n "${2:-}" ]] || fail "Falta el valor de --set-cni."
        case "$2" in cilium|calico|kindnet) DEFAULT_CNI_CFG="$2"; changed=S ;; *) fail "CNI inválido: $2." ;; esac
        shift 2 ;;
      --set-cache-dir)
        [[ -n "${2:-}" ]] || fail "Falta el valor de --set-cache-dir."
        CACHE_DIR="$2"; changed=S; shift 2 ;;
      --help|-h) usage; return 0 ;;
      *) fail "Opción desconocida para config: $1. Consulta --help." ;;
    esac
  done
  if [[ "$changed" == S ]]; then
    save_user_config
    echo "  ${good}✓${reset}  Preferencias guardadas en $CONFIG_FILE"
  fi
  show_config_table
}

interactive_config() {
  show_config_table
  local pick val
  pick="$(pick_item "¿Qué preferencia deseas cambiar?" \
    "1 · Clúster por defecto (cluster)" \
    "2 · Perfil por defecto (profile)" \
    "3 · CNI por defecto (cni)" \
    "4 · Carpeta de caché local (cache_dir)" \
    "5 · Restablecer valores por defecto")"
  check_back "$pick"
  case "${pick%% *}" in
    1)
      read -r -p "  ${bold}Nombre de clúster por defecto [$DEFAULT_CLUSTER_CFG] ›${reset} " val
      val="${val:-$DEFAULT_CLUSTER_CFG}"
      [[ "$val" =~ ^[a-z0-9]([a-z0-9-]*[a-z0-9])?$ ]] || fail "Nombre inválido: $val."
      DEFAULT_CLUSTER_CFG="$val"
      save_user_config ;;
    2)
      val="$(pick_item "Perfil por defecto" "completo" "basico" "personalizado")"
      check_back "$val"
      DEFAULT_PROFILE_CFG="$val"
      save_user_config ;;
    3)
      val="$(pick_item "CNI por defecto" "cilium" "calico" "kindnet")"
      check_back "$val"
      DEFAULT_CNI_CFG="$val"
      save_user_config ;;
    4)
      read -r -p "  ${bold}Carpeta de caché (ej. $HOME/.cache/kubecafe) ›${reset} " val
      CACHE_DIR="$val"
      save_user_config ;;
    5)
      rm -f "$CONFIG_FILE"
      DEFAULT_CLUSTER_CFG="kubecafe"; DEFAULT_PROFILE_CFG=""; DEFAULT_CNI_CFG=""; CACHE_DIR=""
      echo "  ${good}✓${reset}  Preferencias restablecidas."
      show_config_table
      return 0 ;;
  esac
  echo "  ${good}✓${reset}  Preferencias guardadas en $CONFIG_FILE"
  show_config_table
}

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
      COMPREPLY=( $(compgen -W "metrics-server headlamp cilium calico loadbalancer prometheus grafana argocd harbor trivy hubble loki tempo alloy cert-manager kyverno keda argo-rollouts metallb cloudnative-pg" -- "$cur") )
      return 0 ;;
    --stack)
      COMPREPLY=( $(compgen -W "operacion networking observabilidad gitops seguridad final telemetria red-cilium red-metallb politicas entrega datos" -- "$cur") )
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
    compadd -- operacion networking observabilidad gitops seguridad final telemetria red-cilium red-metallb politicas entrega datos
    return
  fi
  if [[ "${words[CURRENT-1]}" == --component ]]; then
    compadd -- metrics-server headlamp cilium calico loadbalancer prometheus grafana argocd harbor trivy hubble loki tempo alloy cert-manager kyverno keda argo-rollouts metallb cloudnative-pg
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

check_update() {
  [[ "${KUBECAFE_NO_UPDATE_CHECK:-0}" == 1 ]] && return 0
  command -v curl >/dev/null 2>&1 || return 0
  local remote_ver
  remote_ver="$(curl -fsSL --max-time 2 "https://raw.githubusercontent.com/edwinbermudez91/Fundamentos-Kubernetes/main/semana-01-arquitectura/0.prepara-tu-laboratorio/setup-lab.sh" 2>/dev/null | sed -n 's/^SCRIPT_VERSION="\([^"]*\)"/\1/p' | head -n1 || true)"
  if [[ -n "$remote_ver" && "$remote_ver" != "$SCRIPT_VERSION" ]]; then
    printf '  %sℹ️  Hay una versión disponible en main: v%s (actual: v%s)%s\n' "$warning" "$remote_ver" "$SCRIPT_VERSION" "$reset"
  fi
}

menu() {
  local choice name
  INTERACTIVE=S
  check_update
  local gum_note="menú numerado (instala gum para navegación con flechas)"
  [[ "$HAS_GUM" == S ]] && gum_note="modo interactivo Gum activo (↑↓ + Enter)"
  printf '  %sUI: %s%s\n' "$muted" "$gum_note" "$reset"

  section "Clústeres Kind detectados" "$good"
  if [[ -n "$EXISTING_CLUSTERS" ]]; then
    local cl_line=""
    while IFS= read -r name; do
      [[ -n "$name" ]] || continue
      if [[ -z "$cl_line" ]]; then
        cl_line="${good}●${reset} ${bold}${name}${reset}"
      else
        cl_line="${cl_line}   ${good}●${reset} ${bold}${name}${reset}"
      fi
    done <<< "$EXISTING_CLUSTERS"
    printf '  %s\n' "$cl_line"
  else
    echo "  ${muted}Todavía no hay clústeres. Elige [1] para crear uno.${reset}"
  fi

  if [[ "$HAS_GUM" == S ]]; then
    local picked
    picked="$(gum choose --header "  ¿Qué deseas hacer?" --cursor "❯ " --cursor.foreground "#06B6D4" \
      "1  · 🚀 Crear laboratorio" \
      "2  · 📊 Consultar estado" \
      "3  · 🩺 Diagnóstico (doctor)" \
      "4  · 🌐 Verificar DNS y red" \
      "5  · 🧩 Instalar componente" \
      "6  · 🔧 Reparar componente" \
      "7  · 🖥️  Accesos y consolas" \
      "8  · 📄 Exportar diagnóstico saneado" \
      "9  · 📚 Preparar semana" \
      "10 · 🧪 Verificar semana" \
      "11 · 🧹 Limpiar semana (temporales)" \
      "12 · 📖 Abrir guía / reto" \
      "13 · ➖ Desinstalar componente" \
      "14 · 🔄 Recrear clúster (borra datos)" \
      "15 · 🔥 Eliminar clúster (borra datos)" \
      "16 · ⚙️  Preferencias (config)" \
      "17 · 📦 Catálogo de productos" \
      "18 · Instalar stack" \
      "19 · Evaluar recursos" \
      "0  · 🚪 Salir")"
    choice="${picked%% *}"
  else
    section "Clúster y operación" "$accent"
    pair 1 "🚀 Crear laboratorio" 2 "📊 Consultar estado" "$accent"
    pair 3 "🩺 Diagnóstico (doctor)" 4 "🌐 Verificar DNS y red" "$accent"
    pair 5 "🧩 Instalar componente" 6 "🔧 Reparar componente" "$accent"
    pair 7 "💻 Accesos y consolas" 8 "📄 Exportar diagnóstico" "$accent"

    section "Aprendizaje por semanas" "$purple"
    pair 9 "📚 Preparar semana" 10 "🧪 Verificar semana" "$purple"
    pair 11 "🧹 Limpiar semana" 12 "📖 Abrir guía / reto" "$purple"

    section "Mantenimiento y zona de riesgo" "$warning"
    pair 13 "➖ Desinstalar componente" 14 "🔄 Recrear clúster" "$warning"
    pair 15 "🔥 Eliminar clúster" 16 "🔧 Preferencias (config)" "$warning"

    printf '\n  %s%s%s\n' "$muted" "$(repeat_char '─' "$(( cols >= 68 ? 64 : 34 ))")" "$reset"
    option 17 "📦 Catálogo de productos"
    pair 18 "Instalar stack" 19 "Evaluar recursos"
    option 0 "🚪 Salir" "$muted"
    printf '\n'
    read -r -p "  ${accent}❯${reset} ${bold}Elige una opción [1] ›${reset} " choice
    printf '\n' >&2
  fi

  case ${choice:-1} in
    0)
      if [[ "${KUBECAFE_IN_MENU:-0}" == 1 ]]; then exit 10; fi
      exit 0 ;;
    1) ACTION=create ;;
    2) ACTION=status ;;
    3) ACTION=doctor ;;
    4) ACTION=verify ;;
    5) ACTION=install ;;
    6) ACTION=repair ;;
    7) ACTION=access ;;
    8) ACTION=export-diagnostics ;;
    9) ACTION=prepare ;;
    10) ACTION=verify ;;
    11) ACTION=clean ;;
    12) ACTION=guide ;;
    13) ACTION=uninstall ;;
    14) ACTION=recreate ;;
    15) ACTION=delete ;;
    16) interactive_config; exit 0 ;;
    17) ACTION=catalog ;;
    18) ACTION=install ;;
    19) ACTION=resources ;;
    *) fail "Opción inválida." ;;
  esac

  if [[ "$ACTION" == prepare || "$ACTION" == clean || "$ACTION" == guide || ( "$ACTION" == verify && "${choice:-}" == "10" ) ]]; then
    local w_pick
    w_pick="$(pick_item "Selecciona una semana" \
      "00 · Docker, redes y volúmenes" \
      "01 · Kind, kubectl y Headlamp" \
      "02 · Deployments y métricas" \
      "03 · Cilium, Gateway API y LB" \
      "04 · StorageClass, PVC y StatefulSet" \
      "05 · RBAC, NetworkPolicy y Probes" \
      "06 · Helm Charts y Helm Test" \
      "final · Prometheus, Grafana, Argo CD, Harbor y Trivy")"
    check_back "$w_pick"
    WEEK="$(normalize_week "${w_pick%% *}")"
  fi

  if [[ "$ACTION" == export-diagnostics || "$ACTION" == guide ]]; then
    :
  elif [[ "$ACTION" == create ]]; then
    read -r -p "  ${bold}Nombre del clúster [$CLUSTER_NAME] ›${reset} " name
    CLUSTER_NAME=${name:-$CLUSTER_NAME}
    if [[ "${KUBECAFE_IN_MENU:-0}" == 1 && -n "$EXISTING_CLUSTERS" ]] && grep -Fxq -- "$CLUSTER_NAME" <<< "$EXISTING_CLUSTERS"; then
      echo ""
      echo "  ${warning}ℹ️${reset}  El clúster '${bold}$CLUSTER_NAME${reset}' ya existe."
      echo "  ${muted}Usa [2] Estado, [3] Diagnóstico, [5] Instalar componente o [11] Recrear para cambiar su perfil.${reset}"
      exit 0
    fi
  elif [[ ( "$ACTION" == verify || "$ACTION" == prepare || "$ACTION" == clean ) && ( "$WEEK" == "00" || "$WEEK" == "06" ) ]]; then
    :
  else
    local clusters=() c
    if [[ -n "$EXISTING_CLUSTERS" ]]; then
      while IFS= read -r c; do
        [[ -n "$c" ]] && clusters+=("$c")
      done <<< "$EXISTING_CLUSTERS"
    fi
    if (( ${#clusters[@]} == 0 )); then
      fail "No hay clústeres Kind detectados. Elige [1] Crear laboratorio para crear uno."
    fi
    local cluster_title="Selecciona un clúster"
    case "$ACTION" in
      delete) cluster_title="Selecciona el clúster a eliminar" ;;
      recreate) cluster_title="Selecciona el clúster a recrear" ;;
    esac
    CLUSTER_NAME="$(pick_item "$cluster_title" "${clusters[@]}")"
    check_back "$CLUSTER_NAME"
  fi

  if [[ "$choice" == 18 || "$choice" == 19 ]]; then
    local selected stack_name choices=()
    for stack_name in "${STACK_NAMES[@]}"; do
      select_stack "$stack_name"
      choices+=("$stack_name · $STACK_LABEL")
    done
    selected="$(pick_item "Selecciona un stack" "${choices[@]}")"
    check_back "$selected"
    STACK=${selected%% *}
    return 0
  fi
  if [[ "$ACTION" == install || "$ACTION" == repair || "$ACTION" == uninstall ]]; then
    local tmp_kc="" c_pick="" comp_list=() comp_items=() comp st ns_label
    if [[ -n "$EXISTING_CLUSTERS" ]] && grep -Fxq -- "$CLUSTER_NAME" <<< "$EXISTING_CLUSTERS"; then
      tmp_kc="$(mktemp "${TMPDIR:-/tmp}/kubecafe-probe.XXXXXXXX")"
      if ! run_kind get kubeconfig --name "$CLUSTER_NAME" > "$tmp_kc" 2>/dev/null; then
        rm -f "$tmp_kc"
        tmp_kc=""
      fi
    fi

    _comp_installed() {
      local c="$1"
      [[ -n "$tmp_kc" ]] || return 1
      product_call installed "$c" "$tmp_kc"
    }

    _comp_ns() {
      comp_namespace "$1"
    }

    if [[ "$ACTION" == uninstall ]]; then
      comp_list=("${REMOVABLE[@]}")
      for comp in "${comp_list[@]}"; do
        if _comp_installed "$comp"; then
          ns_label="$(_comp_ns "$comp")"
          comp_items+=("$(printf '%-15s ·  %s● instalado%s (ns %s)' "$comp" "$good" "$reset" "$ns_label")")
        fi
      done
      if [[ -n "$tmp_kc" ]]; then rm -f "$tmp_kc"; fi
      if (( ${#comp_items[@]} == 0 )); then
        echo ""
        echo "  ℹ️  No hay componentes desinstalables instalados en '$CLUSTER_NAME'."
        exit 0
      fi
      c_pick="$(pick_item "Selecciona un componente a desinstalar" "${comp_items[@]}")"
    else
      local detected_cni="kindnet"
      if _comp_installed cilium; then
        detected_cni="cilium"
      elif _comp_installed calico; then
        detected_cni="calico"
      fi
      comp_list=("${PRODUCTS[@]}")
      for comp in "${comp_list[@]}"; do
        ns_label="$(_comp_ns "$comp")"
        if _comp_installed "$comp"; then
          st="${good}● instalado${reset} (ns $ns_label)"
        elif ! compatible_product "$comp" "$detected_cni"; then
          st="${muted}⊘ bloqueado (CNI actual: $detected_cni)${reset}"
        else
          st="${bad}○ disponible${reset} (ns $ns_label)"
        fi
        comp_items+=("$(printf '%-15s ·  %s' "$comp" "$st")")
      done
      if [[ -n "$tmp_kc" ]]; then rm -f "$tmp_kc"; fi
      if [[ "$ACTION" == repair ]]; then
        c_pick="$(pick_item "Selecciona un componente a reparar" "${comp_items[@]}")"
      else
        c_pick="$(pick_item "Selecciona un componente a instalar" "${comp_items[@]}")"
      fi
      check_back "$c_pick"
      COMPONENT="${c_pick%% *}"
      if ! compatible_product "$COMPONENT" "$detected_cni"; then
        echo ""
        echo "  ${warning}ℹ️${reset}  No se puede instalar '${bold}$COMPONENT${reset}' porque '${bold}$CLUSTER_NAME${reset}' ya usa CNI '${bold}$detected_cni${reset}'."
        echo "  ${muted}Para cambiar de CNI usa [14] Recrear clúster (o CLI: create --cni cilium|calico).${reset}"
        exit 0
      fi
    fi
    check_back "$c_pick"
    COMPONENT="${c_pick%% *}"
    if [[ "$ACTION" == install && "$COMPONENT" != loadbalancer && "${PRODUCT_TYPE[$(product_index "$COMPONENT")]}" != cloud ]]; then
      local use_default
      use_default="$(ask_yes_no "  ¿Usar la versión recomendada del curso? [S/n]: ")"
      if [[ "$use_default" == N ]]; then
        local v_pick=""
        case "$COMPONENT" in
          cilium) v_pick="$(pick_version "Cilium" "1.20.5" "1.20.4" "1.20.3")"; check_back "$v_pick"; CILIUM_VERSION="$v_pick" ;;
          calico) v_pick="$(pick_version "Calico" "v3.33.1" "v3.32.4" "v3.32.3")"; check_back "$v_pick"; CALICO_VERSION="$v_pick" ;;
          metrics-server) v_pick="$(pick_version "metrics-server" "v0.9.2" "v0.9.1" "v0.9.0")"; check_back "$v_pick"; METRICS_VERSION="$v_pick" ;;
          headlamp) v_pick="$(pick_version "Headlamp" "0.46.0" "0.45.0" "0.44.0")"; check_back "$v_pick"; HEADLAMP_VERSION="$v_pick" ;;
          prometheus|grafana) v_pick="$(pick_version "kube-prometheus-stack" "94.2.0" "94.1.0" "94.0.0")"; check_back "$v_pick"; PROMETHEUS_VERSION="$v_pick" ;;
          argocd) v_pick="$(pick_version "Argo CD" "v3.6.7" "v3.5.13" "v3.4.19")"; check_back "$v_pick"; ARGOCD_VERSION="$v_pick" ;;
          harbor) v_pick="$(pick_version "Harbor" "1.20.0" "1.19.5" "1.18.6")"; check_back "$v_pick"; HARBOR_VERSION="$v_pick" ;;
          trivy) v_pick="$(pick_version "Trivy Operator" "0.39.0" "0.38.1" "0.37.0")"; check_back "$v_pick"; TRIVY_VERSION="$v_pick" ;;
        esac
        CUSTOM_VERSIONS=S
      fi
    fi
  fi

  if [[ "$ACTION" == create || "$ACTION" == recreate ]]; then
    local p_pick
    p_pick="$(pick_item "Elige un perfil de laboratorio" \
      "completo · tres nodos y todos los componentes (recomendado)" \
      "basico · un nodo y métricas (equipos de 4 GB)" \
      "personalizado · elige cada componente, CNI y versiones")"
    check_back "$p_pick"
    PROFILE="${p_pick%% *}"
  fi
}

menu_v12() {
  local choice name OPTION_WIDTH=1
  INTERACTIVE=S
  section "Clústeres Kind"
  if [[ -n "$EXISTING_CLUSTERS" ]]; then
    while IFS= read -r name; do printf '  %s●%s  %s\n' "$good" "$reset" "$name"; done <<< "$EXISTING_CLUSTERS"
  else
    echo "  Todavía no hay clústeres. Elige 1 para crear uno."
  fi
  section "Laboratorio v1.2"
  pair 1 "Crear laboratorio" 2 "Consultar estado"
  pair 3 "Diagnóstico (doctor)" 4 "Reparar componente"
  pair 5 "Instalar componente" 6 "Acceder a Headlamp"
  pair 9 "Verificar DNS y servicios" 0 "Salir"
  printf '\n  %sAcciones que eliminan datos%s\n' "$warning" "$reset"
  option 7 "Recrear clúster" "$warning"
  option 8 "Eliminar clúster" "$warning"
  printf '\n'
  read -r -p "  Elige una opción [1] › " choice
  case ${choice:-1} in
    0) exit 0 ;; 1) ACTION=create ;; 2) ACTION=status ;; 3) ACTION=doctor ;;
    4) ACTION=repair ;; 5) ACTION=install ;; 6) ACTION=headlamp ;;
    7) ACTION=recreate ;; 8) ACTION=delete ;; 9) ACTION=verify ;;
    *) fail "Opción inválida." ;;
  esac
  read -r -p "  Nombre del clúster [$CLUSTER_NAME] › " name
  CLUSTER_NAME=${name:-$CLUSTER_NAME}
  if [[ "$ACTION" == install || "$ACTION" == repair ]]; then
    read -r -p "Componente (metrics-server, headlamp, cilium, loadbalancer): " COMPONENT
  fi
  if [[ "$ACTION" == create || "$ACTION" == recreate ]]; then
    section "Elige un perfil"
    option 1 "Básico · un nodo y métricas"
    option 2 "Completo · tres nodos y todos los componentes"
    option 3 "Personalizado · elige cada componente"
    read -r -p "  Perfil [3] › " choice
    case ${choice:-3} in
      1) PROFILE=basico ;; 2) PROFILE=completo ;; 3) PROFILE=personalizado ;;
      *) fail "Perfil inválido." ;;
    esac
  fi
}

profile() {
  PROFILE=${PROFILE:-completo}
  case "$PROFILE" in
    basico)
      WORKER_COUNT=${WORKER_COUNT:-0}
      if [[ -z "$CNI" && "$INSTALL_CILIUM" != S ]]; then CNI=kindnet; fi
      INSTALL_CILIUM=${INSTALL_CILIUM:-N}
      INSTALL_HEADLAMP=${INSTALL_HEADLAMP:-N} ;;
    completo)
      if [[ -z "$CNI" && "$INSTALL_CILIUM" != N ]]; then CNI=cilium; fi ;;
    personalizado)
      if [[ "$INTERACTIVE" == S ]]; then
        read -r -p "Workers (0 = solo control plane) [2]: " WORKER_COUNT
        if [[ "$LEGACY_MENU" == S ]]; then
          INSTALL_CILIUM="$(ask_yes_no "¿Instalar Cilium y Gateway API? [S/n]: ")"
          if [[ "$INSTALL_CILIUM" == S ]]; then CNI=cilium; else CNI=kindnet; fi
        elif [[ -z "$CNI" && -z "$INSTALL_CILIUM" ]]; then
          local cni_pick
          cni_pick="$(pick_item "Selecciona el CNI (red del clúster)" \
            "cilium · Recomendada (Gateway API + LoadBalancer)" \
            "calico · Alternativa (NetworkPolicy, sin LoadBalancer Cilium)" \
            "kindnet · Red nativa de Kind (ligera)")"
          check_back "$cni_pick"
          CNI="${cni_pick%% *}"
        fi
        if [[ "$CNI" == cilium || "$INSTALL_CILIUM" == S ]]; then
          INSTALL_LB="$(ask_yes_no "¿Configurar LoadBalancer (Cilium L2)? [S/n]: ")"
        fi
        INSTALL_METRICS="$(ask_yes_no "¿Instalar metrics-server? [S/n]: ")"
        INSTALL_HEADLAMP="$(ask_yes_no "¿Instalar Headlamp? [S/n]: ")"
        if [[ "$LEGACY_MENU" != S ]] && [[ "$(ask_yes_no "¿Usar las versiones recomendadas del curso? [S/n]: ")" == N ]]; then
          apply_k8s_version "$(pick_version "Kubernetes (Kind)" "v1.36.4" "v1.35.8" "v1.34.11")"
          if [[ "$CNI" == cilium || "$INSTALL_CILIUM" == S ]]; then
            CILIUM_VERSION="$(pick_version "Cilium" "1.20.5" "1.20.4" "1.20.3")"
            GATEWAY_VERSION="$(pick_version "Gateway API" "v1.6.3" "v1.7.0" "v1.7.1")"
          elif [[ "$CNI" == calico ]]; then
            CALICO_VERSION="$(pick_version "Calico" "v3.33.1" "v3.32.4" "v3.32.3")"
          fi
          if [[ "$INSTALL_METRICS" == S ]]; then
            METRICS_VERSION="$(pick_version "metrics-server" "v0.9.2" "v0.9.1" "v0.9.0")"
          fi
          if [[ "$INSTALL_HEADLAMP" == S ]]; then
            HEADLAMP_VERSION="$(pick_version "Headlamp" "0.46.0" "0.45.0" "0.44.0")"
          fi
          CUSTOM_VERSIONS=S
        fi
      fi ;;
    *) fail "Perfil desconocido: $PROFILE." ;;
  esac
  # Compatibilidad con banderas --cilium / --no-cilium y normalización de CNI.
  if [[ -z "$CNI" ]]; then
    if [[ "$INSTALL_CILIUM" == N ]]; then
      CNI=kindnet
    else
      CNI=cilium
    fi
  fi
  case "$CNI" in
    cilium) INSTALL_CILIUM=S ;;
    calico)
      [[ "$INSTALL_CILIUM" != S ]] || fail "No combines --cilium con --cni calico."
      [[ "$INSTALL_LB" != S ]] || fail "LoadBalancer (Cilium L2) requiere --cni cilium."
      INSTALL_CILIUM=N
      INSTALL_LB=N ;;
    kindnet)
      [[ "$INSTALL_CILIUM" != S ]] || fail "No combines --cilium con --cni kindnet."
      INSTALL_CILIUM=N ;;
    *) fail "CNI inválido: $CNI. Usa cilium, calico o kindnet." ;;
  esac
  WORKER_COUNT=${WORKER_COUNT:-2}
  INSTALL_LB=${INSTALL_LB:-$INSTALL_CILIUM}
  INSTALL_METRICS=${INSTALL_METRICS:-S}
  INSTALL_HEADLAMP=${INSTALL_HEADLAMP:-S}
  [[ "$WORKER_COUNT" =~ ^(0|[1-9][0-9]*)$ ]] || fail "Los workers deben ser un entero no negativo."
  [[ "$INSTALL_LB" == N || "$CNI" == cilium ]] || fail "LoadBalancer (Cilium L2) requiere --cni cilium."
  if [[ -n "$LB_START$LB_STOP" ]]; then
    [[ -n "$LB_START" && -n "$LB_STOP" && "$INSTALL_LB" == S ]] || fail "Indica ambos extremos y activa LoadBalancer."
  fi
  if (( WORKER_COUNT >= 2 && ram < 8000000000 )); then
    echo "⚠️ Para este equipo considera --profile basico o --workers 0."
  fi
  field "Perfil" "$PROFILE"
  if [[ "$WORKER_COUNT" == 0 ]]; then
    field "Topología" "Solo control plane"
  elif [[ "$WORKER_COUNT" == 1 ]]; then
    field "Topología" "1 control plane + 1 worker"
  else
    field "Topología" "1 control plane + $WORKER_COUNT workers"
  fi
  section "Componentes del perfil"
  if [[ "$CNI" == calico ]]; then
    feature "Calico CNI (sin LB Cilium)" "S"
    feature "LoadBalancer" "N"
  else
    feature "Cilium y Gateway API" "$INSTALL_CILIUM"
    feature "LoadBalancer" "$INSTALL_LB"
  fi
  feature "Metrics Server" "$INSTALL_METRICS"
  feature "Headlamp" "$INSTALL_HEADLAMP"
  if [[ "$CUSTOM_VERSIONS" == S ]]; then
    section "Versiones seleccionadas (personalizadas)" "$warning"
    field "Kubernetes" "$K8S_VERSION"
    if [[ "$CNI" == cilium ]]; then
      field "Cilium" "$CILIUM_VERSION"
      field "Gateway API" "$GATEWAY_VERSION"
    elif [[ "$CNI" == calico ]]; then
      field "Calico" "$CALICO_VERSION"
    fi
    if [[ "$INSTALL_METRICS" == S ]]; then field "Metrics Server" "$METRICS_VERSION"; fi
    if [[ "$INSTALL_HEADLAMP" == S ]]; then field "Headlamp" "$HEADLAMP_VERSION"; fi
  fi
  if [[ -n "$LB_START" ]]; then field "Rango IPv4" "$LB_START – $LB_STOP"; fi
}

connect() {
  PHASE="conectar a kind-$CLUSTER_NAME"
  run_kind get kubeconfig --name "$CLUSTER_NAME" > "$WORK/kubeconfig"
  export KUBECONFIG="$WORK/kubeconfig"
  kubectl --request-timeout=10s get --raw=/readyz >/dev/null || fail "Revisa Docker y los nodos de Kind."
  CREATED=S
  PHASE="consultar el laboratorio"
}

# El ConfigMap describe lo esperado aunque desaparezca un Deployment.
save_plan() {
  local cni_ver=""
  if [[ "$CNI" == cilium ]]; then cni_ver="$CILIUM_VERSION"; elif [[ "$CNI" == calico ]]; then cni_ver="$CALICO_VERSION"; fi
  kubectl -n kube-system create configmap kubecafe-lab \
    --from-literal=workers="$WORKER_COUNT" --from-literal=cni="$CNI" \
    --from-literal=cilium="$INSTALL_CILIUM" \
    --from-literal=lb="$INSTALL_LB" --from-literal=metrics="$INSTALL_METRICS" \
    --from-literal=headlamp="$INSTALL_HEADLAMP" --from-literal=start="$LB_START" \
    --from-literal=stop="$LB_STOP" \
    --from-literal=k8s_version="$K8S_VERSION" \
    --from-literal=cni_version="$cni_ver" \
    --from-literal=gateway_version="$GATEWAY_VERSION" \
    --from-literal=metrics_version="$METRICS_VERSION" \
    --from-literal=headlamp_version="$HEADLAMP_VERSION" \
    --dry-run=client -o yaml | kubectl apply -f -
}

present() {
  local ns="${2:-kube-system}"
  if [[ -n "$(kubectl -n "$ns" get "$1" --ignore-not-found -o name 2>/dev/null)" ]]; then echo S; else echo N; fi
}

load_plan() {
  local plan
  plan="$(kubectl -n kube-system get cm kubecafe-lab --ignore-not-found -o jsonpath='{.data.workers}|{.data.cilium}|{.data.lb}|{.data.metrics}|{.data.headlamp}|{.data.start}|{.data.stop}|{.data.cni}|{.data.k8s_version}|{.data.cni_version}|{.data.gateway_version}|{.data.metrics_version}|{.data.headlamp_version}')"
  if [[ -n "$plan" ]]; then
    local saved_k8s="" saved_cni_ver="" saved_gw="" saved_metrics="" saved_hl=""
    IFS='|' read -r WORKER_COUNT INSTALL_CILIUM INSTALL_LB INSTALL_METRICS INSTALL_HEADLAMP LB_START LB_STOP CNI saved_k8s saved_cni_ver saved_gw saved_metrics saved_hl <<< "$plan"
    [[ "$WORKER_COUNT" =~ ^(0|[1-9][0-9]*)$ && "$INSTALL_CILIUM$INSTALL_LB$INSTALL_METRICS$INSTALL_HEADLAMP" =~ ^[SN]{4}$ ]] || fail "Configuración kubecafe-lab inválida."
    if [[ -z "$CNI" ]]; then
      if [[ "$INSTALL_CILIUM" == S ]]; then
        CNI=cilium
      elif [[ "$(present daemonset/calico-node)" == S ]]; then
        CNI=calico
      else
        CNI=kindnet
      fi
    fi
    if [[ -n "$saved_k8s" ]]; then K8S_VERSION="$saved_k8s"; fi
    if [[ "$CNI" == cilium && -n "$saved_cni_ver" ]]; then CILIUM_VERSION="$saved_cni_ver"; fi
    if [[ "$CNI" == calico && -n "$saved_cni_ver" ]]; then CALICO_VERSION="$saved_cni_ver"; fi
    if [[ -n "$saved_gw" ]]; then GATEWAY_VERSION="$saved_gw"; fi
    if [[ -n "$saved_metrics" ]]; then METRICS_VERSION="$saved_metrics"; fi
    if [[ -n "$saved_hl" ]]; then HEADLAMP_VERSION="$saved_hl"; fi
  else
    echo "Sin perfil guardado. Comprobando los componentes detectados."
    WORKER_COUNT=$(run_kind get nodes --name "$CLUSTER_NAME" | grep -c worker || true)
    INSTALL_CILIUM=$(present daemonset/cilium)
    INSTALL_LB=N
    if [[ "$INSTALL_CILIUM" == S ]]; then
      CNI=cilium
      INSTALL_LB=$(present ciliumloadbalancerippool/kubecafe-docker-pool)
      if [[ "$INSTALL_LB" == S ]]; then
        read -r LB_START LB_STOP <<< "$(kubectl get ciliumloadbalancerippool kubecafe-docker-pool --ignore-not-found -o jsonpath='{.spec.blocks[0].start}{" "}{.spec.blocks[0].stop}')"
      fi
    elif [[ "$(present daemonset/calico-node)" == S ]]; then
      CNI=calico
    else
      CNI=kindnet
    fi
    INSTALL_METRICS=$(present deployment/metrics-server)
    INSTALL_HEADLAMP=$(present deployment/headlamp)
  fi
}

ready() {
  local ns="${2:-kube-system}" values desired current
  values=$(kubectl -n "$ns" get "$1" --ignore-not-found -o jsonpath='{.spec.replicas}{.status.desiredNumberScheduled}{" "}{.status.readyReplicas}{.status.numberReady}' 2>/dev/null) || return 1
  read -r desired current <<< "$values"
  [[ "$desired" != 0 && -n "$desired" && "$desired" == "$current" ]]
}

healthy() {
  case "$1" in
    nodes)
      local states
      states=$(kubectl get nodes -o jsonpath='{range .items[*]}{.status.conditions[?(@.type=="Ready")].status}{" "}{end}') || return 1
      [[ "$states" =~ ^(True[[:space:]])+$ && $(wc -w <<< "$states") -eq $((WORKER_COUNT + 1)) ]] ;;
    coredns) ready deployment/coredns ;;
    *) product_call healthy "$1" ;;
  esac
}

diagnose() {
  local item failures=0 total=0 done_cnt=0
  local items=(nodes coredns)
  [[ "$INSTALL_CILIUM" == N ]] || items+=(cilium)
  [[ "$CNI" != calico ]] || items+=(calico)
  [[ "$INSTALL_LB" == N ]] || items+=(loadbalancer)
  [[ "$INSTALL_METRICS" == N ]] || items+=(metrics-server)
  [[ "$INSTALL_HEADLAMP" == N ]] || items+=(headlamp)
  for extra in "${ADDONS[@]}"; do
    if healthy "$extra" 2>/dev/null; then
      items+=("$extra")
    fi
  done
  for extra in "${CLOUD[@]}"; do
    if product_call installed "$extra" "$KUBECONFIG"; then items+=("$extra"); fi
  done
  # Al volver el CNI, los demás Pods tardan en recuperar red y métricas.
  if [[ "$ACTION" == repair && ( "$COMPONENT" == cilium || "$COMPONENT" == calico ) ]]; then
    local deadline=$((SECONDS + 120)) pending
    while (( SECONDS < deadline )); do
      pending=""
      for item in "${items[@]}"; do
        if ! healthy "$item" >/dev/null 2>&1; then pending=$item; break; fi
      done
      [[ -n "$pending" ]] || break
      echo "  Esperando la recuperación de $pending tras reparar la red..."
      sleep 5
    done
  fi
  total=${#items[@]}
  PHASE="diagnosticar componentes"
  local c1=16 c2=13 c3=11 c4=26
  local sep_top sep_mid sep_bot
  sep_top="  ${muted}┌$(repeat_char '─' $((c1+2)))┬$(repeat_char '─' $((c2+2)))┬$(repeat_char '─' $((c3+2)))┬$(repeat_char '─' $((c4+2)))┐${reset}"
  sep_mid="  ${muted}├$(repeat_char '─' $((c1+2)))┼$(repeat_char '─' $((c2+2)))┼$(repeat_char '─' $((c3+2)))┼$(repeat_char '─' $((c4+2)))┤${reset}"
  sep_bot="  ${muted}└$(repeat_char '─' $((c1+2)))┴$(repeat_char '─' $((c2+2)))┴$(repeat_char '─' $((c3+2)))┴$(repeat_char '─' $((c4+2)))┘${reset}"

  field "Clúster" "kind-$CLUSTER_NAME"
  field "CNI / K8s" "${CNI:-desconocido} · $K8S_VERSION"
  if [[ "$CNI" == cilium ]]; then
    field "Versiones" "Cilium $CILIUM_VERSION · GW $GATEWAY_VERSION · HL $HEADLAMP_VERSION"
  elif [[ "$CNI" == calico ]]; then
    field "Versiones" "Calico $CALICO_VERSION · metrics $METRICS_VERSION · HL $HEADLAMP_VERSION"
  fi
  printf '\n%s\n' "$sep_top"
  printf "  ${muted}│${reset} ${bold}%-${c1}s${reset} ${muted}│${reset} ${bold}%-${c2}s${reset} ${muted}│${reset} ${bold}%-${c3}s${reset} ${muted}│${reset} ${bold}%-$((c4+1))s${reset} ${muted}│${reset}\n" \
    "Componente" "Namespace" "Estado" "Acción sugerida"
  printf '%s\n' "$sep_mid"

  for item in "${items[@]}"; do
    done_cnt=$((done_cnt+1))
    local ns_i st_col st_txt hint
    ns_i="$(comp_namespace "$item")"
    if healthy "$item"; then
      st_col="$good"
      st_txt="OK"
      hint="Sin accion"
    else
      st_col="$bad"
      st_txt="REVISAR"
      failures=$((failures+1))
      case "$item" in
        nodes|coredns) hint="kubectl get pods -A" ;;
        *) hint="repair --component $item" ;;
      esac
    fi
    printf "  ${muted}│${reset} %-${c1}s ${muted}│${reset} %-${c2}s ${muted}│${reset} ${st_col}%-${c3}s${reset} ${muted}│${reset} %-${c4}s ${muted}│${reset}\n" \
      "$item" "$ns_i" "$st_txt" "$hint"
  done
  printf '%s\n\n' "$sep_bot"
  progress_bar "$((total - failures))" "$total" "diagnóstico ($(elapsed))"
  if (( failures )); then
    kubectl get events -A --field-selector=type=Warning | tail -5
    exit 1
  fi
}

status_table() {
  local c1=24 c2=10 c3=14 c4=12
  local sep_top sep_mid sep_bot
  sep_top="  ${muted}┌$(repeat_char '─' $((c1+2)))┬$(repeat_char '─' $((c2+2)))┬$(repeat_char '─' $((c3+2)))┬$(repeat_char '─' $((c4+2)))┐${reset}"
  sep_mid="  ${muted}├$(repeat_char '─' $((c1+2)))┼$(repeat_char '─' $((c2+2)))┼$(repeat_char '─' $((c3+2)))┼$(repeat_char '─' $((c4+2)))┤${reset}"
  sep_bot="  ${muted}└$(repeat_char '─' $((c1+2)))┴$(repeat_char '─' $((c2+2)))┴$(repeat_char '─' $((c3+2)))┴$(repeat_char '─' $((c4+2)))┘${reset}"

  section "Nodos del clúster ($CLUSTER_NAME · CNI: ${CNI:-desconocido})" "$accent"
  printf '%s\n' "$sep_top"
  printf "  ${muted}│${reset} ${bold}%-${c1}s${reset} ${muted}│${reset} ${bold}%-${c2}s${reset} ${muted}│${reset} ${bold}%-${c3}s${reset} ${muted}│${reset} ${bold}%-$((c4+1))s${reset} ${muted}│${reset}\n" \
    "Nodo" "Estado" "Rol" "Versión"
  printf '%s\n' "$sep_mid"
  local n_name n_st n_role n_ver st_col
  while IFS='|' read -r n_name n_st n_role n_ver; do
    [[ -n "$n_name" ]] || continue
    if [[ "$n_name" == *control-plane* || "$n_role" == control-plane ]]; then
      n_role="control-plane"
    else
      n_role="worker"
    fi
    if [[ "$n_st" == True ]]; then
      n_st="Ready"
      st_col="$good"
    else
      n_st="NotReady"
      st_col="$bad"
    fi
    printf "  ${muted}│${reset} %-${c1}s ${muted}│${reset} ${st_col}%-${c2}s${reset} ${muted}│${reset} %-${c3}s ${muted}│${reset} %-${c4}s ${muted}│${reset}\n" \
      "$n_name" "$n_st" "$n_role" "$n_ver"
  done < <(kubectl get nodes -o jsonpath='{range .items[*]}{.metadata.name}|{.status.conditions[?(@.type=="Ready")].status}|{.metadata.labels.node-role\.kubernetes\.io/control-plane}|{.status.nodeInfo.kubeletVersion}{"\n"}{end}' 2>/dev/null | sed 's/|true|/|control-plane|/; s/||/|worker|/')
  printf '%s\n' "$sep_bot"

  section "Componentes del curso" "$purple"
  local comp st_c st_l ns_l
  for comp in "${PRODUCTS[@]}"; do
    ns_l="$(comp_namespace "$comp")"
    if healthy "$comp" >/dev/null 2>&1; then
      st_c="$good"; st_l="● OK"
    else
      st_c="$muted"; st_l="○ -"
    fi
    printf '  %-16s  %s%-6s%s  %s(ns %s)%s\n' "$comp" "$st_c" "$st_l" "$reset" "$muted" "$ns_l" "$reset"
  done
}

open_guide() {
  local w="$1" rel="" title=""
  case "$w" in
    00) rel="semana-00-docker"; title="Docker, redes y volúmenes" ;;
    01) rel="semana-01-arquitectura"; title="Arquitectura de Kubernetes" ;;
    02) rel="semana-02-deployments"; title="Deployments y réplicas" ;;
    03) rel="semana-03-networking"; title="Networking, Cilium y Gateway API" ;;
    04) rel="semana-04-storage"; title="Storage, PVC y StatefulSet" ;;
    05) rel="semana-05-seguridad"; title="Seguridad, RBAC y NetworkPolicy" ;;
    06) rel="semana-06-helm"; title="Helm Charts y Helm Test" ;;
    final) rel="proyecto-final"; title="Proyecto Final KubeCafé Express" ;;
  esac
  local url="https://github.com/edwinbermudez91/Fundamentos-Kubernetes/tree/main/$rel"
  local local_readme="$REPO_ROOT/$rel/README.md"
  section "📖 Guía · Semana $w" "$purple"
  field "Tema" "$title"
  field "GitHub" "$url"
  if [[ -f "$local_readme" ]]; then
    field "Local" "$local_readme"
  fi
  if [[ "$w" != "final" && -f "$REPO_ROOT/$rel/2.reto-roto/README.md" ]]; then
    field "Reto roto" "$REPO_ROOT/$rel/2.reto-roto/README.md"
  fi
  echo ""
  echo "  ${muted}Siguiente paso:${reset} bash setup-lab.sh prepare --week $w  ·  verify --week $w"
  if [[ "$INTERACTIVE" == S && -t 0 && -t 1 ]]; then
    if [[ "$(ask_yes_no "  ¿Abrir la guía en el navegador? [s/N]: " "N")" == S ]]; then
      if command -v open >/dev/null 2>&1; then
        open "$url" >/dev/null 2>&1 || true
      elif command -v xdg-open >/dev/null 2>&1; then
        xdg-open "$url" >/dev/null 2>&1 || true
      fi
    fi
  fi
}

# Exporta un informe de diagnóstico completamente saneado (sin nombres de clúster, IPs, rutas ni credenciales).
export_diagnostics() {
  local out="${OUTPUT_FILE:-kubecafe-diagnostico-$(date -u +%Y%m%dT%H%M%SZ).txt}"
  local ok=0 total=0
  PHASE="exportar diagnóstico saneado"
  {
    echo "KubeCafé Lab Manager · Informe de Diagnóstico (saneado)"
    echo "Fecha UTC: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
    echo "Versión script: v$SCRIPT_VERSION"
    echo "Plataforma: $PLATFORM"
    echo "Nota: sin nombres de clúster, IPs, rutas locales, kubeconfigs ni credenciales."
    echo ""
    echo "== Herramientas =="
    for tool in docker kind kubectl helm python3 curl; do
      total=$((total+1))
      if command -v "$tool" >/dev/null 2>&1; then
        ok=$((ok+1))
        local ver
        case "$tool" in
          docker) ver="$(docker --version 2>/dev/null | sed 's/,.*//' || echo ok)" ;;
          kind) ver="$(kind version 2>/dev/null | head -n1 || echo ok)" ;;
          kubectl) ver="$(kubectl version --client 2>/dev/null | head -n1 || echo ok)" ;;
          helm) ver="$(helm version --short 2>/dev/null || echo ok)" ;;
          python3) ver="$(python3 --version 2>/dev/null || echo ok)" ;;
          curl) ver="$(curl --version 2>/dev/null | head -n1 | cut -d' ' -f1-2 || echo ok)" ;;
        esac
        echo "[OK] $tool: $ver"
      else
        echo "[MISSING] $tool"
      fi
    done
    echo ""
    echo "== Recursos Docker =="
    total=$((total+1))
    if docker info >/dev/null 2>&1; then
      ok=$((ok+1))
      echo "[OK] docker-daemon: $(docker info --format 'cpu={{.NCPU}} mem_mib={{.MemTotal}}' 2>/dev/null | awk '{for(i=1;i<=NF;i++){if($i~/^mem_mib=/){split($i,a,"=");printf "mem_mib=%d ",a[2]/1048576}else{printf "%s ",$i}}print ""}')"
    else
      echo "[FAIL] docker-daemon"
    fi
    if [[ "$EXISTS" == S ]]; then
      echo ""
      echo "== Perfil y versiones =="
      connect
      load_plan
      echo "CNI activo: ${CNI:-desconocido}"
      echo "Kubernetes: $K8S_VERSION"
      if [[ "$CNI" == cilium ]]; then
        echo "Cilium: $CILIUM_VERSION | Gateway API: $GATEWAY_VERSION"
      elif [[ "$CNI" == calico ]]; then
        echo "Calico: $CALICO_VERSION"
      fi
      echo "metrics-server: $METRICS_VERSION | Headlamp: $HEADLAMP_VERSION"
      echo ""
      echo "== Estado de componentes =="
      local diag_items=(nodes coredns)
      if [[ "$CNI" == calico ]]; then
        diag_items+=(calico)
      elif [[ "$INSTALL_CILIUM" == S ]]; then
        diag_items+=(cilium)
        if [[ "$INSTALL_LB" == S ]]; then diag_items+=(loadbalancer); fi
      fi
      diag_items+=(metrics-server headlamp "${ADDONS[@]}" "${CLOUD[@]}")
      for item in "${diag_items[@]}"; do
        total=$((total+1))
        if healthy "$item" >/dev/null 2>&1; then
          ok=$((ok+1))
          echo "[OK] $item"
        else
          echo "[SKIP/FAIL] $item"
        fi
      done
    fi
    echo ""
    echo "Resumen: $ok / $total comprobaciones OK"
  } > "$out"
  chmod 600 "$out"
  printf '  %s✓%s  Diagnóstico saneado guardado en: %s\n' "$good" "$reset" "$out"
  progress_bar "$ok" "$total" "comprobaciones OK ($(elapsed))"
}

# Prepara solo los componentes necesarios para una semana específica.
prepare_week() {
  local w="$1" self
  self="$SCRIPT_DIR/$(basename "${BASH_SOURCE[0]}")"
  section "📚 Preparación Semana $w"
  case "$w" in
    00)
      field "Objetivo" "Docker, redes y volúmenes"
      docker info >/dev/null 2>&1 || fail "Inicia Docker."
      echo "  ${good}✓${reset}  Docker Engine disponible"
      echo "  ${good}✓${reset}  BuildKit: $(docker buildx version 2>/dev/null | head -n1 || echo 'nativo')"
      progress_bar 1 1 "Semana 00 lista ($(elapsed))"
      ;;
    01)
      field "Objetivo" "Kind, kubectl, nodos y Headlamp"
      [[ "$EXISTS" == S ]] || fail "Crea primero tu clúster: bash $self create --name $CLUSTER_NAME --profile basico"
      connect; load_plan
      if healthy nodes; then
        echo "  ${good}✓${reset}  Nodos Ready"
      else
        echo "  ${bad}✗${reset}  Nodos aún no están Ready"
      fi
      if healthy coredns; then
        echo "  ${good}✓${reset}  CoreDNS activo"
      else
        echo "  ${bad}✗${reset}  CoreDNS requiere revisión"
      fi
      if healthy headlamp; then
        echo "  ${good}✓${reset}  Headlamp ya instalado y listo (cluster-admin)"
      else
        echo "  ${warning}→${reset}  Instalando Headlamp..."
        bash "$self" install --name "$CLUSTER_NAME" --component headlamp
      fi
      progress_bar 1 1 "Semana 01 lista ($(elapsed))"
      ;;
    02)
      field "Objetivo" "Deployments, réplicas y métricas"
      [[ "$EXISTS" == S ]] || fail "Crea primero tu clúster: bash $self create --name $CLUSTER_NAME"
      connect; load_plan
      if healthy nodes; then
        echo "  ${good}✓${reset}  Nodos Ready"
      fi
      if healthy metrics-server; then
        echo "  ${good}✓${reset}  Metrics Server ya instalado y respondiendo (kubectl top)"
      else
        echo "  ${warning}→${reset}  Instalando Metrics Server..."
        bash "$self" install --name "$CLUSTER_NAME" --component metrics-server
      fi
      progress_bar 1 1 "Semana 02 lista ($(elapsed))"
      ;;
    03)
      field "Objetivo" "Red, LoadBalancer y DNS"
      [[ "$EXISTS" == S ]] || fail "Crea primero tu clúster: bash $self create --name $CLUSTER_NAME --profile completo"
      connect; load_plan
      if [[ "$CNI" == calico ]]; then
        if healthy metallb; then
          echo "  ${good}✓${reset}  Calico y MetalLB configurados."
        else
          echo "  Para usar LoadBalancer con Calico: bash $self install --name $CLUSTER_NAME --component metallb"
        fi
        echo "  Las prácticas con GatewayClass cilium requieren un clúster con Cilium."
      else
        [[ "$INSTALL_CILIUM" == S ]] || fail "Semana 03 requiere Cilium. Usa: bash $self recreate --name $CLUSTER_NAME --profile completo"
        if healthy cilium; then
          echo "  ${good}✓${reset}  Cilium CNI y Gateway API listos"
        else
          echo "  ${warning}→${reset}  Reparando Cilium y Gateway API..."
          bash "$self" repair --name "$CLUSTER_NAME" --component cilium
        fi
        if healthy loadbalancer; then
          echo "  ${good}✓${reset}  LoadBalancer IPPool ya configurado"
        else
          echo "  ${warning}→${reset}  Configurando LoadBalancer IPPool..."
          bash "$self" install --name "$CLUSTER_NAME" --component loadbalancer
        fi
      fi
      progress_bar 1 1 "Semana 03 lista ($(elapsed))"
      ;;
    04)
      field "Objetivo" "StorageClass, PVC y StatefulSet"
      [[ "$EXISTS" == S ]] || fail "Crea primero tu clúster."
      connect; load_plan
      kubectl get sc -o name | grep . >/dev/null || fail "No hay StorageClass configurado."
      echo "  ${good}✓${reset}  StorageClass disponible ($(kubectl get sc -o jsonpath='{.items[0].metadata.name}'))"
      if healthy nodes; then
        echo "  ${good}✓${reset}  Nodos Ready para montar volúmenes"
      fi
      progress_bar 1 1 "Semana 04 lista ($(elapsed))"
      ;;
    05)
      field "Objetivo" "RBAC, NetworkPolicy y Metrics Server"
      [[ "$EXISTS" == S ]] || fail "Crea primero tu clúster."
      connect; load_plan
      if [[ "$CNI" == calico ]]; then
        echo "  ${good}✓${reset}  Calico CNI activo (soporta NetworkPolicy)"
      elif [[ "$INSTALL_CILIUM" == S ]]; then
        echo "  ${good}✓${reset}  Cilium CNI activo (soporta NetworkPolicy)"
      else
        fail "NetworkPolicy requiere Cilium o Calico. Recrea el clúster con --cni cilium o --cni calico."
      fi
      if healthy metrics-server; then
        echo "  ${good}✓${reset}  Metrics Server ya instalado"
      else
        echo "  ${warning}→${reset}  Instalando Metrics Server..."
        bash "$self" install --name "$CLUSTER_NAME" --component metrics-server
      fi
      progress_bar 1 1 "Semana 05 lista ($(elapsed))"
      ;;
    06)
      field "Objetivo" "Helm Charts, lint, template y Helm Test"
      command -v helm >/dev/null || fail "Instala Helm."
      echo "  ${good}✓${reset}  Helm $(helm version --short)"
      if [[ "$EXISTS" == S ]]; then
        connect; load_plan
        echo "  ${good}✓${reset}  Clúster '$CLUSTER_NAME' conectado (CNI: $CNI)"
      fi
      progress_bar 1 1 "Semana 06 lista ($(elapsed))"
      ;;
    final)
      field "Objetivo" "Prometheus, Grafana, Argo CD, Harbor y Trivy"
      [[ "$EXISTS" == S ]] || fail "Crea primero tu clúster con --profile completo."
      connect; load_plan
      local idx
      for idx in "${!PRODUCTS[@]}"; do
        c=${PRODUCTS[idx]}
        [[ "${PRODUCT_TYPE[idx]}" == extra && "${PRODUCT_OWNER[idx]}" == "$c" ]] || continue
        if release_healthy "$c" >/dev/null 2>&1; then
          echo "  ${good}✓${reset}  $c ya instalado y sano"
        else
          echo "  ${warning}→${reset}  Instalando $c..."
          bash "$self" install --name "$CLUSTER_NAME" --component "$c"
        fi
      done
      progress_bar 1 1 "Proyecto Final listo ($(elapsed))"
      ;;
  esac
  printf '\n  %s▸ Siguiente paso:%s  bash setup-lab.sh verify --name %s --week %s\n' "$muted" "$reset" "$CLUSTER_NAME" "$w"
}

# Verifica funcionalmente una semana con recursos temporales autolimpiables.
default_storage_class() {
  kubectl get sc -o jsonpath='{range .items[*]}{.metadata.annotations.storageclass\.kubernetes\.io/is-default-class}{"\n"}{end}' |
    grep -Fx true >/dev/null
}

# WaitForFirstConsumer necesita un Pod para aprovisionar el volumen.
verify_storage() (
  local pvc="kc-pvc-$RANDOM-$$" probe="kc-storage-$RANDOM-$$"
  kubectl create -f - <<EOF || return 1
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: $pvc
spec:
  accessModes: ["ReadWriteOnce"]
  resources:
    requests:
      storage: 100Mi
EOF
  trap 'kubectl delete pvc "$pvc" --ignore-not-found --wait=false' EXIT
  kubectl create -f - <<EOF || return 1
apiVersion: v1
kind: Pod
metadata:
  name: $probe
spec:
  restartPolicy: Never
  containers:
    - name: writer
      image: busybox:1.37
      command: ["sh", "-ec", "echo ok > /data/test && grep -Fx ok /data/test"]
      volumeMounts:
        - {name: data, mountPath: /data}
  volumes:
    - name: data
      persistentVolumeClaim:
        claimName: $pvc
EOF
  trap 'kubectl delete pod/"$probe" pvc/"$pvc" --ignore-not-found --wait=false' EXIT
  kubectl wait --for=jsonpath='{.status.phase}'=Bound "pvc/$pvc" --timeout=90s &&
    kubectl wait --for=jsonpath='{.status.phase}'=Succeeded "pod/$probe" --timeout=90s
)

verify_week() {
  local w="$1" ok=0 total=0
  section "🧪 Verificación funcional · Semana $w"

  chk() {
    local label="$1"; shift
    total=$((total+1))
    if "$@" >/dev/null 2>&1; then
      ok=$((ok+1))
      printf '  %s✓%s  %s\n' "$good" "$reset" "$label"
    else
      printf '  %s✗%s  %s\n' "$bad" "$reset" "$label"
    fi
  }

  case "$w" in
    00)
      local vol="kc-vol-$$" net="kc-net-$$" ctr="kc-ctr-$$"
      cleanup_w0() {
        docker rm -f "$ctr" >/dev/null 2>&1 || true
        docker volume rm "$vol" >/dev/null 2>&1 || true
        docker network rm "$net" >/dev/null 2>&1 || true
        rm -rf "$WORK"
      }
      trap cleanup_w0 EXIT
      chk "Docker Engine activo" docker info
      chk "Crear red bridge temporal" docker network create "$net"
      chk "Crear volumen temporal" docker volume create "$vol"
      chk "Ejecutar contenedor y persistir dato" docker run --rm --name "$ctr" --network "$net" -v "$vol:/data" busybox:1.37 sh -c 'echo ok > /data/test && cat /data/test'
      chk "Leer dato desde volumen" docker run --rm -v "$vol:/data" busybox:1.37 grep -q ok /data/test
      cleanup_w0
      trap 'rm -rf "$WORK"' EXIT
      ;;
    01)
      chk "Nodos Ready" healthy nodes
      chk "CoreDNS OK" healthy coredns
      chk "Headlamp OK" healthy headlamp
      local probe="kc-dns-$RANDOM-$$"
      if kubectl run "$probe" --image=busybox:1.37 --restart=Never --command -- nslookup kubernetes.default.svc.cluster.local >/dev/null 2>&1; then
        chk "Resolución DNS desde Pod" kubectl wait --for=jsonpath='{.status.phase}'=Succeeded "pod/$probe" --timeout=90s
        kubectl delete pod "$probe" --ignore-not-found --wait=false >/dev/null 2>&1 || true
      else
        chk "Resolución DNS desde Pod" false
      fi
      ;;
    02)
      chk "Nodos Ready" healthy nodes
      chk "Metrics Server OK" healthy metrics-server
      chk "CoreDNS OK" healthy coredns
      ;;
    03)
      if [[ "$CNI" == calico ]]; then
        chk "Calico CNI OK" healthy calico
        chk "CoreDNS OK" healthy coredns
        if installed_metallb "$KUBECONFIG"; then
          chk "MetalLB L2 OK" healthy metallb
        else
          echo "  ℹ️  MetalLB es opcional con Calico. Instálalo con --component metallb."
        fi
      else
        chk "Cilium CNI OK" healthy cilium
        chk "Gateway API CRDs" kubectl get crd gateways.gateway.networking.k8s.io httproutes.gateway.networking.k8s.io
        chk "LoadBalancer IPPool OK" healthy loadbalancer
        chk "CoreDNS OK" healthy coredns
      fi
      ;;
    04)
      if default_storage_class; then
        chk "StorageClass por defecto" true
        chk "PVC enlazado y escritura desde Pod" verify_storage
      else
        chk "StorageClass por defecto" false
      fi
      ;;
    05)
      if [[ "$CNI" == calico ]]; then
        chk "Calico (NetworkPolicy) OK" healthy calico
      else
        chk "Cilium (NetworkPolicy) OK" healthy cilium
      fi
      chk "Metrics Server OK" healthy metrics-server
      chk "API RBAC (auth can-i)" kubectl auth can-i get pods
      ;;
    06)
      chk "Helm CLI disponible" helm version --short
      if [[ -d "$REPO_ROOT/semana-06-helm/1.ejemplos/kubecafe-chart" ]]; then
        chk "helm lint kubecafe-chart" helm lint "$REPO_ROOT/semana-06-helm/1.ejemplos/kubecafe-chart"
        chk "helm template kubecafe-chart" helm template demo "$REPO_ROOT/semana-06-helm/1.ejemplos/kubecafe-chart"
      fi
      ;;
    final)
      local extra
      for extra in "${ADDONS[@]}"; do
        chk "$extra OK" healthy "$extra"
      done
      ;;
  esac
  progress_bar "$ok" "$total" "Semana $w verificada ($(elapsed))"
  if (( ok < total )); then
    echo "  ⚠️  Algunas comprobaciones fallaron. Ejecuta: ./setup-lab.sh doctor --name $CLUSTER_NAME"
    exit 1
  fi
  echo "  ${good}🎉 Semana $w lista para la clase.${reset}"
}

helm_pull_cached() {
  local chart="$1" repo="$2" ver="$3" dest_dir="$4"
  local tgz="$dest_dir/$chart-$ver.tgz" cached=""
  if [[ -n "$CACHE_DIR" ]]; then
    mkdir -p "$CACHE_DIR"
    cached="$CACHE_DIR/$chart-$ver.tgz"
    if [[ -s "$cached" ]]; then
      cp "$cached" "$tgz"
      return 0
    fi
  fi
  helm pull "$chart" --repo "$repo" --version "$ver" --destination "$dest_dir"
  if [[ -n "$cached" && -s "$tgz" ]]; then cp "$tgz" "$cached"; fi
}

ensure_namespace() {
  local ns="$1" phase
  phase="$(kubectl get ns "$ns" -o jsonpath='{.status.phase}' 2>/dev/null || true)"
  if [[ "$phase" == Terminating ]]; then
    echo "  ⏳ Esperando a que termine de eliminarse el namespace '$ns'..."
    kubectl wait --for=delete "ns/$ns" --timeout=180s
  fi
  kubectl create namespace "$ns" --dry-run=client -o yaml | kubectl apply -f -
}

delete_namespace_wait() {
  local ns="$1"
  if kubectl get ns "$ns" >/dev/null 2>&1; then
    echo "  ⏳ Eliminando namespace '$ns' (esperando finalización)..."
    kubectl delete ns "$ns" --ignore-not-found --wait=true --timeout=180s || \
      kubectl wait --for=delete "ns/$ns" --timeout=180s || true
  fi
}

access() {
  local has_any=N
  local rows=() cmds=()
  local c1=16 c2=13 c3=16 c4=26
  local sep_top sep_mid sep_bot
  sep_top="  ${muted}┌$(repeat_char '─' $((c1+2)))┬$(repeat_char '─' $((c2+2)))┬$(repeat_char '─' $((c3+2)))┬$(repeat_char '─' $((c4+2)))┐${reset}"
  sep_mid="  ${muted}├$(repeat_char '─' $((c1+2)))┼$(repeat_char '─' $((c2+2)))┼$(repeat_char '─' $((c3+2)))┼$(repeat_char '─' $((c4+2)))┤${reset}"
  sep_bot="  ${muted}└$(repeat_char '─' $((c1+2)))┴$(repeat_char '─' $((c2+2)))┴$(repeat_char '─' $((c3+2)))┴$(repeat_char '─' $((c4+2)))┘${reset}"

  # Cada consola añade sus filas y comandos a las variables locales de access.
  access_headlamp
  access_grafana
  access_argocd
  access_harbor
  access_hubble

  section "Consolas y accesos disponibles" "$accent"
  if [[ "$has_any" == N ]]; then
    echo "  No hay consolas web instaladas todavía. Usa: ./setup-lab.sh install --component headlamp"
    return 0
  fi

  printf '%s\n' "$sep_top"
  printf "  ${muted}│${reset} ${bold}%-${c1}s${reset} ${muted}│${reset} ${bold}%-${c2}s${reset} ${muted}│${reset} ${bold}%-${c3}s${reset} ${muted}│${reset} ${bold}%-${c4}s${reset} ${muted}│${reset}\n" \
    "Consola" "Namespace" "Tipo" "URL / Acceso"
  printf '%s\n' "$sep_mid"
  local row name ns tipo url
  for row in "${rows[@]}"; do
    IFS='|' read -r name ns tipo url <<< "$row"
    printf "  ${muted}│${reset} %-${c1}s ${muted}│${reset} %-${c2}s ${muted}│${reset} %-${c3}s ${muted}│${reset} %-${c4}s ${muted}│${reset}\n" \
      "$name" "$ns" "$tipo" "$url"
  done
  printf '%s\n' "$sep_bot"

  section "Comandos rápidos" "$muted"
  local block
  for block in "${cmds[@]}"; do
    printf '%s\n\n' "$block"
  done
}

uninstall_component() {
  local comp="$1"
  PHASE="desinstalar $comp"
  product_call uninstall "$comp"
  echo "  ${good}✓${reset}  Componente '$comp' desinstalado ($(elapsed))."
}

cloud_ready() {
  local ns="$1" workload
  shift
  for workload in "$@"; do
    ready "$workload" "$ns" || return 1
  done
}

cloud_install() {
  local name="$1" repo="$2" version="$3" ns
  shift 3
  ns=$(comp_namespace "$name")
  PHASE="instalar $name"
  helm_pull_cached "$name" "$repo" "$version" "$WORK"
  helm upgrade --install "$name" "$WORK/$name-$version.tgz" --namespace "$ns" --create-namespace \
    --wait --timeout 7m "$@"
}

cloud_remove() {
  # Mantener el namespace y los recursos que no pertenecen al release.
  local ns remaining
  ns=$(comp_namespace "$1")
  helm uninstall "$1" --namespace "$ns" --ignore-not-found --wait --timeout 5m
  remaining=$(helm list --namespace "$ns" --filter "^$1$" -q)
  [[ -z "$remaining" ]] || fail "Helm aún registra $1 en $ns. Consulta doctor."
}

fetch_metrics_server() {
  fetch "https://github.com/kubernetes-sigs/metrics-server/releases/download/$METRICS_VERSION/components.yaml" "$WORK/metrics.yaml"
}

install_metrics_server() {
  echo ""
  progress_bar 4 5 "Instalando metrics-server y Headlamp"
  echo "📊 Instalando metrics-server para Kind..."
  PHASE="instalar metrics-server"
  kubectl apply -f "$WORK/metrics.yaml"
  kubectl -n kube-system scale deployment metrics-server --replicas=1
  if ! kubectl -n kube-system get deployment metrics-server -o jsonpath='{.spec.template.spec.containers[0].args}' | grep -F -- --kubelet-insecure-tls >/dev/null; then
    kubectl -n kube-system patch deployment metrics-server --type='json' \
    -p='[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}]'
  fi
}

wait_metrics_server() {
  local attempt
  PHASE="validar metrics-server"
  kubectl -n kube-system rollout status deployment/metrics-server --timeout=180s
  kubectl wait --for=condition=Available apiservice/v1beta1.metrics.k8s.io --timeout=120s
  for attempt in {1..24}; do
    if kubectl top nodes --request-timeout=5s; then break; fi
    (( attempt < 24 )) || fail "No hay métricas. Revisa kubectl logs -n kube-system deployment/metrics-server."
    sleep 5
  done
}

uninstall_metrics_server() {
  kubectl -n kube-system delete deployment/metrics-server svc/metrics-server --ignore-not-found >/dev/null 2>&1 || true
  kubectl delete apiservice v1beta1.metrics.k8s.io --ignore-not-found >/dev/null 2>&1 || true
  INSTALL_METRICS=N
  save_plan
}

healthy_metrics_server() {
  ready deployment/metrics-server && kubectl top nodes --request-timeout=10s >/dev/null
}

installed_metrics_server() {
  kubectl --kubeconfig "$1" -n kube-system get deployment metrics-server >/dev/null 2>&1
}

fetch_headlamp() {
  helm_pull_cached headlamp https://kubernetes-sigs.github.io/headlamp/ "$HEADLAMP_VERSION" "$WORK"
}

install_headlamp() {
  local HL_SVC_TYPE
  echo ""
  echo "🖥️  Instalando consola visual Headlamp..."
  PHASE="instalar Headlamp"
  if [[ "$INSTALL_CILIUM" == "S" && "$INSTALL_LB" == "S" ]]; then
    HL_SVC_TYPE="LoadBalancer"
  else
    HL_SVC_TYPE="NodePort"
  fi

  helm upgrade --install headlamp "$WORK/headlamp-$HEADLAMP_VERSION.tgz" --set clusterRoleBinding.clusterRoleName=cluster-admin \
    --namespace kube-system \
    --set service.type="$HL_SVC_TYPE"

  # Limpia el rol anterior de solo lectura si el clúster fue creado con una versión previa.
  kubectl delete clusterrolebinding kubecafe-headlamp-readonly-extras --ignore-not-found >/dev/null 2>&1 || true
  kubectl delete clusterrole kubecafe-headlamp-readonly-extras --ignore-not-found >/dev/null 2>&1 || true

  if [[ "$HL_SVC_TYPE" == LoadBalancer && -n "$(kubectl -n kube-system get svc headlamp -o jsonpath='{.spec.ports[0].nodePort}')" ]]; then
    kubectl patch svc headlamp -n kube-system --type=json \
      -p='[{"op":"replace","path":"/spec/allocateLoadBalancerNodePorts","value":false},{"op":"remove","path":"/spec/ports/0/nodePort"}]'
  fi
  kubectl -n kube-system scale deployment headlamp --replicas=1
  kubectl -n kube-system rollout status deployment/headlamp --timeout=180s
  if [[ "$HL_SVC_TYPE" == LoadBalancer ]]; then
    kubectl -n kube-system wait svc/headlamp --for=jsonpath='{.status.loadBalancer.ingress[0].ip}' --timeout=120s
  fi
}

uninstall_headlamp() {
  helm uninstall headlamp -n kube-system 2>/dev/null || true
  kubectl delete clusterrolebinding kubecafe-headlamp-readonly-extras --ignore-not-found >/dev/null 2>&1 || true
  kubectl delete clusterrole kubecafe-headlamp-readonly-extras --ignore-not-found >/dev/null 2>&1 || true
  kubectl delete clusterrolebinding kubecafe-headlamp-admin --ignore-not-found >/dev/null 2>&1 || true
  INSTALL_HEADLAMP=N
  save_plan
}

access_headlamp() {
  if [[ "$INSTALL_HEADLAMP" == S ]]; then
    has_any=S
    local hl_type hl_ip hl_url
    hl_type="$(kubectl -n kube-system get svc headlamp -o jsonpath='{.spec.type}' 2>/dev/null || echo 'ClusterIP')"
    hl_ip="$(kubectl -n kube-system get svc headlamp -o jsonpath='{.status.loadBalancer.ingress[0].ip}' 2>/dev/null || true)"
    if [[ -n "$hl_ip" ]]; then
      hl_url="http://${hl_ip}"
    else
      hl_url="http://localhost:8080"
    fi
    rows+=("Headlamp|kube-system|${hl_type}|${hl_url}")
    cmds+=("  ${bold}▸ Headlamp${reset} ${muted}(cluster-admin · acceso completo local)${reset}
    Túnel : kubectl --context kind-$CLUSTER_NAME -n kube-system port-forward svc/headlamp 8080:80
    Token : kubectl --context kind-$CLUSTER_NAME -n kube-system create token headlamp --duration=2h")
  fi
}

healthy_headlamp() {
  ready deployment/headlamp && kubectl -n kube-system get svc headlamp >/dev/null 2>&1 &&
    { [[ "$INSTALL_LB" == N ]] || [[ -n "$(kubectl -n kube-system get svc headlamp -o jsonpath='{.status.loadBalancer.ingress[0].ip}')" ]]; }
}

installed_headlamp() {
  kubectl --kubeconfig "$1" -n kube-system get deployment headlamp >/dev/null 2>&1
}

fetch_cilium() {
  mkdir "$WORK/crds"
  for crd in gatewayclasses gateways httproutes referencegrants grpcroutes backendtlspolicies tlsroutes; do
    fetch "https://raw.githubusercontent.com/kubernetes-sigs/gateway-api/$GATEWAY_VERSION/config/crd/standard/gateway.networking.k8s.io_${crd}.yaml" "$WORK/crds/$crd.yaml"
  done
  helm_pull_cached cilium https://helm.cilium.io/ "$CILIUM_VERSION" "$WORK"
}

install_cilium() {
  local API_SERVER_IP replicas CILIUM_ARGS
  echo ""
  PHASE="instalar Gateway API y Cilium"
  progress_bar 3 5 "Instalando Gateway API y Cilium"
  kubectl apply --server-side -f "$WORK/crds"
  API_SERVER_IP="$(kubectl get nodes -l node-role.kubernetes.io/control-plane -o jsonpath='{.items[0].status.addresses[?(@.type=="InternalIP")].address}')"
  [[ -n "$API_SERVER_IP" ]] || fail "El control plane no tiene IP interna."
  CILIUM_ARGS=(
    --namespace kube-system
    --set ipam.mode=kubernetes
    --set kubeProxyReplacement=true
    --set k8sServiceHost="$API_SERVER_IP"
    --set k8sServicePort=6443
    --set gatewayAPI.enabled=true
  )
  if [[ "$INSTALL_LB" == "S" ]]; then
    CILIUM_ARGS+=(--set l2announcements.enabled=true --set externalIPs.enabled=true)
  fi

  # En un solo nodo las dos réplicas del operador competirían por el mismo host.
  if [[ "$WORKER_COUNT" == 0 ]]; then
    CILIUM_ARGS+=(--set operator.replicas=1)
  fi
  if [[ "$NEW" == N ]] && installed_hubble "$KUBECONFIG"; then
    CILIUM_ARGS+=(--set hubble.enabled=true --set hubble.relay.enabled=true --set hubble.ui.enabled=true)
  fi
  helm upgrade --install cilium "$WORK/cilium-$CILIUM_VERSION.tgz" "${CILIUM_ARGS[@]}"

  if [[ "$NEW" == N ]]; then
    replicas=2
    if [[ "$WORKER_COUNT" == 0 ]]; then replicas=1; fi
    kubectl -n kube-system scale deployment cilium-operator --replicas="$replicas"
  fi
  echo "⏳ Esperando a que los nodos y Cilium estén Ready..."
  kubectl -n kube-system rollout status daemonset/cilium --timeout=300s
  kubectl -n kube-system rollout status deployment/cilium-operator --timeout=180s
}

wait_cilium() {
  PHASE="validar GatewayClass de Cilium"
  kubectl wait --for=condition=Accepted gatewayclass/cilium --timeout=120s
}

healthy_cilium() {
  ready daemonset/cilium && ready deployment/cilium-operator &&
    [[ "$(kubectl get gatewayclass cilium --ignore-not-found -o jsonpath='{.status.conditions[?(@.type=="Accepted")].status}' 2>/dev/null)" == True ]]
}

installed_cilium() {
  kubectl --kubeconfig "$1" -n kube-system get daemonset cilium >/dev/null 2>&1
}

fetch_calico() {
  fetch "https://raw.githubusercontent.com/projectcalico/calico/$CALICO_VERSION/manifests/calico.yaml" "$WORK/calico.yaml"
}

install_calico() {
  echo ""
  PHASE="instalar Calico CNI"
  progress_bar 3 5 "Instalando Calico CNI ($CALICO_VERSION)"
  kubectl apply -f "$WORK/calico.yaml"
  echo "⏳ Esperando a que Calico y los nodos estén Ready..."
  kubectl -n kube-system rollout status daemonset/calico-node --timeout=300s
  kubectl -n kube-system rollout status deployment/calico-kube-controllers --timeout=180s
}

healthy_calico() {
  ready daemonset/calico-node && ready deployment/calico-kube-controllers
}

installed_calico() {
  kubectl --kubeconfig "$1" -n kube-system get daemonset calico-node >/dev/null 2>&1
}

docker_pool() {
  docker network inspect kind > "$WORK/network.json"
  python3 - "$WORK/network.json" "$@" <<'PYTHON'
import ipaddress as ip
import json
import sys

with open(sys.argv[1]) as source:
    data = json.load(source)[0]
config = next((c for c in data["IPAM"]["Config"] if "." in c.get("Subnet", "")), None)
if not config:
    sys.exit("No se encontró una subred IPv4 en la red kind.")
net = ip.ip_network(config["Subnet"])
used = {net.network_address, net.broadcast_address}
if config.get("Gateway"):
    used.add(ip.ip_address(config["Gateway"]))
for container in data["Containers"].values():
    if container.get("IPv4Address"):
        used.add(ip.ip_interface(container["IPv4Address"]).ip)

if sys.argv[2:] == ["metallb"]:
    # Mantener separado el tramo alto que usa el perfil Cilium del curso.
    limit = min(net.num_addresses - 72, 4096)
    for start in range(min(200, max(16, limit - 1)), limit):
        if all(net[i] not in used for i in range(start, start + 16)):
            print(f"{net[start]}-{net[start+15]}")
            break
    else:
        sys.exit("No hay un rango libre para MetalLB en la red kind.")
elif len(sys.argv) == 2:
    busy = sorted(addr for addr in used if addr in net)
    gaps = [(int(b)-int(a)-1, b) for a, b in zip(busy, busy[1:])]
    size, upper = max(gaps, default=(0, None))
    if not size:
        sys.exit("No hay direcciones IPv4 libres.")
    end = upper - min(15, max(1, size-40))
    print(net, max(upper-size, end-40), end)
else:
    try:
        start, end = map(ip.IPv4Address, sys.argv[2:])
    except ValueError:
        sys.exit("Introduce direcciones IPv4 válidas.")
    if not (start in net and end in net and start <= end):
        sys.exit(f"El rango debe estar ordenado y dentro de {net}.")
    if any(start <= addr <= end for addr in used):
        sys.exit("El rango incluye una dirección reservada o en uso.")
PYTHON
}

install_loadbalancer() {
  PHASE="calcular el rango de LoadBalancer"
  defaults="$(docker_pool)"
  read -r DOCKER_SUBNET DEFAULT_START DEFAULT_STOP <<< "$defaults"
  if [[ -n "$LB_START" ]]; then
    docker_pool "$LB_START" "$LB_STOP"
  elif [[ "$INTERACTIVE" == N ]]; then
    LB_START=$DEFAULT_START LB_STOP=$DEFAULT_STOP
  else
    echo "🌐 Subred Docker kind: $DOCKER_SUBNET"
    while true; do
      read -r -p "IP inicial [$DEFAULT_START]: " LB_START
      read -r -p "IP final [$DEFAULT_STOP]: " LB_STOP
      LB_START="${LB_START:-$DEFAULT_START}"
      LB_STOP="${LB_STOP:-$DEFAULT_STOP}"
      docker_pool "$LB_START" "$LB_STOP" && break
    done
  fi

  PHASE="aplicar el pool y la política L2"
  kubectl apply -f - <<EOF
apiVersion: cilium.io/v2
kind: CiliumLoadBalancerIPPool
metadata:
  name: kubecafe-docker-pool
spec:
  blocks:
    - start: "${LB_START}"
      stop: "${LB_STOP}"
---
apiVersion: cilium.io/v2alpha1
kind: CiliumL2AnnouncementPolicy
metadata:
  name: kubecafe-l2-policy
spec:
  interfaces:
    - ^eth[0-9]+
  externalIPs: true
  loadBalancerIPs: true
EOF
  kubectl wait --for=condition=cilium.io/PoolConflict=False ciliumloadbalancerippool/kubecafe-docker-pool --timeout=60s
  save_plan
  echo "✅ Pool LoadBalancer configurado: ${LB_START} - ${LB_STOP}"
}

healthy_loadbalancer() {
  kubectl get ciliuml2announcementpolicy kubecafe-l2-policy >/dev/null 2>&1 &&
    [[ "$(kubectl get ciliumloadbalancerippool kubecafe-docker-pool --ignore-not-found -o jsonpath='{.status.conditions[?(@.type=="cilium.io/PoolConflict")].status}' 2>/dev/null)" == False ]]
}

installed_loadbalancer() {
  kubectl --kubeconfig "$1" get ciliumloadbalancerippool kubecafe-docker-pool >/dev/null 2>&1
}

install_prometheus() {
  PHASE="instalar Prometheus y Grafana (kube-prometheus-stack)"
  ensure_namespace "$PROMETHEUS_NS"
  helm repo add prometheus-community https://prometheus-community.github.io/helm-charts >/dev/null 2>&1 || true
  helm repo update prometheus-community >/dev/null
  local g_args=()
  configure_grafana
  helm upgrade --install "$PROMETHEUS_RELEASE" prometheus-community/kube-prometheus-stack \
    --version "$PROMETHEUS_VERSION" \
    --namespace "$PROMETHEUS_NS" \
    --set alertmanager.enabled=false \
    --set prometheus.prometheusSpec.serviceMonitorSelectorNilUsesHelmValues=false \
    "${g_args[@]}" \
    --wait --timeout=300s
  if [[ "$INSTALL_LB" == S ]]; then
    echo "  ${good}✓${reset} Prometheus y Grafana ($PROMETHEUS_VERSION) instalados en '$PROMETHEUS_NS' (Grafana LoadBalancer)."
  else
    echo "  ${good}✓${reset} Prometheus y Grafana ($PROMETHEUS_VERSION) instalados en '$PROMETHEUS_NS' (Grafana NodePort :30300)."
  fi
}

uninstall_prometheus() {
  helm uninstall "$PROMETHEUS_RELEASE" -n "$PROMETHEUS_NS" 2>/dev/null || true
  delete_namespace_wait "$PROMETHEUS_NS"
}

healthy_prometheus() {
  kubectl get ns "$PROMETHEUS_NS" >/dev/null 2>&1 &&
    kubectl -n "$PROMETHEUS_NS" get pods -l app.kubernetes.io/name=prometheus --no-headers 2>/dev/null | grep "Running" >/dev/null
}

installed_prometheus() {
  kubectl --kubeconfig "$1" -n "$PROMETHEUS_NS" get pods -l app.kubernetes.io/name=prometheus --no-headers 2>/dev/null | grep . >/dev/null
}

configure_grafana() {
  # g_args pertenece a install_prometheus, que instala el chart compartido.
  if [[ "$INSTALL_LB" == S ]]; then
    g_args+=(--set grafana.service.type=LoadBalancer)
  else
    g_args+=(--set grafana.service.type=NodePort --set grafana.service.nodePort=30300)
  fi
  g_args+=(--set grafana.adminPassword="${GRAFANA_PASSWORD:-KubeCafe2026!}")
}

install_grafana() {
  install_prometheus
}

uninstall_grafana() {
  uninstall_prometheus
}

access_grafana() {
  if healthy grafana >/dev/null 2>&1; then
    has_any=S
    local g_type g_ip g_url
    g_type="$(kubectl -n "$PROMETHEUS_NS" get svc "${PROMETHEUS_RELEASE}-grafana" -o jsonpath='{.spec.type}' 2>/dev/null || echo 'ClusterIP')"
    g_ip="$(kubectl -n "$PROMETHEUS_NS" get svc "${PROMETHEUS_RELEASE}-grafana" -o jsonpath='{.status.loadBalancer.ingress[0].ip}' 2>/dev/null || true)"
    if [[ -n "$g_ip" ]]; then
      g_url="http://${g_ip}"
    elif [[ "$g_type" == NodePort ]]; then
      g_type="NodePort :30300"
      g_url="http://localhost:3000"
    else
      g_url="http://localhost:3000"
    fi
    rows+=("Grafana|${PROMETHEUS_NS}|${g_type}|${g_url}")
    cmds+=("  ${bold}▸ Grafana${reset} ${muted}(usuario: admin)${reset}
    Túnel : kubectl --context kind-$CLUSTER_NAME -n $PROMETHEUS_NS port-forward svc/${PROMETHEUS_RELEASE}-grafana 3000:80
    Pass  : kubectl --context kind-$CLUSTER_NAME -n $PROMETHEUS_NS get secret ${PROMETHEUS_RELEASE}-grafana -o jsonpath='{.data.admin-password}' | base64 -d; echo")
  fi
}

healthy_grafana() {
  kubectl get ns "$PROMETHEUS_NS" >/dev/null 2>&1 &&
    ready "deployment/${PROMETHEUS_RELEASE}-grafana" "$PROMETHEUS_NS"
}

installed_grafana() {
  kubectl --kubeconfig "$1" -n "$PROMETHEUS_NS" get deployment "${PROMETHEUS_RELEASE}-grafana" >/dev/null 2>&1
}

install_argocd() {
  PHASE="instalar Argo CD"
  local argo_ref="$ARGOCD_VERSION"
  ensure_namespace "$ARGOCD_NS"
  kubectl apply --server-side --force-conflicts -n "$ARGOCD_NS" -f "https://raw.githubusercontent.com/argoproj/argo-cd/${argo_ref}/manifests/install.yaml"
  kubectl -n "$ARGOCD_NS" rollout status deployment/argocd-server --timeout=300s
  if [[ "$INSTALL_LB" == S ]]; then
    kubectl -n "$ARGOCD_NS" patch svc argocd-server --type=merge -p '{"spec":{"type":"LoadBalancer"}}'
    echo "  ${good}✓${reset} Argo CD ($argo_ref) instalado en '$ARGOCD_NS' (LoadBalancer)."
  else
    echo "  ${good}✓${reset} Argo CD ($argo_ref) instalado en '$ARGOCD_NS' (ClusterIP)."
  fi
}

uninstall_argocd() {
  delete_namespace_wait "$ARGOCD_NS"
}

access_argocd() {
  if healthy argocd >/dev/null 2>&1; then
    has_any=S
    local a_type a_ip a_url
    a_type="$(kubectl -n "$ARGOCD_NS" get svc argocd-server -o jsonpath='{.spec.type}' 2>/dev/null || echo 'ClusterIP')"
    a_ip="$(kubectl -n "$ARGOCD_NS" get svc argocd-server -o jsonpath='{.status.loadBalancer.ingress[0].ip}' 2>/dev/null || true)"
    if [[ -n "$a_ip" ]]; then
      a_url="https://${a_ip}"
    else
      a_url="https://localhost:8081"
    fi
    rows+=("Argo CD|${ARGOCD_NS}|${a_type}|${a_url}")
    cmds+=("  ${bold}▸ Argo CD${reset} ${muted}(usuario: admin)${reset}
    Túnel : kubectl --context kind-$CLUSTER_NAME -n $ARGOCD_NS port-forward svc/argocd-server 8081:443
    Pass  : kubectl --context kind-$CLUSTER_NAME -n $ARGOCD_NS get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d; echo")
  fi
}

healthy_argocd() {
  kubectl get ns "$ARGOCD_NS" >/dev/null 2>&1 &&
    ready deployment/argocd-server "$ARGOCD_NS"
}

installed_argocd() {
  kubectl --kubeconfig "$1" -n "$ARGOCD_NS" get deployment argocd-server >/dev/null 2>&1
}

install_harbor() {
  PHASE="instalar Harbor Registry"
  ensure_namespace "$HARBOR_NS"
  helm repo add harbor https://helm.goharbor.io >/dev/null 2>&1 || true
  helm repo update harbor >/dev/null
  local h_args=()
  if [[ "$INSTALL_LB" == S ]]; then
    h_args+=(--set expose.type=loadBalancer --set expose.tls.enabled=false)
  else
    h_args+=(--set expose.type=nodePort --set expose.tls.enabled=false --set expose.nodePort.ports.http.nodePort=30002 --set externalURL="http://harbor.local:30002")
  fi
  helm upgrade --install harbor harbor/harbor \
    --version "$HARBOR_VERSION" \
    --namespace "$HARBOR_NS" \
    "${h_args[@]}" \
    --set harborAdminPassword="${HARBOR_PASSWORD:-Harbor12345}" \
    --set trivy.enabled=true \
    --wait --timeout=420s
  if [[ "$INSTALL_LB" == S ]]; then
    echo "  ${good}✓${reset} Harbor ($HARBOR_VERSION) instalado en '$HARBOR_NS' (LoadBalancer)."
  else
    echo "  ${good}✓${reset} Harbor ($HARBOR_VERSION) instalado en '$HARBOR_NS' (NodePort :30002)."
  fi
}

uninstall_harbor() {
  helm uninstall harbor -n "$HARBOR_NS" 2>/dev/null || true
  delete_namespace_wait "$HARBOR_NS"
}

access_harbor() {
  if healthy harbor >/dev/null 2>&1; then
    has_any=S
    local hb_type hb_ip hb_url
    hb_type="$(kubectl -n "$HARBOR_NS" get svc harbor -o jsonpath='{.spec.type}' 2>/dev/null || echo 'ClusterIP')"
    hb_ip="$(kubectl -n "$HARBOR_NS" get svc harbor -o jsonpath='{.status.loadBalancer.ingress[0].ip}' 2>/dev/null || true)"
    if [[ -n "$hb_ip" ]]; then
      hb_url="http://${hb_ip}"
    elif [[ "$hb_type" == NodePort ]]; then
      hb_type="NodePort :30002"
      hb_url="http://harbor.local:30002"
    else
      hb_url="http://localhost:30002"
    fi
    rows+=("Harbor Registry|${HARBOR_NS}|${hb_type}|${hb_url}")
    cmds+=("  ${bold}▸ Harbor Registry${reset} ${muted}(usuario: admin)${reset}
    Túnel : kubectl --context kind-$CLUSTER_NAME -n $HARBOR_NS port-forward svc/harbor 30002:80
    Pass  : kubectl --context kind-$CLUSTER_NAME -n $HARBOR_NS get secret harbor-core -o jsonpath='{.data.HARBOR_ADMIN_PASSWORD}' | base64 -d; echo")
  fi
}

healthy_harbor() {
  kubectl get ns "$HARBOR_NS" >/dev/null 2>&1 &&
    ready deployment/harbor-core "$HARBOR_NS"
}

installed_harbor() {
  kubectl --kubeconfig "$1" -n "$HARBOR_NS" get deployment harbor-core >/dev/null 2>&1
}

install_trivy() {
  PHASE="instalar Trivy Operator (acotado al namespace default)"
  ensure_namespace "$TRIVY_NS"
  helm repo add aqua https://aquasecurity.github.io/helm-charts/ >/dev/null 2>&1 || true
  helm repo update aqua >/dev/null
  helm upgrade --install trivy-operator aqua/trivy-operator \
    --version "$TRIVY_VERSION" \
    --namespace "$TRIVY_NS" \
    --set targetNamespaces="default" \
    --set trivy.ignoreUnfixed=true \
    --set nodeCollector.tolerations[0].key="node-role.kubernetes.io/control-plane" \
    --set nodeCollector.tolerations[0].operator="Exists" \
    --set nodeCollector.tolerations[0].effect="NoSchedule" \
    --wait --timeout=300s
  echo "  ${good}✓${reset} Trivy Operator ($TRIVY_VERSION) instalado en '$TRIVY_NS' (escaneará namespace 'default')."
}

uninstall_trivy() {
  helm uninstall trivy-operator -n "$TRIVY_NS" 2>/dev/null || true
  delete_namespace_wait "$TRIVY_NS"
}

healthy_trivy() {
  kubectl get ns "$TRIVY_NS" >/dev/null 2>&1 &&
    ready deployment/trivy-operator "$TRIVY_NS"
}

installed_trivy() {
  kubectl --kubeconfig "$1" -n "$TRIVY_NS" get deployment trivy-operator >/dev/null 2>&1
}

configure_hubble() {
  local enabled="$1"
  helm_pull_cached cilium https://helm.cilium.io/ "$CILIUM_VERSION" "$WORK"
  helm upgrade cilium "$WORK/cilium-$CILIUM_VERSION.tgz" --namespace kube-system --reuse-values \
    --set hubble.enabled=true --set hubble.relay.enabled="$enabled" --set hubble.ui.enabled="$enabled" \
    --wait --timeout 5m
}

install_hubble() { configure_hubble true; }

uninstall_hubble() {
  local remaining
  remaining=$(kubectl -n kube-system get deployment hubble-ui hubble-relay --ignore-not-found -o name)
  if [[ -n "$remaining" ]]; then
    configure_hubble false
    kubectl -n kube-system wait --for=delete deployment/hubble-ui deployment/hubble-relay --timeout=90s
  fi
}

access_hubble() {
  if healthy hubble >/dev/null 2>&1; then
    has_any=S
    rows+=("Hubble UI|kube-system|ClusterIP|http://localhost:12000")
    cmds+=("  Hubble UI · kubectl --context kind-$CLUSTER_NAME -n kube-system port-forward svc/hubble-ui 12000:80")
  fi
}

installed_hubble() {
  kubectl --kubeconfig "$1" -n kube-system get deployment/hubble-ui >/dev/null 2>&1
}

healthy_hubble() {
  cloud_ready kube-system deployment/hubble-ui deployment/hubble-relay
}

install_loki() {
  cloud_install loki https://grafana-community.github.io/helm-charts "$LOKI_VERSION" \
    --set loki.storage.type=filesystem \
    --set loki.useTestSchema=true \
    --set loki.auth_enabled=false \
    --set loki.commonConfig.replication_factor=1 \
    --set chunksCache.enabled=false \
    --set resultsCache.enabled=false \
    --set gateway.enabled=false \
    --set lokiCanary.enabled=false \
    --set test.enabled=false \
    --set singleBinary.persistence.enabled=false \
    --set singleBinary.replicas=1 \
    --set read.replicas=0 \
    --set write.replicas=0 \
    --set backend.replicas=0
}

uninstall_loki() {
  cloud_remove loki
}

installed_loki() {
  kubectl --kubeconfig "$1" -n loki get statefulset/loki >/dev/null 2>&1
}

healthy_loki() {
  cloud_ready loki statefulset/loki
}

install_tempo() {
  cloud_install tempo https://grafana-community.github.io/helm-charts "$TEMPO_VERSION"
}

uninstall_tempo() {
  cloud_remove tempo
}

installed_tempo() {
  kubectl --kubeconfig "$1" -n tempo get statefulset/tempo >/dev/null 2>&1
}

healthy_tempo() {
  cloud_ready tempo statefulset/tempo
}

install_alloy() {
  # Solo los Pods de default que opten explícitamente por enviar logs.
  cat > "$WORK/alloy.yaml" <<'YAML'
controller:
  type: deployment
  replicas: 1
rbac:
  namespaces: [default]
  rules:
    - apiGroups: [""]
      resources: ["pods", "pods/log"]
      verbs: ["get", "list", "watch"]
alloy:
  extraPorts:
    - name: otlp-http
      port: 4318
      targetPort: 4318
      protocol: TCP
  configMap:
    content: |
      discovery.kubernetes "lab" {
        role = "pod"
        namespaces {
          names = ["default"]
        }
        selectors {
          role = "pod"
          label = "kubecafe.io/logs=true"
        }
      }
      discovery.relabel "pods" {
        targets = discovery.kubernetes.lab.targets
        rule {
          source_labels = ["__meta_kubernetes_pod_name"]
          target_label = "pod"
        }
        rule {
          source_labels = ["__meta_kubernetes_pod_container_name"]
          target_label = "container"
        }
      }
      loki.source.kubernetes "pods" {
        targets = discovery.relabel.pods.output
        forward_to = [loki.write.lab.receiver]
      }
      loki.write "lab" {
        endpoint {
          url = "http://loki.loki.svc:3100/loki/api/v1/push"
        }
      }
      otelcol.receiver.otlp "lab" {
        http {
          endpoint = "0.0.0.0:4318"
        }
        output {
          traces = [otelcol.exporter.otlp.lab.input]
        }
      }
      otelcol.exporter.otlp "lab" {
        client {
          endpoint = "tempo.tempo.svc:4317"
          tls {
            insecure = true
          }
        }
      }
YAML
  cloud_install alloy https://grafana.github.io/helm-charts "$ALLOY_VERSION" -f "$WORK/alloy.yaml"
}

uninstall_alloy() {
  cloud_remove alloy
}

installed_alloy() {
  kubectl --kubeconfig "$1" -n alloy get deployment/alloy >/dev/null 2>&1
}

healthy_alloy() {
  cloud_ready alloy deployment/alloy
}

install_cert_manager() {
  cloud_install cert-manager https://charts.jetstack.io "$CERT_MANAGER_VERSION" --set crds.enabled=true
}

uninstall_cert_manager() {
  cloud_remove cert-manager
}

installed_cert_manager() {
  kubectl --kubeconfig "$1" -n cert-manager get deployment/cert-manager >/dev/null 2>&1
}

healthy_cert_manager() {
  cloud_ready cert-manager deployment/cert-manager deployment/cert-manager-webhook deployment/cert-manager-cainjector
}

install_kyverno() {
  cloud_install kyverno https://kyverno.github.io/kyverno "$KYVERNO_VERSION"
}

uninstall_kyverno() {
  cloud_remove kyverno
}

installed_kyverno() {
  kubectl --kubeconfig "$1" -n kyverno get deployment/kyverno-admission-controller >/dev/null 2>&1
}

healthy_kyverno() {
  cloud_ready kyverno deployment/kyverno-admission-controller deployment/kyverno-background-controller deployment/kyverno-cleanup-controller deployment/kyverno-reports-controller
}

install_keda() {
  cloud_install keda https://kedacore.github.io/charts "$KEDA_VERSION"
}

uninstall_keda() {
  cloud_remove keda
}

installed_keda() {
  kubectl --kubeconfig "$1" -n keda get deployment/keda-operator >/dev/null 2>&1
}

healthy_keda() {
  cloud_ready keda deployment/keda-operator deployment/keda-operator-metrics-apiserver deployment/keda-admission-webhooks
}

install_argo_rollouts() {
  cloud_install argo-rollouts https://argoproj.github.io/argo-helm "$ARGO_ROLLOUTS_VERSION"
}

uninstall_argo_rollouts() {
  cloud_remove argo-rollouts
}

installed_argo_rollouts() {
  kubectl --kubeconfig "$1" -n argo-rollouts get deployment/argo-rollouts >/dev/null 2>&1
}

healthy_argo_rollouts() {
  cloud_ready argo-rollouts deployment/argo-rollouts
}

install_metallb() {
  local range attempt output
  range=$(kubectl -n metallb-system get ipaddresspool kubecafe -o jsonpath='{.spec.addresses[0]}' 2>/dev/null || true)
  if [[ -z "$range" ]]; then range=$(docker_pool metallb); fi
  cloud_install metallb https://metallb.github.io/metallb "$METALLB_VERSION" --set frrk8s.enabled=false --set speaker.ignoreExcludeLB=true
  cat > "$WORK/metallb-pool.yaml" <<EOF
apiVersion: metallb.io/v1beta1
kind: IPAddressPool
metadata:
  name: kubecafe
  namespace: metallb-system
spec:
  addresses: ["$range"]
---
apiVersion: metallb.io/v1beta1
kind: L2Advertisement
metadata:
  name: kubecafe
  namespace: metallb-system
spec:
  ipAddressPools: [kubecafe]
EOF
  # Helm puede terminar antes de que el webhook acepte conexiones al reinstalar.
  for attempt in {1..10}; do
    if output=$(kubectl apply -f "$WORK/metallb-pool.yaml" 2>&1); then
      printf '%s\n' "$output"
      return 0
    fi
    printf '%s\n' "$output" >&2
    if [[ "$output" != *"failed calling webhook"*"metallb.io"* ]] ||
        [[ "$output" != *"connection refused"* && "$output" != *"no endpoints available"* ]]; then
      return 1
    fi
    (( attempt < 10 )) || return 1
    sleep 3
  done
}

uninstall_metallb() {
  if ! installed_metallb "$KUBECONFIG"; then return 0; fi
  kubectl -n metallb-system delete l2advertisement/kubecafe ipaddresspool/kubecafe --ignore-not-found
  cloud_remove metallb
}

installed_metallb() {
  kubectl --kubeconfig "$1" -n metallb-system get deployment/metallb-controller >/dev/null 2>&1
}

healthy_metallb() {
  cloud_ready metallb-system deployment/metallb-controller daemonset/metallb-speaker &&
    kubectl -n metallb-system get ipaddresspool/kubecafe l2advertisement/kubecafe >/dev/null
}

install_cloudnative_pg() {
  cloud_install cloudnative-pg https://cloudnative-pg.github.io/charts "$CLOUDNATIVE_PG_VERSION"
}

uninstall_cloudnative_pg() {
  cloud_remove cloudnative-pg
}

installed_cloudnative_pg() {
  kubectl --kubeconfig "$1" -n cnpg-system get deployment/cloudnative-pg >/dev/null 2>&1
}

healthy_cloudnative_pg() {
  cloud_ready cnpg-system deployment/cloudnative-pg
}

clean_week() {
  local w="$1"
  PHASE="limpiar recursos temporales de la semana $w"
  section "Limpieza · Semana $w" "$purple"
  if [[ "$w" == "00" ]]; then
    local nets vols
    nets="$(docker network ls --filter "name=^kc-net-" -q 2>/dev/null || true)"
    vols="$(docker volume ls --filter "name=^kc-vol-" -q 2>/dev/null || true)"
    if [[ -n "$nets" ]]; then
      while IFS= read -r id; do
        if [[ -n "$id" ]]; then docker network rm "$id" >/dev/null 2>&1 || true; fi
      done <<< "$nets"
    fi
    if [[ -n "$vols" ]]; then
      while IFS= read -r id; do
        if [[ -n "$id" ]]; then docker volume rm "$id" >/dev/null 2>&1 || true; fi
      done <<< "$vols"
    fi
    echo "  ${good}✓${reset}  Redes y volúmenes temporales Docker (kc-*) limpiados."
    return 0
  fi
  if [[ "$w" == "06" ]]; then
    echo "  ${good}✓${reset}  Semana 06 no deja recursos temporales locales."
    return 0
  fi
  local pods pvcs
  pods="$(kubectl -n default get pods --no-headers -o custom-columns=:metadata.name 2>/dev/null | grep -E '^(kc-dns-|kc-storage-|kubecafe-check-)' || true)"
  if [[ -n "$pods" ]]; then
    while IFS= read -r p; do
      if [[ -n "$p" ]]; then kubectl -n default delete pod "$p" --ignore-not-found --wait=false >/dev/null 2>&1 || true; fi
    done <<< "$pods"
  fi
  pvcs="$(kubectl -n default get pvc --no-headers -o custom-columns=:metadata.name 2>/dev/null | grep -E '^kc-pvc-' || true)"
  if [[ -n "$pvcs" ]]; then
    while IFS= read -r p; do
      if [[ -n "$p" ]]; then kubectl -n default delete pvc "$p" --ignore-not-found --wait=false >/dev/null 2>&1 || true; fi
    done <<< "$pvcs"
  fi
  echo "  ${good}✓${reset}  Recursos temporales (kc-dns-*, kc-storage-*, kubecafe-check-*, kc-pvc-*) limpiados en 'default'."
}

for cmd in docker kind kubectl helm; do
  command -v "$cmd" >/dev/null || fail "Instala $cmd y comprueba el PATH."
done
export KIND_EXPERIMENTAL_PROVIDER=docker
resources="$(docker info --format '{{.NCPU}} {{.MemTotal}}')" || fail "Inicia Docker y revisa docker context show."
read -r cpu ram <<< "$resources"
if [[ "$ACTION" != menu || ! -t 0 || ! -t 1 || "${KUBECAFE_IN_MENU:-0}" == 1 ]]; then
  printf '  %s✓%s  Docker disponible · %s CPU · %s MiB RAM\n' "$good" "$reset" "$cpu" "$((ram / 1048576))"
fi
if (( cpu < 2 || ram < 4000000000 )); then
  echo "⚠️ Se recomiendan al menos 2 CPU y 4 GB de RAM. Elige 0 workers para reducir el consumo."
fi
kind_info="$(kind version)"
client_info="$(kubectl version --client)"
helm_info="$(helm version --short)"

EXISTING_CLUSTERS="$(run_kind get clusters)"
LEGACY_MENU=N
if [[ "$ACTION" == menu-v1.2 ]]; then
  LEGACY_MENU=S
  menu_v12
elif [[ "$ACTION" == menu ]]; then
  if [[ -t 0 && -t 1 && "${KUBECAFE_IN_MENU:-0}" != 1 ]]; then
    SCRIPT_SELF="$SCRIPT_DIR/$(basename "${BASH_SOURCE[0]}")"
    while true; do
      rc=0
      KUBECAFE_IN_MENU=1 KUBECAFE_NO_UPDATE_CHECK=1 bash "$SCRIPT_SELF" menu || rc=$?
      if [[ "$rc" == 10 ]]; then
        break
      fi
      if [[ "$rc" == 11 ]]; then
        EXISTING_CLUSTERS="$(run_kind get clusters)"
        printf '\n'
        continue
      fi
      printf '\n  %s%s%s\n' "$muted" "$(repeat_char '─' 48)" "$reset"
      if [[ "$rc" == 0 ]]; then
        printf '  %s✓%s  Operación finalizada.\n' "$good" "$reset"
      else
        printf '  %s⚠%s  La operación terminó con errores.\n' "$warning" "$reset"
      fi
      ans=""
      read -r -p "  ${bold}Pulsa Enter para volver al menú (o q para salir) ›${reset} " ans || break
      case "$ans" in
        q|Q|0|salir|exit) break ;;
      esac
      EXISTING_CLUSTERS="$(run_kind get clusters)"
      printf '\n'
    done
    exit 0
  fi
  menu
fi
[[ "$CLUSTER_NAME" =~ ^[a-z0-9]([a-z0-9-]*[a-z0-9])?$ ]] || fail "Nombre inválido."
EXISTS=N
if grep -Fxq -- "$CLUSTER_NAME" <<< "$EXISTING_CLUSTERS"; then EXISTS=S; fi
if [[ "$ACTION" != create && "$ACTION" != recreate && -n "$PROFILE$CNI$WORKER_COUNT$INSTALL_CILIUM$INSTALL_LB$INSTALL_METRICS$INSTALL_HEADLAMP$LB_START$LB_STOP" ]]; then
  fail "Las opciones del perfil son exclusivas de create y recreate."
fi
if [[ "$ACTION" != install && "$ACTION" != repair && "$ACTION" != uninstall && "$ACTION" != verify && -n "$COMPONENT" ]]; then
  fail "--component requiere install, repair, verify o uninstall."
fi
if [[ ( "$ACTION" == prepare || "$ACTION" == clean || "$ACTION" == guide ) && -z "$WEEK" ]]; then
  fail "$ACTION requiere --week (00, 01, 02, 03, 04, 05, 06 o final)."
fi
if [[ "$ACTION" == doctor ]]; then
  section "Herramientas"
  field "Plataforma" "$PLATFORM"
  field "Kind" "${kind_info#kind }"
  field "kubectl" "$(printf '%s' "$client_info" | sed -n '1s/^Client Version: //p')"
  field "Helm" "$helm_info"
fi
if [[ "$DRY" == S ]]; then section "Simulación · Sin cambios"; else section "Operación"; fi
field "Acción" "$ACTION"
field "Clúster" "$CLUSTER_NAME"
if [[ -n "$WEEK" ]]; then field "Semana" "$WEEK"; fi
if [[ "$EXISTS" == S ]]; then field "Estado" "Ya existe"; else field "Estado" "No existe"; fi
case "$ACTION" in
  create|recreate) profile ;;
  verify)
    if [[ -n "$COMPONENT" ]]; then
      [[ -z "$WEEK" ]] || fail "No combines --week y --component."
      product_plan "$COMPONENT"
    fi ;;
  install|repair|uninstall)
    [[ -z "$WEEK" ]] || fail "--week no corresponde a $ACTION."
    if [[ -z "$STACK" ]]; then product_plan "$COMPONENT"; fi ;;
esac
if [[ "$ACTION" != create && "$ACTION" != export-diagnostics && "$ACTION" != guide && "$WEEK" != "00" && "$WEEK" != "06" && "$EXISTS" == N ]]; then
  fail "No existe $CLUSTER_NAME. Consulta kind get clusters."
fi
if [[ -n "$STACK" || "$ACTION" == resources ]]; then
  umask 077
  WORK="$(mktemp -d "${TMPDIR:-/tmp}/kubecafe.XXXXXXXX")"
  trap 'rm -rf "$WORK"' EXIT
  connect
  load_plan
  run_stack
  exit 0
fi
if [[ "$DRY" == S ]]; then
  section "Al ejecutar sin --dry-run"
  case "$ACTION" in
    create)
      if [[ "$EXISTS" == S ]]; then
        echo "  Se comparará el perfil con el clúster actual."
        echo "  Si difieren, el proceso se detendrá sin reemplazarlo."
      else
        echo "  Se creará el clúster y se verificará CoreDNS."
      fi ;;
    recreate|delete) echo "  Se pedirá confirmar el borrado de $CLUSTER_NAME." ;;
    install|repair) echo "  Se revisará $COMPONENT y se actuará solo si hace falta." ;;
    uninstall)
      echo "  Se retirarán los siguientes componentes sin eliminar el clúster."
      release_members "$COMPONENT" | sed 's/^/    - /' ;;
    prepare) echo "  Se prepararán los componentes necesarios para la semana $WEEK." ;;
    clean) echo "  Se limpiarán los recursos temporales de la semana $WEEK sin borrar el clúster." ;;
    guide) echo "  Se mostrará la guía, el reto y los enlaces de la semana $WEEK." ;;
    export-diagnostics) echo "  Se generará un informe de diagnóstico saneado (sin credenciales ni IPs)." ;;
    verify)
      if [[ -n "$COMPONENT" ]]; then
        echo "  Se comprobará $COMPONENT y sus dependencias."
      elif [[ -n "$WEEK" ]]; then
        echo "  Se verificarán los requisitos de la semana $WEEK con recursos temporales."
      else
        echo "  Se verificarán los componentes y el DNS desde un Pod temporal."
      fi ;;
    doctor) echo "  Se revisarán los componentes y se sugerirán reparaciones." ;;
    status) echo "  Se mostrarán los nodos y los servicios." ;;
    access|headlamp) echo "  Se mostrarán las instrucciones de acceso a las consolas instaladas." ;;
  esac
  printf '\n'
  exit 0
fi

if [[ "$ACTION" == guide ]]; then
  open_guide "$WEEK"
  exit 0
fi

if [[ "$ACTION" == delete ]]; then confirm_delete "$CLUSTER_NAME"; fi
umask 077
WORK="$(mktemp -d "${TMPDIR:-/tmp}/kubecafe.XXXXXXXX")"
trap 'rm -rf "$WORK"' EXIT
LOG_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/kubecafe"
mkdir -p "$LOG_DIR"
LOG="$(mktemp "$LOG_DIR/$CLUSTER_NAME-$ACTION.XXXXXXXX")"
if [[ "$ACTION" == doctor ]]; then printf '  Registro: %s\n' "$LOG"; fi
exec > >(tee -a "$LOG") 2>&1
echo "$(date -u) · v$SCRIPT_VERSION · $ACTION $CLUSTER_NAME $COMPONENT $WEEK" >> "$LOG"

if [[ "$ACTION" == export-diagnostics ]]; then
  export_diagnostics
  exit 0
fi

if [[ "$ACTION" == prepare ]]; then
  prepare_week "$WEEK"
  exit 0
fi

if [[ "$ACTION" == clean ]]; then
  if [[ "$WEEK" != "00" && "$WEEK" != "06" ]]; then connect; fi
  clean_week "$WEEK"
  exit 0
fi

if [[ "$ACTION" == delete ]]; then
  PHASE="eliminar el clúster"
  run_kind delete cluster --name "$CLUSTER_NAME"
  echo "  ✓  Clúster $CLUSTER_NAME eliminado ($(elapsed))."
  exit 0
fi

NEW=N
if [[ "$ACTION" == recreate || "$EXISTS" == N ]]; then
  if [[ "$ACTION" == verify && ( "$WEEK" == "00" || "$WEEK" == "06" ) ]]; then
    verify_week "$WEEK"
    exit 0
  fi
  NEW=S
else
  connect
  requested="$WORKER_COUNT:$INSTALL_CILIUM:$INSTALL_LB:$INSTALL_METRICS:$INSTALL_HEADLAMP"
  requested_start=$LB_START requested_stop=$LB_STOP
  load_plan
  case "$ACTION" in
    install|repair|uninstall) check_product_plan "$COMPONENT" ;;
  esac
  case "$ACTION" in
    catalog) show_catalog live; exit 0 ;;
    status) status_table; exit 0 ;;
    access) access; exit 0 ;;
    headlamp)
      [[ "$INSTALL_HEADLAMP" == S ]] || fail "Usa install --component headlamp."
      access; exit 0 ;;
    uninstall)
      if [[ "$INTERACTIVE" == S ]]; then
        if [[ "$(ask_yes_no "¿Confirmas desinstalar '$(release_members "$COMPONENT" | paste -sd ' ' -)' de '$CLUSTER_NAME'? [s/N]: " "N")" != S ]]; then
          echo "Operación cancelada."
          exit 0
        fi
      fi
      uninstall_component "$COMPONENT"
      exit 0 ;;
    doctor) diagnose; exit 0 ;;
    verify)
      if [[ -n "$COMPONENT" ]]; then
        check_product_plan "$COMPONENT"
        product_id=$(product_index "$COMPONENT")
        for dep in ${PRODUCT_DEPS[product_id]} "$COMPONENT"; do
          release_healthy "$dep" || fail "$dep no está disponible. Consulta doctor."
          field "$dep" "OK"
        done
        exit 0
      fi
      if [[ -n "$WEEK" ]]; then
        verify_week "$WEEK"
        exit 0
      fi
      diagnose
      PHASE="verificar DNS desde un Pod temporal"
      probe="kubecafe-check-$RANDOM-$$"
      kubectl run "$probe" --image=busybox:1.37 --restart=Never --command -- nslookup kubernetes.default.svc.cluster.local
      trap 'kubectl delete pod "$probe" --ignore-not-found --wait=false >/dev/null || true; rm -rf "$WORK"' EXIT
      kubectl wait --for=jsonpath='{.status.phase}'=Succeeded "pod/$probe" --timeout=120s
      kubectl logs "$probe"
      echo "  ✓  Verificación completada ($(elapsed))."
      exit 0 ;;
    create)
      if [[ "$requested" != "$WORKER_COUNT:$INSTALL_CILIUM:$INSTALL_LB:$INSTALL_METRICS:$INSTALL_HEADLAMP" ||
            ( -n "$requested_start" && "$requested_start:$requested_stop" != "$LB_START:$LB_STOP" ) ]]; then
        fail "Perfil diferente. Usa install para añadir componentes o recreate para cambiar la topología."
      fi
      echo "El clúster ya existe. Verificando sin modificarlo."
      diagnose
      exit 0 ;;
  esac
  ensure_dependencies "$COMPONENT"
  product_id=$(product_index "$COMPONENT")
  if [[ "${PRODUCT_TYPE[product_id]}" == extra || "${PRODUCT_TYPE[product_id]}" == cloud ]]; then
    if [[ "$ACTION" == install ]] && release_healthy "$COMPONENT"; then
      echo "$COMPONENT ya funciona. Sin cambios."
      exit 0
    fi
    product_call install "$COMPONENT"
    echo "  ${good}✓${reset}  $COMPONENT listo ($(elapsed))."
    exit 0
  fi
  case "$COMPONENT" in
    loadbalancer) INSTALL_LB=S ;;
    metrics-server) INSTALL_METRICS=S ;;
    headlamp) INSTALL_HEADLAMP=S ;;
  esac
  if healthy "$COMPONENT"; then
    echo "$COMPONENT ya funciona. Sin cambios."
    exit 0
  fi
fi

# Separar el perfil deseado de los componentes que necesitan trabajo.
DO_CILIUM=N DO_CALICO=N DO_LB=N DO_METRICS=N DO_HEADLAMP=N
if [[ "$NEW" == S ]]; then
  DO_CILIUM=$INSTALL_CILIUM DO_LB=$INSTALL_LB DO_METRICS=$INSTALL_METRICS DO_HEADLAMP=$INSTALL_HEADLAMP
  if [[ "$CNI" == calico ]]; then DO_CALICO=S; fi
else
  case "$COMPONENT" in
    metrics-server) DO_METRICS=S ;;
    headlamp) DO_HEADLAMP=S ;;
    cilium) DO_CILIUM=S ;;
    calico) DO_CALICO=S ;;
    loadbalancer)
      DO_LB=S DO_CILIUM=S DO_HEADLAMP=$INSTALL_HEADLAMP ;;
  esac
fi

# Descarga los componentes seleccionados antes de tocar el clúster anterior.
PHASE="preparar las dependencias"
if [[ "$DO_CILIUM" == S || "$DO_CALICO" == S || "$DO_METRICS" == S ]]; then
  command -v curl >/dev/null || fail "Instala curl para descargar los manifiestos."
fi
echo "📦 Verificando las descargas necesarias..."
progress_bar 1 5 "Descargando manifiestos y charts"
KIND_CFG="$WORK/kind.yaml"
fetch() {
  local url="$1" dest="$2" cached=""
  if [[ -n "$CACHE_DIR" ]]; then
    mkdir -p "$CACHE_DIR"
    cached="$CACHE_DIR/$(basename "$dest")"
    if [[ -s "$cached" ]]; then
      cp "$cached" "$dest"
      return 0
    fi
  fi
  curl -fsSL --retry 3 --connect-timeout 15 --max-time 120 "$url" -o "$dest"
  if [[ -n "$cached" ]]; then cp "$dest" "$cached"; fi
}
if [[ "$DO_LB" == S ]]; then
  python3 -c 'import ipaddress' || fail "Instala Python 3 para calcular el rango IPv4."
fi
if [[ "$DO_CILIUM" == S ]]; then
  fetch_cilium
fi
if [[ "$DO_CALICO" == S ]]; then
  fetch_calico
fi
if [[ "$DO_METRICS" == S ]]; then
  fetch_metrics_server
fi
if [[ "$DO_HEADLAMP" == S ]]; then
  fetch_headlamp
fi
if [[ "$NEW" == S ]]; then
  docker image inspect "$NODE_IMAGE" >/dev/null 2>&1 || docker pull "$NODE_IMAGE"

  cat > "$KIND_CFG" <<EOF
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
EOF

  if [[ "$CNI" == cilium ]]; then
    cat >> "$KIND_CFG" <<EOF
networking:
  disableDefaultCNI: true
  kubeProxyMode: "none"
EOF
  elif [[ "$CNI" == calico ]]; then
    cat >> "$KIND_CFG" <<EOF
networking:
  disableDefaultCNI: true
  podSubnet: "192.168.0.0/16"
EOF
  fi

  cat >> "$KIND_CFG" <<EOF
nodes:
  - role: control-plane
EOF

  for ((i = 1; i <= WORKER_COUNT; i++)); do
    echo "  - role: worker" >> "$KIND_CFG"
  done

  echo ""
  if [[ "$ACTION" == recreate ]]; then
    PHASE="recrear el clúster"
    confirm_delete "$CLUSTER_NAME"
    run_kind delete cluster --name "$CLUSTER_NAME"
  fi
  PHASE="crear el clúster"
  progress_bar 2 5 "Creando clúster Kind"
  echo "🔨 Creando clúster Kind '$CLUSTER_NAME' (1 control-plane + $WORKER_COUNT worker(s))..."
  run_kind create cluster --name "$CLUSTER_NAME" --config "$KIND_CFG" --image "$NODE_IMAGE"
  connect
fi
# Registrar la intención antes del despliegue para diagnosticar instalaciones interrumpidas.
PHASE="guardar el perfil del laboratorio"
save_plan

# 4. Instalar Gateway API CRDs + Cilium
if [[ "$DO_CILIUM" == S ]]; then
  install_cilium
fi

# 4b. Instalar Calico CNI (sin LoadBalancer de Cilium ni Gateway API)
if [[ "$DO_CALICO" == S ]]; then
  install_calico
fi

if [[ "$NEW" == S || "$DO_CILIUM" == S || "$DO_CALICO" == S ]]; then
  PHASE="validar los nodos y CoreDNS"
  kubectl wait --for=condition=Ready nodes --all --timeout=120s
  kubectl -n kube-system rollout status deployment/coredns --timeout=180s
  if [[ "$INSTALL_CILIUM" == S ]]; then
    wait_cilium
  fi
fi

# 5. Usar el CIDR real y excluir direcciones ocupadas en la red de Docker.
if [[ "$DO_LB" == S ]]; then
  install_loadbalancer
fi

# 6. Instalar metrics-server (con --kubelet-insecure-tls para Kind)
if [[ "$DO_METRICS" == "S" ]]; then
  install_metrics_server
fi

# 7. Instalar Headlamp (LoadBalancer si Cilium LB está activo, o NodePort)
if [[ "$DO_HEADLAMP" == "S" ]]; then
  install_headlamp
fi

if [[ "$DO_METRICS" == S ]]; then
  wait_metrics_server
fi

PHASE="validar el laboratorio"
progress_bar 5 5 "Validando laboratorio ($(elapsed))"
diagnose
kubectl get nodes -o wide
if [[ "$INSTALL_HEADLAMP" == S ]]; then access; fi
echo "🎉 ¡Clúster '$CLUSTER_NAME' listo para KubeCafé! (Tiempo total: $(elapsed))"
