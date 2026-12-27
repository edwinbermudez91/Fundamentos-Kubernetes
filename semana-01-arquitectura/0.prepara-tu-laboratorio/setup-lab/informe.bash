# Exporta un informe de diagnóstico completamente saneado (sin nombres de clúster, IPs, rutas ni credenciales).
export_diagnostics() {
  local out="${OUTPUT_FILE:-kubecafe-diagnostico-$(date -u +%Y%m%dT%H%M%SZ).txt}"
  local ok=0 total=0
  PHASE="exportar diagnóstico saneado"
  {
    echo "KubeCafé Lab Manager · Informe de Diagnóstico (saneado)"
    echo "Fecha UTC: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
    echo "Versión script: v$SCRIPT_VERSION"
    echo "Plataforma: $PLATFORM"
    echo "Nota: sin nombres de clúster, IPs, rutas locales, kubeconfigs ni credenciales."
    echo ""
    echo "== Herramientas =="
    for tool in docker kind kubectl helm python3 curl; do
      total=$((total+1))
      if command -v "$tool" >/dev/null 2>&1; then
        ok=$((ok+1))
        local ver
        case "$tool" in
          docker) ver="$(docker --version 2>/dev/null | sed 's/,.*//' || echo ok)" ;;
          kind) ver="$(kind version 2>/dev/null | head -n1 || echo ok)" ;;
          kubectl) ver="$(kubectl version --client 2>/dev/null | head -n1 || echo ok)" ;;
          helm) ver="$(helm version --short 2>/dev/null || echo ok)" ;;
          python3) ver="$(python3 --version 2>/dev/null || echo ok)" ;;
          curl) ver="$(curl --version 2>/dev/null | head -n1 | cut -d' ' -f1-2 || echo ok)" ;;
        esac
        echo "[OK] $tool: $ver"
      else
        echo "[MISSING] $tool"
      fi
    done
    echo ""
    echo "== Recursos Docker =="
    total=$((total+1))
    if docker info >/dev/null 2>&1; then
      ok=$((ok+1))
      echo "[OK] docker-daemon: $(docker info --format 'cpu={{.NCPU}} mem_mib={{.MemTotal}}' 2>/dev/null | awk '{for(i=1;i<=NF;i++){if($i~/^mem_mib=/){split($i,a,"=");printf "mem_mib=%d ",a[2]/1048576}else{printf "%s ",$i}}print ""}')"
    else
      echo "[FAIL] docker-daemon"
    fi
    if [[ "$EXISTS" == S ]]; then
      echo ""
      echo "== Perfil y versiones =="
      connect
      load_plan
      echo "CNI activo: ${CNI:-desconocido}"
      echo "Kubernetes: $K8S_VERSION"
      if [[ "$CNI" == cilium ]]; then
        echo "Cilium: $CILIUM_VERSION | Gateway API: $GATEWAY_VERSION"
      elif [[ "$CNI" == calico ]]; then
        echo "Calico: $CALICO_VERSION"
      fi
      echo "metrics-server: $METRICS_VERSION | Headlamp: $HEADLAMP_VERSION"
      echo ""
      echo "== Estado de componentes =="
      local diag_items=(nodes coredns)
      if [[ "$CNI" == calico ]]; then
        diag_items+=(calico)
      elif [[ "$INSTALL_CILIUM" == S ]]; then
        diag_items+=(cilium)
        if [[ "$INSTALL_LB" == S ]]; then diag_items+=(loadbalancer); fi
      fi
      diag_items+=(metrics-server headlamp prometheus grafana argocd harbor trivy)
      for item in "${diag_items[@]}"; do
        total=$((total+1))
        if healthy "$item" >/dev/null 2>&1; then
          ok=$((ok+1))
          echo "[OK] $item"
        else
          echo "[SKIP/FAIL] $item"
        fi
      done
    fi
    echo ""
    echo "Resumen: $ok / $total comprobaciones OK"
  } > "$out"
  chmod 600 "$out"
  printf '  %s✓%s  Diagnóstico saneado guardado en: %s\n' "$good" "$reset" "$out"
  progress_bar "$ok" "$total" "comprobaciones OK ($(elapsed))"
}
