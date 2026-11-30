from django.contrib import admin

from .models import Pedido, Producto


@admin.register(Producto)
class ProductoAdmin(admin.ModelAdmin):
    list_display = ("clave", "nombre", "categoria", "tamano", "tipo_papel", "precio_unitario", "activo")
    search_fields = ("clave", "nombre", "categoria")


@admin.register(Pedido)
class PedidoAdmin(admin.ModelAdmin):
    list_display = ("folio", "cliente", "cola", "cola_modelo", "corregido", "confianza", "estado", "creado")
    list_filter = ("cola", "corregido", "estado")
    search_fields = ("folio", "cliente")
