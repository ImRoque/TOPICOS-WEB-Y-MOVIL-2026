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
        {'cola': 'express', 'probabilidad': 0.596, 'posible': false, 'rechazo': 'x'},
        {'cola': 'normal', 'probabilidad': 0.404, 'posible': true, 'rechazo': null},
      ],
      'plan': {'cola': 'normal', 'maquina': 'Digital 2', 'horas_estimadas': 0.4, 'indicacion': 'ok'},
    });
    expect(r.corregido, isTrue);
    expect(r.ranking.first.posible, isFalse);
    expect(r.plan!.maquina, 'Digital 2');
  });
}
