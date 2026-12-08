import json

from django.db.models import Q
from django.http import JsonResponse
from django.views.decorators.csrf import csrf_exempt
from django.views.decorators.http import require_GET, require_http_methods, require_POST

from .colas import COLAS, crear_cola
from .models import Pedido, Producto
from .recomendador import CAMPOS_NUMERICOS, CAMPOS_TEXTO, NO_VIABLE, obtener_recomendador

OPCIONES_TEXTO = {
    "tamano": ["carta", "media_carta", "oficio", "tabloide", "poster", "lona"],
    "tipo_papel": ["bond", "couche", "opalina", "adhesivo", "vinil", "lona"],
    "acabado": ["ninguno", "corte", "grapado", "engargolado", "laminado"],
}
CAMPOS_SI_NO = {"doble_cara", "a_color", "cliente_frecuente"}


def respuesta(datos, status=200):
    return JsonResponse(datos, status=status, safe=False,
                        json_dumps_params={"ensure_ascii": False})


def leer_json(request):
    try:
        return json.loads(request.body), None
    except (json.JSONDecodeError, UnicodeDecodeError):
        return None, respuesta({"error": "el cuerpo debe ser JSON"}, 400)


# rangos que acepta el formulario (la app usa los mismos)
RANGOS = {
    "tiraje": (1, 100000),
    "paginas": (1, 1000),
    "horas_entrega": (1, 720),  # hasta 30 dias
    "gramaje": (40, 400),
}


def leer_trabajo(datos):
    """Valida los campos que necesita el modelo. Regresa (trabajo, error)."""
    faltan = [c for c in CAMPOS_NUMERICOS + CAMPOS_TEXTO if c not in datos]
    if faltan:
        return None, respuesta({"error": "faltan campos", "campos": faltan}, 400)

    trabajo = {}
    for campo in CAMPOS_NUMERICOS:
        try:
            valor = int(datos[campo])
        except (TypeError, ValueError):
            return None, respuesta({"error": f"el campo {campo} debe ser un número"}, 400)
        if campo in CAMPOS_SI_NO and valor not in (0, 1):
            return None, respuesta({"error": f"el campo {campo} debe ser 0 o 1"}, 400)
        if campo == "carga_taller" and not 0 <= valor <= 100:
            return None, respuesta({"error": "carga_taller va de 0 a 100"}, 400)
        if campo in RANGOS:
            minimo, maximo = RANGOS[campo]
            if not minimo <= valor <= maximo:
                return None, respuesta({"error": f"el campo {campo} va de {minimo} a {maximo}"}, 400)
        trabajo[campo] = valor

    for campo in CAMPOS_TEXTO:
        valor = str(datos[campo]).strip().lower()
        if valor not in OPCIONES_TEXTO[campo]:
            return None, respuesta({
                "error": f"valor no válido en {campo}",
                "opciones": OPCIONES_TEXTO[campo],
            }, 400)
        trabajo[campo] = valor
    return trabajo, None


def resultado_como_dict(sugerencia, trabajo):
    return {
        "cola": sugerencia.cola,
        "cola_modelo": sugerencia.cola_modelo,
        "confianza": sugerencia.confianza,
        "corregido": sugerencia.corregido,
        "motivo": sugerencia.motivo,
        "ranking": sugerencia.ranking,
        "plan": None if sugerencia.cola == NO_VIABLE else crear_cola(sugerencia.cola).planear(trabajo),
        "viable": sugerencia.cola != NO_VIABLE,
    }


@require_GET
def estado(request):
    return respuesta({
        "servicio": "imprenta-rapida",
        "version": "1.0",
        "colas_disponibles": list(COLAS),
        "opciones": OPCIONES_TEXTO,
    })


@require_GET
def productos(request):
    consulta = Producto.objects.filter(activo=True)
    texto = request.GET.get("q", "").strip()
    if texto:
        consulta = consulta.filter(
            Q(nombre__icontains=texto) | Q(categoria__icontains=texto) | Q(descripcion__icontains=texto)
        )
    return respuesta([p.como_dict() for p in consulta])


@require_GET
def producto_detalle(request, id):
    producto = Producto.objects.filter(id=id, activo=True).first()
    if producto is None:
        return respuesta({"error": "producto no encontrado"}, 404)
    return respuesta(producto.como_dict(completo=True))


@csrf_exempt
@require_POST
def recomendar(request):
    datos, error = leer_json(request)
    if error:
        return error
    trabajo, error = leer_trabajo(datos)
    if error:
        return error

    sugerencia = obtener_recomendador().sugerir(trabajo)
    return respuesta(resultado_como_dict(sugerencia, trabajo))


@csrf_exempt
@require_http_methods(["GET", "POST"])
def pedidos(request):
    if request.method == "GET":
        consulta = Pedido.objects.select_related("producto")
        texto = request.GET.get("q", "").strip()
        if texto:
            consulta = consulta.filter(
                Q(folio__icontains=texto) | Q(cliente__icontains=texto) | Q(producto__nombre__icontains=texto)
            )
        cola = request.GET.get("cola", "").strip()
        if cola:
            consulta = consulta.filter(cola=cola)
        return respuesta([p.como_dict() for p in consulta[:50]])

    datos, error = leer_json(request)
    if error:
        return error

    cliente = str(datos.get("cliente", "")).strip()
    if not cliente:
        return respuesta({"error": "falta el nombre del cliente"}, 400)
    if len(cliente) > 60:
        return respuesta({"error": "el nombre del cliente es muy largo (maximo 60 letras)"}, 400)

    producto = None
    if datos.get("producto_id"):
        producto = Producto.objects.filter(id=datos["producto_id"]).first()
        if producto is None:
            return respuesta({"error": "producto no encontrado"}, 404)

    trabajo, error = leer_trabajo(datos)
    if error:
        return error

    # la recomendacion se vuelve a calcular aqui, no se confia en lo que mande el cliente
    sugerencia = obtener_recomendador().sugerir(trabajo)
    if sugerencia.cola == NO_VIABLE:
        return respuesta({
            "error": "el trabajo no es viable, ninguna cola puede hacerlo; no se registro el pedido",
            "motivo": sugerencia.motivo,
        }, 422)
    pedido = Pedido.objects.create(
        cliente=cliente,
        producto=producto,
        **trabajo,
        cola=sugerencia.cola,
        cola_modelo=sugerencia.cola_modelo,
        confianza=sugerencia.confianza,
        corregido=sugerencia.corregido,
        motivo=sugerencia.motivo,
        ranking=sugerencia.ranking,
    )
    datos_pedido = pedido.como_dict(completo=True)
    datos_pedido["plan"] = crear_cola(pedido.cola).planear(trabajo)
    return respuesta(datos_pedido, 201)


@require_GET
def pedido_por_folio(request, folio):
    pedido = Pedido.objects.select_related("producto").filter(folio=folio.upper()).first()
    if pedido is None:
        return respuesta({"error": "no existe un pedido con ese folio"}, 404)
    return respuesta(pedido.como_dict(completo=True))
