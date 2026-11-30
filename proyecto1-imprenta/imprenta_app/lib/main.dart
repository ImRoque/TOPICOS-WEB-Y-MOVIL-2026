import 'package:flutter/material.dart';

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
      // el panel es la pantalla de inicio, desde ahi se abre todo lo demas
      home: const PantallaPanel(),
    );
  }
}
