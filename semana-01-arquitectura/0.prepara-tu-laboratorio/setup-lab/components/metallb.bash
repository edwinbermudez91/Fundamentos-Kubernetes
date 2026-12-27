install_metallb() {
  local range
  range=$(kubectl -n metallb-system get ipaddresspool kubecafe -o jsonpath='{.spec.addresses[0]}' 2>/dev/null || true)
  if [[ -z "$range" ]]; then range=$(docker_pool metallb); fi
  cloud_install metallb https://metallb.github.io/metallb "$METALLB_VERSION" --set frrk8s.enabled=false --set speaker.ignoreExcludeLB=true
  kubectl apply -f - <<EOF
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
