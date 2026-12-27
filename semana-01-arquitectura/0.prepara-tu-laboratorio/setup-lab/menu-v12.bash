menu_v12() {
  local choice name OPTION_WIDTH=1
  INTERACTIVE=S
  section "Clústeres Kind"
  if [[ -n "$EXISTING_CLUSTERS" ]]; then
    while IFS= read -r name; do printf '  %s●%s  %s\n' "$good" "$reset" "$name"; done <<< "$EXISTING_CLUSTERS"
  else
    echo "  Todavía no hay clústeres. Elige 1 para crear uno."
  fi
  section "Laboratorio v1.2"
  pair 1 "Crear laboratorio" 2 "Consultar estado"
  pair 3 "Diagnóstico (doctor)" 4 "Reparar componente"
  pair 5 "Instalar componente" 6 "Acceder a Headlamp"
  pair 9 "Verificar DNS y servicios" 0 "Salir"
  printf '\n  %sAcciones que eliminan datos%s\n' "$warning" "$reset"
  option 7 "Recrear clúster" "$warning"
  option 8 "Eliminar clúster" "$warning"
  printf '\n'
  read -r -p "  Elige una opción [1] › " choice
  case ${choice:-1} in
    0) exit 0 ;; 1) ACTION=create ;; 2) ACTION=status ;; 3) ACTION=doctor ;;
    4) ACTION=repair ;; 5) ACTION=install ;; 6) ACTION=headlamp ;;
    7) ACTION=recreate ;; 8) ACTION=delete ;; 9) ACTION=verify ;;
    *) fail "Opción inválida." ;;
  esac
  read -r -p "  Nombre del clúster [$CLUSTER_NAME] › " name
  CLUSTER_NAME=${name:-$CLUSTER_NAME}
  if [[ "$ACTION" == install || "$ACTION" == repair ]]; then
    read -r -p "Componente (metrics-server, headlamp, cilium, loadbalancer): " COMPONENT
  fi
  if [[ "$ACTION" == create || "$ACTION" == recreate ]]; then
    section "Elige un perfil"
    option 1 "Básico · un nodo y métricas"
    option 2 "Completo · tres nodos y todos los componentes"
    option 3 "Personalizado · elige cada componente"
    read -r -p "  Perfil [3] › " choice
    case ${choice:-3} in
      1) PROFILE=basico ;; 2) PROFILE=completo ;; 3) PROFILE=personalizado ;;
      *) fail "Perfil inválido." ;;
    esac
  fi
}
