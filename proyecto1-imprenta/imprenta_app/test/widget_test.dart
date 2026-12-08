import 'package:flutter_test/flutter_test.dart';
import 'package:imprenta_app/modelos.dart';

void main() {
  test('el trabajo se convierte al JSON que espera el backend', () {
    final t = Trabajo(tiraje: 280, paginas: 2, dobleCara: false);
    final json = t.toJson();
    expect(json['tiraje'], 280);
    expect(json['doble_cara'], 0);
    expect(json['tipo_papel'], 'bond');
  });

  test('se lee una recomendacion corregida', () {
    final r = Recomendacion.fromJson({
      'cola': 'normal',
      'cola_modelo': 'express',
      'confianza': 0.404,
      'corregido': true,
      'motivo': 'se descarto express',
      'ranking': [
        {
          'cola': 'express',
          'probabilidad': 0.596,
          'posible': false,
          'rechazo': 'x',
        },
        {
          'cola': 'normal',
          'probabilidad': 0.404,
          'posible': true,
          'rechazo': null,
        },
      ],
      'plan': {
        'cola': 'normal',
        'maquina': 'Digital 2',
        'horas_estimadas': 0.4,
        'indicacion': 'ok',
      },
    });
    expect(r.corregido, isTrue);
    expect(r.ranking.first.posible, isFalse);
    expect(r.plan!.maquina, 'Digital 2');
  });

  test('se lee una respuesta del asistente con productos', () {
    final r = RespuestaAsistente.fromJson({
      'intencion': 'buscar_producto',
      'confianza': 0.32,
      'respuesta': 'Esto es lo que encontre: Lona impresa',
      'folio': null,
      'productos': [
        {
          'id': 17,
          'clave': 'LON-001',
          'nombre': 'Lona impresa',
          'categoria': 'gran formato',
          'precio_unitario': 350.0,
        },
      ],
    });
    expect(r.intencion, 'buscar_producto');
    expect(r.productos.single.clave, 'LON-001');
    expect(r.pedido, isNull);
    expect(r.accion, isNull);
  });

  test('las sugerencias del asistente se leen aunque no vengan', () {
    final base = {'intencion': 'saludo', 'confianza': 0.9, 'respuesta': 'Hola'};
    expect(RespuestaAsistente.fromJson(base).sugerencias, isEmpty);
    final r = RespuestaAsistente.fromJson({
      ...base,
      'sugerencias': ['¿A qué hora abren?'],
    });
    expect(r.sugerencias.single, '¿A qué hora abren?');
  });
}
