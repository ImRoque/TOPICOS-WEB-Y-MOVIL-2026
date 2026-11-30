import 'package:flutter/material.dart';

import '../config.dart';
import '../modelos.dart';
import '../tema.dart';
import 'comunes.dart';

class PantallaConfirmacion extends StatelessWidget {
  final Pedido pedido;

  const PantallaConfirmacion({super.key, required this.pedido});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('Pedido registrado',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 16),
                    const Text('Folio',
                        style: TextStyle(color: Colores.textoSuave)),
                    SelectableText(pedido.folio,
                        style: const TextStyle(
                            fontSize: 28, fontWeight: FontWeight.w600)),
                    const Divider(height: 28),
                    Dato('Cliente', pedido.cliente),
                    Dato('Producto', pedido.producto ?? 'Trabajo libre'),
                    Dato('Cola', nombreCola(pedido.cola)),
                    Dato('Estado', pedido.estado),
                    if (pedido.recomendacion?.corregido == true)
                      Dato('Nota', 'La cola fue ajustada por las reglas'),
                    const SizedBox(height: 20),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton(
                        onPressed: () =>
                            Navigator.popUntil(context, (ruta) => ruta.isFirst),
                        child: const Text('Terminar'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
