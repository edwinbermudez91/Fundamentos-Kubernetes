# ![🏆 Soluciones de Retos y Portafolios de la Comunidad](../../recursos/titulos/readme-soluciones-de-retos-y-portafolios-de-la-co-3316e13f91.svg)

> 🏠 [Inicio](../../README.md) · ⬅️ [Manual Comunidad](../README.md) · 👥 [Ranking (`ASISTENTES.md`)](../../ASISTENTES.md) · 🎓 [Certificados](../../certificados/README.md)

<div align="center">

[![Llenar Bitácora (+10 XP)](../../recursos/insignias/botones/btn-bitacora.svg)](https://github.com/edwinbermudez91/Fundamentos-Kubernetes/issues/new?template=bitacora-semanal.yml)
[![Ver Ranking y Portafolios](https://img.shields.io/badge/Ranking_y_Portafolios-ASISTENTES-326CE5?style=for-the-badge&logo=kubernetes&logoColor=white)](../../ASISTENTES.md)
[![Catálogo de Insignias SVG](../../recursos/insignias/botones/btn-insignias.svg)](../../recursos/portafolio-y-badges.md)

</div>

Aquí entregas tus soluciones a los **Retos Rotos** de cada semana (**`+10 XP` por reto** + **`+10 XP` por bitácora semanal**). Tu portafolio (`README.md` con insignias SVG) se genera **automáticamente**.

---

## ⚡ Entrega tu semana en 4 pasos (copiar y pegar)

Reemplaza **`TU-USUARIO`** por tu usuario de GitHub (y `semana-01` por la semana que estés resolviendo):

```bash
# 1. Crea tu rama
git checkout -b TU-USUARIO/semana-01

# 2. Crea tu carpeta y copia los retos (sin tocar los originales)
mkdir -p aportes-comunidad/soluciones-retos/TU-USUARIO/semana-01
cp semana-01-arquitectura/2.reto-roto/*.yaml aportes-comunidad/soluciones-retos/TU-USUARIO/semana-01/

# 3. Corrige los archivos en TU carpeta, pruébalos en tu clúster y valida tu entrega
./scripts/verificar-reto.sh TU-USUARIO semana-01

# 4. Sube tu rama y abre el Pull Request en GitHub
git add aportes-comunidad/soluciones-retos/TU-USUARIO/
git commit -m "Solución retos semana 01 - TU-USUARIO"
git push origin TU-USUARIO/semana-01
```

> [!TIP]
> **¿No sabes qué copiar en cada semana?** Usa la tabla de abajo con el origen exacto y el enlace a los retos.

---

## 📂 Qué carpeta copiar por semana (`32 retos`)

| Semana | Tu carpeta destino | Retos | De dónde copiar | Enlace |
| :-: | :--- | :-: | :--- | :-: |
| **00** | `TU-USUARIO/semana-00/` | 5 | `semana-00-fundamentos-docker/2.reto-roto/` | [Ver retos](../../semana-00-fundamentos-docker/2.reto-roto/README.md) |
| **01** | `TU-USUARIO/semana-01/` | 4 | `semana-01-arquitectura/2.reto-roto/*.yaml` | [Ver retos](../../semana-01-arquitectura/2.reto-roto/README.md) |
| **02** | `TU-USUARIO/semana-02/` | 4 | `semana-02-deployments/2.reto-roto/*.yaml` | [Ver retos](../../semana-02-deployments/2.reto-roto/README.md) |
| **03** | `TU-USUARIO/semana-03/` | 4 | `semana-03-services-gateway/2.reto-roto/*.yaml` | [Ver retos](../../semana-03-services-gateway/2.reto-roto/README.md) |
| **04** | `TU-USUARIO/semana-04/` | 5 | `semana-04-configuracion-almacenamiento/2.reto-roto/*.yaml` | [Ver retos](../../semana-04-configuracion-almacenamiento/2.reto-roto/README.md) |
| **05** | `TU-USUARIO/semana-05/` | 4 | `semana-05-operacion-seguridad/2.reto-roto/*.yaml` | [Ver retos](../../semana-05-operacion-seguridad/2.reto-roto/README.md) |
| **06** | `TU-USUARIO/semana-06/` | 6 | `semana-06-helm/2.reto-roto/` | [Ver retos](../../semana-06-helm/2.reto-roto/README.md) |
| **Final** | `TU-USUARIO/proyecto-final/` | — | Script `./proyecto-final/scripts/preparar-mi-sucursal.sh TU-USUARIO` | [Ver guía](../../proyecto-final/README.md) |

<details>
<summary><img src="../../recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>🌳 Ver ejemplo completo del árbol de carpetas (semanas 00–06 + Proyecto Final)</b></summary>
<br>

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

- [ ] **No modificaste** los archivos originales en `semana-XX-.../2.reto-roto/` (revisa con `git status`).
- [ ] **Probaste** tus soluciones en tu clúster/Docker y quedan en `Up` / `Running`.
- [ ] **Pasaste** `./scripts/verificar-reto.sh TU-USUARIO semana-XX` sin errores.
- [ ] **Comentaste** (`#`) brevemente qué estaba roto y cómo lo arreglaste.

---

<details>
<summary><img src="../../recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>📚 Documentación oficial para resolver los retos</b></summary>
<br>

- **Docker:** [Referencia de Dockerfile](https://docs.docker.com/reference/dockerfile/) · [Docker CLI](https://docs.docker.com/reference/cli/docker/) · [Mejores prácticas](https://docs.docker.com/develop/develop-images/dockerfile_best-practices/)
- **Kubernetes:** [Cheat Sheet `kubectl`](https://kubernetes.io/es/docs/reference/kubectl/cheatsheet/) · [Depuración de Pods](https://kubernetes.io/es/docs/tasks/debug/debug-application/debug-pods/) · [Pods](https://kubernetes.io/es/docs/concepts/workloads/pods/) · [Deployments](https://kubernetes.io/es/docs/concepts/workloads/controllers/deployment/) · [Services](https://kubernetes.io/es/docs/concepts/services-networking/service/) · [EndpointSlices](https://kubernetes.io/es/docs/concepts/services-networking/endpoint-slices/) · [Gateway API](https://gateway-api.sigs.k8s.io/) · [Cilium Gateway API](https://docs.cilium.io/en/stable/network/servicemesh/gateway-api/gateway-api/)

</details>

---

<div align="center">

⬅️ [Manual Comunidad](../README.md) · 🏠 [Inicio](../../README.md) · 👥 [Ranking](../../ASISTENTES.md) · 🎓 [Certificados](../../certificados/README.md)

</div>
