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
