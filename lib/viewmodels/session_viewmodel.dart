
import 'package:flutter/material.dart';

import '../models/session.dart';
import '../services/database_service.dart';

class SessionViewModel extends ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService.instance;

  List<Session> _sessions = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Session> get sessions => _sessions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadSessions() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await _databaseService.getSessions();

      _sessions = data
          .map((item) => Session.fromMap(item))
          .toList();
    } catch (e) {
      _errorMessage = 'Impossible de charger les séances : $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addSession(Session session) async {
    try {
      await _databaseService.insertSession(session.toMap());
      await loadSessions();
    } catch (e) {
      _errorMessage = 'Impossible de créer la séance : $e';
      notifyListeners();
    }
  }

  Future<void> updateSession(Session session) async {
    try {
      await _databaseService.updateSession(session.toMap());
      await loadSessions();
    } catch (e) {
      _errorMessage = 'Impossible de modifier la séance : $e';
      notifyListeners();
    }
  }

  Future<void> deleteSession(int id) async {
    try {
      await _databaseService.deleteSession(id);
      await loadSessions();
    } catch (e) {
      _errorMessage = 'Impossible de supprimer la séance : $e';
      notifyListeners();
    }
  }
}