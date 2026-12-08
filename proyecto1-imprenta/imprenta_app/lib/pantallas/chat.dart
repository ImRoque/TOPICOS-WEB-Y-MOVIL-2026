import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api.dart';
import '../modelos.dart';
import '../tema.dart';
import 'comunes.dart';
import 'formulario.dart';
import 'pedidos.dart';
import 'producto.dart';

const _nombresIntencion = {
  'saludo': 'saludo',
  'rastreo_folio': 'rastreo de folio',
  'por_que_cola': 'por que esa cola',
  'buscar_producto': 'buscar producto',
  'recomendar_cola': 'recomendar cola',
  'info_imprenta': 'informacion',
  'agradecimiento': 'agradecimiento',
  'no_se': 'fuera de dominio',
  'no_entendido': 'no entendido',
};

// el servidor rechaza mensajes mas largos
const _maximoLetras = 300;

const _sugerencias = [
  '¿A qué hora abren?',
  '¿Tienen lonas?',
  '¿Dónde está mi pedido?',
  '¿Qué diferencia hay entre bond y couche?',
];

// la misma sombra para el campo de texto y el boton de enviar
final _sombra = [
  BoxShadow(
    color: Colores.azulMarino.withValues(alpha: 0.28),
    blurRadius: 22,
    spreadRadius: 1,
    offset: const Offset(0, 8),
  ),
];

class _Mensaje {
  final bool delComprador;
  final String texto;
  final RespuestaAsistente? respuesta;
  final bool esError;
  final String? reintentar; // lo que se queria preguntar cuando fallo

  _Mensaje.comprador(this.texto)
    : delComprador = true,
      respuesta = null,
      esError = false,
      reintentar = null;

  _Mensaje.asistente(RespuestaAsistente r)
    : delComprador = false,
      texto = r.respuesta,
      respuesta = r,
      esError = false,
      reintentar = null;

  _Mensaje.error(this.texto, this.reintentar)
    : delComprador = false,
      respuesta = null,
      esError = true;
}

class PantallaChat extends StatefulWidget {
  // en la barra de celular el chat ya esta armado aunque no se vea,
  // por eso ahi no debe quitarle el foco a las otras secciones
  final bool autoenfocar;

  const PantallaChat({super.key, this.autoenfocar = true});

  @override
  State<PantallaChat> createState() => _PantallaChatState();
}

class _PantallaChatState extends State<PantallaChat> {
  final _control = TextEditingController();
  final _scroll = ScrollController();
  final _foco = FocusNode();
  final List<_Mensaje> _mensajes = [];
  bool _enviando = false;
  String? _folioContexto;

  @override
  void dispose() {
    _control.dispose();
    _scroll.dispose();
    _foco.dispose();
    super.dispose();
  }

  Future<void> _enviar([String? sugerencia]) async {
    final texto = (sugerencia ?? _control.text).trim();
    if (texto.isEmpty || _enviando) return;

    setState(() {
      _mensajes.add(_Mensaje.comprador(texto));
      _enviando = true;
    });
    _control.clear();
    _bajar();

    try {
      final r = await api.preguntar(texto, folioContexto: _folioContexto);
      if (!mounted) return;
      setState(() {
        _mensajes.add(_Mensaje.asistente(r));
        // solo se recuerda un folio que si existe
        if (r.pedido != null) _folioContexto = r.pedido!['folio'];
      });
    } catch (e) {
      if (!mounted) return;
      setState(
        () => _mensajes.add(
          _Mensaje.error('No pude hablar con el servidor: $e', texto),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _enviando = false);
        _foco.requestFocus(); // para seguir escribiendo sin volver a dar clic
      }
      _bajar();
    }
  }

  void _bajar() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _limpiar() {
    setState(() {
      _mensajes.clear();
      _folioContexto = null;
    });
  }

  void _abrir(Widget pantalla) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => pantalla));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Contenido(
        anchoMaximo: 800,
        child: Column(
          children: [
            const Encabezado('Asistente'),
            if (_mensajes.isNotEmpty)
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: TextButton.icon(
                    onPressed: _enviando ? null : _limpiar,
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('Nueva conversación'),
                  ),
                ),
              ),
            Expanded(
              child: _mensajes.isEmpty
                  ? _inicio()
                  : ListView.builder(
                      controller: _scroll,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      itemCount: _mensajes.length,
                      itemBuilder: (context, i) => _burbuja(
                        _mensajes[i],
                        ultimo: i == _mensajes.length - 1,
                      ),
                    ),
            ),
            if (_enviando) ...[
              const Padding(
                padding: EdgeInsets.only(bottom: 4),
                child: Text(
                  'Escribiendo…',
                  style: TextStyle(fontSize: 12, color: Colores.textoSuave),
                ),
              ),
              const LinearProgressIndicator(minHeight: 2),
            ],
            _sugerenciasDeRespuesta(),
            Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                10,
                20,
                20 + MediaQuery.paddingOf(context).bottom,
              ),
              child: Row(
                children: [
                  Expanded(
                    // sombra para que el campo no se pierda con el fondo
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(40),
                        boxShadow: _sombra,
                      ),
                      child: TextField(
                        controller: _control,
                        focusNode: _foco,
                        autofocus: widget.autoenfocar,
                        onSubmitted: (_) => _enviar(),
                        keyboardType: TextInputType.text,
                        textInputAction: TextInputAction.send,
                        textCapitalization: TextCapitalization.sentences,
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(_maximoLetras),
                        ],
                        decoration: decoracionBusqueda(
                          'Escribe tu pregunta',
                          lupa: false,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: _sombra,
                    ),
                    child: IconButton.filled(
                      onPressed: _enviando ? null : _enviar,
                      style: IconButton.styleFrom(
                        backgroundColor: Colores.primario,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(52, 52),
                      ),
                      icon: const Icon(Icons.arrow_upward, size: 22),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // preguntas sugeridas de la ultima respuesta, arriba del campo de texto
  Widget _sugerenciasDeRespuesta() {
    final lista = _mensajes.isEmpty || _enviando
        ? const <String>[]
        : _mensajes.last.respuesta?.sugerencias ?? const <String>[];
    if (lista.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final s in lista)
              ActionChip(
                label: Text(s),
                backgroundColor: Colors.white,
                onPressed: () => _enviar(s),
              ),
          ],
        ),
      ),
    );
  }

  Widget _inicio() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/logo/logo_256.png', width: 84, height: 84),
            const SizedBox(height: 8),
            Text('¿En qué te ayudo?', style: estiloMarca(26)),
            const SizedBox(height: 8),
            const Text(
              'Pregunta por tu pedido con su folio, por productos o por dudas de la imprenta.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colores.textoSuave),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (var i = 0; i < _sugerencias.length; i++)
                  ActionChip(
                    label: Text(_sugerencias[i]),
                    backgroundColor: Colors.white,
                    onPressed: () => _enviar(_sugerencias[i]),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // El comprador va en una burbuja gris a la derecha; el asistente va sin
  // burbuja, con el logo al lado
  Widget _burbuja(_Mensaje m, {required bool ultimo}) {
    final r = m.respuesta;
    if (m.delComprador) {
      return Align(
        alignment: Alignment.centerRight,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 8),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: BoxDecoration(
              color: Colores.azul,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Text(m.texto, style: const TextStyle(color: Colors.white)),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset('assets/logo/logo_256.png', width: 30, height: 30),
          const SizedBox(width: 12),
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      m.texto,
                      style: TextStyle(
                        height: 1.45,
                        color: m.esError ? Colores.no : Colores.texto,
                      ),
                    ),
                  ),
                  if (r != null) ..._extras(r),
                  if (m.reintentar != null && ultimo)
                    TextButton(
                      onPressed: () => _enviar(m.reintentar),
                      child: const Text('Reintentar'),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _extras(RespuestaAsistente r) {
    final extras = <Widget>[];

    if (r.productos.isNotEmpty) {
      extras.add(
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final p in r.productos)
                ActionChip(
                  label: Text(p.nombre),
                  onPressed: () => _abrir(PantallaProducto(id: p.id)),
                ),
            ],
          ),
        ),
      );
    }

    if (r.pedido != null) {
      extras.add(
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () =>
                _abrir(PantallaDetallePedido(folio: r.pedido!['folio'])),
            child: Text('Ver pedido ${r.pedido!['folio']}'),
          ),
        ),
      );
    }

    if (r.accion == 'abrir_recomendador') {
      extras.add(
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => _abrir(const PantallaFormulario()),
            child: const Text('Ir a Nuevo trabajo'),
          ),
        ),
      );
    }

    if (r.fuentes.isNotEmpty) {
      final f = r.fuentes.first;
      extras.add(
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            'Fuente: ${f['documento']} · ${f['seccion']}',
            style: const TextStyle(fontSize: 12, color: Colores.textoSuave),
          ),
        ),
      );
    }

    extras.add(
      Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Text(
          '${_nombresIntencion[r.intencion] ?? r.intencion} · ${(r.confianza * 100).toStringAsFixed(0)}%',
          style: const TextStyle(fontSize: 11, color: Colores.textoSuave),
        ),
      ),
    );
    return extras;
  }
}
