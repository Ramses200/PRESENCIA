
class Attendance {
  final int? id;
  final int studentId;
  final int sessionId;
  final String statut;

  Attendance({
    this.id,
    required this.studentId,
    required this.sessionId,
    required this.statut,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'student_id': studentId,
      'session_id': sessionId,
      'statut': statut,
    };
  }

  factory Attendance.fromMap(Map<String, dynamic> map) {
    return Attendance(
      id: map['id'] as int?,
      studentId: map['student_id'] as int,
      sessionId: map['session_id'] as int,
      statut: map['statut'] as String,
    );
  }
}