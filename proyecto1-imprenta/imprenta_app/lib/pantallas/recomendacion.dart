import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api.dart';
import '../modelos.dart';
import 'comunes.dart';
import 'confirmacion.dart';
import 'tarjeta_recomendacion.dart';

class PantallaRecomendacion extends StatefulWidget {
  final Trabajo trabajo;
  final Producto? producto;
  final Recomendacion resultado;

  const PantallaRecomendacion({
    super.key,
    required this.trabajo,
    required this.resultado,
    this.producto,
  });

  @override
  State<PantallaRecomendacion> createState() => _PantallaRecomendacionState();
}

class _PantallaRecomendacionState extends State<PantallaRecomendacion> {
  final _cliente = TextEditingController();
  bool _enviando = false;

  @override
  void dispose() {
    _cliente.dispose();
    super.dispose();
  }

  Future<void> _confirmar() async {
    if (_cliente.text.trim().isEmpty) {
      mostrarError(context, 'Escribe el nombre del cliente');
      return;
    }
    setState(() => _enviando = true);
    try {
      final pedido = await api.registrarPedido(
        _cliente.text.trim(),
        widget.producto?.id,
        widget.trabajo,
      );
      if (!mounted) return;
      // se reemplaza la pantalla para que no se pueda regresar y registrar dos veces
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => PantallaConfirmacion(pedido: pedido)),
      );
    } catch (e) {
      if (mounted) mostrarError(context, e);
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.trabajo;
    final registro = Bloque(
      titulo: 'Registrar pedido',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Dato('Producto', widget.producto?.nombre ?? 'Trabajo libre'),
          Dato(
            'Trabajo',
            '${t.tiraje} copias · ${t.paginas} pág. · ${t.dobleCara ? 'doble cara' : 'una cara'}',
          ),
          Dato(
            'Papel',
            '${t.tamano.replaceAll('_', ' ')} · ${t.tipoPapel} ${t.gramaje} g',
          ),
          Dato('Entrega en', '${t.horasEntrega} horas'),
          const SizedBox(height: 16),
          TextField(
            controller: _cliente,
            onSubmitted: (_) => _confirmar(),
            keyboardType: TextInputType.name,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            inputFormatters: [LengthLimitingTextInputFormatter(60)],
            decoration: const InputDecoration(labelText: 'Nombre del cliente'),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton(
              onPressed: _enviando ? null : _confirmar,
              child: Text(_enviando ? 'Guardando...' : 'Confirmar pedido'),
            ),
          ),
        ],
      ),
    );

    // si ninguna cola puede hacer el trabajo no hay nada que confirmar
    final noViable = Bloque(
      titulo: 'Pedido no disponible',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Este trabajo no se puede realizar con esos datos, por eso no se '
            'puede confirmar ni crear el pedido. Cambia el tiempo de entrega '
            'o el tamaño del trabajo y vuelve a evaluarlo.',
            style: TextStyle(height: 1.4),
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cambiar datos'),
            ),
          ),
        ],
      ),
    );

    return Scaffold(
      body: ListView(
        children: [
          Contenido(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Encabezado('Recomendación'),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  child: DosColumnas(
                    izquierda: ResultadoPrincipal(widget.resultado),
                    derecha: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        RankingColas(widget.resultado),
                        const SizedBox(height: 12),
                        widget.resultado.viable ? registro : noViable,
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
