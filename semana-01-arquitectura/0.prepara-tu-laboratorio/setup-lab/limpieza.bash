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
