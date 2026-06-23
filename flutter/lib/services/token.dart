import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthHelper {
  static Future<void> checkAuth(BuildContext context) async {
    const storage = FlutterSecureStorage();
    String? token = await storage.read(key: 'jwt_token');

    if (token == null) {
      if (!context.mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, '/auth', (route) => false);
    }
  }

  static Future<bool> isLoggedIn() async {
    const storage = FlutterSecureStorage();
    String? token = await storage.read(key: 'jwt_token');

    return token != null;
  }

  static Future<void> handleLogout(BuildContext context) async {
    const storage = FlutterSecureStorage();
    await storage.delete(key: 'jwt_token');
    if (!context.mounted) return;
    Navigator.pushReplacementNamed(context, '/auth');
  }
}