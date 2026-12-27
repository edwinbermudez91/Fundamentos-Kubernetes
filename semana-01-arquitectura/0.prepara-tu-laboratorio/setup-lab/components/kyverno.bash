install_kyverno() {
  cloud_install kyverno https://kyverno.github.io/kyverno "$KYVERNO_VERSION"
}

uninstall_kyverno() {
  cloud_remove kyverno
}

installed_kyverno() {
  kubectl --kubeconfig "$1" -n kyverno get deployment/kyverno-admission-controller >/dev/null 2>&1
}

healthy_kyverno() {
  cloud_ready kyverno deployment/kyverno-admission-controller deployment/kyverno-background-controller deployment/kyverno-cleanup-controller deployment/kyverno-reports-controller
}
