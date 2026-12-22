class Student {
  final int? id;
  final String matricule;
  final String nom;
  final String postnom;
  final String prenom;
  final String dateInscription;

  Student({
    this.id,
    required this.matricule,
    required this.nom,
    required this.postnom,
    required this.prenom,
    required this.dateInscription,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'matricule': matricule,
      'nom': nom,
      'postnom': postnom,
      'prenom': prenom,
      'date_inscription': dateInscription,
    };
  }

  factory Student.fromMap(Map<String, dynamic> map) {
    return Student(
      id: map['id'] as int?,
      matricule: map['matricule'] as String,
      nom: map['nom'] as String,
      postnom: map['postnom'] as String,
      prenom: map['prenom'] as String,
      dateInscription: map['date_inscription'] as String,
    );
  }
}