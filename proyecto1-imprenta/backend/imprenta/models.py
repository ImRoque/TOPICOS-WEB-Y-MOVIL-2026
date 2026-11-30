import uuid

from django.db import models


class Producto(models.Model):
    clave = models.CharField(max_length=20, unique=True)
    nombre = models.CharField(max_length=100)
    categoria = models.CharField(max_length=50)
    descripcion = models.TextField(blank=True)
    tamano = models.CharField(max_length=20)
    tipo_papel = models.CharField(max_length=20)
    gramaje = models.PositiveIntegerField()
    a_color = models.BooleanField(default=True)
    acabado = models.CharField(max_length=20, default="ninguno")
    precio_unitario = models.DecimalField(max_digits=8, decimal_places=2)
    activo = models.BooleanField(default=True)

    class Meta:
        ordering = ["categoria", "nombre"]

    def __str__(self):
        return f"{self.clave} - {self.nombre}"

    def como_dict(self, completo=False):
        datos = {
            "id": self.id,
            "clave": self.clave,
            "nombre": self.nombre,
            "categoria": self.categoria,
            "precio_unitario": float(self.precio_unitario),
        }
        if completo:
            datos.update({
                "descripcion": self.descripcion,
                "tamano": self.tamano,
                "tipo_papel": self.tipo_papel,
                "gramaje": self.gramaje,
                "a_color": self.a_color,
                "acabado": self.acabado,
            })
        return datos


def nuevo_folio():
    while True:
        folio = "IMP-" + uuid.uuid4().hex[:6].upper()
        if not Pedido.objects.filter(folio=folio).exists():
            return folio


class Pedido(models.Model):
    folio = models.CharField(max_length=12, unique=True, default=nuevo_folio)
    cliente = models.CharField(max_length=100)
    producto = models.ForeignKey(Producto, null=True, blank=True, on_delete=models.SET_NULL)

    # datos del trabajo que usa el modelo
    tiraje = models.PositiveIntegerField()
    paginas = models.PositiveIntegerField()
    doble_cara = models.BooleanField()
    a_color = models.BooleanField()
    gramaje = models.PositiveIntegerField()
    horas_entrega = models.PositiveIntegerField()
    carga_taller = models.PositiveIntegerField()
    cliente_frecuente = models.BooleanField()
    tamano = models.CharField(max_length=20)
    tipo_papel = models.CharField(max_length=20)
    acabado = models.CharField(max_length=20)

    # resultado del servidor
    cola = models.CharField(max_length=20)
    cola_modelo = models.CharField(max_length=20)
    confianza = models.FloatField()
    corregido = models.BooleanField()
    motivo = models.TextField()
    ranking = models.JSONField(default=list)

    estado = models.CharField(max_length=20, default="registrado")
    creado = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["-creado"]

    def __str__(self):
        return f"{self.folio} -> {self.cola}"

    def como_dict(self, completo=False):
        datos = {
            "folio": self.folio,
            "cliente": self.cliente,
            "producto": self.producto.nombre if self.producto else None,
            "cola": self.cola,
            "estado": self.estado,
            "creado": self.creado.isoformat(),
        }
        if completo:
            datos.update({
                "producto_id": self.producto_id,
                "trabajo": {
                    "tiraje": self.tiraje,
                    "paginas": self.paginas,
                    "doble_cara": int(self.doble_cara),
                    "a_color": int(self.a_color),
                    "gramaje": self.gramaje,
                    "horas_entrega": self.horas_entrega,
                    "carga_taller": self.carga_taller,
                    "cliente_frecuente": int(self.cliente_frecuente),
                    "tamano": self.tamano,
                    "tipo_papel": self.tipo_papel,
                    "acabado": self.acabado,
                },
                "cola_modelo": self.cola_modelo,
                "confianza": self.confianza,
                "corregido": self.corregido,
                "motivo": self.motivo,
                "ranking": self.ranking,
            })
        return datos
