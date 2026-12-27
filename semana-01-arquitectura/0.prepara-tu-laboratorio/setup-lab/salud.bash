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
    cilium) healthy_cilium ;;
    calico) healthy_calico ;;
    loadbalancer) healthy_loadbalancer ;;
    metrics-server) healthy_metrics_server ;;
    headlamp) healthy_headlamp ;;
    prometheus) healthy_prometheus ;;
    grafana) healthy_grafana ;;
    argocd) healthy_argocd ;;
    harbor) healthy_harbor ;;
    trivy) healthy_trivy ;;
    *) return 1 ;;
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
  for extra in prometheus grafana argocd harbor trivy; do
    if healthy "$extra" 2>/dev/null; then
      items+=("$extra")
    fi
  done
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
  for comp in metrics-server headlamp cilium calico loadbalancer prometheus grafana argocd harbor trivy; do
    ns_l="$(comp_namespace "$comp")"
    if healthy "$comp" >/dev/null 2>&1; then
      st_c="$good"; st_l="● OK"
    else
      st_c="$muted"; st_l="○ -"
    fi
    printf '  %-16s  %s%-6s%s  %s(ns %s)%s\n' "$comp" "$st_c" "$st_l" "$reset" "$muted" "$ns_l" "$reset"
  done
}
