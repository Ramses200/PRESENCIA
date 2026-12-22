
import 'package:flutter/material.dart';

import '../models/student.dart';
import '../services/database_service.dart';

class AttendanceViewModel extends ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService.instance;

  List<Student> _students = [];

  // Identifiant étudiant => statut de présence.
  final Map<int, String?> _statuses = {};

  // Identifiant étudiant => identifiant de l'enregistrement existant.
  final Map<int, int> _attendanceIds = {};

  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;

  List<Student> get students => _students;
  Map<int, String?> get statuses => _statuses;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  int get markedCount =>
      _statuses.values.where((status) => status != null).length;

  // Charger les étudiants et les présences d'une séance.
  Future<void> loadAttendance(int sessionId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final studentData = await _databaseService.getStudents();

      final attendanceData =
      await _databaseService.getAttendancesBySession(sessionId);

      _students = studentData
          .map((item) => Student.fromMap(item))
          .toList();

      _statuses.clear();
      _attendanceIds.clear();

      // Initialement, aucun étudiant n'est marqué.
      for (final student in _students) {
        _statuses[student.id!] = null;
      }

      // Récupérer les présences déjà enregistrées.
      for (final item in attendanceData) {
        final studentId = item['student_id'] as int;

        _statuses[studentId] = item['statut'] as String;
        _attendanceIds[studentId] = item['id'] as int;
      }
    } catch (e) {
      _errorMessage = 'Erreur lors du chargement de l\'appel : $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Marquer un étudiant comme présent.
  void markPresent(int studentId) {
    _statuses[studentId] = 'présent';
    notifyListeners();
  }

  // Marquer un étudiant comme absent.
  void markAbsent(int studentId) {
    _statuses[studentId] = 'absent';
    notifyListeners();
  }

  // Enregistrer les présences.
  Future<bool> saveAttendance(int sessionId) async {
    if (_statuses.values.any((status) => status == null)) {
      _errorMessage = 'Veuillez marquer tous les étudiants.';
      notifyListeners();
      return false;
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      for (final student in _students) {
        final studentId = student.id!;
        final status = _statuses[studentId]!;

        final attendance = {
          'id': _attendanceIds[studentId],
          'student_id': studentId,
          'session_id': sessionId,
          'statut': status,
        };

        if (_attendanceIds.containsKey(studentId)) {
          await _databaseService.updateAttendance(attendance);
        } else {
          final newId =
          await _databaseService.insertAttendance(attendance);

          _attendanceIds[studentId] = newId;
        }
      }

      // Une séance devient terminée après l'enregistrement de l'appel.
      final db = await _databaseService.database;

      await db.update(
        'sessions',
        {'statut': 'terminée'},
        where: 'id = ?',
        whereArgs: [sessionId],
      );

      return true;
    } catch (e) {
      _errorMessage = 'Erreur lors de l\'enregistrement : $e';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  // Consulter l'historique des présences d'une séance.
  Future<List<Map<String, dynamic>>> getAttendanceHistory(
      int sessionId) async {
    try {
      final db = await _databaseService.database;

      return await db.rawQuery('''
        SELECT
          students.nom,
          students.postnom,
          students.prenom,
          students.matricule,
          attendances.statut
        FROM attendances
        INNER JOIN students
          ON students.id = attendances.student_id
        WHERE attendances.session_id = ?
        ORDER BY students.nom ASC
      ''', [sessionId]);
    } catch (e) {
      _errorMessage = 'Erreur lors du chargement de l’historique : $e';
      notifyListeners();
      return [];
    }
  }

  // Calculer les statistiques individuelles des étudiants.
  Future<List<Map<String, dynamic>>> getStudentStatistics() async {
    try {
      final db = await _databaseService.database;

      final results = await db.rawQuery('''
        SELECT
          students.id,
          students.matricule,
          students.nom,
          students.postnom,
          students.prenom,

          COUNT(sessions.id) AS total_seances,

          SUM(
            CASE
              WHEN attendances.statut = 'présent' THEN 1
              ELSE 0
            END
          ) AS presences,

          SUM(
            CASE
              WHEN attendances.statut = 'absent' THEN 1
              ELSE 0
            END
          ) AS absences

        FROM students

        LEFT JOIN sessions
          ON sessions.statut = 'terminée'
          AND date(sessions.date_seance) >=
              date(students.date_inscription)

        LEFT JOIN attendances
          ON attendances.student_id = students.id
          AND attendances.session_id = sessions.id

        GROUP BY students.id
        ORDER BY students.nom ASC
      ''');

      return results.map((row) {
        final total = (row['total_seances'] as num).toInt();

        final presences =
            (row['presences'] as num?)?.toInt() ?? 0;

        final absences =
            (row['absences'] as num?)?.toInt() ?? 0;

        final taux = total == 0
            ? 0.0
            : (presences / total) * 100;

        return {
          ...row,
          'total_seances': total,
          'presences': presences,
          'absences': absences,
          'taux_presence': taux,
        };
      }).toList();
    } catch (e) {
      _errorMessage =
      'Erreur lors du calcul des statistiques : $e';

      notifyListeners();
      return [];
    }
  }
}