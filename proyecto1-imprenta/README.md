# PapePrint

**Proyecto de imprenta rápida — Proyectos 1 y 2**

PapePrint es una aplicación para administrar trabajos de una imprenta. Permite consultar productos, registrar pedidos y recomendar en qué cola imprimir cada trabajo. También incluye un asistente para responder preguntas de los compradores.

## ¿Cómo funciona?

La imprenta tiene cuatro colas:

| Cola | Máquina | Para qué se utiliza |
|---|---|---|
| Express | Digital 1 | Trabajos pequeños y urgentes. |
| Normal | Digital 2 | Trabajos del día, en orden de llegada. |
| Programada | Offset | Trabajos que se pueden organizar para otro turno. |
| Gran formato | Plotter | Póster, lona y vinil. |

El empleado captura los datos del trabajo y el recomendador propone una cola. Después, las reglas revisan si se puede realizar. Si ninguna cola cumple las condiciones, el trabajo aparece como **no viable** y no se puede registrar.

## Proyecto 1: recomendador y pedidos

La aplicación permite consultar el catálogo, ver los últimos pedidos, registrar un trabajo y consultar su folio.

El recomendador utiliza un árbol de decisión entrenado con 10,000 trabajos de ejemplo creados para el proyecto. Obtuvo **91.8% de acierto** con los datos de prueba. Este resultado corresponde a datos simulados, por lo que no garantiza el mismo resultado en una imprenta real.

Las reglas principales son:

- **Gran formato:** acepta póster, lona o vinil y revisa que el plotter tenga tiempo suficiente.
- **Express:** acepta hasta 500 impresiones y se desactiva cuando el taller llega al 85% de carga.
- **Normal:** revisa que la Digital 2 pueda terminar el trabajo antes de la entrega.
- **Programada:** requiere al menos 24 horas y revisa que la Offset tenga tiempo para realizarlo.
- **No viable:** si ninguna cola cumple, se rechaza el registro y se muestran los motivos.

El resultado también muestra qué cola sugirió el modelo, si las reglas cambiaron la recomendación y por qué.

### Caso en el que las reglas corrigen al modelo

Trabajo: **300 copias de 2 páginas**, carta, bond de 90 g, a color, a una cara, sin acabado, para entregar en **2 horas** y con el taller al 50%.

| Cola | Probabilidad del modelo | ¿Pasa las reglas? |
|---|---|---|
| Express | 57.8% | No: acepta hasta 500 impresiones y el trabajo tiene 600. |
| Normal | 40.4% | Sí |
| Programada | 1.8% | No: necesita al menos 24 horas. |
| Gran formato | 0.0% | No: es solo para póster, lona o vinil. |

El modelo sugiere **Express**, pero son 300 × 2 = **600 impresiones** y express acepta máximo 500. Las reglas la descartan y toman la siguiente del ranking, **Normal**, que sí alcanza a entregar a tiempo. La app marca el resultado como **Corregido por las reglas** y muestra el motivo. Se puede ver en las capturas de la recomendación y del detalle del pedido.

## Proyecto 2: asistente

El asistente funciona desde un chat dentro de la misma aplicación. Puede buscar productos, consultar pedidos por folio, explicar por qué un pedido quedó en cierta cola y responder preguntas sobre la imprenta.

Identifica qué necesita el comprador y consulta el catálogo, los pedidos o información guardada en documentos de la imprenta. **No utiliza un chatbot comercial ni decide la cola de impresión**; esa decisión sigue siendo responsabilidad del recomendador del Proyecto 1.

El modelo del asistente obtuvo **80% de acierto** en sus datos de prueba.

## Cómo está organizado el código

Se usaron algunos patrones para separar tareas y evitar repetir código. Los más importantes son:

| Patrón | Dónde se usa | Para qué sirve |
|---|---|---|
| **Front Controller y Page Controller** | `urls.py` y `views.py` de Django | Reciben las peticiones y las envían a la función que corresponde. |
| **Strategy** | `imprenta/colas.py` y `asistente/asistente.py` | Permite tener diferentes formas de trabajar, como las colas de impresión y las respuestas del asistente. |
| **Factory** | `crear_cola()` en `imprenta/colas.py` | Crea la cola que corresponde según el nombre recibido. |
| **Template Method** | `ColaImpresion.planear()` | Comparte los pasos para armar el plan y deja que cada cola indique lo que cambia. |
| **Facade** | `obtener_recomendador().sugerir()` | Reúne el modelo y las reglas detrás de una sola llamada. |
| **Active Record** | `imprenta/models.py` | Permite consultar y guardar productos y pedidos usando los modelos de Django. |
| **Repository** | `lib/api.dart` y `asistente/repositorio.py` | Centraliza las llamadas al servidor y las consultas que necesita el asistente. |
| **Adapter** | `lib/modelos.dart` y `asistente/adaptador.py` | Convierte el JSON y los resultados del modelo al formato que usa cada parte del sistema. |
| **Observer** | `pedidosCambiaron` en `lib/api.dart` | Avisa a las pantallas cuando se registra un pedido para que actualicen sus listas. |
| **Composición de widgets** | `lib/pantallas/comunes.dart` | Permite reutilizar partes de la interfaz en varias pantallas. |

Las reglas del taller están separadas del modelo para poder cambiar sus límites sin volver a entrenarlo. No es un patrón como los anteriores, sino una forma de mantener cada tarea en su propio lugar.

### Qué va en el servidor y qué va en la app

Los modelos entrenados (`modelo_colas.joblib` y `modelo_asistente.joblib`) **viven en el servidor de Django, no en Flutter**. La app solo envía los datos o el mensaje y muestra el JSON que recibe. Así se puede volver a entrenar un modelo sin instalar otra vez la app.

| | Cliente (Flutter) | Servidor (Django) |
|---|---|---|
| **Recomendador** | Captura el trabajo y muestra la cola, la confianza, las reglas y el ranking. | Carga `modelo_colas.joblib`, aplica las reglas y guarda el pedido. |
| **Asistente** | Muestra el chat y las sugerencias, y recuerda el último folio. | Carga `modelo_asistente.joblib`, identifica la intención y consulta los datos. |
| **Red y errores** | Muestra «Escribiendo…», avisa si no hay conexión y permite reintentar. | Valida lo que llega y responde con un mensaje de error. |

El recomendador **decide la cola** de un trabajo. El asistente solo **orienta y consulta**: si le preguntan en qué cola va un trabajo nuevo, manda al usuario a **Nuevo trabajo**.

## La aplicación

La app está hecha con Flutter y se puede usar desde navegador o celular. Sus secciones principales son el catálogo, los pedidos, el formulario para registrar trabajos y el chat.

## Capturas

### Panel
![Panel](capturas/01_panel.png)

### Búsqueda en el catálogo
![Búsqueda en el catálogo](capturas/02_catalogo.png)

### Detalle de un producto
![Detalle de un producto](capturas/03_detalle_product.png)

### Formulario de nuevo trabajo
![Formulario de nuevo trabajo](capturas/04_formulario.png)

### Recomendación corregida por las reglas
![Recomendación corregida por las reglas](capturas/05_recomendacion.png)

### Pedido registrado con folio
![Pedido registrado con folio](capturas/06_folio.png)

### Búsqueda de pedidos
![Búsqueda de pedidos](capturas/07_busqueda_pedidos.png)

### Detalle del pedido
![Detalle del pedido](capturas/08_detalle_pedido.png)

### Consulta por folio en JSON
![Consulta por folio en JSON](capturas/09_json_folio.png)

### Pedido en el administrador de Django
![Pedido en el administrador de Django](capturas/10_admin_pedido.png)

### Error de conexión
![Error de conexión](capturas/11_error_red.png)

### Vista en celular
![Vista en celular](capturas/12_movil.png)

### Chat: saludo
![Chat: saludo](capturas/13_chat_saludo.png)

### Chat: consulta con folio
![Chat: consulta con folio](capturas/14_chat_folio.png)

### Chat: preguntas de la imprenta
![Chat: preguntas de la imprenta](capturas/15_chat_dominio.png)

### Chat: envío al recomendador
![Chat: envío al recomendador](capturas/16_chat_recomendador.png)

### Chat: pregunta fuera de dominio
![Chat: pregunta fuera de dominio](capturas/17_chat_fuera_dominio.png)

## Tecnologías

- **Flutter:** aplicación web y móvil.
- **Django y Python:** servidor y lógica del sistema.
- **SQLite:** guarda productos, pedidos y consultas al asistente.
- **Scikit-learn:** entrenamiento de los modelos.

## Instalación y ejecución

Se necesita Python 3.12 o más reciente y Flutter en su canal estable.

### 1. Iniciar el backend

En una terminal:

```powershell
cd proyecto1-imprenta\backend
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
python manage.py migrate
python manage.py loaddata catalogo
python manage.py runserver
```

El servidor queda en `http://127.0.0.1:8000`.

### 2. Iniciar Flutter

En otra terminal:

```powershell
cd proyecto1-imprenta\imprenta_app
flutter pub get
flutter run -d chrome
```

Primero debe estar iniciado Django y después se ejecuta Flutter.

## Comandos útiles

**Ejecutar las pruebas:**

```powershell
cd proyecto1-imprenta\backend
python manage.py test
```

**Volver a entrenar el recomendador:**

```powershell
cd proyecto1-imprenta\backend\entrenamiento
python generar_dataset.py
python entrenar_arbol.py
copy modelo_colas.joblib ..\imprenta\modelo\
```

**Volver a entrenar el asistente:**

```powershell
cd proyecto1-imprenta\backend\asistente\entrenamiento
python entrenar_asistente.py
```

Después de entrenar el asistente, reinicia Django para que cargue el modelo nuevo.

## Archivos principales

| Archivo o carpeta | Para qué sirve |
|---|---|
| `backend/imprenta/` | Recomendador, reglas, productos y pedidos. |
| `backend/asistente/` | Chat y respuestas del asistente. |
| `backend/entrenamiento/` | Datos y entrenamiento del recomendador. |
| `imprenta_app/lib/` | Pantallas y conexión con el servidor. |
