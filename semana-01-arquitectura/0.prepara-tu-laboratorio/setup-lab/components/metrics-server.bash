fetch_metrics_server() {
  fetch "https://github.com/kubernetes-sigs/metrics-server/releases/download/$METRICS_VERSION/components.yaml" "$WORK/metrics.yaml"
}

install_metrics_server() {
  echo ""
  progress_bar 4 5 "Instalando metrics-server y Headlamp"
  echo "📊 Instalando metrics-server para Kind..."
  PHASE="instalar metrics-server"
  kubectl apply -f "$WORK/metrics.yaml"
  kubectl -n kube-system scale deployment metrics-server --replicas=1
  if ! kubectl -n kube-system get deployment metrics-server -o jsonpath='{.spec.template.spec.containers[0].args}' | grep -F -- --kubelet-insecure-tls >/dev/null; then
    kubectl -n kube-system patch deployment metrics-server --type='json' \
    -p='[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}]'
  fi
}

wait_metrics_server() {
  local attempt
  PHASE="validar metrics-server"
  kubectl -n kube-system rollout status deployment/metrics-server --timeout=180s
  kubectl wait --for=condition=Available apiservice/v1beta1.metrics.k8s.io --timeout=120s
  for attempt in {1..24}; do
    if kubectl top nodes --request-timeout=5s; then break; fi
    (( attempt < 24 )) || fail "No hay métricas. Revisa kubectl logs -n kube-system deployment/metrics-server."
    sleep 5
  done
}

uninstall_metrics_server() {
  kubectl -n kube-system delete deployment/metrics-server svc/metrics-server --ignore-not-found >/dev/null 2>&1 || true
  kubectl delete apiservice v1beta1.metrics.k8s.io --ignore-not-found >/dev/null 2>&1 || true
  INSTALL_METRICS=N
  save_plan
}

healthy_metrics_server() {
  ready deployment/metrics-server && kubectl top nodes --request-timeout=10s >/dev/null
}

installed_metrics_server() {
  kubectl --kubeconfig "$1" -n kube-system get deployment metrics-server >/dev/null 2>&1
}
