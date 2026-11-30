"""Cada cola de impresion sabe como planear un trabajo (patron Strategy)."""
from abc import ABC, abstractmethod

from .reglas import contar_impresiones


class ColaImpresion(ABC):
    nombre = ""
    maquina = ""
    hojas_por_hora = 1

    def horas_estimadas(self, trabajo):
        return round(contar_impresiones(trabajo) / self.hojas_por_hora, 1)

    @abstractmethod
    def indicacion(self, trabajo):
        ...

    def planear(self, trabajo):
        return {
            "cola": self.nombre,
            "maquina": self.maquina,
            "horas_estimadas": self.horas_estimadas(trabajo),
            "indicacion": self.indicacion(trabajo),
        }


class ColaExpress(ColaImpresion):
    nombre = "express"
    maquina = "Digital 1"
    hojas_por_hora = 1500

    def indicacion(self, trabajo):
        return "Pasa al frente de la fila, se imprime en cuanto se libere la Digital 1"


class ColaNormal(ColaImpresion):
    nombre = "normal"
    maquina = "Digital 2"
    hojas_por_hora = 1500

    def indicacion(self, trabajo):
        return "Entra en el orden de llegada del dia"


class ColaProgramada(ColaImpresion):
    nombre = "programada"
    maquina = "Offset"
    hojas_por_hora = 4000

    def indicacion(self, trabajo):
        return f"Se agrupa con otros trabajos en papel {trabajo['tipo_papel']} para el siguiente turno"


class ColaGranFormato(ColaImpresion):
    nombre = "gran_formato"
    maquina = "Plotter"
    hojas_por_hora = 8

    def indicacion(self, trabajo):
        return "Revisar que el archivo tenga buena resolucion antes de mandarlo al plotter"


COLAS = {
    "express": ColaExpress,
    "normal": ColaNormal,
    "programada": ColaProgramada,
    "gran_formato": ColaGranFormato,
}


def crear_cola(nombre):
    return COLAS[nombre]()
