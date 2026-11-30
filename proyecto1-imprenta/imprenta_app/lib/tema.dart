import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Colores de la app: grises y un solo azul para botones y seleccion
class Colores {
  static const primario = Color(0xFF3E5C76);
  static const fondo = Color(0xFFF3F4F6);
  static const borde = Color(0xFFDADDE1);
  static const texto = Color(0xFF24292F);
  static const textoSuave = Color(0xFF6E7781);
  static const gris = Color(0xFFE9EBEE);
  static const ok = Color(0xFF4A7C59);
  static const no = Color(0xFFA34747);
}

// Estilo para los titulos de cada pantalla
TextStyle estiloTitulo([double tam = 24]) => GoogleFonts.playfairDisplay(
    fontSize: tam, fontWeight: FontWeight.w600, color: Colores.texto);

ThemeData temaApp() {
  final esquema = ColorScheme.fromSeed(seedColor: Colores.primario).copyWith(
    primary: Colores.primario,
    onPrimary: Colors.white,
    surface: Colors.white,
    onSurface: Colores.texto,
  );

  final bordeCampo = OutlineInputBorder(
    borderRadius: BorderRadius.circular(6),
    borderSide: const BorderSide(color: Colores.borde),
  );

  // Lato para todo el texto; los titulos usan Playfair Display (estiloTitulo)
  return ThemeData(
    useMaterial3: true,
    colorScheme: esquema,
    fontFamily: GoogleFonts.lato().fontFamily,
    scaffoldBackgroundColor: Colores.fondo,
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: Colores.borde),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      isDense: true,
      border: bordeCampo,
      enabledBorder: bordeCampo,
      focusedBorder: bordeCampo.copyWith(
          borderSide: const BorderSide(color: Colores.primario, width: 1.5)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
    ),
    dividerTheme: const DividerThemeData(color: Colores.borde),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
