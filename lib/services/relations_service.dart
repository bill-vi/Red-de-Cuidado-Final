import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;

class RelationsService {
  static const String baseUrl = "http://10.0.2.2:3000/api/relations";

  /// Obtener relaciones de un adulto mayor o todas si elderId es null o 0
  static Future<List<dynamic>> getRelations({int? elderId}) async {
    final url = (elderId != null && elderId > 0)
        ? Uri.parse("$baseUrl/elder/$elderId")
        : Uri.parse("$baseUrl"); // Trae todas si no hay elderId

    log("GET → $url");

    final res = await http.get(url);

    log("Código de respuesta: ${res.statusCode}");
    log("Respuesta: ${res.body}");

    if (res.statusCode == 200) {
      try {
        final decoded = jsonDecode(res.body);
        log("Decodificado: $decoded");
        return decoded;
      } catch (e) {
        log("Error al decodificar JSON: $e");
        throw Exception("JSON inválido recibido del servidor.");
      }
    } else {
      throw Exception("Error al obtener solicitudes: ${res.body}");
    }
  }

  /// Obtener relaciones de un voluntario (supporter)
  static Future<List<dynamic>> getRelationsBySupporter(int supporterId) async {
    final url = Uri.parse("$baseUrl/supporter/$supporterId"); // Nuevo endpoint
    log("GET → $url");

    final res = await http.get(url);

    log("Código de respuesta: ${res.statusCode}");
    log("Respuesta: ${res.body}");

    if (res.statusCode == 200) {
      try {
        final decoded = jsonDecode(res.body);
        log("Decodificado: $decoded");
        return decoded;
      } catch (e) {
        log("Error al decodificar JSON: $e");
        throw Exception("JSON inválido recibido del servidor.");
      }
    } else {
      throw Exception("Error al obtener relaciones: ${res.body}");
    }
  }

  static Future<bool> accept(int relationId) async {
    final url = Uri.parse("$baseUrl/$relationId");
    log("PUT (aceptar) → $url");

    final res = await http.put(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"status": "accepted"}),
    );

    log("Respuesta aceptar: ${res.statusCode} → ${res.body}");
    return res.statusCode == 200;
  }

  static Future<bool> reject(int relationId) async {
    final url = Uri.parse("$baseUrl/$relationId");
    log("PUT (rechazar) → $url");

    final res = await http.put(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"status": "rejected"}),
    );

    log("Respuesta rechazar: ${res.statusCode} → ${res.body}");
    return res.statusCode == 200;
  }
}
