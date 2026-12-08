import 'package:flutter/material.dart';

import 'pantallas/navegacion_movil.dart';
import 'pantallas/panel.dart';
import 'tema.dart';

void main() {
  runApp(const ImprentaApp());
}

class ImprentaApp extends StatelessWidget {
  const ImprentaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PapePrint',
      debugShowCheckedModeBanner: false,
      theme: temaApp(),
      // con SelectionArea se puede seleccionar y copiar el texto de toda la app;
      // necesita un Overlay arriba, por eso se envuelve en uno propio
      builder: (context, child) => Overlay(
        initialEntries: [
          OverlayEntry(builder: (_) => SelectionArea(child: child!)),
        ],
      ),
      home: const Inicio(),
    );
  }
}

// En pantalla ancha se muestra el panel; en celular, las tres secciones
// con la barra flotante
class Inicio extends StatelessWidget {
  const Inicio({super.key});

  @override
  Widget build(BuildContext context) {
    final esCelular = MediaQuery.sizeOf(context).width < 700;
    return esCelular ? const NavegacionMovil() : const PantallaPanel();
  }
}
