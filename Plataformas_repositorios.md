# Plataformas de repositorios y CI/CD

## Plataformas

Existen diferentes servicios para alojar repositorios Git. Algunos también incluyen herramientas para automatizar tareas de desarrollo y publicación.

| Plataforma | Herramienta CI/CD |
|---|---|
| GitHub | GitHub Actions |
| GitLab | GitLab CI/CD |
| Bitbucket | Bitbucket Pipelines |
| Azure DevOps | Azure Pipelines |
| Gitea / Forgejo | Actions y runners propios |

También existen herramientas externas como **Jenkins** y **CircleCI**, que se pueden conectar a repositorios de distintas plataformas.

## Compilación multiplataforma

Las herramientas CI/CD utilizan máquinas llamadas **runners**, donde se descarga el proyecto, se instalan dependencias, se ejecutan pruebas y se genera la aplicación.

| Sistema de destino | Entorno de compilación habitual |
|---|---|
| Windows | Runner Windows |
| Linux | Runner Linux |
| macOS | Runner macOS |
| Android | Windows, Linux o macOS con Android SDK |
| iOS | macOS con Xcode |

Cada sistema tiene sus propias herramientas y requisitos. Por ejemplo, iOS necesita macOS y Xcode, sin importar si el repositorio está en GitHub, GitLab o cualquier otra plataforma. Si el servicio no ofrece el entorno necesario, se puede conectar una máquina propia mediante un **self-hosted runner**.

## Proceso de CI/CD

El flujo de trabajo suele seguir esta secuencia:

1. Un evento inicia el proceso, como un `push` o un Pull Request.
2. Se descarga el código y se prepara el entorno.
3. Se instalan dependencias y se ejecutan pruebas.
4. Se compila la aplicación para el sistema seleccionado.
5. Se guardan los archivos generados como **Artifacts** o se publican mediante **Releases**.

Los ejecutables, APK e instaladores no necesitan guardarse dentro del repositorio. Se pueden distribuir después en servidores o tiendas, según el tipo de aplicación. Para publicar en algunas tiendas también se necesitan certificados, firma y credenciales.

## Diferencia entre los componentes

| Componente | Función |
|---|---|
| Repositorio | Almacena y administra el código fuente. |
| CI/CD | Define y automatiza el proceso de pruebas, compilación y publicación. |
| Runner | Máquina que ejecuta los comandos y genera la aplicación. |
| Artifact / Release | Lugar donde se guardan o publican los archivos generados. |

**En resumen:** GitHub Actions no es la única opción para automatizar compilaciones. GitLab, Bitbucket, Azure DevOps y otras herramientas ofrecen soluciones similares. Lo importante es contar con el runner y las herramientas adecuadas para cada plataforma de destino.
