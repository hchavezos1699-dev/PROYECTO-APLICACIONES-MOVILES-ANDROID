import 'package:flutter/material.dart';

class ProfesorDashboardScreen extends StatelessWidget {
  final String nombre;
  final String rol;

  const ProfesorDashboardScreen({Key? key, required this.nombre, required this.rol}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Panel del Profesor'),
        backgroundColor: Colors.purple.shade700,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.purple.shade50, Colors.purple.shade100],
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 10,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                child: Text(
                  '¡Hola, $nombre!',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.purple.shade700),
                ),
              ),
              SizedBox(height: 20),
              Card(
                elevation: 5,
                child: ListTile(
                  leading: Icon(Icons.assignment, color: Colors.orange.shade600),
                  title: Text('Gestionar Tareas'),
                  subtitle: Text('Crear y asignar tareas a estudiantes'),
                  trailing: Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    Navigator.pushNamed(context, '/profesor/tareas');
                  },
                ),
              ),
              SizedBox(height: 10),
              Card(
                elevation: 5,
                child: ListTile(
                  leading: Icon(Icons.school, color: Colors.green.shade600),
                  title: Text('Gestionar Calificaciones'),
                  subtitle: Text('Asignar y ver notas de estudiantes'),
                  trailing: Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    Navigator.pushNamed(context, '/profesor/calificaciones');
                  },
                ),
              ),
              SizedBox(height: 10),
              Card(
                elevation: 5,
                child: ListTile(
                  leading: Icon(Icons.message, color: Colors.blue.shade600),
                  title: Text('Enviar Mensajes'),
                  subtitle: Text('Enviar anuncios o notificaciones'),
                  trailing: Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    Navigator.pushNamed(context, '/profesor/mensajes');
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}