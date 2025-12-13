class Alert {
  final String nombre;
  final String coordenadas;
  final String tipo;
  final String fecha;
  final String hora;
  final bool atendida;

  Alert({
    required this.nombre,
    required this.coordenadas,
    required this.tipo,
    required this.fecha,
    required this.hora,
    required this.atendida,
  });
}

final List<Alert> mockAlerts = [
  Alert(
    nombre: 'Carlos Ramírez',
    coordenadas: '6.1712, -75.6113',
    tipo: 'Caída detectada',
    fecha: '2025-11-05',
    hora: '14:23',
    atendida: false,
  ),
  Alert(
    nombre: 'María López',
    coordenadas: '6.1750, -75.6120',
    tipo: 'Emergencia médica',
    fecha: '2025-11-04',
    hora: '09:45',
    atendida: true,
  ),
  Alert(
    nombre: 'José Gómez',
    coordenadas: '6.1705, -75.6087',
    tipo: 'Pérdida de conexión',
    fecha: '2025-11-03',
    hora: '22:10',
    atendida: true,
  ),
  Alert(
    nombre: 'Ana Torres',
    coordenadas: '6.1720, -75.6100',
    tipo: 'Botón de pánico activado',
    fecha: '2025-11-02',
    hora: '18:55',
    atendida: false,
  ),
];
