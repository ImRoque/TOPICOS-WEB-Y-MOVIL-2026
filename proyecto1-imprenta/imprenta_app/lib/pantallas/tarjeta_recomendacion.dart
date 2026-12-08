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
          // la cola elegida en grande y con el color de su cola
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: colorColaSuave(r.cola),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  r.viable ? 'Cola recomendada' : 'Resultado de la evaluación',
                  style: const TextStyle(color: Colores.textoSuave),
                ),
                Text(
                  nombreCola(r.cola),
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                    color: colorTextoCola(r.cola),
                  ),
                ),
                if (r.viable) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Confianza del modelo: ${(r.confianza * 100).toStringAsFixed(1)}%',
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: r.confianza,
                      minHeight: 8,
                      color: colorCola(r.cola),
                      backgroundColor: Colors.white,
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 8),
                  const Text('Ninguna cola puede hacer este trabajo.'),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Icon(
                !r.viable
                    ? Icons.block
                    : r.corregido
                    ? Icons.rule
                    : Icons.check,
                size: 18,
                color: r.corregido || !r.viable ? Colores.no : Colores.ok,
              ),
              const SizedBox(width: 6),
              Text(
                !r.viable
                    ? 'Rechazado por las reglas'
                    : r.corregido
                    ? 'Corregido por las reglas'
                    : 'Las reglas no cambiaron la sugerencia',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          // la regla solo aparece cuando cambio la recomendacion: son las colas
          // que el modelo puso antes de la elegida y que no se pudieron usar
          if (r.corregido || !r.viable) ...[
            const SizedBox(height: 6),
            Dato('Sugería el modelo', nombreCola(r.colaModelo)),
            for (final op in r.ranking.takeWhile((o) => !o.posible))
              Dato(
                r.viable ? 'Regla' : nombreCola(op.cola),
                op.rechazo ?? 'No disponible',
              ),
          ],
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
        columnWidths: const {0: FlexColumnWidth(2), 1: FlexColumnWidth(1)},
        children: [
          const TableRow(
            children: [
              _Celda('Cola', titulo: true),
              _Celda('Prob.', titulo: true),
            ],
          ),
          for (final op in r.ranking)
            TableRow(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 6,
                    horizontal: 2,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: colorCola(op.cola),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          nombreCola(op.cola) + (op.cola == r.cola ? ' *' : ''),
                          style: TextStyle(
                            fontWeight: op.cola == r.cola
                                ? FontWeight.w700
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                _Celda('${(op.probabilidad * 100).toStringAsFixed(1)}%'),
              ],
            ),
        ],
      ),
    );
  }
}

class _Celda extends StatelessWidget {
  final String texto;
  final bool titulo;

  const _Celda(this.texto, {this.titulo = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
      child: Text(
        texto,
        style: TextStyle(
          fontSize: titulo ? 12 : 14,
          fontWeight: titulo ? FontWeight.w600 : FontWeight.normal,
          color: titulo ? Colores.textoSuave : null,
        ),
      ),
    );
  }
}

// Dos columnas en pantalla ancha, una sola en celular
class DosColumnas extends StatelessWidget {
  final Widget izquierda;
  final Widget derecha;

  const DosColumnas({
    super.key,
    required this.izquierda,
    required this.derecha,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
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
      },
    );
  }
}
