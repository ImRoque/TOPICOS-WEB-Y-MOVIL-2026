# GitHub Actions

## ¿Qué es?
GitHub Actions es una herramienta integrada en GitHub que permite **automatizar tareas de un repositorio**. Por ejemplo: ejecutar pruebas, compilar una aplicación o desplegarla cuando ocurre un evento.

Su objetivo es facilitar CI/CD:
- **CI (Integración continua):** comprobar automáticamente que los cambios funcionan.
- **CD (Entrega o despliegue continuo):** preparar o publicar automáticamente una nueva versión.

## ¿Cómo funciona?
El flujo general es:

**Evento → Workflow → Job → Steps → Resultado**

- **Event:** situación que inicia la automatización, como un `push`, un `pull_request` o una ejecución manual.
- **Workflow:** archivo YAML que indica qué tareas se harán y cuándo.
- **Job:** grupo de tareas relacionadas. Puede ejecutarse en paralelo con otros Jobs.
- **Runner:** máquina que ejecuta el Job; puede usar Linux, Windows, macOS o un equipo propio.
- **Step:** cada instrucción dentro de un Job.
- **Action:** componente reutilizable que facilita una tarea, como descargar el código del repositorio.

## ¿Dónde se configura?
Los workflows se guardan en la raíz del repositorio, dentro de:

```text
.github/
  workflows/
    ci.yml
```

GitHub detecta los archivos `.yml` o `.yaml` de esa carpeta y puede ejecutarlos según los eventos configurados.

## YAML: elementos principales

| Elemento | ¿Qué hace? |
|---|---|
| `name` | Define el nombre del workflow. |
| `on` | Indica qué evento lo inicia. |
| `jobs` | Declara los trabajos que se ejecutarán. |
| `runs-on` | Selecciona la máquina o sistema operativo del runner. |
| `steps` | Define las instrucciones de cada Job. |
| `uses` | Ejecuta una Action ya creada. |
| `run` | Ejecuta un comando de terminal. |
| `with` | Pasa parámetros a una Action. |
| `env` | Define variables de entorno. |
| `secrets` | Permite utilizar credenciales protegidas. |
| `if` | Ejecuta un paso o Job solo si se cumple una condición. |
| `needs` | Hace que un Job espere a que otro termine correctamente. |
| `strategy.matrix` | Repite un Job con distintas versiones o configuraciones. |

Las expresiones `${{ ... }}` permiten consultar información de GitHub y utilizarla en condiciones o configuraciones.

## ¿Qué se puede automatizar?
- **CI:** instalar dependencias, ejecutar pruebas, analizar código y compilar.
- **CD:** desplegar aplicaciones en servidores o servicios Cloud.
- **Artifacts:** guardar archivos generados, como APK, ZIP o reportes.
- **Releases:** publicar versiones del proyecto y sus archivos.
- **Seguridad:** analizar código y dependencias en busca de vulnerabilidades.
- **Mantenimiento:** ejecutar tareas programadas y actualizar información.
- **Integraciones:** utilizar Docker, APIs, bases de datos y servicios de inteligencia artificial.

## Ideas importantes
- El código fuente y los workflows se guardan en Git.
- Los archivos generados se guardan como **Artifacts** o **Releases**; normalmente no se agregan al repositorio.
- Los runners hospedados son temporales: al terminar el Job, su entorno desaparece.
- Las credenciales deben guardarse en **Secrets**, nunca directamente en el YAML.
- GitHub Actions automatiza procesos, pero no sustituye un servidor que deba permanecer funcionando 24/7.

GitHub Actions permite definir **qué ejecutar, cuándo hacerlo y en qué orden**. Así, el repositorio puede probar, construir y distribuir software de forma automática y repetible.
