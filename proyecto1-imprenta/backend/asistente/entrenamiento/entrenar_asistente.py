"""Entrena el clasificador de intenciones del asistente de PapePrint.

Se corre fuera de Django (no en la peticion HTTP):
    python entrenar_asistente.py

Lee preguntas_comprador.csv (texto,intencion), entrena TF-IDF de palabras y de
letras + regresion logistica, mide la exactitud, prueba la recuperacion del
corpus con preguntas_recuperacion.csv, guarda las metricas en
metricas_asistente.txt y el modelo en ../modelo/modelo_asistente.joblib
"""
import sys
from pathlib import Path

import joblib
import pandas as pd
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import classification_report, confusion_matrix
from sklearn.model_selection import StratifiedKFold, cross_val_score, train_test_split
from sklearn.pipeline import FeatureUnion, Pipeline

ROOT = Path(__file__).resolve().parent
SALIDA = ROOT.parent / "modelo" / "modelo_asistente.joblib"
METRICAS = ROOT / "metricas_asistente.txt"

# se usa la misma limpieza y el mismo recuperador que en el servidor
sys.path.insert(0, str(ROOT.parent))
from adaptador import preparar  # noqa: E402
from recuperador import Recuperador  # noqa: E402


def crear_modelo():
    return Pipeline([
        ("tfidf", FeatureUnion([
            # strip_accents para que "envíos" y "envios" sean la misma palabra
            ("palabras", TfidfVectorizer(ngram_range=(1, 2), strip_accents="unicode")),
            # pedazos de letras: aguanta faltas como "targetas" o "pedio"
            ("letras", TfidfVectorizer(analyzer="char_wb", ngram_range=(2, 5), strip_accents="unicode")),
        ])),
        ("clf", LogisticRegression(C=5, max_iter=2000)),
    ])


def evaluar_recuperacion():
    preguntas = pd.read_csv(ROOT / "preguntas_recuperacion.csv")
    recuperador = Recuperador()
    fallos = []
    for fila in preguntas.itertuples():
        encontrados = recuperador.buscar(fila.pregunta, cuantos=1)
        obtenido = encontrados[0][0].fuente if encontrados else "(nada)"
        if obtenido != fila.documento:
            fallos.append(f"  {fila.pregunta!r}: esperaba {fila.documento}, salio {obtenido}")
    aciertos = len(preguntas) - len(fallos)
    return [f"Recuperacion del corpus (primer resultado): {aciertos}/{len(preguntas)}", *fallos]


def main():
    datos = pd.read_csv(ROOT / "preguntas_comprador.csv")
    textos = datos["texto"].map(preparar)
    intenciones = datos["intencion"]

    x_train, x_test, y_train, y_test = train_test_split(
        textos, intenciones, test_size=0.25, random_state=42, stratify=intenciones,
    )
    pipe = crear_modelo()
    pipe.fit(x_train, y_train)
    predicho = pipe.predict(x_test)

    cruzada = cross_val_score(
        crear_modelo(), textos, intenciones,
        cv=StratifiedKFold(5, shuffle=True, random_state=42),
    )

    lineas = [
        f"Ejemplos: {len(datos)}  Intenciones: {intenciones.nunique()}",
        f"Exactitud en prueba ({len(y_test)} frases): {pipe.score(x_test, y_test):.3f}",
        f"Validacion cruzada (5 partes): {cruzada.mean():.3f} +/- {cruzada.std():.3f}",
        "",
        classification_report(y_test, predicho, zero_division=0),
        "Matriz de confusion (filas = real):",
        str(list(pipe.classes_)),
        str(confusion_matrix(y_test, predicho, labels=pipe.classes_)),
        "",
        *evaluar_recuperacion(),
    ]
    informe = "\n".join(lineas)
    print(informe)
    METRICAS.write_text(informe + "\n", encoding="utf-8")

    # se vuelve a entrenar con todos los ejemplos para el modelo final
    pipe.fit(textos, intenciones)
    SALIDA.parent.mkdir(exist_ok=True)
    joblib.dump(pipe, SALIDA)
    print("\nGuardado en", SALIDA)


if __name__ == "__main__":
    main()
