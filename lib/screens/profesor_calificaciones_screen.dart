import 'package:flutter/material.dart';
import '../services/database_service.dart';

class ProfesorCalificacionesScreen extends StatefulWidget {
  @override
  _ProfesorCalificacionesScreenState createState() => _ProfesorCalificacionesScreenState();
}

class _ProfesorCalificacionesScreenState extends State<ProfesorCalificacionesScreen> {
  String? _estudianteSeleccionado;
  String? _materiaSeleccionada;
  double _nota = 0.0;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2, // Pestañas: Asignar y Historial
      child: Scaffold(
        appBar: AppBar(
          title: Text('Calificaciones'),
          backgroundColor: Colors.green.shade700,
          foregroundColor: Colors.white,
          bottom: TabBar(
            tabs: [
              Tab(text: 'Asignar'),
              Tab(text: 'Historial'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildAsignarTab(),
            _buildHistorialTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildAsignarTab() {
    return Padding(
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
                // Selector de estudiante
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
                        labelText: 'Estudiante',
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
                // Selector de nota (0-20)
                Text('Nota: ${_nota.toStringAsFixed(2)}'),
                Slider(
                  value: _nota,
                  min: 0.0,
                  max: 20.0,
                  divisions: 200, // 0.1 de incremento
                  label: _nota.toStringAsFixed(2),
                  onChanged: (value) {
                    setState(() {
                      _nota = value;
                    });
                  },
                ),
              ],
            ),
          ),
          SizedBox(height: 24),
          ElevatedButton(
            onPressed: _asignarCalificacion,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade700,
              foregroundColor: Colors.white,
              minimumSize: Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text('Asignar Nota', style: TextStyle(fontSize: 18)),
          ),
        ],
      ),
    );
  }

  Widget _buildHistorialTab() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: DatabaseService().getAllCalificaciones(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(child: Text('No hay calificaciones registradas.'));
        }

        List<Map<String, dynamic>> calificaciones = snapshot.data!;

        return SingleChildScrollView(
          child: DataTable(
            columns: const [
              DataColumn(label: Text('Estudiante')),
              DataColumn(label: Text('Materia')),
              DataColumn(label: Text('N1')),
              DataColumn(label: Text('N2')),
              DataColumn(label: Text('N3')),
              DataColumn(label: Text('N4')),
              DataColumn(label: Text('Promedio')),
            ],
            rows: calificaciones.map((row) {
              return DataRow(cells: [
                DataCell(Text(row['estudiante'])),
                DataCell(Text(row['materia'])),
                DataCell(Text(row['nota1']?.toStringAsFixed(2) ?? '-')),
                DataCell(Text(row['nota2']?.toStringAsFixed(2) ?? '-')),
                DataCell(Text(row['nota3']?.toStringAsFixed(2) ?? '-')),
                DataCell(Text(row['nota4']?.toStringAsFixed(2) ?? '-')),
                DataCell(Text(row['promedio']?.toStringAsFixed(2) ?? '-')),
              ]);
            }).toList(),
          ),
        );
      },
    );
  }

  void _asignarCalificacion() async {
    if (_estudianteSeleccionado == null || _materiaSeleccionada == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Por favor, selecciona un estudiante y una materia.')),
      );
      return;
    }

    int idEstudiante = await DatabaseService().database.then((db) async {
      final result = await db.query('usuarios', where: 'nombre = ? AND rol = ?', whereArgs: [_estudianteSeleccionado, 'Estudiante']);
      if (result.isNotEmpty) {
        return result.first['id'] as int;
      }
      return -1;
    });

    int idMateria = await DatabaseService().database.then((db) async {
      final result = await db.query('materias', where: 'nombre = ?', whereArgs: [_materiaSeleccionada]);
      if (result.isNotEmpty) {
        return result.first['id'] as int;
      }
      return -1;
    });

    if (idEstudiante == -1 || idMateria == -1) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: Estudiante o materia no encontrados.')),
      );
      return;
    }

    int idProfesor = 2; // Suponiendo ID del profesor logueado

    // Verificar si ya hay 4 notas
    final existing = await DatabaseService().database.then((db) => db.query('calificaciones', where: 'id_estudiante = ? AND id_materia = ?', whereArgs: [idEstudiante, idMateria]));
    if (existing.isNotEmpty) {
      Map<String, dynamic> row = existing.first;
      int notaCount = 0;
      if (row['nota1'] != null) notaCount++;
      if (row['nota2'] != null) notaCount++;
      if (row['nota3'] != null) notaCount++;
      if (row['nota4'] != null) notaCount++;
      if (notaCount >= 4) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ya se han asignado 4 notas para esta materia.')),
        );
        return;
      }
    }


    await DatabaseService().asignarNota(idEstudiante, idMateria, _nota, idProfesor);

    setState(() {
      _estudianteSeleccionado = null;
      _materiaSeleccionada = null;
      _nota = 0.0;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Nota asignada exitosamente.')),
    );
  }
}
