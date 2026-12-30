# Prepara solo los componentes necesarios para una semana específica.
prepare_week() {
  local w="$1" self
  self="$SCRIPT_DIR/$(basename "${BASH_SOURCE[0]}")"
  section "📚 Preparación Semana $w"
  case "$w" in
    00)
      field "Objetivo" "Docker, redes y volúmenes"
      docker info >/dev/null 2>&1 || fail "Inicia Docker."
      echo "  ${good}✓${reset}  Docker Engine disponible"
      echo "  ${good}✓${reset}  BuildKit: $(docker buildx version 2>/dev/null | head -n1 || echo 'nativo')"
      progress_bar 1 1 "Semana 00 lista ($(elapsed))"
      ;;
    01)
      field "Objetivo" "Kind, kubectl, nodos y Headlamp"
      [[ "$EXISTS" == S ]] || fail "Crea primero tu clúster: bash $self create --name $CLUSTER_NAME --profile basico"
      connect; load_plan
      if healthy nodes; then
        echo "  ${good}✓${reset}  Nodos Ready"
      else
        echo "  ${bad}✗${reset}  Nodos aún no están Ready"
      fi
      if healthy coredns; then
        echo "  ${good}✓${reset}  CoreDNS activo"
      else
        echo "  ${bad}✗${reset}  CoreDNS requiere revisión"
      fi
      if healthy headlamp; then
        echo "  ${good}✓${reset}  Headlamp ya instalado y listo (cluster-admin)"
      else
        echo "  ${warning}→${reset}  Instalando Headlamp..."
        bash "$self" install --name "$CLUSTER_NAME" --component headlamp
      fi
      progress_bar 1 1 "Semana 01 lista ($(elapsed))"
      ;;
    02)
      field "Objetivo" "Deployments, réplicas y métricas"
      [[ "$EXISTS" == S ]] || fail "Crea primero tu clúster: bash $self create --name $CLUSTER_NAME"
      connect; load_plan
      if healthy nodes; then
        echo "  ${good}✓${reset}  Nodos Ready"
      fi
      if healthy metrics-server; then
        echo "  ${good}✓${reset}  Metrics Server ya instalado y respondiendo (kubectl top)"
      else
        echo "  ${warning}→${reset}  Instalando Metrics Server..."
        bash "$self" install --name "$CLUSTER_NAME" --component metrics-server
      fi
      progress_bar 1 1 "Semana 02 lista ($(elapsed))"
      ;;
    03)
      field "Objetivo" "Red, LoadBalancer y DNS"
      [[ "$EXISTS" == S ]] || fail "Crea primero tu clúster: bash $self create --name $CLUSTER_NAME --profile completo"
      connect; load_plan
      if [[ "$CNI" == calico ]]; then
        if healthy metallb; then
          echo "  ${good}✓${reset}  Calico y MetalLB configurados."
        else
          echo "  Para usar LoadBalancer con Calico: bash $self install --name $CLUSTER_NAME --component metallb"
        fi
        echo "  Las prácticas con GatewayClass cilium requieren un clúster con Cilium."
      else
        [[ "$INSTALL_CILIUM" == S ]] || fail "Semana 03 requiere Cilium. Usa: bash $self recreate --name $CLUSTER_NAME --profile completo"
        if healthy cilium; then
          echo "  ${good}✓${reset}  Cilium CNI y Gateway API listos"
        else
          echo "  ${warning}→${reset}  Reparando Cilium y Gateway API..."
          bash "$self" repair --name "$CLUSTER_NAME" --component cilium
        fi
        if healthy loadbalancer; then
          echo "  ${good}✓${reset}  LoadBalancer IPPool ya configurado"
        else
          echo "  ${warning}→${reset}  Configurando LoadBalancer IPPool..."
          bash "$self" install --name "$CLUSTER_NAME" --component loadbalancer
        fi
      fi
      progress_bar 1 1 "Semana 03 lista ($(elapsed))"
      ;;
    04)
      field "Objetivo" "StorageClass, PVC y StatefulSet"
      [[ "$EXISTS" == S ]] || fail "Crea primero tu clúster."
      connect; load_plan
      kubectl get sc -o name | grep . >/dev/null || fail "No hay StorageClass configurado."
      echo "  ${good}✓${reset}  StorageClass disponible ($(kubectl get sc -o jsonpath='{.items[0].metadata.name}'))"
      if healthy nodes; then
        echo "  ${good}✓${reset}  Nodos Ready para montar volúmenes"
      fi
      progress_bar 1 1 "Semana 04 lista ($(elapsed))"
      ;;
    05)
      field "Objetivo" "RBAC, NetworkPolicy y Metrics Server"
      [[ "$EXISTS" == S ]] || fail "Crea primero tu clúster."
      connect; load_plan
      if [[ "$CNI" == calico ]]; then
        echo "  ${good}✓${reset}  Calico CNI activo (soporta NetworkPolicy)"
      elif [[ "$INSTALL_CILIUM" == S ]]; then
        echo "  ${good}✓${reset}  Cilium CNI activo (soporta NetworkPolicy)"
      else
        fail "NetworkPolicy requiere Cilium o Calico. Recrea el clúster con --cni cilium o --cni calico."
      fi
      if healthy metrics-server; then
        echo "  ${good}✓${reset}  Metrics Server ya instalado"
      else
        echo "  ${warning}→${reset}  Instalando Metrics Server..."
        bash "$self" install --name "$CLUSTER_NAME" --component metrics-server
      fi
      progress_bar 1 1 "Semana 05 lista ($(elapsed))"
      ;;
    06)
      field "Objetivo" "Helm Charts, lint, template y Helm Test"
      command -v helm >/dev/null || fail "Instala Helm."
      echo "  ${good}✓${reset}  Helm $(helm version --short)"
      if [[ "$EXISTS" == S ]]; then
        connect; load_plan
        echo "  ${good}✓${reset}  Clúster '$CLUSTER_NAME' conectado (CNI: $CNI)"
      fi
      progress_bar 1 1 "Semana 06 lista ($(elapsed))"
      ;;
    final)
      field "Objetivo" "Prometheus, Grafana, Argo CD, Harbor y Trivy"
      [[ "$EXISTS" == S ]] || fail "Crea primero tu clúster con --profile completo."
      connect; load_plan
      local idx
      for idx in "${!PRODUCTS[@]}"; do
        c=${PRODUCTS[idx]}
        [[ "${PRODUCT_TYPE[idx]}" == extra && "${PRODUCT_OWNER[idx]}" == "$c" ]] || continue
        if release_healthy "$c" >/dev/null 2>&1; then
          echo "  ${good}✓${reset}  $c ya instalado y sano"
        else
          echo "  ${warning}→${reset}  Instalando $c..."
          bash "$self" install --name "$CLUSTER_NAME" --component "$c"
        fi
      done
      progress_bar 1 1 "Proyecto Final listo ($(elapsed))"
      ;;
  esac
  printf '\n  %s▸ Siguiente paso:%s  bash setup-lab.sh verify --name %s --week %s\n' "$muted" "$reset" "$CLUSTER_NAME" "$w"
}

# Verifica funcionalmente una semana con recursos temporales autolimpiables.
default_storage_class() {
  kubectl get sc -o jsonpath='{range .items[*]}{.metadata.annotations.storageclass\.kubernetes\.io/is-default-class}{"\n"}{end}' |
    grep -Fx true >/dev/null
}

# WaitForFirstConsumer necesita un Pod para aprovisionar el volumen.
verify_storage() (
  local pvc="kc-pvc-$RANDOM-$$" probe="kc-storage-$RANDOM-$$"
  kubectl create -f - <<EOF || return 1
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: $pvc
spec:
  accessModes: ["ReadWriteOnce"]
  resources:
    requests:
      storage: 100Mi
EOF
  trap 'kubectl delete pvc "$pvc" --ignore-not-found --wait=false' EXIT
  kubectl create -f - <<EOF || return 1
apiVersion: v1
kind: Pod
metadata:
  name: $probe
spec:
  restartPolicy: Never
  containers:
    - name: writer
      image: busybox:1.37
      command: ["sh", "-ec", "echo ok > /data/test && grep -Fx ok /data/test"]
      volumeMounts:
        - {name: data, mountPath: /data}
  volumes:
    - name: data
      persistentVolumeClaim:
        claimName: $pvc
EOF
  trap 'kubectl delete pod/"$probe" pvc/"$pvc" --ignore-not-found --wait=false' EXIT
  kubectl wait --for=jsonpath='{.status.phase}'=Bound "pvc/$pvc" --timeout=90s &&
    kubectl wait --for=jsonpath='{.status.phase}'=Succeeded "pod/$probe" --timeout=90s
)

verify_week() {
  local w="$1" ok=0 total=0
  section "🧪 Verificación funcional · Semana $w"

  chk() {
    local label="$1"; shift
    total=$((total+1))
    if "$@" >/dev/null 2>&1; then
      ok=$((ok+1))
      printf '  %s✓%s  %s\n' "$good" "$reset" "$label"
    else
      printf '  %s✗%s  %s\n' "$bad" "$reset" "$label"
    fi
  }

  case "$w" in
    00)
      local vol="kc-vol-$$" net="kc-net-$$" ctr="kc-ctr-$$"
      cleanup_w0() {
        docker rm -f "$ctr" >/dev/null 2>&1 || true
        docker volume rm "$vol" >/dev/null 2>&1 || true
        docker network rm "$net" >/dev/null 2>&1 || true
        rm -rf "$WORK"
      }
      trap cleanup_w0 EXIT
      chk "Docker Engine activo" docker info
      chk "Crear red bridge temporal" docker network create "$net"
      chk "Crear volumen temporal" docker volume create "$vol"
      chk "Ejecutar contenedor y persistir dato" docker run --rm --name "$ctr" --network "$net" -v "$vol:/data" busybox:1.37 sh -c 'echo ok > /data/test && cat /data/test'
      chk "Leer dato desde volumen" docker run --rm -v "$vol:/data" busybox:1.37 grep -q ok /data/test
      cleanup_w0
      trap 'rm -rf "$WORK"' EXIT
      ;;
    01)
      chk "Nodos Ready" healthy nodes
      chk "CoreDNS OK" healthy coredns
      chk "Headlamp OK" healthy headlamp
      local probe="kc-dns-$RANDOM-$$"
      if kubectl run "$probe" --image=busybox:1.37 --restart=Never --command -- nslookup kubernetes.default.svc.cluster.local >/dev/null 2>&1; then
        chk "Resolución DNS desde Pod" kubectl wait --for=jsonpath='{.status.phase}'=Succeeded "pod/$probe" --timeout=90s
        kubectl delete pod "$probe" --ignore-not-found --wait=false >/dev/null 2>&1 || true
      else
        chk "Resolución DNS desde Pod" false
      fi
      ;;
    02)
      chk "Nodos Ready" healthy nodes
      chk "Metrics Server OK" healthy metrics-server
      chk "CoreDNS OK" healthy coredns
      ;;
    03)
      if [[ "$CNI" == calico ]]; then
        chk "Calico CNI OK" healthy calico
        chk "CoreDNS OK" healthy coredns
        if installed_metallb "$KUBECONFIG"; then
          chk "MetalLB L2 OK" healthy metallb
        else
          echo "  ℹ️  MetalLB es opcional con Calico. Instálalo con --component metallb."
        fi
      else
        chk "Cilium CNI OK" healthy cilium
        chk "Gateway API CRDs" kubectl get crd gateways.gateway.networking.k8s.io httproutes.gateway.networking.k8s.io
        chk "LoadBalancer IPPool OK" healthy loadbalancer
        chk "CoreDNS OK" healthy coredns
      fi
      ;;
    04)
      if default_storage_class; then
        chk "StorageClass por defecto" true
        chk "PVC enlazado y escritura desde Pod" verify_storage
      else
        chk "StorageClass por defecto" false
      fi
      ;;
    05)
      if [[ "$CNI" == calico ]]; then
        chk "Calico (NetworkPolicy) OK" healthy calico
      else
        chk "Cilium (NetworkPolicy) OK" healthy cilium
      fi
      chk "Metrics Server OK" healthy metrics-server
      chk "API RBAC (auth can-i)" kubectl auth can-i get pods
      ;;
    06)
      chk "Helm CLI disponible" helm version --short
      if [[ -d "$REPO_ROOT/semana-06-helm/1.ejemplos/kubecafe-chart" ]]; then
        chk "helm lint kubecafe-chart" helm lint "$REPO_ROOT/semana-06-helm/1.ejemplos/kubecafe-chart"
        chk "helm template kubecafe-chart" helm template demo "$REPO_ROOT/semana-06-helm/1.ejemplos/kubecafe-chart"
      fi
      ;;
    final)
      local extra
      for extra in "${ADDONS[@]}"; do
        chk "$extra OK" healthy "$extra"
      done
      ;;
  esac
  progress_bar "$ok" "$total" "Semana $w verificada ($(elapsed))"
  if (( ok < total )); then
    echo "  ⚠️  Algunas comprobaciones fallaron. Ejecuta: ./setup-lab.sh doctor --name $CLUSTER_NAME"
    exit 1
  fi
  echo "  ${good}🎉 Semana $w lista para la clase.${reset}"
}
