import 'package:flutter/material.dart';

import '../api.dart';
import '../modelos.dart';
import 'comunes.dart';
import 'formulario.dart';

class PantallaProducto extends StatefulWidget {
  final int id;

  const PantallaProducto({super.key, required this.id});

  @override
  State<PantallaProducto> createState() => _PantallaProductoState();
}

class _PantallaProductoState extends State<PantallaProducto> {
  late Future<Producto> _producto;

  @override
  void initState() {
    super.initState();
    _producto = api.producto(widget.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<Producto>(
        future: _producto,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Cargando();
          }
          if (snap.hasError) {
            return Column(
              children: [
                const Encabezado('Producto'),
                Expanded(
                  child: MensajeError(
                    snap.error!,
                    reintentar: () => setState(() {
                      _producto = api.producto(widget.id);
                    }),
                  ),
                ),
              ],
            );
          }
          return _detalle(snap.data!);
        },
      ),
    );
  }

  Widget _detalle(Producto p) {
    return ListView(
      children: [
        Contenido(
          anchoMaximo: 700,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Encabezado(p.nombre),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(height: 320, child: ImagenProducto(p.clave)),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if ((p.descripcion ?? '').isNotEmpty) ...[
                              Text(p.descripcion!),
                              const Divider(height: 24),
                            ],
                            Dato('Clave', p.clave),
                            Dato('Categoría', p.categoria),
                            Dato(
                              'Tamaño',
                              (p.tamano ?? '-').replaceAll('_', ' '),
                            ),
                            Dato('Papel', '${p.tipoPapel} ${p.gramaje} g'),
                            Dato(
                              'Color',
                              p.aColor == true ? 'Sí' : 'Blanco y negro',
                            ),
                            Dato('Acabado', p.acabado ?? '-'),
                            Dato(
                              'Precio',
                              '\$${p.precioUnitario.toStringAsFixed(2)}',
                            ),
                            const SizedBox(height: 16),
                            Align(
                              alignment: Alignment.centerRight,
                              child: FilledButton(
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        PantallaFormulario(producto: p),
                                  ),
                                ),
                                child: const Text('Pedir'),
                              ),
                            ),
                          ],
                        ),
                      ),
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
