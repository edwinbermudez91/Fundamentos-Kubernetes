install_prometheus() {
  PHASE="instalar Prometheus y Grafana (kube-prometheus-stack)"
  ensure_namespace "$PROMETHEUS_NS"
  helm repo add prometheus-community https://prometheus-community.github.io/helm-charts >/dev/null 2>&1 || true
  helm repo update prometheus-community >/dev/null
  local g_args=()
  configure_grafana
  helm upgrade --install "$PROMETHEUS_RELEASE" prometheus-community/kube-prometheus-stack \
    --version "$PROMETHEUS_VERSION" \
    --namespace "$PROMETHEUS_NS" \
    --set alertmanager.enabled=false \
    --set prometheus.prometheusSpec.serviceMonitorSelectorNilUsesHelmValues=false \
    "${g_args[@]}" \
    --wait --timeout=300s
  if [[ "$INSTALL_LB" == S ]]; then
    echo "  ${good}✓${reset} Prometheus y Grafana ($PROMETHEUS_VERSION) instalados en '$PROMETHEUS_NS' (Grafana LoadBalancer)."
  else
    echo "  ${good}✓${reset} Prometheus y Grafana ($PROMETHEUS_VERSION) instalados en '$PROMETHEUS_NS' (Grafana NodePort :30300)."
  fi
}

uninstall_prometheus() {
  helm uninstall "$PROMETHEUS_RELEASE" -n "$PROMETHEUS_NS" 2>/dev/null || true
  delete_namespace_wait "$PROMETHEUS_NS"
}

healthy_prometheus() {
  kubectl get ns "$PROMETHEUS_NS" >/dev/null 2>&1 &&
    kubectl -n "$PROMETHEUS_NS" get pods -l app.kubernetes.io/name=prometheus --no-headers 2>/dev/null | grep "Running" >/dev/null
}

installed_prometheus() {
  kubectl --kubeconfig "$1" -n "$PROMETHEUS_NS" get pods -l app.kubernetes.io/name=prometheus --no-headers 2>/dev/null | grep . >/dev/null
}
