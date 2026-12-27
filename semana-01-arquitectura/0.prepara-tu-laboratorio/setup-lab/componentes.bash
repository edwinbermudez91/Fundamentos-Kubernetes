ensure_namespace() {
  local ns="$1" phase
  phase="$(kubectl get ns "$ns" -o jsonpath='{.status.phase}' 2>/dev/null || true)"
  if [[ "$phase" == Terminating ]]; then
    echo "  ⏳ Esperando a que termine de eliminarse el namespace '$ns'..."
    kubectl wait --for=delete "ns/$ns" --timeout=180s
  fi
  kubectl create namespace "$ns" --dry-run=client -o yaml | kubectl apply -f -
}

delete_namespace_wait() {
  local ns="$1"
  if kubectl get ns "$ns" >/dev/null 2>&1; then
    echo "  ⏳ Eliminando namespace '$ns' (esperando finalización)..."
    kubectl delete ns "$ns" --ignore-not-found --wait=true --timeout=180s || \
      kubectl wait --for=delete "ns/$ns" --timeout=180s || true
  fi
}

install_v14_component() {
  local comp="$1"
  case "$comp" in
    prometheus|grafana)
      PHASE="instalar Prometheus y Grafana (kube-prometheus-stack)"
      ensure_namespace "$PROMETHEUS_NS"
      helm repo add prometheus-community https://prometheus-community.github.io/helm-charts >/dev/null 2>&1 || true
      helm repo update prometheus-community >/dev/null
      local g_args=()
      if [[ "$INSTALL_LB" == S ]]; then
        g_args+=(--set grafana.service.type=LoadBalancer)
      else
        g_args+=(--set grafana.service.type=NodePort --set grafana.service.nodePort=30300)
      fi
      helm upgrade --install "$PROMETHEUS_RELEASE" prometheus-community/kube-prometheus-stack \
        --version "$PROMETHEUS_VERSION" \
        --namespace "$PROMETHEUS_NS" \
        --set alertmanager.enabled=false \
        --set grafana.adminPassword="${GRAFANA_PASSWORD:-KubeCafe2026!}" \
        --set prometheus.prometheusSpec.serviceMonitorSelectorNilUsesHelmValues=false \
        "${g_args[@]}" \
        --wait --timeout=300s
      if [[ "$INSTALL_LB" == S ]]; then
        echo "  ${good}✓${reset} Prometheus y Grafana ($PROMETHEUS_VERSION) instalados en '$PROMETHEUS_NS' (Grafana LoadBalancer)."
      else
        echo "  ${good}✓${reset} Prometheus y Grafana ($PROMETHEUS_VERSION) instalados en '$PROMETHEUS_NS' (Grafana NodePort :30300)."
      fi
      ;;
    argocd)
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
      ;;
    harbor)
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
      ;;
    trivy)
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
      ;;
  esac
}

access() {
  local has_any=N
  local rows=() cmds=()
  local c1=16 c2=13 c3=16 c4=26
  local sep_top sep_mid sep_bot
  sep_top="  ${muted}┌$(repeat_char '─' $((c1+2)))┬$(repeat_char '─' $((c2+2)))┬$(repeat_char '─' $((c3+2)))┬$(repeat_char '─' $((c4+2)))┐${reset}"
  sep_mid="  ${muted}├$(repeat_char '─' $((c1+2)))┼$(repeat_char '─' $((c2+2)))┼$(repeat_char '─' $((c3+2)))┼$(repeat_char '─' $((c4+2)))┤${reset}"
  sep_bot="  ${muted}└$(repeat_char '─' $((c1+2)))┴$(repeat_char '─' $((c2+2)))┴$(repeat_char '─' $((c3+2)))┴$(repeat_char '─' $((c4+2)))┘${reset}"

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

  section "Consolas y accesos disponibles" "$accent"
  if [[ "$has_any" == N ]]; then
    echo "  No hay consolas web instaladas todavía. Usa: ./setup-lab.sh install --component headlamp"
    return 0
  fi

  printf '%s\n' "$sep_top"
  printf "  ${muted}│${reset} ${bold}%-${c1}s${reset} ${muted}│${reset} ${bold}%-${c2}s${reset} ${muted}│${reset} ${bold}%-${c3}s${reset} ${muted}│${reset} ${bold}%-${c4}s${reset} ${muted}│${reset}\n" \
    "Consola" "Namespace" "Tipo" "URL / Acceso"
  printf '%s\n' "$sep_mid"
  local row name ns tipo url
  for row in "${rows[@]}"; do
    IFS='|' read -r name ns tipo url <<< "$row"
    printf "  ${muted}│${reset} %-${c1}s ${muted}│${reset} %-${c2}s ${muted}│${reset} %-${c3}s ${muted}│${reset} %-${c4}s ${muted}│${reset}\n" \
      "$name" "$ns" "$tipo" "$url"
  done
  printf '%s\n' "$sep_bot"

  section "Comandos rápidos" "$muted"
  local block
  for block in "${cmds[@]}"; do
    printf '%s\n\n' "$block"
  done
}

uninstall_component() {
  local comp="$1"
  PHASE="desinstalar $comp"
  case "$comp" in
    cilium|calico|loadbalancer)
      fail "Quitar o cambiar el CNI/LoadBalancer base exige recrear el clúster. Se conserva el laboratorio." ;;
    headlamp)
      helm uninstall headlamp -n kube-system 2>/dev/null || true
      kubectl delete clusterrolebinding kubecafe-headlamp-readonly-extras --ignore-not-found >/dev/null 2>&1 || true
      kubectl delete clusterrole kubecafe-headlamp-readonly-extras --ignore-not-found >/dev/null 2>&1 || true
      kubectl delete clusterrolebinding kubecafe-headlamp-admin --ignore-not-found >/dev/null 2>&1 || true
      INSTALL_HEADLAMP=N
      save_plan ;;
    metrics-server)
      kubectl -n kube-system delete deployment metrics-server svc metrics-server --ignore-not-found >/dev/null 2>&1 || true
      kubectl delete apiservice v1beta1.metrics.k8s.io --ignore-not-found >/dev/null 2>&1 || true
      INSTALL_METRICS=N
      save_plan ;;
    prometheus|grafana)
      helm uninstall "$PROMETHEUS_RELEASE" -n "$PROMETHEUS_NS" 2>/dev/null || true
      delete_namespace_wait "$PROMETHEUS_NS" ;;
    argocd)
      delete_namespace_wait "$ARGOCD_NS" ;;
    harbor)
      helm uninstall harbor -n "$HARBOR_NS" 2>/dev/null || true
      delete_namespace_wait "$HARBOR_NS" ;;
    trivy)
      helm uninstall trivy-operator -n "$TRIVY_NS" 2>/dev/null || true
      delete_namespace_wait "$TRIVY_NS" ;;
    *) fail "Componente inválido para desinstalar: $comp." ;;
  esac
  echo "  ${good}✓${reset}  Componente '$comp' desinstalado ($(elapsed))."
}
