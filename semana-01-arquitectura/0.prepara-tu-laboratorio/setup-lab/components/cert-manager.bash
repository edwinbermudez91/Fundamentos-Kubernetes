install_cert_manager() {
  cloud_install cert-manager https://charts.jetstack.io "$CERT_MANAGER_VERSION" --set crds.enabled=true
}

uninstall_cert_manager() {
  cloud_remove cert-manager
}

installed_cert_manager() {
  kubectl --kubeconfig "$1" -n cert-manager get deployment/cert-manager >/dev/null 2>&1
}

healthy_cert_manager() {
  cloud_ready cert-manager deployment/cert-manager deployment/cert-manager-webhook deployment/cert-manager-cainjector
}
