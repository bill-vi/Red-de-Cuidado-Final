import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/relations_service.dart';

class CollaborationRequestsScreen extends StatefulWidget {
  const CollaborationRequestsScreen({super.key});

  @override
  State<CollaborationRequestsScreen> createState() =>
      _CollaborationRequestsScreenState();
}

class _CollaborationRequestsScreenState
    extends State<CollaborationRequestsScreen> {
  List<dynamic> solicitudes = [];
  bool loading = true;
  int? _userId;

  @override
  void initState() {
    super.initState();
    _loadUserIdAndRequests();
  }

  Future<void> _loadUserIdAndRequests() async {
    setState(() => loading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt('userId');

      debugPrint('Current userId from SharedPreferences: $userId'); // DEBUG

      if (userId == null) {
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/login');
        return;
      }

      _userId = userId;

      await loadRequests();
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error cargando usuario: $e")));
    }
  }

  Future<void> loadRequests() async {
    if (_userId == null) return;

    setState(() => loading = true);
    try {
      // Traemos todas las relaciones
      final data = await RelationsService.getRelations(elderId: 0);

      debugPrint('Todas las relaciones desde el servicio: $data'); // DEBUG

      // Filtramos solo las solicitudes pendientes dirigidas a este voluntario
      final pending = data.where((e) =>
          e["status"] == "pending" && e["supporter_id"] == _userId).toList();

      debugPrint('Solicitudes filtradas para este userId ($_userId): $pending'); // DEBUG

      setState(() {
        solicitudes = pending;
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error cargando solicitudes: $e")),
      );
    }
  }

  Future<void> aceptar(int id) async {
    final ok = await RelationsService.accept(id);
    if (ok) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Solicitud aceptada")));
      await loadRequests();
    }
  }

  Future<void> rechazar(int id) async {
    final ok = await RelationsService.reject(id);
    if (ok) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Solicitud rechazada")));
      await loadRequests();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Solicitudes de colaboración"),
        backgroundColor: const Color(0xFF47B24B),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : solicitudes.isEmpty
              ? const Center(child: Text("No tienes solicitudes pendientes"))
              : ListView.builder(
                  itemCount: solicitudes.length,
                  itemBuilder: (context, index) {
                    final s = solicitudes[index];
                    return Card(
                      margin: const EdgeInsets.all(15),
                      child: Padding(
                        padding: const EdgeInsets.all(15),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s["elder_name"] ?? "Adulto Mayor",
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              "Rol: ${s["elder_role"] ?? "desconocido"}",
                              style: const TextStyle(fontSize: 15),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton(
                                  onPressed: () => rechazar(s["id"]),
                                  child: const Text(
                                    "Rechazar",
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ),
                                ElevatedButton(
                                  onPressed: () => aceptar(s["id"]),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF47B24B),
                                  ),
                                  child: const Text("Aceptar"),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
