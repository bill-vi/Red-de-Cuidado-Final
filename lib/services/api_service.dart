import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = "http://192.168.0.10:3000"; // <-- CAMBIA ESTA IP POR LA DE TU PC

  /// Buscar usuario por cédula (national_id)
  Future<Map<String, dynamic>?> getUserByNationalId(String nationalId) async {
    final url = Uri.parse("$baseUrl/users/by-national-id/$nationalId");

    final response = await http.get(url);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    if (response.statusCode == 404) {
      return null; // No existe el usuario
    }

    throw Exception("Error buscando usuario");
  }

  /// Crear relación (colaborador o familiar)
  Future<bool> createRelation({
    required int elderId,
    required int supporterId,
    required String relationType,
  }) async {
    final url = Uri.parse("$baseUrl/relations");

    final body = {
      "elder_id": elderId,
      "supporter_id": supporterId,
      "relation_type": relationType,
    };

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(body),
    );

    return response.statusCode == 201;
  }
}
