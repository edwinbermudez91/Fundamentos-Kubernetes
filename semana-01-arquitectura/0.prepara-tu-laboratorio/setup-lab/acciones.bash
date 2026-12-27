for cmd in docker kind kubectl helm; do
  command -v "$cmd" >/dev/null || fail "Instala $cmd y comprueba el PATH."
done
export KIND_EXPERIMENTAL_PROVIDER=docker
resources="$(docker info --format '{{.NCPU}} {{.MemTotal}}')" || fail "Inicia Docker y revisa docker context show."
read -r cpu ram <<< "$resources"
if [[ "$ACTION" != menu || ! -t 0 || ! -t 1 || "${KUBECAFE_IN_MENU:-0}" == 1 ]]; then
  printf '  %s✓%s  Docker disponible · %s CPU · %s MiB RAM\n' "$good" "$reset" "$cpu" "$((ram / 1048576))"
fi
if (( cpu < 2 || ram < 4000000000 )); then
  echo "⚠️ Se recomiendan al menos 2 CPU y 4 GB de RAM. Elige 0 workers para reducir el consumo."
fi
kind_info="$(kind version)"
client_info="$(kubectl version --client)"
helm_info="$(helm version --short)"

EXISTING_CLUSTERS="$(run_kind get clusters)"
LEGACY_MENU=N
if [[ "$ACTION" == menu-v1.2 ]]; then
  LEGACY_MENU=S
  menu_v12
elif [[ "$ACTION" == menu ]]; then
  if [[ -t 0 && -t 1 && "${KUBECAFE_IN_MENU:-0}" != 1 ]]; then
    SCRIPT_SELF="$SCRIPT_DIR/$(basename "${BASH_SOURCE[0]}")"
    while true; do
      rc=0
      KUBECAFE_IN_MENU=1 KUBECAFE_NO_UPDATE_CHECK=1 bash "$SCRIPT_SELF" menu || rc=$?
      if [[ "$rc" == 10 ]]; then
        break
      fi
      if [[ "$rc" == 11 ]]; then
        EXISTING_CLUSTERS="$(run_kind get clusters)"
        printf '\n'
        continue
      fi
      printf '\n  %s%s%s\n' "$muted" "$(repeat_char '─' 48)" "$reset"
      if [[ "$rc" == 0 ]]; then
        printf '  %s✓%s  Operación finalizada.\n' "$good" "$reset"
      else
        printf '  %s⚠%s  La operación terminó con errores.\n' "$warning" "$reset"
      fi
      ans=""
      read -r -p "  ${bold}Pulsa Enter para volver al menú (o q para salir) ›${reset} " ans || break
      case "$ans" in
        q|Q|0|salir|exit) break ;;
      esac
      EXISTING_CLUSTERS="$(run_kind get clusters)"
      printf '\n'
    done
    exit 0
  fi
  menu
fi
[[ "$CLUSTER_NAME" =~ ^[a-z0-9]([a-z0-9-]*[a-z0-9])?$ ]] || fail "Nombre inválido."
EXISTS=N
if grep -Fxq -- "$CLUSTER_NAME" <<< "$EXISTING_CLUSTERS"; then EXISTS=S; fi
if [[ "$ACTION" != create && "$ACTION" != recreate && -n "$PROFILE$CNI$WORKER_COUNT$INSTALL_CILIUM$INSTALL_LB$INSTALL_METRICS$INSTALL_HEADLAMP$LB_START$LB_STOP" ]]; then
  fail "Las opciones del perfil son exclusivas de create y recreate."
fi
if [[ "$ACTION" != install && "$ACTION" != repair && "$ACTION" != uninstall && "$ACTION" != verify && -n "$COMPONENT" ]]; then
  fail "--component requiere install, repair, verify o uninstall."
fi
if [[ ( "$ACTION" == prepare || "$ACTION" == clean || "$ACTION" == guide ) && -z "$WEEK" ]]; then
  fail "$ACTION requiere --week (00, 01, 02, 03, 04, 05, 06 o final)."
fi
if [[ "$ACTION" == doctor ]]; then
  section "Herramientas"
  field "Plataforma" "$PLATFORM"
  field "Kind" "${kind_info#kind }"
  field "kubectl" "$(printf '%s' "$client_info" | sed -n '1s/^Client Version: //p')"
  field "Helm" "$helm_info"
fi
if [[ "$DRY" == S ]]; then section "Simulación · Sin cambios"; else section "Operación"; fi
field "Acción" "$ACTION"
field "Clúster" "$CLUSTER_NAME"
if [[ -n "$WEEK" ]]; then field "Semana" "$WEEK"; fi
if [[ "$EXISTS" == S ]]; then field "Estado" "Ya existe"; else field "Estado" "No existe"; fi
case "$ACTION" in
  create|recreate) profile ;;
  verify)
    if [[ -n "$COMPONENT" ]]; then
      [[ -z "$WEEK" ]] || fail "No combines --week y --component."
      product_plan "$COMPONENT"
    fi ;;
  install|repair|uninstall)
    [[ -z "$WEEK" ]] || fail "--week no corresponde a $ACTION."
    if [[ -z "$STACK" ]]; then product_plan "$COMPONENT"; fi ;;
esac
if [[ "$ACTION" != create && "$ACTION" != export-diagnostics && "$ACTION" != guide && "$WEEK" != "00" && "$WEEK" != "06" && "$EXISTS" == N ]]; then
  fail "No existe $CLUSTER_NAME. Consulta kind get clusters."
fi
if [[ -n "$STACK" || "$ACTION" == resources ]]; then
  umask 077
  WORK="$(mktemp -d "${TMPDIR:-/tmp}/kubecafe.XXXXXXXX")"
  trap 'rm -rf "$WORK"' EXIT
  connect
  load_plan
  run_stack
  exit 0
fi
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
    uninstall)
      echo "  Se retirarán los siguientes componentes sin eliminar el clúster."
      release_members "$COMPONENT" | sed 's/^/    - /' ;;
    prepare) echo "  Se prepararán los componentes necesarios para la semana $WEEK." ;;
    clean) echo "  Se limpiarán los recursos temporales de la semana $WEEK sin borrar el clúster." ;;
    guide) echo "  Se mostrará la guía, el reto y los enlaces de la semana $WEEK." ;;
    export-diagnostics) echo "  Se generará un informe de diagnóstico saneado (sin credenciales ni IPs)." ;;
    verify)
      if [[ -n "$COMPONENT" ]]; then
        echo "  Se comprobará $COMPONENT y sus dependencias."
      elif [[ -n "$WEEK" ]]; then
        echo "  Se verificarán los requisitos de la semana $WEEK con recursos temporales."
      else
        echo "  Se verificarán los componentes y el DNS desde un Pod temporal."
      fi ;;
    doctor) echo "  Se revisarán los componentes y se sugerirán reparaciones." ;;
    status) echo "  Se mostrarán los nodos y los servicios." ;;
    access|headlamp) echo "  Se mostrarán las instrucciones de acceso a las consolas instaladas." ;;
  esac
  printf '\n'
  exit 0
fi

if [[ "$ACTION" == guide ]]; then
  open_guide "$WEEK"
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
echo "$(date -u) · v$SCRIPT_VERSION · $ACTION $CLUSTER_NAME $COMPONENT $WEEK" >> "$LOG"

if [[ "$ACTION" == export-diagnostics ]]; then
  export_diagnostics
  exit 0
fi

if [[ "$ACTION" == prepare ]]; then
  prepare_week "$WEEK"
  exit 0
fi

if [[ "$ACTION" == clean ]]; then
  if [[ "$WEEK" != "00" && "$WEEK" != "06" ]]; then connect; fi
  clean_week "$WEEK"
  exit 0
fi

if [[ "$ACTION" == delete ]]; then
  PHASE="eliminar el clúster"
  run_kind delete cluster --name "$CLUSTER_NAME"
  echo "  ✓  Clúster $CLUSTER_NAME eliminado ($(elapsed))."
  exit 0
fi

NEW=N
if [[ "$ACTION" == recreate || "$EXISTS" == N ]]; then
  if [[ "$ACTION" == verify && ( "$WEEK" == "00" || "$WEEK" == "06" ) ]]; then
    verify_week "$WEEK"
    exit 0
  fi
  NEW=S
else
  connect
  requested="$WORKER_COUNT:$INSTALL_CILIUM:$INSTALL_LB:$INSTALL_METRICS:$INSTALL_HEADLAMP"
  requested_start=$LB_START requested_stop=$LB_STOP
  load_plan
  case "$ACTION" in
    install|repair|uninstall) check_product_plan "$COMPONENT" ;;
  esac
  case "$ACTION" in
    catalog) show_catalog live; exit 0 ;;
    status) status_table; exit 0 ;;
    access) access; exit 0 ;;
    headlamp)
      [[ "$INSTALL_HEADLAMP" == S ]] || fail "Usa install --component headlamp."
      access; exit 0 ;;
    uninstall)
      if [[ "$INTERACTIVE" == S ]]; then
        if [[ "$(ask_yes_no "¿Confirmas desinstalar '$(release_members "$COMPONENT" | paste -sd ' ' -)' de '$CLUSTER_NAME'? [s/N]: " "N")" != S ]]; then
          echo "Operación cancelada."
          exit 0
        fi
      fi
      uninstall_component "$COMPONENT"
      exit 0 ;;
    doctor) diagnose; exit 0 ;;
    verify)
      if [[ -n "$COMPONENT" ]]; then
        check_product_plan "$COMPONENT"
        product_id=$(product_index "$COMPONENT")
        for dep in ${PRODUCT_DEPS[product_id]} "$COMPONENT"; do
          release_healthy "$dep" || fail "$dep no está disponible. Consulta doctor."
          field "$dep" "OK"
        done
        exit 0
      fi
      if [[ -n "$WEEK" ]]; then
        verify_week "$WEEK"
        exit 0
      fi
      diagnose
      PHASE="verificar DNS desde un Pod temporal"
      probe="kubecafe-check-$RANDOM-$$"
      kubectl run "$probe" --image=busybox:1.37 --restart=Never --command -- nslookup kubernetes.default.svc.cluster.local
      trap 'kubectl delete pod "$probe" --ignore-not-found --wait=false >/dev/null || true; rm -rf "$WORK"' EXIT
      kubectl wait --for=jsonpath='{.status.phase}'=Succeeded "pod/$probe" --timeout=120s
      kubectl logs "$probe"
      echo "  ✓  Verificación completada ($(elapsed))."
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
  ensure_dependencies "$COMPONENT"
  product_id=$(product_index "$COMPONENT")
  if [[ "${PRODUCT_TYPE[product_id]}" == extra || "${PRODUCT_TYPE[product_id]}" == cloud ]]; then
    if [[ "$ACTION" == install ]] && release_healthy "$COMPONENT"; then
      echo "$COMPONENT ya funciona. Sin cambios."
      exit 0
    fi
    product_call install "$COMPONENT"
    echo "  ${good}✓${reset}  $COMPONENT listo ($(elapsed))."
    exit 0
  fi
  case "$COMPONENT" in
    loadbalancer) INSTALL_LB=S ;;
    metrics-server) INSTALL_METRICS=S ;;
    headlamp) INSTALL_HEADLAMP=S ;;
  esac
  if healthy "$COMPONENT"; then
    echo "$COMPONENT ya funciona. Sin cambios."
    exit 0
  fi
fi

# Separar el perfil deseado de los componentes que necesitan trabajo.
DO_CILIUM=N DO_CALICO=N DO_LB=N DO_METRICS=N DO_HEADLAMP=N
if [[ "$NEW" == S ]]; then
  DO_CILIUM=$INSTALL_CILIUM DO_LB=$INSTALL_LB DO_METRICS=$INSTALL_METRICS DO_HEADLAMP=$INSTALL_HEADLAMP
  if [[ "$CNI" == calico ]]; then DO_CALICO=S; fi
else
  case "$COMPONENT" in
    metrics-server) DO_METRICS=S ;;
    headlamp) DO_HEADLAMP=S ;;
    cilium) DO_CILIUM=S ;;
    calico) DO_CALICO=S ;;
    loadbalancer)
      DO_LB=S DO_CILIUM=S DO_HEADLAMP=$INSTALL_HEADLAMP ;;
  esac
fi
