save_user_config() {
  mkdir -p "$(dirname "$CONFIG_FILE")"
  chmod 700 "$(dirname "$CONFIG_FILE")" 2>/dev/null || true
  {
    echo "# Preferencias locales de KubeCafé Lab Manager"
    echo "cluster=${DEFAULT_CLUSTER_CFG:-kubecafe}"
    if [[ -n "$DEFAULT_PROFILE_CFG" ]]; then echo "profile=$DEFAULT_PROFILE_CFG"; fi
    if [[ -n "$DEFAULT_CNI_CFG" ]]; then echo "cni=$DEFAULT_CNI_CFG"; fi
    if [[ -n "$CACHE_DIR" ]]; then echo "cache_dir=$CACHE_DIR"; fi
  } > "$CONFIG_FILE"
  chmod 600 "$CONFIG_FILE" 2>/dev/null || true
}

show_config_table() {
  local exists_txt="No creado (usa valores por defecto)"
  if [[ -f "$CONFIG_FILE" ]]; then exists_txt="Activo"; fi
  local c1=14 c2=32
  local sep_top sep_mid sep_bot
  sep_top="  ${muted}┌$(repeat_char '─' $((c1+2)))┬$(repeat_char '─' $((c2+2)))┐${reset}"
  sep_mid="  ${muted}├$(repeat_char '─' $((c1+2)))┼$(repeat_char '─' $((c2+2)))┤${reset}"
  sep_bot="  ${muted}└$(repeat_char '─' $((c1+2)))┴$(repeat_char '─' $((c2+2)))┘${reset}"

  section "⚙️  Preferencias (config)" "$accent"
  field "Archivo" "$CONFIG_FILE"
  field "Estado" "$exists_txt"
  printf '\n%s\n' "$sep_top"
  printf "  ${muted}│${reset} ${bold}%-${c1}s${reset} ${muted}│${reset} ${bold}%-${c2}s${reset} ${muted}│${reset}\n" "Clave" "Valor actual"
  printf '%s\n' "$sep_mid"
  printf "  ${muted}│${reset} %-${c1}s ${muted}│${reset} %-${c2}s ${muted}│${reset}\n" "cluster" "${DEFAULT_CLUSTER_CFG:-kubecafe}"
  printf "  ${muted}│${reset} %-${c1}s ${muted}│${reset} %-${c2}s ${muted}│${reset}\n" "profile" "${DEFAULT_PROFILE_CFG:-completo (defecto)}"
  printf "  ${muted}│${reset} %-${c1}s ${muted}│${reset} %-${c2}s ${muted}│${reset}\n" "cni" "${DEFAULT_CNI_CFG:-cilium (defecto)}"
  printf "  ${muted}│${reset} %-${c1}s ${muted}│${reset} %-${c2}s ${muted}│${reset}\n" "cache_dir" "${CACHE_DIR:-(sin cache)}"
  printf '%s\n' "$sep_bot"
}

run_config_cmd() {
  local changed=N
  while (( $# )); do
    case "$1" in
      --show|"") shift ;;
      --reset)
        rm -f "$CONFIG_FILE"
        DEFAULT_CLUSTER_CFG="kubecafe"
        DEFAULT_PROFILE_CFG=""
        DEFAULT_CNI_CFG=""
        CACHE_DIR=""
        echo "  ${good}✓${reset}  Preferencias restablecidas a los valores por defecto."
        show_config_table
        return 0 ;;
      --set-name)
        [[ -n "${2:-}" ]] || fail "Falta el valor de --set-name."
        [[ "$2" =~ ^[a-z0-9]([a-z0-9-]*[a-z0-9])?$ ]] || fail "Nombre inválido: $2."
        DEFAULT_CLUSTER_CFG="$2"; changed=S; shift 2 ;;
      --set-profile)
        [[ -n "${2:-}" ]] || fail "Falta el valor de --set-profile."
        case "$2" in basico|completo|personalizado) DEFAULT_PROFILE_CFG="$2"; changed=S ;; *) fail "Perfil inválido: $2." ;; esac
        shift 2 ;;
      --set-cni)
        [[ -n "${2:-}" ]] || fail "Falta el valor de --set-cni."
        case "$2" in cilium|calico|kindnet) DEFAULT_CNI_CFG="$2"; changed=S ;; *) fail "CNI inválido: $2." ;; esac
        shift 2 ;;
      --set-cache-dir)
        [[ -n "${2:-}" ]] || fail "Falta el valor de --set-cache-dir."
        CACHE_DIR="$2"; changed=S; shift 2 ;;
      --help|-h) usage; return 0 ;;
      *) fail "Opción desconocida para config: $1. Consulta --help." ;;
    esac
  done
  if [[ "$changed" == S ]]; then
    save_user_config
    echo "  ${good}✓${reset}  Preferencias guardadas en $CONFIG_FILE"
  fi
  show_config_table
}

interactive_config() {
  show_config_table
  local pick val
  pick="$(pick_item "¿Qué preferencia deseas cambiar?" \
    "1 · Clúster por defecto (cluster)" \
    "2 · Perfil por defecto (profile)" \
    "3 · CNI por defecto (cni)" \
    "4 · Carpeta de caché local (cache_dir)" \
    "5 · Restablecer valores por defecto")"
  check_back "$pick"
  case "${pick%% *}" in
    1)
      read -r -p "  ${bold}Nombre de clúster por defecto [$DEFAULT_CLUSTER_CFG] ›${reset} " val
      val="${val:-$DEFAULT_CLUSTER_CFG}"
      [[ "$val" =~ ^[a-z0-9]([a-z0-9-]*[a-z0-9])?$ ]] || fail "Nombre inválido: $val."
      DEFAULT_CLUSTER_CFG="$val"
      save_user_config ;;
    2)
      val="$(pick_item "Perfil por defecto" "completo" "basico" "personalizado")"
      check_back "$val"
      DEFAULT_PROFILE_CFG="$val"
      save_user_config ;;
    3)
      val="$(pick_item "CNI por defecto" "cilium" "calico" "kindnet")"
      check_back "$val"
      DEFAULT_CNI_CFG="$val"
      save_user_config ;;
    4)
      read -r -p "  ${bold}Carpeta de caché (ej. $HOME/.cache/kubecafe) ›${reset} " val
      CACHE_DIR="$val"
      save_user_config ;;
    5)
      rm -f "$CONFIG_FILE"
      DEFAULT_CLUSTER_CFG="kubecafe"; DEFAULT_PROFILE_CFG=""; DEFAULT_CNI_CFG=""; CACHE_DIR=""
      echo "  ${good}✓${reset}  Preferencias restablecidas."
      show_config_table
      return 0 ;;
  esac
  echo "  ${good}✓${reset}  Preferencias guardadas en $CONFIG_FILE"
  show_config_table
}
