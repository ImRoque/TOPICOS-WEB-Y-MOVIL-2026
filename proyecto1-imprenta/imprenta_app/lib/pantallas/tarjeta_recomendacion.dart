import 'package:flutter/material.dart';

import '../config.dart';
import '../modelos.dart';
import '../tema.dart';
import 'comunes.dart';

// Widgets que muestran la respuesta del recomendador. Se usan en la pantalla
// de recomendacion y en el detalle del pedido.

class ResultadoPrincipal extends StatelessWidget {
  final Recomendacion r;

  const ResultadoPrincipal(this.r, {super.key});

  @override
  Widget build(BuildContext context) {
    return Bloque(
      titulo: 'Resultado',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Cola recomendada',
              style: TextStyle(color: Colores.textoSuave)),
          Text(nombreCola(r.cola),
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text('Confianza del modelo: ${(r.confianza * 100).toStringAsFixed(1)}%'),
          const SizedBox(height: 4),
          LinearProgressIndicator(value: r.confianza, minHeight: 6),
          const Divider(height: 28),
          Row(
            children: [
              Icon(r.corregido ? Icons.rule : Icons.check,
                  size: 18,
                  color: r.corregido ? Colores.no : Colores.ok),
              const SizedBox(width: 6),
              Text(
                  r.corregido
                      ? 'Corregido por las reglas'
                      : 'Las reglas no cambiaron la sugerencia',
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 6),
          Dato('Sugería el modelo', nombreCola(r.colaModelo)),
          Dato('Motivo', r.motivo),
          if (r.plan != null) ...[
            const Divider(height: 28),
            Dato('Máquina', r.plan!.maquina),
            Dato('Tiempo estimado', '${r.plan!.horasEstimadas} h'),
            Dato('Indicación', r.plan!.indicacion),
          ],
        ],
      ),
    );
  }
}

class RankingColas extends StatelessWidget {
  final Recomendacion r;

  const RankingColas(this.r, {super.key});

  @override
  Widget build(BuildContext context) {
    return Bloque(
      titulo: 'Ranking',
      child: Table(
        columnWidths: const {
          0: FlexColumnWidth(2),
          1: FlexColumnWidth(1),
          2: FlexColumnWidth(3),
        },
        children: [
          const TableRow(children: [
            _Celda('Cola', titulo: true),
            _Celda('Prob.', titulo: true),
            _Celda('Reglas', titulo: true),
          ]),
          for (final op in r.ranking)
            TableRow(children: [
              _Celda(nombreCola(op.cola) + (op.cola == r.cola ? ' *' : '')),
              _Celda('${(op.probabilidad * 100).toStringAsFixed(1)}%'),
              _Celda(op.posible ? 'Permitida' : op.rechazo ?? 'No permitida',
                  color: op.posible ? Colores.ok : Colores.textoSuave),
            ]),
        ],
      ),
    );
  }
}

class _Celda extends StatelessWidget {
  final String texto;
  final bool titulo;
  final Color? color;

  const _Celda(this.texto, {this.titulo = false, this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
      child: Text(texto,
          style: TextStyle(
              fontSize: titulo ? 12 : 14,
              fontWeight: titulo ? FontWeight.w600 : FontWeight.normal,
              color: titulo ? Colores.textoSuave : color)),
    );
  }
}

// Dos columnas en pantalla ancha, una sola en celular
class DosColumnas extends StatelessWidget {
  final Widget izquierda;
  final Widget derecha;

  const DosColumnas({super.key, required this.izquierda, required this.derecha});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      if (c.maxWidth < 760) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [izquierda, const SizedBox(height: 12), derecha],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: izquierda),
          const SizedBox(width: 12),
          Expanded(child: derecha),
        ],
      );
    });
  }
}
