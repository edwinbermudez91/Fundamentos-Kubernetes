fetch_headlamp() {
  helm_pull_cached headlamp https://kubernetes-sigs.github.io/headlamp/ "$HEADLAMP_VERSION" "$WORK"
}

install_headlamp() {
  local HL_SVC_TYPE
  echo ""
  echo "🖥️  Instalando consola visual Headlamp..."
  PHASE="instalar Headlamp"
  if [[ "$INSTALL_CILIUM" == "S" && "$INSTALL_LB" == "S" ]]; then
    HL_SVC_TYPE="LoadBalancer"
  else
    HL_SVC_TYPE="NodePort"
  fi

  helm upgrade --install headlamp "$WORK/headlamp-$HEADLAMP_VERSION.tgz" --set clusterRoleBinding.clusterRoleName=cluster-admin \
    --namespace kube-system \
    --set service.type="$HL_SVC_TYPE"

  # Limpia el rol anterior de solo lectura si el clúster fue creado con una versión previa.
  kubectl delete clusterrolebinding kubecafe-headlamp-readonly-extras --ignore-not-found >/dev/null 2>&1 || true
  kubectl delete clusterrole kubecafe-headlamp-readonly-extras --ignore-not-found >/dev/null 2>&1 || true

  if [[ "$HL_SVC_TYPE" == LoadBalancer && -n "$(kubectl -n kube-system get svc headlamp -o jsonpath='{.spec.ports[0].nodePort}')" ]]; then
    kubectl patch svc headlamp -n kube-system --type=json \
      -p='[{"op":"replace","path":"/spec/allocateLoadBalancerNodePorts","value":false},{"op":"remove","path":"/spec/ports/0/nodePort"}]'
  fi
  kubectl -n kube-system scale deployment headlamp --replicas=1
  kubectl -n kube-system rollout status deployment/headlamp --timeout=180s
  if [[ "$HL_SVC_TYPE" == LoadBalancer ]]; then
    kubectl -n kube-system wait svc/headlamp --for=jsonpath='{.status.loadBalancer.ingress[0].ip}' --timeout=120s
  fi
}

uninstall_headlamp() {
  helm uninstall headlamp -n kube-system 2>/dev/null || true
  kubectl delete clusterrolebinding kubecafe-headlamp-readonly-extras --ignore-not-found >/dev/null 2>&1 || true
  kubectl delete clusterrole kubecafe-headlamp-readonly-extras --ignore-not-found >/dev/null 2>&1 || true
  kubectl delete clusterrolebinding kubecafe-headlamp-admin --ignore-not-found >/dev/null 2>&1 || true
  INSTALL_HEADLAMP=N
  save_plan
}

access_headlamp() {
  if [[ "$INSTALL_HEADLAMP" == S ]]; then
    has_any=S
    local hl_type hl_ip hl_url
    hl_type="$(kubectl -n kube-system get svc headlamp -o jsonpath='{.spec.type}' 2>/dev/null || echo 'ClusterIP')"
    hl_ip="$(kubectl -n kube-system get svc headlamp -o jsonpath='{.status.loadBalancer.ingress[0].ip}' 2>/dev/null || true)"
    if [[ -n "$hl_ip" ]]; then
      hl_url="http://${hl_ip}"
    else
      hl_url="http://localhost:8080"
    fi
    rows+=("Headlamp|kube-system|${hl_type}|${hl_url}")
    cmds+=("  ${bold}▸ Headlamp${reset} ${muted}(cluster-admin · acceso completo local)${reset}
    Túnel : kubectl --context kind-$CLUSTER_NAME -n kube-system port-forward svc/headlamp 8080:80
    Token : kubectl --context kind-$CLUSTER_NAME -n kube-system create token headlamp --duration=2h")
  fi
}

healthy_headlamp() {
  ready deployment/headlamp && kubectl -n kube-system get svc headlamp >/dev/null 2>&1 &&
    { [[ "$INSTALL_LB" == N ]] || [[ -n "$(kubectl -n kube-system get svc headlamp -o jsonpath='{.status.loadBalancer.ingress[0].ip}')" ]]; }
}

installed_headlamp() {
  kubectl --kubeconfig "$1" -n kube-system get deployment headlamp >/dev/null 2>&1
}
