# ![🧰 Recursos, Guías Técnicas y Simulador — KubeCafé](titulos/readme-recursos-gu-as-t-cnicas-y-simulador-kubeca-4ca94baa62.svg)

> 🏠 [Inicio](../README.md) · 🏆 [Entregar Retos](../aportes-comunidad/soluciones-retos/README.md) · 🎓 [Certificados](../certificados/README.md) · 👥 [Ranking](../ASISTENTES.md)

Centro de herramientas interactivas, guías técnicas, presentaciones en PDF y activos visuales del workshop **De Cero a Capitán en Kubernetes** (**Cloud Native Medellín**).

---

## 🎮 Herramientas Interactivas y Presentaciones

| Recurso | Descripción |
| :--- | :--- |
| [**🎛️ Panel Interactivo 360°**](./panel-interactivo-kubecafe.html) | Panel unificado con las 7 semanas (`S00`–`S06`) y pestaña del simulador ([GitHub Pages](https://edwinbermudez91.github.io/Fundamentos-Kubernetes/recursos/panel-interactivo-kubecafe.html)). |
| [**🎮 Simulador Interactivo KubeCafé**](./simulador-interactivo-kubernetes.html) | Visualiza paso a paso `Gateway API`, `Service`, `Pods` y *Self-Healing* ([GitHub Pages](https://edwinbermudez91.github.io/Fundamentos-Kubernetes/recursos/simulador-interactivo-kubernetes.html)). |
| [**🖼️ Generador de Tarjeta PNG**](./tarjeta-portafolio.html) | Tarjeta visual (`1200×630`) con tu rango, XP e insignias lista para LinkedIn y redes. |
| [**☕ De un Tinto a Kubernetes**](./de-un-tinto-a-kubernetes.md) | Analogía completa de KubeCafé con diagramas Mermaid conectando todas las semanas. |
| <img src="./insignias/botones/icon-pdf.svg" height="14" align="absmiddle" alt="PDF" /> [**Diapositivas en PDF (`diapositivas/`)**](./diapositivas/README.md) | Presentaciones oficiales descargables (`0.Fundamentos-Docker.pdf` → `6.KubeCafe-Helm-Charts-y-Despliegues-Parametrizados.pdf`). |
| [**🎓 Proyecto Final (`proyecto-final/`)**](../proyecto-final/README.md) | **KubeCafé Express**: Docker + Harbor + StatefulSet + NetworkPolicy + Helm + Argo CD + Observabilidad. |

---

## 🛠️ Guías Técnicas, Seguridad y Flujo de Trabajo

| Guía | Para qué te sirve |
| :--- | :--- |
| [**⌨️ Shell DX para Kubernetes**](./guia-shell-dx-kubernetes.md) | Terminal profesional con autocomplete, alias `k`, `kubectx`, `kubens`, `k9s`, `stern` y Starship. |
| [**📋 Cheat Sheet de `kubectl`**](./cheatsheet-kubectl.md) | Referencia rápida de inspección, diagnóstico (`describe`, `logs`, `events`) y redes. |
| [**🛡️ Seguridad con Trivy**](./guia-trivy-seguridad.md) | Escaneo de CVEs en imágenes Docker, `Dockerfile` y manifiestos antes de producción. |
| [**🏪 Registry con Harbor**](./guia-harbor-registry.md) | Operación de registro OCI privado con firma y escaneo integrado. |
| [**🤖 IA Local con Ollama**](./guia-ollama-ia-local.md) | LLMs locales en CPU con Docker y Kubernetes. |
| [**🔄 Sincronizar tu Fork**](./como-sincronizar-tu-fork.md) | Mantén tu copia al día cada semana sin conflictos de Git. |
| [**❓ Preguntas Frecuentes (`faq.md`)**](./faq.md) | Soluciones a dudas reales (inmutabilidad de Pods, `port-forward` vs `Service`, `Pending`, YAML). |
| [**☁️ GitHub Codespaces**](./codespaces.md) | Opción en la nube para practicar sin instalar nada local. |
| [**🏅 Portafolio y Badges**](./portafolio-y-badges.md) | Cómo funcionan los XP, rangos e insignias SVG para LinkedIn y GitHub. |
| [**🗺️ Matriz de Competencias**](./competencias.md) | Relación completa de objetivos y competencias evaluadas en las 7 semanas y Proyecto Final. |

### 🌐 Playgrounds y Laboratorios Externos

| Plataforma | Descripción |
| :--- | :--- |
| [**🧪 iximiuz Labs — Workshop Oficial**](https://labs.iximiuz.com/trainings/fundamentos-de-docker-y-kubernetes-2ae16ea8/) | Playground en navegador listo para practicar Docker y Kubernetes sin instalación. |
| [**🐳 KodeKloud Studio — Docker Labs**](https://kodekloud.com/studio/labs/docker) | Ejercicios guiados de **Docker** con terminal en la nube sin instalar nada. |
| [**☸️ KodeKloud Studio — Kubernetes Labs**](https://kodekloud.com/studio/labs/kubernetes) | Ejercicios guiados de **Kubernetes** con clúster y terminal en el navegador. |
| [**🐝 Isovalent Labs (Cilium)**](https://labs.isovalent.com/#/overview) | Laboratorios gratuitos de **Cilium**, eBPF, Gateway API, NetworkPolicies y Hubble. |
| [**🎯 Mock Exams CKNE (Isovalent)**](https://labs.isovalent.com/#/ckne) | Simulacros gratuitos para *Certified Kubernetes Network Engineer*. |

---

## 🎨 Activos Visuales y Metadatos

| Carpeta / Archivo | Contenido |
| :--- | :--- |
| [`diapositivas/`](./diapositivas/README.md) | Presentaciones PDF de las semanas `00` a `06` con navegación propia. |
| [`insignias/`](./insignias/) | Medallones hexagonales SVG de semanas/rangos y `botones/` (`pill-desplegar.svg`, `icon-pdf.svg`, `icon-youtube.svg`, `mision-*.svg`). |
| [`titulos/`](./titulos/) | Encabezados y banners SVG a ancho completo (`sec-*.svg`, `pf-mision-*.svg`, `readme-*.svg`) con fuente del sistema. |
| [`img/`](./img/) | Banners y gráficos para comunidad y redes (LinkedIn). |
| [`programa.json`](./programa.json) | Fuente oficial de datos del programa (versión, semanas y conteo de retos para CI). |
| [`COMPATIBILIDAD.md`](../COMPATIBILIDAD.md) | Matriz de versiones compatibles de Kubernetes, Kind, Cilium y Helm. |

> 💡 Los archivos `.html` permanecen en la raíz de `recursos/` para no romper enlaces públicos ya compartidos en GitHub Pages.

---

<div align="center">

🏠 [Inicio](../README.md) · 🏆 [Entregar Retos](../aportes-comunidad/soluciones-retos/README.md) · 🎓 [Certificados](../certificados/README.md) · 👥 [Ranking](../ASISTENTES.md)

</div>
