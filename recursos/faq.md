# ❓ Preguntas Frecuentes: Diagnóstico y Soluciones

> 🏠 [Inicio](../README.md) · ⬅️ [Recursos](./README.md) · 📋 [Cheat Sheet `kubectl`](./cheatsheet-kubectl.md) · 🏆 [Entregar Retos](../aportes-comunidad/soluciones-retos/README.md)

Guía rápida con los **23 problemas más frecuentes** en los laboratorios, retos rotos y proyecto final de **Fundamentos de Kubernetes**. Haz clic en cualquier pregunta para desplegar la solución (**problema → explicación → ejemplo → conclusión**).

> [!TIP]
> ¿No encuentras tu caso? Regístralo en el campo **7️⃣ ¿Te quedó alguna duda?** del [Formulario de Bitácora Semanal](https://github.com/edwinbermudez91/Fundamentos-Kubernetes/issues/new?template=bitacora-semanal.yml) o abre un [Issue de Duda en Laboratorio](https://github.com/edwinbermudez91/Fundamentos-Kubernetes/issues/new?template=01-duda-laboratorio.md). *(Nunca publiques contraseñas, tokens ni archivos `.env`.)*

---

<a id="indice-faq"></a>

## 🧭 Índice rápido por módulo (23 preguntas)

| Módulo | Acceso directo |
| :--- | :-: |
| **🐳 Semana 00 — Docker y contenedores** | [Ver preguntas](#sec-00) |
| **☸️ Semana 01 — Pods y arquitectura** | [Ver preguntas](#sec-01) |
| **🔄 Semana 02 — Deployments y actualizaciones** | [Ver preguntas](#sec-02) |
| **🌐 Semana 03 — Services y Gateway API** | [Ver preguntas](#sec-03) |
| **🗃️ Semana 04 — Configuración y almacenamiento** | [Ver preguntas](#sec-04) |
| **🛡️ Semana 05 — Operación y seguridad** | [Ver preguntas](#sec-05) |
| **📦 Semana 06 — Helm** | [Ver preguntas](#sec-06) |
| **🎓 Proyecto Final — Harbor, Argo CD y entrega** | [Ver preguntas](#sec-07) |
| **🐙 Git y flujo del workshop** | [Ver preguntas](#sec-08) |

---
<a id="sec-00"></a>

## 🐳 Semana 00 — Docker y contenedores

<details>
<summary><img src="./insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>1. El contenedor se apaga apenas lo inicio</b></summary>
<br>

**Problema.** `docker run -d` termina enseguida y el contenedor no aparece en `docker ps`.

**Explicación.** Un contenedor vive mientras siga activo su proceso principal (PID 1). Si el proceso termina o se ejecuta en segundo plano dentro del contenedor, Docker lo detiene.

**Ejemplos.**

- Diagnostica: `docker ps -a` y `docker logs <contenedor>`.
- En Nginx, ejecuta el servidor en primer plano: `nginx -g 'daemon off;'`.

**Conclusión.** Mantén el servicio como proceso principal y consulta los logs antes de reconstruir la imagen.

</details>

<details>
<summary><img src="./insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>2. La aplicación dice que falta una variable o no responde desde el host</b></summary>
<br>

**Problema.** El proceso falla por una configuración ausente, o el contenedor está `Up` pero `curl localhost` devuelve `Connection refused`.

**Explicación.** La aplicación puede necesitar una variable de entorno y debe escuchar en `0.0.0.0` dentro del contenedor. Además, el puerto publicado debe apuntar al puerto donde escucha el proceso.

**Ejemplos.**

- Pasa la variable al arrancar: `docker run -e APP_SECRET_TOKEN=valor <imagen>`.
- Si la app escucha en `8080`: `docker run -p 8080:8080 <imagen>`; configura el servidor para enlazar `0.0.0.0`, no solo `127.0.0.1`.

**Conclusión.** Revisa logs, variables, dirección de enlace y ambos lados del mapeo de puertos.

</details>

> ⬆️ [Volver al índice](#indice-faq)

---

<a id="sec-01"></a>

## ☸️ Semana 01 — Pods y arquitectura

<details>
<summary><img src="./insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>3. El Pod aparece como <code>Pending</code></b></summary>
<br>

**Problema.** El Pod queda en `Pending` y no inicia.

**Explicación.** El Scheduler todavía no encuentra un nodo que satisfaga las condiciones del Pod. Una causa común es que sus `resources.requests` superen los recursos disponibles; también puede haber restricciones de almacenamiento o afinidad.

**Ejemplos.**

- Ejecuta `kubectl describe pod <pod>` y lee `Events` al final.
- Compara `requests` con `kubectl describe nodes`; para ver el consumo actual, usa `kubectl top nodes` si Metrics Server está instalado.

**Conclusión.** Corrige la condición que indican los eventos. `requests` reserva capacidad para la planificación; no representa necesariamente el consumo actual.

</details>

<details>
<summary><img src="./insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>4. El Pod muestra <code>ImagePullBackOff</code> o <code>CrashLoopBackOff</code></b></summary>
<br>

**Problema.** El Pod no llega a `Running` o se reinicia repetidamente.

**Explicación.** `ImagePullBackOff` apunta a una imagen, etiqueta, credencial o conexión de registry incorrecta. `CrashLoopBackOff` significa que el contenedor sí alcanzó a iniciar, pero el proceso sale o falla.

**Ejemplos.**

- Para la imagen: `kubectl describe pod <pod>`; confirma que la referencia exista y que el nodo pueda descargarla.
- Para el proceso: `kubectl logs <pod> --previous` y revisa `command`, `args`, variables y permisos.

**Conclusión.** Usa el estado y los eventos para distinguir un problema de descarga de uno dentro de la aplicación.

</details>

<a id="cambio-inmutable-pod"></a>
<details>
<summary><img src="./insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>5. <code>kubectl apply</code> rechaza un cambio al Pod o dice <code>Forbidden</code></b></summary>
<br>

**Problema.** Cambias `command`, `args` o `resources` de un Pod existente y la API rechaza el cambio.

**Explicación.** Muchos campos del `spec` de un Pod son inmutables. Para un Pod creado directamente, recrearlo es válido en el laboratorio. En una aplicación, el cambio debe declararse en un controlador como `Deployment`.

**Ejemplos.**

- Pod suelto de laboratorio: `kubectl delete pod <pod>` y luego `kubectl apply -f pod.yaml`.
- Deployment: edita su manifiesto y ejecuta `kubectl apply -f deployment.yaml`; el controlador reemplaza los Pods según su estrategia.

**Conclusión.** Usa Pods sueltos para aprender y diagnosticar; usa Deployments para administrar réplicas y cambios de aplicación.

</details>

> ⬆️ [Volver al índice](#indice-faq)

---

<a id="sec-02"></a>

## 🔄 Semana 02 — Deployments y actualizaciones

<details>
<summary><img src="./insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>6. El Deployment no crea Pods o sus réplicas están en cero</b></summary>
<br>

**Problema.** El Deployment existe, pero no hay Pods disponibles o el rollout no avanza.

**Explicación.** El `selector` del Deployment debe coincidir con las etiquetas de `spec.template.metadata.labels`. También puede estar fallando la imagen o la configuración del contenedor.

**Ejemplos.**

- Compara `kubectl get deployment <nombre> -o yaml` con `kubectl get pods --show-labels`.
- Revisa `kubectl describe deployment <nombre>` y `kubectl rollout status deployment/<nombre>`.

**Conclusión.** Alinea selector y etiquetas, y luego revisa eventos y estado del rollout para encontrar el siguiente bloqueo.

</details>

<details>
<summary><img src="./insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>7. <code>kubectl rollout undo</code> no recupera la aplicación</b></summary>
<br>

**Problema.** El rollback no cambia el Deployment roto.

**Explicación.** Si la revisión actual es la primera, no existe una revisión anterior. También puede que el cambio defectuoso no haya creado una nueva revisión.

**Ejemplos.**

- Comprueba el historial: `kubectl rollout history deployment/<nombre>`.
- Si solo existe una revisión, arregla el manifiesto y aplícalo de nuevo; si hay una revisión sana anterior: `kubectl rollout undo deployment/<nombre> --to-revision=<n>`.

**Conclusión.** El rollback necesita una revisión previa; mantén el historial y valida cada rollout.

</details>

> ⬆️ [Volver al índice](#indice-faq)

---

<a id="sec-03"></a>

## 🌐 Semana 03 — Services y Gateway API

<details>
<summary><img src="./insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>8. El Service no tiene <code>Endpoints</code> o la conexión es rechazada</b></summary>
<br>

**Problema.** El Service muestra `Endpoints: <none>` o la petición termina en `Connection refused`.

**Explicación.** Sin endpoints, el selector del Service no coincide con las etiquetas de Pods listos. Si sí hay endpoints, revisa que `targetPort` apunte al puerto real del contenedor y que la aplicación escuche en la interfaz adecuada.

**Ejemplos.**

- Compara `kubectl get svc <svc> -o yaml` con `kubectl get pods --show-labels` y `kubectl get endpointslices -l kubernetes.io/service-name=<svc>`.
- Revisa puertos con `kubectl describe svc <svc>`; el `port` del Service puede ser distinto del `targetPort` del contenedor.

**Conclusión.** Primero confirma que el Service encuentre Pods; después valida puerto, disponibilidad y proceso de la aplicación.

</details>

<a id="port-forward-balanceo"></a>
<details>
<summary><img src="./insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>9. <code>port-forward</code> funciona, pero el Service no reparte tráfico como esperaba</b></summary>
<br>

**Problema.** Al probar con `kubectl port-forward` parece que todas las solicitudes llegan al mismo Pod.

**Explicación.** `port-forward` sirve para depurar y establece el túnel hacia un Pod seleccionado. No es una prueba de balanceo de tráfico entre réplicas.

**Ejemplos.**

- `kubectl port-forward svc/mi-servicio 8080:80` permite acceder desde tu equipo para una prueba local.
- Para comprobar destinos, revisa `kubectl get endpointslices -l kubernetes.io/service-name=mi-servicio` y prueba el Service desde otro Pod del clúster.

**Conclusión.** Usa `port-forward` para acceso de depuración; prueba el balanceo mediante el Service desde dentro del clúster.

</details>

<details>
<summary><img src="./insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>10. Un <code>HTTPRoute</code> no recibe tráfico</b></summary>
<br>

**Problema.** La ruta existe, pero no se acepta o las peticiones no llegan al backend.

**Explicación.** El `parentRef` debe apuntar a un Gateway existente y permitido, y las referencias al Service y su puerto deben ser válidas. También se requiere un controlador Gateway API instalado.

**Ejemplos.**

- Inspecciona condiciones: `kubectl describe httproute <ruta>`; busca `Accepted` y `ResolvedRefs`.
- Confirma recursos y puertos: `kubectl get gateway,httproute,svc -A`.

**Conclusión.** Una ruta declarada no implica que haya un controlador activo ni que sus referencias sean válidas.

</details>

> ⬆️ [Volver al índice](#indice-faq)

---

<a id="sec-04"></a>

## 🗃️ Semana 04 — Configuración y almacenamiento

<details>
<summary><img src="./insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>11. La aplicación no ve un ConfigMap, Secret o archivo de configuración</b></summary>
<br>

**Problema.** El Pod inicia, pero usa valores vacíos o la aplicación dice que falta configuración.

**Explicación.** El recurso debe existir en el mismo namespace que el Pod y el nombre de la clave debe coincidir exactamente. Los cambios en variables de entorno inyectadas no se actualizan dentro de un contenedor ya iniciado.

**Ejemplos.**

- Comprueba `kubectl get configmap,secret -n <namespace>` y `kubectl describe pod <pod>`.
- Tras cambiar una variable inyectada, reinicia el Deployment: `kubectl rollout restart deployment/<nombre>`.

**Conclusión.** Verifica nombre, namespace y clave; reinicia los Pods cuando la configuración se inyecta como variable de entorno.

</details>

<details>
<summary><img src="./insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>12. El PVC queda en <code>Pending</code> o el Pod no monta el volumen</b></summary>
<br>

**Problema.** El PVC no se enlaza a un PV o el contenedor falla al montar el volumen.

**Explicación.** Puede faltar una StorageClass compatible, no haber capacidad o diferir el modo de acceso. En clústeres locales, la disponibilidad de almacenamiento depende de la configuración del clúster.

**Ejemplos.**

- Revisa `kubectl describe pvc <pvc>` y sus eventos.
- Confirma las clases disponibles con `kubectl get storageclass` y compara `storageClassName`, tamaño y `accessModes` solicitados.

**Conclusión.** Resuelve primero los eventos del PVC y confirma que el clúster pueda aprovisionar la clase y capacidad solicitadas.

</details>

> ⬆️ [Volver al índice](#indice-faq)

---

<a id="sec-05"></a>

## 🛡️ Semana 05 — Operación y seguridad

<details>
<summary><img src="./insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>13. Una probe reinicia el contenedor aunque la aplicación parezca estar activa</b></summary>
<br>

**Problema.** El Pod entra en reinicios y los eventos muestran fallos de `livenessProbe` o `readinessProbe`.

**Explicación.** La ruta, puerto o protocolo configurados pueden no coincidir con el proceso. `liveness` decide si reiniciar; `readiness` decide si enviar tráfico. Un arranque lento puede necesitar `startupProbe`.

**Ejemplos.**

- Ejecuta `kubectl describe pod <pod>` y prueba la ruta desde dentro del contenedor o desde un Pod de diagnóstico.
- Ajusta `httpGet.path` y `port` a los valores reales; agrega `startupProbe` si la inicialización tarda más que el período permitido.

**Conclusión.** Configura cada probe según su propósito y la respuesta real de la aplicación.

</details>

<details>
<summary><img src="./insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>14. El contenedor termina con <code>OOMKilled</code> o no puede ejecutarse como usuario no root</b></summary>
<br>

**Problema.** El estado indica `OOMKilled` o aparece `CreateContainerConfigError` por `runAsNonRoot`.

**Explicación.** `OOMKilled` indica que el proceso superó el límite de memoria. El error de usuario no root aparece cuando la imagen intenta iniciar como root, aunque el manifiesto lo prohíba.

**Ejemplos.**

- Para memoria: `kubectl describe pod <pod>`; revisa límite y consumo, y corrige la aplicación o dimensiona recursos con criterio.
- Para UID: inspecciona `USER` en el Dockerfile y `securityContext`; configura un UID no privilegiado compatible con permisos de archivos.

**Conclusión.** No elimines el límite ni relajes la seguridad a ciegas: identifica el consumo o ajusta la imagen al usuario requerido.

</details>

<details>
<summary><img src="./insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>15. Una llamada a la API devuelve <code>Forbidden</code></b></summary>
<br>

**Problema.** Un usuario o `ServiceAccount` recibe `Forbidden` al consultar un recurso Kubernetes.

**Explicación.** La identidad no tiene una regla RBAC que permita esa acción sobre ese recurso en ese ámbito. `Role` aplica a un namespace; `ClusterRole` puede aplicar a todo el clúster según su binding.

**Ejemplos.**

- Prueba autorización: `kubectl auth can-i list pods --as=system:serviceaccount:<ns>:<sa> -n <ns>`.
- Revisa `Role`/`ClusterRole` y su `RoleBinding`/`ClusterRoleBinding`; confirma sujeto, namespace, verbo y recurso.

**Conclusión.** Otorga solo el permiso mínimo necesario y valida la identidad exacta que hace la solicitud.

</details>

> ⬆️ [Volver al índice](#indice-faq)

---

<a id="sec-06"></a>

## 📦 Semana 06 — Helm

<details>
<summary><img src="./insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>16. <code>helm install</code> o <code>helm upgrade</code> falla al renderizar el Chart</b></summary>
<br>

**Problema.** Helm informa que falta un valor, que el YAML generado es inválido o que la plantilla tiene un error de indentación.

**Explicación.** Las plantillas leen nombres de `.Values` y producen YAML. Una clave incorrecta o una lista/mapa mal indentados puede romper el manifiesto generado.

**Ejemplos.**

- Revisa el Chart: `helm lint ./chart/kubecafe-express`.
- Inspecciona la salida antes de aplicarla: `helm template mi-release ./chart/kubecafe-express -f mi-sucursal.yaml --debug`.

**Conclusión.** Corrige el valor o template que aparece en el error y valida el YAML renderizado antes de desplegar.

</details>

<details>
<summary><img src="./insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>17. El Chart falla con <code>no matches for kind "ServiceMonitor"</code></b></summary>
<br>

**Problema.** Kubernetes rechaza un `ServiceMonitor` porque no reconoce `monitoring.coreos.com/v1`.

**Explicación.** `ServiceMonitor` es un recurso personalizado que agrega Prometheus Operator. El clúster debe tener instalado el CRD antes de crear ese recurso.

**Ejemplos.**

- Si usarás observabilidad, instala primero el stack indicado en [`proyecto-final/observability/install-monitoring.md`](../proyecto-final/observability/install-monitoring.md).
- Si no instalarás Prometheus, desactiva el recurso: `--set monitoring.serviceMonitor.enabled=false`.

**Conclusión.** Instala primero el CRD que necesita el Chart o deshabilita esa integración opcional.

</details>

<details>
<summary><img src="./insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>18. <code>helm rollback</code> no arregla el último cambio</b></summary>
<br>

**Problema.** El rollback no vuelve al estado que esperabas.

**Explicación.** Helm solo puede regresar a una revisión existente de esa release. Si elegiste otra release, namespace o revisión, el recurso objetivo no será el que querías.

**Ejemplos.**

- Lista revisiones: `helm history <release> -n <namespace>`.
- Regresa explícitamente a una revisión: `helm rollback <release> <revision> -n <namespace>` y confirma con `helm status <release> -n <namespace>`.

**Conclusión.** Identifica release, namespace y revisión antes de hacer rollback; después verifica el estado.

</details>

> ⬆️ [Volver al índice](#indice-faq)

---

<a id="sec-07"></a>

## 🎓 Proyecto Final — Harbor, Argo CD y entrega

<details>
<summary><img src="./insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>19. Los Pods no descargan imágenes desde <code>harbor.local</code></b></summary>
<br>

**Problema.** El Pod queda en `ErrImagePull` o `ImagePullBackOff` y los eventos muestran un error DNS o de conexión a Harbor.

**Explicación.** Que `harbor.local` abra en el navegador de tu equipo no garantiza que los nodos del clúster lo resuelvan o confíen en el registry. El nombre, puerto, TLS y credenciales deben ser accesibles desde los nodos.

**Ejemplos.**

- Revisa la referencia de imagen y los eventos: `kubectl describe pod <pod>`.
- Sigue la configuración de DNS y confianza del nodo en [`install-harbor.md`](../proyecto-final/registry/install-harbor.md); confirma también el `imagePullSecret` cuando Harbor sea privado.

**Conclusión.** Diagnostica desde el nodo del clúster, no solo desde el navegador del host.

</details>

<details>
<summary><img src="./insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>20. Argo CD muestra <code>OutOfSync</code>, <code>Unknown</code> o <code>ComparisonError</code></b></summary>
<br>

**Problema.** La aplicación de Argo CD no sincroniza los recursos de tu sucursal.

**Explicación.** La aplicación puede apuntar al repositorio, rama, ruta o archivo de valores equivocados; también puede carecer de permisos o encontrar un manifiesto inválido.

**Ejemplos.**

- En la pantalla de la aplicación, abre el detalle del recurso y revisa el mensaje de sincronización.
- Confirma `repoURL`, `targetRevision`, `path` y referencias a values en tu `Application`; valida localmente con `helm template` si usa Helm.

**Conclusión.** Alinea la fuente declarada con tu fork y corrige el primer error de renderizado o permiso que reporte Argo CD.

</details>

<details>
<summary><img src="./insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>21. El validador pide <code>PyYAML</code>, falla en Windows/macOS o GitHub Actions no valida mi entrega</b></summary>
<br>

**Problema.** El script no se ejecuta, muestra un error de dependencia o un workflow de un fork falla aunque en el repositorio oficial funcione.

**Explicación.** Puede ser una versión antigua del fork, un intérprete distinto o una limitación de permisos del evento de GitHub Actions. Las entregas se deben validar desde la rama y estructura esperadas por los scripts.

**Ejemplos.**

- Actualiza el fork siguiendo [Cómo sincronizar tu Fork sin Conflictos](./como-sincronizar-tu-fork.md) y ejecuta `./scripts/verificar-reto.sh <tu-usuario> semana-<NN>` desde la raíz del repositorio.
- En Actions, abre el job fallido, expande el primer paso rojo y lee su mensaje. No publiques tokens ni cambies permisos del workflow por una prueba local.

**Conclusión.** Primero sincroniza y reproduce el fallo localmente; si persiste, reporta el enlace del run y el paso exacto que falla.

</details>

<details>
<summary><img src="./insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>22. ¿Cómo entrego soluciones sin dañar los retos originales?</b></summary>
<br>

**Problema.** No sabes dónde guardar la solución o si debes editar el manifiesto con error.

**Explicación.** Los archivos de `2.reto-roto/` son material de laboratorio. La entrega va en tu carpeta bajo `aportes-comunidad/soluciones-retos/` y el validador revisa esa copia.

**Ejemplos.**

- Copia el reto a `aportes-comunidad/soluciones-retos/<usuario>/semana-02/` y documenta con comentarios qué fallaba y cómo lo corregiste.
- Valida antes del PR: `./scripts/verificar-reto.sh <usuario> semana-02`.

**Conclusión.** Conserva intacto el ejercicio original, valida tu copia y entrega mediante Pull Request siguiendo [`CONTRIBUTING.md`](../CONTRIBUTING.md).

</details>

> ⬆️ [Volver al índice](#indice-faq)

---

<a id="sec-08"></a>

## 🐙 Git y flujo del workshop

<details>
<summary><img src="./insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>23. ¿Cómo actualizo mi fork sin perder mis soluciones?</b></summary>
<br>

**Problema.** El fork quedó desactualizado y temes sobrescribir tus cambios.

**Explicación.** `upstream` apunta al repositorio oficial y `origin` a tu fork. Sincronizar incorpora cambios oficiales a tu rama; antes conviene guardar o confirmar el trabajo propio.

**Ejemplos.**

- Sigue la guía visual [Cómo Sincronizar tu Fork sin Conflictos](./como-sincronizar-tu-fork.md).
- Si Git reporta conflictos, conserva la solución propia donde corresponda, integra los cambios oficiales y vuelve a ejecutar el validador.

**Conclusión.** Sincroniza con el repositorio oficial antes de iniciar cada semana y valida de nuevo antes de abrir el PR.

</details>

> ⬆️ [Volver al índice](#indice-faq)

---
<div align="center">

🏠 [Inicio](../README.md) · ⬅️ [Recursos](./README.md) · 📋 [Cheat Sheet `kubectl`](./cheatsheet-kubectl.md) · 🏆 [Entregar Retos](../aportes-comunidad/soluciones-retos/README.md)

</div>
