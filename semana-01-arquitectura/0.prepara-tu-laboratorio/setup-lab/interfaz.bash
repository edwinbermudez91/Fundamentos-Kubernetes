# Repite un carácter UTF-8 de forma portable (GNU tr opera por bytes y rompe multibyte).
repeat_char() {
  local ch="$1" n="$2" out="" i
  for ((i = 0; i < n; i++)); do out+="$ch"; done
  printf '%s' "$out"
}

# Dibuja una tarjeta superior estilizada con bordes redondeados y acento de marca.
print_banner() {
  local sub="$1"
  local w=64
  (( cols < 68 )) && w=$(( cols - 4 ))
  (( w < 32 )) && w=32
  local line
  line="$(repeat_char '─' "$w")"
  local t1="☕ KubeCafé Lab Manager  v$SCRIPT_VERSION"
  local t2="EHBC Tecnología · @edwinbermudez91"
  local t3="Cloud Native Medellín · $sub"
  if (( ${#t2} > w - 4 )); then t2="${t2:0:$((w - 7))}..."; fi
  if (( ${#t3} > w - 4 )); then t3="${t3:0:$((w - 7))}..."; fi
  printf '\n  %s╭%s╮%s\n' "$accent" "$line" "$reset"
  printf '  %s│%s  %s%s%s%*s%s│%s\n' "$accent" "$reset" "$bold" "$t1" "$reset" "$(( w - 3 - ${#t1} > 0 ? w - 3 - ${#t1} : 0 ))" '' "$accent" "$reset"
  printf '  %s│%s  %s%s%s%*s%s│%s\n' "$accent" "$reset" "$orange" "$t2" "$reset" "$(( w - 2 - ${#t2} > 0 ? w - 2 - ${#t2} : 0 ))" '' "$accent" "$reset"
  printf '  %s│%s  %s%s%s%*s%s│%s\n' "$accent" "$reset" "$muted" "$t3" "$reset" "$(( w - 2 - ${#t3} > 0 ? w - 2 - ${#t3} : 0 ))" '' "$accent" "$reset"
  printf '  %s╰%s╯%s\n' "$accent" "$line" "$reset"
}

section() {
  local col="${2:-$accent}"
  if (( cols >= 68 )); then
    local pad=$(( 60 - ${#1} ))
    (( pad < 4 )) && pad=4
    printf '\n  %s▸ %s %s%s%s\n' "$col" "$1" "$muted" "$(repeat_char '─' "$pad")" "$reset"
  else
    printf '\n  %s▸ %s%s\n' "$col" "$1" "$reset"
  fi
}
# printf mide bytes en algunas versiones de Bash. Separar el relleno del texto.
field() { printf '  %s%s%s%*s%s%s%s\n' "$muted" "$1" "$reset" "$((16-${#1} > 0 ? 16-${#1} : 1))" '' "$bold" "$2" "$reset"; }
option() { printf '  %s[%*s]%s %s\n' "${3:-$accent}" "${OPTION_WIDTH:-2}" "$1" "$reset" "$2"; }
pair() {
  if (( cols >= 68 )); then
    printf '  %s[%*s]%s %s%*s' "${5:-$accent}" "${OPTION_WIDTH:-2}" "$1" "$reset" "$2" "$((28-${#2} > 0 ? 28-${#2} : 1))" ''
  else
    option "$1" "$2" "${5:-$accent}"
  fi
  option "$3" "$4" "${5:-$accent}"
}
feature() {
  if [[ "$2" == S ]]; then
    printf '  %s + %s %s\n' "$good" "$reset" "$1"
  else
    printf '  %s -  %s (omitido)%s\n' "$muted" "$1" "$reset"
  fi
}

# Selector interactivo: usa Gum (flechas) si está disponible o menú numerado en Bash.
# Dentro del menú principal (KUBECAFE_IN_MENU=1), añade siempre [0] ← Volver al menú principal.
pick_item() {
  local title="$1"; shift
  local items=("$@")
  local allow_back="${KUBECAFE_IN_MENU:-0}"
  local back_label="← Volver al menú principal"
  if [[ "$HAS_GUM" == S ]]; then
    local g_items=("${items[@]}")
    if [[ "$allow_back" == 1 ]]; then g_items+=("$back_label"); fi
    local picked
    picked="$(gum choose --header "  $title" --cursor "❯ " --cursor.foreground "#06B6D4" "${g_items[@]}")" || { echo "__KUBECAFE_BACK__"; return 0; }
    if [[ "$allow_back" == 1 && "$picked" == "$back_label" ]]; then
      echo "__KUBECAFE_BACK__"
      return 0
    fi
    echo "$picked"
  else
    section "$title" "$purple" >&2
    local i=1
    for item in "${items[@]}"; do
      option "$i" "$item" "$purple" >&2
      i=$((i+1))
    done
    if [[ "$allow_back" == 1 ]]; then
      option 0 "$back_label" "$muted" >&2
    fi
    local sel
    printf '\n' >&2
    read -r -p "  ${bold}Elige una opción [1] ›${reset} " sel || { if [[ "$allow_back" == 1 ]]; then echo "__KUBECAFE_BACK__"; return 0; fi; fail "Entrada cancelada."; }
    sel="${sel:-1}"
    if [[ "$allow_back" == 1 && ( "$sel" == 0 || "$sel" == b || "$sel" == B || "$sel" == volver || "$sel" == atras ) ]]; then
      echo "__KUBECAFE_BACK__"
      return 0
    fi
    if [[ ! "$sel" =~ ^[0-9]+$ ]] || (( sel < 1 || sel > ${#items[@]} )); then
      fail "Opción inválida."
    fi
    echo "${items[$((sel-1))]}"
  fi
}

check_back() {
  if [[ "$1" == "__KUBECAFE_BACK__" ]]; then exit 11; fi
}

progress_bar() {
  local current="$1" total="$2" label="${3:-}"
  local width=28 filled empty bar pct
  (( total > 0 )) || total=1
  (( current <= total )) || current=$total
  filled=$(( current * width / total ))
  empty=$(( width - filled ))
  pct=$(( current * 100 / total ))
  bar="$(repeat_char '█' "$filled")$(repeat_char '░' "$empty")"
  printf '  %s%s%s %3d%%  %s%s%s\n' "$good" "$bar" "$reset" "$pct" "$muted" "$label" "$reset"
}

elapsed() {
  local now
  now=$(date +%s)
  printf '%ds' "$(( now - START_TS ))"
}
