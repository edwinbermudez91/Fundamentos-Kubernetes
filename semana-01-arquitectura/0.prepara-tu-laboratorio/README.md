# ![🛠️ Prepara tu Laboratorio de Kubernetes — Semana 01](../../recursos/titulos/readme-prepara-tu-laboratorio-de-kubernetes-seman-012f0e1503.svg)

> 🧭 **Navegación:** ↩️ [Semana 01](../README.md) · 🏠 [Inicio](../../README.md) · [Siguiente: Ejemplos ➡️](../1.ejemplos/README.md)

![Versión](https://img.shields.io/badge/KubeCafé_Lab_Manager-v1.7.1-06B6D4?style=flat-square&logo=kubernetes&logoColor=white)
![CNI](https://img.shields.io/badge/CNI-Cilium_%7C_Calico_%7C_kindnet-F97316?style=flat-square)
![Plataformas](https://img.shields.io/badge/SO-macOS_%7C_Linux_%7C_WSL2-10B981?style=flat-square)

> **Versión vigente:** el curso se refiere a la serie **1.7**; la versión exacta publicada de KubeCafé Lab Manager es **1.7.1**. Puedes verla en el encabezado al ejecutar `bash setup-lab.sh --help` o abrir el menú interactivo.

Para empezar, elige cómo preparar tu clúster local. Si ya tienes un laboratorio, puedes añadir productos sin recrearlo siempre que sean compatibles con su red.

| Quiero… | Por dónde empezar |
| --- | --- |
| Seguir una clase grabada con la v1.2 | Entra a `semana-01-arquitectura/0.prepara-tu-laboratorio` y abre el [menú clásico](./guia-setup-automatico.md#-2-cómo-ejecutarlo) con `bash setup-lab.sh menu-v1.2`. |
| Elegir entre Cilium, Calico y Kindnet | Compara [redes y balanceadores](./guia-setup-automatico.md#opciones-de-cni---cni). |
| Probar una IP externa y bloquear tráfico entre Pods | Sigue la [práctica de Calico y MetalLB](./guia-setup-automatico.md#prueba-de-red-con-calico-y-metallb). |
| Añadir herramientas al clúster | Elige entre [seis stacks con diez productos opcionales](./guia-setup-automatico.md#productos-opcionales-de-la-v17). |
| Contribuir al script | Consulta las [pruebas de integración en Kind](./setup-lab/README.md#integración-en-kind). |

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
| **Dificultad** | 🟢 Fácil (menú interactivo `0–19`) | 🟡 Media (comandos paso a paso) |
| **Ideal para…** | Empezar rápido, clases en vivo, cambiar entre **Cilium** y **Calico**, y gestionar extras (`Grafana`, `Argo CD`, `Harbor`, `Trivy`) | Instalar `docker`, `kubectl`, `kind` y `helm` desde cero y entender cada pieza |
| **Incluye** | Perfiles, selector de **últimas 3 versiones**, asistente por semanas (`00`–`06` y `final`), tablas de `status`/`doctor`/`access`, caché offline y preferencias (`config`) | Docker, `kubectl` (alias `k` + autocompletado), Kind, YAML multi-nodo/Cilium, kit CLI (`kubectx`, `kubens`, `k9s`, `stern`) y Headlamp |
| **Guía completa** | **[➡️ Abrir Guía Automática](./guia-setup-automatico.md)** | **[➡️ Abrir Guía Manual](./guia-instalacion-manual.md)** |

---

## ⚡ Inicio rápido en 1 comando (Opción 1)

**Si clonaste el repositorio** *(ubícate primero en la carpeta del laboratorio)*:
```bash
cd semana-01-arquitectura/0.prepara-tu-laboratorio
bash setup-lab.sh
```

**Sin clonar el repositorio** *(descarga y ejecuta en `/tmp`)*:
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
