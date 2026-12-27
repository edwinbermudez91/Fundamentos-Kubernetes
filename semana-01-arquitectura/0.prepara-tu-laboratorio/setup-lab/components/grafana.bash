configure_grafana() {
  # g_args pertenece a install_prometheus, que instala el chart compartido.
  if [[ "$INSTALL_LB" == S ]]; then
    g_args+=(--set grafana.service.type=LoadBalancer)
  else
    g_args+=(--set grafana.service.type=NodePort --set grafana.service.nodePort=30300)
  fi
  g_args+=(--set grafana.adminPassword="${GRAFANA_PASSWORD:-KubeCafe2026!}")
}

install_grafana() {
  install_prometheus
}

uninstall_grafana() {
  uninstall_prometheus
}

access_grafana() {
  if healthy grafana >/dev/null 2>&1; then
    has_any=S
    local g_type g_ip g_url
    g_type="$(kubectl -n "$PROMETHEUS_NS" get svc "${PROMETHEUS_RELEASE}-grafana" -o jsonpath='{.spec.type}' 2>/dev/null || echo 'ClusterIP')"
    g_ip="$(kubectl -n "$PROMETHEUS_NS" get svc "${PROMETHEUS_RELEASE}-grafana" -o jsonpath='{.status.loadBalancer.ingress[0].ip}' 2>/dev/null || true)"
    if [[ -n "$g_ip" ]]; then
      g_url="http://${g_ip}"
    elif [[ "$g_type" == NodePort ]]; then
      g_type="NodePort :30300"
      g_url="http://localhost:3000"
    else
      g_url="http://localhost:3000"
    fi
    rows+=("Grafana|${PROMETHEUS_NS}|${g_type}|${g_url}")
    cmds+=("  ${bold}▸ Grafana${reset} ${muted}(usuario: admin)${reset}
    Túnel : kubectl --context kind-$CLUSTER_NAME -n $PROMETHEUS_NS port-forward svc/${PROMETHEUS_RELEASE}-grafana 3000:80
    Pass  : kubectl --context kind-$CLUSTER_NAME -n $PROMETHEUS_NS get secret ${PROMETHEUS_RELEASE}-grafana -o jsonpath='{.data.admin-password}' | base64 -d; echo")
  fi
}

healthy_grafana() {
  kubectl get ns "$PROMETHEUS_NS" >/dev/null 2>&1 &&
    ready "deployment/${PROMETHEUS_RELEASE}-grafana" "$PROMETHEUS_NS"
}

installed_grafana() {
  kubectl --kubeconfig "$1" -n "$PROMETHEUS_NS" get deployment "${PROMETHEUS_RELEASE}-grafana" >/dev/null 2>&1
}
