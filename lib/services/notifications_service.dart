import 'package:http/http.dart' as http;
import 'dart:convert';

import 'dart:io';
import 'package:flutter/material.dart';

// Firebase
import 'package:firebase_messaging/firebase_messaging.dart';

// Local notifications
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationsService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  // === Callbacks personalizados ===
  static Function(RemoteMessage message)? onForegroundNotification;
  static Function(Map<String, dynamic> data)? onNotificationTap;

  static Future<void> initialize(BuildContext context) async {
    // Crear canal de notificaciones
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'high_importance_channel',
      'High Importance Notifications',
      description: 'Este canal se usa para notificaciones importantes.',
      importance: Importance.max,
    );

    // inicialización
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    final InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    await _local.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        if (response.payload != null) {
          debugPrint("Notificación tocada: ${response.payload}");

          // === Disparar callback ===
          onNotificationTap?.call({"payload": response.payload!});
        }
      },
    );

    // Registrar canal
    await _local
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    // Permisos iOS solo si no es Android
    if (!Platform.isAndroid) {
      await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
    }

    // === Foreground notification ===
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint("Mensaje recibido en FOREGROUND");
      
      // Llamar callback del usuario
      onForegroundNotification?.call(message);

      // Mostrar notificación local
      _showLocalNotification(message);
    });

    // === Cuando el usuario toca la notificación (background) ===
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint("Notificación tocada con app en background");

      onNotificationTap?.call(message.data);
    });

    // === App abierta desde TERMINATED ===
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      debugPrint("App abierta desde notificación (terminated)");

      onNotificationTap?.call(initialMessage.data);
    }
  }

  static Future<void> _showLocalNotification(RemoteMessage message) async {
    final notification = message.notification;
    final android = message.notification?.android;

    if (notification == null || android == null) return;

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'high_importance_channel',
      'High Importance Notifications',
      channelDescription: 'Este canal se usa para notificaciones importantes.',
      importance: Importance.max,
      priority: Priority.high,
    );

    const NotificationDetails platformDetails =
        NotificationDetails(android: androidDetails);

    await _local.show(
      notification.hashCode,
      notification.title,
      notification.body,
      platformDetails,
      payload: message.data.toString(),
    );
  }

  static Future<String?> getToken() async {
    final token = await _messaging.getToken();
    debugPrint("TOKEN FCM: $token");
    return token;
  }
  
  static Future<void> sendTokenToBackend(int userId) async {
    final token = await getToken();
    if (token == null) return;

  final url = Uri.parse(
    "http://10.0.2.2:3000/api/users/fcm-token",
  );


    await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "user_id": userId,
        "fcm_token": token,
      }),
    );
  }
}

