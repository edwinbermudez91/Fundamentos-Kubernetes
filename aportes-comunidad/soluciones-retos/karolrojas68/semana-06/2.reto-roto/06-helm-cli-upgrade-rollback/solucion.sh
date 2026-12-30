#!/usr/bin/env bash
# ⌨️ Completa aquí los comandos de Helm que ejecutaste para resolver el Reto 06:
# 1. Instalar v1 (helm install ...)
# 2. Actualizar con values-prod.yaml (helm upgrade ...)
# 3. Revisar historial (helm history ...)
# 4. Revertir a revisión 1 (helm rollback ...)


#!/usr/bin/env bash

# 1. Instalar versión inicial estable (v1)
helm install r6 ./06-helm-cli-upgrade-rollback

# 2. Actualizar con values-prod.yaml (falla por tag: version-fantasma-999)
helm upgrade r6 ./06-helm-cli-upgrade-rollback -f ./06-helm-cli-upgrade-rollback/values-prod.yaml
kubectl get pods -l app=reto-06-web

# 3. Revisar historial de revisiones
helm history r6

# 4. Revertir a la revisión 1 (estable)
helm rollback r6 1

# 5. Volver a actualizar usando values-prod.yaml ya corregido (tag: alpine)
helm upgrade r6 ./06-helm-cli-upgrade-rollback -f ./06-helm-cli-upgrade-rollback/values-prod.yaml