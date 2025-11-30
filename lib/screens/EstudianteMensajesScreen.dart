import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../services/auth_service.dart';

class EstudianteMensajesScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _getMensajes(context),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(
              title: Text('Mensajes'),
              backgroundColor: Colors.blue.shade700,
              foregroundColor: Colors.white,
            ),
            body: Center(child: CircularProgressIndicator()),
          );
        } else if (snapshot.hasError || !snapshot.hasData) {
          return Scaffold(
            appBar: AppBar(
              title: Text('Mensajes'),
              backgroundColor: Colors.blue.shade700,
              foregroundColor: Colors.white,
            ),
            body: Center(child: Text('No hay mensajes o error al cargar.')),
          );
        }

        final mensajes = snapshot.data!;
        return Scaffold(
          appBar: AppBar(
            title: Text('Mensajes'),
            backgroundColor: Colors.blue.shade700,
            foregroundColor: Colors.white,
          ),
          body: ListView.builder(
            itemCount: mensajes.length,
            itemBuilder: (context, index) {
              var mensaje = mensajes[index];
              return Card(
                margin: EdgeInsets.all(10),
                child: ListTile(
                  // <= Corregido: Manejo de String? con ??
                  title: Text(mensaje['titulo'] ?? 'Mensaje sin título'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // <= Corregido: Manejo de String? con ??
                      Text('De: ${mensaje['emisor'] ?? 'Desconocido'}'),
                      // <= Corregido: Manejo de String? con ??
                      Text('Fecha: ${mensaje['fecha_envio'] ?? 'Fecha desconocida'}'),
                      // <= Corregido: Manejo de String? con ?? - Línea 76 en el ejemplo anterior, pero número puede variar
                      Text(mensaje['contenido'] ?? 'Contenido no disponible'),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  // <= Corregido: Tipo de retorno para coincidir con FutureBuilder

  Future<List<Map<String, dynamic>>> _getMensajes(BuildContext context) async {
    final userData = await AuthService.getCurrentUser();
    if (userData == null) return [];

    final idUsuario = await DatabaseService().getIdUsuario(
        userData['usuario']!, userData['rol']!);
    if (idUsuario == null ||
        (userData['rol'] != 'Estudiante' && userData['rol'] != 'Padre'))
      return [];

    // <= Corregido: Aseguramos que userData['rol'] sea String con !
    final mensajes = await DatabaseService().getMensajesForUsuario(
        idUsuario, userData['rol']!);
    //                                                                                     ^^^^^^^^
    return mensajes ?? [];
  }
}