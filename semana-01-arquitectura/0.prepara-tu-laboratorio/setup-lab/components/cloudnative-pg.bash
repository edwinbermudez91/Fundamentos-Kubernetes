install_cloudnative_pg() {
  cloud_install cloudnative-pg https://cloudnative-pg.github.io/charts "$CLOUDNATIVE_PG_VERSION"
}

uninstall_cloudnative_pg() {
  cloud_remove cloudnative-pg
}

installed_cloudnative_pg() {
  kubectl --kubeconfig "$1" -n cnpg-system get deployment/cloudnative-pg >/dev/null 2>&1
}

healthy_cloudnative_pg() {
  cloud_ready cnpg-system deployment/cloudnative-pg
}
