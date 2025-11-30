import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // <= Este import debe estar aquí
import '../services/database_service.dart';

// ... resto del código ...
class ProfesorTareasScreen extends StatefulWidget {
  @override
  _ProfesorTareasScreenState createState() => _ProfesorTareasScreenState();
}

class _ProfesorTareasScreenState extends State<ProfesorTareasScreen> {
  final TextEditingController _tituloController = TextEditingController();
  final TextEditingController _descripcionController = TextEditingController();
  String? _materiaSeleccionada;
  DateTime? _fechaEntrega;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Crear Tarea'),
        backgroundColor: Colors.orange.shade700,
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
                      labelText: 'Título de la Tarea',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  TextField(
                    controller: _descripcionController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: 'Descripción',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  // Selector de materia
                  FutureBuilder<List<Map<String, dynamic>>>(
                    future: DatabaseService().getMaterias(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return CircularProgressIndicator();
                      } else if (snapshot.hasError) {
                        return Text('Error: ${snapshot.error}');
                      } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return Text('No hay materias disponibles.');
                      }

                      List<Map<String, dynamic>> materias = snapshot.data!;
                      List<DropdownMenuItem<String>> items = materias.map((materia) {
                        return DropdownMenuItem(
                          value: materia['nombre'] as String,
                          child: Text(materia['nombre'] as String),
                        );
                      }).toList();

                      return DropdownButtonFormField<String>(
                        value: _materiaSeleccionada,
                        decoration: InputDecoration(
                          labelText: 'Materia',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        items: items,
                        onChanged: (value) {
                          setState(() {
                            _materiaSeleccionada = value;
                          });
                        },
                      );
                    },
                  ),
                  SizedBox(height: 16),
                  // Selector de fecha con formato en español
                  TextButton(
                    onPressed: () async {
                      DateTime? pickedDate = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime(2100),
                        // Locale en español
                        locale: Locale('es', 'ES'),
                      );
                      if (pickedDate != null) {
                        setState(() {
                          _fechaEntrega = pickedDate;
                        });
                      }
                    },
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _fechaEntrega != null
                            ? DateFormat('EEEE, dd MMMM yyyy', 'es_ES').format(_fechaEntrega!)
                            : 'Seleccionar Fecha de Entrega',
                        style: TextStyle(
                          color: _fechaEntrega != null ? Colors.black87 : Colors.grey[600],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 24),
            ElevatedButton(
              onPressed: _crearTarea,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange.shade700,
                foregroundColor: Colors.white,
                minimumSize: Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text('Crear Tarea', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }

  void _crearTarea() async {
    if (_tituloController.text.isEmpty ||
        _descripcionController.text.isEmpty ||
        _materiaSeleccionada == null ||
        _fechaEntrega == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Por favor, completa todos los campos.')),
      );
      return;
    }

    int idProfesor = 2; // Suponiendo ID del profesor logueado

    int idMateria = await DatabaseService().database.then((db) async {
      final result = await db.query('materias', where: 'nombre = ?', whereArgs: [_materiaSeleccionada]);
      if (result.isNotEmpty) {
        return result.first['id'] as int;
      }
      return -1;
    });

    if (idMateria == -1) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: Materia no encontrada.')),
      );
      return;
    }

    await DatabaseService().crearTarea(
      _tituloController.text,
      _descripcionController.text,
      idMateria,
      "${_fechaEntrega!.year}-${_fechaEntrega!.month.toString().padLeft(2, '0')}-${_fechaEntrega!.day.toString().padLeft(2, '0')}",
      idProfesor,
    );

    _tituloController.clear();
    _descripcionController.clear();
    setState(() {
      _materiaSeleccionada = null;
      _fechaEntrega = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Tarea creada exitosamente.')),
    );
  }
}
