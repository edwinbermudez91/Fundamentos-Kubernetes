# ![🌐 Semana 03: Redes en Kubernetes — Services, CoreDNS y Gateway API](../recursos/titulos/readme-semana-03-redes-en-kubernetes-services-cor-a8a66cd6b9.svg)

> ⬅️ [Anterior: Semana 02](../semana-02-deployments/README.md) · 🏠 [Inicio](../README.md) · 🎓 [Certificados](../certificados/README.md) · [Siguiente: Semana 04](../semana-04-configuracion-almacenamiento/README.md) ➡️

> *"En KubeCafé, los baristas (Pods) rotan de turno y cambian de puesto todo el tiempo. Para que un cliente o la caja no tengan que perseguirlos por todo el local, existen el **Mesero (`Service`)**, la **Puerta Principal (`Gateway`)** y la **Recepcionista (`HTTPRoute`)**."*

---

## 🧭 Antes de empezar

**Nivel** Intermedio · **Duración estimada** 90–120 min de práctica guiada + tiempo de retos · **Requisito** Deployments y selectores (CRD de Gateway API + controlador compatible para `HTTPRoute`).

### 🗺️ Tu ruta guiada en esta semana (síguela en orden)

| Paso | Qué hacer | Acceso directo |
| :---: | :--- | :--- |
| **1** | **Mira la clase y la presentación (PDF)** | <img src="../recursos/insignias/botones/icon-pdf.svg" height="14" align="absmiddle" alt="PDF" /> [**`3.KubeCafe-Services-y-Gateway-API.pdf`**](../recursos/diapositivas/3.KubeCafe-Services-y-Gateway-API.pdf) · <img src="../recursos/insignias/botones/icon-youtube.svg" width="14" height="14" align="absmiddle" alt="YouTube" /> [Sesión 7](https://www.youtube.com/watch?v=9YwzQ3tPyeg) · <img src="../recursos/insignias/botones/icon-youtube.svg" width="14" height="14" align="absmiddle" alt="YouTube" /> [Sesión 8](https://www.youtube.com/watch?v=9M5sjqylqMw) |
| **2** | **Prepara dónde practicar** (clúster local o en línea) | 🧪 [Playground iximiuz](https://labs.iximiuz.com/trainings/fundamentos-de-docker-y-kubernetes-2ae16ea8/) *(o verifica tu clúster)* |
| **3** | **Entiende Services, CoreDNS y Gateway API** | [☕ Analogía KubeCafé](#-la-analogía-de-kubecafé-mesero-puerta-y-recepcionista) |
| **4** | **Ejecuta los laboratorios de redes y Canary** (`1.ejemplos/`) | [🧪 Abrir `1.ejemplos/`](./1.ejemplos/README.md) |
| **5** | **Resuelve los 4 retos rotos** (`+40 XP`) | [💥 Abrir `2.reto-roto/`](./2.reto-roto/README.md) |
| **6** | **Cierra la semana y avanza** | [📋 Cierre](#cierre-de-la-semana) · [Siguiente: Semana 04 ➡️](../semana-04-configuracion-almacenamiento/README.md) |

<details>
<summary><img src="../recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>📚 Documentación oficial, comunidad y recursos extra</b></summary>

- **Documentación oficial:** [K8s Services](https://kubernetes.io/es/docs/concepts/services-networking/service/) · [EndpointSlices](https://kubernetes.io/docs/concepts/services-networking/endpoint-slices/) · [DNS para Services y Pods](https://kubernetes.io/es/docs/concepts/services-networking/dns-pod-service/) · [CoreDNS](https://coredns.io/manual/toc/) · [Kubernetes Gateway API](https://gateway-api.sigs.k8s.io/) · [Cilium Gateway API](https://docs.cilium.io/en/stable/network/servicemesh/gateway-api/gateway-api/) · [Gateway API Inference Extension](https://gateway-api-inference-extension.sigs.k8s.io/) · [Blog K8s Inference Extension](https://kubernetes.io/blog/2025/06/05/introducing-gateway-api-inference-extension/)
- **Labs y simulacros:** [Ejercicios Cilium (Isovalent Labs)](https://labs.isovalent.com/#/overview) · [🎯 Mock Exams CKNE (Isovalent)](https://labs.isovalent.com/#/ckne)
- **Comunidad oficial CNCF:** [Únete a Cloud Native Medellín en CNCF Community Groups](https://ocgroups.dev/cncf/group/2majk4r)

</details>

---

## 🎯 Objetivos de Aprendizaje

Al finalizar esta semana serás capaz de:
1. **Entender por qué las IPs de los Pods son efímeras** y cómo un `Service` ofrece una IP virtual estable (`ClusterIP`) y balanceo de carga automático.
2. **Diferenciar los tipos de exposición**:
   - `ClusterIP`: comunicación interna exclusiva dentro del clúster.
   - `NodePort`: exposición externa directa en el rango `30000-32767` de cada nodo.
   - `LoadBalancer` (con **Cilium LB IPAM + L2 Announcements**): asignación de IP externa real (`EXTERNAL-IP`) sin necesidad de abrir un `NodePort` (`allocateLoadBalancerNodePorts: false`).
3. **Usar el DNS interno (`CoreDNS`)** para conectar microservicios por nombre y FQDN (`<service>.<namespace>.svc.cluster.local`).
4. **Inspeccionar `Endpoints` y `EndpointSlices`** (`kubectl get endpoints` / `kubectl get endpointslices`) para diagnosticar si un `Service` está conectado correctamente a sus Pods y entender por qué `EndpointSlices` reemplaza a `Endpoints` en clústeres modernos.
5. **Enrutar tráfico HTTP moderno con Gateway API y AI Gateway** (`Gateway` + `HTTPRoute` + `Canary` por peso + balanceo hacia modelos de IA **Ollama** y `Gateway API Inference Extension` en CPU).
6. **Resolver los 4 retos rotos de la semana** y acumular **+40 XP** en el marcador de la comunidad.

---

## ☕ La Analogía de KubeCafé: Mesero, Puerta y Recepcionista

```mermaid
flowchart LR
    EXT["🌐 Cliente Externo"] -->|"HTTP :80"| GW["🚪 Gateway<br/>(kubecafe-gateway)"]
    GW -->|"Enruta por Path"| HR["🧭 HTTPRoute<br/>(/cocina y /menu)"]

    HR -->|"/cocina"| SVC1["🤵 Service: cocina-svc<br/>(ClusterIP)"]
    HR -->|"/menu"| SVC2["🤵 Service: menu-nodeport-svc<br/>(NodePort :30080)"]

    SVC1 -->|"Balancea (app: kubecafe-cocina)"| P1["☕ Pod Cocina 1"] & P2["☕ Pod Cocina 2"]
    SVC2 -->|"Balancea (app: kubecafe-menu)"| P3["📋 Pod Menú 1"] & P4["📋 Pod Menú 2"]

    TEST["🧪 Pod Tester<br/>(kubecafe-salon)"] -.->|"DNS: cocina-svc.default.svc.cluster.local"| SVC1

    style EXT fill:#475569,color:#fff
    style GW fill:#2563eb,color:#fff
    style HR fill:#7c3aed,color:#fff
    style SVC1 fill:#0284c7,color:#fff
    style SVC2 fill:#0284c7,color:#fff
    style P1 fill:#16a34a,color:#fff
    style P2 fill:#16a34a,color:#fff
    style P3 fill:#16a34a,color:#fff
    style P4 fill:#16a34a,color:#fff
    style TEST fill:#d97706,color:#fff

    linkStyle 0 stroke:#38BDF8,stroke-width:2.5px
    linkStyle 1 stroke:#10B981,stroke-width:2.5px
    linkStyle 2 stroke:#F59E0B,stroke-width:2.5px
    linkStyle 3 stroke:#F97316,stroke-width:2.5px
    linkStyle 4 stroke:#A855F7,stroke-width:2.5px
    linkStyle 5 stroke:#22D3EE,stroke-width:2.5px
    linkStyle 6 stroke:#EC4899,stroke-width:2.5px
```

- **ClusterIP (`cocina-svc`):** El mesero interno que solo atiende pedidos entre las áreas de KubeCafé. Nadie desde la calle puede hablarle directo.
- **NodePort (`menu-nodeport-svc`):** Una ventanilla directa en la fachada del local (puerto `30080`). Útil para pruebas rápidas.
- **CoreDNS:** El directorio telefónico interno; permite llamar a `cocina-svc.default.svc.cluster.local` sin saber en qué mesa (IP) está cada barista.
- **Endpoints vs. EndpointSlices:** La lista real de IPs de los Pods conectados detrás de un `Service`. `Endpoints` guarda todas las IPs en un solo objeto (legado), mientras que **`EndpointSlices`** (el estándar moderno) divide esas IPs en bloques de hasta 100 entradas para escalar mucho mejor en clústeres grandes y soportar dual-stack IPv4/IPv6.
- **Gateway API (`Gateway` + `HTTPRoute`):** La puerta principal elegante del local y la recepcionista que envía `/cocina` a la cocina y `/menu` al menú usando un solo punto de entrada.

---

## 🧪 Ejemplos Prácticos (`1.ejemplos/`)

Ejecuta los laboratorios en orden. Guía detallada y comandos completos en [`1.ejemplos/README.md`](./1.ejemplos/README.md):

| # | Archivo YAML | Qué aprenderás | Guía paso a paso |
| :-: | :--- | :--- | :--- |
| **01** | [`01-service-clusterip-interno.yaml`](./1.ejemplos/01-service-clusterip-interno.yaml) | Service `ClusterIP`, `Endpoints` y `EndpointSlices` | [Ver paso a paso](./1.ejemplos/README.md#lab-01) |
| **02** | [`02-service-nodeport-externo.yaml`](./1.ejemplos/02-service-nodeport-externo.yaml) | Exposición directa con `NodePort` (`:30080`) | [Ver paso a paso](./1.ejemplos/README.md#lab-02) |
| **03** | [`03-dns-interno-coredns.yaml`](./1.ejemplos/03-dns-interno-coredns.yaml) | Descubrimiento DNS con `CoreDNS` (*cross-namespace*) | [Lab 3](./1.ejemplos/README.md#lab-03) · [Imperativo](./1.ejemplos/README.md#lab-04) |
| **04** | [`04-gateway-api-httproute.yaml`](./1.ejemplos/04-gateway-api-httproute.yaml) · [`04b`](./1.ejemplos/04b-httproute-por-dominio.yaml) · [`04c`](./1.ejemplos/04c-httproute-por-header.yaml) · [`04d`](./1.ejemplos/04d-httproute-canary-peso.yaml) | `Gateway` (Cilium) + `HTTPRoute` (path, dominio, header, peso) | [Ver paso a paso](./1.ejemplos/README.md#lab-08) |
| **05** | [`05-frontend-nodeport-backend-clusterip.yaml`](./1.ejemplos/05-frontend-nodeport-backend-clusterip.yaml) | Integrador Frontend `NodePort` → Backend `ClusterIP` | [Ver paso a paso](./1.ejemplos/README.md#lab-05) |
| **06** | [`06-canary-solo-service.yaml`](./1.ejemplos/06-canary-solo-service.yaml) | Canary Deployment con solo Service (`75% / 25%`) | [Ver paso a paso](./1.ejemplos/README.md#lab-06) |
| **07** | [`07-gateway-canary-deployment.yaml`](./1.ejemplos/07-gateway-canary-deployment.yaml) | Canary con Gateway API (`80% / 20%`) + `/canary-ui` | [Ver paso a paso](./1.ejemplos/README.md#lab-09) |
| **08** | [`08-gateway-ia-ollama-modelos.yaml`](./1.ejemplos/08-gateway-ia-ollama-modelos.yaml) | AI Gateway: Frontend → 2 modelos Ollama + `/ia/auto` | [Ver paso a paso](./1.ejemplos/README.md#lab-10) |
| **09** | [`09a`](./1.ejemplos/09a-crds-inference-extension.yaml) · [`09-bonus`](./1.ejemplos/09-bonus-gateway-inference-extension.yaml) · [`09b`](./1.ejemplos/09b-frontend-inference-chat.yaml) | Bonus: Gateway API Inference Extension + `/chat` | [Ver paso a paso](./1.ejemplos/README.md#lab-11) |
| **10** | [`10a-cilium-ippool-l2.yaml`](./1.ejemplos/10a-cilium-ippool-l2.yaml) · [`10b-service-loadbalancer-app.yaml`](./1.ejemplos/10b-service-loadbalancer-app.yaml) | Cilium LB IPAM + L2 Announcements (`LoadBalancer`) | [Ver paso a paso](./1.ejemplos/README.md#lab-07) |

---

## 💥 Retos Rotos de la Semana 03 (`2.reto-roto/` · `+40 XP`)

En [`2.reto-roto/README.md`](./2.reto-roto/README.md) encontrarás las instrucciones completas y **4 incidentes de red** (+10 XP por reto):

| # | Archivo del Reto | Error a resolver | Pista rápida | Guía | XP |
| :-: | :--- | :--- | :--- | :-: | :-: |
| **01** | [`01-service-selector-roto.yaml`](./2.reto-roto/01-service-selector-roto.yaml) | `selector` mismatch (`Endpoints: <none>`) | Compara `spec.selector` con `labels` del Pod. | [📘 Guía](./2.reto-roto/README.md) | **+10 XP** |
| **02** | [`02-service-targetport-incorrecto.yaml`](./2.reto-roto/02-service-targetport-incorrecto.yaml) | `targetPort` equivocado (`Connection refused`) | Alinea `targetPort` con `containerPort`. | [📘 Guía](./2.reto-roto/README.md) | **+10 XP** |
| **03** | [`03-nodeport-fuera-de-rango.yaml`](./2.reto-roto/03-nodeport-fuera-de-rango.yaml) | `nodePort` fuera de `30000-32767` | Usa un puerto válido dentro del rango `30000-32767`. | [📘 Guía](./2.reto-roto/README.md) | **+10 XP** |
| **04** | [`04-httproute-parentref-roto.yaml`](./2.reto-roto/04-httproute-parentref-roto.yaml) | `parentRefs` y `backendRefs` rotos | Verifica el nombre del `Gateway` y del `Service` destino. | [📘 Guía](./2.reto-roto/README.md) | **+10 XP** |

> 🚀 **Entrega:** sigue la [guía paso a paso](../aportes-comunidad/soluciones-retos/README.md) para copiar, verificar y enviar los retos de la semana 03.
> 📝 **Bitácora opcional (+10 XP):** [Formulario de Bitácora Semanal](https://github.com/edwinbermudez91/Fundamentos-Kubernetes/issues/new?template=bitacora-semanal.yml) eligiendo `semana-03`.

## Cierre de la semana

### Auto-chequeo rápido

Con el [ejemplo 01](./1.ejemplos/README.md#lab-01) aplicado y sus Pods listos, inspecciona los destinos del Service antes de limpiar los laboratorios. Si ya lo eliminaste, vuelve a aplicarlo siguiendo ese ejemplo:

```bash
kubectl get endpointslices -l kubernetes.io/service-name=cocina-svc
```

**Esperado:** la columna `ENDPOINTS` contiene direcciones de los dos Pods de cocina.

### Autoevaluación

Si los Pods están listos y el Service no tiene destinos, ¿qué compararías primero?

<details>
<summary>Compara tu respuesta</summary>

Compara el selector del Service con las etiquetas de los Pods en el mismo namespace. Si hay destinos pero la conexión falla, revisa también el targetPort.

</details>

### Criterios de aprobación

La semana se completa al validar los **4 retos** (+40 XP en total). Cada reto suma 10 XP. La bitácora opcional (`bitacora.md`, más de 40 caracteres) suma otros 10 XP.

Para copiar y enviar los retos, sigue la [guía paso a paso de entrega](../aportes-comunidad/soluciones-retos/README.md). Desde la raíz del repositorio, sustituye `TU_USUARIO` por tu usuario de GitHub y verifica la semana:

```bash
./scripts/verificar-reto.sh TU_USUARIO semana-03
```

### Limpieza del laboratorio

Confirma el contexto con `kubectl config current-context`. Retira primero las HTTPRoute del ejercicio y después sus Services y Deployments. Conserva el controlador y las CRD compartidas.

---

<div align="center">

⬅️ [**Anterior: Semana 02 — Deployments**](../semana-02-deployments/README.md) • 🏠 [Inicio del Workshop](../README.md) • ➡️ [**Siguiente: Semana 04 — Config & Almacenamiento**](../semana-04-configuracion-almacenamiento/README.md)

</div>
