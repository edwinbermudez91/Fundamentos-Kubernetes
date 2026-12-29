# 💥 Retos Rotos — Semana 01: Arquitectura y Pods

> 🧭 **Navegación:** ⬅️ [Ejemplos](../1.ejemplos/README.md) · ↩️ [Semana 01](../README.md) · 🏠 [Inicio](../../README.md) · [Siguiente: Semana 02 ➡️](../../semana-02-deployments/README.md)

En esta carpeta encontrarás los **4 manifiestos YAML con errores intencionales** de la Semana 01 (**+10 XP por reto resuelto**).

> [!IMPORTANT]
> **No modifiques los archivos originales.** Para copiar los cuatro retos, corregirlos, validarlos y enviar tu Pull Request, sigue la [guía paso a paso de entrega](../../aportes-comunidad/soluciones-retos/README.md). Su tabla indica la carpeta correcta para la semana 01.

En `kubectl logs NOMBRE_POD`, sustituye `NOMBRE_POD` por el nombre real del Pod.

| Reto | Archivo | Escenario a diagnosticar | Pista rápida |
| :---: | :--- | :--- | :--- |
| **01** | [`01-pod-con-errores.yaml`](./01-pod-con-errores.yaml) | Error al descargar la imagen (`ImagePullBackOff` / configuración del contenedor) | Revisa `image:` y `containerPort:` con `kubectl describe pod`. |
| **02** | [`02-pod-crashloop.yaml`](./02-pod-crashloop.yaml) | Pod reiniciándose continuamente (`CrashLoopBackOff`) | Ejecuta `kubectl logs NOMBRE_POD` y corrige `command:`. |
| **03** | [`03-pod-pendiente-infinito.yaml`](./03-pod-pendiente-infinito.yaml) | Pod atascado sin nodo disponible (`Pending`) | Ajusta `resources.requests` a la capacidad real de tu nodo. |
| **04** | [`04-pod-yaml-molesto.yaml`](./04-pod-yaml-molesto.yaml) | Errores de sintaxis / estructura YAML | Valida indentación, `apiVersion` y `kind` con `--dry-run=client`. |

---

<div align="center">

⬅️ [Ejemplos](../1.ejemplos/README.md) · ↩️ [Semana 01](../README.md) · 🏠 [Inicio](../../README.md) · [Siguiente: Semana 02 ➡️](../../semana-02-deployments/README.md)

</div>
