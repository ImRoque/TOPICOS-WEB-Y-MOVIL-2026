"""Adapter: traduce la salida del modelo de sklearn al lenguaje del asistente.

El Pipeline regresa arreglos de numpy (clases y probabilidades). El resto del
asistente trabaja con un objeto Interpretacion y la vista con un dict JSON.
"""
import re
from dataclasses import dataclass, field
from functools import lru_cache
from pathlib import Path

import joblib

RUTA_MODELO = Path(__file__).resolve().parent / "modelo" / "modelo_asistente.joblib"

# folios como IMP-3F9A21 (tambien acepta imp3f9a21 sin guion)
PATRON_FOLIO = re.compile(r"\bIMP-?([0-9A-F]{6})\b", re.IGNORECASE)


def preparar(texto):
    """Cambia el folio por la palabra "folio" para que el clasificador no
    aprenda folios sueltos. Lo usan el entrenamiento y el servidor."""
    return PATRON_FOLIO.sub("folio", texto)


@dataclass(frozen=True)
class Interpretacion:
    intencion: str
    confianza: float
    folio: str | None


@dataclass
class Respuesta:
    intencion: str
    confianza: float
    respuesta: str
    folio: str | None = None
    pedido: dict | None = None
    productos: list = field(default_factory=list)
    fuentes: list = field(default_factory=list)
    accion: str | None = None
    sugerencias: list = field(default_factory=list)
    intencion_modelo: str = ""


def sacar_folio(texto):
    encontrado = PATRON_FOLIO.search(texto)
    return f"IMP-{encontrado.group(1).upper()}" if encontrado else None


class AdaptadorModelo:
    """Envuelve el .joblib y entrega Interpretacion en lugar de arreglos."""

    def __init__(self, ruta=RUTA_MODELO):
        self._modelo = joblib.load(ruta)

    def interpretar(self, texto):
        probabilidades = self._modelo.predict_proba([preparar(texto)])[0]
        mejor = probabilidades.argmax()
        return Interpretacion(
            intencion=str(self._modelo.classes_[mejor]),
            confianza=round(float(probabilidades[mejor]), 3),
            folio=sacar_folio(texto),
        )


@lru_cache(maxsize=1)
def obtener_adaptador():
    return AdaptadorModelo()


def respuesta_a_json(r):
    datos = {
        "intencion": r.intencion,
        "confianza": r.confianza,
        "respuesta": r.respuesta,
        "folio": r.folio,
        "sugerencias": r.sugerencias,
    }
    if r.pedido:
        datos["pedido"] = r.pedido
    if r.productos:
        datos["productos"] = r.productos
    if r.fuentes:
        datos["fuentes"] = r.fuentes
    if r.accion:
        datos["accion"] = r.accion
    return datos
