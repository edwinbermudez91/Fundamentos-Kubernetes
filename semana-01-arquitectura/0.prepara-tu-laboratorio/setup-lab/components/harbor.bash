install_harbor() {
  PHASE="instalar Harbor Registry"
  ensure_namespace "$HARBOR_NS"
  helm repo add harbor https://helm.goharbor.io >/dev/null 2>&1 || true
  helm repo update harbor >/dev/null
  local h_args=()
  if [[ "$INSTALL_LB" == S ]]; then
    h_args+=(--set expose.type=loadBalancer --set expose.tls.enabled=false)
  else
    h_args+=(--set expose.type=nodePort --set expose.tls.enabled=false --set expose.nodePort.ports.http.nodePort=30002 --set externalURL="http://harbor.local:30002")
  fi
  helm upgrade --install harbor harbor/harbor \
    --version "$HARBOR_VERSION" \
    --namespace "$HARBOR_NS" \
    "${h_args[@]}" \
    --set harborAdminPassword="${HARBOR_PASSWORD:-Harbor12345}" \
    --set trivy.enabled=true \
    --wait --timeout=420s
  if [[ "$INSTALL_LB" == S ]]; then
    echo "  ${good}✓${reset} Harbor ($HARBOR_VERSION) instalado en '$HARBOR_NS' (LoadBalancer)."
  else
    echo "  ${good}✓${reset} Harbor ($HARBOR_VERSION) instalado en '$HARBOR_NS' (NodePort :30002)."
  fi
}

uninstall_harbor() {
  helm uninstall harbor -n "$HARBOR_NS" 2>/dev/null || true
  delete_namespace_wait "$HARBOR_NS"
}

access_harbor() {
  if healthy harbor >/dev/null 2>&1; then
    has_any=S
    local hb_type hb_ip hb_url
    hb_type="$(kubectl -n "$HARBOR_NS" get svc harbor -o jsonpath='{.spec.type}' 2>/dev/null || echo 'ClusterIP')"
    hb_ip="$(kubectl -n "$HARBOR_NS" get svc harbor -o jsonpath='{.status.loadBalancer.ingress[0].ip}' 2>/dev/null || true)"
    if [[ -n "$hb_ip" ]]; then
      hb_url="http://${hb_ip}"
    elif [[ "$hb_type" == NodePort ]]; then
      hb_type="NodePort :30002"
      hb_url="http://harbor.local:30002"
    else
      hb_url="http://localhost:30002"
    fi
    rows+=("Harbor Registry|${HARBOR_NS}|${hb_type}|${hb_url}")
    cmds+=("  ${bold}▸ Harbor Registry${reset} ${muted}(usuario: admin)${reset}
    Túnel : kubectl --context kind-$CLUSTER_NAME -n $HARBOR_NS port-forward svc/harbor 30002:80
    Pass  : kubectl --context kind-$CLUSTER_NAME -n $HARBOR_NS get secret harbor-core -o jsonpath='{.data.HARBOR_ADMIN_PASSWORD}' | base64 -d; echo")
  fi
}

healthy_harbor() {
  kubectl get ns "$HARBOR_NS" >/dev/null 2>&1 &&
    ready deployment/harbor-core "$HARBOR_NS"
}

installed_harbor() {
  kubectl --kubeconfig "$1" -n "$HARBOR_NS" get deployment harbor-core >/dev/null 2>&1
}
