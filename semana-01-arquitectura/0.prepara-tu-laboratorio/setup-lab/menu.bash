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
      case "$c" in
        metrics-server) kubectl --kubeconfig "$tmp_kc" -n kube-system get deployment metrics-server >/dev/null 2>&1 ;;
        headlamp)       kubectl --kubeconfig "$tmp_kc" -n kube-system get deployment headlamp >/dev/null 2>&1 ;;
        cilium)         kubectl --kubeconfig "$tmp_kc" -n kube-system get daemonset cilium >/dev/null 2>&1 ;;
        calico)         kubectl --kubeconfig "$tmp_kc" -n kube-system get daemonset calico-node >/dev/null 2>&1 ;;
        loadbalancer)   kubectl --kubeconfig "$tmp_kc" get ciliumloadbalancerippool kubecafe-docker-pool >/dev/null 2>&1 ;;
        prometheus)     kubectl --kubeconfig "$tmp_kc" -n "$PROMETHEUS_NS" get pods -l app.kubernetes.io/name=prometheus --no-headers 2>/dev/null | grep . >/dev/null ;;
        grafana)        kubectl --kubeconfig "$tmp_kc" -n "$PROMETHEUS_NS" get deployment "${PROMETHEUS_RELEASE}-grafana" >/dev/null 2>&1 ;;
        argocd)         kubectl --kubeconfig "$tmp_kc" -n "$ARGOCD_NS" get deployment argocd-server >/dev/null 2>&1 ;;
        harbor)         kubectl --kubeconfig "$tmp_kc" -n "$HARBOR_NS" get deployment harbor-core >/dev/null 2>&1 ;;
        trivy)          kubectl --kubeconfig "$tmp_kc" -n "$TRIVY_NS" get deployment trivy-operator >/dev/null 2>&1 ;;
        *) return 1 ;;
      esac
    }

    _comp_ns() {
      comp_namespace "$1"
    }

    if [[ "$ACTION" == uninstall ]]; then
      comp_list=(headlamp metrics-server prometheus grafana argocd harbor trivy)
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
      comp_list=(metrics-server headlamp cilium calico loadbalancer prometheus grafana argocd harbor trivy)
      for comp in "${comp_list[@]}"; do
        ns_label="$(_comp_ns "$comp")"
        if _comp_installed "$comp"; then
          st="${good}● instalado${reset} (ns $ns_label)"
        elif [[ "$comp" == calico && "$detected_cni" != calico ]]; then
          st="${muted}⊘ bloqueado (CNI actual: $detected_cni)${reset}"
        elif [[ ( "$comp" == cilium || "$comp" == loadbalancer ) && "$detected_cni" != cilium ]]; then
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
      if [[ ( "$COMPONENT" == calico && "$detected_cni" != calico ) ||
            ( ( "$COMPONENT" == cilium || "$COMPONENT" == loadbalancer ) && "$detected_cni" != cilium ) ]]; then
        echo ""
        echo "  ${warning}ℹ️${reset}  No se puede instalar '${bold}$COMPONENT${reset}' porque '${bold}$CLUSTER_NAME${reset}' ya usa CNI '${bold}$detected_cni${reset}'."
        echo "  ${muted}Para cambiar de CNI usa [14] Recrear clúster (o CLI: create --cni cilium|calico).${reset}"
        exit 0
      fi
    fi
    check_back "$c_pick"
    COMPONENT="${c_pick%% *}"
    if [[ "$ACTION" == install && "$COMPONENT" != loadbalancer ]]; then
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
