import 'package:flutter/material.dart';
import '../widgets/custom_app_bar.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class AddSupportContactScreen extends StatefulWidget {
  final int elderId; // viene de la pantalla de adulto mayor
  const AddSupportContactScreen({super.key, this.elderId = 1});

  @override
  State<AddSupportContactScreen> createState() => _AddSupportContactScreenState();
}

class _AddSupportContactScreenState extends State<AddSupportContactScreen> {
  final TextEditingController cedulaController = TextEditingController();

  String _relationType = "relative";
  bool _loading = false;

  // Tu endpoint real
  final String _baseUrl = "http://10.0.2.2:3000/api/relations/request";

  Future<void> _enviarSolicitud() async {
    final cedula = cedulaController.text.trim();

    if (cedula.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Ingresa la cédula del usuario.")),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      final res = await http.post(
        Uri.parse(_baseUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "elder_id": widget.elderId,
          "supporter_national_id": cedula,
          "relation_type": _relationType,
        }),
      );

      setState(() => _loading = false);

      if (res.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Solicitud enviada correctamente")),
        );
        Navigator.pop(context, true);
        return;
      }

      // Leer error del backend
      final body = res.body.isNotEmpty
          ? jsonDecode(res.body)
          : {"error": "Error desconocido"};

      final err = body["error"] ?? "Error desconocido";

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $err")),
      );
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error de conexión: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const mainGreen = Color(0xFF47B24B);

    return Scaffold(
      appBar: const CustomAppBar(title: "Agregar colaborador"),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Añadir familiar o colaborador",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            /// CÉDULA
            TextField(
              controller: cedulaController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Cédula del usuario",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 16),

            /// RELATION TYPE
            Row(
              children: [
                const Text("Tipo de relación:", style: TextStyle(fontSize: 16)),
                const SizedBox(width: 12),
                DropdownButton<String>(
                  value: _relationType,
                  items: const [
                    DropdownMenuItem(
                        value: "relative", child: Text("Familiar")),
                    DropdownMenuItem(
                        value: "volunteer", child: Text("Voluntario")),
                  ],
                  onChanged: (v) =>
                      setState(() => _relationType = v ?? "relative"),
                ),
              ],
            ),
            const SizedBox(height: 28),

            /// BOTÓN
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _enviarSolicitud,
                style: ElevatedButton.styleFrom(
                  backgroundColor: mainGreen,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "Enviar solicitud",
                        style: TextStyle(fontSize: 18, color: Colors.white),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
