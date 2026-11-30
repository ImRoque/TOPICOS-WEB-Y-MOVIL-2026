import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api.dart';
import '../config.dart';
import '../modelos.dart';
import 'comunes.dart';
import 'recomendacion.dart';

class PantallaFormulario extends StatefulWidget {
  final Producto? producto;

  const PantallaFormulario({super.key, this.producto});

  @override
  State<PantallaFormulario> createState() => _PantallaFormularioState();
}

class _PantallaFormularioState extends State<PantallaFormulario> {
  final _form = GlobalKey<FormState>();
  late Trabajo _trabajo;
  bool _enviando = false;

  @override
  void initState() {
    super.initState();
    _trabajo = widget.producto != null
        ? Trabajo.desdeProducto(widget.producto!)
        : Trabajo();
  }

  Future<void> _recomendar() async {
    if (!_form.currentState!.validate()) return;
    _form.currentState!.save();

    setState(() => _enviando = true);
    try {
      final resultado = await api.recomendar(_trabajo);
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PantallaRecomendacion(
            trabajo: _trabajo,
            producto: widget.producto,
            resultado: resultado,
          ),
        ),
      );
    } catch (e) {
      if (mounted) mostrarError(context, e);
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  Widget _numero(String etiqueta, int inicial, void Function(int) guardar) {
    return TextFormField(
      initialValue: '$inicial',
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: InputDecoration(labelText: etiqueta),
      validator: (v) {
        final n = int.tryParse(v ?? '');
        if (n == null || n < 1) return 'Debe ser mayor a 0';
        return null;
      },
      onSaved: (v) => guardar(int.parse(v!)),
    );
  }

  Widget _lista(String etiqueta, List<String> opciones, String inicial,
      void Function(String) cambiar) {
    return DropdownButtonFormField<String>(
      initialValue: inicial,
      decoration: InputDecoration(labelText: etiqueta),
      items: [
        for (final o in opciones)
          DropdownMenuItem(value: o, child: Text(o.replaceAll('_', ' '))),
      ],
      onChanged: (v) => cambiar(v!),
    );
  }

  // acomoda los campos en columnas segun el ancho
  Widget _rejilla(List<Widget> campos) {
    return LayoutBuilder(builder: (context, c) {
      final columnas = c.maxWidth > 600 ? 3 : (c.maxWidth > 400 ? 2 : 1);
      final ancho = (c.maxWidth - 12 * (columnas - 1)) / columnas;
      return Wrap(
        spacing: 12,
        runSpacing: 14,
        children: [for (final w in campos) SizedBox(width: ancho, child: w)],
      );
    });
  }

  Widget _casilla(String titulo, bool valor, ValueChanged<bool> cambiar) {
    return CheckboxListTile(
      title: Text(titulo),
      value: valor,
      dense: true,
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      onChanged: (v) => setState(() => cambiar(v ?? false)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = _trabajo;
    return Scaffold(
      body: Form(
        key: _form,
        child: ListView(
          children: [
            Contenido(
              anchoMaximo: 800,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Encabezado(widget.producto?.nombre ?? 'Nuevo trabajo'),
                  if (_enviando) const LinearProgressIndicator(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _rejilla([
                              _numero('Tiraje (copias)', t.tiraje,
                                  (v) => t.tiraje = v),
                              _numero('Páginas por copia', t.paginas,
                                  (v) => t.paginas = v),
                              _numero('Horas para la entrega', t.horasEntrega,
                                  (v) => t.horasEntrega = v),
                              _lista('Tamaño', tamanos, t.tamano,
                                  (v) => t.tamano = v),
                              _lista('Tipo de papel', papeles, t.tipoPapel,
                                  (v) => t.tipoPapel = v),
                              _numero('Gramaje (g)', t.gramaje,
                                  (v) => t.gramaje = v),
                              _lista('Acabado', acabados, t.acabado,
                                  (v) => t.acabado = v),
                            ]),
                            const SizedBox(height: 12),
                            _rejilla([
                              _casilla('A color', t.aColor,
                                  (v) => t.aColor = v),
                              _casilla('Doble cara', t.dobleCara,
                                  (v) => t.dobleCara = v),
                              _casilla('Cliente frecuente', t.clienteFrecuente,
                                  (v) => t.clienteFrecuente = v),
                            ]),
                            const SizedBox(height: 8),
                            Text('Carga del taller: ${t.cargaTaller}%'),
                            Slider(
                              value: t.cargaTaller.toDouble(),
                              min: 0,
                              max: 100,
                              divisions: 20,
                              label: '${t.cargaTaller}%',
                              onChanged: (v) =>
                                  setState(() => t.cargaTaller = v.round()),
                            ),
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: FilledButton(
                                onPressed: _enviando ? null : _recomendar,
                                child: Text(_enviando
                                    ? 'Consultando...'
                                    : 'Recomendar cola'),
                              ),
                            ),
                          ],
                        ),
                      ),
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
}
