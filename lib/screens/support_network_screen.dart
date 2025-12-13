import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class SupportNetworkScreen extends StatefulWidget {
  final int elderId;
  const SupportNetworkScreen({super.key, required this.elderId});

  @override
  State<SupportNetworkScreen> createState() => _SupportNetworkScreenState();
}

class _SupportNetworkScreenState extends State<SupportNetworkScreen> {
  List<dynamic> miembros = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadMembers();
  }

  Future<void> loadMembers() async {
    setState(() => loading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final jwt = prefs.getString('jwt') ?? '';

      final url =
          Uri.parse('http://10.0.2.2:3000/api/relations/elder/${widget.elderId}');
      final res = await http.get(url, headers: {
        'Content-Type': 'application/json',
        if (jwt.isNotEmpty) 'Authorization': 'Bearer $jwt',
      });

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as List<dynamic>;

        // Solo miembros aceptados
        final accepted =
            data.where((e) => e['status'] == 'accepted').toList();

        setState(() {
          miembros = accepted;
          loading = false;
        });
      } else {
        throw Exception('Error cargando relaciones: ${res.body}');
      }
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    const mainGreen = Color(0xFF47B24B);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Red de Apoyo'),
        backgroundColor: mainGreen,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () async {
                  final result = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          AddSupportContactScreen(elderId: widget.elderId),
                    ),
                  );

                  if (result == true) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                            'Solicitud enviada — recuerda refrescar la lista.'),
                      ),
                    );
                    await loadMembers(); // refrescar automáticamente
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: mainGreen),
                child: const Text("Agregar contacto de apoyo"),
              ),
            ),
          ),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : miembros.isEmpty
                    ? const Center(child: Text("No tienes miembros aceptados"))
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: miembros.length,
                        itemBuilder: (context, index) {
                          final m = miembros[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              leading: const CircleAvatar(
                                backgroundColor: Colors.green,
                                child: Icon(Icons.person, color: Colors.white),
                              ),
                              title: Text(m['supporter_name'] ?? 'Usuario'),
                              subtitle: Text(
                                  'Rol: ${m['supporter_role'] ?? "desconocido"}'),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------
// Pantalla de agregar contacto (igual que tu código)
// ------------------------------------------------------------
class AddSupportContactScreen extends StatefulWidget {
  final int elderId;
  const AddSupportContactScreen({super.key, required this.elderId});

  @override
  State<AddSupportContactScreen> createState() =>
      _AddSupportContactScreenState();
}

class _AddSupportContactScreenState extends State<AddSupportContactScreen> {
  final TextEditingController _nationalIdController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  bool _loading = false;

  final String _relationType = 'relative';
  final String _createUrl = 'http://10.0.2.2:3000/api/relations/request';

  Future<String?> _getJwtFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('jwt');
    } catch (_) {
      return null;
    }
  }

  Future<void> _submit() async {
    final nationalId = _nationalIdController.text.trim();
    final optionalName = _nameController.text.trim();

    if (nationalId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Introduce una cédula válida.')),
      );
      return;
    }

    if (widget.elderId <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ID del adulto mayor no válido.')),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      final jwt = await _getJwtFromPrefs();

      final Map<String, dynamic> body = {
        'elder_id': widget.elderId,
        'supporter_national_id': nationalId,
        'relation_type': _relationType,
      };
      if (optionalName.isNotEmpty) {
        body['supporter_name'] = optionalName;
      }

      final headers = {
        'Content-Type': 'application/json',
        if (jwt != null && jwt.isNotEmpty) 'Authorization': 'Bearer $jwt',
      };

      final resp = await http.post(
        Uri.parse(_createUrl),
        headers: headers,
        body: jsonEncode(body),
      );

      if (resp.statusCode == 200 || resp.statusCode == 201) {
        Navigator.pop(context, true);
        return;
      }

      String errText;
      try {
        final parsed = jsonDecode(resp.body);
        errText = parsed['error']?.toString() ?? resp.body.toString();
      } catch (_) {
        errText = resp.body.isNotEmpty ? resp.body : 'Error desconocido';
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $errText')));
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error de conexión: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _nationalIdController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const mainGreen = Color(0xFF47B24B);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Agregar contacto de apoyo'),
        backgroundColor: mainGreen,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              'Agregar colaborador (ID adulto: ${widget.elderId})',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nationalIdController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Cédula del colaborador',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nombre (opcional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 18),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Tipo de relación: Familiar (fijo).',
                style: TextStyle(color: Colors.grey[700]),
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _loading ? null : _submit,
                style: ElevatedButton.styleFrom(backgroundColor: mainGreen),
                child: _loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Enviar solicitud'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
