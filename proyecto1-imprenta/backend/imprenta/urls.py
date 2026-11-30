from django.urls import path

from . import views

urlpatterns = [
    path("estado/", views.estado, name="estado"),
    path("productos/", views.productos, name="productos"),
    path("productos/<int:id>/", views.producto_detalle, name="producto_detalle"),
    path("recomendar/", views.recomendar, name="recomendar"),
    path("pedidos/", views.pedidos, name="pedidos"),
    path("pedidos/<str:folio>/", views.pedido_por_folio, name="pedido_por_folio"),
]
