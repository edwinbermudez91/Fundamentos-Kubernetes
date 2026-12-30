# 🐙 Guía Paso a Paso: Aprovisionamiento GitOps con Argo CD

> 🧭 **Navegación:** ⬅️ [Volver a Misión 5 (Proyecto Final)](../README.md#mision-5) · 🗺️ [Ruta del Proyecto](../README.md#ruta-misiones) · 🏠 [Inicio](../../README.md)

En esta guía aprenderás a configurar **Argo CD** en tu clúster (**Opción A: Kind** u **Opción B: iximiuz Labs**) para que **tu propio Fork de GitHub** sea la fuente única de verdad de tu sucursal **KubeCafé Express**.

---

## 1️⃣ Instalar Argo CD en el Clúster

```bash
# 1. Crear el namespace e instalar los manifiestos oficiales estables de Argo CD
kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -
kubectl apply --server-side --force-conflicts -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

# 2. Esperar a que los componentes principales estén disponibles
kubectl wait --for=condition=Available deployment/argocd-server -n argocd --timeout=5m
kubectl wait --for=condition=Available deployment/argocd-repo-server -n argocd --timeout=3m
kubectl get pods -n argocd
```

## 2️⃣ Exponer Argo CD con `NodePort` (Puerto HTTP) y Obtener la Contraseña Inicial

> [!IMPORTANT]
> **Usa el puerto HTTP (`80`) con `server.insecure: "true"`, no el HTTPS (`443`).**
> El proxy de iximiuz (`Expose HTTP(S) Ports`) termina TLS por fuera y reenvía **HTTP** hacia tu clúster. Si expones el puerto `443` o dejas `argocd-server` redirigiendo HTTP → HTTPS, verás **`ERR_TOO_MANY_REDIRECTS`**.

```bash
# 1. Habilitar modo HTTP en argocd-server (evita redirección en bucle detrás del proxy)
kubectl patch configmap argocd-cmd-params-cm -n argocd --type merge -p '{"data":{"server.insecure":"true"}}'
kubectl rollout restart deployment argocd-server -n argocd
kubectl rollout status deployment argocd-server -n argocd

# 2. Cambiar el Service argocd-server a NodePort
kubectl patch svc argocd-server -n argocd -p '{"spec": {"type": "NodePort"}}'

# 3. Obtener la IP del nodo y el NodePort del puerto HTTP (80, NO 443)
export NODE_IP=$(kubectl get nodes -o jsonpath='{.items[0].status.addresses[?(@.type=="InternalIP")].address}')
export ARGO_PORT=$(kubectl get svc argocd-server -n argocd -o jsonpath='{.spec.ports[?(@.port==80)].nodePort}')
echo "🐙 Argo CD UI: http://$NODE_IP:$ARGO_PORT (NodePort HTTP: $ARGO_PORT)"

# 4. Obtener la contraseña inicial del usuario 'admin'
kubectl -n argocd get secret argocd-initial-admin-secret \
  -o jsonpath="{.data.password}" | base64 -d; echo
```
Abre la URL que imprimió el comando `echo` desde el navegador del playground o expón el valor de `ARGO_PORT` (el de HTTP `80`) en **Expose HTTP(S) Ports**. En Kind con Docker Desktop, si la IP del nodo no es accesible desde tu equipo, mantén este túnel activo en otra terminal y abre `http://localhost:8081`:

```bash
kubectl port-forward -n argocd svc/argocd-server 8081:80
```

Inicia sesión con usuario **`admin`** y la contraseña obtenida. Este acceso HTTP es solo para el laboratorio.

---

## 3️⃣ Conectar tu Fork con Argo CD (Multi-Source)

Ejecuta estos comandos desde la raíz de tu clon de `Fundamentos-Kubernetes`.

> [!IMPORTANT]
> **Antes de aplicar tu `Application`, verifica tus imágenes para evitar `ImagePullBackOff`:**
> 1. **Con Harbor Registry (recomendado en iximiuz Labs / multi-nodo):** confirma que completaste [**`registry/install-harbor.md`**](../registry/install-harbor.md), que `mi-sucursal.yaml` apunta a `harbor.local:30002/kubecafe/kubecafe-*` *(sin duplicar `barista:`)* y que hiciste `git push` a **tu propio Fork**.
> 2. **En Kind (Local sin Harbor):** carga las imágenes desde la raíz del repositorio en el clúster del contexto activo:
>    ```bash
>    KIND_CONTEXT="$(kubectl config current-context)"
>    if [[ "$KIND_CONTEXT" == kind-* ]]; then
>      KIND_CLUSTER="${KIND_CONTEXT#kind-}"
>      kind load docker-image kubecafe-caja:1.0.0 kubecafe-barista:1.0.0 kubecafe-mostrador:1.0.0 --name "$KIND_CLUSTER"
>    else
>      echo "El contexto activo no es de Kind; comprueba el clúster antes de continuar." >&2
>    fi
>    ```

```bash
# 1. Aplicar el AppProject restrictivo de KubeCafé
kubectl apply -f proyecto-final/gitops/argocd-project.yaml

# 2. Aplicar tu Application personalizado (generado por preparar-mi-sucursal.sh)
kubectl apply -f aportes-comunidad/soluciones-retos/TU-USUARIO-GITHUB/proyecto-final/argocd-application.yaml

# 3. Ver el estado de sincronización (debe llegar a Synced / Healthy)
kubectl get applications -n argocd
```

---

## 4️⃣ Las 2 Pruebas Mágicas de GitOps

### Prueba A: Auto-Sync (Cambio declarativo desde tu Fork)
1. Edita `aportes-comunidad/soluciones-retos/TU-USUARIO-GITHUB/proyecto-final/mi-sucursal.yaml` y cambia:
   ```yaml
   barista:
     replicaCount: 3
   ```
2. Desde la raíz del clon, sustituye `TU-USUARIO-GITHUB` y publica el cambio en la rama `main` de **tu Fork**:
   ```bash
   git add aportes-comunidad/soluciones-retos/TU-USUARIO-GITHUB/proyecto-final/mi-sucursal.yaml
   git commit -m "feat(proyecto-final): escalar baristas"
   git pull --rebase origin main
   git push origin main
   ```
3. En la UI de Argo CD haz clic en **Refresh** (o espera el polling, normalmente unos minutos) ➔ comprueba que Argo CD escala automáticamente `kubecafe-barista` a **3 Pods**. Mantén `hpa.enabled: false` para esta prueba.

### Prueba B: Self-Heal (Protección contra cambios manuales)
1. Simula que alguien borra por error el Deployment del Mostrador directamente en el clúster:
   ```bash
   kubectl delete deployment kubecafe-mostrador -n kubecafe-express
   ```
2. Observa en la UI de Argo CD y con `kubectl get pods -n kubecafe-express -w`:  
   Con **`selfHeal: true`**, Argo CD detecta el desvío y recrea `kubecafe-mostrador`. Espera a que vuelva a `Synced` y `Healthy`; presiona `Ctrl+C` para salir de la observación.

---

## ⬅️ Siguiente paso: Volver al Proyecto Final (Misión 6)

Una vez hayas validado **Auto-Sync** y **Self-Heal** en Argo CD (`Synced & Healthy`), vuelve a la guía principal para tomar tus capturas, completar tu bitácora y abrir tu Pull Request:

- 👉 [**Volver a Misión 6 en `proyecto-final/README.md`**](../README.md#mision-6)
