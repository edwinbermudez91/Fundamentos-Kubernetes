#!/usr/bin/env bash
# 🚀 KubeCafé Lab Manager v1.6 — Asistente por semanas, diagnóstico y componentes Cloud Native
# Por Edwin Bermúdez · EHBC Tecnología (@edwinbermudez91) · Cloud Native Medellín
# https://github.com/edwinbermudez91/Fundamentos-Kubernetes
# Compatible 100% con comandos y perfiles de v1.2–v1.5.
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

SCRIPT_VERSION="1.6"
CONFIG_FILE="${XDG_CONFIG_HOME:-$HOME/.config}/kubecafe/config"
CACHE_DIR="${KUBECAFE_CACHE_DIR:-}"
DEFAULT_CLUSTER_CFG="kubecafe"
DEFAULT_PROFILE_CFG=""
DEFAULT_CNI_CFG=""

# Metadatos centralizados de componentes (evita duplicar namespaces en todo el script).
comp_namespace() {
  case "$1" in
    metrics-server|headlamp|cilium|calico|loadbalancer|nodes|coredns) echo "kube-system" ;;
    prometheus|grafana) echo "$PROMETHEUS_NS" ;;
    argocd) echo "$ARGOCD_NS" ;;
    harbor) echo "$HARBOR_NS" ;;
    trivy) echo "$TRIVY_NS" ;;
    *) echo "default" ;;
  esac
}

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
