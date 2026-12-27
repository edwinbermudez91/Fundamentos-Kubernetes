# ![🛠️ Prepara tu Laboratorio de Kubernetes — Semana 01](../../recursos/titulos/readme-prepara-tu-laboratorio-de-kubernetes-seman-012f0e1503.svg)

> 🧭 **Navegación:** ↩️ [Semana 01](../README.md) · 🏠 [Inicio](../../README.md) · [Siguiente: Ejemplos ➡️](../1.ejemplos/README.md)

![Versión](https://img.shields.io/badge/KubeCafé_Lab_Manager-v1.7.1-06B6D4?style=flat-square&logo=kubernetes&logoColor=white)
![CNI](https://img.shields.io/badge/CNI-Cilium_%7C_Calico_%7C_kindnet-F97316?style=flat-square)
![Plataformas](https://img.shields.io/badge/SO-macOS_%7C_Linux_%7C_WSL2-10B981?style=flat-square)

¡Bienvenido al punto de partida del curso! Aquí elegirás **cómo preparar tu clúster local de Kubernetes** en minutos, según tu equipo y tu forma favorita de aprender.

---

## 🗺️ ¿Cuál opción te conviene?

```mermaid
flowchart LR
    A["💻 ¿Puedes instalar<br/>Docker en tu equipo?"] -->|"No / poca RAM"| B["☁️ Cloud Playgrounds<br/>iximiuz · KodeKloud"]
    A -->|"Sí"| C{"⚙️ ¿Cómo prefieres<br/>preparar el clúster?"}
    C -->|"Rápido y guiado"| D["🚀 Opción 1<br/>setup-lab.sh v1.7.1"]
    C -->|"Paso a paso"| E["🛠️ Opción 2<br/>Guía Manual"]

    style A fill:#0F172A,stroke:#38BDF8,color:#F8FAFC
    style B fill:#0F172A,stroke:#A855F7,color:#F8FAFC
    style C fill:#0F172A,stroke:#F59E0B,color:#F8FAFC
    style D fill:#0F172A,stroke:#10B981,color:#F8FAFC
    style E fill:#0F172A,stroke:#F97316,color:#F8FAFC

    linkStyle 0 stroke:#A855F7,stroke-width:2.5px
    linkStyle 1 stroke:#38BDF8,stroke-width:2.5px
    linkStyle 2 stroke:#10B981,stroke-width:2.5px
    linkStyle 3 stroke:#F97316,stroke-width:2.5px
```

---

## 🎯 Comparativa rápida: las 2 opciones

| Característica | **🚀 Opción 1 · Automática** *(Recomendada)* | **🛠️ Opción 2 · Manual** |
| :--- | :--- | :--- |
| **Tiempo estimado** | **3 – 5 min** | 15 – 25 min |
| **Dificultad** | 🟢 Fácil (menú interactivo `0–16`) | 🟡 Media (comandos paso a paso) |
| **Ideal para…** | Empezar rápido, clases en vivo, cambiar entre **Cilium** y **Calico**, y gestionar extras (`Grafana`, `Argo CD`, `Harbor`, `Trivy`) | Instalar `docker`, `kubectl`, `kind` y `helm` desde cero y entender cada pieza |
| **Incluye** | Perfiles, selector de **últimas 3 versiones**, asistente por semanas (`00`–`06` y `final`), tablas de `status`/`doctor`/`access`, caché offline y preferencias (`config`) | Docker, `kubectl` (alias `k` + autocompletado), Kind, YAML multi-nodo/Cilium, kit CLI (`kubectx`, `kubens`, `k9s`, `stern`) y Headlamp |
| **Guía completa** | **[➡️ Abrir Guía Automática](./guia-setup-automatico.md)** | **[➡️ Abrir Guía Manual](./guia-instalacion-manual.md)** |

---

## ⚡ Inicio rápido en 1 comando (Opción 1)

```bash
curl -fsSL https://raw.githubusercontent.com/edwinbermudez91/Fundamentos-Kubernetes/main/semana-01-arquitectura/0.prepara-tu-laboratorio/setup-lab.sh -o /tmp/setup-lab.sh && bash /tmp/setup-lab.sh
```

> [!NOTE]
> **¿Aún no tienes Docker, `kind`, `kubectl` o `helm`?**  
> Instálalos primero siguiendo los **Pasos 0–2** de la **[🛠️ Guía Manual](./guia-instalacion-manual.md)** y después regresa a ejecutar `setup-lab.sh`.

---

## ☁️ Alternativa sin instalar nada en tu computador

> [!TIP]
> Si tu equipo tiene poca RAM/CPU o restricciones de sistema operativo, practica **100% gratis** desde tu navegador:
>
> | Plataforma | Qué puedes practicar | Enlace |
> | :--- | :--- | :--- |
> | **🧪 iximiuz Labs** | Playgrounds interactivos de Linux, Docker y Kubernetes | [labs.iximiuz.com](https://labs.iximiuz.com/) |
> | **🐳 KodeKloud · Docker** | Laboratorios guiados de Docker y contenedores | [KodeKloud Studio — Docker](https://kodekloud.com/studio/labs/docker) |
> | **☸️ KodeKloud · Kubernetes** | Laboratorios guiados de Kubernetes | [KodeKloud Studio — Kubernetes](https://kodekloud.com/studio/labs/kubernetes) |

---

> 🧭 **Navegación:** ↩️ [Semana 01](../README.md) · 🏠 [Inicio](../../README.md) · [🚀 Guía Automática](./guia-setup-automatico.md) · [🛠️ Guía Manual](./guia-instalacion-manual.md) · [Siguiente: Ejemplos ➡️](../1.ejemplos/README.md)
