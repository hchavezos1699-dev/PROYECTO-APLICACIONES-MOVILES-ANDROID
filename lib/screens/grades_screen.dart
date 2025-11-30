import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../services/auth_service.dart';

class GradesScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>( // <= Quitamos el ?
      future: _getGrades(context), // <= Este método ahora debe devolver una lista vacía [] si hay error o null
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(
              title: Text('Calificaciones'),
              backgroundColor: Colors.blue.shade700,
              foregroundColor: Colors.white,
            ),
            body: Center(child: CircularProgressIndicator()),
          );
        } else if (snapshot.hasError || !snapshot.hasData) { // <= Combinamos error y datos nulos
          return Scaffold(
            appBar: AppBar(
              title: Text('Calificaciones'),
              backgroundColor: Colors.blue.shade700,
              foregroundColor: Colors.white,
            ),
            body: Center(child: Text('No hay calificaciones registradas o error al cargar.')), // <= Mensaje más general
          );
        }

        final grades = snapshot.data!; // <= snapshot.data! es seguro aquí porque !snapshot.hasData ya fue manejado
        return Scaffold(
          appBar: AppBar(
            title: Text('Calificaciones'),
            backgroundColor: Colors.blue.shade700,
            foregroundColor: Colors.white,
          ),
          body: ListView.builder(
            itemCount: grades.length,
            itemBuilder: (context, index) {
              var grade = grades[index];
              return Card(
                margin: EdgeInsets.all(10),
                child: ListTile(
                  title: Text(grade['materia']),
                  subtitle: Text('Fecha: ${grade['fecha_registro']}'),
                  trailing: Text(
                    grade['promedio']?.toStringAsFixed(2) ?? 'N/A',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade700,
                    ),
                  ),
                  onTap: () {
                    _showGradesDetails(context, grade);
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }

  // <= Corregimos el tipo de retorno de _getGrades
  Future<List<Map<String, dynamic>>> _getGrades(BuildContext context) async {
    final userData = await AuthService.getCurrentUser();
    if (userData == null) return []; // <= Retorna lista vacía

    final idUsuario = await DatabaseService().getIdUsuario(userData['usuario']!, userData['rol']!);
    if (idUsuario == null || userData['rol'] != 'Estudiante') return []; // <= Retorna lista vacía

    final grades = await DatabaseService().getCalificacionesForStudent(idUsuario);
    return grades ?? []; // <= Retorna lista vacía si la base de datos devuelve null
  }

  void _showGradesDetails(BuildContext context, Map<String, dynamic> grade) {
    // ... tu código de diálogo ...
  }
}
