install_alloy() {
  # Solo los Pods de default que opten explícitamente por enviar logs.
  cat > "$WORK/alloy.yaml" <<'YAML'
controller:
  type: deployment
  replicas: 1
rbac:
  namespaces: [default]
  rules:
    - apiGroups: [""]
      resources: ["pods", "pods/log"]
      verbs: ["get", "list", "watch"]
alloy:
  extraPorts:
    - name: otlp-http
      port: 4318
      targetPort: 4318
      protocol: TCP
  configMap:
    content: |
      discovery.kubernetes "lab" {
        role = "pod"
        namespaces {
          names = ["default"]
        }
        selectors {
          role = "pod"
          label = "kubecafe.io/logs=true"
        }
      }
      discovery.relabel "pods" {
        targets = discovery.kubernetes.lab.targets
        rule {
          source_labels = ["__meta_kubernetes_pod_name"]
          target_label = "pod"
        }
        rule {
          source_labels = ["__meta_kubernetes_pod_container_name"]
          target_label = "container"
        }
      }
      loki.source.kubernetes "pods" {
        targets = discovery.relabel.pods.output
        forward_to = [loki.write.lab.receiver]
      }
      loki.write "lab" {
        endpoint {
          url = "http://loki.loki.svc:3100/loki/api/v1/push"
        }
      }
      otelcol.receiver.otlp "lab" {
        http {
          endpoint = "0.0.0.0:4318"
        }
        output {
          traces = [otelcol.exporter.otlp.lab.input]
        }
      }
      otelcol.exporter.otlp "lab" {
        client {
          endpoint = "tempo.tempo.svc:4317"
          tls {
            insecure = true
          }
        }
      }
YAML
  cloud_install alloy https://grafana.github.io/helm-charts "$ALLOY_VERSION" -f "$WORK/alloy.yaml"
}

uninstall_alloy() {
  cloud_remove alloy
}

installed_alloy() {
  kubectl --kubeconfig "$1" -n alloy get deployment/alloy >/dev/null 2>&1
}

healthy_alloy() {
  cloud_ready alloy deployment/alloy
}
