// URL del backend. Se cambia al correr la app, por ejemplo:
// flutter run -d chrome
// flutter run -d emulator-5554 --dart-define=API_BASE=http://10.0.2.2:8000
const apiBase = String.fromEnvironment(
  'API_BASE',
  defaultValue: 'http://127.0.0.1:8000',
);

// Opciones que acepta el backend para los campos de texto
const tamanos = [
  'carta',
  'media_carta',
  'oficio',
  'tabloide',
  'poster',
  'lona',
];
const papeles = ['bond', 'couche', 'opalina', 'adhesivo', 'vinil', 'lona'];
const acabados = ['ninguno', 'corte', 'grapado', 'engargolado', 'laminado'];

const nombresCola = {
  'express': 'Express',
  'normal': 'Normal',
  'programada': 'Programada',
  'gran_formato': 'Gran formato',
  'no_viable': 'No viable',
};

String nombreCola(String cola) => nombresCola[cola] ?? cola;
