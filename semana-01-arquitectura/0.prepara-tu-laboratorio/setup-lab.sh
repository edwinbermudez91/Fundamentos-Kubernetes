#!/usr/bin/env bash
# 🚀 Script Interactivo de Arranque Rápido para Laboratorio Local KubeCafé
# Crea un clúster Kind multi-nodo con Cilium CNI, Gateway API CRDs, metrics-server y LoadBalancer IPPool.
set -Eeuo pipefail

echo "☕ KubeCafé · Laboratorio local v1.1"
NODE_IMAGE=kindest/node:v1.36.4@sha256:099e049362a1526b2db71494e1947aae99bd16290d7c895f2b7ea312e3cbfaed
CILIUM_VERSION=1.20.5
GATEWAY_VERSION=v1.6.3
METRICS_VERSION=v0.9.2
HEADLAMP_VERSION=0.46.0
PHASE="comprobar el entorno"
CREATED=N
RECREATE_TARGET=""

fail() {
  echo "❌ Error al $PHASE. $*" >&2
  if [[ "$CREATED" == S ]]; then
    echo "Diagnóstico: kubectl --context kind-$CLUSTER_NAME get pods -A -o wide" >&2
    kubectl get nodes >&2 || true
    kubectl get pods -A --field-selector=status.phase!=Running >&2 || true
    kubectl get events -A --field-selector=type=Warning | tail -10 >&2 || true
  fi
  exit 1
}
trap 'fail "Consulta el error anterior (línea $LINENO)."' ERR

confirm_delete() {
  local answer
  echo "⚠️ Se perderán los datos de: $1" >&2
  read -r -p "Escribe ELIMINAR $1 para confirmar: " answer
  if [[ "$answer" != "ELIMINAR $1" ]]; then
    echo "Operación cancelada. No se eliminó ningún clúster."
    exit 0
  fi
}

for cmd in docker kind kubectl helm; do
  command -v "$cmd" >/dev/null || fail "Instala $cmd y comprueba el PATH."
done
export KIND_EXPERIMENTAL_PROVIDER=docker
resources="$(docker info --format '{{.NCPU}} {{.MemTotal}}')" || fail "Inicia Docker y revisa docker context show."
read -r cpu ram <<< "$resources"
echo "Docker dispone de $cpu CPU y $((ram / 1048576)) MiB de RAM."
if (( cpu < 2 || ram < 4000000000 )); then
  echo "⚠️ Se recomiendan al menos 2 CPU y 4 GB de RAM. Elige 0 workers para reducir el consumo."
fi
kind version
kubectl version --client
helm version --short

# Helper para preguntas Sí/No tolerante a mayúsculas, espacios y teclas repetidas (ej. SS, si, yes)
ask_yes_no() {
  local prompt="$1"
  local default_val="${2:-S}"
  local ans
  while true; do
    read -r -p "$prompt" ans
    ans="$(echo "$ans" | tr -d '[:space:]' | tr '[:upper:]' '[:lower:]')"
    if [[ -z "$ans" ]]; then
      echo "$default_val"
      return 0
    fi
    case "$ans" in
      s|si|sí|ss|y|yes|yy) echo "S"; return 0 ;;
      n|no|nn)             echo "N"; return 0 ;;
      *) echo "   ⚠️  Entrada no válida ('$ans'). Escribe S (sí) o N (no)." >&2 ;;
    esac
  done
}

# 1.5 Detectar clústeres existentes y ofrecer eliminar o recrear
EXISTING_CLUSTERS="$(kind get clusters)"
if [[ -n "$EXISTING_CLUSTERS" ]]; then
  echo ""
  echo "📋 Clústeres Kind detectados actualmente:"
  while IFS= read -r c; do
    echo "   • $c"
  done <<< "$EXISTING_CLUSTERS"
  echo ""
  echo "¿Qué deseas hacer?"
  echo "  1) Crear un clúster nuevo (por defecto)"
  echo "  2) Eliminar uno o todos los clústeres existentes"
  echo "  3) Recrear un clúster existente (eliminar y volver a crear)"
  while true; do
    read -r -p "👉 Elige una opción [1]: " ACTION_CHOICE
    ACTION_CHOICE="$(echo "${ACTION_CHOICE:-1}" | tr -d '[:space:]')"
    [[ "$ACTION_CHOICE" =~ ^[123]$ ]] && break
    echo "   ⚠️  Opción no válida. Elige 1, 2 o 3."
  done

  if [[ "$ACTION_CHOICE" == "2" ]]; then
    while true; do
      read -r -p "🗑️  Escribe el nombre del clúster a eliminar, o 'todos' para borrar todos: " DEL_TARGET
      DEL_TARGET="$(echo "$DEL_TARGET" | tr -d '[:space:]')"
      DEL_LOWER="$(echo "$DEL_TARGET" | tr '[:upper:]' '[:lower:]')"
      if [[ "$DEL_LOWER" == "todos" || "$DEL_LOWER" == "all" ]]; then
        confirm_delete todos
        while IFS= read -r name; do
          kind delete cluster --name "$name"
        done <<< "$EXISTING_CLUSTERS"
        echo "✅ Todos los clústeres Kind fueron eliminados."
        exit 0
      elif [[ -n "$DEL_TARGET" ]] && grep -Fxq -- "$DEL_TARGET" <<< "$EXISTING_CLUSTERS"; then
        confirm_delete "$DEL_TARGET"
        kind delete cluster --name "$DEL_TARGET"
        echo "✅ Clúster '$DEL_TARGET' eliminado."
        exit 0
      else
        echo "   ⚠️  No existe un clúster llamado '$DEL_TARGET'. Intenta de nuevo o escribe 'todos'."
      fi
    done
  elif [[ "$ACTION_CHOICE" == "3" ]]; then
    FIRST_CLUSTER="${EXISTING_CLUSTERS%%$'\n'*}"
    while true; do
      read -r -p "♻️  Nombre del clúster a recrear [$FIRST_CLUSTER]: " RECREATE_TARGET
      RECREATE_TARGET="$(echo "${RECREATE_TARGET:-$FIRST_CLUSTER}" | tr -d '[:space:]')"
      if grep -Fxq -- "$RECREATE_TARGET" <<< "$EXISTING_CLUSTERS"; then
        break
      else
        echo "   ⚠️  No existe un clúster llamado '$RECREATE_TARGET'. Intenta de nuevo."
      fi
    done
  fi
fi

# Al recrear se conserva el nombre y se aplaza el borrado.
CLUSTER_NAME="$RECREATE_TARGET"
while [[ -z "$CLUSTER_NAME" ]]; do
  read -r -p "📛 Nombre del clúster Kind [kubecafe]: " name
  name="$(echo "${name:-kubecafe}" | tr '[:upper:]' '[:lower:]')"
  if [[ ! "$name" =~ ^[a-z0-9]([a-z0-9-]*[a-z0-9])?$ ]]; then
    echo "Usa letras, números y guiones."
  elif grep -Fxq -- "$name" <<< "$EXISTING_CLUSTERS"; then
    echo "Ese nombre ya existe. Elige otro o vuelve al menú para recrear."
  else
    CLUSTER_NAME="$name"
  fi
done

while true; do
  read -r -p "🖥️  Número de nodos Worker (0 = solo control-plane) [2]: " WORKER_COUNT
  WORKER_COUNT="$(echo "${WORKER_COUNT:-2}" | tr -d '[:space:]')"
  if [[ "$WORKER_COUNT" =~ ^(0|[1-9][0-9]*)$ ]]; then
    break
  fi
  echo "   ⚠️  Ingresa un número entero válido (>= 0)."
done

INSTALL_CILIUM="$(ask_yes_no "🐝 ¿Instalar Cilium CNI + Gateway API? [S/n]: " "S")"
if [[ "$INSTALL_CILIUM" == "S" ]]; then
  INSTALL_LB="$(ask_yes_no "⚖️  ¿Configurar Cilium LoadBalancer (IPPool + L2 basado en Docker)? [S/n]: " "S")"
else
  INSTALL_LB="N"
fi
INSTALL_METRICS="$(ask_yes_no "📊 ¿Instalar metrics-server (para kubectl top)? [S/n]: " "S")"
INSTALL_HEADLAMP="$(ask_yes_no "🖥️  ¿Instalar consola visual Headlamp? [S/n]: " "S")"

# Descarga los componentes seleccionados antes de tocar el clúster anterior.
PHASE="preparar las dependencias"
if [[ "$INSTALL_CILIUM" == S || "$INSTALL_METRICS" == S ]]; then
  command -v curl >/dev/null || fail "Instala curl para descargar los manifiestos."
fi
echo "📦 Preparando las descargas antes de crear el clúster..."
WORK="$(mktemp -d "${TMPDIR:-/tmp}/kubecafe.XXXXXXXX")"
trap 'rm -rf "$WORK"' EXIT
KIND_CFG="$WORK/kind.yaml"
fetch() {
  curl -fsSL --retry 3 --connect-timeout 15 --max-time 120 "$1" -o "$2"
}
if [[ "$INSTALL_LB" == S ]]; then
  python3 -c 'import ipaddress' || fail "Instala Python 3 para calcular el rango IPv4."
fi
if [[ "$INSTALL_CILIUM" == S ]]; then
  mkdir "$WORK/crds"
  for crd in gatewayclasses gateways httproutes referencegrants grpcroutes backendtlspolicies tlsroutes; do
    fetch "https://raw.githubusercontent.com/kubernetes-sigs/gateway-api/$GATEWAY_VERSION/config/crd/standard/gateway.networking.k8s.io_${crd}.yaml" "$WORK/crds/$crd.yaml"
  done
  helm pull cilium --repo https://helm.cilium.io/ --version "$CILIUM_VERSION" --destination "$WORK"
fi
if [[ "$INSTALL_METRICS" == S ]]; then
  fetch "https://github.com/kubernetes-sigs/metrics-server/releases/download/$METRICS_VERSION/components.yaml" "$WORK/metrics.yaml"
fi
if [[ "$INSTALL_HEADLAMP" == S ]]; then
  helm pull headlamp --repo https://kubernetes-sigs.github.io/headlamp/ --version "$HEADLAMP_VERSION" --destination "$WORK"
fi
docker image inspect "$NODE_IMAGE" >/dev/null 2>&1 || docker pull "$NODE_IMAGE"

cat > "$KIND_CFG" <<EOF
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
EOF

if [[ "$INSTALL_CILIUM" == "S" ]]; then
  cat >> "$KIND_CFG" <<EOF
networking:
  disableDefaultCNI: true
  kubeProxyMode: "none"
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
if [[ -n "$RECREATE_TARGET" ]]; then
  PHASE="recrear el clúster"
  confirm_delete "$RECREATE_TARGET"
  kind delete cluster --name "$RECREATE_TARGET"
fi
PHASE="crear el clúster"
echo "🔨 Creando clúster Kind '$CLUSTER_NAME' (1 control-plane + $WORKER_COUNT worker(s))..."
kind create cluster --name "$CLUSTER_NAME" --config "$KIND_CFG" --image "$NODE_IMAGE"
# Aislar kubectl y Helm del contexto activo en otras terminales.
kind get kubeconfig --name "$CLUSTER_NAME" > "$WORK/kubeconfig"
export KUBECONFIG="$WORK/kubeconfig"
CREATED=S

# 4. Instalar Gateway API CRDs + Cilium
if [[ "$INSTALL_CILIUM" == "S" ]]; then
  echo ""
  PHASE="instalar Gateway API y Cilium"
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

  echo "⏳ Esperando a que los nodos y Cilium estén Ready..."
  kubectl -n kube-system rollout status daemonset/cilium --timeout=300s
  kubectl -n kube-system rollout status deployment/cilium-operator --timeout=180s
fi

PHASE="validar los nodos y CoreDNS"
kubectl wait --for=condition=Ready nodes --all --timeout=120s

kubectl -n kube-system rollout status deployment/coredns --timeout=180s
if [[ "$INSTALL_CILIUM" == S ]]; then
  PHASE="validar GatewayClass de Cilium"
  kubectl wait --for=condition=Accepted gatewayclass/cilium --timeout=120s
fi

# 5. Usar el CIDR real y excluir direcciones ocupadas en la red de Docker.
if [[ "$INSTALL_LB" == S ]]; then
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
    # Preferir hasta 41 IP consecutivas en la parte alta de la subred.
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
  echo "🌐 Subred Docker kind: $DOCKER_SUBNET"
  while true; do
    read -r -p "IP inicial [$DEFAULT_START]: " LB_START
    read -r -p "IP final [$DEFAULT_STOP]: " LB_STOP
    LB_START="${LB_START:-$DEFAULT_START}"
    LB_STOP="${LB_STOP:-$DEFAULT_STOP}"
    pool "$LB_START" "$LB_STOP" && break
  done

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
  echo "✅ Pool LoadBalancer configurado: ${LB_START} - ${LB_STOP}"
fi

# 6. Instalar metrics-server (con --kubelet-insecure-tls para Kind)
if [[ "$INSTALL_METRICS" == "S" ]]; then
  echo ""
  echo "📊 Instalando metrics-server para Kind..."
  PHASE="instalar metrics-server"
  kubectl apply -f "$WORK/metrics.yaml"
  kubectl -n kube-system patch deployment metrics-server --type='json' \
    -p='[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}]'
fi

# 7. Instalar Headlamp (LoadBalancer si Cilium LB está activo, o NodePort)
if [[ "$INSTALL_HEADLAMP" == "S" ]]; then
  echo ""
  echo "🖥️  Instalando consola visual Headlamp..."
  PHASE="instalar Headlamp"
  if [[ "$INSTALL_CILIUM" == "S" && "$INSTALL_LB" == "S" ]]; then
    HL_SVC_TYPE="LoadBalancer"
  else
    HL_SVC_TYPE="NodePort"
  fi

  helm upgrade --install headlamp "$WORK/headlamp-$HEADLAMP_VERSION.tgz" --set clusterRoleBinding.clusterRoleName=view \
    --namespace kube-system \
    --set service.type="$HL_SVC_TYPE"

  if [[ "$HL_SVC_TYPE" == LoadBalancer ]]; then
    kubectl patch svc headlamp -n kube-system --type=json \
      -p='[{"op":"replace","path":"/spec/allocateLoadBalancerNodePorts","value":false},{"op":"remove","path":"/spec/ports/0/nodePort"}]'
  fi
  kubectl -n kube-system rollout status deployment/headlamp --timeout=180s
  if [[ "$HL_SVC_TYPE" == LoadBalancer ]]; then
    kubectl -n kube-system wait svc/headlamp --for=jsonpath='{.status.loadBalancer.ingress[0].ip}' --timeout=120s
  fi
fi

if [[ "$INSTALL_METRICS" == S ]]; then
  PHASE="validar metrics-server"
  kubectl -n kube-system rollout status deployment/metrics-server --timeout=180s
  kubectl wait --for=condition=Available apiservice/v1beta1.metrics.k8s.io --timeout=120s
  for attempt in {1..24}; do
    if kubectl top nodes --request-timeout=5s; then break; fi
    (( attempt < 24 )) || fail "No hay métricas. Revisa kubectl logs -n kube-system deployment/metrics-server."
    sleep 5
  done
fi

PHASE="resumir el laboratorio"
kubectl get nodes -o wide
if [[ "$INSTALL_HEADLAMP" == S ]]; then
  kubectl get svc headlamp -n kube-system
  echo "Para abrir http://localhost:8080 deja este túnel activo:"
  echo "kubectl --context kind-$CLUSTER_NAME -n kube-system port-forward svc/headlamp 8080:80"
  echo "En otra terminal, solicita un token temporal de lectura. No lo compartas:"
  echo "kubectl --context kind-$CLUSTER_NAME -n kube-system create token headlamp --duration=2h"
fi
echo "🎉 ¡Clúster '$CLUSTER_NAME' listo para KubeCafé!"
