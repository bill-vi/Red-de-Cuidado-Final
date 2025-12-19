import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../screens/home_elder_screen.dart';
import '../screens/home_main_screen.dart';
import '../screens/register_screen.dart';
import '../screens/recover_email_screen.dart';
import '../services/notifications_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController cedulaController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  String? errorText;
  bool isLoading = false;

  Future<void> _printSharedPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    log('==== SharedPreferences ====');
    for (var key in prefs.getKeys()) {
      log('$key → ${prefs.get(key)}');
    }
    log('=========================');
  }

  Future<void> _login() async {
    final cedula = cedulaController.text.trim();
    final password = passwordController.text.trim();

    if (cedula.isEmpty || password.isEmpty) {
      setState(() => errorText = 'Por favor completa todos los campos');
      return;
    }

    setState(() {
      isLoading = true;
      errorText = null;
    });

    try {
      final response = await http.post(
        Uri.parse('http://10.0.2.2:3000/api/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'national_id': cedula,
          'password': password,
        }),
      );

      setState(() => isLoading = false);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        final token = data["token"];
        final user = data["user"];

        if (token == null) {
          setState(() => errorText = "El servidor no envió un token JWT");
          return;
        }

        // Guardar datos en SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString("jwt", token);
        await prefs.setString("role", user["role"]);
        await prefs.setString("name", user["full_name"]);

        final int userId = int.tryParse(user["id"].toString()) ?? 1;
        await prefs.setInt("userId", userId);

        // 🔔 ENVIAR TOKEN FCM AL BACKEND
        await NotificationsService.sendTokenToBackend(userId);

        // ⚡ DEBUG
        await _printSharedPreferences();

        final role = user["role"]?.toString().toLowerCase() ?? '';

        // Redirección según rol
        if (role == 'elder') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => HomeElderScreen(
                nombre: user["full_name"],
                elderId: userId,
              ),
            ),
          );
        } else if (role == 'volunteer' || role == 'relative') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => HomeMainScreen(
                nombre: user["full_name"],
              ),
            ),
          );
        } else {
          setState(() => errorText = 'Rol "$role" no implementado');
        }
      } else {
        final data = jsonDecode(response.body);
        setState(() => errorText = data["error"] ?? "Credenciales inválidas");
      }
    } catch (e) {
      setState(() {
        isLoading = false;
        errorText = 'Error de conexión: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const mainColor = Color(0xFF47B24B);

    return Scaffold(
      backgroundColor: Colors.grey[100],
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset('assets/logo.png', height: 60),
                    const SizedBox(width: 10),
                    const Text(
                      'Red de Cuidado Itagüí',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: mainColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40),
                TextField(
                  controller: cedulaController,
                  decoration: InputDecoration(
                    labelText: 'Cédula',
                    prefixIcon: const Icon(Icons.badge, color: mainColor),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Contraseña',
                    prefixIcon: const Icon(Icons.lock, color: mainColor),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: mainColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: isLoading ? null : _login,
                    child: isLoading
                        ? const CircularProgressIndicator(
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          )
                        : const Text(
                            'Iniciar Sesión',
                            style:
                                TextStyle(fontSize: 18, color: Colors.white),
                          ),
                  ),
                ),
                if (errorText != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 15),
                    child: Text(
                      errorText!,
                      style:
                          const TextStyle(color: Colors.red, fontSize: 16),
                    ),
                  ),
                const SizedBox(height: 30),
                Column(
                  children: [
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                const RegisterScreen(),
                          ),
                        );
                      },
                      child: const Text(
                        '¿No tienes cuenta? Regístrate',
                        style: TextStyle(
                          color: mainColor,
                          decoration: TextDecoration.underline,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                const RecoverEmailScreen(),
                          ),
                        );
                      },
                      child: const Text(
                        '¿Olvidaste tu contraseña?',
                        style: TextStyle(
                          color: mainColor,
                          fontWeight: FontWeight.w500,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
