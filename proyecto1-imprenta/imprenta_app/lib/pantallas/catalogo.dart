import 'package:flutter/material.dart';

import '../api.dart';
import '../modelos.dart';
import '../tema.dart';
import 'comunes.dart';
import 'producto.dart';

// Catalogo con busqueda y filtro por categoria. Se muestra dentro del panel.
class CatalogoVista extends StatefulWidget {
  const CatalogoVista({super.key});

  @override
  State<CatalogoVista> createState() => _CatalogoVistaState();
}

class _CatalogoVistaState extends State<CatalogoVista> {
  final _busqueda = TextEditingController();
  late Future<List<Producto>> _productos;
  String? _categoria;

  @override
  void initState() {
    super.initState();
    _productos = api.productos();
  }

  @override
  void dispose() {
    _busqueda.dispose();
    super.dispose();
  }

  void _buscar() {
    setState(() {
      _categoria = null;
      _productos = api.productos(busqueda: _busqueda.text.trim());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Catálogo', style: estiloTitulo(20)),
        const SizedBox(height: 10),
        TextField(
          controller: _busqueda,
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _buscar(),
          decoration: InputDecoration(
            hintText: 'Buscar producto',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: IconButton(
              tooltip: 'Limpiar',
              icon: const Icon(Icons.clear),
              onPressed: () {
                _busqueda.clear();
                _buscar();
              },
            ),
          ),
        ),
        const SizedBox(height: 10),
        FutureBuilder<List<Producto>>(
          future: _productos,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Cargando();
            }
            if (snap.hasError) {
              return MensajeError(snap.error!, reintentar: _buscar);
            }
            return _contenido(snap.data!);
          },
        ),
      ],
    );
  }

  Widget _contenido(List<Producto> todos) {
    if (todos.isEmpty) {
      return const MensajeVacio('No se encontraron productos');
    }
    final categorias = todos.map((p) => p.categoria).toSet().toList()..sort();
    final lista = _categoria == null
        ? todos
        : todos.where((p) => p.categoria == _categoria).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            _filtro('Todos', null),
            for (final c in categorias) _filtro(c, c),
          ],
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 220,
            mainAxisExtent: 230,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemCount: lista.length,
          itemBuilder: (context, i) => _TarjetaProducto(lista[i]),
        ),
      ],
    );
  }

  Widget _filtro(String texto, String? valor) {
    return ChoiceChip(
      label: Text(texto),
      selected: _categoria == valor,
      onSelected: (_) => setState(() => _categoria = valor),
      showCheckmark: false,
    );
  }
}

class _TarjetaProducto extends StatelessWidget {
  final Producto p;

  const _TarjetaProducto(this.p);

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => PantallaProducto(id: p.id)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: 130, child: ImagenProducto(p.clave)),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.nombre,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    const Spacer(),
                    Text(
                        '${p.categoria} · \$${p.precioUnitario.toStringAsFixed(2)}',
                        style: const TextStyle(
                            color: Colores.textoSuave, fontSize: 13)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
