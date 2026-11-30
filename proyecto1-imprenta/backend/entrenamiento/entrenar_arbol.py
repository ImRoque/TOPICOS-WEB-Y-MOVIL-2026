"""Entrena el arbol de decision que recomienda la cola de impresion.

Uso:
    python entrenar_arbol.py
    python entrenar_arbol.py --profundidad 10 --salida modelo_colas.joblib
"""
import argparse

import joblib
import pandas as pd
from sklearn.compose import ColumnTransformer
from sklearn.metrics import accuracy_score, classification_report
from sklearn.model_selection import train_test_split
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import OneHotEncoder
from sklearn.tree import DecisionTreeClassifier

NUMERICAS = [
    "tiraje", "paginas", "doble_cara", "a_color", "gramaje",
    "horas_entrega", "carga_taller", "cliente_frecuente",
]
CATEGORICAS = ["tamano", "tipo_papel", "acabado"]
OBJETIVO = "cola_recomendada"


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--datos", default="trabajos_imprenta.csv")
    parser.add_argument("--profundidad", type=int, default=8)
    parser.add_argument("--salida", default="modelo_colas.joblib")
    args = parser.parse_args()

    datos = pd.read_csv(args.datos)
    print("Filas y columnas:", datos.shape)
    print(datos[OBJETIVO].value_counts(), "\n")

    x = datos[NUMERICAS + CATEGORICAS]
    y = datos[OBJETIVO]
    x_train, x_test, y_train, y_test = train_test_split(
        x, y, test_size=0.2, stratify=y, random_state=42
    )

    preparacion = ColumnTransformer([
        ("numericas", "passthrough", NUMERICAS),
        ("categoricas", OneHotEncoder(handle_unknown="ignore"), CATEGORICAS),
    ])
    modelo = Pipeline([
        ("preparacion", preparacion),
        ("arbol", DecisionTreeClassifier(
            max_depth=args.profundidad, min_samples_leaf=5, random_state=42
        )),
    ])
    modelo.fit(x_train, y_train)

    predicho = modelo.predict(x_test)
    print(f"Exactitud en prueba: {accuracy_score(y_test, predicho):.3f}\n")
    print(classification_report(y_test, predicho))

    joblib.dump(modelo, args.salida)
    print("Modelo guardado en", args.salida)


if __name__ == "__main__":
    main()
