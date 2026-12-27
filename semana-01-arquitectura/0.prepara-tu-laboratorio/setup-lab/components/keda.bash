install_keda() {
  cloud_install keda https://kedacore.github.io/charts "$KEDA_VERSION"
}

uninstall_keda() {
  cloud_remove keda
}

installed_keda() {
  kubectl --kubeconfig "$1" -n keda get deployment/keda-operator >/dev/null 2>&1
}

healthy_keda() {
  cloud_ready keda deployment/keda-operator deployment/keda-operator-metrics-apiserver deployment/keda-admission-webhooks
}
