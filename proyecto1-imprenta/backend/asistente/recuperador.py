"""Recuperacion de informacion del corpus de la imprenta (la R de RAG).

El corpus son archivos .md en corpus/. Cada seccion "## titulo" es un trozo
(chunk). Se arma un indice TF-IDF una sola vez y se busca por similitud coseno.
No hay modelo de lenguaje que genere texto: la respuesta es el trozo recuperado.
"""
from dataclasses import dataclass
from functools import lru_cache
from pathlib import Path

from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

CARPETA_CORPUS = Path(__file__).resolve().parent / "corpus"
SIMILITUD_MINIMA = 0.15

# palabras que no ayudan a encontrar el trozo correcto
PALABRAS_VACIAS = [
    "a", "al", "algo", "como", "con", "cual", "de", "del", "donde", "el", "en", "es",
    "esta", "hay", "la", "las", "lo", "los", "me", "mi", "mis", "no", "o", "para",
    "por", "puedo", "que", "se", "si", "son", "su", "sus", "tienen", "un", "una", "y", "ya",
]


@dataclass(frozen=True)
class Trozo:
    fuente: str
    titulo: str
    texto: str


def partir_documento(ruta):
    trozos = []
    titulo, lineas = None, []
    for linea in ruta.read_text(encoding="utf-8").splitlines():
        if linea.startswith("## "):
            if titulo and lineas:
                trozos.append(Trozo(ruta.name, titulo, " ".join(lineas).strip()))
            titulo, lineas = linea[3:].strip(), []
        elif titulo and linea.strip() and not linea.startswith("# "):
            lineas.append(linea.strip())
    if titulo and lineas:
        trozos.append(Trozo(ruta.name, titulo, " ".join(lineas).strip()))
    return trozos


class Recuperador:
    def __init__(self, carpeta=CARPETA_CORPUS):
        self.trozos = []
        for ruta in sorted(carpeta.glob("*.md")):
            self.trozos.extend(partir_documento(ruta))
        self._vectorizador = TfidfVectorizer(
            ngram_range=(1, 2), strip_accents="unicode", stop_words=PALABRAS_VACIAS
        )
        # el titulo se repite para que pese mas en la busqueda
        self._matriz = self._vectorizador.fit_transform(
            [f"{t.titulo} {t.titulo} {t.texto}" for t in self.trozos]
        )

    def buscar(self, pregunta, cuantos=2):
        vector = self._vectorizador.transform([pregunta])
        similitudes = cosine_similarity(vector, self._matriz)[0]
        orden = similitudes.argsort()[::-1][:cuantos]
        return [
            (self.trozos[i], float(similitudes[i]))
            for i in orden
            if similitudes[i] >= SIMILITUD_MINIMA
        ]


@lru_cache(maxsize=1)
def obtener_recuperador():
    return Recuperador()
