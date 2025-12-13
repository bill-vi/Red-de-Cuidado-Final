// Archivo: lib/screens/home_wrapper.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'home_elder_screen.dart';
import 'home_main_screen.dart';
import 'login_screen.dart';

// Importar el servicio de notificaciones
import '../services/notifications_service.dart';

class HomeWrapper extends StatefulWidget {
  const HomeWrapper({super.key});

  @override
  State<HomeWrapper> createState() => _HomeWrapperState();
}

class _HomeWrapperState extends State<HomeWrapper> {
  String? role;
  String? name;
  int? userId;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSession();

    // Inicializar notificaciones después del primer frame (context seguro)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initNotifications();
    });
  }

  Future<void> _loadSession() async {
    final prefs = await SharedPreferences.getInstance();

    final savedRole = prefs.getString("role");
    final savedName = prefs.getString("name");
    final savedUserId = int.tryParse(prefs.getString("userId") ?? '0');

    setState(() {
      role = savedRole;
      name = savedName;
      userId = savedUserId;
      isLoading = false;
    });
  }

  Future<void> _initNotifications() async {
    try {
      // 1) Inicializar el servicio (necesita context)
      await NotificationsService.initialize(context);

      // 2) Registrar callbacks para manejar notificaciones dentro de la app
      NotificationsService.onForegroundNotification = (message) {
        debugPrint("Notificación recibida en foreground: ${message.messageId}");

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message.notification?.title ?? 'Notificación'),
            ),
          );
        }
      };

      NotificationsService.onNotificationTap = (data) {
        debugPrint("Notificación abierta con data: $data");
        // Aquí podrías redirigir a otra pantalla
      };

      // 3) Obtener token FCM (solo para debug)
      final token = await NotificationsService.getToken();
      debugPrint("FCM token (HomeWrapper): $token");

      // 4) Enviar token al backend si hay sesión guardada
      if (userId != null && userId != 0) {
        debugPrint("Enviando token al backend para userId=$userId");
        await NotificationsService.sendTokenToBackend(userId!);
      }
    } catch (e, st) {
      debugPrint("Error inicializando notificaciones: $e\n$st");
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (role == null) {
      return const LoginScreen();
    }

    final lowerRole = role!.toLowerCase();

    if (lowerRole == "elder") {
      return HomeElderScreen(
        nombre: name ?? "Usuario",
        elderId: userId ?? 1,
      );
    }

    if (lowerRole == "volunteer" || lowerRole == "relative") {
      return HomeMainScreen(nombre: name ?? "Usuario");
    }

    return const LoginScreen(); // fallback
  }
}
