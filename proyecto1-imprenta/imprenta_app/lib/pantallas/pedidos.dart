import 'dart:async';

import 'package:flutter/material.dart';

import '../api.dart';
import '../config.dart';
import '../modelos.dart';
import '../tema.dart';
import 'comunes.dart';
import 'tarjeta_recomendacion.dart';

class PantallaPedidos extends StatefulWidget {
  const PantallaPedidos({super.key});

  @override
  State<PantallaPedidos> createState() => _PantallaPedidosState();
}

class _PantallaPedidosState extends State<PantallaPedidos> {
  final _busqueda = TextEditingController();
  late Future<List<Pedido>> _pedidos;
  Timer? _espera;
  String? _cola; // filtro por cola, null = todas

  @override
  void initState() {
    super.initState();
    _pedidos = api.pedidos();
    pedidosCambiaron.addListener(_recargar);
  }

  @override
  void dispose() {
    pedidosCambiaron.removeListener(_recargar);
    _espera?.cancel();
    _busqueda.dispose();
    super.dispose();
  }

  void _recargar() {
    setState(() {
      _pedidos = api.pedidos(busqueda: _busqueda.text.trim(), cola: _cola);
    });
  }

  // busca mientras se escribe, esperando un momento para no llamar al
  // servidor en cada tecla
  void _alEscribir(String _) {
    _espera?.cancel();
    _espera = Timer(const Duration(milliseconds: 400), _recargar);
  }

  void _abrir(String folio) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PantallaDetallePedido(folio: folio)),
    );
  }

  // chips para ver solo los pedidos de una cola
  Widget _filtrosCola() {
    const colas = ['express', 'normal', 'programada', 'gran_formato'];
    Widget chip(String texto, String? valor) {
      final activo = _cola == valor;
      return ChoiceChip(
        label: Text(texto),
        selected: activo,
        showCheckmark: false,
        selectedColor: valor == null ? Colores.azul : colorCola(valor),
        labelStyle: TextStyle(
          color: activo ? Colors.white : Colores.texto,
          fontWeight: FontWeight.w500,
        ),
        onSelected: (_) {
          _cola = valor;
          _recargar();
        },
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            chip('Todas', null),
            for (final c in colas) chip(nombreCola(c), c),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Contenido(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Encabezado(
              'Pedidos',
              acciones: [
                IconButton(
                  onPressed: _recargar,
                  tooltip: 'Recargar',
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: _busqueda,
                onChanged: _alEscribir,
                onSubmitted: (_) => _recargar(),
                textInputAction: TextInputAction.search,
                decoration: decoracionBusqueda(
                  'Buscar por folio, cliente o producto',
                  limpiar: IconButton(
                    tooltip: 'Limpiar',
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () {
                      _busqueda.clear();
                      _recargar();
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            _filtrosCola(),
            const SizedBox(height: 14),
            Expanded(
              child: FutureBuilder<List<Pedido>>(
                future: _pedidos,
                builder: (context, snap) {
                  if (snap.connectionState != ConnectionState.done) {
                    return const Cargando();
                  }
                  if (snap.hasError) {
                    return MensajeError(snap.error!, reintentar: _recargar);
                  }
                  final lista = snap.data!;
                  if (lista.isEmpty) {
                    return MensajeVacio(
                      _busqueda.text.isEmpty && _cola == null
                          ? 'No hay pedidos'
                          : 'Sin resultados',
                    );
                  }
                  return SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      0,
                      20,
                      20 + MediaQuery.paddingOf(context).bottom,
                    ),
                    child: LayoutBuilder(
                      builder: (context, c) {
                        final ancho = c.maxWidth >= 760;
                        return Column(
                          children: [
                            if (ancho) const _FilaTitulos(),
                            for (final p in lista)
                              ancho
                                  ? _FilaPedido(
                                      p,
                                      alTocar: () => _abrir(p.folio),
                                    )
                                  : _ElementoPedido(
                                      p,
                                      alTocar: () => _abrir(p.folio),
                                    ),
                          ],
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const _estiloTitulo = TextStyle(
  fontSize: 13,
  fontWeight: FontWeight.w500,
  color: Colores.textoSuave,
);

class _FilaTitulos extends StatelessWidget {
  const _FilaTitulos();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Row(
        children: [
          Expanded(flex: 2, child: Text('Folio', style: _estiloTitulo)),
          Expanded(flex: 3, child: Text('Cliente', style: _estiloTitulo)),
          Expanded(flex: 3, child: Text('Producto', style: _estiloTitulo)),
          Expanded(flex: 2, child: Text('Cola', style: _estiloTitulo)),
          Expanded(flex: 2, child: Text('Fecha', style: _estiloTitulo)),
        ],
      ),
    );
  }
}

class _FilaPedido extends StatelessWidget {
  final Pedido p;
  final VoidCallback alTocar;

  const _FilaPedido(this.p, {required this.alTocar});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: alTocar,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Colores.borde)),
        ),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      p.folio,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ),
                  BotonCopiarFolio(p.folio),
                ],
              ),
            ),
            Expanded(flex: 3, child: Text(p.cliente)),
            Expanded(
              flex: 3,
              child: Text(
                p.producto ?? 'Trabajo libre',
                style: const TextStyle(color: Colores.textoSuave),
              ),
            ),
            Expanded(
              flex: 2,
              child: Align(
                alignment: Alignment.centerLeft,
                child: ChipCola(p.cola),
              ),
            ),
            Expanded(
              flex: 2,
              child: Text(
                fechaCorta(p.creado),
                style: const TextStyle(color: Colores.textoSuave),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ElementoPedido extends StatelessWidget {
  final Pedido p;
  final VoidCallback alTocar;

  const _ElementoPedido(this.p, {required this.alTocar});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: alTocar,
      title: Row(children: [Text(p.folio), BotonCopiarFolio(p.folio)]),
      subtitle: Text(
        '${p.cliente}\n${p.producto ?? 'Trabajo libre'} · ${fechaCorta(p.creado)}',
      ),
      trailing: ChipCola(p.cola),
    );
  }
}

// Consulta un pedido con GET /imprenta/pedidos/<folio>/
class PantallaDetallePedido extends StatefulWidget {
  final String folio;

  const PantallaDetallePedido({super.key, required this.folio});

  @override
  State<PantallaDetallePedido> createState() => _PantallaDetallePedidoState();
}

class _PantallaDetallePedidoState extends State<PantallaDetallePedido> {
  late final Future<Pedido> _pedido = api.pedidoPorFolio(widget.folio);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<Pedido>(
        future: _pedido,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Cargando();
          }
          if (snap.hasError) {
            return Column(
              children: [
                Encabezado('Pedido ${widget.folio.toUpperCase()}'),
                Expanded(child: MensajeError(snap.error!)),
              ],
            );
          }
          return _detalle(snap.data!);
        },
      ),
    );
  }

  Widget _detalle(Pedido p) {
    final t = p.trabajo ?? {};
    String si(dynamic v) => v == 1 ? 'Sí' : 'No';
    final datos = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Bloque(
          titulo: 'Pedido',
          child: Column(
            children: [
              Dato('Cliente', p.cliente),
              Dato('Producto', p.producto ?? 'Trabajo libre'),
              Dato('Estado', p.estado),
              Dato('Registrado', fechaCorta(p.creado)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Bloque(
          titulo: 'Trabajo',
          child: Column(
            children: [
              Dato('Tiraje', '${t['tiraje']} copias de ${t['paginas']} pág.'),
              Dato(
                'Papel',
                '${'${t['tamano']}'.replaceAll('_', ' ')} · ${t['tipo_papel']} ${t['gramaje']} g',
              ),
              Dato('Acabado', '${t['acabado']}'),
              Dato('A color', si(t['a_color'])),
              Dato('Doble cara', si(t['doble_cara'])),
              Dato('Entrega en', '${t['horas_entrega']} horas'),
              Dato('Carga del taller', '${t['carga_taller']}%'),
              Dato('Cliente frecuente', si(t['cliente_frecuente'])),
            ],
          ),
        ),
      ],
    );

    return ListView(
      children: [
        Contenido(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Encabezado(
                'Pedido ${p.folio}',
                acciones: [BotonCopiarFolio(p.folio)],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                child: DosColumnas(
                  izquierda: datos,
                  derecha: p.recomendacion == null
                      ? const SizedBox()
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ResultadoPrincipal(p.recomendacion!),
                            const SizedBox(height: 16),
                            RankingColas(p.recomendacion!),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
