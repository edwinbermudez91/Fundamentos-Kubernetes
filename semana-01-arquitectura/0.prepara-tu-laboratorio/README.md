# ![🛠️ Prepara tu Laboratorio de Kubernetes — Semana 01](../../recursos/titulos/readme-prepara-tu-laboratorio-de-kubernetes-seman-012f0e1503.svg)

> 🧭 **Navegación:** ↩️ [Semana 01](../README.md) · 🏠 [Inicio](../../README.md) · [Siguiente: Ejemplos ➡️](../1.ejemplos/README.md)

¡Bienvenido a la guía de alistamiento de tu entorno local! Elige **una de las dos opciones** para dejar listo tu clúster de Kubernetes:

---

## 🎯 Elige cómo preparar tu laboratorio

| Opción | ¿Para quién es? | Qué incluye | Guía |
| :--- | :--- | :--- | :--- |
| **🚀 Opción 1 · Automática** *(Recomendada)* | Quieres tener todo listo en **minutos** con un menú interactivo | **`setup-lab.sh` v1.6**: Kind, CNI (**Cilium** o **Calico**), Gateway API, LoadBalancer automático, `metrics-server`, **Headlamp (`cluster-admin`)**, asistente por semanas (`00`–`06` y `final`), extras (`Prometheus`, `Grafana`, `Argo CD`, `Harbor`, `Trivy`), caché offline y preferencias (`config`) | **[➡️ Abrir Guía Automática](./guia-setup-automatico.md)** |
| **🛠️ Opción 2 · Manual** | Prefieres instalar cada herramienta **paso a paso** o aún no tienes Docker/kubectl/Kind/Helm | Docker, `kubectl` (alias `k` + autocompletado), Kind, YAML multi-nodo/Cilium, kit CLI (`kubectx`, `kubens`, `k9s`, `stern`) y Headlamp | **[➡️ Abrir Guía Manual](./guia-instalacion-manual.md)** |

---

## ⚡ Inicio rápido (Opción 1 — 1 comando)

```bash
curl -fsSL https://raw.githubusercontent.com/edwinbermudez91/Fundamentos-Kubernetes/main/semana-01-arquitectura/0.prepara-tu-laboratorio/setup-lab.sh -o /tmp/setup-lab.sh && bash /tmp/setup-lab.sh
```

> ¿Prefieres clonar el repo primero o conocer cada opción del menú (`0–16`)? Ve a la **[Guía Automática completa](./guia-setup-automatico.md)**.

---

> [!TIP]
> **☁️ ¿No puedes instalar Docker o Kind en tu computador?**  
> Si tu equipo tiene recursos limitados de RAM/CPU o restricciones en tu sistema operativo, practica gratis desde el navegador con terminales interactivas en la nube:
> * 🧪 **iximiuz Labs (Playgrounds de Linux, Docker y K8s):** [labs.iximiuz.com](https://labs.iximiuz.com/)
> * 🐳 **Laboratorios de Docker:** [KodeKloud Studio — Docker Labs](https://kodekloud.com/studio/labs/docker)
> * ☸️ **Laboratorios de Kubernetes:** [KodeKloud Studio — Kubernetes Labs](https://kodekloud.com/studio/labs/kubernetes)

---

> 🧭 **Navegación:** ↩️ [Semana 01](../README.md) · 🏠 [Inicio](../../README.md) · [🚀 Guía Automática](./guia-setup-automatico.md) · [🛠️ Guía Manual](./guia-instalacion-manual.md) · [Siguiente: Ejemplos ➡️](../1.ejemplos/README.md)
