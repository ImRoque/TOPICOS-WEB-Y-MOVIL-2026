import 'package:flutter/services.dart';
import 'package:flutter/material.dart';

import '../api.dart';
import '../config.dart';
import '../tema.dart';

// Widgets que se repiten en varias pantallas

// Limita el ancho del contenido para que en pantallas grandes no se estire
class Contenido extends StatelessWidget {
  final Widget child;
  final double anchoMaximo;

  const Contenido({super.key, required this.child, this.anchoMaximo = 1100});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: anchoMaximo),
        child: child,
      ),
    );
  }
}

// Titulo grande de cada pantalla, con flecha para regresar si se puede
class Encabezado extends StatelessWidget {
  final String titulo;
  final List<Widget> acciones;

  const Encabezado(this.titulo, {super.key, this.acciones = const []});

  @override
  Widget build(BuildContext context) {
    final puedeRegresar = Navigator.of(context).canPop();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Row(
        children: [
          if (puedeRegresar)
            IconButton(
              tooltip: 'Regresar',
              onPressed: () => Navigator.pop(context),
              style: IconButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colores.texto,
              ),
              icon: const Icon(Icons.arrow_back, size: 20),
            ),
          SizedBox(width: puedeRegresar ? 14 : 0),
          Expanded(child: Text(titulo, style: estiloTitulo(28))),
          ...acciones,
        ],
      ),
    );
  }
}

class Cargando extends StatelessWidget {
  const Cargando({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(40),
        child: CircularProgressIndicator(),
      ),
    );
  }
}

class MensajeError extends StatelessWidget {
  final Object error;
  final VoidCallback? reintentar;

  const MensajeError(this.error, {super.key, this.reintentar});

  @override
  Widget build(BuildContext context) {
    final sinConexion =
        error is! ApiException || (error as ApiException).sinConexion;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              sinConexion ? Icons.cloud_off : Icons.search_off,
              size: 40,
              color: Colores.textoSuave,
            ),
            const SizedBox(height: 12),
            Text('$error', textAlign: TextAlign.center),
            if (reintentar != null) ...[
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: reintentar,
                child: const Text('Reintentar'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class MensajeVacio extends StatelessWidget {
  final String mensaje;

  const MensajeVacio(this.mensaje, {super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(mensaje, style: const TextStyle(color: Colores.textoSuave)),
      ),
    );
  }
}

void mostrarError(BuildContext context, Object error) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$error')));
}

class Dato extends StatelessWidget {
  final String etiqueta;
  final String valor;

  const Dato(this.etiqueta, this.valor, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              etiqueta,
              style: const TextStyle(color: Colores.textoSuave),
            ),
          ),
          Expanded(child: Text(valor)),
        ],
      ),
    );
  }
}

// Etiqueta gris con el nombre de la cola
class ChipCola extends StatelessWidget {
  final String cola;

  const ChipCola(this.cola, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: colorColaSuave(cola),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: colorCola(cola),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            nombreCola(cola),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: colorTextoCola(cola),
            ),
          ),
        ],
      ),
    );
  }
}

// Tarjeta con titulo para agrupar campos o datos
class Bloque extends StatelessWidget {
  final String titulo;
  final Widget child;

  const Bloque({super.key, required this.titulo, required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              titulo,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Colores.texto,
              ),
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

// Logo y nombre de la imprenta
class Logo extends StatelessWidget {
  final double tam;

  const Logo({super.key, this.tam = 44});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset('assets/logo/logo_256.png', width: tam, height: tam),
        const SizedBox(width: 10),
        Text('PapePrint', style: estiloMarca(tam * 0.62)),
      ],
    );
  }
}

// Foto del producto guardada en assets/productos/<clave>.jpg
class ImagenProducto extends StatelessWidget {
  final String clave;

  const ImagenProducto(this.clave, {super.key});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/productos/$clave.jpg',
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => Container(
        color: Colores.gris,
        alignment: Alignment.center,
        child: const Icon(Icons.image_outlined, color: Colores.textoSuave),
      ),
    );
  }
}

String fechaCorta(DateTime f) {
  String dos(int n) => n.toString().padLeft(2, '0');
  return '${dos(f.day)}/${dos(f.month)}/${f.year} ${dos(f.hour)}:${dos(f.minute)}';
}

// Copia el folio al portapapeles con un toque
class BotonCopiarFolio extends StatelessWidget {
  final String folio;

  const BotonCopiarFolio(this.folio, {super.key});

  Future<void> _copiar(BuildContext context) async {
    final avisos = ScaffoldMessenger.of(context);
    var texto = 'Folio $folio copiado';
    try {
      await Clipboard.setData(ClipboardData(text: folio));
    } on PlatformException {
      texto = 'No se pudo copiar el folio';
    }
    avisos
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(texto), duration: const Duration(seconds: 2)),
      );
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Copiar folio',
      visualDensity: VisualDensity.compact,
      color: Colores.primario,
      onPressed: () => _copiar(context),
      icon: const Icon(Icons.copy_rounded, size: 18),
    );
  }
}
