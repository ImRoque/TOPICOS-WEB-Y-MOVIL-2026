import json

from django.http import JsonResponse
from django.views.decorators.csrf import csrf_exempt
from django.views.decorators.http import require_POST

from .adaptador import respuesta_a_json, sacar_folio
from .asistente import responder
from .models import Consulta
from .repositorio import RepositorioImprenta

MAXIMO_LETRAS = 300


def _error(mensaje, status=400):
    return JsonResponse({"error": mensaje}, status=status, json_dumps_params={"ensure_ascii": False})


@csrf_exempt
@require_POST
def asistente(request):
    try:
        cuerpo = json.loads(request.body)
    except (json.JSONDecodeError, UnicodeDecodeError):
        return _error("el cuerpo debe ser JSON")
    if not isinstance(cuerpo, dict):
        return _error("el cuerpo debe ser un objeto JSON")

    mensaje = str(cuerpo.get("mensaje") or cuerpo.get("texto") or "").strip()
    if not mensaje:
        return _error("escribe un mensaje")
    if len(mensaje) > MAXIMO_LETRAS:
        return _error(f"el mensaje es muy largo (maximo {MAXIMO_LETRAS} letras)")

    # folio del que se venia hablando, para preguntas de seguimiento
    contexto = sacar_folio(str(cuerpo.get("folio_contexto") or ""))
    try:
        r = responder(mensaje, RepositorioImprenta(), folio_contexto=contexto)
    except FileNotFoundError:
        return _error("falta el modelo del asistente, hay que correr entrenar_asistente.py", 503)

    Consulta.objects.create(
        mensaje=mensaje,
        intencion=r.intencion,
        intencion_modelo=r.intencion_modelo,
        confianza=r.confianza,
        folio=r.folio or "",
        respuesta=r.respuesta,
    )
    return JsonResponse(respuesta_a_json(r), json_dumps_params={"ensure_ascii": False})
