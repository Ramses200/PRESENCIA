
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseService {
  DatabaseService._internal();

  static final DatabaseService instance = DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'presencia.db');

    return await openDatabase(
      path,
      version: 3,

      // Création initiale de la base de données.
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE students (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            matricule TEXT NOT NULL UNIQUE,
            nom TEXT NOT NULL,
            postnom TEXT NOT NULL,
            prenom TEXT NOT NULL,
            date_inscription TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE sessions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            cours TEXT NOT NULL,
            date_seance TEXT NOT NULL,
            description TEXT NOT NULL DEFAULT '',
            statut TEXT NOT NULL DEFAULT 'en cours'
          )
        ''');
        await db.execute('''
  CREATE TABLE attendances (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    student_id INTEGER NOT NULL,
    session_id INTEGER NOT NULL,
    statut TEXT NOT NULL CHECK(statut IN ('présent', 'absent')),
    FOREIGN KEY (student_id) REFERENCES students(id),
    FOREIGN KEY (session_id) REFERENCES sessions(id),
    UNIQUE(student_id, session_id)
  )
''');
      },

      // Mise à niveau des anciennes bases de données.
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE sessions (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              cours TEXT NOT NULL,
              date_seance TEXT NOT NULL,
              description TEXT NOT NULL DEFAULT '',
              statut TEXT NOT NULL DEFAULT 'en cours'
            )
          ''');
        }
        if (oldVersion < 3) {
          await db.execute('''
    CREATE TABLE attendances (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      student_id INTEGER NOT NULL,
      session_id INTEGER NOT NULL,
      statut TEXT NOT NULL CHECK(statut IN ('présent', 'absent')),
      FOREIGN KEY (student_id) REFERENCES students(id),
      FOREIGN KEY (session_id) REFERENCES sessions(id),
      UNIQUE(student_id, session_id)
    )
  ''');
        }
      },
    );
  }

  // ---------------- ÉTUDIANTS ----------------

  Future<int> insertStudent(Map<String, dynamic> student) async {
    final db = await database;

    return await db.insert(
      'students',
      student,
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<List<Map<String, dynamic>>> getStudents() async {
    final db = await database;

    return await db.query(
      'students',
      orderBy: 'nom COLLATE NOCASE ASC',
    );
  }

  Future<int> updateStudent(Map<String, dynamic> student) async {
    final db = await database;

    return await db.update(
      'students',
      student,
      where: 'id = ?',
      whereArgs: [student['id']],
    );
  }

  Future<int> deleteStudent(int id) async {
    final db = await database;

    return await db.delete(
      'students',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ---------------- SÉANCES ----------------

  Future<int> insertSession(Map<String, dynamic> session) async {
    final db = await database;

    return await db.insert('sessions', session);
  }

  Future<List<Map<String, dynamic>>> getSessions() async {
    final db = await database;

    return await db.query(
      'sessions',
      orderBy: 'date_seance DESC',
    );
  }

  Future<int> updateSession(Map<String, dynamic> session) async {
    final db = await database;

    return await db.update(
      'sessions',
      session,
      where: 'id = ?',
      whereArgs: [session['id']],
    );
  }

  Future<int> deleteSession(int id) async {
    final db = await database;

    return await db.delete(
      'sessions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
  // ---------------- PRÉSENCES ----------------

  Future<int> insertAttendance(Map<String, dynamic> attendance) async {
    final db = await database;

    return await db.insert(
      'attendances',
      attendance,
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<List<Map<String, dynamic>>> getAttendancesBySession(
      int sessionId) async {
    final db = await database;

    return await db.query(
      'attendances',
      where: 'session_id = ?',
      whereArgs: [sessionId],
    );
  }

  Future<int> updateAttendance(Map<String, dynamic> attendance) async {
    final db = await database;

    return await db.update(
      'attendances',
      attendance,
      where: 'id = ?',
      whereArgs: [attendance['id']],
    );
  }
}