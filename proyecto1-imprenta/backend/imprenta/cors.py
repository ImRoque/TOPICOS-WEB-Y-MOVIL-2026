from django.conf import settings
from django.http import HttpResponse


class PermitirCorsDesarrollo:
    """Agrega cabeceras CORS para que la app de Flutter en Chrome pueda llamar
    a la API desde otro puerto. Solo funciona con DEBUG activo."""

    def __init__(self, get_response):
        self.get_response = get_response

    def __call__(self, request):
        if not settings.DEBUG:
            return self.get_response(request)

        if request.method == "OPTIONS":
            respuesta = HttpResponse(status=200)
        else:
            respuesta = self.get_response(request)

        respuesta["Access-Control-Allow-Origin"] = "*"
        respuesta["Access-Control-Allow-Methods"] = "GET, POST, OPTIONS"
        respuesta["Access-Control-Allow-Headers"] = "Content-Type"
        return respuesta
