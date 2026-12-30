fetch_calico() {
  fetch "https://raw.githubusercontent.com/projectcalico/calico/$CALICO_VERSION/manifests/calico.yaml" "$WORK/calico.yaml"
}

install_calico() {
  echo ""
  PHASE="instalar Calico CNI"
  progress_bar 3 5 "Instalando Calico CNI ($CALICO_VERSION)"
  kubectl apply -f "$WORK/calico.yaml"
  echo "⏳ Esperando a que Calico y los nodos estén Ready..."
  kubectl -n kube-system rollout status daemonset/calico-node --timeout=300s
  kubectl -n kube-system rollout status deployment/calico-kube-controllers --timeout=180s
}

healthy_calico() {
  ready daemonset/calico-node && ready deployment/calico-kube-controllers
}

installed_calico() {
  kubectl --kubeconfig "$1" -n kube-system get daemonset calico-node >/dev/null 2>&1
}
