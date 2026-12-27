# Descarga los componentes seleccionados antes de tocar el clúster anterior.
PHASE="preparar las dependencias"
if [[ "$DO_CILIUM" == S || "$DO_CALICO" == S || "$DO_METRICS" == S ]]; then
  command -v curl >/dev/null || fail "Instala curl para descargar los manifiestos."
fi
echo "📦 Verificando las descargas necesarias..."
progress_bar 1 5 "Descargando manifiestos y charts"
KIND_CFG="$WORK/kind.yaml"
fetch() {
  local url="$1" dest="$2" cached=""
  if [[ -n "$CACHE_DIR" ]]; then
    mkdir -p "$CACHE_DIR"
    cached="$CACHE_DIR/$(basename "$dest")"
    if [[ -s "$cached" ]]; then
      cp "$cached" "$dest"
      return 0
    fi
  fi
  curl -fsSL --retry 3 --connect-timeout 15 --max-time 120 "$url" -o "$dest"
  if [[ -n "$cached" ]]; then cp "$dest" "$cached"; fi
}
helm_pull_cached() {
  local chart="$1" repo="$2" ver="$3" dest_dir="$4"
  local tgz="$dest_dir/$chart-$ver.tgz" cached=""
  if [[ -n "$CACHE_DIR" ]]; then
    mkdir -p "$CACHE_DIR"
    cached="$CACHE_DIR/$chart-$ver.tgz"
    if [[ -s "$cached" ]]; then
      cp "$cached" "$tgz"
      return 0
    fi
  fi
  helm pull "$chart" --repo "$repo" --version "$ver" --destination "$dest_dir"
  if [[ -n "$cached" && -s "$tgz" ]]; then cp "$tgz" "$cached"; fi
}
if [[ "$DO_LB" == S ]]; then
  python3 -c 'import ipaddress' || fail "Instala Python 3 para calcular el rango IPv4."
fi
if [[ "$DO_CILIUM" == S ]]; then
  mkdir "$WORK/crds"
  for crd in gatewayclasses gateways httproutes referencegrants grpcroutes backendtlspolicies tlsroutes; do
    fetch "https://raw.githubusercontent.com/kubernetes-sigs/gateway-api/$GATEWAY_VERSION/config/crd/standard/gateway.networking.k8s.io_${crd}.yaml" "$WORK/crds/$crd.yaml"
  done
  helm_pull_cached cilium https://helm.cilium.io/ "$CILIUM_VERSION" "$WORK"
fi
if [[ "$DO_CALICO" == S ]]; then
  fetch "https://raw.githubusercontent.com/projectcalico/calico/$CALICO_VERSION/manifests/calico.yaml" "$WORK/calico.yaml"
fi
if [[ "$DO_METRICS" == S ]]; then
  fetch "https://github.com/kubernetes-sigs/metrics-server/releases/download/$METRICS_VERSION/components.yaml" "$WORK/metrics.yaml"
fi
if [[ "$DO_HEADLAMP" == S ]]; then
  helm_pull_cached headlamp https://kubernetes-sigs.github.io/headlamp/ "$HEADLAMP_VERSION" "$WORK"
fi
if [[ "$NEW" == S ]]; then
  docker image inspect "$NODE_IMAGE" >/dev/null 2>&1 || docker pull "$NODE_IMAGE"

  cat > "$KIND_CFG" <<EOF
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
EOF

  if [[ "$CNI" == cilium ]]; then
    cat >> "$KIND_CFG" <<EOF
networking:
  disableDefaultCNI: true
  kubeProxyMode: "none"
EOF
  elif [[ "$CNI" == calico ]]; then
    cat >> "$KIND_CFG" <<EOF
networking:
  disableDefaultCNI: true
  podSubnet: "192.168.0.0/16"
EOF
  fi

  cat >> "$KIND_CFG" <<EOF
nodes:
  - role: control-plane
EOF

  for ((i = 1; i <= WORKER_COUNT; i++)); do
    echo "  - role: worker" >> "$KIND_CFG"
  done

  echo ""
  if [[ "$ACTION" == recreate ]]; then
    PHASE="recrear el clúster"
    confirm_delete "$CLUSTER_NAME"
    run_kind delete cluster --name "$CLUSTER_NAME"
  fi
  PHASE="crear el clúster"
  progress_bar 2 5 "Creando clúster Kind"
  echo "🔨 Creando clúster Kind '$CLUSTER_NAME' (1 control-plane + $WORKER_COUNT worker(s))..."
  run_kind create cluster --name "$CLUSTER_NAME" --config "$KIND_CFG" --image "$NODE_IMAGE"
  connect
fi
# Registrar la intención antes del despliegue para diagnosticar instalaciones interrumpidas.
PHASE="guardar el perfil del laboratorio"
save_plan

# 4. Instalar Gateway API CRDs + Cilium
if [[ "$DO_CILIUM" == S ]]; then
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
  helm upgrade --install cilium "$WORK/cilium-$CILIUM_VERSION.tgz" "${CILIUM_ARGS[@]}"

  if [[ "$NEW" == N ]]; then
    replicas=2
    if [[ "$WORKER_COUNT" == 0 ]]; then replicas=1; fi
    kubectl -n kube-system scale deployment cilium-operator --replicas="$replicas"
  fi
  echo "⏳ Esperando a que los nodos y Cilium estén Ready..."
  kubectl -n kube-system rollout status daemonset/cilium --timeout=300s
  kubectl -n kube-system rollout status deployment/cilium-operator --timeout=180s
fi

# 4b. Instalar Calico CNI (sin LoadBalancer de Cilium ni Gateway API)
if [[ "$DO_CALICO" == S ]]; then
  echo ""
  PHASE="instalar Calico CNI"
  progress_bar 3 5 "Instalando Calico CNI ($CALICO_VERSION)"
  kubectl apply -f "$WORK/calico.yaml"
  echo "⏳ Esperando a que Calico y los nodos estén Ready..."
  kubectl -n kube-system rollout status daemonset/calico-node --timeout=300s
  kubectl -n kube-system rollout status deployment/calico-kube-controllers --timeout=180s
fi

if [[ "$NEW" == S || "$DO_CILIUM" == S || "$DO_CALICO" == S ]]; then
  PHASE="validar los nodos y CoreDNS"
  kubectl wait --for=condition=Ready nodes --all --timeout=120s
  kubectl -n kube-system rollout status deployment/coredns --timeout=180s
  if [[ "$INSTALL_CILIUM" == S ]]; then
    PHASE="validar GatewayClass de Cilium"
    kubectl wait --for=condition=Accepted gatewayclass/cilium --timeout=120s
  fi
fi

# 5. Usar el CIDR real y excluir direcciones ocupadas en la red de Docker.
if [[ "$DO_LB" == S ]]; then
  PHASE="calcular el rango de LoadBalancer"
  docker network inspect kind > "$WORK/network.json"
  pool() {
    python3 - "$WORK/network.json" "$@" <<'PYTHON'
import ipaddress as ip
import json
import sys

with open(sys.argv[1]) as source:
    data = json.load(source)[0]
config = next((c for c in data["IPAM"]["Config"] if "." in c.get("Subnet", "")), None)
if not config:
    sys.exit("No se encontró una subred IPv4 en la red kind.")
net = ip.ip_network(config["Subnet"])
used = {net.network_address, net.broadcast_address}
if config.get("Gateway"):
    used.add(ip.ip_address(config["Gateway"]))
for container in data["Containers"].values():
    if container.get("IPv4Address"):
        used.add(ip.ip_interface(container["IPv4Address"]).ip)

if len(sys.argv) == 2:
    busy = sorted(addr for addr in used if addr in net)
    gaps = [(int(b)-int(a)-1, b) for a, b in zip(busy, busy[1:])]
    size, upper = max(gaps, default=(0, None))
    if not size:
        sys.exit("No hay direcciones IPv4 libres.")
    end = upper - min(15, max(1, size-40))
    print(net, max(upper-size, end-40), end)
else:
    try:
        start, end = map(ip.IPv4Address, sys.argv[2:])
    except ValueError:
        sys.exit("Introduce direcciones IPv4 válidas.")
    if not (start in net and end in net and start <= end):
        sys.exit(f"El rango debe estar ordenado y dentro de {net}.")
    if any(start <= addr <= end for addr in used):
        sys.exit("El rango incluye una dirección reservada o en uso.")
PYTHON
  }
  defaults="$(pool)"
  read -r DOCKER_SUBNET DEFAULT_START DEFAULT_STOP <<< "$defaults"
  if [[ -n "$LB_START" ]]; then
    pool "$LB_START" "$LB_STOP"
  elif [[ "$INTERACTIVE" == N ]]; then
    LB_START=$DEFAULT_START LB_STOP=$DEFAULT_STOP
  else
    echo "🌐 Subred Docker kind: $DOCKER_SUBNET"
    while true; do
      read -r -p "IP inicial [$DEFAULT_START]: " LB_START
      read -r -p "IP final [$DEFAULT_STOP]: " LB_STOP
      LB_START="${LB_START:-$DEFAULT_START}"
      LB_STOP="${LB_STOP:-$DEFAULT_STOP}"
      pool "$LB_START" "$LB_STOP" && break
    done
  fi

  PHASE="aplicar el pool y la política L2"
  kubectl apply -f - <<EOF
apiVersion: cilium.io/v2
kind: CiliumLoadBalancerIPPool
metadata:
  name: kubecafe-docker-pool
spec:
  blocks:
    - start: "${LB_START}"
      stop: "${LB_STOP}"
---
apiVersion: cilium.io/v2alpha1
kind: CiliumL2AnnouncementPolicy
metadata:
  name: kubecafe-l2-policy
spec:
  interfaces:
    - ^eth[0-9]+
  externalIPs: true
  loadBalancerIPs: true
EOF
  kubectl wait --for=condition=cilium.io/PoolConflict=False ciliumloadbalancerippool/kubecafe-docker-pool --timeout=60s
  save_plan
  echo "✅ Pool LoadBalancer configurado: ${LB_START} - ${LB_STOP}"
fi

# 6. Instalar metrics-server (con --kubelet-insecure-tls para Kind)
if [[ "$DO_METRICS" == "S" ]]; then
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
fi

# 7. Instalar Headlamp (LoadBalancer si Cilium LB está activo, o NodePort)
if [[ "$DO_HEADLAMP" == "S" ]]; then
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
fi

if [[ "$DO_METRICS" == S ]]; then
  PHASE="validar metrics-server"
  kubectl -n kube-system rollout status deployment/metrics-server --timeout=180s
  kubectl wait --for=condition=Available apiservice/v1beta1.metrics.k8s.io --timeout=120s
  for attempt in {1..24}; do
    if kubectl top nodes --request-timeout=5s; then break; fi
    (( attempt < 24 )) || fail "No hay métricas. Revisa kubectl logs -n kube-system deployment/metrics-server."
    sleep 5
  done
fi

PHASE="validar el laboratorio"
progress_bar 5 5 "Validando laboratorio ($(elapsed))"
diagnose
kubectl get nodes -o wide
if [[ "$INSTALL_HEADLAMP" == S ]]; then access; fi
echo "🎉 ¡Clúster '$CLUSTER_NAME' listo para KubeCafé! (Tiempo total: $(elapsed))"
