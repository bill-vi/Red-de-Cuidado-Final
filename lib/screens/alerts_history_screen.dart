import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  String? _role;

  @override
  void initState() {
    super.initState();
    _alertsFuture = AlertService.getAlerts();
    _loadRole();
  }

  Future<void> _loadRole() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _role = prefs.getString('role');
    });
  }

  /// =======================
  /// 🔹 Helpers UI
  /// =======================

  String tipoLabel(String tipo) {
    switch (tipo) {
      case 'medical':
        return 'Emergencia médica';
      case 'fall':
        return 'Caída o accidente';
      case 'assistance':
        return 'Necesita asistencia';
      case 'contact':
        return 'Contacto familiar';
      case 'social':
        return 'Alerta social';
      default:
        return 'Alerta';
    }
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
      case 'social':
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
        return Icons.warning_amber_rounded;
      case 'assistance':
        return Icons.help_outline;
      case 'contact':
        return Icons.contact_phone;
      default:
        return Icons.notification_important;
    }
  }

  String statusLabel(String status) {
    switch (status) {
      case 'pending':
        return 'Sin atender';
      case 'in_progress':
        return 'En atención';
      case 'resolved':
        return 'Atendida';
      default:
        return status;
    }
  }

  Color statusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.redAccent;
      case 'in_progress':
        return Colors.orange;
      case 'resolved':
        return const Color(0xFF47B24B);
      default:
        return Colors.grey;
    }
  }

  /// =======================
  /// 🔹 UI
  /// =======================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: const CustomAppBar(title: 'Historial de alertas'),
      body: FutureBuilder<List<Alert>>(
        future: _alertsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text('Error al cargar alertas'));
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
              final tipoClr = tipoColor(alert.tipo);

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
                      /// 🔹 Icono
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: tipoClr,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          tipoIcon(alert.tipo),
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 16),

                      /// 🔹 Contenido
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            /// Mensaje
                            Text(
                              alert.mensaje,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 6),

                            /// Tipo
                            Text(
                              tipoLabel(alert.tipo),
                              style: TextStyle(color: Colors.grey[700]),
                            ),

                            const SizedBox(height: 6),

                            /// Fecha
                            Text(
                              '${alert.fecha} — ${alert.hora}',
                              style: const TextStyle(fontSize: 13),
                            ),

                            const SizedBox(height: 10),

                            /// Estado
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: statusColor(alert.status),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                statusLabel(alert.status),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),

                            /// 🔹 Atendida por
                            if (alert.attendedByName != null) ...[
                              const SizedBox(height: 6),
                              Text(
                                'Atendida por: ${alert.attendedByName}',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey[700],
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],

                            /// ==========================
                            /// 🔹 ACCIONES DEL VOLUNTARIO
                            /// ==========================

                            /// Tomar alerta
                            if (_role == 'volunteer' && alert.pendiente) ...[
                              const SizedBox(height: 12),
                              GestureDetector(
                                onTap: () async {
                                  final ok = await AlertService.attendAlert(
                                    alert.id,
                                  );

                                  if (ok) {
                                    setState(() {
                                      _alertsFuture = AlertService.getAlerts();
                                    });

                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Alerta tomada correctamente',
                                        ),
                                      ),
                                    );
                                  }
                                },
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFF47B24B),
                                        Color(0xFF6AD06E),
                                      ],
                                    ),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Colors.black26,
                                        blurRadius: 6,
                                        offset: Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: const [
                                      Icon(
                                        Icons.volunteer_activism,
                                        color: Colors.white,
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        'Atender alerta',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],

                            /// Resolver alerta
                            if (_role == 'volunteer' &&
                                alert.enProceso &&
                                alert.attendedBy != null) ...[
                              const SizedBox(height: 8),
                              OutlinedButton.icon(
                                icon: const Icon(Icons.done_all),
                                label: const Text('Marcar como atendida'),
                                onPressed: () async {
                                  final ok = await AlertService.resolveAlert(
                                    alert.id,
                                  );

                                  if (ok) {
                                    setState(() {
                                      _alertsFuture = AlertService.getAlerts();
                                    });

                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Alerta marcada como atendida',
                                        ),
                                      ),
                                    );
                                  }
                                },
                              ),
                            ],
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
