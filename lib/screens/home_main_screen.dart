import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'collaboration_network_screen.dart';
import '../widgets/custom_app_bar.dart';
import 'alerts_history_screen.dart';

class HomeMainScreen extends StatefulWidget {
  final String nombre;

  const HomeMainScreen({super.key, required this.nombre});

  @override
  State<HomeMainScreen> createState() => _HomeMainScreenState();
}

class _HomeMainScreenState extends State<HomeMainScreen> {
  int? _userId;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt('userId');

      if (userId == null) {
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/login');
        return;
      }

      setState(() {
        _userId = userId;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  Future<void> _logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
    } catch (_) {}
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final List<Map<String, dynamic>> opciones = [
      {
        'titulo': 'Historial de Alertas',
        'icono': Icons.history,
        'color': const Color(0xFF3094E4),
        'accion': () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AlertsHistoryScreen(),
            ),
          );
        },
      },
      {
        'titulo': 'Red de Colaboración',
        'icono': Icons.people,
        'color': const Color(0xFF47B24B),
        'accion': () {
          if (_userId == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('No se encontró el ID del usuario.')),
            );
            return;
          }
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CollaborationNetworkScreen(),
            ),
          );
        },
      },
      {
        'titulo': 'Notificaciones',
        'icono': Icons.notifications,
        'color': const Color(0xFFED7E2F),
        'accion': () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Funcionalidad: Notificaciones')),
          );
        },
      },
      {
        'titulo': 'Configuración',
        'icono': Icons.settings,
        'color': const Color(0xFFDE4343),
        'accion': () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Funcionalidad: Configuración')),
          );
        },
      },
    ];

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: CustomAppBar(title: 'Panel Principal', onLogout: _logout),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hola, ${widget.nombre}',
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tu panel principal',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
              const SizedBox(height: 30),
              Expanded(
                child: GridView.builder(
                  itemCount: opciones.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.0,
                  ),
                  itemBuilder: (context, index) {
                    final item = opciones[index];
                    return GestureDetector(
                      onTap: item['accion'],
                      child: Container(
                        decoration: BoxDecoration(
                          color: item['color'],
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 5,
                              offset: const Offset(2, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(item['icono'], color: Colors.white, size: 48),
                            const SizedBox(height: 12),
                            Text(
                              item['titulo'],
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
