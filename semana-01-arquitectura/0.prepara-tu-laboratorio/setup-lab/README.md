# Mantenimiento de setup-lab.sh

Para usar el laboratorio basta con [setup-lab.sh](../setup-lab.sh). El menú y los comandos siguen funcionando aunque se copie el archivo fuera del repositorio.

## Modificar el código

Edita los archivos `.bash` de esta carpeta. El generador une los módulos en el orden definido por `MODULES` en [build.py](build.py). Comparten variables y funciones en una misma sesión de Bash. Algunos ejecutan instrucciones al cargarse, así que evita ejecutarlos por separado.

| Área | Módulos |
| --- | --- |
| Inicio y argumentos | `inicio`, `entorno`, `cli`, `ayuda` |
| Experiencia de terminal | `interfaz`, `menu`, `preferencias`, `perfiles` |
| Conexión y diagnóstico | `cluster`, `salud`, `informe` |
| Curso | `guias`, `semanas`, `limpieza` |
| Operaciones | `acciones`, `aprovisionamiento`, `componentes` |

Si agregas un módulo, registra su nombre sin extensión en `MODULES`. Desde la raíz del repositorio ejecuta los siguientes comandos con Python 3 y Bash.

```bash
lab=semana-01-arquitectura/0.prepara-tu-laboratorio
python3 "$lab/setup-lab/build.py"
python3 "$lab/setup-lab/build.py" --check
python3 scripts/ci/test_setup_lab.py
```

El generador valida la sintaxis antes de reemplazar el archivo ejecutable. Incluye en el mismo commit los módulos modificados y el script generado. La prueba de sincronización de CI falla si ambos difieren.
