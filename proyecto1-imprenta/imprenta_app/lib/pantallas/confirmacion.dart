import 'package:flutter/material.dart';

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
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            16 + MediaQuery.paddingOf(context).bottom,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(
                      child: CircleAvatar(
                        radius: 28,
                        backgroundColor: Colores.azulSuave,
                        child: Icon(
                          Icons.check_rounded,
                          size: 32,
                          color: Colores.azul,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Pedido registrado',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: Colores.azulSuave,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'Folio',
                            style: TextStyle(color: Colores.textoSuave),
                          ),
                          SelectableText(
                            pedido.folio,
                            style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1,
                              color: Colores.azul,
                            ),
                          ),
                          BotonCopiarFolio(pedido.folio),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Dato('Cliente', pedido.cliente),
                    Dato('Producto', pedido.producto ?? 'Trabajo libre'),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          const SizedBox(
                            width: 130,
                            child: Text(
                              'Cola',
                              style: TextStyle(color: Colores.textoSuave),
                            ),
                          ),
                          ChipCola(pedido.cola),
                        ],
                      ),
                    ),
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
