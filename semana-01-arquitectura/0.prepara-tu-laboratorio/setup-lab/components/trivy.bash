install_trivy() {
  PHASE="instalar Trivy Operator (acotado al namespace default)"
  ensure_namespace "$TRIVY_NS"
  helm repo add aqua https://aquasecurity.github.io/helm-charts/ >/dev/null 2>&1 || true
  helm repo update aqua >/dev/null
  helm upgrade --install trivy-operator aqua/trivy-operator \
    --version "$TRIVY_VERSION" \
    --namespace "$TRIVY_NS" \
    --set targetNamespaces="default" \
    --set trivy.ignoreUnfixed=true \
    --set nodeCollector.tolerations[0].key="node-role.kubernetes.io/control-plane" \
    --set nodeCollector.tolerations[0].operator="Exists" \
    --set nodeCollector.tolerations[0].effect="NoSchedule" \
    --wait --timeout=300s
  echo "  ${good}✓${reset} Trivy Operator ($TRIVY_VERSION) instalado en '$TRIVY_NS' (escaneará namespace 'default')."
}

uninstall_trivy() {
  helm uninstall trivy-operator -n "$TRIVY_NS" 2>/dev/null || true
  delete_namespace_wait "$TRIVY_NS"
}

healthy_trivy() {
  kubectl get ns "$TRIVY_NS" >/dev/null 2>&1 &&
    ready deployment/trivy-operator "$TRIVY_NS"
}

installed_trivy() {
  kubectl --kubeconfig "$1" -n "$TRIVY_NS" get deployment trivy-operator >/dev/null 2>&1
}
