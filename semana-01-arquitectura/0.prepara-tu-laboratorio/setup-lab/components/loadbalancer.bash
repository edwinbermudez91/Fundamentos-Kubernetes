docker_pool() {
  docker network inspect kind > "$WORK/network.json"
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

if sys.argv[2:] == ["metallb"]:
    # Mantener separado el tramo alto que usa el perfil Cilium del curso.
    limit = min(net.num_addresses - 72, 4096)
    for start in range(min(200, max(16, limit - 1)), limit):
        if all(net[i] not in used for i in range(start, start + 16)):
            print(f"{net[start]}-{net[start+15]}")
            break
    else:
        sys.exit("No hay un rango libre para MetalLB en la red kind.")
elif len(sys.argv) == 2:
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

install_loadbalancer() {
  PHASE="calcular el rango de LoadBalancer"
  defaults="$(docker_pool)"
  read -r DOCKER_SUBNET DEFAULT_START DEFAULT_STOP <<< "$defaults"
  if [[ -n "$LB_START" ]]; then
    docker_pool "$LB_START" "$LB_STOP"
  elif [[ "$INTERACTIVE" == N ]]; then
    LB_START=$DEFAULT_START LB_STOP=$DEFAULT_STOP
  else
    echo "🌐 Subred Docker kind: $DOCKER_SUBNET"
    while true; do
      read -r -p "IP inicial [$DEFAULT_START]: " LB_START
      read -r -p "IP final [$DEFAULT_STOP]: " LB_STOP
      LB_START="${LB_START:-$DEFAULT_START}"
      LB_STOP="${LB_STOP:-$DEFAULT_STOP}"
      docker_pool "$LB_START" "$LB_STOP" && break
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
}

healthy_loadbalancer() {
  kubectl get ciliuml2announcementpolicy kubecafe-l2-policy >/dev/null 2>&1 &&
    [[ "$(kubectl get ciliumloadbalancerippool kubecafe-docker-pool --ignore-not-found -o jsonpath='{.status.conditions[?(@.type=="cilium.io/PoolConflict")].status}' 2>/dev/null)" == False ]]
}

installed_loadbalancer() {
  kubectl --kubeconfig "$1" get ciliumloadbalancerippool kubecafe-docker-pool >/dev/null 2>&1
}
