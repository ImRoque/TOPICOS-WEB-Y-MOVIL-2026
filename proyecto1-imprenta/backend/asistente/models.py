from django.db import models


class Consulta(models.Model):
    """Historial del chat. Sirve para ver en el admin donde se equivoca el
    clasificador y agregar esas frases al dataset."""

    mensaje = models.CharField(max_length=300)
    intencion = models.CharField(max_length=30)
    intencion_modelo = models.CharField(max_length=30)
    confianza = models.FloatField()
    folio = models.CharField(max_length=12, blank=True)
    respuesta = models.TextField()
    creado = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["-creado"]
        verbose_name = "consulta al asistente"
        verbose_name_plural = "consultas al asistente"

    def __str__(self):
        return f"{self.intencion}: {self.mensaje[:40]}"
