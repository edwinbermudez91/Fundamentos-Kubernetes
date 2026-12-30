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
