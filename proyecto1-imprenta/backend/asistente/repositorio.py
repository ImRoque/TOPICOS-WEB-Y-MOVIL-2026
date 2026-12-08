"""Repository: el unico archivo del asistente que usa el ORM de la imprenta."""
import re
import unicodedata
from datetime import timedelta

from django.utils import timezone

from imprenta.models import Pedido, Producto

PALABRAS_VACIAS = {
    "que", "tienen", "tiene", "cuanto", "cuesta", "cuestan", "sale", "vale", "precio", "precios",
    "venden", "hacen", "quiero", "busco", "para", "algo", "manejan", "muestrame", "cual",
    "productos", "producto", "catalogo", "ver", "hay", "las", "los", "una", "unos",
    "unas", "del", "con", "mis", "por", "favor", "porfa", "imprimir", "me", "recomiendan",
    "necesito", "barato", "baratos", "barata", "baratas", "economico", "menos", "hasta",
    "pesos", "maximo", "mas", "opciones", "hoy", "manana",
}

# "menos de 5 pesos", "hasta $20"
PRECIO_MAXIMO = re.compile(
    r"(?:menos de|hasta|maximo)\s*(?:\$\s*(\d+(?:\.\d+)?)|(\d+(?:\.\d+)?)\s*pesos?)"
)
PIDE_BARATO = re.compile(r"\b(barat|economic)")


def normalizar(texto):
    sin_acentos = unicodedata.normalize("NFKD", texto.lower())
    return "".join(c for c in sin_acentos if not unicodedata.combining(c))


class RepositorioImprenta:
    def pedido_por_folio(self, folio):
        pedido = Pedido.objects.select_related("producto").filter(folio=folio).first()
        if pedido is None:
            return None
        datos = pedido.como_dict(completo=True)
        prometida = timezone.localtime(pedido.creado + timedelta(hours=pedido.horas_entrega))
        datos["entrega_prometida"] = prometida.strftime("%d/%m/%Y a las %H:%M")
        return datos

    def buscar_productos(self, texto, solo_coincidencias=False):
        """Busca por palabras y entiende "barato" y "menos de N pesos".

        Con solo_coincidencias no regresa nada si no se nombro un producto.
        """
        limpio = normalizar(texto)
        palabras = [p for p in re.findall(r"[a-z0-9]+", limpio)
                    if len(p) >= 4 and not p.isdigit() and p not in PALABRAS_VACIAS]
        productos = list(Producto.objects.filter(activo=True))

        tope = PRECIO_MAXIMO.search(limpio)
        if tope:
            maximo = float(tope.group(1) or tope.group(2))
            productos = [p for p in productos if float(p.precio_unitario) <= maximo]
        barato = bool(PIDE_BARATO.search(limpio))

        encontrados = []
        for p in productos:
            contenido = normalizar(f"{p.nombre} {p.categoria} {p.descripcion}")
            # se compara la raiz de la palabra: "tarjetas" -> "tarjet", "lonas" -> "lona"
            puntos = sum(1 for w in palabras if w[:max(4, len(w) - 2)] in contenido)
            if puntos:
                encontrados.append((puntos, p))

        if encontrados:
            if barato:
                encontrados.sort(key=lambda x: (x[1].precio_unitario, -x[0]))
            else:
                encontrados.sort(key=lambda x: -x[0])
            elegidos = [p for _, p in encontrados[:5]]
        elif solo_coincidencias or (palabras and not (tope or barato)):
            elegidos = []
        else:
            if tope or barato:
                productos.sort(key=lambda p: p.precio_unitario)
            elegidos = productos[:5]
        return [p.como_dict() for p in elegidos]
