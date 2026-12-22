
import 'package:flutter/material.dart';

import '../models/student.dart';
import '../services/database_service.dart';

class StudentViewModel extends ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService.instance;

  List<Student> _students = [];

  bool _isLoading = false;

  String? _errorMessage;

  List<Student> get students => _students;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  // Charger les étudiants
  Future<void> loadStudents() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await _databaseService.getStudents();

      _students = data.map((item) => Student.fromMap(item)).toList();
    } catch (e) {
      _errorMessage = 'Impossible de charger les étudiants : $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Ajouter un étudiant
  Future<void> addStudent(Student student) async {
    await _databaseService.insertStudent(student.toMap());
    await loadStudents();
  }

  // Modifier un étudiant
  Future<void> updateStudent(Student student) async {
    await _databaseService.updateStudent(student.toMap());
    await loadStudents();
  }

  // Supprimer un étudiant
  Future<void> deleteStudent(int id) async {
    await _databaseService.deleteStudent(id);
    await loadStudents();
  }
}