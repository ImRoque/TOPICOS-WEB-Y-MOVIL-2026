import 'package:flutter/material.dart';

import '../tema.dart';
import 'catalogo.dart';
import 'comunes.dart';
import 'chat.dart';
import 'formulario.dart';
import 'pedidos.dart';

// Version para celular: tres secciones con una barra flotante abajo
class NavegacionMovil extends StatefulWidget {
  const NavegacionMovil({super.key});

  @override
  State<NavegacionMovil> createState() => _NavegacionMovilState();
}

class _Seccion {
  final String nombre;
  final IconData icono;
  final IconData iconoActivo;
  final Color color; // color del icono y el nombre cuando esta activa
  const _Seccion(this.nombre, this.icono, this.iconoActivo, this.color);
}

// las tres secciones de la barra
const _secciones = [
  _Seccion(
    'Productos',
    Icons.grid_view_outlined,
    Icons.grid_view_rounded,
    Colores.azulOscuro,
  ),
  _Seccion(
    'Pedidos',
    Icons.receipt_long_outlined,
    Icons.receipt_long,
    Colores.azulOscuro,
  ),
  _Seccion(
    'Asistente',
    Icons.chat_bubble_outline,
    Icons.chat_bubble,
    Colores.azulOscuro,
  ),
];

class _NavegacionMovilState extends State<NavegacionMovil> {
  int _actual = 0;

  // cada seccion tiene su propio Navigator para que la barra se quede
  // visible al abrir un producto o un pedido
  final _navegadores = List.generate(
    _secciones.length,
    (_) => GlobalKey<NavigatorState>(),
  );

  void _cambiar(int i) {
    if (i == _actual) {
      // tocar la seccion donde ya estas regresa a su pantalla principal
      _navegadores[i].currentState?.popUntil((r) => r.isFirst);
    }
    setState(() => _actual = i);
  }

  Widget _inicio(int i) {
    switch (i) {
      case 0:
        return const PantallaProductos();
      case 1:
        return const PantallaPedidos();
      default:
        return const PantallaChat(autoenfocar: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // el contenido pasa por detras de la barra para que se vea flotando encima
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _actual,
          children: [
            for (var i = 0; i < _secciones.length; i++)
              Navigator(
                key: _navegadores[i],
                onGenerateRoute: (_) =>
                    MaterialPageRoute(builder: (_) => _inicio(i)),
              ),
          ],
        ),
      ),
      // la barra va en bottomNavigationBar para que no tape el contenido
      bottomNavigationBar: _BarraFlotante(actual: _actual, alCambiar: _cambiar),
    );
  }
}

class _BarraFlotante extends StatelessWidget {
  final int actual;
  final ValueChanged<int> alCambiar;

  const _BarraFlotante({required this.actual, required this.alCambiar});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
        child: Container(
          height: 64,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(40),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              for (var i = 0; i < _secciones.length; i++)
                Expanded(
                  // la seccion activa ocupa mas ancho, con animacion
                  flex: i == actual ? 5 : 3,
                  child: _ItemBarra(
                    seccion: _secciones[i],
                    activo: i == actual,
                    alTocar: () => alCambiar(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ItemBarra extends StatelessWidget {
  final _Seccion seccion;
  final bool activo;
  final VoidCallback alTocar;

  const _ItemBarra({
    required this.seccion,
    required this.activo,
    required this.alTocar,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: activo,
      label: seccion.nombre,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: alTocar,
        // la pildora oscura aparece y se expande con el nombre
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: activo ? Colores.azulSuave : Colors.transparent,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    activo ? seccion.iconoActivo : seccion.icono,
                    key: ValueKey(activo),
                    size: 22,
                    color: activo ? seccion.color : Colores.textoSuave,
                  ),
                ),
                // el nombre se abre hacia la derecha solo en la activa
                Flexible(
                  child: AnimatedSize(
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOutCubic,
                    child: activo
                        ? Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: Text(
                              seccion.nombre,
                              maxLines: 1,
                              softWrap: false,
                              overflow: TextOverflow.clip,
                              style: TextStyle(
                                color: seccion.color,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          )
                        : const SizedBox(width: 0),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Primera seccion en celular: logo, catalogo y burbuja de nuevo trabajo
class PantallaProductos extends StatelessWidget {
  const PantallaProductos({super.key});

  @override
  Widget build(BuildContext context) {
    // alto que ocupa la barra flotante de abajo
    final barra = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      // burbuja abajo a la derecha, justo arriba de la barra
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: barra),
        child: FloatingActionButton(
          tooltip: 'Nuevo trabajo',
          backgroundColor: Colores.primario,
          foregroundColor: Colors.white,
          shape: const CircleBorder(),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PantallaFormulario()),
          ),
          child: const Icon(Icons.add, size: 28),
        ),
      ),
      body: ListView(
        // el espacio de abajo evita que la barra y la burbuja tapen el final
        padding: EdgeInsets.fromLTRB(20, 16, 20, 96 + barra),
        children: [
          const Logo(tam: 38),
          const SizedBox(height: 22),
          const CatalogoVista(),
        ],
      ),
    );
  }
}
