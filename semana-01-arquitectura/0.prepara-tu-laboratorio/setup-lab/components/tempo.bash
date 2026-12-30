install_tempo() {
  cloud_install tempo https://grafana-community.github.io/helm-charts "$TEMPO_VERSION"
}

uninstall_tempo() {
  cloud_remove tempo
}

installed_tempo() {
  kubectl --kubeconfig "$1" -n tempo get statefulset/tempo >/dev/null 2>&1
}

healthy_tempo() {
  cloud_ready tempo statefulset/tempo
}
