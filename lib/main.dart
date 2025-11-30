import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart'; // <= Importante

import 'screens/EstudianteMensajesScreen.dart'; // <= Opción A: snake_case
import 'screens/ProfesorMensajesScreen.dart'; // <= Opción A: snake_case
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/profesor_dashboard_screen.dart';
import 'screens/profesor_tareas_screen.dart';
import 'screens/profesor_calificaciones_screen.dart';
import 'screens/grades_screen.dart';
import 'screens/tasks_screen.dart';


void main() { // punto de inicio
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EduConnect',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('es', 'ES'),
        Locale('en', 'US'),
      ],
      initialRoute: '/',
      routes: {
        '/': (context) => LoginScreen(),
        '/home': (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          if (args != null) {
            String rol = args['rol'] as String;
            String nombre = args['nombre'] as String;

            if (rol == 'Estudiante') {
              return HomeScreen(nombre: nombre, rol: rol);
            } else if (rol == 'Docente') {
              return ProfesorDashboardScreen(nombre: nombre, rol: rol);
            } else if (rol == 'Padre') {
              return HomeScreen(nombre: nombre, rol: rol);
            }
          }
          return HomeScreen(nombre: 'Usuario', rol: 'Invitado');
        },
        '/profesor/tareas': (context) => ProfesorTareasScreen(),
        '/profesor/calificaciones': (context) => ProfesorCalificacionesScreen(),
        '/profesor/mensajes': (context) => ProfesorMensajesScreen(),
        '/estudiante/mensajes': (context) => EstudianteMensajesScreen(),
        '/grades': (context) => GradesScreen(),
        '/tasks': (context) => TasksScreen(),
        // 👇 Añadimos las rutas faltantes
        '/messages': (context) {
          // Opción 1: Redirigir según rol
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          if (args != null) {
            String rol = args['rol'] as String;
            if (rol == 'Estudiante' || rol == 'Padre') {
              return EstudianteMensajesScreen(); // O una pantalla genérica de mensajes
            } else if (rol == 'Docente') {
              return ProfesorMensajesScreen(); // O una pantalla genérica de mensajes
            }
          }
          // Fallback si no hay rol o no coincide
          return EstudianteMensajesScreen(); // O una pantalla por defecto
        },
        '/events': (context) {
          // Opción 1: Crear una pantalla EventsScreen
          // return EventsScreen();

          // Opción 2: Mensaje temporal
          return Scaffold(
            appBar: AppBar(title: Text('Eventos')),
            body: Center(child: Text('Pantalla de Eventos en desarrollo')),
          );
        },
        // 👆 Hasta aquí
      },
    );
  }
}