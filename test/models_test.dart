
import 'package:flutter_test/flutter_test.dart';
import 'package:presentia/models/student.dart';
import 'package:presentia/models/session.dart';
import 'package:presentia/models/attendance.dart';

void main() {
  group('Tests unitaires des modèles Présencia', () {

    // TEST 1 : Modèle Student
    test('Student : conversion Map et récupération des données', () {
      final student = Student(
        id: 1,
        matricule: 'L3-001',
        nom: 'LUKISA',
        postnom: 'LUKISA',
        prenom: 'RAMSES',
        dateInscription: '2026-12-22',
      );

      final map = student.toMap();
      final result = Student.fromMap(map);

      expect(result.id, 1);
      expect(result.matricule, 'L3-001');
      expect(result.nom, 'LUKISA');
      expect(result.postnom, 'LUKISA');
      expect(result.prenom, 'RAMSES');
      expect(result.dateInscription, '2026-12-22');
    });

    // TEST 2 : Modèle Session
    test('Session : conversion Map et récupération des données', () {
      final session = Session(
        id: 1,
        cours: 'Administration des bases de données',
        dateSeance: '2026-12-22',
        description: 'Séance de travaux pratiques',
        statut: 'en cours',
      );

      final map = session.toMap();
      final result = Session.fromMap(map);

      expect(result.id, 1);
      expect(result.cours, 'Administration des bases de données');
      expect(result.dateSeance, '2026-12-22');
      expect(result.description, 'Séance de travaux pratiques');
      expect(result.statut, 'en cours');
    });

    // TEST 3 : Modèle Attendance
    test('Attendance : conversion Map et récupération des données', () {
      final attendance = Attendance(
        id: 1,
        studentId: 10,
        sessionId: 5,
        statut: 'présent',
      );

      final map = attendance.toMap();
      final result = Attendance.fromMap(map);

      expect(result.id, 1);
      expect(result.studentId, 10);
      expect(result.sessionId, 5);
      expect(result.statut, 'présent');
    });
  });
}
