install_metallb() {
  local range attempt output
  range=$(kubectl -n metallb-system get ipaddresspool kubecafe -o jsonpath='{.spec.addresses[0]}' 2>/dev/null || true)
  if [[ -z "$range" ]]; then range=$(docker_pool metallb); fi
  cloud_install metallb https://metallb.github.io/metallb "$METALLB_VERSION" --set frrk8s.enabled=false --set speaker.ignoreExcludeLB=true
  cat > "$WORK/metallb-pool.yaml" <<EOF
apiVersion: metallb.io/v1beta1
kind: IPAddressPool
metadata:
  name: kubecafe
  namespace: metallb-system
spec:
  addresses: ["$range"]
---
apiVersion: metallb.io/v1beta1
kind: L2Advertisement
metadata:
  name: kubecafe
  namespace: metallb-system
spec:
  ipAddressPools: [kubecafe]
EOF
  # Helm puede terminar antes de que el webhook acepte conexiones al reinstalar.
  for attempt in {1..10}; do
    if output=$(kubectl apply -f "$WORK/metallb-pool.yaml" 2>&1); then
      printf '%s\n' "$output"
      return 0
    fi
    printf '%s\n' "$output" >&2
    if [[ "$output" != *"failed calling webhook"*"metallb.io"* ]] ||
        [[ "$output" != *"connection refused"* && "$output" != *"no endpoints available"* ]]; then
      return 1
    fi
    (( attempt < 10 )) || return 1
    sleep 3
  done
}

uninstall_metallb() {
  if ! installed_metallb "$KUBECONFIG"; then return 0; fi
  kubectl -n metallb-system delete l2advertisement/kubecafe ipaddresspool/kubecafe --ignore-not-found
  cloud_remove metallb
}

installed_metallb() {
  kubectl --kubeconfig "$1" -n metallb-system get deployment/metallb-controller >/dev/null 2>&1
}

healthy_metallb() {
  cloud_ready metallb-system deployment/metallb-controller daemonset/metallb-speaker &&
    kubectl -n metallb-system get ipaddresspool/kubecafe l2advertisement/kubecafe >/dev/null
}
