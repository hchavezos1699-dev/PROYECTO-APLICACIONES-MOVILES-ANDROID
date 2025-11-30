import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../services/auth_service.dart';

class TasksScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>?>(
      future: _getTasks(context),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(
              title: Text('Tareas Pendientes'),
              backgroundColor: Colors.orange.shade700,
              foregroundColor: Colors.white,
            ),
            body: Center(child: CircularProgressIndicator()),
          );
        } else if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(
              title: Text('Tareas Pendientes'),
              backgroundColor: Colors.orange.shade700,
              foregroundColor: Colors.white,
            ),
            body: Center(child: Text('Error: ${snapshot.error}')),
          );
        } else if (!snapshot.hasData || snapshot.data == null) {
          return Scaffold(
            appBar: AppBar(
              title: Text('Tareas Pendientes'),
              backgroundColor: Colors.orange.shade700,
              foregroundColor: Colors.white,
            ),
            body: Center(child: Text('No hay tareas pendientes o datos disponibles.')),
          );
        }

        final tasks = snapshot.data!;
        return Scaffold(
          appBar: AppBar(
            title: Text('Tareas Pendientes'),
            backgroundColor: Colors.orange.shade700,
            foregroundColor: Colors.white,
          ),
          body: ListView.builder(
            itemCount: tasks.length,
            itemBuilder: (context, index) {
              var task = tasks[index];
              return Card(
                margin: EdgeInsets.all(10),
                child: ListTile(
                  title: Text(task['titulo']),
                  subtitle: Text('Materia: ${task['materia']} | Fecha de entrega: ${task['fecha_entrega']}'),
                  trailing: Icon(Icons.assignment, color: Colors.orange),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Future<List<Map<String, dynamic>>?> _getTasks(BuildContext context) async {
    // Obtenemos los datos del usuario actual
    final userData = await AuthService.getCurrentUser();
    if (userData == null) {
      // Manejar error o redirigir al login
      // Navigator.pushReplacementNamed(context, '/');
      return null;
    }

    // Obtenemos el ID del usuario logueado
    final idUsuario = await DatabaseService().getIdUsuario(userData['usuario']!, userData['rol']!);
    if (idUsuario == null) {
      // Manejar error
      return null;
    }

    // Solo los estudiantes pueden ver sus tareas
    if (userData['rol'] != 'Estudiante') {
      // Puedes retornar una lista vacía o null, o mostrar un mensaje diferente en el builder
      return null;
    }

    // Obtenemos las tareas desde la base de datos
    final tasks = await DatabaseService().getTareasForStudent(idUsuario);
    return tasks;
  }
}