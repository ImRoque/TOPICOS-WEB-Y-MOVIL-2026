import 'package:flutter/material.dart';

import '../api.dart';
import '../config.dart';
import '../modelos.dart';
import '../tema.dart';
import 'catalogo.dart';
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
    final lateral = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _historial(),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: () => _abrir(const PantallaFormulario()),
          icon: const Icon(Icons.add),
          label: const Text('Nuevo trabajo'),
        ),
      ],
    );

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Contenido(
            anchoMaximo: 1250,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Padding(
                  padding: EdgeInsets.only(bottom: 20),
                  child: Logo(),
                ),
                LayoutBuilder(builder: (context, c) {
                  if (c.maxWidth < 850) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        lateral,
                        const SizedBox(height: 24),
                        const CatalogoVista(),
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Expanded(child: CatalogoVista()),
                      const SizedBox(width: 20),
                      SizedBox(width: 330, child: lateral),
                    ],
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _historial() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text('Últimos pedidos', style: estiloTitulo(18))),
                IconButton(
                    onPressed: _recargar,
                    tooltip: 'Recargar',
                    icon: const Icon(Icons.refresh, size: 20)),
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
                      ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text('${p.folio}  ${p.cliente}'),
                        subtitle: Text(fechaCorta(p.creado)),
                        trailing: Text(nombreCola(p.cola)),
                        onTap: () =>
                            _abrir(PantallaDetallePedido(folio: p.folio)),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 6),
            OutlinedButton(
              onPressed: () => _abrir(const PantallaPedidos()),
              child: const Text('Ver todos los pedidos'),
            ),
          ],
        ),
      ),
    );
  }
}
