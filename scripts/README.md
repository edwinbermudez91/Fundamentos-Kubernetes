# ![⚙️ Scripts de Automatización y Validación](../recursos/titulos/readme-scripts-de-automatizaci-n-y-validaci-n-95f225c4e7.svg)

> 🏠 [Inicio](../README.md) · 🎓 [Certificados](../certificados/README.md) · 🏆 [Asistentes](../ASISTENTES.md)

Esta carpeta reúne los scripts que validan los retos semanales, calculan el ranking de gamificación, emiten certificados verificables y ejecutan comprobaciones de CI. Se mantienen aquí sin moverlos para preservar las rutas usadas por GitHub Actions.

---

## Entorno de Python para CI

Desde la raíz, activa un entorno virtual con Python 3.12 y ejecuta `bash scripts/ci/python/instalar.sh`. Añade `-r portal.txt` para auditar códigos QR. La compilación necesita herramientas de C/C++ y las bibliotecas de desarrollo de JPEG, zlib y WebP.

Para [GHSA-rr9w-vmjp-9cg9](https://github.com/advisories/GHSA-rr9w-vmjp-9cg9) se usa temporalmente el [commit corregido de Pillow](https://github.com/python-pillow/Pillow/commit/f1d7ae17507a9131ee5f7599dd045a6ef4d40e08). El instalador verifica los hashes del código y de las herramientas de compilación. Cuando exista una versión estable corregida, vuelve a usar ruedas binarias y regenera el archivo de dependencias.

### Comprobar el entorno de certificados

Estas dependencias se usan al validar entregas y generar certificados. Para crear un clúster con `setup-lab.sh` puedes omitir esta sección.

```bash
# Desde la raíz del repositorio, con el entorno virtual activo
bash scripts/ci/python/instalar.sh -r portal.txt
python -m pip check
python -c 'from PIL import __version__; print(__version__)'
python scripts/test_certificados.py
python scripts/test_aprobaciones.py
```

El commit fijado se identifica como `13.1.0.dev0`. Si falla la compilación, comprueba que tienes un compilador C/C++ y los paquetes de desarrollo `libjpeg-dev`, `zlib1g-dev` y `libwebp-dev` en Ubuntu. El instalador comprueba los formatos JPEG, PNG mediante zlib y WebP.

Al migrar a una versión estable, revisa el aviso de seguridad, actualiza [requirements.in](./ci/python/requirements.in) y regenera [requirements.txt](./ci/python/requirements.txt) con hashes. Retira los pasos de compilación de [instalar.sh](./ci/python/instalar.sh) cuando ya no hagan falta. Repite las pruebas en un entorno limpio y comprueba el estado de Dependabot después de integrar el cambio en la rama principal.

## 🧩 Gamificación, Asistentes y Retos

| Script | Lenguaje | Propósito |
| :--- | :---: | :--- |
| [`generar-asistentes.js`](./generar-asistentes.js) | Node.js | Evalúa entregas en `aportes-comunidad/soluciones-retos/`, calcula XP/rangos, genera los portafolios individuales, actualiza `ASISTENTES.md` (tabla + mosaico) y el podio Top 10 de `README.md`. |
| [`bonus-comunidad.js`](./bonus-comunidad.js) | Node.js | Valida y gestiona evidencias de bonus de comunidad (`comunidad-bonus.json`: PRs, peer review, publicaciones, video demo). |
| [`verificar-reto.sh`](./verificar-reto.sh) | Bash | Validador local rápido para comprobar retos rotos antes de abrir un Pull Request. |

---

## 🎓 Certificados Verificables

| Script | Lenguaje | Propósito |
| :--- | :---: | :--- |
| [`certificados.py`](./certificados.py) | Python | Genera PDFs con `reportlab`, ID único `KCF-...`, código QR, duración (`7 semanas` o `7 semanas + Proyecto Final`), páginas de verificación y botón en el portafolio. |
| [`aprobaciones.py`](./aprobaciones.py) | Python | Gestiona solicitudes y registros de aprobación individual de participantes que alcanzan `32/32` retos. |
| [`publicar-certificados.py`](./publicar-certificados.py) | Python | Publica los PDFs originales en releases inmutables de GitHub y verifica integridad SHA-256. |

---

## 🔍 Utilidades de CI (`scripts/ci/`)

| Script | Lenguaje | Propósito |
| :--- | :---: | :--- |
| [`ci/validar_documentacion.py`](./ci/validar_documentacion.py) | Python | Valida estructura y consistencia de documentación Markdown del repositorio. |
| [`ci/validar_workloads.py`](./ci/validar_workloads.py) | Python | Verifica manifiestos y cargas de trabajo de Kubernetes. |
| [`ci/compatibilidad.sh`](./ci/compatibilidad.sh) | Bash | Comprueba la matriz de versiones de herramientas definida en [`COMPATIBILIDAD.md`](../COMPATIBILIDAD.md). |
| [`ci/analizar-imagenes.sh`](./ci/analizar-imagenes.sh) | Bash | Analiza imágenes de contenedores en CI. |
| [`ci/test_workloads.py`](./ci/test_workloads.py) | Python | Pruebas unitarias de los validadores de cargas de trabajo. |

---

## 🧪 Cómo ejecutar las pruebas

Consulta el [entorno de desarrollo](../docs/desarrollo/entorno.md) y ejecuta `make setup` y `make validate` desde la raíz.

---

⬅️ [Volver al inicio](../README.md) · 🧭 [Documentación de desarrollo](../docs/README.md)
