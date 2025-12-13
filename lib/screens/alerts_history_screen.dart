import 'package:flutter/material.dart';
import '../widgets/custom_app_bar.dart';
import '../services/alerts_service.dart';
import '../models/alert.dart';

class AlertsHistoryScreen extends StatefulWidget {
  const AlertsHistoryScreen({super.key});

  @override
  State<AlertsHistoryScreen> createState() => _AlertsHistoryScreenState();
}

class _AlertsHistoryScreenState extends State<AlertsHistoryScreen> {
  late Future<List<Alert>> _alertsFuture;

  @override
  void initState() {
    super.initState();
    _alertsFuture = AlertService.getAlerts(); // Llamada al método estático
  }

  Color tipoColor(String tipo) {
    switch (tipo) {
      case 'medical':
        return Colors.redAccent;
      case 'fall':
        return Colors.orange;
      case 'assistance':
        return Colors.blueAccent;
      case 'contact':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData tipoIcon(String tipo) {
    switch (tipo) {
      case 'medical':
        return Icons.medical_services;
      case 'fall':
        return Icons.warning;
      case 'assistance':
        return Icons.help;
      case 'contact':
        return Icons.contact_phone;
      default:
        return Icons.notification_important;
    }
  }

  @override
  Widget build(BuildContext context) {
    const mainColor = Color(0xFF47B24B);

    return Scaffold(
      appBar: const CustomAppBar(title: 'Historial de alertas'),
      body: FutureBuilder<List<Alert>>(
        future: _alertsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          final alerts = snapshot.data ?? [];

          if (alerts.isEmpty) {
            return const Center(
              child: Text(
                'No hay alertas registradas',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: alerts.length,
            itemBuilder: (context, index) {
              final alert = alerts[index];

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Icono tipo alerta
                      Container(
                        decoration: BoxDecoration(
                          color: tipoColor(alert.tipo),
                          shape: BoxShape.circle,
                        ),
                        padding: const EdgeInsets.all(12),
                        child: Icon(
                          tipoIcon(alert.tipo),
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Detalles de alerta
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              alert.nombre,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Text(
                                  'Tipo: ',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey[700]),
                                ),
                                Text(alert.tipo),
                              ],
                            ),
                            Row(
                              children: [
                                Text(
                                  'Coordenadas: ',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey[700]),
                                ),
                                Text(alert.coordenadas),
                              ],
                            ),
                            Row(
                              children: [
                                Text(
                                  'Fecha: ',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey[700]),
                                ),
                                Text('${alert.fecha} — ${alert.hora}'),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 4),
                                decoration: BoxDecoration(
                                  color: alert.atendida
                                      ? mainColor
                                      : Colors.redAccent,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  alert.atendida ? 'Atendida' : 'Sin atender',
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
