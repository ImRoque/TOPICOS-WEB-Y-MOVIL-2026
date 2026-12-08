from django.contrib import admin

from .models import Consulta


@admin.register(Consulta)
class ConsultaAdmin(admin.ModelAdmin):
    list_display = ("creado", "mensaje", "intencion", "intencion_modelo", "confianza", "folio")
    list_filter = ("intencion",)
    search_fields = ("mensaje", "folio")
