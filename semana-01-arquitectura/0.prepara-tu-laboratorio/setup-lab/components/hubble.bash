configure_hubble() {
  local enabled="$1"
  helm_pull_cached cilium https://helm.cilium.io/ "$CILIUM_VERSION" "$WORK"
  helm upgrade cilium "$WORK/cilium-$CILIUM_VERSION.tgz" --namespace kube-system --reuse-values \
    --set hubble.enabled=true --set hubble.relay.enabled="$enabled" --set hubble.ui.enabled="$enabled" \
    --wait --timeout 5m
}

install_hubble() { configure_hubble true; }

uninstall_hubble() {
  local remaining
  remaining=$(kubectl -n kube-system get deployment hubble-ui hubble-relay --ignore-not-found -o name)
  if [[ -n "$remaining" ]]; then
    configure_hubble false
    kubectl -n kube-system wait --for=delete deployment/hubble-ui deployment/hubble-relay --timeout=90s
  fi
}

access_hubble() {
  if healthy hubble >/dev/null 2>&1; then
    has_any=S
    rows+=("Hubble UI|kube-system|ClusterIP|http://localhost:12000")
    cmds+=("  Hubble UI · kubectl --context kind-$CLUSTER_NAME -n kube-system port-forward svc/hubble-ui 12000:80")
  fi
}

installed_hubble() {
  kubectl --kubeconfig "$1" -n kube-system get deployment/hubble-ui >/dev/null 2>&1
}

healthy_hubble() {
  cloud_ready kube-system deployment/hubble-ui deployment/hubble-relay
}
