import 'package:flutter/material.dart';
import 'collaboration_requests_screen.dart';
import '../services/relations_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CollaborationNetworkScreen extends StatefulWidget {
  const CollaborationNetworkScreen({super.key});

  @override
  State<CollaborationNetworkScreen> createState() =>
      _CollaborationNetworkScreenState();
}

class _CollaborationNetworkScreenState
    extends State<CollaborationNetworkScreen> {
  List<dynamic> miembros = [];
  bool loading = true;
  int? _userId;

  @override
  void initState() {
    super.initState();
    _loadUserId();
  }

  Future<void> _loadUserId() async {
    final prefs = await SharedPreferences.getInstance();

    // Obtenemos userId de SharedPreferences (int)
    final userId = prefs.getInt('userId');
    if (userId == null) {
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }

    debugPrint('Current userId: $userId');

    setState(() {
      _userId = userId;
    });

    await loadMembers();
  }

  Future<void> loadMembers() async {
    if (_userId == null) return;

    setState(() => loading = true);
    try {
      // Llamada al servicio para traer adultos mayores relacionados con el voluntario
      final data = await RelationsService.getRelationsBySupporter(_userId!);

      debugPrint('Todas las relaciones desde el servicio: $data');

      // Filtramos solo relaciones aceptadas
      final accepted = data.where((e) => e["status"] == "accepted").toList();

      setState(() {
        miembros = accepted;
        loading = false;
      });

      debugPrint('Miembros filtrados: $miembros');
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error cargando miembros: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Red de Colaboración"),
        backgroundColor: const Color(0xFF47B24B),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const CollaborationRequestsScreen(),
            ),
          ).then((_) => loadMembers()); // recargar cuando se vuelva
        },
        label: const Text("Ver solicitudes"),
        icon: const Icon(Icons.mail),
        backgroundColor: const Color(0xFF47B24B),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : miembros.isEmpty
              ? const Center(
                  child: Text("No tienes adultos mayores en tu red"))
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
                        title: Text(m["elder_name"] ?? "Adulto Mayor"),
                        subtitle: const Text("Rol: Adulto Mayor"),
                      ),
                    );
                  },
                ),
    );
  }
}
