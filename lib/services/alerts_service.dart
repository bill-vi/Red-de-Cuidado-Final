import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/alert.dart';

class AlertService {
  static const String _baseUrl = 'http://10.0.2.2:3000/api/alerts';

  /// Obtener ubicación actual
  static Future<Position?> getCurrentLocation() async {
    final status = await Permission.location.request();
    if (!status.isGranted) return null;

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  /// Enviar alerta al backend
  static Future<bool> sendAlert({
    required int elderId,
    required String alertType,
    required String message,
  }) async {
    try {
      final position = await getCurrentLocation();
      final coordinates = position != null
          ? {'latitude': position.latitude, 'longitude': position.longitude}
          : null;

      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'user_id': elderId,
          'alert_type': alertType,
          'coordinates': coordinates,
          'message': message,
        }),
      );

      return response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  /// Obtener todas las alertas del backend
  static Future<List<Alert>> getAlerts() async {
    try {
      final response = await http.get(Uri.parse(_baseUrl));
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Alert.fromJson(json)).toList();
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }
}
