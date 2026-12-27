# Los planes compilados incluyen requisitos y agrupan instalaciones compartidas.
STACK_NAMES=(@STACK_NAMES@)
select_stack() {
  case "$1" in
    # @STACK_PLANS@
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
# @RESOURCE_MODEL@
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
