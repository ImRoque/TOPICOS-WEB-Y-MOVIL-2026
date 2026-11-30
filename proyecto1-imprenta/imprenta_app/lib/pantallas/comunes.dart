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

// Titulo de cada pantalla, con flecha para regresar si se puede
class Encabezado extends StatelessWidget {
  final String titulo;
  final List<Widget> acciones;

  const Encabezado(this.titulo, {super.key, this.acciones = const []});

  @override
  Widget build(BuildContext context) {
    final puedeRegresar = Navigator.of(context).canPop();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Row(
        children: [
          if (puedeRegresar)
            IconButton(
              tooltip: 'Regresar',
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back),
            ),
          const SizedBox(width: 4),
          Expanded(child: Text(titulo, style: estiloTitulo())),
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
            Icon(sinConexion ? Icons.cloud_off : Icons.search_off,
                size: 40, color: Colores.textoSuave),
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
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('$error')),
  );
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
            child: Text(etiqueta,
                style: const TextStyle(color: Colores.textoSuave)),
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colores.gris,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(nombreCola(cola),
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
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
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(titulo,
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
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
        Text('PapePrint', style: estiloTitulo(tam * 0.62)),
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
