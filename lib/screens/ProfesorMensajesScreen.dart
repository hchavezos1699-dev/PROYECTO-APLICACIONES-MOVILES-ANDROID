import 'package:flutter/material.dart';
import '../services/database_service.dart';

class ProfesorMensajesScreen extends StatefulWidget {
  @override
  _ProfesorMensajesScreenState createState() => _ProfesorMensajesScreenState();
}

class _ProfesorMensajesScreenState extends State<ProfesorMensajesScreen> {
  final TextEditingController _tituloController = TextEditingController();
  final TextEditingController _contenidoController = TextEditingController();
  String _receptorTipo = 'todos'; // Por defecto
  String? _estudianteSeleccionado;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Enviar Mensaje'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 10,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  TextField(
                    controller: _tituloController,
                    decoration: InputDecoration(
                      labelText: 'Título del Mensaje',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  TextField(
                    controller: _contenidoController,
                    maxLines: 5,
                    decoration: InputDecoration(
                      labelText: 'Contenido',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  // Selector de receptor
                  DropdownButtonFormField<String>(
                    value: _receptorTipo,
                    decoration: InputDecoration(
                      labelText: 'Enviar a',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    items: [
                      DropdownMenuItem(value: 'todos', child: Text('Todos los Estudiantes')),
                      DropdownMenuItem(value: 'estudiante', child: Text('Un Estudiante Específico')),
                      // Puedes agregar 'padre' si lo deseas
                    ],
                    onChanged: (value) {
                      setState(() {
                        _receptorTipo = value!;
                        if (value != 'estudiante') {
                          _estudianteSeleccionado = null;
                        }
                      });
                    },
                  ),
                  if (_receptorTipo == 'estudiante') ...[
                    SizedBox(height: 16),
                    // Selector de estudiante específico
                    FutureBuilder<List<Map<String, dynamic>>>(
                      future: DatabaseService().getEstudiantes(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return CircularProgressIndicator();
                        } else if (snapshot.hasError) {
                          return Text('Error: ${snapshot.error}');
                        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                          return Text('No hay estudiantes disponibles.');
                        }

                        List<Map<String, dynamic>> estudiantes = snapshot.data!;
                        List<DropdownMenuItem<String>> items = estudiantes.map((estudiante) {
                          return DropdownMenuItem(
                            value: estudiante['nombre'] as String,
                            child: Text(estudiante['nombre'] as String),
                          );
                        }).toList();

                        return DropdownButtonFormField<String>(
                          value: _estudianteSeleccionado,
                          decoration: InputDecoration(
                            labelText: 'Seleccionar Estudiante',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          items: items,
                          onChanged: (value) {
                            setState(() {
                              _estudianteSeleccionado = value;
                            });
                          },
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(height: 24),
            ElevatedButton(
              onPressed: _enviarMensaje,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade700,
                foregroundColor: Colors.white,
                minimumSize: Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text('Enviar Mensaje', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }

  void _enviarMensaje() async {
    if (_tituloController.text.isEmpty || _contenidoController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Por favor, completa el título y el contenido.')),
      );
      return;
    }

    int idEmisor = 2; // Suponiendo ID del profesor logueado
    int? idReceptorDestino = null;

    if (_receptorTipo == 'estudiante' && _estudianteSeleccionado != null) {
      idReceptorDestino = await DatabaseService().database.then((db) async {
        final result = await db.query('usuarios', where: 'nombre = ? AND rol = ?', whereArgs: [_estudianteSeleccionado, 'Estudiante']);
        if (result.isNotEmpty) {
          return result.first['id'] as int;
        }
        return null;
      });

      if (idReceptorDestino == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: Estudiante no encontrado.')),
        );
        return;
      }
    }

    await DatabaseService().enviarMensaje(
      _tituloController.text,
      _contenidoController.text,
      idEmisor,
      _receptorTipo,
      idReceptorDestino: idReceptorDestino,
    );

    _tituloController.clear();
    _contenidoController.clear();
    setState(() {
      _estudianteSeleccionado = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Mensaje enviado exitosamente.')),
    );
  }
}
