import json

from django.test import TestCase

from imprenta.models import Pedido, Producto

from .asistente import SUGERENCIAS
from .models import Consulta

# el modelo sugiere express y la regla de 500 impresiones lo corrige
CORREGIDO = {
    "tiraje": 280, "paginas": 2, "doble_cara": 0, "a_color": 1, "gramaje": 90,
    "horas_entrega": 4, "carga_taller": 50, "cliente_frecuente": 0,
    "tamano": "carta", "tipo_papel": "bond", "acabado": "ninguno",
}


class AsistenteTests(TestCase):
    fixtures = ["catalogo"]

    def preguntar(self, mensaje, **extra):
        return self.client.post(
            "/asistente/", json.dumps({"mensaje": mensaje, **extra}), content_type="application/json"
        )

    def crear_pedido(self):
        r = self.client.post(
            "/imprenta/pedidos/", json.dumps(dict(CORREGIDO, cliente="Ana")), content_type="application/json"
        )
        return r.json()["folio"]

    def test_saludo_trae_sugerencias(self):
        datos = self.preguntar("hola buenas tardes").json()
        self.assertEqual(datos["intencion"], "saludo")
        self.assertTrue(datos["sugerencias"])

    def test_rastreo_con_folio(self):
        folio = self.crear_pedido()
        datos = self.preguntar(f"donde esta mi pedido {folio}").json()
        self.assertEqual(datos["intencion"], "rastreo_folio")
        self.assertEqual(datos["pedido"]["folio"], folio)
        self.assertIn("Se pidio para el", datos["respuesta"])

    def test_seguimiento_usa_el_folio_anterior(self):
        folio = self.crear_pedido()
        datos = self.preguntar("¿y por qué no express?", folio_contexto=folio).json()
        self.assertEqual(datos["intencion"], "por_que_cola")
        self.assertEqual(datos["folio"], folio)
        self.assertIn("500 impresiones", datos["respuesta"])

    def test_folio_que_no_existe(self):
        datos = self.preguntar("donde esta mi pedido IMP-000000").json()
        self.assertIn("No encontre", datos["respuesta"])
        self.assertNotIn("pedido", datos)

    def test_no_decide_la_cola(self):
        datos = self.preguntar("necesito 500 volantes para hoy, ¿en que cola va?").json()
        self.assertEqual(datos["intencion"], "recomendar_cola")
        self.assertEqual(datos["accion"], "abrir_recomendador")
        self.assertEqual(Pedido.objects.count(), 0)
        self.assertTrue(all(p["categoria"] == "volantes" for p in datos["productos"]))

    def test_producto_mas_barato(self):
        datos = self.preguntar("cuales son los volantes mas baratos").json()
        self.assertEqual(datos["productos"][0]["clave"], "VOL-002")

    def test_producto_con_precio_maximo(self):
        datos = self.preguntar("tienen algo de menos de 1 peso").json()
        precios = [p["precio_unitario"] for p in datos["productos"]]
        self.assertTrue(precios)
        self.assertTrue(all(precio <= 1 for precio in precios))
        self.assertEqual(Producto.objects.count(), 17)

    def test_informacion_cita_la_fuente(self):
        datos = self.preguntar("que es el sangrado").json()
        self.assertEqual(datos["fuentes"][0]["documento"], "preparar_archivo.md")

    def test_fuera_de_dominio(self):
        self.assertEqual(self.preguntar("receta de pastel").json()["intencion"], "no_se")

    def test_guarda_el_historial(self):
        self.preguntar("hola")
        self.assertEqual(Consulta.objects.get().mensaje, "hola")

    def test_mensajes_no_validos(self):
        self.assertEqual(self.preguntar("").status_code, 400)
        self.assertEqual(self.preguntar("a" * 301).status_code, 400)
        r = self.client.post("/asistente/", "[1, 2]", content_type="application/json")
        self.assertEqual(r.status_code, 400)

    def test_las_sugerencias_si_tienen_respuesta(self):
        # los botones del inicio del chat y los que manda el servidor
        botones = {
            "¿A qué hora abren?", "¿Tienen lonas?", "¿Dónde está mi pedido?",
            "¿Qué diferencia hay entre bond y couche?", "¿Puedo cancelar mi pedido?",
            "¿Por qué quedó en esa cola?", *[s for lista in SUGERENCIAS.values() for s in lista],
        }
        for boton in botones:
            datos = self.preguntar(boton).json()
            self.assertNotIn(datos["intencion"], ("no_se", "no_entendido"), boton)
            self.assertNotIn("No tengo esa informacion", datos["respuesta"], boton)
