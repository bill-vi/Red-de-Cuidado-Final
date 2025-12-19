import 'package:flutter/material.dart';

import '../widgets/custom_app_bar.dart';
import 'support_network_screen.dart';
import './login_screen.dart';

import '../services/alerts_service.dart';
import '../services/location_service.dart';

class HomeElderScreen extends StatefulWidget {
  final String nombre;
  final int elderId;

  const HomeElderScreen({
    super.key,
    required this.nombre,
    required this.elderId,
  });

  @override
  State<HomeElderScreen> createState() => _HomeElderScreenState();
}

class _HomeElderScreenState extends State<HomeElderScreen> {
  String _mapAlertType(String tipo) {
    switch (tipo) {
      case 'Emergencia médica':
        return 'medical';
      case 'Caída o accidente':
        return 'fall';
      case 'Necesito asistencia':
        return 'social';
      case 'Contactar familiar':
        return 'social';
      default:
        return 'other';
    }
  }

  @override
  Widget build(BuildContext context) {
    const mainGreen = Color(0xFF47B24B);
    const red = Color(0xFFDE4343);
    const orange = Color(0xFFED7E2F);
    const blue = Color(0xFF3094E4);

    return Scaffold(
      appBar: const CustomAppBar(title: 'Red de Cuidado Itagüí'),
      drawer: _buildDrawer(mainGreen),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Buen día, ${widget.nombre}',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              '¿Necesitas ayuda?',
              style: TextStyle(fontSize: 20, color: Colors.black54),
            ),
            const SizedBox(height: 30),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  _alertButton(
                    context,
                    red,
                    Icons.emergency,
                    'Emergencia médica',
                  ),
                  _alertButton(
                    context,
                    orange,
                    Icons.warning,
                    'Caída o accidente',
                  ),
                  _alertButton(
                    context,
                    blue,
                    Icons.local_police,
                    'Necesito asistencia',
                  ),
                  _alertButton(
                    context,
                    mainGreen,
                    Icons.call,
                    'Contactar familiar',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _supportNetworkButton(mainGreen),
            const SizedBox(height: 18),
            const Center(
              child: Text(
                'Notificaremos a tu familia o a un voluntario según lo que elijas.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.black87,
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Drawer _buildDrawer(Color mainGreen) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: mainGreen),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.account_circle, color: Colors.white, size: 64),
                const SizedBox(height: 10),
                Text(
                  widget.nombre,
                  style: const TextStyle(color: Colors.white, fontSize: 20),
                ),
                const Text(
                  'Adulto Mayor',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('Inicio'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('Historial de alertas'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Configuración'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Cerrar sesión'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/login',
                (route) => false,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _alertButton(
    BuildContext context,
    Color color,
    IconData icon,
    String label,
  ) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        padding: const EdgeInsets.all(20),
      ),
      onPressed: () => _confirmAlert(context, label),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 55, color: Colors.white),
          const SizedBox(height: 12),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 17),
          ),
        ],
      ),
    );
  }

  Widget _supportNetworkButton(Color mainGreen) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        icon: const Icon(Icons.group, color: Colors.white, size: 26),
        label: const Text(
          "Mi red de apoyo",
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: mainGreen,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  SupportNetworkScreen(elderId: widget.elderId),
            ),
          );
        },
      ),
    );
  }

  void _confirmAlert(BuildContext context, String tipo) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Confirmar alerta',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          content: Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  size: 60,
                  color: Colors.orange,
                ),
                const SizedBox(height: 16),
                Text(
                  '¿Deseas enviar la alerta de "$tipo"?',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 18),
                ),
              ],
            ),
          ),
          actionsAlignment: MainAxisAlignment.spaceEvenly,
          actionsPadding: const EdgeInsets.symmetric(vertical: 12),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey.shade400,
                minimumSize: const Size(110, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'No',
                style: TextStyle(fontSize: 18, color: Colors.black),
              ),
              onPressed: () => Navigator.pop(ctx),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                minimumSize: const Size(110, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Sí',
                style: TextStyle(fontSize: 18, color: Colors.white),
              ),
              onPressed: () {
                Navigator.pop(ctx);
                _sendAlert(context, tipo);
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _sendAlert(BuildContext context, String tipo) async {
    final tipoMapped = _mapAlertType(tipo);
    // Mostrar loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Padding(
          padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              CircularProgressIndicator(),
              SizedBox(height: 20),
              Text('Enviando alerta...', style: TextStyle(fontSize: 18)),
            ],
          ),
        ),
      ),
    );

    // 📍 1️⃣ Obtener ubicación
    final position = await LocationService.getCurrentLocation();

    final success = await AlertService.sendAlert(
      alertType: tipoMapped,
      message: tipo,
      latitude: position?.latitude,
      longitude: position?.longitude,
      accuracy: position?.accuracy,
    );

    if (!mounted) return;
    Navigator.pop(context); // quitar loading

    if (success) {
      _showSuccess(context, tipo);
    } else {
      _showError(context, 'Error al enviar alerta');
    }
  }

  void _showSuccess(BuildContext context, String tipo) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Icon(Icons.check_circle, color: Colors.green, size: 60),
        content: Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 8),
          child: Text(
            'La alerta de "$tipo" ha sido enviada correctamente.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18),
          ),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              minimumSize: const Size(120, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Aceptar', style: TextStyle(fontSize: 18)),
            onPressed: () => Navigator.pop(ctx),
          ),
        ],
      ),
    );
  }

  void _showError(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Icon(Icons.error, color: Colors.red, size: 60),
        content: Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 8),
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18),
          ),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              minimumSize: const Size(120, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Aceptar', style: TextStyle(fontSize: 18)),
            onPressed: () => Navigator.pop(ctx),
          ),
        ],
      ),
    );
  }
}
