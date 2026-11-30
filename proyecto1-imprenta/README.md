# Proyecto 1 - PapePrint (imprenta rapida)

Nombre: Daniel Adrian Roque Cortes  
Matricula: 22121282  
Problema: Imprenta rapida  
El recomendador decide: **cola de impresion** (express, normal, programada o gran_formato)

## De que trata

En el mostrador de una imprenta rapida llegan trabajos de todo tipo: 50 tarjetas para hoy, una tesis engargolada para pasado mañana, 3000 volantes, una lona. El empleado tiene que decidir en que cola entra cada trabajo:

| Cola | Maquina | Para que |
|---|---|---|
| express | Digital 1 | trabajos chicos que se necesitan en pocas horas |
| normal | Digital 2 | trabajos del dia en orden de llegada |
| programada | Offset | tirajes grandes o con varios dias de margen, se agrupan por papel |
| gran_formato | Plotter | poster, lona y vinil |

El sistema recibe los datos del trabajo, un arbol de decision (`.joblib`) sugiere la cola y despues las reglas del taller revisan si esa cola se puede usar. El resultado se muestra en la app de Flutter y se guarda como pedido con folio.

El analisis de patrones de diseño en el backend y en Flutter esta en [PATRONES.md](PATRONES.md).

## Estructura

```
proyecto1-imprenta/
├── README.md
├── PATRONES.md                 analisis de patrones web y movil
├── capturas/                   capturas del flujo
├── backend/                    Django + SQLite
│   ├── manage.py
│   ├── requirements.txt
│   ├── plataforma/             proyecto (settings, urls)
│   ├── imprenta/               app
│   │   ├── models.py           Producto y Pedido
│   │   ├── views.py            endpoints JSON
│   │   ├── urls.py
│   │   ├── recomendador.py     carga el .joblib y aplica las reglas
│   │   ├── reglas.py           reglas del negocio
│   │   ├── colas.py            una clase por cola (Strategy)
│   │   ├── cors.py             permite llamadas desde Flutter web
│   │   ├── fixtures/catalogo.json
│   │   └── modelo/modelo_colas.joblib
│   └── entrenamiento/
│       ├── generar_dataset.py  crea el CSV de entrenamiento
│       ├── entrenar_arbol.py   entrena el arbol y guarda el .joblib
│       └── trabajos_imprenta.csv
└── imprenta_app/               Flutter
    ├── assets/
    │   ├── logo/               logo de PapePrint
    │   └── productos/          una foto por producto, nombrada con su clave (TAR-001.jpg)
    └── lib/
        ├── main.dart           arranca en el panel
        ├── config.dart         URL base y opciones
        ├── tema.dart           colores y estilo general
        ├── modelos.dart        clases que leen el JSON
        ├── api.dart            llamadas al backend
        └── pantallas/          panel (con el catalogo), producto, formulario,
                                recomendacion, confirmacion, pedidos
```

## Instalacion y ejecucion

Se necesita Python 3.12 o mas nuevo y Flutter (canal stable).

### Backend

```powershell
cd proyecto1-imprenta\backend
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
python manage.py migrate
python manage.py loaddata catalogo
python manage.py runserver
```

El servidor queda en `http://127.0.0.1:8000`. Para revisar los pedidos desde el admin se crea un usuario con `python manage.py createsuperuser` y se entra a `http://127.0.0.1:8000/admin/`.

### App Flutter

En otra terminal, con el backend corriendo:

```powershell
cd proyecto1-imprenta\imprenta_app
flutter pub get
flutter run -d chrome
```

La URL del backend se cambia con `--dart-define`, no hay que tocar el codigo:

| Donde corre la app | Comando |
|---|---|
| Chrome | `flutter run -d chrome` (usa `http://127.0.0.1:8000`) |
| Otro navegador (Brave, Firefox) | `flutter run -d web-server --web-port 8080` y abrir `http://localhost:8080` |
| Emulador Android | `flutter run -d emulator-5554 --dart-define=API_BASE=http://10.0.2.2:8000` |
| Celular fisico | `flutter run --dart-define=API_BASE=http://<IP de la PC>:8000` y el backend con `python manage.py runserver 0.0.0.0:8000` |

Para el celular fisico tambien hay que agregar la IP a `DJANGO_ALLOWED_HOSTS`, por ejemplo `$env:DJANGO_ALLOWED_HOSTS="localhost,127.0.0.1,192.168.1.70"` antes del `runserver`.

## La app

La imprenta se llama **PapePrint**. La app empieza en el panel y desde ahi se entra a todo lo demas. Cada pantalla tiene una flecha para regresar.

- **Panel**: a la izquierda el catalogo (fotos de los productos, busqueda y filtro por categoria) y a la derecha los ultimos pedidos con el boton "Ver todos los pedidos" y abajo el boton "Nuevo trabajo". En celular se acomoda en una sola columna.
- **Producto**: foto y datos del producto. Con "Pedir" se abre el formulario con su tamaño, papel, color y acabado ya puestos.
- **Nuevo trabajo**: formulario con los 11 campos que usa el modelo, para trabajos que no estan en el catalogo.
- **Recomendacion**: cola elegida, confianza, si las reglas corrigieron al modelo, plan de impresion y tabla de ranking. Ahi mismo se escribe el cliente y se confirma.
- **Confirmacion**: folio del pedido.
- **Pedidos**: tabla con busqueda mientras se escribe (folio, cliente o producto) y detalle del pedido.

**Panel** (catalogo a la izquierda, ultimos pedidos a la derecha):

![Panel](capturas/01_panel.png)

**Busqueda y filtro del catalogo:**

![Catalogo](capturas/02_catalogo.png)

**Detalle de un producto:**

![Detalle del producto](capturas/03_detalle_product.png)

**Version en celular:**

![Celular](capturas/12_movil.png)

**Cuando el backend esta apagado** la app no se traba, muestra el error y un boton para reintentar:

![Error de red](capturas/11_error_red.png)

## Datos de prueba

- `backend/imprenta/fixtures/catalogo.json`: 17 productos (tarjetas, volantes, engargolados, carteles, poster, lonas, etc). Se cargan con `python manage.py loaddata catalogo`.
- `backend/entrenamiento/trabajos_imprenta.csv`: 10,000 trabajos sinteticos que se usaron para entrenar. Se puede abrir con Excel o con cualquier editor.

### Regenerar el `.joblib`

```powershell
cd proyecto1-imprenta\backend\entrenamiento
python generar_dataset.py
python entrenar_arbol.py
copy modelo_colas.joblib ..\imprenta\modelo\
```

`generar_dataset.py` acepta `--filas`, `--semilla` y `--salida`. `entrenar_arbol.py` acepta `--datos`, `--profundidad` y `--salida`. Con la semilla por defecto (42) se obtiene el mismo dataset y el mismo modelo.

### Dataset

| Columna | Tipo | Descripcion |
|---|---|---|
| id_trabajo | texto | identificador, no se usa en el modelo |
| tiraje | numero | copias que pide el cliente |
| paginas | numero | paginas por copia |
| doble_cara | 0/1 | impresion por los dos lados |
| a_color | 0/1 | color o blanco y negro |
| gramaje | numero | grosor del papel en g/m² |
| horas_entrega | numero | horas que faltan para entregar |
| carga_taller | 0-100 | que tan ocupado esta el taller |
| cliente_frecuente | 0/1 | si es cliente frecuente |
| tamano | texto | carta, media_carta, oficio, tabloide, poster, lona |
| tipo_papel | texto | bond, couche, opalina, adhesivo, vinil, lona |
| acabado | texto | ninguno, corte, grapado, engargolado, laminado |
| **cola_recomendada** | clase | express, normal, programada, gran_formato |

La etiqueta se calcula con las horas de trabajo estimadas (impresiones entre la velocidad de la maquina mas el tiempo del acabado), con un poco de ruido `gauss(1.0, 0.08)`, y el 3% de las etiquetas se cambia a otra cola para simular errores del mostrador. Las clases quedaron: programada 2950, normal 2850, express 2361, gran_formato 1839.

### Modelo

 `Pipeline` con `ColumnTransformer` (numericas en passthrough y `OneHotEncoder` para las de texto) y `DecisionTreeClassifier(max_depth=8, min_samples_leaf=5, random_state=42)`, con `train_test_split(test_size=0.2, stratify=y, random_state=42)`.

| Dato | Valor |
|---|---|
| Exactitud en prueba (2,000 trabajos) | **91.8%** |
| Exactitud en entrenamiento | 91.5% |
| Profundidad | 8 |
| Hojas | 52 |

Las variables que mas usa el arbol para decidir (importancia de cada variable):

| Variable | Importancia |
|---|---|
| horas_entrega | 36.2% |
| tamano | 25.5% |
| tipo_papel | 12.5% |
| tiraje | 10.9% |
| paginas | 8.2% |
| carga_taller | 3.7% |
| cliente_frecuente | 1.2% |
| doble_cara | 0.9% |
| acabado | 0.9% |
| a_color | 0.0% |
| gramaje | 0.0% |

Un arbol de decision no tiene pesos como una red neuronal; decide con preguntas de si o no (por ejemplo "¿horas_entrega <= 36?"). La importancia dice cuanto ayuda cada variable a separar las colas. `a_color` y `gramaje` salen en 0% porque con 8 niveles el arbol encontro preguntas mas utiles.

Matriz de confusion con los 2,000 trabajos de prueba (filas = cola real, columnas = lo que dijo el modelo):

| real \ predicho | express | gran_formato | normal | programada |
|---|---|---|---|---|
| **express** | 444 | 0 | 18 | 10 |
| **gran_formato** | 0 | 368 | 0 | 0 |
| **normal** | 77 | 0 | 476 | 17 |
| **programada** | 8 | 0 | 34 | 548 |

El error mas comun es decir express cuando era normal (77 casos), en trabajos chicos que estan justo en el limite. Para eso estan las reglas: si el modelo propone express para algo que no cabe, la regla lo corrige.

## API

Todas las rutas empiezan con `/imprenta/`.

| Metodo | Ruta | Que hace |
|---|---|---|
| GET | `estado/` | estado del servicio y opciones validas |
| GET | `productos/?q=texto` | listado del catalogo con busqueda |
| GET | `productos/<id>/` | detalle de un producto |
| POST | `recomendar/` | corre el modelo y las reglas, no guarda nada |
| POST | `pedidos/` | vuelve a correr el modelo y las reglas y guarda el pedido con folio |
| GET | `pedidos/?q=texto` | ultimos 50 pedidos, se puede buscar con una parte del folio, del cliente o del producto |
| GET | `pedidos/<folio>/` | consulta un pedido por folio exacto (sin importar mayusculas) |

Ejemplo de entrada para `recomendar/`:

```json
{
  "tiraje": 280, "paginas": 2, "doble_cara": 0, "a_color": 1,
  "gramaje": 90, "horas_entrega": 4, "carga_taller": 50,
  "cliente_frecuente": 0, "tamano": "carta", "tipo_papel": "bond",
  "acabado": "ninguno"
}
```

Respuesta:

```json
{
  "cola": "normal",
  "cola_modelo": "express",
  "confianza": 0.404,
  "corregido": true,
  "motivo": "arbol de decision, confianza 40%; se descarto express porque express acepta hasta 500 impresiones y el trabajo tiene 560",
  "ranking": [
    {"cola": "express", "probabilidad": 0.578, "posible": false, "rechazo": "express acepta hasta 500 impresiones y el trabajo tiene 560"},
    {"cola": "normal", "probabilidad": 0.404, "posible": true, "rechazo": null},
    {"cola": "programada", "probabilidad": 0.018, "posible": false, "rechazo": "programada necesita al menos 24 horas para entregar"},
    {"cola": "gran_formato", "probabilidad": 0.0, "posible": false, "rechazo": "el plotter solo se usa para poster, lona o vinil"}
  ],
  "plan": {"cola": "normal", "maquina": "Digital 2", "horas_estimadas": 0.4, "indicacion": "Entra en el orden de llegada del dia"}
}
```

- `cola`: decision final.
- `cola_modelo`: lo que sugirio el arbol antes de las reglas.
- `confianza`: probabilidad que el modelo le dio a la cola final.
- `corregido`: `true` si las reglas cambiaron la sugerencia del modelo.
- `ranking`: todas las colas ordenadas por probabilidad, con el motivo si se descartaron.

Si falta un campo o viene mal se regresa `400` con `{"error": ...}`. Si no existe un folio o producto se regresa `404`.

Consulta del pedido por folio (`GET /imprenta/pedidos/IMP-BABDBD/`):

![JSON por folio](capturas/09_json_folio.png)

## Reglas del negocio

Estan en `backend/imprenta/reglas.py`. El modelo aprende de como se acomodaban los trabajos antes, pero las reglas son las politicas que tiene el taller ahora. Antes de aplicarlas se calcula `impresiones = tiraje x paginas x (2 si es doble cara, 1 si no)`.

| # | Cola | Regla | Por que |
|---|---|---|---|
| 1 | gran_formato | solo si el tamaño es poster o lona, o el papel es vinil o lona | el plotter no imprime hojas normales |
| 2 | todas las demas | no se pueden usar si el trabajo es de gran formato | un poster o lona solo cabe en el plotter |
| 3 | express | maximo 500 impresiones | para no frenar la Digital 1 con trabajos largos |
| 4 | express | no se abre si el taller esta al 85% o mas | con el taller lleno no se puede meter nada adelante |
| 5 | normal | `impresiones / 1500 + 1` tiene que ser menor o igual a las horas de entrega | la Digital 2 saca 1500 hojas por hora y hay 1 hora de espera en la fila |
| 6 | programada | necesita al menos 24 horas para entregar | se agrupa con otros trabajos en el siguiente turno |
| 7 | ninguna pasa | se manda a normal con confianza 0 y `corregido: true` | el motivo dice que hay que avisar al cliente que no se alcanza |

El recomendador ordena las colas por la probabilidad que da el modelo y se queda con la primera que pase las reglas. Si esa no es la que el modelo tenia en primer lugar, `corregido` queda en `true`.

## Caso en que las reglas corrigen al modelo

Trabajo: 280 copias de 2 paginas, carta, bond 90 g, a color, una sola cara, sin acabado, entrega en 4 horas, taller al 50%.

![Formulario](capturas/04_formulario.png)

| Cola | Probabilidad del modelo | Pasa las reglas |
|---|---|---|
| express | 57.8% | no (regla 3) |
| normal | 40.4% | si |
| programada | 1.8% | no (regla 6) |
| gran_formato | 0.0% | no (regla 1) |

El arbol sugiere **express** porque en los datos historicos los trabajos de hasta 600 impresiones con poco tiempo se iban a express. Pero 280 x 2 = 560 impresiones y la regla actual del taller dice que express acepta maximo 500. Entonces se descarta express y se toma la siguiente del ranking, **normal**, que si alcanza: 560 / 1500 + 1 = 1.4 horas, menor a las 4 horas de entrega. Programada no se puede porque necesita 24 horas.

![Recomendacion](capturas/05_recomendacion.png)

La respuesta queda con `cola: normal`, `cola_modelo: express`, `confianza: 0.404` y `corregido: true`. Al confirmar, el servidor vuelve a calcular la recomendacion y guarda el pedido con folio:

![Folio](capturas/06_folio.png)

El pedido se puede buscar con una parte del nombre del cliente y su detalle muestra lo mismo que se guardo:

![Busqueda de pedidos](capturas/07_busqueda_pedidos.png)

![Detalle del pedido](capturas/08_detalle_pedido.png)

Y en el admin de Django se ve guardado en SQLite con la cola del modelo, la cola final, la confianza y que fue corregido:

![Admin](capturas/10_admin_pedido.png)

Otro caso: 100 tarjetas de presentacion en couche 300 g con corte para dentro de 3 horas. Con el taller al 40% el modelo dice express con 96% y las reglas lo aceptan. Si el taller esta al 90%, el modelo sigue diciendo express pero la regla 4 lo descarta y se va a normal.

## Que recomienda mi sistema frente al ejemplo de clase

En el ejemplo de clase el recomendador decide que medio de transporte (moto, bicicleta, camioneta o dron) lleva un paquete, usando datos fisicos del envio como peso, volumen, distancia, clima y zona, y las reglas son limites de cada vehiculo. En mi caso el modelo decide en que cola de impresion entra un trabajo de la imprenta, y lo que importa es el volumen de impresiones (tiraje x paginas x caras), el tiempo que falta para entregar, el formato y papel, y que tan ocupado esta el taller. Las reglas no son limites fisicos de un vehiculo sino politicas del taller sobre capacidad y tiempo, por eso hay casos donde el modelo, que aprendio de como se hacia antes, sugiere algo que ya no se permite. Ademas de la clase recomendada, la respuesta regresa por separado la confianza, si hubo correccion, la cola que habia sugerido el modelo y el ranking con el motivo de cada descarte, y al registrar el pedido el servidor vuelve a calcular la recomendacion en lugar de usar la que manda la app.

