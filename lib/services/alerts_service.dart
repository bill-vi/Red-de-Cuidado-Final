import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/alert.dart';

class AlertService {
  static const String _baseUrl = 'http://10.0.2.2:3000/api/alerts';

  /// ============================
  /// 🔹 Enviar alerta (JWT obligatorio)
  /// ============================
  static Future<bool> sendAlert({
    required String alertType,
    required String message,
    double? latitude,
    double? longitude,
    double? accuracy,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jwt = prefs.getString('jwt');

      if (jwt == null) {
        print('[AlertService] ❌ JWT no encontrado');
        return false;
      }

      final body = {
        'alert_type': alertType,
        'message': message,
        if (latitude != null && longitude != null)
          'coordinates': {
            'latitude': latitude,
            'longitude': longitude,
            if (accuracy != null) 'accuracy': accuracy,
          },
      };

      print('[AlertService] 📤 Enviando alerta: $body');

      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $jwt',
        },
        body: jsonEncode(body),
      );

      print(
        '[AlertService] 📥 Respuesta enviar alerta: '
        '${response.statusCode} → ${response.body}',
      );

      return response.statusCode == 201;
    } catch (e) {
      print('[AlertService] ❌ Error enviando alerta: $e');
      return false;
    }
  }

  /// ============================
  /// 🔹 Obtener historial de alertas (usuario autenticado)
  /// ============================
  static Future<List<Alert>> getAlerts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jwt = prefs.getString('jwt');

      if (jwt == null) {
        print('[AlertService] ❌ JWT no encontrado al pedir alertas');
        return [];
      }

      print('[AlertService] 📡 Solicitando historial de alertas');

      final response = await http.get(
        Uri.parse(_baseUrl),
        headers: {'Authorization': 'Bearer $jwt'},
      );

      print(
        '[AlertService] 📥 Respuesta historial: '
        '${response.statusCode} → ${response.body}',
      );

      if (response.statusCode != 200) {
        return [];
      }

      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Alert.fromJson(json)).toList();
    } catch (e) {
      print('[AlertService] ❌ Error obteniendo alertas: $e');
      return [];
    }
  }

  static Future<bool> attendAlert(int alertId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jwt = prefs.getString('jwt');

      if (jwt == null) return false;

      final response = await http.put(
        Uri.parse('$_baseUrl/$alertId/attend'),
        headers: {
          'Authorization': 'Bearer $jwt',
          'Content-Type': 'application/json',
        },
      );

      return response.statusCode == 200;
    } catch (e) {
      print('[AlertService] Error atendiendo alerta: $e');
      return false;
    }
  }

  static Future<bool> resolveAlert(int alertId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jwt = prefs.getString('jwt');

      if (jwt == null) return false;

      final response = await http.put(
        Uri.parse('$_baseUrl/$alertId/resolve'),
        headers: {
          'Authorization': 'Bearer $jwt',
          'Content-Type': 'application/json',
        },
      );

      return response.statusCode == 200;
    } catch (e) {
      print('[AlertService] Error resolviendo alerta: $e');
      return false;
    }
  }
}
