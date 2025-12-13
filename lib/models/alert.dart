class Alert {
  final int id;
  final int deviceId;
  final int userId;
  final String tipo;
  final String coordenadas;
  final DateTime eventTime;
  final String message;
  final String status;

  Alert({
    required this.id,
    required this.deviceId,
    required this.userId,
    required this.tipo,
    required this.coordenadas,
    required this.eventTime,
    required this.message,
    required this.status,
  });

  factory Alert.fromJson(Map<String, dynamic> json) {
    return Alert(
      id: json['id'],
      deviceId: json['device_id'],
      userId: json['user_id'],
      tipo: json['alert_type'],
      coordenadas: json['coordinates'],
      eventTime: DateTime.parse(json['event_time']),
      message: json['message'],
      status: json['status'],
    );
  }

  // Para que tu UI funcione:
  String get nombre => message; // Puedes cambiarlo por el nombre del usuario más adelante

  String get fecha =>
      '${eventTime.day}/${eventTime.month}/${eventTime.year}';

  String get hora =>
      '${eventTime.hour.toString().padLeft(2, '0')}:${eventTime.minute.toString().padLeft(2, '0')}';

  bool get atendida => status == 'resolved';
}
