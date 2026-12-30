# 🤝 Guía de la Comunidad: Cómo Contribuir en Fundamentos-Kubernetes

> 🏠 [Inicio](./README.md) · 🤝 [Aportes de la comunidad](./aportes-comunidad/README.md) · 🏆 [Entregar Retos](./aportes-comunidad/soluciones-retos/README.md) · 👥 [Ranking (`ASISTENTES.md`)](./ASISTENTES.md) · 🎓 [Certificados](./certificados/README.md) · 🧰 [Recursos](./recursos/README.md)

<div align="center">

[![Registrarme en 30 seg](./recursos/insignias/botones/btn-registro.svg)](https://github.com/edwinbermudez91/Fundamentos-Kubernetes/issues/new?template=registro-asistente.yml)
[![Llenar Bitácora (+10 XP)](./recursos/insignias/botones/btn-bitacora.svg)](https://github.com/edwinbermudez91/Fundamentos-Kubernetes/issues/new?template=bitacora-semanal.yml)
[![Sincronizar Fork](./recursos/insignias/botones/doc-sync-fork.svg)](./recursos/como-sincronizar-tu-fork.md)
[![Ver Ranking](./recursos/insignias/botones/btn-insignias.svg)](./ASISTENTES.md)

</div>

Aquí **cualquier aporte cuenta**: registrarte en el Muro, resolver retos rotos, documentar tu bitácora o compartir trucos.  
🇨🇴 **Comunidad oficial:** únete a [**Cloud Native Medellín (CNCF)**](https://ocgroups.dev/cncf/group/2majk4r).

---

## 🎯 4 Formas de Contribuir

| Acción | Cómo hacerlo | Puntos |
| :--- | :--- | :-: |
| **1. Regístrate** | Usa el [Formulario Visual](https://github.com/edwinbermudez91/Fundamentos-Kubernetes/issues/new?template=registro-asistente.yml) *(sin Git)*. | **`+10 XP`** |
| **2. Resuelve Retos Rotos** | Empieza por la semana 00 en [Aportes de la comunidad](./aportes-comunidad/README.md). | **`+10 XP` c/u** |
| **3. Bitácora Semanal** | Usa el [Formulario de Bitácora](https://github.com/edwinbermudez91/Fundamentos-Kubernetes/issues/new?template=bitacora-semanal.yml) o copia [`PLANTILLA-BITACORA.md`](./aportes-comunidad/soluciones-retos/PLANTILLA-BITACORA.md). | **`+10 XP`** |
| **4. Comparte Cheatsheets** | Comparte tus apuntes en tu carpeta personal y consulta las [cheatsheets de la comunidad](./aportes-comunidad/cheatsheets/). | **Comunidad** |

<details>
<summary><img src="./recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>🏆 Ver rangos automáticos, XP y certificados</b></summary>
<br>

El bot de GitHub Actions valida tus PRs y actualiza tu rango automáticamente en [`ASISTENTES.md`](./ASISTENTES.md):

| Rango / Insignia | Requisito | XP |
| :--- | :--- | :-: |
| ⛵ **Marinero (Bronce)** | Registro inicial | **`10 XP`** |
| 🧭 **Timonel K8s (Plata)** | 2+ semanas completadas al 100% | variable |
| ⚓ **Capitán K8s (Oro)** | 7 semanas completas (32 retos) | **`330 XP`** *(+70 con bitácoras)* |
| 🎓 **Arquitecto K8s** | [Proyecto Final](./proyecto-final/README.md) aprobado con bitácora | **`+250 XP`** |
| 🏆 **Almirante K8s (Élite)** | 7 semanas + Proyecto Final + Bonus | **`1.000 XP`** |

Al completar los **32 retos** (semanas `00`–`06`) obtienes tu [**Certificado PDF con QR**](./certificados/README.md) previa aprobación del organizador.

</details>

---

## 🚀 Entrega de retos

Empieza por la **semana 00** y continúa en orden, entregando una semana por pull request. El índice de aportes te lleva a la guía de entrega y a los demás recursos de la comunidad.

**[Ir a Aportes de la comunidad](./aportes-comunidad/README.md)**

---

## 🎨 Estándar de diagramas Mermaid

Para que todos los diagramas del curso sean fáciles de leer tanto en tema claro como oscuro, todo bloque `flowchart` o `graph` debe incluir **`linkStyle`** con **`stroke-width:2.5px`** y nuestra paleta semántica:

| Color | Código Hex | Uso recomendado |
| :--- | :---: | :--- |
| 🔵 **Azul Kubernetes** | `#38BDF8` | Flujo principal / entrada / API |
| 🟢 **Verde esmeralda** | `#10B981` | Éxito / `Ready` / permitido / tráfico OK |
| 🟡 **Ámbar** | `#F59E0B` | Decisión / advertencia / capa intermedia |
| 🟠 **Naranja** | `#F97316` | Build / despliegue / alternativa |
| 🟣 **Púrpura** | `#A855F7` | Seguridad / RBAC / observabilidad / nube |
| 🩵 **Cian** | `#22D3EE` | Datos / almacenamiento / caché |
| 🩷 **Rosa** | `#EC4899` | Integraciones / eventos adicionales |
| 🔴 **Rojo** | `#EF4444` | Error / bloqueo / tráfico denegado |

```mermaid
flowchart LR
    A["Cliente"] -->|"Petición"| B["Servicio"]
    B -->|"OK"| C["Pod Ready"]
    B -->|"Bloqueado"| D["Error 403"]

    linkStyle 0 stroke:#38BDF8,stroke-width:2.5px
    linkStyle 1 stroke:#10B981,stroke-width:2.5px
    linkStyle 2 stroke:#EF4444,stroke-width:2.5px
```

---

<div align="center">

⬅️ [Volver al inicio](./README.md) · 🏆 [Entregar Retos](./aportes-comunidad/soluciones-retos/README.md) · 👥 [Ranking](./ASISTENTES.md) · 🎓 [Certificados](./certificados/README.md)

</div>
