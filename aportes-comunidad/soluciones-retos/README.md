# ![🏆 Soluciones de Retos y Portafolios de la Comunidad](../../recursos/titulos/readme-soluciones-de-retos-y-portafolios-de-la-co-3316e13f91.svg)

> 🏠 [Inicio](../../README.md) · 🤝 [Formas de contribuir](../../CONTRIBUTING.md) · ⬅️ [Aportes de la comunidad](../README.md) · 👥 [Ranking (`ASISTENTES.md`)](../../ASISTENTES.md) · 🎓 [Certificados](../../certificados/README.md)

<div align="center">

[![Llenar Bitácora (+10 XP)](../../recursos/insignias/botones/btn-bitacora.svg)](https://github.com/edwinbermudez91/Fundamentos-Kubernetes/issues/new?template=bitacora-semanal.yml)
[![Ver Ranking y Portafolios](https://img.shields.io/badge/Ranking_y_Portafolios-ASISTENTES-326CE5?style=for-the-badge&logo=kubernetes&logoColor=white)](../../ASISTENTES.md)
[![Catálogo de Insignias SVG](../../recursos/insignias/botones/btn-insignias.svg)](../../recursos/portafolio-y-badges.md)

</div>

Aquí entregas tus soluciones a los **Retos Rotos** de cada semana (**`+10 XP` por reto** + **`+10 XP` por bitácora semanal**). Tu portafolio (`README.md` con insignias SVG) se genera **automáticamente**.

---

## 🚀 Tu primera entrega: semana 00 paso a paso

Empieza por la semana 00 y entrega **una semana por pull request (PR)**. Un PR propone tus cambios al repositorio del curso para revisión. Los ejemplos usan Bash (en Windows, Git Bash); reemplaza `TU-USUARIO` por tu usuario de GitHub, con la misma escritura en cada comando.

### 1. Prepara tu copia

Necesitas una cuenta de GitHub, Git, Docker para probar la semana 00 y Node.js para evaluar los retos localmente. Para subir cambios por HTTPS configura la [autenticación de GitHub](https://docs.github.com/es/authentication/keeping-your-account-and-data-secure/about-authentication-to-github).

Si aún no configuraste tu identidad de Git, sustituye estos valores por tu nombre y un correo asociado a tu cuenta de GitHub:

```bash
git config --global user.name "Tu nombre"
git config --global user.email "tu-correo@ejemplo.com"
```

Entra al [repositorio oficial](https://github.com/edwinbermudez91/Fundamentos-Kubernetes), selecciona **Fork** y luego **Create fork** en tu cuenta. El fork es tu propia copia del repositorio en GitHub. Después clónalo en tu computadora y entra en la carpeta creada:

```bash
git clone https://github.com/TU-USUARIO/Fundamentos-Kubernetes.git
cd Fundamentos-Kubernetes
```

**Si ya clonaste el repositorio oficial para seguir los laboratorios, no necesitas otra copia:** crea primero tu fork y continúa con la comprobación de `origin` de abajo; allí se explica cómo cambiarlo para que apunte a tu fork.

El fork y el clon se crean una sola vez; para las siguientes semanas reutiliza esa carpeta. En adelante ejecuta los comandos desde la raíz de tu clon, la carpeta `Fundamentos-Kubernetes`. Comprueba que `origin` apunte a **tu fork**, no al repositorio oficial:

```bash
git remote -v
```

`origin` es el nombre que Git asigna al repositorio clonado. Debes ver `TU-USUARIO/Fundamentos-Kubernetes` en las direcciones de `fetch` y `push`. Si apuntan al repositorio oficial, corrígelas:

```bash
git remote set-url origin https://github.com/TU-USUARIO/Fundamentos-Kubernetes.git
git remote -v
```

### 2. Sincroniza y crea una rama

En GitHub abre tu fork, selecciona `main` y pulsa **Sync fork → Update branch** si aparece. Luego, en la terminal:

```bash
git status
git checkout main
git pull --ff-only origin main
git checkout -b TU-USUARIO/semana-00
```

`git status` debe mostrar que no tienes cambios pendientes antes de cambiar de rama. La última orden crea una rama para esta entrega y te sitúa en ella. Si ya existe, elige otro nombre o vuelve a ella con `git checkout TU-USUARIO/semana-00`. Si hay conflictos, consulta la [guía de sincronización](../../recursos/como-sincronizar-tu-fork.md) y no descartes tu trabajo.

### 3. Copia los retos de Docker

Lee los [retos de la semana 00](../../semana-00-fundamentos-docker/2.reto-roto/README.md). Crea tu carpeta y copia los retos completos, conservando sus directorios y archivos ocultos:

```bash
mkdir -p aportes-comunidad/soluciones-retos/TU-USUARIO/semana-00
cp -R semana-00-fundamentos-docker/2.reto-roto/. aportes-comunidad/soluciones-retos/TU-USUARIO/semana-00/
ls aportes-comunidad/soluciones-retos/TU-USUARIO/semana-00/
```

Verás cinco carpetas de retos (`01-...` a `05-...`) y un `README.md`. Corrige **solo las copias** dentro de tu carpeta personal: no modifiques los originales, las carpetas de otras personas ni archivos compartidos como `ASISTENTES.md`, `README.md` o `asistentes.json`. La copia incluye un `.env` de ejemplo para practicar; Git ignora los archivos `.env`. No fuerces su inclusión ni subas credenciales reales o secretos.

Si incluyes README copiados en tu PR, revisa y corrige sus enlaces relativos: al cambiar de carpeta pueden dejar de funcionar. También puedes omitir los README que no necesites; para la solución con `docker run -e` del reto 02 debes conservar el README de tu copia y documentar allí tu solución.

### 4. Resuelve y verifica

Lee el enunciado y las instrucciones de cada reto, corrige los archivos copiados y prueba el resultado con Docker para la semana 00 o con las herramientas indicadas para la semana posterior. Si un comando del enunciado usa una ruta original, sustitúyela por la ruta de tu copia. Explica brevemente qué estaba roto y cómo lo corregiste.

Desde la raíz del clon ejecuta:

```bash
./scripts/verificar-reto.sh TU-USUARIO semana-00
```

El argumento de semana filtra el reporte de retos; la revisión de YAML recorre tu carpeta personal. El reporte muestra los retos reconocidos y sus estados `OK` o `FAIL`: para la semana 00 revisa que aparezcan los cinco resueltos, corrige los errores y vuelve a ejecutar el comando. Para otras semanas, comprueba los retos esperados en la tabla. Si falta Node.js, el script avisa y omite la evaluación. Para YAML usa `yamllint`, Ruby o Python con PyYAML si están disponibles; para los charts de la semana 06 usa Helm si está instalado. Lee los avisos: las comprobaciones omitidas no quedan verificadas. El script es una ayuda y no reemplaza las pruebas prácticas.

Para diagnosticar, puedes consultar el estado con `docker ps -a` o `kubectl get pods`, inspeccionar un recurso con `docker inspect` o `kubectl describe pod` y revisar sus registros con `docker logs` o `kubectl logs`. Para consultar campos de Kubernetes usa `kubectl explain`; encontrarás más referencias al final de esta guía.

### 5. Guarda y sube la entrega

Revisa los archivos nuevos y asegúrate de incluir solo tu semana, sin secretos. Luego prepara y revisa los cambios antes del commit:

```bash
git status
git add aportes-comunidad/soluciones-retos/TU-USUARIO/semana-00/
git diff --cached --stat
git diff --cached
git commit -m "Solución retos semana 00 - TU-USUARIO"
git push -u origin TU-USUARIO/semana-00
```

El **commit** guarda tus cambios localmente y **push** sube tu rama al fork en GitHub. Si falla la autenticación o aparecen archivos ajenos, consulta los problemas frecuentes de esta guía.

### 6. Abre y sigue tu PR

En tu fork en GitHub selecciona **Compare & pull request**. Comprueba que el repositorio y rama de destino sean `edwinbermudez91/Fundamentos-Kubernetes` y `main`, y que el origen sea tu fork y la rama `TU-USUARIO/semana-00`. Si no aparece el botón, usa **Pull requests → New pull request** y selecciona esos valores.

Escribe un título como `Solución retos semana 00 - @TU-USUARIO`, describe tu solución y selecciona **Create pull request**. En **Files changed**, comprueba que solo aparezcan archivos de tu carpeta. Revisa las comprobaciones y el reporte automático; si debes corregir algo, edita tu copia, repite `git add` y `git commit` y ejecuta `git push` en la misma rama. El PR se actualizará. Tras la revisión y el merge, se procesa el progreso; el reporte anterior es una estimación.

También puedes abrir un PR con algunos retos resueltos y pedir pistas en sus comentarios; el progreso se evalúa por reto. Mantén ese PR limitado a una sola semana.

### 7. Continúa con la siguiente semana

Después de la revisión y el merge, sincroniza tu fork y vuelve a ejecutar el paso 2 con una nueva rama `TU-USUARIO/semana-01`. Crea la carpeta de la semana 01 y copia sus manifiestos YAML:

```bash
mkdir -p aportes-comunidad/soluciones-retos/TU-USUARIO/semana-01
cp semana-01-arquitectura/2.reto-roto/*.yaml aportes-comunidad/soluciones-retos/TU-USUARIO/semana-01/
```

Luego repite los pasos 4–6 usando `semana-01` en el verificador, las rutas, el commit y el PR. Sigue en orden hasta la semana 06, con una rama y un PR por semana. Para las semanas 01–05 usa `cp` con los YAML de la tabla; para la 06 copia el **contenido** del directorio con `cp -R` y `/.` como en la semana 00. Las carpetas `01-...` a `06-...` deben quedar directamente dentro de `semana-06/`, sin `2.reto-roto/` intermedio, para que el evaluador y `helm lint` las reconozcan. Cada semana tiene sus propias instrucciones y herramientas de laboratorio.

---

## 📂 Qué copiar por semana (`32 retos`)

Las rutas de destino son relativas a `aportes-comunidad/soluciones-retos/`. Crea primero la carpeta destino con `mkdir -p`; después usa el origen indicado y el tipo de copia explicado arriba.

| Semana | Tu carpeta destino | Retos | De dónde copiar | Enlace |
| :-: | :--- | :-: | :--- | :-: |
| **00** | `TU-USUARIO/semana-00/` | 5 | `semana-00-fundamentos-docker/2.reto-roto/.` | [Ver retos](../../semana-00-fundamentos-docker/2.reto-roto/README.md) |
| **01** | `TU-USUARIO/semana-01/` | 4 | `semana-01-arquitectura/2.reto-roto/*.yaml` | [Ver retos](../../semana-01-arquitectura/2.reto-roto/README.md) |
| **02** | `TU-USUARIO/semana-02/` | 4 | `semana-02-deployments/2.reto-roto/*.yaml` | [Ver retos](../../semana-02-deployments/2.reto-roto/README.md) |
| **03** | `TU-USUARIO/semana-03/` | 4 | `semana-03-services-gateway/2.reto-roto/*.yaml` | [Ver retos](../../semana-03-services-gateway/2.reto-roto/README.md) |
| **04** | `TU-USUARIO/semana-04/` | 5 | `semana-04-configuracion-almacenamiento/2.reto-roto/*.yaml` | [Ver retos](../../semana-04-configuracion-almacenamiento/2.reto-roto/README.md) |
| **05** | `TU-USUARIO/semana-05/` | 4 | `semana-05-operacion-seguridad/2.reto-roto/*.yaml` | [Ver retos](../../semana-05-operacion-seguridad/2.reto-roto/README.md) |
| **06** | `TU-USUARIO/semana-06/` | 6 | `semana-06-helm/2.reto-roto/.` | [Ver retos](../../semana-06-helm/2.reto-roto/README.md) |
| **Final** | `TU-USUARIO/proyecto-final/` | — | Script `./proyecto-final/scripts/preparar-mi-sucursal.sh TU-USUARIO` | [Ver guía](../../proyecto-final/README.md) |

<details>
<summary><img src="../../recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>🌳 Ver ejemplo completo del árbol de carpetas (semanas 00–06 + Proyecto Final)</b></summary>
<br>

Cuando completes varias entregas, la estructura puede verse así; las bitácoras son opcionales:

```text
aportes-comunidad/soluciones-retos/TU-USUARIO/
├── README.md           # Generado automáticamente por el bot (tu Portafolio)
├── semana-00/          # 5 carpetas (01-dockerfile-roto ... 05-puerto-y-host-desalineado) + bitacora.md
├── semana-01/          # 4 archivos YAML + bitacora.md
├── semana-02/          # 4 archivos YAML + bitacora.md
├── semana-03/          # 4 archivos YAML + bitacora.md
├── semana-04/          # 5 archivos YAML + bitacora.md
├── semana-05/          # 4 archivos YAML + bitacora.md
├── semana-06/          # 6 carpetas de Helm + bitacora.md
└── proyecto-final/     # Generado con preparar-mi-sucursal.sh
```

</details>

---

## 📔 Suma `+10 XP` extra con tu Bitácora Semanal (opcional)

- **Opción A — Sin Git (1 minuto · recomendado):** abre el [**Formulario de Bitácora Semanal**](https://github.com/edwinbermudez91/Fundamentos-Kubernetes/issues/new?template=bitacora-semanal.yml). El bot crea `bitacora.md`, suma `+10 XP` y actualiza tu portafolio.
- **Opción B — Con tu PR:** copia [`PLANTILLA-BITACORA.md`](./PLANTILLA-BITACORA.md) dentro de tu carpeta semanal como `bitacora.md` y complétala.

---

## ✅ Checklist rápido antes del PR

- [ ] Tu rama y tu PR incluyen **solo la semana que entregas**, dentro de tu carpeta personal; no cambiaste originales ni archivos compartidos.
- [ ] Probaste las soluciones en Docker o en el laboratorio correspondiente, siguiendo cada enunciado.
- [ ] Ejecutaste `./scripts/verificar-reto.sh TU-USUARIO semana-XX` con la semana correcta y revisaste los resultados y avisos.
- [ ] Explicaste brevemente qué estaba roto y cómo lo arreglaste; no incluiste credenciales ni secretos.
- [ ] Revisaste los archivos preparados y seleccionaste el repositorio oficial y `main` como destino del PR.

---

## 🛟 Problemas frecuentes

| Si ocurre esto | Qué hacer |
| :--- | :--- |
| `No existe la carpeta` al verificar | Comprueba que ejecutas el comando desde el clon, sustituiste `TU-USUARIO` y la carpeta tiene esa escritura y contiene `semana-XX/`. |
| El verificador indica `FAIL`, no detecta un reto o muestra menos retos resueltos | Comprueba la carpeta de la semana y los nombres; revisa el enunciado, corrige y vuelve a verificar. Una semana puede estar incompleta aunque el comando termine sin error. |
| Se omite la evaluación o la validación YAML/Helm | Instala la herramienta indicada en el aviso y verifica de nuevo. |
| El PR incluye archivos fuera de tu carpeta | Revisa **Files changed** y `git status`. Retira los cambios sin borrar trabajo que necesites; si los preparaste pero aún no hiciste commit, usa `git restore --staged RUTA` con la ruta concreta. Si ya están en commits o no sabes cómo retirarlos, pide ayuda en el PR. |
| `push` falla por autenticación o permisos | Comprueba que `origin` apunte a tu fork, configura la autenticación de GitHub para HTTPS y vuelve a intentar. |
| `pull --ff-only` falla o hay cambios locales que impiden cambiar de rama | No fuerces el pull ni descartes tus cambios. Guarda tu trabajo de forma segura, consulta la [guía de sincronización](../../recursos/como-sincronizar-tu-fork.md) y pide ayuda si hay conflictos. |
| Kubernetes rechaza cambiar un campo inmutable de un Pod | Revisa el error y el recurso afectado; puede ser necesario borrar y recrear ese Pod. Esta operación interrumpe el Pod, así que verifica el contexto y namespace antes de hacerlo. |

También puedes [crear archivos desde el navegador en GitHub](https://docs.github.com/es/repositories/working-with-files/managing-files/creating-new-files), en tu fork y una rama propia. Conserva las rutas y archivos requeridos de la semana y abre el PR contra el repositorio oficial; las pruebas prácticas requieren el entorno correspondiente.

---

<details>
<summary><img src="../../recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>📚 Documentación oficial para resolver los retos</b></summary>
<br>

- **Docker:** [Referencia de Dockerfile](https://docs.docker.com/reference/dockerfile/) · [Docker CLI](https://docs.docker.com/reference/cli/docker/) · [Mejores prácticas](https://docs.docker.com/develop/develop-images/dockerfile_best-practices/)
- **Kubernetes:** [Cheat Sheet `kubectl`](https://kubernetes.io/es/docs/reference/kubectl/cheatsheet/) · [Depuración de Pods](https://kubernetes.io/es/docs/tasks/debug/debug-application/debug-pods/) · [Pods](https://kubernetes.io/es/docs/concepts/workloads/pods/) · [Deployments](https://kubernetes.io/es/docs/concepts/workloads/controllers/deployment/) · [Services](https://kubernetes.io/es/docs/concepts/services-networking/service/) · [EndpointSlices](https://kubernetes.io/es/docs/concepts/services-networking/endpoint-slices/) · [Gateway API](https://gateway-api.sigs.k8s.io/) · [Cilium Gateway API](https://docs.cilium.io/en/stable/network/servicemesh/gateway-api/gateway-api/)

</details>

---

<div align="center">

⬅️ [Aportes de la comunidad](../README.md) · 🏠 [Inicio](../../README.md) · 👥 [Ranking](../../ASISTENTES.md) · 🎓 [Certificados](../../certificados/README.md)

</div>
