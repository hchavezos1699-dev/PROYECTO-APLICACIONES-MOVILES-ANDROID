import 'package:shared_preferences/shared_preferences.dart';
import 'database_service.dart'; // <= Importa el servicio de SQLite

class AuthService {
  static Future<Map<String, dynamic>?> login(String usuario, String contrasena, String rol) async {
    try {
      final user = await DatabaseService().login(usuario, contrasena, rol);

      if (user != null) {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        // Asegúrate de que los valores sean Strings antes de guardarlos
        await prefs.setString('nombre', user['nombre'] as String);
        await prefs.setString('usuario', user['usuario'] as String);
        await prefs.setString('rol', user['rol'] as String);

        return user;
      } else {
        return null;
      }
    } catch (e) {
      print('Error en login: $e');
      return null;
    }
  }

  // Método para obtener los datos del usuario actual (si está logueado)
  static Future<Map<String, String>?> getCurrentUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String? nombre = prefs.getString('nombre');
    String? usuario = prefs.getString('usuario');
    String? rol = prefs.getString('rol');

    if (nombre != null && usuario != null && rol != null) {
      return {
        'nombre': nombre,
        'usuario': usuario,
        'rol': rol,
      };
    }

    return null;
  }

  // Método para cerrar sesión
  static Future<void> logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // Borra todos los datos guardados
  }
}