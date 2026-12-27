fetch_cilium() {
  mkdir "$WORK/crds"
  for crd in gatewayclasses gateways httproutes referencegrants grpcroutes backendtlspolicies tlsroutes; do
    fetch "https://raw.githubusercontent.com/kubernetes-sigs/gateway-api/$GATEWAY_VERSION/config/crd/standard/gateway.networking.k8s.io_${crd}.yaml" "$WORK/crds/$crd.yaml"
  done
  helm_pull_cached cilium https://helm.cilium.io/ "$CILIUM_VERSION" "$WORK"
}

install_cilium() {
  local API_SERVER_IP replicas CILIUM_ARGS
  echo ""
  PHASE="instalar Gateway API y Cilium"
  progress_bar 3 5 "Instalando Gateway API y Cilium"
  kubectl apply --server-side -f "$WORK/crds"
  API_SERVER_IP="$(kubectl get nodes -l node-role.kubernetes.io/control-plane -o jsonpath='{.items[0].status.addresses[?(@.type=="InternalIP")].address}')"
  [[ -n "$API_SERVER_IP" ]] || fail "El control plane no tiene IP interna."
  CILIUM_ARGS=(
    --namespace kube-system
    --set ipam.mode=kubernetes
    --set kubeProxyReplacement=true
    --set k8sServiceHost="$API_SERVER_IP"
    --set k8sServicePort=6443
    --set gatewayAPI.enabled=true
  )
  if [[ "$INSTALL_LB" == "S" ]]; then
    CILIUM_ARGS+=(--set l2announcements.enabled=true --set externalIPs.enabled=true)
  fi

  # En un solo nodo las dos réplicas del operador competirían por el mismo host.
  if [[ "$WORKER_COUNT" == 0 ]]; then
    CILIUM_ARGS+=(--set operator.replicas=1)
  fi
  if [[ "$NEW" == N ]] && installed_hubble "$KUBECONFIG"; then
    CILIUM_ARGS+=(--set hubble.enabled=true --set hubble.relay.enabled=true --set hubble.ui.enabled=true)
  fi
  helm upgrade --install cilium "$WORK/cilium-$CILIUM_VERSION.tgz" "${CILIUM_ARGS[@]}"

  if [[ "$NEW" == N ]]; then
    replicas=2
    if [[ "$WORKER_COUNT" == 0 ]]; then replicas=1; fi
    kubectl -n kube-system scale deployment cilium-operator --replicas="$replicas"
  fi
  echo "⏳ Esperando a que los nodos y Cilium estén Ready..."
  kubectl -n kube-system rollout status daemonset/cilium --timeout=300s
  kubectl -n kube-system rollout status deployment/cilium-operator --timeout=180s
}

wait_cilium() {
  PHASE="validar GatewayClass de Cilium"
  kubectl wait --for=condition=Accepted gatewayclass/cilium --timeout=120s
}

healthy_cilium() {
  ready daemonset/cilium && ready deployment/cilium-operator &&
    [[ "$(kubectl get gatewayclass cilium --ignore-not-found -o jsonpath='{.status.conditions[?(@.type=="Accepted")].status}' 2>/dev/null)" == True ]]
}

installed_cilium() {
  kubectl --kubeconfig "$1" -n kube-system get daemonset cilium >/dev/null 2>&1
}
