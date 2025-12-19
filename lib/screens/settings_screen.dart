import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String? _fullName;
  String? _role;

  bool _confirmAttend = true;
  bool _soundEnabled = false;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      _fullName = prefs.getString('full_name') ?? 'Usuario';
      _role = prefs.getString('role') ?? 'N/A';

      _confirmAttend = prefs.getBool('confirm_attend_alert') ?? true;
      _soundEnabled = prefs.getBool('sound_enabled') ?? false;
    });
  }

  Future<void> _saveBool(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      '/login',
      (route) => false,
    );
  }

  String roleLabel(String role) {
    switch (role) {
      case 'elder':
        return 'Adulto mayor';
      case 'volunteer':
        return 'Voluntario';
      case 'relative':
        return 'Familiar';
      default:
        return role;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración'),
        backgroundColor: const Color(0xFF47B24B),
        foregroundColor: Colors.white,
      ),
      backgroundColor: Colors.grey[100],
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          /// =========================
          /// 👤 INFORMACIÓN DEL USUARIO
          /// =========================
          _sectionTitle('Usuario'),
          _infoTile(Icons.person, 'Nombre', _fullName ?? ''),
          _infoTile(Icons.badge, 'Rol', roleLabel(_role ?? '')),

          const SizedBox(height: 24),

          /// =========================
          /// 🔔 PREFERENCIAS
          /// =========================
          _sectionTitle('Preferencias'),

          SwitchListTile(
            value: _confirmAttend,
            title: const Text('Confirmar antes de atender alertas'),
            onChanged: (value) {
              setState(() => _confirmAttend = value);
              _saveBool('confirm_attend_alert', value);
            },
          ),

          SwitchListTile(
            value: _soundEnabled,
            title: const Text('Reproducir sonido en alertas'),
            onChanged: (value) {
              setState(() => _soundEnabled = value);
              _saveBool('sound_enabled', value);
            },
          ),

          const SizedBox(height: 32),

          /// =========================
          /// 🚪 CERRAR SESIÓN
          /// =========================
          ElevatedButton.icon(
            icon: const Icon(Icons.logout),
            label: const Text('Cerrar sesión'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: _logout,
          ),
        ],
      ),
    );
  }

  /// =========================
  /// 🔹 Widgets helpers
  /// =========================

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _infoTile(IconData icon, String label, String value) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey[700]),
      title: Text(label),
      subtitle: Text(value),
    );
  }
}
