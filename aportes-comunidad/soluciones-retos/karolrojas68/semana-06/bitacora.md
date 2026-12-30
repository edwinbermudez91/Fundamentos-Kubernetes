# 📔 Bitácora de Aprendizaje — ⚓ Semana 06: Empaquetado y Despliegues con Helm

> ⛵ **Tripulante:** [`@karolrojas68`](https://github.com/karolrojas68)  
> 🗓️ **Fecha de registro:** `2026-12-30`  
> 🎓 **Portafolio Principal:** [⬅️ Volver a mi Portafolio Profesional K8s](../README.md)

---

## 1️⃣ 💡 ¿Qué aprendí esta semana?

Aprendí a gestionar, validar y depurar charts de Helm usando Go Templates, funciones como toYaml nindent, hooks de prueba (helm test) y el ciclo de vida completo de un release con install, upgrade, history y rollback.

---

## 2️⃣ 🧩 ¿Qué fue lo más retador y cómo lo resolví?

Lo más retador fue entender que Helm procesa expresiones {{ ... }} incluso dentro de comentarios YAML con # (lo que rompía el renderizado del Reto 03 al dejar un bloque viejo comentado con toYaml). Lo solucioné usando comentarios nativos de Helm {{- /* ... */ -}} y ajustando la sangría con | nindent 12. Además, diagnostiqué referencias erróneas en .Values (Reto 02), desalineación de selector y targetPort en un Service (Reto 04), un puerto incorrecto en un hook de prueba (Reto 05) y un fallo de imagen inexistente en values-prod.yaml (Reto 06).

---

## 3️⃣ 💻 Comandos y herramientas que practiqué

Para poder realizar los Rotos de la semana 6 debo instalar helm

winget install Helm.Helm


ROTO 01-chart-metadata-roto

apiVersion: v1: En Helm 3, los Charts deben declarar apiVersion: v2 (el formato v1 era de Helm 2 y no soporta campos modernos como type: application

version: &quot;1.0&quot;: Helm exige estrictamente que la versión del Chart cumpla con el estándar Semantic Versioning 2.0 (SemVer) de tres segmentos (MAJOR.MINOR.PATCH, por ejemplo &quot;1.0.0&quot; o &quot;0.1.0&quot;

Error 
[ERROR] Chart.yaml: chart type is not valid in apiVersion &#39;v1&#39;. It is valid in apiVersion &#39;v2&#39;
[WARNING] Chart.yaml: version &#39;1.0&#39; is not a valid SemVerV2
![captura](./assets/7075f944-114b-4b75-bbe9-7b35eb31eccf.png)

Corrección

![captura](./assets/9513bef5-6571-4bb2-a40b-e8db1a00a59b.png)

![captura](./assets/cc12edd4-4100-4b83-8df5-fd1bb34aea8f.png)



- **Causa raíz:** Chart.yaml declaraba apiVersion: v1 (esquema heredado de Helm 2) y version: &quot;1.0&quot;` incumpliendo el estándar de versionado semántico de tres segmentos requerido por Helm.
- **Solución:** Se actualizó apiVersion a v2 y version a &quot;1.0.0&quot;, validando la estructura con helm lint.
- **Aprendizaje:** Todo Chart moderno de Helm requiere apiVersion: v2 y una versión estrictamente SemVer (MAJOR.MINOR.PATCH`) para empaquetarse y desplegarse sin errores.

ROTO 02-template-values-roto

Identificar error:

![captura](./assets/52d32efa-2149-450b-9e4f-e01e4ca0d116.png)

Error de referencia en .Values: En values.yaml, el bloque está definido bajo la clave en inglés image (image.repository e image.tag), pero templates/deployment.yaml intenta leer {{ .Values.imagen.tag }} (con n al final). Al no existir la clave imagen en el árbol de valores, Helm falla con un error de puntero nulo (nil pointer evaluating interface {}.tag)


Corrección:
Cambiando .Values.imagen.tag por .Values.image.tag

![captura](./assets/002f4e6b-9c10-4267-be09-1e2427da3c25.png)

![captura](./assets/bbbdd0a9-73b0-43aa-8bcd-ac2cb69c3c64.png)

- **Causa raíz:** La plantilla templates/deployment.yaml referenciaba {{ .Values.imagen.tag }} en lugar de {{ .Values.image.tag }}, provocando un error nil pointer 
- **Solución:** Se corrigió la ruta de la variable a .Values.image.tag para coincidir con la estructura de values.yaml y se ajustó la sangría YAML.
- **Aprendizaje:** Las rutas dentro del objeto .Values en Go Templates son sensibles a mayúsculas y nombres exactos; helm lint y helm template detectan claves inexistentes antes de desplegar en el clúster.

ROTO 03-template-indentacion-nindent

Diágnostico Error

[WARNING] templates/deployment.yaml: object name does not conform to Kubernetes naming requirements: &quot;&quot;: metadata.name: Invalid value: &quot;&quot;: a lowercase RFC 1123 subdomain must consist of lower case alphanumeric characters, &#39;-&#39; or &#39;.&#39;, and must start and end with an alphanumeric character (e.g. &#39;example.com&#39;, regex used for validation is &#39;[a-z0-9]([-a-z0-9]*[a-z0-9])?(\.[a-z0-9]([-a-z0-9]*[a-z0-9])?)*&#39;)


Falta de salto de línea e indentación (nindent): En templates/deployment.yaml, la expresión {{- toYaml .Values.resources }} inyecta el bloque YAML de resources sin salto de línea ni sangría inicial. Como el guion {{- recorta los espacios en blanco previos, el resultado queda pegado al mismo nivel de resources: (o sin los 12 espacios que requieren requests: y limits: dentro de spec.template.spec.containers[*]), rompiendo la sintaxis YAML


Corrección:





- **Causa raíz:** La plantilla inyectaba {{- toYaml .Values.resources }} sin nindent, provocando que las claves requests y limits quedaran sin salto de línea ni la sangría de 12 espacios requerida por el esquema YAML del contenedor.
- **Solución:** Se agregó | nindent 12 a la expresión Go Template ({{- toYaml .Values.resources | nindent 12 }}) y se corrigió la alineación de containers y ports.
- **Aprendizaje:** Al usar toYaml en Helm para insertar bloques completos desde values.yaml, el filtro nindent N añade automáticamente un salto de línea seguido de N espacios en cada línea del bloque generado.


ROTO 04-service-port-mismatch


Diágnostico:

targetPort incorrecto en values.yaml: El contenedor de Nginx en templates/deployment.yaml expone containerPort: 80, pero values.yaml tiene configurado service.targetPort: 8080. El Service intentaría enviar tráfico a un puerto donde Nginx no está escuchando.
Selector desalineado en templates/service.yaml: El Service busca Pods con la etiqueta app: reto-04-equivocado, mientras que los Pods del Deployment tienen app: reto-04-web. Al no coincidir las etiquetas, el Service no tendrá endpoints y no podrá enrutar tráfico.







Correción:






- **Causa raíz:** En service.yaml, el selector apuntaba a app: reto-04-equivocadoen lugar de app: reto-04-web, y en values.yaml el targetPort estaba en 8080 mientras Nginx escucha en el puerto 80.
- **Solución:** Se actualizó targetPort a 80 en values.yaml, se corrigió el selector a app: reto-04-web en service.yaml (conservando el bloque original en comentario nativo de Helm `{{- /* ... */ -}}`) y se ajustó la indentación YAML de las listas.
- **Aprendizaje:** Para que un Service enrute tráfico correctamente en Helm, tanto el selector como el targetPort parametrizado desde values.yaml deben coincidir exactamente con las labels y containerPort definidos en el Deployment.


ROTO 5 05-helm-hook-test-roto

![captura](./assets/c9299307-86cf-4211-b1b6-146ae7f11458.png)

Puerto incorrecto en test-connection.yaml: El Pod del hook de prueba intenta hacer wget a http://{{ .Release.Name }}-reto-05-svc:9999, pero el Service expone el puerto definido en values.yaml (service.port: 80). Por eso al correr helm test, la conexión falla.

En test-connection.yaml (y también en deployment.yaml y service.yaml), los guiones - name:, - containerPort: y - port: están desalineados respecto a containers: y ports


Solución

![captura](./assets/b749324c-a58d-4977-8841-bb6ab55c308b.png)

![captura](./assets/36ff9081-63b6-4671-869b-59bcb36808e3.png)


- **Causa raíz:** En templates/tests/test-connection.yaml, el Pod de prueba hacía wget al puerto hardcodeado 9999 en lugar del puerto expuesto por el Service (80).
- **Solución:** Se parametrizó la URL del hook usando {{ .Values.service.port }} (http://{{ .Release.Name }}-reto-05-svc:{{ .Values.service.port }}), conservando el bloque original en {{- /* ... */ -}}, y se corrigió la indentación YAML de las listas.
- **Aprendizaje:** Los hooks de prueba (&quot;helm.sh/hook&quot;: test) deben consumir las mismas variables de values.yaml  que los recursos principales para evitar desalineaciones en tiempo de ejecución.


ROTO 06-helm-cli-upgrade-rollback

Diágnostico 

![captura](./assets/b8311d92-4c04-4383-af27-2bc2b3a4b51b.png)

Etiqueta de imagen inexistente en values-prod.yaml: El archivo tiene tag: version-fantasma-999, lo que provoca que al hacer helm upgrade los Pods entren en ImagePullBackOff / ErrImagePull.

Archivo solucion.sh incompleto: Solo tiene los comentarios guía y falta documentar la secuencia exacta de comandos (helm install, helm upgrade, helm history, helm rollback y el helm upgrade final con la etiqueta corregida)

solución:

![captura](./assets/cb475a98-9b3d-4bc9-8c5f-c2f9ad1b68df.png)


![captura](./assets/1862e595-5e92-408e-8895-6137d88109d8.png)

![captura](./assets/0546a73c-cf26-4b96-a965-f1c6a0d82753.png)

![captura](./assets/92893f22-ab16-43f1-8850-f3e1fb6409a9.png)


- **Causa raíz:** En values-prod.yaml, la etiqueta de imagen version-fantasma-999 no existía, provocando un fallo al ejecutar helm upgrade.
- **Solución:** Se documentó en solucion.sh el flujo completo (install → upgrade fallido → history → rollback a revisión 1 → upgrade final), se corrigió tag: alpine en values-prod.yaml y se ajustó la sangría YAML en deployment.yaml.
- **Aprendizaje:** Helm versiona cada despliegue como una revisión inmutable, permitiendo auditar cambios con helm history y revertir de forma segura e inmediata con helm rollback  .

---

## 4️⃣ 🚀 Aplicación real y próximos pasos

En proyectos reales, empaquetar aplicaciones con Helm permite reutilizar la misma estructura de manifiestos entre ambientes (dev, qa, prod) cambiando solo archivos values, validar cambios antes de desplegar con helm lint/helm template en pipelines CI/CD y revertir despliegues fallidos en segundos con helm rollback.

---

<div align="center">
  <sub>🏔️☕ Bitácora registrada en <b><a href="https://github.com/edwinbermudez91/Fundamentos-Kubernetes">De Cero a Capitán en Kubernetes — Cloud Native Medellín (CNCF)</a></b></sub>
</div>
