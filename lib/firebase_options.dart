// 📌 Archivo: lib/firebase_options.dart

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;

      default:
        throw UnsupportedError(
          'Plataforma no soportada: $defaultTargetPlatform',
        );
    }
  }

  /// 🔥 Configuración para Android
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: "AIzaSyD8vZq-z_DuVdXsYzfmJVqw9mBGXesWTY4",
    appId: "1:793065345712:android:4ba779f369586b968a6175",
    messagingSenderId: "793065345712",
    projectId: "reddecuidado-9b602",
    storageBucket: "reddecuidado-9b602.firebasestorage.app",
  );
}
