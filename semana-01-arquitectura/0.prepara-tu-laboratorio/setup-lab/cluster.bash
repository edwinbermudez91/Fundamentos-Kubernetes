connect() {
  PHASE="conectar a kind-$CLUSTER_NAME"
  run_kind get kubeconfig --name "$CLUSTER_NAME" > "$WORK/kubeconfig"
  export KUBECONFIG="$WORK/kubeconfig"
  kubectl --request-timeout=10s get --raw=/readyz >/dev/null || fail "Revisa Docker y los nodos de Kind."
  CREATED=S
  PHASE="consultar el laboratorio"
}

# El ConfigMap describe lo esperado aunque desaparezca un Deployment.
save_plan() {
  local cni_ver=""
  if [[ "$CNI" == cilium ]]; then cni_ver="$CILIUM_VERSION"; elif [[ "$CNI" == calico ]]; then cni_ver="$CALICO_VERSION"; fi
  kubectl -n kube-system create configmap kubecafe-lab \
    --from-literal=workers="$WORKER_COUNT" --from-literal=cni="$CNI" \
    --from-literal=cilium="$INSTALL_CILIUM" \
    --from-literal=lb="$INSTALL_LB" --from-literal=metrics="$INSTALL_METRICS" \
    --from-literal=headlamp="$INSTALL_HEADLAMP" --from-literal=start="$LB_START" \
    --from-literal=stop="$LB_STOP" \
    --from-literal=k8s_version="$K8S_VERSION" \
    --from-literal=cni_version="$cni_ver" \
    --from-literal=gateway_version="$GATEWAY_VERSION" \
    --from-literal=metrics_version="$METRICS_VERSION" \
    --from-literal=headlamp_version="$HEADLAMP_VERSION" \
    --dry-run=client -o yaml | kubectl apply -f -
}

present() {
  local ns="${2:-kube-system}"
  if [[ -n "$(kubectl -n "$ns" get "$1" --ignore-not-found -o name 2>/dev/null)" ]]; then echo S; else echo N; fi
}

load_plan() {
  local plan
  plan="$(kubectl -n kube-system get cm kubecafe-lab --ignore-not-found -o jsonpath='{.data.workers}|{.data.cilium}|{.data.lb}|{.data.metrics}|{.data.headlamp}|{.data.start}|{.data.stop}|{.data.cni}|{.data.k8s_version}|{.data.cni_version}|{.data.gateway_version}|{.data.metrics_version}|{.data.headlamp_version}')"
  if [[ -n "$plan" ]]; then
    local saved_k8s="" saved_cni_ver="" saved_gw="" saved_metrics="" saved_hl=""
    IFS='|' read -r WORKER_COUNT INSTALL_CILIUM INSTALL_LB INSTALL_METRICS INSTALL_HEADLAMP LB_START LB_STOP CNI saved_k8s saved_cni_ver saved_gw saved_metrics saved_hl <<< "$plan"
    [[ "$WORKER_COUNT" =~ ^(0|[1-9][0-9]*)$ && "$INSTALL_CILIUM$INSTALL_LB$INSTALL_METRICS$INSTALL_HEADLAMP" =~ ^[SN]{4}$ ]] || fail "Configuración kubecafe-lab inválida."
    if [[ -z "$CNI" ]]; then
      if [[ "$INSTALL_CILIUM" == S ]]; then
        CNI=cilium
      elif [[ "$(present daemonset/calico-node)" == S ]]; then
        CNI=calico
      else
        CNI=kindnet
      fi
    fi
    if [[ -n "$saved_k8s" ]]; then K8S_VERSION="$saved_k8s"; fi
    if [[ "$CNI" == cilium && -n "$saved_cni_ver" ]]; then CILIUM_VERSION="$saved_cni_ver"; fi
    if [[ "$CNI" == calico && -n "$saved_cni_ver" ]]; then CALICO_VERSION="$saved_cni_ver"; fi
    if [[ -n "$saved_gw" ]]; then GATEWAY_VERSION="$saved_gw"; fi
    if [[ -n "$saved_metrics" ]]; then METRICS_VERSION="$saved_metrics"; fi
    if [[ -n "$saved_hl" ]]; then HEADLAMP_VERSION="$saved_hl"; fi
  else
    echo "Sin perfil guardado. Comprobando los componentes detectados."
    WORKER_COUNT=$(run_kind get nodes --name "$CLUSTER_NAME" | grep -c worker || true)
    INSTALL_CILIUM=$(present daemonset/cilium)
    INSTALL_LB=N
    if [[ "$INSTALL_CILIUM" == S ]]; then
      CNI=cilium
      INSTALL_LB=$(present ciliumloadbalancerippool/kubecafe-docker-pool)
      if [[ "$INSTALL_LB" == S ]]; then
        read -r LB_START LB_STOP <<< "$(kubectl get ciliumloadbalancerippool kubecafe-docker-pool --ignore-not-found -o jsonpath='{.spec.blocks[0].start}{" "}{.spec.blocks[0].stop}')"
      fi
    elif [[ "$(present daemonset/calico-node)" == S ]]; then
      CNI=calico
    else
      CNI=kindnet
    fi
    INSTALL_METRICS=$(present deployment/metrics-server)
    INSTALL_HEADLAMP=$(present deployment/headlamp)
  fi
}
