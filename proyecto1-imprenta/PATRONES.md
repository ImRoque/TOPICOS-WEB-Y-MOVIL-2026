# Analisis de patrones - Proyecto 1 Imprenta rapida

Nombre: Daniel Adrian Roque Cortes  
Matricula: 22121282

## Backend (Django)

### Front Controller
**Donde:** `plataforma/urls.py` y `imprenta/urls.py` (y `wsgi.py` como punto de entrada).  
Todas las peticiones entran por un solo punto y Django decide con las rutas que vista atiende cada una. `plataforma/urls.py` manda todo lo que empieza con `imprenta/` a `imprenta/urls.py`.  
**Que evita:** tener un archivo o script por cada URL y repetir en cada uno la parte de recibir la peticion, revisar el metodo, etc. Si cambio una ruta solo cambio `urls.py`.

### Page Controller
**Donde:** cada funcion de `imprenta/views.py` (`productos`, `producto_detalle`, `recomendar`, `pedidos`, `pedido_por_folio`).  
Cada vista atiende un solo tramite y regresa JSON. Los decoradores `@require_GET` y `@require_POST` dejan claro que metodo acepta cada una.  
**Que evita:** una sola vista enorme con muchos `if` para saber que se pidio.

### Strategy
**Donde:** `imprenta/colas.py`.  
`ColaImpresion` es la clase abstracta y `ColaExpress`, `ColaNormal`, `ColaProgramada` y `ColaGranFormato` son las estrategias. Cada una sabe en que maquina se imprime, cuantas hojas por hora saca y que indicacion se le da al operador (`planear(trabajo)`). La vista solo hace `crear_cola(sugerencia.cola).planear(trabajo)` y no sabe cual cola es.  
Tambien en `imprenta/recomendador.py`: `RecomendadorIA` define `sugerir(trabajo)` y `RecomendadorArbol` es la implementacion con el `.joblib`. Si despues se cambia a un bosque aleatorio o a otro modelo, se hace otra clase y las vistas no cambian.  
**Que evita:** un `if cola == "express" ... elif cola == "normal" ...` repetido en varias partes. Si se agrega una cola nueva solo se agrega una clase y una linea en `COLAS`.

### Fabrica simple
**Donde:** `crear_cola(nombre)` en `imprenta/colas.py`.  
Recibe el nombre que regresa el modelo (`"express"`, `"normal"`...) y crea el objeto de la cola usando el diccionario `COLAS`.  
**Que evita:** que la vista tenga que conocer las clases concretas para construirlas.

### Reglas separadas del modelo
**Donde:** `imprenta/reglas.py` (`LIMITES`, `revisar`, `es_posible`).  
No es un patron GoF, pero es una decision de diseño: el modelo solo da probabilidades y las reglas del taller estan en un modulo aparte. El recomendador recorre el ranking y se queda con la primera cola que pasa `revisar()`.  
**Que evita:** mezclar las politicas del negocio con el modelo. Si el taller cambia el limite de express de 500 a 400 impresiones solo se cambia `LIMITES` y no hay que volver a entrenar.

### Active Record (en lugar de Repository)
**Donde:** `imprenta/models.py` (`Producto`, `Pedido`) y su uso en `views.py` (`Producto.objects.filter(...)`, `Pedido.objects.create(...)`).  
El orientador del proyecto menciona Repository, pero en Django el ORM ya funciona como Active Record: cada modelo representa una tabla y trae sus propios metodos para consultar y guardar. Tambien agregue `como_dict()` en cada modelo para convertirlo a JSON. No hice una clase `PedidoRepository` porque solo seria una capa que llama al ORM sin agregar nada, y en los apuntes se dice que no hace falta fingir un Repository en Django.  
**Que evita:** escribir SQL a mano en las vistas y depender de SQLite. Si se cambia a PostgreSQL solo cambia `settings.py`.

### Instancia unica del modelo cargado
**Donde:** `obtener_recomendador()` con `@lru_cache(maxsize=1)` en `imprenta/recomendador.py`.  
El `.joblib` se carga una vez por proceso y se reusa en todas las peticiones. No guarda nada del usuario, solo el modelo que es de lectura, por eso no tiene el problema de guardar estado en memoria global.  
**Que evita:** leer el archivo del modelo del disco en cada peticion.

### Cadena de middleware
**Donde:** `imprenta/cors.py` registrado en `MIDDLEWARE` de `settings.py`.  
Cada middleware recibe la peticion, hace lo suyo y la pasa al siguiente. `PermitirCorsDesarrollo` agrega las cabeceras para que la app de Flutter en Chrome pueda llamar a la API.  
**Que evita:** poner las cabeceras CORS a mano en cada vista.

### MVC (MTV en Django)
**Donde:** modelos en `models.py`, controladores en `views.py`, y la vista real es la app de Flutter. Django no usa plantillas aqui, solo regresa JSON.  
**Que evita:** que la app movil sepa de la base de datos o del modelo de IA. Flutter solo conoce el JSON, y el modelo y las reglas se quedan en el servidor.

## Cliente (Flutter)

### Acceso a datos en un solo lugar (Repository del lado del cliente)
**Donde:** `lib/api.dart`, clase `ApiImprenta`.  
Las pantallas piden `api.productos()`, `api.recomendar(trabajo)` o `api.pedidoPorFolio(folio)` y reciben objetos de Dart. No saben la URL, ni que se usa `http`, ni como se manejan los codigos de error. Ahi tambien se ponen el tiempo de espera de 10 segundos y la conversion de errores a `ApiException`.  
**Que evita:** tener llamadas `http.get` repetidas en cada pantalla, cada una con su propio manejo de errores.

### Adapter (JSON a objetos)
**Donde:** `lib/modelos.dart`, los `fromJson` y `toJson` de `Producto`, `Trabajo`, `Recomendacion`, `Pedido`, etc.  
Traducen los nombres del backend (`precio_unitario`, `cola_modelo`, `doble_cara: 0/1`) a como se usan en Dart (`precioUnitario`, `colaModelo`, `dobleCara: bool`).  
**Que evita:** usar `json['cola_modelo']` en todas las pantallas. Si el backend cambia un nombre solo se corrige en un lugar.

### Composicion de widgets
**Donde:** `lib/pantallas/tarjeta_recomendacion.dart` y `lib/pantallas/comunes.dart`.  
Las pantallas se arman con piezas chicas. `ResultadoPrincipal` (cola, confianza, aviso de reglas y plan) y `RankingColas` se usan en la pantalla de recomendacion y en el detalle del pedido. `Encabezado`, `Logo`, `ImagenProducto`, `Bloque`, `ChipCola`, `Dato`, `Cargando`, `MensajeError` y `MensajeVacio` se reusan en todas las secciones. El catalogo es un widget aparte (`CatalogoVista` en `catalogo.dart`) que el panel solo acomoda en su columna izquierda.  
**Que evita:** copiar el mismo bloque de UI en varias pantallas y que se vean diferentes. Si cambio como se ve la etiqueta de una cola, solo cambio `ChipCola`.

### Diseño adaptable
**Donde:** el panel (`panel.dart`), `DosColumnas` en `tarjeta_recomendacion.dart`, `_rejilla` en `formulario.dart` y el `GridView` del catalogo.  
Con `LayoutBuilder` el panel pone el catalogo y el historial lado a lado en pantalla ancha y uno debajo del otro en celular; las demas pantallas pasan de una a dos columnas y el formulario de una a tres, segun el ancho. `Contenido` limita el ancho maximo para que en un monitor grande no se estire todo.  
**Que evita:** tener dos apps distintas (web y celular). Es el mismo codigo y solo cambia como se acomoda.

### Navegacion
**Donde:** `main.dart` arranca en `PantallaPanel`, y desde el panel se abren las demas pantallas con `Navigator.push` (panel → producto → formulario → recomendacion, o panel → pedidos → detalle). Cada pantalla abierta muestra una flecha para regresar (`Encabezado` la pone solo si `Navigator.canPop`). Al confirmar se usa `pushReplacement` para ir a la pantalla del folio, y desde ahi `popUntil` regresa al panel.  
**Que evita:** con `pushReplacement` el usuario no puede regresar con la flecha a la pantalla de confirmar y registrar el mismo pedido dos veces. Con `popUntil` se vuelve al panel de un solo paso, sin ir pantalla por pantalla.

### Observer
**Donde:** `pedidosCambiaron` (un `ValueNotifier`) en `lib/api.dart`. `registrarPedido` le suma uno cada vez que se guarda un pedido, y `PantallaPanel` y `PantallaPedidos` lo escuchan con `addListener` para volver a cargar su lista.  
**Que evita:** que el panel y la lista de pedidos muestren datos viejos despues de registrar un pedido. La pantalla de recomendacion no necesita saber que pantallas hay que actualizar.

### Manejo de estado
**Donde:** las pantallas usan `StatefulWidget` con `setState` y `FutureBuilder` para las cargas (`panel.dart`, `catalogo.dart`, `producto.dart`, `pedidos.dart`). Las variables `_enviando` en el formulario y en la recomendacion desactivan el boton mientras se espera la respuesta. En pedidos, un `Timer` espera 400 ms despues de la ultima tecla antes de buscar.  
No use provider ni BLoC porque el estado de cada pantalla es local: lo que necesita la siguiente pantalla se pasa en el constructor (`PantallaRecomendacion(trabajo:, resultado:)`) y lo unico compartido es el aviso de `pedidosCambiaron`.  
**Que evita:** agregar una libreria y capas que no hacen falta para el tamaño de la app, mandar dos veces el mismo formulario y llamar al servidor en cada tecla.

### Tema centralizado
**Donde:** `lib/tema.dart` (`Colores`, `temaApp()`).  
Todos los colores y estilos (tarjetas, campos, botones) salen de ahi: grises y un solo azul para botones y seleccion.  
**Que evita:** colores repetidos en cada pantalla. Si se cambia la paleta se cambia en un solo archivo.

### Configuracion externa
**Donde:** `lib/config.dart`, `String.fromEnvironment('API_BASE', ...)`.  
**Que evita:** cambiar el codigo cada vez que se corre en Chrome, en el emulador (10.0.2.2) o en un celular.

## Patrones que no use

- **WebSockets:** el Observer solo funciona dentro de la app. Si otro empleado registra un pedido en otra computadora no aparece hasta recargar; para eso harian falta WebSockets.
- **Login:** el proyecto 1 no lo pide, todos los que usan la app son empleados del mostrador.
- **Gateway y microservicios:** el proyecto 1 pide que el recomendador viva en el monolito de Django, eso queda para despues.
- **Singleton escrito a mano:** no hace falta, `lru_cache` ya cubre lo de cargar el modelo una sola vez.
