from abc import ABC, abstractmethod
from dataclasses import dataclass, field
from functools import lru_cache
from pathlib import Path

import joblib
import pandas as pd

from .reglas import revisar

RUTA_MODELO = Path(__file__).resolve().parent / "modelo" / "modelo_colas.joblib"

CAMPOS_NUMERICOS = [
    "tiraje", "paginas", "doble_cara", "a_color", "gramaje",
    "horas_entrega", "carga_taller", "cliente_frecuente",
]
CAMPOS_TEXTO = ["tamano", "tipo_papel", "acabado"]
CAMPOS = CAMPOS_NUMERICOS + CAMPOS_TEXTO

# resultado cuando ninguna cola puede hacer el trabajo
NO_VIABLE = "no_viable"


@dataclass(frozen=True)
class Sugerencia:
    cola: str
    cola_modelo: str
    confianza: float
    corregido: bool
    motivo: str
    ranking: list = field(default_factory=list)


class RecomendadorIA(ABC):
    @abstractmethod
    def sugerir(self, trabajo) -> Sugerencia:
        ...


class RecomendadorArbol(RecomendadorIA):
    def __init__(self, ruta=RUTA_MODELO):
        self._modelo = joblib.load(ruta)

    def sugerir(self, trabajo):
        fila = pd.DataFrame([{c: trabajo[c] for c in CAMPOS}])
        probabilidades = self._modelo.predict_proba(fila)[0]
        clases = self._modelo.classes_

        ranking = []
        for cola, prob in sorted(zip(clases, probabilidades), key=lambda x: x[1], reverse=True):
            rechazo = revisar(cola, trabajo)
            ranking.append({
                "cola": str(cola),
                "probabilidad": round(float(prob), 3),
                "posible": rechazo is None,
                "rechazo": rechazo,
            })

        cola_modelo = ranking[0]["cola"]
        elegida = next((r for r in ranking if r["posible"]), None)

        if elegida is None:
            return Sugerencia(
                cola=NO_VIABLE,
                cola_modelo=cola_modelo,
                confianza=0.0,
                corregido=True,
                motivo="ninguna cola puede hacer este trabajo con esos datos; "
                       "hay que cambiar el tiempo de entrega o el trabajo",
                ranking=ranking,
            )

        corregido = elegida["cola"] != cola_modelo
        motivo = f"arbol de decision, confianza {elegida['probabilidad']:.0%}"
        if corregido:
            motivo += f"; se descarto {cola_modelo} porque {ranking[0]['rechazo']}"

        return Sugerencia(
            cola=elegida["cola"],
            cola_modelo=cola_modelo,
            confianza=elegida["probabilidad"],
            corregido=corregido,
            motivo=motivo,
            ranking=ranking,
        )


@lru_cache(maxsize=1)
def obtener_recomendador():
    return RecomendadorArbol()
