# Bash 3.2 (macOS): los índices son internos, nunca proceden de la CLI.
PRODUCTS=()
ADDONS=()
CLOUD=()
REMOVABLE=()
register_product() {
  local i=${#PRODUCTS[@]}
  PRODUCTS[i]=$1
  PRODUCT_TYPE[i]=$2
  PRODUCT_NS[i]=$3
  PRODUCT_VERSION[i]=$4
  PRODUCT_CNI[i]=$5
  PRODUCT_OWNER[i]=$6
  PRODUCT_DEPS[i]=$7
  if [[ "$2" == cloud ]]; then CLOUD+=("$1"); fi
  if [[ "$2" == extra ]]; then ADDONS+=("$1"); fi
  if [[ "$2" != red ]]; then REMOVABLE+=("$1"); fi
}
# @PRODUCTS@

product_index() {
  local i
  for i in "${!PRODUCTS[@]}"; do
    if [[ "${PRODUCTS[i]}" == "$1" ]]; then echo "$i"; return 0; fi
  done
  return 1
}

comp_namespace() {
  local i
  case "$1" in nodes|coredns) echo kube-system; return ;; esac
  i=$(product_index "$1") || return 1
  echo "${PRODUCT_NS[i]}"
}

PROMETHEUS_NS=$(comp_namespace prometheus)
ARGOCD_NS=$(comp_namespace argocd)
HARBOR_NS=$(comp_namespace harbor)
TRIVY_NS=$(comp_namespace trivy)

product_call() {
  local op="$1" product="$2"
  shift 2
  product_index "$product" >/dev/null || return 1
  "${op}_${product//-/_}" "$@"
}

compatible_product() {
  # El perfil con Cilium usa su propio proveedor L2.
  if [[ "$1" == metallb && "$2" == cilium ]]; then return 1; fi
  local i
  i=$(product_index "$1") || return 1
  [[ "${PRODUCT_CNI[i]}" == - || "${PRODUCT_CNI[i]}" == "$2" ]]
}

release_members() {
  local i j
  i=$(product_index "$1") || return 1
  for j in "${!PRODUCTS[@]}"; do
    if [[ "${PRODUCT_OWNER[j]}" == "${PRODUCT_OWNER[i]}" ]]; then echo "${PRODUCTS[j]}"; fi
  done
}

release_healthy() {
  local member members
  members=$(release_members "$1") || return 1
  for member in $members; do
    healthy "$member" || return 1
  done
}

show_catalog() {
  local i name version state req owner
  section "Catálogo de productos"
  printf '  %-16s %-12s %-15s %-12s %s\n' Producto Versión Namespace Estado Requisitos
  for i in "${!PRODUCTS[@]}"; do
    name=${PRODUCTS[i]}
    version=${PRODUCT_VERSION[i]}
    owner=${PRODUCT_OWNER[i]}
    req=${PRODUCT_DEPS[i]:--}
    if [[ "${PRODUCT_CNI[i]}" != - ]]; then
      req="CNI ${PRODUCT_CNI[i]}"
      if [[ -n "${PRODUCT_DEPS[i]}" ]]; then req+=" · requiere ${PRODUCT_DEPS[i]}"; fi
    fi
    if [[ "$name" == metallb ]]; then req="Kindnet o Calico"; fi
    if [[ "$owner" != "$name" ]]; then req="junto con $owner"; fi
    state=sin-consulta
    if [[ "$1" == live ]]; then
      if ! compatible_product "$name" "$CNI"; then state=bloqueado
      elif healthy "$name" >/dev/null 2>&1; then state=OK
      elif product_call installed "$name" "$KUBECONFIG"; then state=reparar
      else state=disponible
      fi
    fi
    printf '  %-16s %-12s %-15s %-12s %s\n' "$name" "${!version}" "${PRODUCT_NS[i]}" "$state" "$req"
  done
  echo "  Versiones de referencia del laboratorio. Usa install --component PRODUCTO --dry-run para ver el plan."
}

product_plan() {
  local i members
  i=$(product_index "$1") || fail "Componente inválido. Consulta catalog."
  members=$(release_members "$1" | paste -sd ' ' -)
  field "Componente" "$1"
  if [[ "${PRODUCT_CNI[i]}" != - ]]; then field "CNI requerido" "${PRODUCT_CNI[i]}"; fi
  if [[ -n "${PRODUCT_DEPS[i]}" ]]; then field "Requiere" "${PRODUCT_DEPS[i]}"; fi
  if [[ "$ACTION" == uninstall && "${PRODUCT_TYPE[i]}" == red ]]; then
    fail "El CNI y su LoadBalancer requieren recrear el clúster."
  fi
  if [[ "$members" != "$1" ]]; then field "Grupo Helm" "$members"; fi
}

# Validar el plan completo antes de modificar recursos.
check_product_plan() {
  local i j dep member
  i=$(product_index "$1") || fail "Producto desconocido."
  if [[ "$ACTION" == uninstall ]]; then
    for member in $(release_members "$1"); do
      for j in "${!PRODUCTS[@]}"; do
        if [[ " ${PRODUCT_DEPS[j]} " == *" $member "* ]] &&
            product_call installed "${PRODUCTS[j]}" "$KUBECONFIG"; then
          fail "Retira primero ${PRODUCTS[j]}, que requiere $member."
        fi
      done
    done
    return 0
  fi
  for dep in "$1" ${PRODUCT_DEPS[i]}; do
    compatible_product "$dep" "$CNI" || fail "$dep no es compatible con el CNI $CNI. Se conserva el clúster."
  done
}

ensure_dependencies() {
  local i dep
  i=$(product_index "$1") || return 1
  for dep in ${PRODUCT_DEPS[i]}; do
    if ! release_healthy "$dep"; then
      echo "  Preparando dependencia $dep para $1"
      bash "$SCRIPT_DIR/$(basename "${BASH_SOURCE[0]}")" install --name "$CLUSTER_NAME" --component "$dep"
      release_healthy "$dep" || fail "La dependencia $dep no está lista."
      load_plan
    fi
  done
}
