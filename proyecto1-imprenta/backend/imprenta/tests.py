import json

from django.test import TestCase

from .models import Pedido

TRABAJO = {
    "tiraje": 100, "paginas": 1, "doble_cara": 0, "a_color": 0, "gramaje": 90,
    "horas_entrega": 24, "carga_taller": 50, "cliente_frecuente": 0,
    "tamano": "carta", "tipo_papel": "bond", "acabado": "ninguno",
}
# 100 mil impresiones en 2 horas no las alcanza ninguna cola
IMPOSIBLE = dict(TRABAJO, tiraje=50000, paginas=2, doble_cara=1, horas_entrega=2)


class TrabajoNoViableTests(TestCase):
    def post(self, url, datos):
        return self.client.post(url, json.dumps(datos), content_type="application/json")

    def test_recomendar_marca_no_viable(self):
        r = self.post("/imprenta/recomendar/", IMPOSIBLE)
        self.assertEqual(r.status_code, 200)
        self.assertEqual(r.json()["cola"], "no_viable")
        self.assertFalse(r.json()["viable"])
        self.assertIsNone(r.json()["plan"])

    def test_no_viable_no_crea_pedido(self):
        r = self.post("/imprenta/pedidos/", dict(IMPOSIBLE, cliente="Ana"))
        self.assertEqual(r.status_code, 422)
        self.assertEqual(Pedido.objects.count(), 0)

    def test_trabajo_normal_si_crea_pedido(self):
        r = self.post("/imprenta/pedidos/", dict(TRABAJO, cliente="Ana"))
        self.assertEqual(r.status_code, 201)
        self.assertEqual(Pedido.objects.count(), 1)

    def test_filtro_por_cola(self):
        self.post("/imprenta/pedidos/", dict(TRABAJO, cliente="Ana"))
        cola = Pedido.objects.get().cola
        self.assertEqual(len(self.client.get(f"/imprenta/pedidos/?cola={cola}").json()), 1)
        self.assertEqual(len(self.client.get("/imprenta/pedidos/?cola=gran_formato").json()), 0)

    def test_programada_tambien_revisa_la_capacidad(self):
        # 100 millones de impresiones no salen de la Offset en 36 horas
        enorme = dict(TRABAJO, tiraje=100000, paginas=1000, horas_entrega=36)
        r = self.post("/imprenta/recomendar/", enorme)
        self.assertEqual(r.json()["cola"], "no_viable")

    def test_gran_formato_tambien_revisa_la_capacidad(self):
        # 5000 lonas a 8 piezas por hora no salen del plotter en 24 horas
        lonas = dict(TRABAJO, tiraje=5000, tamano="lona", tipo_papel="lona", horas_entrega=24)
        self.assertEqual(self.post("/imprenta/recomendar/", lonas).json()["cola"], "no_viable")
        pocas = dict(lonas, tiraje=2)
        self.assertEqual(self.post("/imprenta/recomendar/", pocas).json()["cola"], "gran_formato")

    def test_rangos_de_los_campos(self):
        for campo, valor in [("horas_entrega", 721), ("tiraje", 0), ("paginas", 1001), ("gramaje", 20)]:
            r = self.post("/imprenta/recomendar/", dict(TRABAJO, **{campo: valor}))
            self.assertEqual(r.status_code, 400, campo)
        # 100 horas si se puede (mas de 4 dias)
        self.assertEqual(self.post("/imprenta/recomendar/", dict(TRABAJO, horas_entrega=100)).status_code, 200)
