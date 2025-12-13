// 📌 Archivo: lib/main.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

// Firebase
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

// Firebase options
import 'firebase_options.dart';

// Screens
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_wrapper.dart';

/// Handler para mensajes recibidos en BACKGROUND
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  print("Mensaje recibido en background: ${message.messageId}");
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar Firebase con opciones
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Handler global para mensajes en segundo plano
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // Pedir permiso de notificaciones
  await requestNotificationPermission();

  // Listener de mensajes cuando la app está ABIERTA
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    print("Mensaje recibido en FOREGROUND");
    print("Título: ${message.notification?.title}");
    print("Cuerpo: ${message.notification?.body}");
  });

  // Obtener token FCM del dispositivo
  final fcmToken = await FirebaseMessaging.instance.getToken();
  print("Token FCM del dispositivo:");
  print(fcmToken);

  runApp(const MyApp());
}

/// Pedir permiso de notificaciones (Android 13+)
Future<void> requestNotificationPermission() async {
  if (Platform.isAndroid) {
    var status = await Permission.notification.status;

    if (!status.isGranted) {
      var result = await Permission.notification.request();

      if (result.isGranted) {
        print("Permiso de notificaciones concedido");
      } else {
        print("Permiso de notificaciones denegado");
      }
    }
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const mainColor = Color(0xFF47B24B);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Red de Cuidado Itagüí',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: mainColor),
        primaryColor: mainColor,
        useMaterial3: true,
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: mainColor,
            foregroundColor: Colors.white,
            textStyle: const TextStyle(fontSize: 16),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(foregroundColor: mainColor),
        ),
      ),

      home: const HomeWrapper(),

      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
      },
    );
  }
}
