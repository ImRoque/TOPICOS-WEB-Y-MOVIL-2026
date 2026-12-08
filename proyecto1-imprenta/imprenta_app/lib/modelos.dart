// Clases que representan el JSON que regresa el backend

class Producto {
  final int id;
  final String clave;
  final String nombre;
  final String categoria;
  final double precioUnitario;
  // estos solo vienen en el detalle
  final String? descripcion;
  final String? tamano;
  final String? tipoPapel;
  final int? gramaje;
  final bool? aColor;
  final String? acabado;

  Producto({
    required this.id,
    required this.clave,
    required this.nombre,
    required this.categoria,
    required this.precioUnitario,
    this.descripcion,
    this.tamano,
    this.tipoPapel,
    this.gramaje,
    this.aColor,
    this.acabado,
  });

  factory Producto.fromJson(Map<String, dynamic> json) {
    return Producto(
      id: json['id'],
      clave: json['clave'],
      nombre: json['nombre'],
      categoria: json['categoria'],
      precioUnitario: (json['precio_unitario'] as num).toDouble(),
      descripcion: json['descripcion'],
      tamano: json['tamano'],
      tipoPapel: json['tipo_papel'],
      gramaje: json['gramaje'],
      aColor: json['a_color'],
      acabado: json['acabado'],
    );
  }
}

class Trabajo {
  int tiraje;
  int paginas;
  bool dobleCara;
  bool aColor;
  int gramaje;
  int horasEntrega;
  int cargaTaller;
  bool clienteFrecuente;
  String tamano;
  String tipoPapel;
  String acabado;

  Trabajo({
    this.tiraje = 100,
    this.paginas = 1,
    this.dobleCara = false,
    this.aColor = true,
    this.gramaje = 90,
    this.horasEntrega = 24,
    this.cargaTaller = 50,
    this.clienteFrecuente = false,
    this.tamano = 'carta',
    this.tipoPapel = 'bond',
    this.acabado = 'ninguno',
  });

  factory Trabajo.desdeProducto(Producto p) {
    return Trabajo(
      gramaje: p.gramaje ?? 90,
      aColor: p.aColor ?? true,
      tamano: p.tamano ?? 'carta',
      tipoPapel: p.tipoPapel ?? 'bond',
      acabado: p.acabado ?? 'ninguno',
    );
  }

  Map<String, dynamic> toJson() => {
    'tiraje': tiraje,
    'paginas': paginas,
    'doble_cara': dobleCara ? 1 : 0,
    'a_color': aColor ? 1 : 0,
    'gramaje': gramaje,
    'horas_entrega': horasEntrega,
    'carga_taller': cargaTaller,
    'cliente_frecuente': clienteFrecuente ? 1 : 0,
    'tamano': tamano,
    'tipo_papel': tipoPapel,
    'acabado': acabado,
  };
}

class OpcionRanking {
  final String cola;
  final double probabilidad;
  final bool posible;
  final String? rechazo;

  OpcionRanking(this.cola, this.probabilidad, this.posible, this.rechazo);

  factory OpcionRanking.fromJson(Map<String, dynamic> json) {
    return OpcionRanking(
      json['cola'],
      (json['probabilidad'] as num).toDouble(),
      json['posible'],
      json['rechazo'],
    );
  }
}

class Plan {
  final String maquina;
  final double horasEstimadas;
  final String indicacion;

  Plan(this.maquina, this.horasEstimadas, this.indicacion);

  factory Plan.fromJson(Map<String, dynamic> json) {
    return Plan(
      json['maquina'],
      (json['horas_estimadas'] as num).toDouble(),
      json['indicacion'],
    );
  }
}

class Recomendacion {
  final String cola;
  final String colaModelo;
  final double confianza;
  final bool corregido;
  final String motivo;
  final List<OpcionRanking> ranking;
  final Plan? plan;

  // cuando ninguna cola puede hacer el trabajo
  bool get viable => cola != 'no_viable';

  Recomendacion({
    required this.cola,
    required this.colaModelo,
    required this.confianza,
    required this.corregido,
    required this.motivo,
    required this.ranking,
    this.plan,
  });

  factory Recomendacion.fromJson(Map<String, dynamic> json) {
    return Recomendacion(
      cola: json['cola'],
      colaModelo: json['cola_modelo'],
      confianza: (json['confianza'] as num).toDouble(),
      corregido: json['corregido'],
      motivo: json['motivo'],
      ranking: (json['ranking'] as List)
          .map((r) => OpcionRanking.fromJson(r))
          .toList(),
      plan: json['plan'] != null ? Plan.fromJson(json['plan']) : null,
    );
  }
}

// Lo que contesta POST /asistente/
class RespuestaAsistente {
  final String intencion;
  final double confianza;
  final String respuesta;
  final String? folio;
  final Map<String, dynamic>? pedido;
  final List<Producto> productos;
  final List<Map<String, dynamic>> fuentes;
  final String? accion;
  final List<String> sugerencias;

  RespuestaAsistente({
    required this.intencion,
    required this.confianza,
    required this.respuesta,
    this.folio,
    this.pedido,
    this.productos = const [],
    this.fuentes = const [],
    this.accion,
    this.sugerencias = const [],
  });

  factory RespuestaAsistente.fromJson(Map<String, dynamic> json) {
    return RespuestaAsistente(
      intencion: json['intencion'],
      confianza: (json['confianza'] as num).toDouble(),
      respuesta: json['respuesta'],
      folio: json['folio'],
      pedido: json['pedido'],
      productos: ((json['productos'] ?? []) as List)
          .map((p) => Producto.fromJson(p))
          .toList(),
      fuentes: ((json['fuentes'] ?? []) as List)
          .map((f) => Map<String, dynamic>.from(f))
          .toList(),
      accion: json['accion'],
      sugerencias: List<String>.from(json['sugerencias'] ?? []),
    );
  }
}

class Pedido {
  final String folio;
  final String cliente;
  final String? producto;
  final String cola;
  final String estado;
  final DateTime creado;
  // solo en el detalle
  final Recomendacion? recomendacion;
  final Map<String, dynamic>? trabajo;

  Pedido({
    required this.folio,
    required this.cliente,
    required this.producto,
    required this.cola,
    required this.estado,
    required this.creado,
    this.recomendacion,
    this.trabajo,
  });

  factory Pedido.fromJson(Map<String, dynamic> json) {
    return Pedido(
      folio: json['folio'],
      cliente: json['cliente'],
      producto: json['producto'],
      cola: json['cola'],
      estado: json['estado'],
      creado: DateTime.parse(json['creado']).toLocal(),
      recomendacion: json.containsKey('motivo')
          ? Recomendacion.fromJson(json)
          : null,
      trabajo: json['trabajo'],
    );
  }
}
