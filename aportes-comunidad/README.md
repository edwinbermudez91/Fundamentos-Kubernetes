# ![🤝 Aportes de la Comunidad — Cloud Native Medellín](../recursos/titulos/readme-aportes-de-la-comunidad-cloud-native-medel-c0a3304999.svg)

> 🏠 [Inicio](../README.md) · 🏆 [Entregar Retos (`soluciones-retos/`)](./soluciones-retos/README.md) · 👥 [Ranking (`ASISTENTES.md`)](../ASISTENTES.md) · 🎓 [Certificados](../certificados/README.md)

Este espacio reúne las entregas, bitácoras y aportes de quienes completan **De Cero a Capitán en Kubernetes**.

---

## 📂 ¿Qué encuentras aquí?

| Recurso | Para qué sirve |
| :--- | :--- |
| [**🏆 Soluciones y Portafolios (`./soluciones-retos/`)**](./soluciones-retos/README.md) | Entregar tus retos rotos y ver tu portafolio SVG generado por el bot. |
| [**📔 Formulario de Bitácora Semanal (`+10 XP`)**](https://github.com/edwinbermudez91/Fundamentos-Kubernetes/issues/new?template=bitacora-semanal.yml) | Registrar qué aprendiste en 1 minuto desde el navegador (sin usar Git). |
| [**🎖️ Insignias y Portafolio**](../recursos/portafolio-y-badges.md) | Cómo lucir tus insignias en GitHub, LinkedIn y redes. |
| [**🔄 Sincronizar tu Fork**](../recursos/como-sincronizar-tu-fork.md) | Mantener tu copia al día cada semana sin conflictos. |
| [**⚡ Guía Shell DX**](../recursos/guia-shell-dx-kubernetes.md) | Autocompletado, Starship, `fzf`, `krew` y alias para `kubectl`. |
| [**🧰 Cheatsheets (`./cheatsheets/`)**](./cheatsheets/) | Atajos y apuntes compartidos por la comunidad. |

---

## 🧭 Manual Paso a Paso: Cómo entregar tus retos

```mermaid
flowchart LR
    A["1️⃣ Fork y Clone"] --> B["2️⃣ Sync y Rama"]
    B --> C["3️⃣ Copiar retos\na TU carpeta"]
    C --> D["4️⃣ Resolver,\nprobar y validar"]
    D --> E["5️⃣ Push a GitHub"]
    E --> F["6️⃣ Abrir PR\n(+XP automático)"]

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
> **Regla de oro:** **NO** edites los archivos originales de `semana-XX-.../2.reto-roto/`, ni `ASISTENTES.md`, `README.md` o `asistentes.json`. Trabaja **únicamente** dentro de `aportes-comunidad/soluciones-retos/TU-USUARIO/`.

---

### Paso 1 · Haz tu Fork y clónalo *(solo la primera vez)*

1. Entra a [**edwinbermudez91/Fundamentos-Kubernetes**](https://github.com/edwinbermudez91/Fundamentos-Kubernetes) → **Fork** → **Create fork**.
2. En tu terminal (reemplaza `TU-USUARIO` por tu usuario real de GitHub, sin `@`):
   ```bash
   git clone https://github.com/TU-USUARIO/Fundamentos-Kubernetes.git
   cd Fundamentos-Kubernetes
   ```

---

### Paso 2 · Actualiza tu Fork y crea tu rama semanal

1. En GitHub, entra a tu Fork (`https://github.com/TU-USUARIO/Fundamentos-Kubernetes`) y pulsa **Sync fork** → **Update branch**.
2. En tu terminal:
   ```bash
   git checkout main
   git pull origin main
   git checkout -b TU-USUARIO/semana-01
   ```

---

### Paso 3 · Copia los retos a tu carpeta (`00` a `06` + Proyecto Final)

El bot busca tus soluciones en **`aportes-comunidad/soluciones-retos/TU-USUARIO/semana-XX/`**. Conserva siempre los **nombres originales** de los archivos:

| Semana | Comando para copiar los retos | Retos |
| :-: | :--- | :-: |
| **00** | `mkdir -p aportes-comunidad/soluciones-retos/TU-USUARIO/semana-00 && cp -r semana-00-fundamentos-docker/2.reto-roto/0* aportes-comunidad/soluciones-retos/TU-USUARIO/semana-00/` | [5 retos](../semana-00-fundamentos-docker/2.reto-roto/README.md) |
| **01** | `mkdir -p aportes-comunidad/soluciones-retos/TU-USUARIO/semana-01 && cp semana-01-arquitectura/2.reto-roto/*.yaml aportes-comunidad/soluciones-retos/TU-USUARIO/semana-01/` | [4 retos](../semana-01-arquitectura/2.reto-roto/README.md) |
| **02** | `mkdir -p aportes-comunidad/soluciones-retos/TU-USUARIO/semana-02 && cp semana-02-deployments/2.reto-roto/*.yaml aportes-comunidad/soluciones-retos/TU-USUARIO/semana-02/` | [4 retos](../semana-02-deployments/2.reto-roto/README.md) |
| **03** | `mkdir -p aportes-comunidad/soluciones-retos/TU-USUARIO/semana-03 && cp semana-03-services-gateway/2.reto-roto/*.yaml aportes-comunidad/soluciones-retos/TU-USUARIO/semana-03/` | [4 retos](../semana-03-services-gateway/2.reto-roto/README.md) |
| **04** | `mkdir -p aportes-comunidad/soluciones-retos/TU-USUARIO/semana-04 && cp semana-04-configuracion-almacenamiento/2.reto-roto/*.yaml aportes-comunidad/soluciones-retos/TU-USUARIO/semana-04/` | [5 retos](../semana-04-configuracion-almacenamiento/2.reto-roto/README.md) |
| **05** | `mkdir -p aportes-comunidad/soluciones-retos/TU-USUARIO/semana-05 && cp semana-05-operacion-seguridad/2.reto-roto/*.yaml aportes-comunidad/soluciones-retos/TU-USUARIO/semana-05/` | [4 retos](../semana-05-operacion-seguridad/2.reto-roto/README.md) |
| **06** | `mkdir -p aportes-comunidad/soluciones-retos/TU-USUARIO/semana-06 && cp -r semana-06-helm/2.reto-roto/0* aportes-comunidad/soluciones-retos/TU-USUARIO/semana-06/` | [6 retos](../semana-06-helm/2.reto-roto/README.md) |
| **Final** | `./proyecto-final/scripts/preparar-mi-sucursal.sh TU-USUARIO` | [Guía PF](../proyecto-final/README.md) |

---

### Paso 4 · Resuelve y prueba cada reto

1. Lee las pistas comentadas (`#`) al inicio del archivo y el `README.md` de la carpeta de retos.
2. Ejecútalo desde **tu carpeta** (`docker run` o `kubectl apply -f ...`).
3. Diagnostica la causa raíz:

| ¿Qué quieres ver? | Docker (Semana 00) | Kubernetes (Semanas 01+) |
| :--- | :--- | :--- |
| **Estado general** | `docker ps -a` | `kubectl get pods` |
| **Por qué no arranca / no agenda** | `docker inspect <contenedor>` | `kubectl describe pod <nombre-pod>` |
| **Por qué se cae por dentro** | `docker logs <contenedor>` | `kubectl logs <nombre-pod>` |
| **Cómo escribir un campo YAML** | `docker run --help` | `kubectl explain pod.spec.containers` |

4. Corrige el archivo en **tu carpeta**, agrega un comentario `#` explicando qué arreglaste y vuelve a probarlo hasta que quede saludable (`Up` / `Running`).

---

### Paso 5 · Valida, guarda y sube a GitHub

```bash
# 1. Valida tu entrega en local (reemplaza TU-USUARIO y semana-01)
./scripts/verificar-reto.sh TU-USUARIO semana-01

# 2. Confirma que solo cambiaste TU carpeta
git status

# 3. Guarda y sube tu rama
git add aportes-comunidad/soluciones-retos/TU-USUARIO/
git commit -m "Solución retos semana 01 - TU-USUARIO"
git push origin TU-USUARIO/semana-01
```

---

### Paso 6 · Abre tu Pull Request en GitHub 🏆

1. Entra a `https://github.com/TU-USUARIO/Fundamentos-Kubernetes`.
2. Haz clic en **Compare & pull request**.
3. Título sugerido: `Solución retos semana 01 - @TU-USUARIO`.
4. Pulsa **Create pull request**.

Al aprobarse (*Merge*), el bot validará tus retos, publicará la tabla de resultados y actualizará tus puntos (**+XP**) y rango en [`ASISTENTES.md`](../ASISTENTES.md).

---

## ❓ Preguntas Frecuentes

<details>
<summary><img src="../recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>1. ¿Puedo subir mis archivos desde el navegador sin usar Git?</b></summary>
<br>

¡Sí! Entra a tu Fork → **Sync fork** → navega a `aportes-comunidad/soluciones-retos/` → **Add file → Create new file** → escribe `TU-USUARIO/semana-01/01-pod-con-errores.yaml` → pega tu solución → **Commit changes** creando una rama nueva y abre el PR.

</details>

<details>
<summary><img src="../recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>2. El comando <code>kubectl apply</code> no deja cambiar un campo de un Pod existente. ¿Qué hago?</b></summary>
<br>

Borra el Pod anterior y vuelve a aplicarlo, o recréalo en un solo comando:

```bash
kubectl replace --force -f aportes-comunidad/soluciones-retos/TU-USUARIO/semana-01/<tu-archivo>.yaml
```

</details>

<details>
<summary><img src="../recursos/insignias/botones/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>3. ¿Puedo enviar mi PR aunque solo haya resuelto algunos retos?</b></summary>
<br>

¡Sí! Cada reto válido suma **`+10 XP`** individual en [`ASISTENTES.md`](../ASISTENTES.md). Puedes preguntar por pistas en los comentarios del PR para terminar los demás.

</details>

---

<div align="center">

🏠 [Inicio](../README.md) · 🏆 [Entregar Retos](./soluciones-retos/README.md) · 👥 [Ranking](../ASISTENTES.md) · 🎓 [Certificados](../certificados/README.md)

</div>
