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

install_addon() {
  local comp="$1"
  case "$comp" in
    prometheus) install_prometheus ;;
    grafana) install_grafana ;;
    argocd) install_argocd ;;
    harbor) install_harbor ;;
    trivy) install_trivy ;;
    *) fail "Componente inválido: $comp." ;;
  esac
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
  case "$comp" in
    cilium|calico|loadbalancer)
      fail "Quitar o cambiar el CNI/LoadBalancer base exige recrear el clúster. Se conserva el laboratorio." ;;
    metrics-server) uninstall_metrics_server ;;
    headlamp) uninstall_headlamp ;;
    prometheus) uninstall_prometheus ;;
    grafana) uninstall_grafana ;;
    argocd) uninstall_argocd ;;
    harbor) uninstall_harbor ;;
    trivy) uninstall_trivy ;;
    *) fail "Componente inválido para desinstalar: $comp." ;;
  esac
  echo "  ${good}✓${reset}  Componente '$comp' desinstalado ($(elapsed))."
}
