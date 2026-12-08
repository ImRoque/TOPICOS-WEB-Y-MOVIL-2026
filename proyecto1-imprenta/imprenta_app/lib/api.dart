import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'config.dart';
import 'modelos.dart';

class ApiException implements Exception {
  final String mensaje;
  final int? codigo; // null cuando no hubo respuesta del servidor
  ApiException(this.mensaje, [this.codigo]);

  bool get sinConexion => codigo == null;

  @override
  String toString() => mensaje;
}

// Todas las llamadas al backend pasan por aqui, las pantallas no usan http directo
class ApiImprenta {
  final String base;
  final http.Client _cliente;

  ApiImprenta({this.base = apiBase, http.Client? cliente})
    : _cliente = cliente ?? http.Client();

  static const _espera = Duration(seconds: 10);

  Uri _url(String ruta, [Map<String, String>? params]) =>
      Uri.parse('$base/imprenta/$ruta').replace(queryParameters: params);

  Future<dynamic> _get(Uri url) async {
    try {
      final respuesta = await _cliente.get(url).timeout(_espera);
      return _leer(respuesta);
    } on TimeoutException {
      throw ApiException('El servidor tardo demasiado en responder');
    } on http.ClientException {
      throw ApiException('No se pudo conectar con el servidor ($base)');
    }
  }

  Future<dynamic> _post(Uri url, Map<String, dynamic> cuerpo) async {
    try {
      final respuesta = await _cliente
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(cuerpo),
          )
          .timeout(_espera);
      return _leer(respuesta);
    } on TimeoutException {
      throw ApiException('El servidor tardo demasiado en responder');
    } on http.ClientException {
      throw ApiException('No se pudo conectar con el servidor ($base)');
    }
  }

  dynamic _leer(http.Response respuesta) {
    final dynamic datos;
    try {
      datos = jsonDecode(utf8.decode(respuesta.bodyBytes));
    } on FormatException {
      throw ApiException(
        'El servidor no regreso JSON (codigo ${respuesta.statusCode})',
        respuesta.statusCode,
      );
    }
    if (respuesta.statusCode >= 400) {
      final error = datos is Map ? datos['error'] : null;
      throw ApiException(
        error ?? 'Error ${respuesta.statusCode}',
        respuesta.statusCode,
      );
    }
    return datos;
  }

  Future<List<Producto>> productos({String busqueda = ''}) async {
    final params = busqueda.isEmpty ? null : {'q': busqueda};
    final datos = await _get(_url('productos/', params)) as List;
    return datos.map((p) => Producto.fromJson(p)).toList();
  }

  Future<Producto> producto(int id) async {
    return Producto.fromJson(await _get(_url('productos/$id/')));
  }

  Future<Recomendacion> recomendar(Trabajo trabajo) async {
    return Recomendacion.fromJson(
      await _post(_url('recomendar/'), trabajo.toJson()),
    );
  }

  Future<Pedido> registrarPedido(
    String cliente,
    int? productoId,
    Trabajo trabajo,
  ) async {
    final cuerpo = {
      'cliente': cliente,
      'producto_id': productoId,
      ...trabajo.toJson(),
    };
    final pedido = Pedido.fromJson(await _post(_url('pedidos/'), cuerpo));
    pedidosCambiaron.value++;
    return pedido;
  }

  // busca por parte del folio, del cliente o del producto
  Future<List<Pedido>> pedidos({String busqueda = '', String? cola}) async {
    final params = <String, String>{
      if (busqueda.isNotEmpty) 'q': busqueda,
      if (cola != null) 'cola': cola,
    };
    final datos =
        await _get(_url('pedidos/', params.isEmpty ? null : params)) as List;
    return datos.map((p) => Pedido.fromJson(p)).toList();
  }

  // el asistente esta en otra app de Django: /asistente/ en lugar de /imprenta/
  // folioContexto es el ultimo pedido del que se hablo, para poder preguntar
  // "¿y por que?" sin volver a escribirlo
  Future<RespuestaAsistente> preguntar(
    String mensaje, {
    String? folioContexto,
  }) async {
    final datos = await _post(Uri.parse('$base/asistente/'), {
      'mensaje': mensaje,
      if (folioContexto != null) 'folio_contexto': folioContexto,
    });
    return RespuestaAsistente.fromJson(datos);
  }

  Future<Pedido> pedidoPorFolio(String folio) async {
    return Pedido.fromJson(
      await _get(_url('pedidos/${Uri.encodeComponent(folio.trim())}/')),
    );
  }
}

final api = ApiImprenta();

// Aumenta cada vez que se registra un pedido. El panel y la lista de pedidos
// lo escuchan para volver a cargar sin que el usuario le de a recargar.
final pedidosCambiaron = ValueNotifier<int>(0);
