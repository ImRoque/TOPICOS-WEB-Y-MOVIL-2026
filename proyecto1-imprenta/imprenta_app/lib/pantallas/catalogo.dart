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
        TextField(
          controller: _busqueda,
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _buscar(),
          decoration: decoracionBusqueda(
            'Buscar en el catálogo',
            limpiar: IconButton(
              tooltip: 'Limpiar',
              icon: const Icon(Icons.close, size: 20),
              onPressed: () {
                _busqueda.clear();
                _buscar();
              },
            ),
          ),
        ),
        const SizedBox(height: 18),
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
          spacing: 8,
          runSpacing: 8,
          children: [
            _filtro('Todos', null),
            for (final c in categorias) _filtro(c, c),
          ],
        ),
        const SizedBox(height: 22),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 230,
            mainAxisExtent: 250,
            crossAxisSpacing: 20,
            mainAxisSpacing: 22,
          ),
          itemCount: lista.length,
          itemBuilder: (context, i) => _TarjetaProducto(lista[i]),
        ),
      ],
    );
  }

  Widget _filtro(String texto, String? valor) {
    final activo = _categoria == valor;
    return ChoiceChip(
      label: Text(texto),
      selected: activo,
      selectedColor: Colores.azul,
      onSelected: (_) => setState(() => _categoria = valor),
      showCheckmark: false,
      labelStyle: TextStyle(
        color: activo ? Colors.white : Colores.texto,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}

// Foto con esquinas redondeadas y el texto debajo, sin borde
class _TarjetaProducto extends StatelessWidget {
  final Producto p;

  const _TarjetaProducto(this.p);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => PantallaProducto(id: p.id)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              height: 160,
              width: double.infinity,
              child: ImagenProducto(p.clave),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            p.nombre,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              Expanded(
                child: Text(
                  p.categoria,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colores.textoSuave,
                    fontSize: 13,
                  ),
                ),
              ),
              Text(
                '\$${p.precioUnitario.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
