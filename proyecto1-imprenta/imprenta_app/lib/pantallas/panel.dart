import 'package:flutter/material.dart';

import '../api.dart';
import '../modelos.dart';
import '../tema.dart';
import 'catalogo.dart';
import 'chat.dart';
import 'comunes.dart';
import 'formulario.dart';
import 'pedidos.dart';

// Pantalla de inicio: catalogo a la izquierda y ultimos pedidos a la derecha
class PantallaPanel extends StatefulWidget {
  const PantallaPanel({super.key});

  @override
  State<PantallaPanel> createState() => _PantallaPanelState();
}

class _PantallaPanelState extends State<PantallaPanel> {
  late Future<List<Pedido>> _pedidos;

  @override
  void initState() {
    super.initState();
    _pedidos = api.pedidos();
    pedidosCambiaron.addListener(_recargar);
  }

  @override
  void dispose() {
    pedidosCambiaron.removeListener(_recargar);
    super.dispose();
  }

  void _recargar() {
    setState(() {
      _pedidos = api.pedidos();
    });
  }

  void _abrir(Widget pantalla) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => pantalla));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          children: [
            Contenido(
              anchoMaximo: 1260,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _banda(),
                  const SizedBox(height: 28),
                  LayoutBuilder(
                    builder: (context, c) {
                      if (c.maxWidth < 850) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _historial(),
                            const SizedBox(height: 32),
                            const CatalogoVista(),
                          ],
                        );
                      }
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Expanded(child: CatalogoVista()),
                          const SizedBox(width: 40),
                          SizedBox(width: 340, child: _historial()),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Parte de arriba: logo y los dos botones principales
  Widget _banda() {
    final botones = Wrap(
      spacing: 12,
      runSpacing: 10,
      children: [
        OutlinedButton.icon(
          onPressed: () => _abrir(const PantallaChat()),
          style: OutlinedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: Colores.azulOscuro,
            side: BorderSide.none,
          ),
          icon: const Icon(Icons.chat_bubble_outline, size: 18),
          label: const Text('Preguntar al asistente'),
        ),
        FilledButton.icon(
          onPressed: () => _abrir(const PantallaFormulario()),
          icon: const Icon(Icons.add, size: 20),
          label: const Text('Nuevo trabajo'),
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth < 700) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [const Logo(), const SizedBox(height: 16), botones],
          );
        }
        return Row(children: [const Logo(tam: 52), const Spacer(), botones]);
      },
    );
  }

  // Tarjeta blanca con los ultimos pedidos
  Widget _historial() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Últimos pedidos',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colores.texto,
                  ),
                ),
              ),
              IconButton(
                onPressed: _recargar,
                tooltip: 'Recargar',
                icon: const Icon(Icons.refresh, size: 20),
              ),
            ],
          ),
          FutureBuilder<List<Pedido>>(
            future: _pedidos,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Cargando();
              }
              if (snap.hasError) {
                return MensajeError(snap.error!, reintentar: _recargar);
              }
              final pedidos = snap.data!;
              if (pedidos.isEmpty) {
                return const MensajeVacio('No hay pedidos');
              }
              return Column(
                children: [
                  for (final p in pedidos.take(6))
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () =>
                          _abrir(PantallaDetallePedido(folio: p.folio)),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 9,
                          horizontal: 0,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.cliente,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    '${p.folio} · ${fechaCorta(p.creado)}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colores.textoSuave,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            ChipCola(p.cola),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => _abrir(const PantallaPedidos()),
              child: const Text('Ver todos los pedidos'),
            ),
          ),
        ],
      ),
    );
  }
}
