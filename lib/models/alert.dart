class Alert {
  final int id;
  final int userId;
  final String tipo;
  final String mensaje;
  final String coordenadas;
  final String fecha;
  final String hora;

  /// 🔹 Estado real desde backend: pending | in_progress | resolved
  final String status;

  /// 🔹 ID del voluntario que atiende (opcional)
  final int? attendedBy;

  /// 🔹 Nombre del voluntario que atiende (opcional)
  final String? attendedByName;

  Alert({
    required this.id,
    required this.userId,
    required this.tipo,
    required this.mensaje,
    required this.coordenadas,
    required this.fecha,
    required this.hora,
    required this.status,
    this.attendedBy,
    this.attendedByName,
  });

  factory Alert.fromJson(Map<String, dynamic> json) {
    final DateTime eventTime =
        DateTime.tryParse(json['event_time'] ?? '') ?? DateTime.now();

    String coords = '';
    if (json['coordinates'] != null) {
      coords = json['coordinates'].toString();
    }

    return Alert(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      tipo: json['alert_type'] ?? 'unknown',
      mensaje: json['message'] ?? '',
      coordenadas: coords,
      fecha:
          '${eventTime.day.toString().padLeft(2, '0')}/'
          '${eventTime.month.toString().padLeft(2, '0')}/'
          '${eventTime.year}',
      hora:
          '${eventTime.hour.toString().padLeft(2, '0')}:'
          '${eventTime.minute.toString().padLeft(2, '0')}',
      status: json['status'] ?? 'pending',
      attendedBy: json['attended_by'],
      attendedByName: json['attended_by_name'],
    );
  }

  /// ===========================
  /// 🔹 Getters útiles para UI
  /// ===========================

  bool get pendiente => status == 'pending';

  bool get enProceso => status == 'in_progress';

  bool get atendida => status == 'resolved';
}
