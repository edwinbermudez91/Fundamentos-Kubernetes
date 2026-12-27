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
