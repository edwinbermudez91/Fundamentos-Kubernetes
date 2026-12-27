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
  fetch_cilium
fi
if [[ "$DO_CALICO" == S ]]; then
  fetch_calico
fi
if [[ "$DO_METRICS" == S ]]; then
  fetch_metrics_server
fi
if [[ "$DO_HEADLAMP" == S ]]; then
  fetch_headlamp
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
  install_cilium
fi

# 4b. Instalar Calico CNI (sin LoadBalancer de Cilium ni Gateway API)
if [[ "$DO_CALICO" == S ]]; then
  install_calico
fi

if [[ "$NEW" == S || "$DO_CILIUM" == S || "$DO_CALICO" == S ]]; then
  PHASE="validar los nodos y CoreDNS"
  kubectl wait --for=condition=Ready nodes --all --timeout=120s
  kubectl -n kube-system rollout status deployment/coredns --timeout=180s
  if [[ "$INSTALL_CILIUM" == S ]]; then
    wait_cilium
  fi
fi

# 5. Usar el CIDR real y excluir direcciones ocupadas en la red de Docker.
if [[ "$DO_LB" == S ]]; then
  install_loadbalancer
fi

# 6. Instalar metrics-server (con --kubelet-insecure-tls para Kind)
if [[ "$DO_METRICS" == "S" ]]; then
  install_metrics_server
fi

# 7. Instalar Headlamp (LoadBalancer si Cilium LB está activo, o NodePort)
if [[ "$DO_HEADLAMP" == "S" ]]; then
  install_headlamp
fi

if [[ "$DO_METRICS" == S ]]; then
  wait_metrics_server
fi

PHASE="validar el laboratorio"
progress_bar 5 5 "Validando laboratorio ($(elapsed))"
diagnose
kubectl get nodes -o wide
if [[ "$INSTALL_HEADLAMP" == S ]]; then access; fi
echo "🎉 ¡Clúster '$CLUSTER_NAME' listo para KubeCafé! (Tiempo total: $(elapsed))"
