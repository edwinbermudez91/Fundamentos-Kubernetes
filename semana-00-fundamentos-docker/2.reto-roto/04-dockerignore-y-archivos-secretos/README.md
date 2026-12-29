# ![🎯 Reto 4: La fuga de secretos y contexto pesado por falta de .dockerignore](../../../recursos/titulos/readme-reto-4-la-fuga-de-secretos-y-contexto-pesa-dae12c903a.svg)

> 🧭 **Navegación:** ⬅️ [Reto 03](../03-contenedor-como-root/README.md) · ↩️ [Semana 00](../../README.md) · 🏠 [Inicio](../../../README.md) · [Reto 05 ➡️](../05-puerto-y-host-desalineado/README.md)

* **Dificultad:** 🟢 Principiante / 🟡 Intermedio
* **Archivos:** [`Dockerfile`](./Dockerfile) y `.env` de ejemplo (ignorado por Git en las entregas).

---

## 🔍 El Escenario

Un desarrollador del equipo usó `COPY . .` en el `Dockerfile` pero olvidó crear el archivo `.dockerignore`. En su máquina local tenía un archivo `.env` con credenciales de base de datos y llaves de acceso de prueba.

Al publicar la imagen a un registro público de contenedores, ¡cualquiera con acceso a la imagen puede inspeccionar sus capas y robar las contraseñas!

### 💥 Síntoma

Primero sigue la [guía de entrega](../../../aportes-comunidad/soluciones-retos/README.md) para copiar los retos. Desde la raíz del repositorio, reemplaza `TU-USUARIO` por tu usuario de GitHub y define la ruta de **tu copia** en esta terminal:

```bash
RETO_04="aportes-comunidad/soluciones-retos/TU-USUARIO/semana-00/04-dockerignore-y-archivos-secretos"
```

La copia local incluye un `.env` de ejemplo. No uses credenciales reales ni fuerces su inclusión en Git.

1. Construye la imagen actual:
   ```bash
   docker build -t reto-leak:v1.0 "$RETO_04"
   ```
2. Inspecciona el interior del contenedor:
   ```bash
   docker run --rm reto-leak:v1.0 cat .env
   ```
   *Salida:* ¡Podrás ver todas las contraseñas en texto plano! 😱

---

## 🎯 Tu Misión

1. Crea el archivo `.dockerignore` en tu carpeta `$RETO_04` para excluir:
   * `.env`
   * `*.log`
   * `*.tmp`
   * `.git/`
   * `README.md`
2. Modifica el `Dockerfile` de tu copia para copiar de manera explícita solo el archivo `app.py` asignando la propiedad con `--chown=appuser:appgroup`.
3. Vuelve a construir la imagen:
   ```bash
   docker build -t reto-leak:v1.0 "$RETO_04"
   ```
4. Comprueba que el archivo ya no exista dentro de la imagen:
   ```bash
   docker run --rm reto-leak:v1.0 ls -la
   ```
   Y al probar `docker run --rm reto-leak:v1.0 cat .env`, Docker debe responder:
   `cat: can't open '.env': No such file or directory` ✅

---

<div align="center">

⬅️ [Reto 03](../03-contenedor-como-root/README.md) · ↩️ [Semana 00](../../README.md) · 🏠 [Inicio](../../../README.md) · [Reto 05 ➡️](../05-puerto-y-host-desalineado/README.md)

</div>
