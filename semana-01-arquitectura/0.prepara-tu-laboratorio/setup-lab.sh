#!/usr/bin/env bash
# 🚀 Script Interactivo de Arranque Rápido para Laboratorio Local KubeCafé
# Crea un clúster Kind multi-nodo con Cilium CNI, Gateway API CRDs, metrics-server y LoadBalancer IPPool.
set -Eeuo pipefail

# El color es opcional. No enviar secuencias ANSI a archivos o tuberías.
accent='' bold='' muted='' warning='' good='' reset=''
cols=${COLUMNS:-80}
if [[ -t 1 ]]; then
  # Medir la salida incluso si stdin recibe respuestas por una tubería.
  if { size=$(stty size 2>/dev/null <&3); } 3<&1; then
    cols=${size##* }
  fi
  if [[ "${TERM:-dumb}" != dumb && -z "${NO_COLOR:-}" ]]; then
    accent=$'\033[1;36m' bold=$'\033[1m' muted=$'\033[2m'
    warning=$'\033[1;33m' good=$'\033[1;32m' reset=$'\033[0m'
  fi
fi
[[ "$cols" =~ ^[1-9][0-9]*$ ]] || cols=80

section() { printf '\n  %s%s%s\n' "$accent" "$1" "$reset"; }
# printf mide bytes en algunas versiones de Bash. Separar el relleno del texto.
field() { printf '  %s%*s%s%s%s\n' "$1" "$((16-${#1}))" '' "$bold" "$2" "$reset"; }
option() { printf '  %s[%s]%s %s\n' "${3:-$accent}" "$1" "$reset" "$2"; }
pair() {
  if (( cols >= 64 )); then
    printf '  %s[%s]%s %s%*s' "$accent" "$1" "$reset" "$2" "$((26-${#2}))" ''
  else
    option "$1" "$2"
  fi
  option "$3" "$4"
}
feature() {
  if [[ "$2" == S ]]; then
    printf '  %s + %s %s\n' "$good" "$reset" "$1"
  else
    printf '  %s -  %s (omitido)%s\n' "$muted" "$1" "$reset"
  fi
}
printf '\n  %s☕ KubeCafé%s   %sLaboratorio local · v1.2%s\n' "$accent" "$reset" "$muted" "$reset"

# Kind envía información del proveedor a stderr. Conservar los errores reales
# y separar stdout porque puede contener un kubeconfig.
run_kind() {
  { kind "$@" 2>&1 1>&3 | sed -e '/^using docker due to KIND_EXPERIMENTAL_PROVIDER$/d' -e '/^No kind clusters found\.$/d' >&2; } 3>&1
}

NODE_IMAGE=kindest/node:v1.36.4@sha256:099e049362a1526b2db71494e1947aae99bd16290d7c895f2b7ea312e3cbfaed
CILIUM_VERSION=1.20.5
GATEWAY_VERSION=v1.6.3
METRICS_VERSION=v0.9.2
HEADLAMP_VERSION=0.46.0
PHASE="comprobar el entorno"
CREATED=N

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

usage() {
  cat <<'HELP'
KubeCafé 1.2 · sin argumentos abre el menú
  setup-lab.sh create|recreate [--profile basico|completo|personalizado]
      [--workers N] [--cilium|--no-cilium] [--lb|--no-lb]
      [--metrics|--no-metrics] [--headlamp|--no-headlamp]
      [--lb-start IPv4 --lb-stop IPv4]
  setup-lab.sh status|doctor|diagnostico|verify|headlamp|delete
  setup-lab.sh install|repair --component metrics-server|headlamp|cilium|loadbalancer
  Opciones comunes: --name NOMBRE (kubecafe), --dry-run, --help
  Los borrados requieren confirmación escrita. doctor solo consulta.
HELP
}

ACTION=${1:-menu}
[[ $# == 0 ]] || shift
CLUSTER_NAME=kubecafe
COMPONENT=""
PROFILE=""
DRY=N
INTERACTIVE=N
LB_START="" LB_STOP=""
WORKER_COUNT="" INSTALL_CILIUM="" INSTALL_LB="" INSTALL_METRICS="" INSTALL_HEADLAMP=""
while (( $# )); do
  case "$1" in
    --help|-h) usage; exit 0 ;;
    --dry-run) DRY=S ;;
    --name|--component|--workers|--profile|--lb-start|--lb-stop)
      [[ -n "${2:-}" && "$2" != --* ]] || fail "Falta el valor de $1."
      case "$1" in
        --name) CLUSTER_NAME=$2 ;;
        --component) COMPONENT=$2 ;;
        --workers) WORKER_COUNT=$2 ;;
        --profile) PROFILE=$2 ;;
        --lb-start) LB_START=$2 ;;
        --lb-stop) LB_STOP=$2 ;;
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
case "$ACTION" in
  --help|-h|help) usage; exit 0 ;;
  diagnostico) ACTION=doctor ;;
  menu|create|recreate|status|doctor|verify|headlamp|delete|install|repair) ;;
  *) fail "Comando desconocido: $ACTION. Consulta --help." ;;
esac

menu() {
  local choice name
  INTERACTIVE=S
  section "Clústeres Kind"
  if [[ -n "$EXISTING_CLUSTERS" ]]; then
    while IFS= read -r name; do printf '  %s●%s  %s\n' "$good" "$reset" "$name"; done <<< "$EXISTING_CLUSTERS"
  else
    echo "  Todavía no hay clústeres. Elige 1 para crear uno."
  fi
  section "Laboratorio"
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
      INSTALL_CILIUM=${INSTALL_CILIUM:-N}
      INSTALL_HEADLAMP=${INSTALL_HEADLAMP:-N} ;;
    completo) ;;
    personalizado)
      if [[ "$INTERACTIVE" == S ]]; then
        read -r -p "Workers (0 = solo control plane) [2]: " WORKER_COUNT
        INSTALL_CILIUM="$(ask_yes_no "¿Instalar Cilium y Gateway API? [S/n]: ")"
        if [[ "$INSTALL_CILIUM" == S ]]; then
          INSTALL_LB="$(ask_yes_no "¿Configurar LoadBalancer? [S/n]: ")"
        fi
        INSTALL_METRICS="$(ask_yes_no "¿Instalar metrics-server? [S/n]: ")"
        INSTALL_HEADLAMP="$(ask_yes_no "¿Instalar Headlamp? [S/n]: ")"
      fi ;;
    *) fail "Perfil desconocido: $PROFILE." ;;
  esac
  WORKER_COUNT=${WORKER_COUNT:-2}
  INSTALL_CILIUM=${INSTALL_CILIUM:-S}
  INSTALL_LB=${INSTALL_LB:-$INSTALL_CILIUM}
  INSTALL_METRICS=${INSTALL_METRICS:-S}
  INSTALL_HEADLAMP=${INSTALL_HEADLAMP:-S}
  [[ "$WORKER_COUNT" =~ ^(0|[1-9][0-9]*)$ ]] || fail "Los workers deben ser un entero no negativo."
  [[ "$INSTALL_LB" == N || "$INSTALL_CILIUM" == S ]] || fail "LoadBalancer requiere Cilium."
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
  feature "Cilium y Gateway API" "$INSTALL_CILIUM"
  feature "LoadBalancer" "$INSTALL_LB"
  feature "Metrics Server" "$INSTALL_METRICS"
  feature "Headlamp" "$INSTALL_HEADLAMP"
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
  kubectl -n kube-system create configmap kubecafe-lab \
    --from-literal=workers="$WORKER_COUNT" --from-literal=cilium="$INSTALL_CILIUM" \
    --from-literal=lb="$INSTALL_LB" --from-literal=metrics="$INSTALL_METRICS" \
    --from-literal=headlamp="$INSTALL_HEADLAMP" --from-literal=start="$LB_START" \
    --from-literal=stop="$LB_STOP" --dry-run=client -o yaml | kubectl apply -f -
}

present() {
  if [[ -n "$(kubectl -n kube-system get "$1" --ignore-not-found -o name)" ]]; then echo S; else echo N; fi
}

load_plan() {
  local plan
  plan="$(kubectl -n kube-system get cm kubecafe-lab --ignore-not-found -o jsonpath='{.data.workers}|{.data.cilium}|{.data.lb}|{.data.metrics}|{.data.headlamp}|{.data.start}|{.data.stop}')"
  if [[ -n "$plan" ]]; then
    IFS='|' read -r WORKER_COUNT INSTALL_CILIUM INSTALL_LB INSTALL_METRICS INSTALL_HEADLAMP LB_START LB_STOP <<< "$plan"
    [[ "$WORKER_COUNT" =~ ^(0|[1-9][0-9]*)$ && "$INSTALL_CILIUM$INSTALL_LB$INSTALL_METRICS$INSTALL_HEADLAMP" =~ ^[SN]{4}$ ]] || fail "Configuración kubecafe-lab inválida."
  else
    echo "Sin perfil guardado. Comprobando los componentes detectados."
    WORKER_COUNT=$(run_kind get nodes --name "$CLUSTER_NAME" | grep -c worker || true)
    INSTALL_CILIUM=$(present daemonset/cilium)
    INSTALL_LB=N
    if [[ "$INSTALL_CILIUM" == S ]]; then
      INSTALL_LB=$(present ciliumloadbalancerippool/kubecafe-docker-pool)
      if [[ "$INSTALL_LB" == S ]]; then
        read -r LB_START LB_STOP <<< "$(kubectl get ciliumloadbalancerippool kubecafe-docker-pool --ignore-not-found -o jsonpath='{.spec.blocks[0].start}{" "}{.spec.blocks[0].stop}')"
      fi
    fi
    INSTALL_METRICS=$(present deployment/metrics-server)
    INSTALL_HEADLAMP=$(present deployment/headlamp)
  fi
}

ready() {
  local values desired current
  values=$(kubectl -n kube-system get "$1" --ignore-not-found -o jsonpath='{.spec.replicas}{.status.desiredNumberScheduled}{" "}{.status.readyReplicas}{.status.numberReady}' 2>/dev/null) || return 1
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
    cilium) ready daemonset/cilium && ready deployment/cilium-operator &&
      [[ "$(kubectl get gatewayclass cilium --ignore-not-found -o jsonpath='{.status.conditions[?(@.type=="Accepted")].status}' 2>/dev/null)" == True ]] ;;
    loadbalancer)
      kubectl get ciliuml2announcementpolicy kubecafe-l2-policy >/dev/null 2>&1 &&
      [[ "$(kubectl get ciliumloadbalancerippool kubecafe-docker-pool --ignore-not-found -o jsonpath='{.status.conditions[?(@.type=="cilium.io/PoolConflict")].status}' 2>/dev/null)" == False ]] ;;
    metrics-server) ready deployment/metrics-server && kubectl top nodes --request-timeout=10s >/dev/null ;;
    headlamp) ready deployment/headlamp && kubectl -n kube-system get svc headlamp >/dev/null 2>&1 &&
      { [[ "$INSTALL_LB" == N ]] || [[ -n "$(kubectl -n kube-system get svc headlamp -o jsonpath='{.status.loadBalancer.ingress[0].ip}')" ]]; } ;;
  esac
}

diagnose() {
  local item failures=0
  local items=(nodes coredns)
  [[ "$INSTALL_CILIUM" == N ]] || items+=(cilium)
  [[ "$INSTALL_LB" == N ]] || items+=(loadbalancer)
  [[ "$INSTALL_METRICS" == N ]] || items+=(metrics-server)
  [[ "$INSTALL_HEADLAMP" == N ]] || items+=(headlamp)
  PHASE="diagnosticar componentes"
  echo "  API disponible · kind-$CLUSTER_NAME"
  for item in "${items[@]}"; do
    if healthy "$item"; then
      echo "  ✓  $item"
    else
      echo "  ✗  $item"
      failures=$((failures+1))
      case "$item" in
        nodes|coredns) echo "Revisa kubectl --context kind-$CLUSTER_NAME get pods -A -o wide" ;;
        *) echo "Prueba: ./setup-lab.sh repair --name $CLUSTER_NAME --component $item" ;;
      esac
    fi
  done
  if (( failures )); then
    kubectl get events -A --field-selector=type=Warning | tail -5
    exit 1
  fi
}

access() {
  kubectl -n kube-system get svc headlamp
  echo "Abre http://localhost:8080 con el túnel activo:"
  echo "kubectl --context kind-$CLUSTER_NAME -n kube-system port-forward svc/headlamp 8080:80"
  echo "Solicita un token temporal de lectura en otra terminal:"
  echo "kubectl --context kind-$CLUSTER_NAME -n kube-system create token headlamp --duration=2h"
}
for cmd in docker kind kubectl helm; do
  command -v "$cmd" >/dev/null || fail "Instala $cmd y comprueba el PATH."
done
export KIND_EXPERIMENTAL_PROVIDER=docker
resources="$(docker info --format '{{.NCPU}} {{.MemTotal}}')" || fail "Inicia Docker y revisa docker context show."
read -r cpu ram <<< "$resources"
printf '  %s✓%s  Docker disponible · %s CPU · %s MiB RAM\n' "$good" "$reset" "$cpu" "$((ram / 1048576))"
if (( cpu < 2 || ram < 4000000000 )); then
  echo "⚠️ Se recomiendan al menos 2 CPU y 4 GB de RAM. Elige 0 workers para reducir el consumo."
fi
kind_info="$(kind version)"
client_info="$(kubectl version --client)"
helm_info="$(helm version --short)"

EXISTING_CLUSTERS="$(run_kind get clusters)"
if [[ "$ACTION" == menu ]]; then menu; fi
[[ "$CLUSTER_NAME" =~ ^[a-z0-9]([a-z0-9-]*[a-z0-9])?$ ]] || fail "Nombre inválido."
EXISTS=N
if grep -Fxq -- "$CLUSTER_NAME" <<< "$EXISTING_CLUSTERS"; then EXISTS=S; fi
if [[ "$ACTION" != create && "$ACTION" != recreate && -n "$PROFILE$WORKER_COUNT$INSTALL_CILIUM$INSTALL_LB$INSTALL_METRICS$INSTALL_HEADLAMP$LB_START$LB_STOP" ]]; then
  fail "Las opciones del perfil son exclusivas de create y recreate."
fi
if [[ "$ACTION" != install && "$ACTION" != repair && -n "$COMPONENT" ]]; then
  fail "--component requiere install o repair."
fi
if [[ "$ACTION" == doctor ]]; then
  section "Herramientas"
  field "Kind" "${kind_info#kind }"
  field "kubectl" "$(printf '%s' "$client_info" | sed -n '1s/^Client Version: //p')"
  field "Helm" "$helm_info"
fi
if [[ "$DRY" == S ]]; then section "Simulación · Sin cambios"; else section "Operación"; fi
field "Acción" "$ACTION"
field "Clúster" "$CLUSTER_NAME"
if [[ "$EXISTS" == S ]]; then field "Estado" "Ya existe"; else field "Estado" "No existe"; fi
case "$ACTION" in
  create|recreate) profile ;;
  install|repair)
    case "$COMPONENT" in
      cilium|metrics-server|headlamp|loadbalancer) field "Componente" "$COMPONENT" ;;
      *) fail "Selecciona --component metrics-server, headlamp, cilium o loadbalancer." ;;
    esac ;;
esac
if [[ "$ACTION" != create && "$EXISTS" == N ]]; then fail "No existe $CLUSTER_NAME. Consulta kind get clusters."; fi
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
    verify) echo "  Se verificarán los componentes y el DNS desde un Pod temporal." ;;
    doctor) echo "  Se revisarán los componentes y se sugerirán reparaciones." ;;
    status) echo "  Se mostrarán los nodos y los servicios." ;;
    headlamp) echo "  Se mostrarán las instrucciones de acceso." ;;
  esac
  printf '\n'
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
echo "$(date -u) · $ACTION $CLUSTER_NAME $COMPONENT" >> "$LOG"

if [[ "$ACTION" == delete ]]; then
  PHASE="eliminar el clúster"
  run_kind delete cluster --name "$CLUSTER_NAME"
  echo "  ✓  Clúster $CLUSTER_NAME eliminado."
  exit 0
fi

NEW=N
if [[ "$ACTION" == recreate || "$EXISTS" == N ]]; then
  NEW=S
else
  connect
  requested="$WORKER_COUNT:$INSTALL_CILIUM:$INSTALL_LB:$INSTALL_METRICS:$INSTALL_HEADLAMP"
  requested_start=$LB_START requested_stop=$LB_STOP
  load_plan
  case "$ACTION" in
    status) kubectl get nodes -o wide; kubectl -n kube-system get deployment,daemonset,svc; exit 0 ;;
    headlamp)
      [[ "$INSTALL_HEADLAMP" == S ]] || fail "Usa install --component headlamp."
      access; exit 0 ;;
    doctor) diagnose; exit 0 ;;
    verify)
      diagnose
      PHASE="verificar DNS desde un Pod temporal"
      probe="kubecafe-check-$RANDOM-$$"
      kubectl run "$probe" --image=busybox:1.37 --restart=Never --command -- nslookup kubernetes.default.svc.cluster.local
      trap 'kubectl delete pod "$probe" --ignore-not-found --wait=false >/dev/null || true; rm -rf "$WORK"' EXIT
      kubectl wait --for=jsonpath='{.status.phase}'=Succeeded "pod/$probe" --timeout=120s
      kubectl logs "$probe"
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
  case "$COMPONENT" in
    cilium|loadbalancer)
      [[ "$INSTALL_CILIUM" == S ]] || fail "Cambiar el CNI exige recrear el clúster. Se conserva el laboratorio."
      if [[ "$COMPONENT" == loadbalancer ]]; then INSTALL_LB=S; fi ;;
    metrics-server) INSTALL_METRICS=S ;;
    headlamp) INSTALL_HEADLAMP=S ;;
  esac
  if healthy "$COMPONENT"; then
    echo "$COMPONENT ya funciona. Sin cambios."
    exit 0
  fi
fi

# Separar el perfil deseado de los componentes que necesitan trabajo.
DO_CILIUM=N DO_LB=N DO_METRICS=N DO_HEADLAMP=N
if [[ "$NEW" == S ]]; then
  DO_CILIUM=$INSTALL_CILIUM DO_LB=$INSTALL_LB DO_METRICS=$INSTALL_METRICS DO_HEADLAMP=$INSTALL_HEADLAMP
else
  case "$COMPONENT" in
    metrics-server) DO_METRICS=S ;;
    headlamp) DO_HEADLAMP=S ;;
    cilium) DO_CILIUM=S ;;
    loadbalancer)
      DO_LB=S DO_CILIUM=S DO_HEADLAMP=$INSTALL_HEADLAMP ;;
  esac
fi
# Descarga los componentes seleccionados antes de tocar el clúster anterior.
PHASE="preparar las dependencias"
if [[ "$DO_CILIUM" == S || "$DO_METRICS" == S ]]; then
  command -v curl >/dev/null || fail "Instala curl para descargar los manifiestos."
fi
echo "📦 Verificando las descargas necesarias..."
KIND_CFG="$WORK/kind.yaml"
fetch() {
  curl -fsSL --retry 3 --connect-timeout 15 --max-time 120 "$1" -o "$2"
}
if [[ "$DO_LB" == S ]]; then
  python3 -c 'import ipaddress' || fail "Instala Python 3 para calcular el rango IPv4."
fi
if [[ "$DO_CILIUM" == S ]]; then
  mkdir "$WORK/crds"
  for crd in gatewayclasses gateways httproutes referencegrants grpcroutes backendtlspolicies tlsroutes; do
    fetch "https://raw.githubusercontent.com/kubernetes-sigs/gateway-api/$GATEWAY_VERSION/config/crd/standard/gateway.networking.k8s.io_${crd}.yaml" "$WORK/crds/$crd.yaml"
  done
  helm pull cilium --repo https://helm.cilium.io/ --version "$CILIUM_VERSION" --destination "$WORK"
fi
if [[ "$DO_METRICS" == S ]]; then
  fetch "https://github.com/kubernetes-sigs/metrics-server/releases/download/$METRICS_VERSION/components.yaml" "$WORK/metrics.yaml"
fi
if [[ "$DO_HEADLAMP" == S ]]; then
  helm pull headlamp --repo https://kubernetes-sigs.github.io/headlamp/ --version "$HEADLAMP_VERSION" --destination "$WORK"
fi
if [[ "$NEW" == S ]]; then
  docker image inspect "$NODE_IMAGE" >/dev/null 2>&1 || docker pull "$NODE_IMAGE"

  cat > "$KIND_CFG" <<EOF
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
EOF

  if [[ "$INSTALL_CILIUM" == "S" ]]; then
    cat >> "$KIND_CFG" <<EOF
networking:
  disableDefaultCNI: true
  kubeProxyMode: "none"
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
  echo "🔨 Creando clúster Kind '$CLUSTER_NAME' (1 control-plane + $WORKER_COUNT worker(s))..."
  run_kind create cluster --name "$CLUSTER_NAME" --config "$KIND_CFG" --image "$NODE_IMAGE"
  connect
fi
# Registrar la intención antes del despliegue para diagnosticar instalaciones interrumpidas.
PHASE="guardar el perfil del laboratorio"
save_plan

# 4. Instalar Gateway API CRDs + Cilium
if [[ "$DO_CILIUM" == "S" ]]; then
  echo ""
  PHASE="instalar Gateway API y Cilium"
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
  helm upgrade --install cilium "$WORK/cilium-$CILIUM_VERSION.tgz" "${CILIUM_ARGS[@]}"

  if [[ "$NEW" == N ]]; then
    replicas=2
    if [[ "$WORKER_COUNT" == 0 ]]; then replicas=1; fi
    kubectl -n kube-system scale deployment cilium-operator --replicas="$replicas"
  fi
  echo "⏳ Esperando a que los nodos y Cilium estén Ready..."
  kubectl -n kube-system rollout status daemonset/cilium --timeout=300s
  kubectl -n kube-system rollout status deployment/cilium-operator --timeout=180s
fi

if [[ "$NEW" == S || "$DO_CILIUM" == S ]]; then
  PHASE="validar los nodos y CoreDNS"
  kubectl wait --for=condition=Ready nodes --all --timeout=120s

  kubectl -n kube-system rollout status deployment/coredns --timeout=180s
  if [[ "$INSTALL_CILIUM" == S ]]; then
    PHASE="validar GatewayClass de Cilium"
    kubectl wait --for=condition=Accepted gatewayclass/cilium --timeout=120s
  fi
fi
# 5. Usar el CIDR real y excluir direcciones ocupadas en la red de Docker.
if [[ "$DO_LB" == S ]]; then
  PHASE="calcular el rango de LoadBalancer"
  docker network inspect kind > "$WORK/network.json"
  pool() {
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

if len(sys.argv) == 2:
    # Preferir hasta 41 IP consecutivas en la parte alta de la subred.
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
  defaults="$(pool)"
  read -r DOCKER_SUBNET DEFAULT_START DEFAULT_STOP <<< "$defaults"
  if [[ -n "$LB_START" ]]; then
    pool "$LB_START" "$LB_STOP"
  elif [[ "$INTERACTIVE" == N ]]; then
    LB_START=$DEFAULT_START LB_STOP=$DEFAULT_STOP
  else
    echo "🌐 Subred Docker kind: $DOCKER_SUBNET"
    while true; do
      read -r -p "IP inicial [$DEFAULT_START]: " LB_START
      read -r -p "IP final [$DEFAULT_STOP]: " LB_STOP
      LB_START="${LB_START:-$DEFAULT_START}"
      LB_STOP="${LB_STOP:-$DEFAULT_STOP}"
      pool "$LB_START" "$LB_STOP" && break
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
fi

# 6. Instalar metrics-server (con --kubelet-insecure-tls para Kind)
if [[ "$DO_METRICS" == "S" ]]; then
  echo ""
  echo "📊 Instalando metrics-server para Kind..."
  PHASE="instalar metrics-server"
  kubectl apply -f "$WORK/metrics.yaml"
  kubectl -n kube-system scale deployment metrics-server --replicas=1
  if ! kubectl -n kube-system get deployment metrics-server -o jsonpath='{.spec.template.spec.containers[0].args}' | grep -F -- --kubelet-insecure-tls >/dev/null; then
    kubectl -n kube-system patch deployment metrics-server --type='json' \
    -p='[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}]'
  fi
fi

# 7. Instalar Headlamp (LoadBalancer si Cilium LB está activo, o NodePort)
if [[ "$DO_HEADLAMP" == "S" ]]; then
  echo ""
  echo "🖥️  Instalando consola visual Headlamp..."
  PHASE="instalar Headlamp"
  if [[ "$INSTALL_CILIUM" == "S" && "$INSTALL_LB" == "S" ]]; then
    HL_SVC_TYPE="LoadBalancer"
  else
    HL_SVC_TYPE="NodePort"
  fi

  helm upgrade --install headlamp "$WORK/headlamp-$HEADLAMP_VERSION.tgz" --set clusterRoleBinding.clusterRoleName=view \
    --namespace kube-system \
    --set service.type="$HL_SVC_TYPE"

  if [[ "$HL_SVC_TYPE" == LoadBalancer && -n "$(kubectl -n kube-system get svc headlamp -o jsonpath='{.spec.ports[0].nodePort}')" ]]; then
    kubectl patch svc headlamp -n kube-system --type=json \
      -p='[{"op":"replace","path":"/spec/allocateLoadBalancerNodePorts","value":false},{"op":"remove","path":"/spec/ports/0/nodePort"}]'
  fi
  kubectl -n kube-system scale deployment headlamp --replicas=1
  kubectl -n kube-system rollout status deployment/headlamp --timeout=180s
  if [[ "$HL_SVC_TYPE" == LoadBalancer ]]; then
    kubectl -n kube-system wait svc/headlamp --for=jsonpath='{.status.loadBalancer.ingress[0].ip}' --timeout=120s
  fi
fi

if [[ "$DO_METRICS" == S ]]; then
  PHASE="validar metrics-server"
  kubectl -n kube-system rollout status deployment/metrics-server --timeout=180s
  kubectl wait --for=condition=Available apiservice/v1beta1.metrics.k8s.io --timeout=120s
  for attempt in {1..24}; do
    if kubectl top nodes --request-timeout=5s; then break; fi
    (( attempt < 24 )) || fail "No hay métricas. Revisa kubectl logs -n kube-system deployment/metrics-server."
    sleep 5
  done
fi

PHASE="validar el laboratorio"
diagnose
kubectl get nodes -o wide
if [[ "$INSTALL_HEADLAMP" == S ]]; then access; fi
echo "🎉 ¡Clúster '$CLUSTER_NAME' listo para KubeCafé!"
