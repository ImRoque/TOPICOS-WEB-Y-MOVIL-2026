"""Genera un dataset sintetico de trabajos de una imprenta rapida.

Cada fila es un trabajo que llego al mostrador y la columna cola_recomendada
es la cola en la que se acomodo (express, normal, programada o gran_formato).

Uso:
    python generar_dataset.py
    python generar_dataset.py --filas 5000 --semilla 7 --salida otro.csv
"""
import argparse
import csv
import random

TAMANOS = ["carta", "media_carta", "oficio", "tabloide", "poster", "lona"]
PESOS_TAMANO = [40, 15, 15, 12, 10, 8]

GRAMAJES = {
    "bond": [75, 90],
    "couche": [130, 150, 200, 300],
    "opalina": [225],
    "adhesivo": [80],
    "vinil": [150],
    "lona": [440],
}

ACABADOS = ["ninguno", "corte", "grapado", "engargolado", "laminado"]
HORAS_ENTREGA = [1, 2, 3, 4, 6, 8, 12, 24, 48, 72, 96]

COLUMNAS = [
    "id_trabajo", "tiraje", "paginas", "doble_cara", "a_color", "gramaje",
    "horas_entrega", "carga_taller", "cliente_frecuente",
    "tamano", "tipo_papel", "acabado", "cola_recomendada",
]


def elegir_papel(rng, tamano):
    if tamano == "lona":
        return "lona"
    if tamano == "poster":
        return rng.choice(["couche", "vinil"])
    return rng.choices(["bond", "couche", "opalina", "adhesivo"], [50, 25, 15, 10])[0]


def elegir_tiraje(rng, grande):
    if grande:
        return rng.randint(1, 20)
    rango = rng.choices(["poco", "medio", "mucho"], [55, 35, 10])[0]
    if rango == "poco":
        return rng.randint(1, 50)
    if rango == "medio":
        return rng.randint(51, 500)
    return rng.randint(501, 3000)


def horas_de_trabajo(rng, t):
    impresiones = t["tiraje"] * t["paginas"] * (2 if t["doble_cara"] else 1)
    velocidad = 600 if t["a_color"] else 1500  # hojas por hora
    horas = impresiones / velocidad
    if t["acabado"] == "engargolado":
        horas += t["tiraje"] * 0.02
    elif t["acabado"] == "laminado":
        horas += impresiones * 0.004
    elif t["acabado"] == "grapado":
        horas += t["tiraje"] * 0.005
    elif t["acabado"] == "corte":
        horas += 0.3
    return horas * rng.gauss(1.0, 0.08), impresiones


def decidir_cola(rng, t):
    if t["tamano"] in ("poster", "lona") or t["tipo_papel"] in ("vinil", "lona"):
        return "gran_formato"

    horas, impresiones = horas_de_trabajo(rng, t)

    # antes se aceptaban en express trabajos de hasta 600 impresiones
    if t["horas_entrega"] <= 6 and impresiones <= 600 and horas <= 2:
        if t["carga_taller"] > 95:
            return "normal"
        return "express"
    if t["cliente_frecuente"] and t["horas_entrega"] <= 8 and impresiones <= 300:
        return "express"
    if t["horas_entrega"] >= 48 or horas > 8:
        return "programada"
    return "normal"


def generar_trabajo(rng, i):
    tamano = rng.choices(TAMANOS, PESOS_TAMANO)[0]
    papel = elegir_papel(rng, tamano)
    grande = tamano in ("poster", "lona")

    paginas = 1 if grande else rng.choices([1, rng.randint(2, 10), rng.randint(11, 80)], [60, 25, 15])[0]
    acabado = rng.choice(ACABADOS)
    if acabado == "engargolado" and paginas < 10:
        acabado = "ninguno"
    if grande and acabado in ("grapado", "engargolado"):
        acabado = "ninguno"

    t = {
        "id_trabajo": f"T{i:05d}",
        "tiraje": elegir_tiraje(rng, grande),
        "paginas": paginas,
        "doble_cara": 0 if grande else rng.randint(0, 1),
        "a_color": 1 if grande else rng.choices([0, 1], [55, 45])[0],
        "gramaje": rng.choice(GRAMAJES[papel]),
        "horas_entrega": rng.choice(HORAS_ENTREGA),
        "carga_taller": rng.randint(10, 100),
        "cliente_frecuente": rng.choices([0, 1], [70, 30])[0],
        "tamano": tamano,
        "tipo_papel": papel,
        "acabado": acabado,
    }
    t["cola_recomendada"] = decidir_cola(rng, t)

    # un 3% de etiquetas se cambia, como pasa con los registros reales del mostrador
    if t["cola_recomendada"] != "gran_formato" and rng.random() < 0.03:
        otras = [c for c in ("express", "normal", "programada") if c != t["cola_recomendada"]]
        t["cola_recomendada"] = rng.choice(otras)
    return t


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--filas", type=int, default=10000)
    parser.add_argument("--semilla", type=int, default=42)
    parser.add_argument("--salida", default="trabajos_imprenta.csv")
    args = parser.parse_args()

    rng = random.Random(args.semilla)
    with open(args.salida, "w", newline="", encoding="utf-8") as f:
        escritor = csv.DictWriter(f, fieldnames=COLUMNAS)
        escritor.writeheader()
        for i in range(1, args.filas + 1):
            escritor.writerow(generar_trabajo(rng, i))
    print(f"Se generaron {args.filas} filas en {args.salida}")


if __name__ == "__main__":
    main()
