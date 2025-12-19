import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'collaboration_requests_screen.dart';
import '../services/relations_service.dart';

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
    try {
      final prefs = await SharedPreferences.getInstance();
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
    } catch (e) {
      debugPrint('Error cargando userId: $e');
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  Future<void> loadMembers() async {
    if (_userId == null) return;

    setState(() {
      loading = true;
    });

    try {
      final List<dynamic> data =
          await RelationsService.getRelationsBySupporter(_userId!);

      debugPrint('Relaciones recibidas: $data');

      final List<dynamic> accepted =
          data.where((e) => e["status"] == "accepted").toList();

      setState(() {
        miembros = accepted;
        loading = false;
      });

      debugPrint('Miembros aceptados: $miembros');
    } catch (e) {
      debugPrint('Error cargando miembros: $e');

      setState(() {
        miembros = [];
        loading = false;
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No tienes adultos mayores en tu red todavía'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Red de Colaboración'),
        backgroundColor: const Color(0xFF47B24B),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF47B24B),
        icon: const Icon(Icons.mail),
        label: const Text('Ver solicitudes'),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const CollaborationRequestsScreen(),
            ),
          ).then((_) => loadMembers());
        },
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : miembros.isEmpty
              ? const Center(
                  child: Text(
                    'No tienes adultos mayores en tu red',
                    style: TextStyle(fontSize: 16),
                  ),
                )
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
                        title: Text(
                          m["elder_name"] ?? 'Adulto Mayor',
                        ),
                        subtitle: const Text('Rol: Adulto Mayor'),
                      ),
                    );
                  },
                ),
    );
  }
}
