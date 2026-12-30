install_loki() {
  cloud_install loki https://grafana-community.github.io/helm-charts "$LOKI_VERSION" \
    --set loki.storage.type=filesystem \
    --set loki.useTestSchema=true \
    --set loki.auth_enabled=false \
    --set loki.commonConfig.replication_factor=1 \
    --set chunksCache.enabled=false \
    --set resultsCache.enabled=false \
    --set gateway.enabled=false \
    --set lokiCanary.enabled=false \
    --set test.enabled=false \
    --set singleBinary.persistence.enabled=false \
    --set singleBinary.replicas=1 \
    --set read.replicas=0 \
    --set write.replicas=0 \
    --set backend.replicas=0
}

uninstall_loki() {
  cloud_remove loki
}

installed_loki() {
  kubectl --kubeconfig "$1" -n loki get statefulset/loki >/dev/null 2>&1
}

healthy_loki() {
  cloud_ready loki statefulset/loki
}
