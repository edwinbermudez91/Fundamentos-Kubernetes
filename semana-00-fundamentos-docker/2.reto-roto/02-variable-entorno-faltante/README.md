# ![🎯 Reto 2: El contenedor que crashea por falta de variable de entorno (ENV)](../../../recursos/titulos/readme-reto-2-el-contenedor-que-crashea-por-falta-9c594b133a.svg)

> 🧭 **Navegación:** ⬅️ [Reto 01](../01-dockerfile-roto/README.md) · ↩️ [Semana 00](../../README.md) · 🏠 [Inicio](../../../README.md) · [Reto 03 ➡️](../03-contenedor-como-root/README.md)

* **Dificultad:** 🟢 Principiante
* **Archivos:** [`Dockerfile`](./Dockerfile) y [`app.py`](./app.py)

---

## 🔍 El Escenario

Un compañero creó un microservicio que requiere una variable de entorno obligatoria llamada `APP_SECRET_TOKEN` para conectarse a un servicio central y autenticar peticiones.

Primero sigue la [guía de entrega](../../../aportes-comunidad/soluciones-retos/README.md) para copiar los retos. Desde la raíz del repositorio, reemplaza `TU-USUARIO` por tu usuario de GitHub y define la ruta de **tu copia** en esta terminal:

```bash
RETO_02="aportes-comunidad/soluciones-retos/TU-USUARIO/semana-00/02-variable-entorno-faltante"
```

Comprueba con `docker ps -a` que el nombre `mi-api-02` esté libre y que el puerto 8080 no esté en uso. Si no lo están, elige otro nombre o puerto y sustitúyelos en los comandos; no elimines contenedores ajenos.

Construyes la imagen exitosamente:
```bash
docker build -t reto-docker-02 "$RETO_02"
```

La ejecutas en segundo plano con:
```bash
docker run -d -p 8080:8080 --name mi-api-02 reto-docker-02
```

Pero al revisar con `docker ps`, **el contenedor no aparece en la lista de activos**.

---

## 🕵️‍♂️ Herramientas de Investigación

1. Revisa los contenedores detenidos:
   ```bash
   docker ps -a
   ```
   Verás que `mi-api-02` terminó con código de salida `Exited (1)`.
2. Lee los logs del contenedor para saber qué falló:
   ```bash
   docker logs mi-api-02
   ```
   *Salida:*  
   `💥 ERROR FATAL: La variable de entorno obligatoria 'APP_SECRET_TOKEN' no fue proporcionada.`

---

## 💡 ¿Por qué ocurre esto?

En Docker, una aplicación empaquetada dentro de una imagen no hereda automáticamente las variables de entorno de tu máquina local. Para que una variable exista dentro del contenedor, debe ser:
1. Definida como valor por defecto dentro del `Dockerfile` usando la instrucción `ENV`.
2. O inyectada en tiempo de ejecución mediante la bandera `-e` de `docker run`.

---

## 🎯 Tu Misión (Tienes 2 formas de resolverlo)

Después de leer los logs, elimina el contenedor detenido de esta práctica antes de volver a usar su nombre:

```bash
docker rm mi-api-02
```

* **Solución 1 (Desde el Dockerfile):**  
  Abre el `Dockerfile` de tu copia y agrega una variable de ejemplo por defecto (nunca un secreto real):
  ```dockerfile
  ENV APP_SECRET_TOKEN="token-local-dev-12345"
  ```
  Vuelve a construir y ejecutar:
  ```bash
  docker build -t reto-docker-02 "$RETO_02"
  docker run -d -p 8080:8080 --name mi-api-02 reto-docker-02
  ```

* **Solución 2 (En tiempo de ejecución con `docker run -e`):**  
  Pasa la variable directamente al arrancar el contenedor sin tocar el `Dockerfile`:
  ```bash
  docker run -d -p 8080:8080 -e APP_SECRET_TOKEN="mi-token-dinamico" --name mi-api-02 reto-docker-02
  ```
  Para que el evaluador reconozca esta alternativa, agrega al `README.md` de **tu copia**, bajo el encabezado «Tu solución» al final, una explicación propia que incluya el comando usado con `-e APP_SECRET_TOKEN=...`. Una copia idéntica del enunciado no cuenta. Si ya ejecutaste la solución 1, detén y elimina su contenedor antes de probar esta opción.

### Validación
Verifica con `curl http://localhost:8080` o abre en tu navegador. Recibirás un JSON confirmando:
```json
{
  "estado": "activo",
  "mensaje": "🎉 ¡Excelente! La variable de entorno fue configurada correctamente.",
  "token_configurado": "...",
  "puerto": 8080
}
```

Al terminar, limpia el contenedor:
```bash
docker rm -f mi-api-02
```

---

<div align="center">

⬅️ [Reto 01](../01-dockerfile-roto/README.md) · ↩️ [Semana 00](../../README.md) · 🏠 [Inicio](../../../README.md) · [Reto 03 ➡️](../03-contenedor-como-root/README.md)

</div>

## Tu solución

Escribe aquí tu explicación y, si usaste la solución 2, el comando que ejecutaste.
