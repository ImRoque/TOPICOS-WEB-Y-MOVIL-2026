import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Colores de la app: tonos azules claros, estilo One UI de Samsung
// (fondo gris azulado, tarjetas blancas muy redondeadas, sin modo oscuro)
class Colores {
  static const azul = Color(0xFF3E91FF); // color principal
  static const azulOscuro = Color(0xFF1F5FD6);
  static const azulMarino = Color(0xFF0F2A5C);
  static const azulSuave = Color(0xFFE3EEFF);

  static const primario = azul;

  static const fondo = Color(0xFFF2F4F8);
  static const superficie = Color(0xFFEBEFF5);
  static const gris = Color(0xFFE6EAF1);
  static const borde = Color(0xFFE1E6EE);
  static const texto = Color(0xFF11161D);
  static const textoSuave = Color(0xFF687385);
  static const ok = Color(0xFF2E9E78);
  static const no = Color(0xFFC4545F);
}

// Cada cola tiene su tono de azul
const _coloresCola = {
  'express': Color(0xFF1F3FBF),
  'normal': Color(0xFF3E91FF),
  'programada': Color(0xFF0F9EC4),
  'gran_formato': Color(0xFF5B6FD6),
  'no_viable': Color(0xFFC4545F), // unico color que no es azul: es un aviso
};
const _suavesCola = {
  'express': Color(0xFFE0E6FA),
  'normal': Color(0xFFE3EEFF),
  'programada': Color(0xFFDDF3F9),
  'gran_formato': Color(0xFFE6E9FA),
  'no_viable': Color(0xFFFBE6E8),
};

Color colorCola(String cola) => _coloresCola[cola] ?? Colores.azul;

Color colorColaSuave(String cola) => _suavesCola[cola] ?? Colores.azulSuave;

// el tono claro de "normal" se lee mal como letra, se usa uno mas oscuro
Color colorTextoCola(String cola) =>
    cola == 'normal' ? Colores.azulOscuro : colorCola(cola);

// Titulos de cada pantalla (sans limpia)
TextStyle estiloTitulo([double tam = 24]) => GoogleFonts.inter(
  fontSize: tam,
  fontWeight: FontWeight.w700,
  letterSpacing: -0.4,
  color: Colores.texto,
);

// Solo el nombre de la imprenta lleva letra con serifa
TextStyle estiloMarca([double tam = 24]) => GoogleFonts.playfairDisplay(
  fontSize: tam,
  fontWeight: FontWeight.w600,
  color: Colores.texto,
);

// Campo de busqueda en forma de pildora
InputDecoration decoracionBusqueda(
  String hint, {
  Widget? limpiar,
  bool lupa = true,
}) {
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Colores.textoSuave),
    prefixIcon: lupa
        ? const Icon(Icons.search, color: Colores.textoSuave)
        : null,
    suffixIcon: limpiar,
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    border: _bordePildora(Colors.transparent),
    enabledBorder: _bordePildora(Colors.transparent),
    focusedBorder: _bordePildora(Colores.primario, 1.6),
  );
}

OutlineInputBorder _bordePildora(Color color, [double ancho = 1]) =>
    OutlineInputBorder(
      borderRadius: BorderRadius.circular(40),
      borderSide: BorderSide(color: color, width: ancho),
    );

ThemeData temaApp() {
  final esquema =
      ColorScheme.fromSeed(
        seedColor: Colores.primario,
        brightness: Brightness.light,
      ).copyWith(
        primary: Colores.primario,
        onPrimary: Colors.white,
        surface: Colors.white,
        onSurface: Colores.texto,
        surfaceTint: Colors.transparent,
        outline: Colores.borde,
      );

  final bordeCampo = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: Colores.borde),
  );

  const pildora = StadiumBorder();

  return ThemeData(
    useMaterial3: true,
    colorScheme: esquema,
    // Inter para todo el texto
    fontFamily: GoogleFonts.inter().fontFamily,
    scaffoldBackgroundColor: Colores.fondo,
    splashFactory: InkRipple.splashFactory,
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: bordeCampo,
      enabledBorder: bordeCampo,
      focusedBorder: bordeCampo.copyWith(
        borderSide: const BorderSide(color: Colores.primario, width: 1.5),
      ),
      labelStyle: const TextStyle(color: Colores.textoSuave),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Colores.primario,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: pildora,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        textStyle: const TextStyle(fontWeight: FontWeight.w500),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: Colores.texto,
        shape: pildora,
        side: const BorderSide(color: Colores.borde),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        textStyle: const TextStyle(fontWeight: FontWeight.w500),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: Colores.primario,
        shape: pildora,
        textStyle: const TextStyle(fontWeight: FontWeight.w500),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: Colores.texto),
    ),
    chipTheme: ChipThemeData(
      shape: pildora,
      backgroundColor: Colors.white,
      side: BorderSide.none,
      selectedColor: Colores.primario,
      labelStyle: const TextStyle(color: Colores.texto, fontSize: 14),
      secondaryLabelStyle: const TextStyle(color: Colors.white, fontSize: 14),
      padding: const EdgeInsets.symmetric(horizontal: 6),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (estados) =>
            estados.contains(WidgetState.selected) ? Colores.primario : null,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    ),
    sliderTheme: const SliderThemeData(
      activeTrackColor: Colores.primario,
      inactiveTrackColor: Colores.gris,
      thumbColor: Colores.primario,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: Colores.primario,
      linearTrackColor: Colores.gris,
    ),
    dividerTheme: const DividerThemeData(color: Colores.borde, space: 1),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colores.primario,
      contentTextStyle: const TextStyle(color: Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}
