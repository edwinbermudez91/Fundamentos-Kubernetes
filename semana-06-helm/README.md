# ![⚓ Semana 06: Empaquetado y Despliegues con Helm (Charts, Values, Templates y Releases)](../recursos/titulos/readme-semana-06-empaquetado-y-despliegues-con-he-be282f7ac5.svg)

> ⬅️ [Anterior: Semana 05](../semana-05-operacion-seguridad/README.md) · 🏠 [Inicio](../README.md) · 🎓 [Certificados](../certificados/README.md) · [Siguiente: Proyecto Final](../proyecto-final/README.md) ➡️

> *"En KubeCafé ya no copiamos y editamos 10 archivos YAML cada vez que abrimos una sucursal nueva. Creamos un **Kit de Franquicia (`Helm Chart`)** parametrizado con **`values.yaml`**, lo validamos con `helm lint` y lo desplegamos, actualizamos o revertimos en segundos (`install`, `upgrade`, `rollback`)."*

---

## 🧭 Antes de empezar

**Nivel** Avanzado · **Duración estimada** 90–120 min de práctica guiada + tiempo de retos · **Requisito** Deployments, Services, YAML y `helm version`.

### 🗺️ Tu ruta guiada en esta semana (síguela en orden)

| Paso | Qué hacer | Acceso directo |
| :---: | :--- | :--- |
| **1** | **Mira la clase y la presentación (PDF)** | <img src="../recursos/insignias/botones/icon-pdf.svg" height="14" align="absmiddle" alt="PDF" /> [**`6.KubeCafe-Helm-Charts-y-Despliegues-Parametrizados.pdf`**](../recursos/diapositivas/6.KubeCafe-Helm-Charts-y-Despliegues-Parametrizados.pdf) · <img src="../recursos/insignias/botones/icon-youtube.svg" width="14" height="14" align="absmiddle" alt="YouTube" /> [Sesión 13](https://www.youtube.com/watch?v=1aWNE55lKvY) |
| **2** | **Prepara dónde practicar** (clúster local o en línea) | 🧪 [Playground iximiuz](https://labs.iximiuz.com/trainings/fundamentos-de-docker-y-kubernetes-2ae16ea8/) *(o verifica `helm version`)* |
| **3** | **Revisa el mapa de temas** (Charts, Values, Templates, Releases) | [📂 Contenido de la Semana](#-contenido-de-la-semana) |
| **4** | **Practica con `kubecafe-chart/`** y `helm upgrade/rollback` | [🧪 Abrir `1.ejemplos/`](./1.ejemplos/README.md) |
| **5** | **Resuelve los 6 retos rotos** (`+60 XP`) | [💥 Abrir `2.reto-roto/`](./2.reto-roto/README.md) |
| **6** | **Cierra las 7 semanas y pasa al integrador** | [📋 Cierre](#cierre-de-la-semana) · [🎓 Proyecto Final ➡️](../proyecto-final/README.md) |

<details>
<summary><img src="../recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>📚 Documentación oficial, comunidad y recursos extra</b></summary>

- **Documentación oficial:** [Helm Docs](https://helm.sh/docs/) · [Chart Template Guide](https://helm.sh/docs/chart_template_guide/) · [Chart Hooks](https://helm.sh/docs/topics/charts_hooks/) · [Chart Tests](https://helm.sh/docs/topics/chart_tests/) · [Helm CLI](https://helm.sh/docs/helm/)
- **Comunidad oficial CNCF:** [Únete a Cloud Native Medellín en CNCF Community Groups](https://ocgroups.dev/cncf/group/2majk4r)

</details>

---

## 🎯 Objetivos de Aprendizaje

Al finalizar esta semana serás capaz de:
1. Instalar, listar y desinstalar Charts de repositorios oficiales (`helm repo`, `helm install`, `helm list`).
2. Entender la anatomía de un **Helm Chart**: `Chart.yaml`, `values.yaml`, `templates/`, `NOTES.txt` y `tests/`.
3. Validar y renderizar plantillas localmente antes de tocar el clúster (`helm lint`, `helm template`, `--dry-run --debug`).
4. Gestionar el ciclo de vida de un Release con **`helm upgrade`**, **`helm history`** y **`helm rollback`**.
5. Crear y ejecutar pruebas automatizadas con **`helm test`** (*Helm Hooks*).
6. Resolver los **6 Retos Rotos de Helm** en [`2.reto-roto/`](./2.reto-roto) para sumar **+60 XP**.

---

## 📂 Contenido de la Semana

### 🧪 Ejemplos Prácticos (`1.ejemplos/`)

Ejecuta los 5 laboratorios en orden desde [`1.ejemplos/README.md`](./1.ejemplos/README.md) (usando el Chart [`kubecafe-chart/`](./1.ejemplos/kubecafe-chart)):

| Lab | Tema | Guía paso a paso |
| :-: | :--- | :--- |
| **01** | Instalar un Chart desde un repositorio oficial (`helm repo`, `--dry-run`) | [Ver paso a paso](./1.ejemplos/README.md#lab-01) |
| **02** | Anatomía de `kubecafe-chart/` y `helm create` | [Ver paso a paso](./1.ejemplos/README.md#lab-02) |
| **03** | `helm lint`, `helm template` y despliegue (`dev` vs `prod`) | [Ver paso a paso](./1.ejemplos/README.md#lab-03) |
| **04** | Ciclo de vida: `helm upgrade`, `helm history` y `helm rollback` | [Ver paso a paso](./1.ejemplos/README.md#lab-04) |
| **05** | Pruebas automatizadas con `helm test` (*Hooks*) | [Ver paso a paso](./1.ejemplos/README.md#lab-05) |

## 💥 Retos Rotos de la Semana 06 (`2.reto-roto/` · `+60 XP`)

En [`2.reto-roto/README.md`](./2.reto-roto/README.md) encontrarás las instrucciones completas y **6 retos prácticos de Helm** (+10 XP por reto):

| # | Carpeta del Reto | Error / Misión | Pista rápida | Guía | XP |
| :-: | :--- | :--- | :--- | :-: | :-: |
| **01** | [`01-chart-metadata-roto/`](./2.reto-roto/01-chart-metadata-roto) | `Chart.yaml` con `apiVersion` y `version` SemVer inválidos. | Usa `apiVersion: v2` y SemVer válido (`0.1.0`). | [📘 Guía](./2.reto-roto/README.md) | **+10 XP** |
| **02** | [`02-template-values-roto/`](./2.reto-roto/02-template-values-roto) | El template referencia `.Values.imagen.tag` inexistente. | Alinea la clave del template con `values.yaml`. | [📘 Guía](./2.reto-roto/README.md) | **+10 XP** |
| **03** | [`03-template-indentacion-nindent/`](./2.reto-roto/03-template-indentacion-nindent) | Falta `\| nindent 12` en `resources` de `deployment.yaml`. | Valida la salida renderizada con `helm template`. | [📘 Guía](./2.reto-roto/README.md) | **+10 XP** |
| **04** | [`04-service-port-mismatch/`](./2.reto-roto/04-service-port-mismatch) | `targetPort` y selector equivocados en `service.yaml`. | Nginx escucha en `80`; revisa el selector de labels. | [📘 Guía](./2.reto-roto/README.md) | **+10 XP** |
| **05** | [`05-helm-hook-test-roto/`](./2.reto-roto/05-helm-hook-test-roto) | El hook `helm.sh/hook: test` falla consultando `:9999`. | Corrige el puerto hasta ver `Phase: Succeeded`. | [📘 Guía](./2.reto-roto/README.md) | **+10 XP** |
| **06** | [`06-helm-cli-upgrade-rollback/`](./2.reto-roto/06-helm-cli-upgrade-rollback) | Interactivo: `upgrade`, `history`, `rollback` y `solucion.sh`. | Entrega `values-prod.yaml` + `solucion.sh` corregidos. | [📘 Guía](./2.reto-roto/README.md) | **+10 XP** |

> 🚀 **Entrega:** copia el contenido de `2.reto-roto/` directamente dentro de tu carpeta `semana-06/`, sin crear otra carpeta `2.reto-roto/`. Sigue la [guía de entrega](../aportes-comunidad/soluciones-retos/README.md) y su tabla para la semana 06.

---

## Cierre de la semana

### Auto-chequeo rápido

Desde la raíz del repositorio, valida el Chart y renderiza los valores de producción:

```bash
helm lint semana-06-helm/1.ejemplos/kubecafe-chart
helm template demo semana-06-helm/1.ejemplos/kubecafe-chart -f semana-06-helm/1.ejemplos/kubecafe-chart/values-prod.yaml
```

**Esperado:** `helm lint` no reporta errores y el Service renderizado muestra `type: NodePort` y `nodePort: 30087`.

### Autoevaluación

¿Cómo eliges la revisión que recuperarás si falla una actualización?

<details>
<summary>Compara tu respuesta</summary>

Consulta `helm history RELEASE -n NAMESPACE` e identifica la última revisión que funcionó. Tras el rollback, comprueba el estado y ejecuta las pruebas del chart.

</details>

### Criterios de aprobación

La semana se completa al validar los **6 retos** (+60 XP en total). Cada reto suma 10 XP. La bitácora opcional (`bitacora.md`, más de 40 caracteres) suma otros 10 XP.

Para copiar y enviar los retos, sigue la [guía paso a paso de entrega](../aportes-comunidad/soluciones-retos/README.md), especialmente la estructura especial para Helm de la semana 06. Desde la raíz del repositorio, sustituye `TU_USUARIO` por tu usuario de GitHub y verifica la semana:

```bash
./scripts/verificar-reto.sh TU_USUARIO semana-06
```

### Limpieza del laboratorio

Confirma el contexto con `kubectl config current-context`. Si instalaste el chart, localiza tu release con `helm list -A` y ejecuta `helm uninstall RELEASE -n NAMESPACE` con sus valores reales. El renderizado local no crea recursos.

## 🚀 Siguiente paso: `🎓 Proyecto Final — KubeCafé Express (+250 XP)`

¿Ya completaste los retos y el Chart de Helm? Integra **Docker + StatefulSet + NetworkPolicy + Helm + Argo CD GitOps** en tu propia sucursal:

- 👉 [**Abrir Guía del Proyecto Final (`proyecto-final/`)**](../proyecto-final/README.md)
- 👉 [**Ver Tabla de Posiciones y Portafolios (`ASISTENTES.md`)**](../ASISTENTES.md)

---

<div align="center">

⬅️ [**Anterior: Semana 05 — Salud & Seguridad**](../semana-05-operacion-seguridad/README.md) • 🏠 [Inicio del Workshop](../README.md) • ➡️ [**Siguiente: 🎓 Proyecto Final KubeCafé Express**](../proyecto-final/README.md)

</div>
