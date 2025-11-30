import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'usuarios.db');
    return await openDatabase(
      path,
      version: 3, // Incrementamos a 3
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Tabla de usuarios
    await db.execute('''
      CREATE TABLE usuarios (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        usuario TEXT UNIQUE NOT NULL,
        contrasena TEXT NOT NULL,
        rol TEXT NOT NULL
      )
    ''');

    // Tabla de materias (agregamos materias comunes)
    await db.execute('''
      CREATE TABLE materias (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL
      )
    ''');

    // Tabla de tareas
    await db.execute('''
      CREATE TABLE tareas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        titulo TEXT NOT NULL,
        descripcion TEXT,
        id_materia INTEGER NOT NULL,
        fecha_entrega TEXT NOT NULL,
        id_profesor INTEGER NOT NULL,
        FOREIGN KEY (id_materia) REFERENCES materias (id),
        FOREIGN KEY (id_profesor) REFERENCES usuarios (id)
      )
    ''');

    // Tabla de calificaciones (ahora con 4 notas y promedio)
    await db.execute('''
      CREATE TABLE calificaciones (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        id_estudiante INTEGER NOT NULL,
        id_materia INTEGER NOT NULL,
        nota1 REAL DEFAULT NULL CHECK(nota1 >= 0 AND nota1 <= 20),
        nota2 REAL DEFAULT NULL CHECK(nota2 >= 0 AND nota2 <= 20),
        nota3 REAL DEFAULT NULL CHECK(nota3 >= 0 AND nota3 <= 20),
        nota4 REAL DEFAULT NULL CHECK(nota4 >= 0 AND nota4 <= 20),
        promedio REAL GENERATED ALWAYS AS (
            CASE
                WHEN nota1 IS NOT NULL AND nota2 IS NOT NULL AND nota3 IS NOT NULL AND nota4 IS NOT NULL
                THEN ROUND((nota1 + nota2 + nota3 + nota4) / 4.0, 2)
                WHEN nota1 IS NOT NULL AND nota2 IS NOT NULL AND nota3 IS NOT NULL
                THEN ROUND((nota1 + nota2 + nota3) / 3.0, 2)
                WHEN nota1 IS NOT NULL AND nota2 IS NOT NULL
                THEN ROUND((nota1 + nota2) / 2.0, 2)
                WHEN nota1 IS NOT NULL
                THEN ROUND(nota1, 2)
                ELSE NULL
            END
        ) STORED,
        id_profesor INTEGER NOT NULL,
        fecha_registro TEXT NOT NULL,
        FOREIGN KEY (id_estudiante) REFERENCES usuarios (id),
        FOREIGN KEY (id_materia) REFERENCES materias (id),
        FOREIGN KEY (id_profesor) REFERENCES usuarios (id)
      )
    ''');

    // Tabla de mensajes
    await db.execute('''
      CREATE TABLE mensajes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        titulo TEXT NOT NULL,
        contenido TEXT NOT NULL,
        id_emisor INTEGER NOT NULL, -- ID del usuario que envía (profesor)
        id_receptor_tipo TEXT NOT NULL, -- 'estudiante', 'padre', 'todos'
        id_receptor_destino INTEGER, -- ID específico si es para un estudiante o padre (puede ser NULL si es para 'todos')
        fecha_envio TEXT NOT NULL,
        FOREIGN KEY (id_emisor) REFERENCES usuarios (id)
      )
    ''');

    // Insertar usuarios iniciales
    await db.insert('usuarios', {
      'nombre': 'Eduardo',
      'usuario': 'eduardoEstudiante',
      'contrasena': 'E123321ames',
      'rol': 'Estudiante',
    });
    await db.insert('usuarios', {
      'nombre': 'Pepe',
      'usuario': 'pepeProfesor',
      'contrasena': '12345',
      'rol': 'Docente',
    });
    await db.insert('usuarios', {
      'nombre': 'Juan',
      'usuario': 'juanPadre',
      'contrasena': '123456',
      'rol': 'Padre',
    });

    // Insertar materias comunes
    await db.insert('materias', {'nombre': 'Matemáticas'});
    await db.insert('materias', {'nombre': 'Ciencias'});
    await db.insert('materias', {'nombre': 'Español'});
    await db.insert('materias', {'nombre': 'Historia'});
    await db.insert('materias', {'nombre': 'Geografía'});
    await db.insert('materias', {'nombre': 'Inglés'});
    await db.insert('materias', {'nombre': 'Arte'});
    await db.insert('materias', {'nombre': 'Educación Física'});
    await db.insert('materias', {'nombre': 'Tecnología'});
    await db.insert('materias', {'nombre': 'Filosofía'});

    // Insertar tareas de ejemplo
    await db.insert('tareas', {
      'titulo': 'Tarea de álgebra',
      'descripcion': 'Resolver ejercicios del capítulo 5',
      'id_materia': 1, // Matemáticas
      'fecha_entrega': '2025-04-20',
      'id_profesor': 2, // Pepe (el profesor)
    });
    await db.insert('tareas', {
      'titulo': 'Proyecto de física',
      'descripcion': 'Presentar informe sobre movimiento rectilíneo',
      'id_materia': 2, // Ciencias
      'fecha_entrega': '2025-04-25',
      'id_profesor': 2, // Pepe (el profesor)
    });

    // Insertar calificaciones de ejemplo (ahora con 4 notas)
    await db.insert('calificaciones', {
      'id_estudiante': 1, // Eduardo
      'id_materia': 1, // Matemáticas
      'nota1': 18.0,
      'nota2': 17.0,
      'nota3': 19.0,
      'nota4': 16.0,
      'id_profesor': 2, // Pepe (el profesor)
      'fecha_registro': '2025-04-05',
    });
    await db.insert('calificaciones', {
      'id_estudiante': 1, // Eduardo
      'id_materia': 2, // Ciencias
      'nota1': 15.0,
      'nota2': 16.5,
      'nota3': 14.0,
      'id_profesor': 2, // Pepe (el profesor)
      'fecha_registro': '2025-04-10',
    });
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Si se actualiza de v1 o v2 a v3, creamos la tabla de mensajes y modificamos calificaciones
    if (oldVersion < 3) {
      await db.execute('''
        CREATE TABLE mensajes (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          titulo TEXT NOT NULL,
          contenido TEXT NOT NULL,
          id_emisor INTEGER NOT NULL,
          id_receptor_tipo TEXT NOT NULL,
          id_receptor_destino INTEGER,
          fecha_envio TEXT NOT NULL,
          FOREIGN KEY (id_emisor) REFERENCES usuarios (id)
        )
      ''');

      // Renombrar tabla temporalmente
      await db.execute('ALTER TABLE calificaciones RENAME TO calificaciones_old;');

      // Crear nueva tabla con 4 notas y promedio
      await db.execute('''
        CREATE TABLE calificaciones (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          id_estudiante INTEGER NOT NULL,
          id_materia INTEGER NOT NULL,
          nota1 REAL DEFAULT NULL CHECK(nota1 >= 0 AND nota1 <= 20),
          nota2 REAL DEFAULT NULL CHECK(nota2 >= 0 AND nota2 <= 20),
          nota3 REAL DEFAULT NULL CHECK(nota3 >= 0 AND nota3 <= 20),
          nota4 REAL DEFAULT NULL CHECK(nota4 >= 0 AND nota4 <= 20),
          promedio REAL GENERATED ALWAYS AS (
              CASE
                  WHEN nota1 IS NOT NULL AND nota2 IS NOT NULL AND nota3 IS NOT NULL AND nota4 IS NOT NULL
                  THEN ROUND((nota1 + nota2 + nota3 + nota4) / 4.0, 2)
                  WHEN nota1 IS NOT NULL AND nota2 IS NOT NULL AND nota3 IS NOT NULL
                  THEN ROUND((nota1 + nota2 + nota3) / 3.0, 2)
                  WHEN nota1 IS NOT NULL AND nota2 IS NOT NULL
                  THEN ROUND((nota1 + nota2) / 2.0, 2)
                  WHEN nota1 IS NOT NULL
                  THEN ROUND(nota1, 2)
                  ELSE NULL
              END
          ) STORED,
          id_profesor INTEGER NOT NULL,
          fecha_registro TEXT NOT NULL,
          FOREIGN KEY (id_estudiante) REFERENCES usuarios (id),
          FOREIGN KEY (id_materia) REFERENCES materias (id),
          FOREIGN KEY (id_profesor) REFERENCES usuarios (id)
        )
      ''');

      // Copiar datos antiguos (asumiendo que antes solo había una nota en una columna 'nota')
      await db.execute('''
        INSERT INTO calificaciones (id_estudiante, id_materia, nota1, id_profesor, fecha_registro)
        SELECT id_estudiante, id_materia, nota, id_profesor, fecha_registro FROM calificaciones_old;
      ''');

      // Eliminar tabla vieja
      await db.execute('DROP TABLE calificaciones_old;');
    }
  }

  // Método para login
  Future<Map<String, dynamic>?> login(String usuario, String contrasena, String rol) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'usuarios',
      where: 'usuario = ? AND contrasena = ? AND rol = ?',
      whereArgs: [usuario, contrasena, rol],
    );

    if (maps.isNotEmpty) {
      return maps.first;
    }
    return null;
  }

  // Obtener el ID del usuario logueado
  Future<int?> getIdUsuario(String usuario, String rol) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'usuarios',
      where: 'usuario = ? AND rol = ?',
      whereArgs: [usuario, rol],
      columns: ['id'],
    );
    if (maps.isNotEmpty) {
      return maps.first['id'] as int;
    }
    return null;
  }

  // Obtener materias
  Future<List<Map<String, dynamic>>> getMaterias() async {
    final db = await database;
    return await db.query('materias');
  }

  // Obtener estudiantes
  Future<List<Map<String, dynamic>>> getEstudiantes() async {
    final db = await database;
    return await db.query('usuarios', where: 'rol = ?', whereArgs: ['Estudiante']);
  }

  // Crear tarea
  Future<void> crearTarea(String titulo, String descripcion, int idMateria, String fechaEntrega, int idProfesor) async {
    final db = await database;
    await db.insert('tareas', {
      'titulo': titulo,
      'descripcion': descripcion,
      'id_materia': idMateria,
      'fecha_entrega': fechaEntrega,
      'id_profesor': idProfesor,
    });
  }

  // Asignar nota (actualiza si ya existe una entrada para la materia, o crea una nueva)
  Future<void> asignarNota(int idEstudiante, int idMateria, double nota, int idProfesor) async {
    final db = await database;
    // Verificar si ya existe una entrada para este estudiante y materia
    final existing = await db.query('calificaciones', where: 'id_estudiante = ? AND id_materia = ?', whereArgs: [idEstudiante, idMateria]);

    if (existing.isNotEmpty) {
      // Si existe, buscar la primera nota vacía o actualizar la última
      Map<String, dynamic> row = existing.first;
      int id = row['id'] as int;
      int notaCount = 0;
      if (row['nota1'] != null) notaCount++;
      if (row['nota2'] != null) notaCount++;
      if (row['nota3'] != null) notaCount++;
      if (row['nota4'] != null) notaCount++;

      if (notaCount >= 4) {
        // No se pueden agregar más de 4 notas
        return;
      }

      String notaCampo = 'nota${notaCount + 1}';
      await db.update('calificaciones', {notaCampo: nota}, where: 'id = ?', whereArgs: [id]);
    } else {
      // Si no existe, crear una nueva entrada con la primera nota
      await db.insert('calificaciones', {
        'id_estudiante': idEstudiante,
        'id_materia': idMateria,
        'nota1': nota,
        'id_profesor': idProfesor,
        'fecha_registro': DateTime.now().toIso8601String().split('T')[0],
      });
    }
  }

  // Obtener calificaciones para un estudiante (usado por el estudiante)
  Future<List<Map<String, dynamic>>> getCalificacionesForStudent(int idEstudiante) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT c.id, c.id_materia, m.nombre as materia, c.nota1, c.nota2, c.nota3, c.nota4, c.promedio, c.fecha_registro
      FROM calificaciones c
      JOIN materias m ON c.id_materia = m.id
      WHERE c.id_estudiante = ?
    ''', [idEstudiante]);
    return maps;
  }

  // Obtener todas las calificaciones (usado por el profesor para mostrar tabla)
  Future<List<Map<String, dynamic>>> getAllCalificaciones() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT c.id, u.nombre as estudiante, m.nombre as materia, c.nota1, c.nota2, c.nota3, c.nota4, c.promedio, c.fecha_registro
      FROM calificaciones c
      JOIN usuarios u ON c.id_estudiante = u.id
      JOIN materias m ON c.id_materia = m.id
      ORDER BY u.nombre, m.nombre
    ''');
    return maps;
  }

  // Obtener tareas para un estudiante (usado por el estudiante)
  Future<List<Map<String, dynamic>>> getTareasForStudent(int idEstudiante) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT t.id, t.titulo, t.descripcion, m.nombre as materia, t.fecha_entrega, u.nombre as profesor
      FROM tareas t
      JOIN materias m ON t.id_materia = m.id
      JOIN usuarios u ON t.id_profesor = u.id
    '''); // Mostrar todas las tareas por ahora
    return maps;
  }

  // Enviar mensaje
  Future<void> enviarMensaje(String titulo, String contenido, int idEmisor, String receptorTipo, {int? idReceptorDestino}) async {
    final db = await database;
    await db.insert('mensajes', {
      'titulo': titulo,
      'contenido': contenido,
      'id_emisor': idEmisor,
      'id_receptor_tipo': receptorTipo,
      'id_receptor_destino': idReceptorDestino,
      'fecha_envio': DateTime.now().toIso8601String().split('T')[0],
    });
  }

  // Obtener mensajes para un usuario (estudiante o padre)
  Future<List<Map<String, dynamic>>> getMensajesForUsuario(int idUsuario, String rol) async {
    final db = await database;
    String receptorTipo = rol == 'Estudiante' ? 'estudiante' : 'padre';
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT ms.titulo, ms.contenido, ms.fecha_envio, u.nombre as emisor
      FROM mensajes ms
      JOIN usuarios u ON ms.id_emisor = u.id
      WHERE (ms.id_receptor_tipo = 'todos' OR (ms.id_receptor_tipo = ? AND ms.id_receptor_destino = ?))
      ORDER BY ms.fecha_envio DESC
    ''', [receptorTipo, idUsuario]);
    return maps;
  }
}

