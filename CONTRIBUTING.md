# 🤝 Guía de la Comunidad: Cómo Contribuir en Fundamentos-Kubernetes

> 🏠 [Inicio](./README.md) · 🏆 [Entregar Retos](./aportes-comunidad/soluciones-retos/README.md) · 👥 [Ranking (`ASISTENTES.md`)](./ASISTENTES.md) · 🎓 [Certificados](./certificados/README.md) · 🧰 [Recursos](./recursos/README.md)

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
| **1. Regístrate** | Usa el [Formulario Visual](https://github.com/edwinbermudez91/Fundamentos-Kubernetes/issues/new?template=registro-asistente.yml) *(30 seg, sin Git)* o edita [`asistentes.json`](./asistentes.json). | **`+10 XP`** |
| **2. Resuelve Retos Rotos** | Copia los archivos de `2.reto-roto/` a `aportes-comunidad/soluciones-retos/TU-USUARIO/semana-XX/` y corrígelos. | **`+10 XP` c/u** |
| **3. Bitácora Semanal** | Usa el [Formulario de Bitácora](https://github.com/edwinbermudez91/Fundamentos-Kubernetes/issues/new?template=bitacora-semanal.yml) o copia [`PLANTILLA-BITACORA.md`](./aportes-comunidad/soluciones-retos/PLANTILLA-BITACORA.md). | **`+10 XP`** |
| **4. Comparte Cheatsheets** | Sube alias o trucos en [`aportes-comunidad/cheatsheets/`](./aportes-comunidad/cheatsheets/). | **Comunidad** |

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

## 🚀 Cómo enviar tus cambios (Pull Request) en 6 pasos

```mermaid
flowchart LR
    A["1️⃣ Fork"] --> B["2️⃣ Clone"]
    B --> C["3️⃣ Rama y\ncopiar retos"]
    C --> D["4️⃣ Validar y\ncommit"]
    D --> E["5️⃣ Push"]
    E --> F["6️⃣ Abrir PR"]

    style A fill:#e1f5fe,stroke:#0288d1,stroke-width:2px,color:#000
    style B fill:#fff3e0,stroke:#f57c00,stroke-width:2px,color:#000
    style C fill:#e8f5e9,stroke:#388e3c,stroke-width:2px,color:#000
    style D fill:#fce4ec,stroke:#c2185b,stroke-width:2px,color:#000
    style E fill:#f3e5f5,stroke:#7b1fa2,stroke-width:2px,color:#000
    style F fill:#e0f2f1,stroke:#00796b,stroke-width:2px,color:#000

    linkStyle 0 stroke:#38BDF8,stroke-width:2.5px
    linkStyle 1 stroke:#10B981,stroke-width:2.5px
    linkStyle 2 stroke:#F59E0B,stroke-width:2.5px
    linkStyle 3 stroke:#F97316,stroke-width:2.5px
    linkStyle 4 stroke:#A855F7,stroke-width:2.5px
```

> [!IMPORTANT]
> **Regla de oro:** **NO** modifiques los archivos originales de `2.reto-roto/`, ni `ASISTENTES.md`, `README.md` o `asistentes.json` (el bot los actualiza automáticamente al hacer merge). Trabaja siempre dentro de **`aportes-comunidad/soluciones-retos/TU-USUARIO/`**.

### 1. Fork en GitHub *(solo la primera vez)*
Entra a [**edwinbermudez91/Fundamentos-Kubernetes**](https://github.com/edwinbermudez91/Fundamentos-Kubernetes) → **Fork** → **Create fork**.

### 2. Clona tu Fork *(solo la primera vez)*
```bash
git clone https://github.com/TU-USUARIO/Fundamentos-Kubernetes.git
cd Fundamentos-Kubernetes
```

### 3. Crea tu rama y copia los retos
```bash
git checkout main && git pull origin main
git checkout -b TU-USUARIO/semana-01
mkdir -p aportes-comunidad/soluciones-retos/TU-USUARIO/semana-01
cp semana-01-arquitectura/2.reto-roto/*.yaml aportes-comunidad/soluciones-retos/TU-USUARIO/semana-01/
```
*(Para las demás semanas, usa la [tabla de copia de `soluciones-retos/README.md`](./aportes-comunidad/soluciones-retos/README.md).)*

### 4. Valida y guarda tus cambios
```bash
# Valida sintaxis y reglas antes de subir
./scripts/verificar-reto.sh TU-USUARIO semana-01

# Revisa que solo cambiaste TU carpeta
git status

# Guarda tus cambios
git add aportes-comunidad/soluciones-retos/TU-USUARIO/
git commit -m "Solución retos semana 01 - TU-USUARIO"
```
*(Para el **Proyecto Final**, valida con `./proyecto-final/scripts/verificar-proyecto-final.sh TU-USUARIO`.)*

### 5. Sube tu rama a GitHub
```bash
git push origin TU-USUARIO/semana-01
```

### 6. Abre el Pull Request
Entra a `https://github.com/TU-USUARIO/Fundamentos-Kubernetes` → **Compare & pull request** → título `Solución retos semana 01 - @TU-USUARIO` → **Create pull request**.

Al hacer **Merge**, el bot valida tus retos y actualiza tus **+XP** en [`ASISTENTES.md`](./ASISTENTES.md).

---

## 📋 Referencia rápida: ramas y mensajes de commit

| Semana / Aporte | Rama | Mensaje de commit (ejemplo) |
| :--- | :--- | :--- |
| **Registro (`asistentes.json`)** | `TU-USUARIO/registro` | `"Registro asistente - TU-USUARIO"` |
| **Semana 00 (Docker)** | `TU-USUARIO/semana-00` | `"Solución retos semana 00 - TU-USUARIO"` |
| **Semana 01 (Pods)** | `TU-USUARIO/semana-01` | `"Solución retos semana 01 - TU-USUARIO"` |
| **Semana 02 (Deployments)** | `TU-USUARIO/semana-02` | `"Solución retos semana 02 - TU-USUARIO"` |
| **Semana 03 (Redes / Gateway)** | `TU-USUARIO/semana-03` | `"Solución retos semana 03 - TU-USUARIO"` |
| **Semana 04 (Config / Storage)** | `TU-USUARIO/semana-04` | `"Solución retos semana 04 - TU-USUARIO"` |
| **Semana 05 (Seguridad / RBAC)** | `TU-USUARIO/semana-05` | `"Solución retos semana 05 - TU-USUARIO"` |
| **Semana 06 (Helm)** | `TU-USUARIO/semana-06` | `"Solución retos semana 06 - TU-USUARIO"` |
| **Proyecto Final** | `TU-USUARIO/proyecto-final` | `"feat(proyecto-final): entrega KubeCafé Express"` |
| **Cheatsheet** | `TU-USUARIO/cheatsheet` | `"Agrega alias útiles de kubectl"` |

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

## ❓ Preguntas Frecuentes

<details>
<summary><img src="./recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>1. ¿Tengo que hacer Fork y Clone cada semana?</b></summary>
<br>

**No.** Solo una vez. Cada semana nueva haz **Sync fork** en GitHub, luego `git checkout main && git pull origin main` y crea tu nueva rama `TU-USUARIO/semana-XX`.

</details>

<details>
<summary><img src="./recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>2. ¿Cómo actualizo mi Fork con los nuevos ejercicios?</b></summary>
<br>

En tu Fork en GitHub pulsa **Sync fork → Update branch**, y en tu terminal corre `git checkout main && git pull origin main`. Guía detallada en [`recursos/como-sincronizar-tu-fork.md`](./recursos/como-sincronizar-tu-fork.md).

</details>

<details>
<summary><img src="./recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>3. ¿Qué pasa si cometo un error en un archivo?</b></summary>
<br>

¡Nada! **Este repositorio está hecho para aprender sin miedo.** Déjalo en el PR y pide pistas en los comentarios; los mentores te ayudarán.

</details>

---

<div align="center">

⬅️ [Volver al inicio](./README.md) · 🏆 [Entregar Retos](./aportes-comunidad/soluciones-retos/README.md) · 👥 [Ranking](./ASISTENTES.md) · 🎓 [Certificados](./certificados/README.md)

</div>
