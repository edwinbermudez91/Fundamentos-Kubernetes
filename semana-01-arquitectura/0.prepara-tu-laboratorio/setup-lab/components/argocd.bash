install_argocd() {
  PHASE="instalar Argo CD"
  local argo_ref="$ARGOCD_VERSION"
  ensure_namespace "$ARGOCD_NS"
  kubectl apply --server-side --force-conflicts -n "$ARGOCD_NS" -f "https://raw.githubusercontent.com/argoproj/argo-cd/${argo_ref}/manifests/install.yaml"
  kubectl -n "$ARGOCD_NS" rollout status deployment/argocd-server --timeout=300s
  if [[ "$INSTALL_LB" == S ]]; then
    kubectl -n "$ARGOCD_NS" patch svc argocd-server --type=merge -p '{"spec":{"type":"LoadBalancer"}}'
    echo "  ${good}✓${reset} Argo CD ($argo_ref) instalado en '$ARGOCD_NS' (LoadBalancer)."
  else
    echo "  ${good}✓${reset} Argo CD ($argo_ref) instalado en '$ARGOCD_NS' (ClusterIP)."
  fi
}

uninstall_argocd() {
  delete_namespace_wait "$ARGOCD_NS"
}

access_argocd() {
  if healthy argocd >/dev/null 2>&1; then
    has_any=S
    local a_type a_ip a_url
    a_type="$(kubectl -n "$ARGOCD_NS" get svc argocd-server -o jsonpath='{.spec.type}' 2>/dev/null || echo 'ClusterIP')"
    a_ip="$(kubectl -n "$ARGOCD_NS" get svc argocd-server -o jsonpath='{.status.loadBalancer.ingress[0].ip}' 2>/dev/null || true)"
    if [[ -n "$a_ip" ]]; then
      a_url="https://${a_ip}"
    else
      a_url="https://localhost:8081"
    fi
    rows+=("Argo CD|${ARGOCD_NS}|${a_type}|${a_url}")
    cmds+=("  ${bold}▸ Argo CD${reset} ${muted}(usuario: admin)${reset}
    Túnel : kubectl --context kind-$CLUSTER_NAME -n $ARGOCD_NS port-forward svc/argocd-server 8081:443
    Pass  : kubectl --context kind-$CLUSTER_NAME -n $ARGOCD_NS get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d; echo")
  fi
}

healthy_argocd() {
  kubectl get ns "$ARGOCD_NS" >/dev/null 2>&1 &&
    ready deployment/argocd-server "$ARGOCD_NS"
}

installed_argocd() {
  kubectl --kubeconfig "$1" -n "$ARGOCD_NS" get deployment argocd-server >/dev/null 2>&1
}
