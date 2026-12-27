install_argo_rollouts() {
  cloud_install argo-rollouts https://argoproj.github.io/argo-helm "$ARGO_ROLLOUTS_VERSION"
}

uninstall_argo_rollouts() {
  cloud_remove argo-rollouts
}

installed_argo_rollouts() {
  kubectl --kubeconfig "$1" -n argo-rollouts get deployment/argo-rollouts >/dev/null 2>&1
}

healthy_argo_rollouts() {
  cloud_ready argo-rollouts deployment/argo-rollouts
}
