"""Logica del asistente: con la intencion decide que dato consultar.

No importa los modelos de la app imprenta. Recibe un repositorio para consultar
pedidos y productos, asi no depende del ORM, y nunca llama al recomendador: si el
comprador quiere saber en que cola entraria un trabajo, se le manda al flujo de
"Nuevo trabajo".
"""
from .adaptador import Respuesta, obtener_adaptador, preparar
from .recuperador import obtener_recuperador

# si el modelo esta menos seguro que esto, se intenta con el corpus
UMBRAL_CONFIANZA = 0.40

# intenciones que hablan de un pedido en particular
CON_FOLIO = ("rastreo_folio", "por_que_cola")

NOMBRES_COLA = {
    "express": "express",
    "normal": "normal",
    "programada": "programada",
    "gran_formato": "gran formato",
}

FUERA_DE_DOMINIO = (
    "Eso no lo se, solo puedo ayudarte con cosas de PapePrint: el estado de tu "
    "pedido con su folio, productos y precios, horarios, pagos, papeles y acabados."
)

NO_ENTENDIDO = (
    "No te entendi bien. ¿Me lo puedes decir de otra forma? Por ejemplo con tu "
    "folio, el nombre del producto o tu duda sobre la imprenta."
)

SUGERENCIAS_GENERALES = ["¿A qué hora abren?", "¿Tienen lonas?", "¿Dónde está mi pedido?"]

SUGERENCIAS = {
    "saludo": SUGERENCIAS_GENERALES,
    "buscar_producto": ["¿Cuál es el más barato?", "¿Qué acabados tienen?"],
    "recomendar_cola": ["¿Cómo funcionan las colas?", "¿Cómo preparo mi archivo?"],
    "info_imprenta": ["¿Qué formas de pago aceptan?", "¿Hacen envíos a domicilio?"],
    "no_se": SUGERENCIAS_GENERALES,
    "no_entendido": SUGERENCIAS_GENERALES,
}


def responder(texto, repositorio, folio_contexto=None):
    texto = (texto or "").strip()
    inter = obtener_adaptador().interpretar(texto)
    intencion = inter.intencion
    folio = inter.folio

    # un folio en el texto casi siempre es para rastrear el pedido
    solo_folio = folio and preparar(texto).strip(" ¿?.!").lower() == "folio"
    if solo_folio or (folio and intencion not in CON_FOLIO and inter.confianza < 0.5):
        intencion = "rastreo_folio"
    elif inter.confianza < UMBRAL_CONFIANZA and intencion not in CON_FOLIO:
        if obtener_recuperador().buscar(texto):
            intencion = "info_imprenta"
        elif intencion != "no_se":
            intencion = "no_entendido"

    # pregunta de seguimiento: "¿y por que?" usa el folio del que se venia hablando
    if not folio and intencion in CON_FOLIO:
        folio = folio_contexto

    manejador = MANEJADORES.get(intencion, _no_entendido)
    r = manejador(texto, folio, repositorio)
    r.intencion = intencion
    r.intencion_modelo = inter.intencion
    r.confianza = inter.confianza
    r.folio = folio if intencion in CON_FOLIO else inter.folio
    if not r.sugerencias:
        r.sugerencias = SUGERENCIAS.get(intencion, [])
    return r


def _texto(mensaje, **extras):
    # la intencion y la confianza las pone responder()
    return Respuesta("", 0, mensaje, **extras)


def _saludo(texto, folio, repositorio):
    return _texto(
        "Hola, soy el asistente de PapePrint. Puedo decirte como va tu pedido si me "
        "das tu folio, por que quedo en su cola, buscar productos y resolver dudas "
        "de horarios, pagos, papeles y acabados."
    )


def _agradecimiento(texto, folio, repositorio):
    return _texto("¡Con gusto! Si necesitas algo mas de PapePrint, aqui estoy.")


def _rastreo_folio(texto, folio, repositorio):
    if not folio:
        return _texto("Para revisar tu pedido necesito el folio, se ve asi: IMP-3F9A21.")
    pedido = repositorio.pedido_por_folio(folio)
    if pedido is None:
        return _texto(f"No encontre el folio {folio} en el sistema. Revisa que este bien escrito.")
    cola = NOMBRES_COLA.get(pedido["cola"], pedido["cola"])
    producto = pedido["producto"] or "trabajo libre"
    return _texto(
        f"El pedido {pedido['folio']} de {pedido['cliente']} ({producto}) esta "
        f"{pedido['estado']} y va en la cola {cola}. Se pidio para el "
        f"{pedido['entrega_prometida']}.",
        pedido=pedido,
        sugerencias=["¿Por qué quedó en esa cola?", "¿Puedo cancelar mi pedido?"],
    )


def _por_que_cola(texto, folio, repositorio):
    if not folio:
        return _texto(
            "La cola la decide el recomendador cuando se registra el pedido, no yo. "
            "Pasame tu folio (IMP-XXXXXX) y te digo que fue lo que decidio y por que.",
            sugerencias=["¿Cómo funcionan las colas?"],
        )
    pedido = repositorio.pedido_por_folio(folio)
    if pedido is None:
        return _texto(f"No encontre el folio {folio} en el sistema.")

    # aqui solo se lee lo que guardo el recomendador, no se vuelve a decidir nada
    cola = NOMBRES_COLA.get(pedido["cola"], pedido["cola"])
    cola_modelo = NOMBRES_COLA.get(pedido["cola_modelo"], pedido["cola_modelo"])
    if pedido["corregido"]:
        explicacion = (
            f"El modelo sugeria {cola_modelo}, pero una regla del taller no lo permitia "
            f"y quedo en {cola}. Lo que guardo el recomendador: {pedido['motivo']}."
        )
    else:
        explicacion = (
            f"El modelo sugirio {cola} con {pedido['confianza']:.0%} de confianza y las "
            f"reglas del taller lo aceptaron."
        )
    return _texto(
        f"Tu pedido {pedido['folio']} quedo en {cola}. {explicacion}",
        pedido=pedido,
        sugerencias=["¿Cómo funcionan las colas?", "¿Cómo va mi pedido?"],
    )


def _buscar_producto(texto, folio, repositorio):
    productos = repositorio.buscar_productos(texto)
    if not productos:
        return _texto("No encontre productos con eso. Puedes ver todo el catalogo en el panel.")
    nombres = ", ".join(f"{p['nombre']} (${p['precio_unitario']:.2f})" for p in productos)
    return _texto(f"Esto es lo que encontre, precio por pieza: {nombres}.", productos=productos)


def _recomendar_cola(texto, folio, repositorio):
    # si nombro un producto, se le ofrece para que lo pida con los datos ya puestos
    productos = repositorio.buscar_productos(texto, solo_coincidencias=True)[:3]
    mensaje = (
        "Yo no decido la cola. Eso lo calcula el recomendador con el tiraje, las paginas, "
        "el papel, la hora de entrega y la carga del taller. Usa \"Nuevo trabajo\" para "
        "capturar tu trabajo y ahi te dice la cola, la confianza y si alguna regla la cambio."
    )
    if productos:
        mensaje += " Si es uno de estos productos, abrelo y toca \"Pedir\"."
    return _texto(mensaje, accion="abrir_recomendador", productos=productos)


def _info_imprenta(texto, folio, repositorio):
    encontrados = obtener_recuperador().buscar(texto)
    if not encontrados:
        return _texto("No tengo esa informacion. Puedes preguntar en el mostrador o al 443 123 4567.")
    trozo, _ = encontrados[0]
    fuentes = [
        {"documento": t.fuente, "seccion": t.titulo, "similitud": round(s, 3)}
        for t, s in encontrados
    ]
    return _texto(trozo.texto, fuentes=fuentes)


def _no_se(texto, folio, repositorio):
    return _texto(FUERA_DE_DOMINIO)


def _no_entendido(texto, folio, repositorio):
    return _texto(NO_ENTENDIDO)


MANEJADORES = {
    "saludo": _saludo,
    "agradecimiento": _agradecimiento,
    "rastreo_folio": _rastreo_folio,
    "por_que_cola": _por_que_cola,
    "buscar_producto": _buscar_producto,
    "recomendar_cola": _recomendar_cola,
    "info_imprenta": _info_imprenta,
    "no_se": _no_se,
    "no_entendido": _no_entendido,
}
