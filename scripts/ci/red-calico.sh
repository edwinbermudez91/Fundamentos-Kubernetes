#!/usr/bin/env bash
set -euo pipefail
cluster=${1:?indica el clúster temporal}
[[ $cluster == kc171-* && $(kubectl config current-context) == "kind-$cluster" ]] || exit 2
kubectl -n kube-system rollout status ds/calico-node --timeout=120s
image=busybox@sha256:5b0da975d434fb4475a57a353c505122dffbe8b066b7414a3a4391e20bc41028
docker pull "$image"
ns=prueba-red
kubectl create namespace "$ns"
k() { kubectl -n "$ns" "$@"; }
trap 'kubectl delete namespace "$ns" --wait=false' EXIT
k run web --image="$image" --port=8080 --command -- sh -c 'echo kc171-ok >/tmp/index.html; exec httpd -f -p 8080 -h /tmp'
for client in permitido bloqueado; do
  k run "$client" --image="$image" --command -- sleep 900
done
k wait --for=condition=Ready pods --all --timeout=120s
k expose pod web --type=LoadBalancer --port=80 --target-port=8080
k wait --for=jsonpath='{.status.loadBalancer.ingress[0].ip}' svc/web --timeout=120s
external=$(k get svc/web -o jsonpath='{.status.loadBalancer.ingress[0].ip}')
internal=$(k get svc/web -o jsonpath='{.spec.clusterIP}')
retry() {
  for ((i=0; i<20; i++)); do
    if "$@"; then return 0; fi
    sleep 2
  done
  echo "Falló la comprobación: $*" >&2
  return 1
}
http() {
  docker run --rm --network kind "$image" wget -T 3 -qO- "http://$external/" | grep -Fx kc171-ok
}
access() {
  k exec "$1" -- wget -T 3 -qO- "http://$internal/" | grep -Fx kc171-ok
}
blocked() {
  # Una caída de kubectl o un error HTTP no demuestran aislamiento.
  # El shell del Pod expande $1 y $result, no el shell del runner.
  # shellcheck disable=SC2016
  k exec bloqueado -- sh -c '
    if result=$(wget -T 2 -qO- "http://$1/" 2>&1); then exit 1; fi
    echo "$result" | grep -F "timed out"
  ' sh "$internal"
}
retry http
echo "MetalLB HTTP OK ($external)"
retry access permitido
retry access bloqueado
k apply -f - <<'POLICY'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: solo-permitido
spec:
  podSelector:
    matchLabels:
      run: web
  policyTypes: [Ingress]
  ingress:
    - from:
        - podSelector:
            matchLabels:
              run: permitido
POLICY
retry blocked
retry access permitido
k delete networkpolicy solo-permitido
retry access bloqueado
echo "Calico OK: restricción selectiva y recuperación"
