
class Session {
  final int? id;
  final String cours;
  final String dateSeance;
  final String description;
  final String statut;

  Session({
    this.id,
    required this.cours,
    required this.dateSeance,
    this.description = '',
    this.statut = 'en cours',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'cours': cours,
      'date_seance': dateSeance,
      'description': description,
      'statut': statut,
    };
  }

  factory Session.fromMap(Map<String, dynamic> map) {
    return Session(
      id: map['id'] as int?,
      cours: map['cours'] as String,
      dateSeance: map['date_seance'] as String,
      description: map['description'] as String,
      statut: map['statut'] as String,
    );
  }
}