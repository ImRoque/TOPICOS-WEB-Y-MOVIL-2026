"""Reglas del negocio que revisan la cola que sugiere el modelo.

El modelo aprende de trabajos pasados, pero estas reglas son las politicas
actuales del taller y tienen la ultima palabra.
"""

TAMANOS_GRANDES = {"poster", "lona"}
PAPELES_GRANDES = {"vinil", "lona"}

LIMITES = {
    "express": {"impresiones_max": 500, "carga_max": 85},
    # en normal se cuenta 1 hora de espera en la fila mas lo que tarda la Digital 2
    "normal": {"hojas_por_hora": 1500, "horas_espera": 1},
    # la Offset saca 4000 hojas por hora; ademas el cliente debe dar al menos 24 horas
    "gran_formato": {"hojas_por_hora": 8},
    "programada": {"horas_entrega_min": 24, "hojas_por_hora": 4000},
}


def contar_impresiones(trabajo):
    caras = 2 if trabajo["doble_cara"] else 1
    return trabajo["tiraje"] * trabajo["paginas"] * caras


def es_gran_formato(trabajo):
    return trabajo["tamano"] in TAMANOS_GRANDES or trabajo["tipo_papel"] in PAPELES_GRANDES


def revisar(cola, trabajo):
    """Regresa None si la cola se puede usar, o el motivo por el que no."""
    if cola == "gran_formato":
        if not es_gran_formato(trabajo):
            return "el plotter solo se usa para poster, lona o vinil"
        # el plotter es lento: 8 piezas por hora
        horas = contar_impresiones(trabajo) / LIMITES["gran_formato"]["hojas_por_hora"]
        if horas > trabajo["horas_entrega"]:
            return f"en el plotter tardaria unas {horas:.1f} horas y se entrega en {trabajo['horas_entrega']}"
        return None

    if es_gran_formato(trabajo):
        return "ese tamano o papel solo entra en el plotter (gran formato)"

    impresiones = contar_impresiones(trabajo)
    limite = LIMITES[cola]

    if cola == "express":
        if impresiones > limite["impresiones_max"]:
            return f"express acepta hasta {limite['impresiones_max']} impresiones y el trabajo tiene {impresiones}"
        if trabajo["carga_taller"] >= limite["carga_max"]:
            return f"con el taller al {trabajo['carga_taller']}% no se abren trabajos express"
        return None

    if cola == "normal":
        horas = impresiones / limite["hojas_por_hora"] + limite["horas_espera"]
        if horas > trabajo["horas_entrega"]:
            return f"en normal tardaria unas {horas:.1f} horas y se entrega en {trabajo['horas_entrega']}"
        return None

    if trabajo["horas_entrega"] < limite["horas_entrega_min"]:
        return f"programada necesita al menos {limite['horas_entrega_min']} horas para entregar"
    horas_trabajo = impresiones / limite["hojas_por_hora"]
    if horas_trabajo > trabajo["horas_entrega"]:
        return f"en la Offset tardaria unas {horas_trabajo:.1f} horas y se entrega en {trabajo['horas_entrega']}"
    return None


def es_posible(cola, trabajo):
    return revisar(cola, trabajo) is None
