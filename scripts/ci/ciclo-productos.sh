#!/usr/bin/env bash
set -euo pipefail
# Solo para clústeres desechables creados por el trabajo de integración.
cluster=${1:?indica el clúster temporal}
shift
[[ $cluster == kc171-* && $(kubectl config current-context) == "kind-$cluster" && $# -gt 0 ]] || exit 2
lab=semana-01-arquitectura/0.prepara-tu-laboratorio/setup-lab.sh
run() {
  echo "=== $1 $2 ==="
  bash "$lab" "$1" --name "$cluster" --component "$2"
}
for product in "$@"; do
  run install "$product"
  run verify "$product"
done
for (( i=$#; i>0; i-- )); do
  product=${!i}
  run uninstall "$product"
  if [[ $product == hubble ]]; then
    remaining=$(kubectl -n kube-system get deploy hubble-ui hubble-relay --ignore-not-found -o name)
    [[ -z $remaining ]] || exit 1
    run verify cilium
  else
    releases=$(helm list -A -q --filter "^$product$")
    [[ -z $releases ]] || exit 1
  fi
done
for product in "$@"; do
  run install "$product"
  run verify "$product"
done
