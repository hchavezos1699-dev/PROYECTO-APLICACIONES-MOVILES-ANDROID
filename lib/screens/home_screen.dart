import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  final String nombre;
  final String rol;

  HomeScreen({Key? key, required this.nombre, required this.rol}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.blue.shade200,
              child: Icon(Icons.person, color: Colors.blue.shade700),
            ),
            SizedBox(width: 10),
            Text(widget.nombre),
          ],
        ),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () async {
              // await AuthService.logout();
              Navigator.pushReplacementNamed(context, '/');
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue.shade50, Colors.blue.shade100],
          ),
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 10,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '¡Hola!',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade700,
                        ),
                      ),
                      Text(
                        'Bienvenido ${widget.nombre}',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20),
                // Mostrar contenido diferente según el rol
                if (widget.rol == 'Estudiante')
                  _buildEstudianteContent()
                else if (widget.rol == 'Docente')
                  _buildDocenteContent()
                else if (widget.rol == 'Padre')
                    _buildPadreContent(),
                SizedBox(height: 20),
                Text(
                  'Acceso Rápido',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade800,
                  ),
                ),
                SizedBox(height: 10),
                GridView.count(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  children: [
                    _buildQuickCard(
                      context,
                      icon: Icons.school,
                      title: 'Calificaciones',
                      color: Colors.green.shade400,
                      route: '/grades',
                    ),
                    _buildQuickCard(
                      context,
                      icon: Icons.assignment,
                      title: 'Tareas',
                      color: Colors.orange.shade400,
                      route: '/tasks',
                    ),
                    _buildQuickCard(
                      context,
                      icon: Icons.message,
                      title: 'Mensajes',
                      color: Colors.blue.shade400,
                      route: '/messages',
                    ),
                    _buildQuickCard(
                      context,
                      icon: Icons.event,
                      title: 'Eventos',
                      color: Colors.purple.shade400,
                      route: '/events',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Inicio'),
          BottomNavigationBarItem(icon: Icon(Icons.message), label: 'Mensajes'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
        ],
      ),
    );
  }

  Widget _buildEstudianteContent() {
    return Column(
      children: [
        Row(
          children: [
            _buildStatCard('Tareas', '5 pendientes', Icons.assignment, Colors.orange),
            SizedBox(width: 12),
            _buildStatCard('Calificación', '4.2', Icons.school, Colors.green),
          ],
        ),
        SizedBox(height: 20),
        Text(
          'Actividad Reciente',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.blue.shade800,
          ),
        ),
        SizedBox(height: 10),
        _buildActivityCard(
          'Matemáticas',
          'Tarea de álgebra pendiente',
          DateTime.now().add(Duration(days: 2)),
        ),
        _buildActivityCard(
          'Ciencias',
          'Examen final',
          DateTime.now().add(Duration(days: 5)),
        ),
      ],
    );
  }

  Widget _buildDocenteContent() {
    return Column(
      children: [
        Row(
          children: [
            _buildStatCard('Tareas', '10 asignadas', Icons.assignment, Colors.orange),
            SizedBox(width: 12),
            _buildStatCard('Estudiantes', '25 inscritos', Icons.school, Colors.green),
          ],
        ),
        SizedBox(height: 20),
        Text(
          'Actividad Reciente',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.blue.shade800,
          ),
        ),
        SizedBox(height: 10),
        _buildActivityCard(
          'Matemáticas',
          'Tarea de álgebra publicada',
          DateTime.now().add(Duration(days: -1)),
        ),
        _buildActivityCard(
          'Ciencias',
          'Examen final programado',
          DateTime.now().add(Duration(days: 3)),
        ),
      ],
    );
  }

  Widget _buildPadreContent() {
    return Column(
      children: [
        Row(
          children: [
            _buildStatCard('Hijo', 'Eduardo', Icons.person, Colors.orange),
            SizedBox(width: 12),
            _buildStatCard('Promedio', '4.2', Icons.school, Colors.green),
          ],
        ),
        SizedBox(height: 20),
        Text(
          'Actividad Reciente',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.blue.shade800,
          ),
        ),
        SizedBox(height: 10),
        _buildActivityCard(
          'Matemáticas',
          'Tarea de álgebra pendiente',
          DateTime.now().add(Duration(days: 2)),
        ),
        _buildActivityCard(
          'Ciencias',
          'Examen final',
          DateTime.now().add(Duration(days: 5)),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 5,
              offset: Offset(2, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                SizedBox(width: 6),
                Text(
                  title,
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
              ],
            ),
            SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityCard(String subject, String task, DateTime date) {
    return Card(
      elevation: 3,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.blue.shade100,
          child: Icon(Icons.book, color: Colors.blue.shade700),
        ),
        title: Text(subject),
        subtitle: Text(task),
        trailing: Text(
          '${date.day}/${date.month}',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange),
        ),
      ),
    );
  }

  Widget _buildQuickCard(BuildContext context,
      {required IconData icon,
        required String title,
        required Color color,
        required String route}) {
    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () {
          Navigator.pushNamed(context, route);
        },
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color, Color.lerp(color, Colors.white, 0.3)!],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 40,
                color: Colors.white,
              ),
              SizedBox(height: 8),
              Text(
                title,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}